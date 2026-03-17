extends Node
class_name RunDirectorService

const CRISIS_VARIANTS := [
	{
		"id": "dust_storm",
		"label": "Dust Storm",
		"alert": "repair the Ration Cooler",
		"objective": "Dust Storm: repair the Ration Cooler before food pressure snowballs.",
	},
	{
		"id": "signal_blackout",
		"label": "Signal Blackout",
		"alert": "repair the Signal Mast",
		"objective": "Signal Blackout: repair the Signal Mast before the archive push stalls.",
	},
]
const PHASE_OBJECTIVES := {
	"landing": "Landing: secure food, salvage, and the first shelter before the storm timer starts to bite.",
	"stabilize": "Stabilize: stock enough food and materials to survive the storm without freezing the whole colony.",
	"crisis": "Storm: shelter exposed colonists, clear the damaged system, and keep the colony alive under pressure.",
	"extract": "Extract: bank the last data, salvage the missing materials, and finish the Archive Beacon before the clock ends the run.",
	"complete": "Complete: the Archive Beacon is online. Spend archive points and restart stronger.",
	"failed": "Failed: review the bottleneck, then restart and reprioritize earlier.",
}

var elapsed_seconds: float = 0.0
var current_phase: String = "landing"
var crisis_fired: bool = false
var is_run_active: bool = false
var food_drain_timer: float = 0.0
var starvation_seconds: float = 0.0
var alert_text: String = "Stable"
var active_crisis_id: String = ""
var active_crisis_seconds: float = 0.0
var milestone_complete: bool = false
var run_count: int = 0
var scheduled_crisis_id: String = ""

func _ready() -> void:
	if not EventBus.crisis_started.is_connected(_on_crisis_started):
		EventBus.crisis_started.connect(_on_crisis_started)
	if not EventBus.crisis_cleared.is_connected(_on_crisis_cleared):
		EventBus.crisis_cleared.connect(_on_crisis_cleared)
	if not EventBus.archive_beacon_completed.is_connected(_on_archive_beacon_completed):
		EventBus.archive_beacon_completed.connect(_on_archive_beacon_completed)
	start_run()

func _process(delta: float) -> void:
	if not is_run_active:
		return

	elapsed_seconds += delta
	_update_food_pressure(delta)
	if not is_run_active:
		return
	_update_phase()

	var crisis_time := float(GameState.run_config.get("crisis_start_seconds", 480))
	if not crisis_fired and elapsed_seconds >= crisis_time:
		crisis_fired = true
		EventBus.crisis_started.emit(_get_scheduled_crisis_id())
	if not is_run_active:
		return
	_update_crisis_pressure(delta)
	if not is_run_active:
		return

	var goal_time := float(GameState.run_config.get("run_goal_seconds", 720))
	if elapsed_seconds >= goal_time:
		_fail_run("Run failed: archive beacon incomplete", "The archive beacon was not completed in time.")

func start_run() -> void:
	run_count += 1
	elapsed_seconds = 0.0
	current_phase = "landing"
	crisis_fired = false
	is_run_active = true
	food_drain_timer = 0.0
	starvation_seconds = 0.0
	active_crisis_id = ""
	active_crisis_seconds = 0.0
	scheduled_crisis_id = _pick_scheduled_crisis_id()
	alert_text = "Stable"
	milestone_complete = false
	TaskManager.reset_for_new_run()
	GameState.reset_run()
	EventBus.run_started.emit()

func get_save_data() -> Dictionary:
	return {
		"elapsed_seconds": elapsed_seconds,
		"current_phase": current_phase,
		"crisis_fired": crisis_fired,
		"is_run_active": is_run_active,
		"food_drain_timer": food_drain_timer,
		"starvation_seconds": starvation_seconds,
		"alert_text": alert_text,
		"active_crisis_id": active_crisis_id,
		"active_crisis_seconds": active_crisis_seconds,
		"milestone_complete": milestone_complete,
		"run_count": run_count,
		"scheduled_crisis_id": scheduled_crisis_id,
	}

func load_save_data(data: Dictionary) -> void:
	elapsed_seconds = maxf(float(data.get("elapsed_seconds", 0.0)), 0.0)
	current_phase = str(data.get("current_phase", "landing"))
	crisis_fired = bool(data.get("crisis_fired", false))
	is_run_active = bool(data.get("is_run_active", true))
	food_drain_timer = maxf(float(data.get("food_drain_timer", 0.0)), 0.0)
	starvation_seconds = maxf(float(data.get("starvation_seconds", 0.0)), 0.0)
	alert_text = str(data.get("alert_text", "Stable"))
	active_crisis_id = str(data.get("active_crisis_id", ""))
	active_crisis_seconds = maxf(float(data.get("active_crisis_seconds", 0.0)), 0.0)
	milestone_complete = bool(data.get("milestone_complete", false))
	run_count = maxi(int(data.get("run_count", run_count)), 0)
	scheduled_crisis_id = str(data.get("scheduled_crisis_id", ""))
	if scheduled_crisis_id == "":
		scheduled_crisis_id = _pick_scheduled_crisis_id()

func _update_phase() -> void:
	if elapsed_seconds < 180.0:
		current_phase = "landing"
	elif elapsed_seconds < 360.0:
		current_phase = "stabilize"
	elif elapsed_seconds < 540.0:
		current_phase = "crisis"
	else:
		current_phase = "extract"

func get_phase_objective_text() -> String:
	if current_phase == "crisis" and active_crisis_id != "":
		return _get_crisis_variant_value(active_crisis_id, "objective", PHASE_OBJECTIVES["crisis"])
	return str(PHASE_OBJECTIVES.get(current_phase, "Keep the colony readable and moving."))

func get_threat_status_text() -> String:
	var scheduled_label := str(_get_crisis_variant_value(_get_scheduled_crisis_id(), "label", "Threat"))
	if active_crisis_id != "":
		var active_label := str(_get_crisis_variant_value(active_crisis_id, "label", scheduled_label))
		var fail_seconds := maxf(float(GameState.run_config.get("crisis_fail_seconds", 150)), 1.0)
		var seconds_remaining := maxi(int(ceil(fail_seconds - active_crisis_seconds)), 0)
		return "%s active | %s to fail" % [active_label, _format_time_brief(seconds_remaining)]
	if crisis_fired:
		return "%s cleared" % scheduled_label
	if not is_run_active:
		return "Threat idle"
	var crisis_time := float(GameState.run_config.get("crisis_start_seconds", 480))
	var seconds_remaining := maxi(int(ceil(crisis_time - elapsed_seconds)), 0)
	return "%s in %s" % [scheduled_label, _format_time_brief(seconds_remaining)]

func get_scheduled_crisis_id() -> String:
	return _get_scheduled_crisis_id()

func get_food_pressure_debug_text() -> String:
	var food_drain_seconds := maxf(float(GameState.run_config.get("food_drain_seconds", 40)), 0.1)
	if active_crisis_id != "":
		var crisis_multiplier := float(GameState.run_config.get("crisis_food_drain_multiplier", 0.5))
		food_drain_seconds = maxf(food_drain_seconds * crisis_multiplier, 0.1)
	var starvation_fail_seconds := maxf(float(GameState.run_config.get("starvation_fail_seconds", 30)), 0.1)
	var food_amount := GameState.get_total_edible_food()
	if food_amount <= 0:
		var starve_seconds_remaining := maxi(int(ceil(starvation_fail_seconds - starvation_seconds)), 0)
		return "Food 0 | Starve in %s" % _format_time_brief(starve_seconds_remaining)
	var next_drain_seconds := maxi(int(ceil(food_drain_seconds - food_drain_timer)), 0)
	return "Food %d | Drain in %s" % [food_amount, _format_time_brief(next_drain_seconds)]

func _update_food_pressure(delta: float) -> void:
	var food_drain_seconds := maxf(float(GameState.run_config.get("food_drain_seconds", 40)), 0.1)
	if active_crisis_id != "":
		var crisis_multiplier := float(GameState.run_config.get("crisis_food_drain_multiplier", 0.5))
		food_drain_seconds = maxf(food_drain_seconds * crisis_multiplier, 0.1)
	var starvation_fail_seconds := maxf(float(GameState.run_config.get("starvation_fail_seconds", 30)), 0.1)
	var low_food_threshold := maxi(int(GameState.run_config.get("low_food_threshold", 2)), 0)

	food_drain_timer += delta
	while food_drain_timer >= food_drain_seconds:
		food_drain_timer -= food_drain_seconds
		GameState.consume_colony_food(1)

	var food_amount := GameState.get_total_edible_food()
	if food_amount <= 0:
		starvation_seconds += delta
		alert_text = "Starving: gather food now"
		if starvation_seconds >= starvation_fail_seconds:
			_fail_run("Run failed: colony starved", "The colony starved.")
		return

	starvation_seconds = 0.0
	if milestone_complete:
		alert_text = "Archive Beacon online"
		return
	if active_crisis_id != "":
		alert_text = "Emergency: %s" % _get_crisis_variant_value(active_crisis_id, "alert", "repair the colony")
	elif food_amount <= low_food_threshold:
		alert_text = "Low food: %d left" % food_amount
	else:
		alert_text = "Stable"

func _update_crisis_pressure(delta: float) -> void:
	if active_crisis_id == "":
		return

	active_crisis_seconds += delta
	var crisis_fail_seconds := maxf(float(GameState.run_config.get("crisis_fail_seconds", 150)), 1.0)
	if active_crisis_seconds < crisis_fail_seconds:
		return

	var crisis_label := str(_get_crisis_variant_value(active_crisis_id, "label", "Threat"))
	_fail_run(
		"Run failed: %s overwhelmed the colony" % crisis_label.to_lower(),
		"%s was left unresolved for too long." % crisis_label
	)

func _on_crisis_started(crisis_id: String) -> void:
	active_crisis_id = crisis_id
	active_crisis_seconds = 0.0

func _on_crisis_cleared(crisis_id: String) -> void:
	if active_crisis_id != crisis_id:
		return
	active_crisis_id = ""
	active_crisis_seconds = 0.0

func _on_archive_beacon_completed() -> void:
	if milestone_complete or current_phase == "failed":
		return

	var data_threshold := maxi(int(GameState.run_config.get("data_archive_point_threshold", 3)), 1)
	var data_collected := GameState.get_resource(GameState.RESOURCE_DATA)
	var data_bonus := int(data_collected / data_threshold)
	var archive_points_awarded := 1 + data_bonus

	milestone_complete = true
	is_run_active = false
	current_phase = "complete"
	alert_text = "Archive Beacon online"
	GameState.add_archive_points(archive_points_awarded)
	EventBus.run_completed.emit({
		"archive_points_awarded": archive_points_awarded,
		"data_collected": data_collected,
		"data_bonus": data_bonus,
		"elapsed_seconds": elapsed_seconds,
		"milestone": str(GameState.run_config.get("milestone", "archive_beacon")),
	})

func _fail_run(alert_message: String, reason: String) -> void:
	is_run_active = false
	current_phase = "failed"
	alert_text = alert_message
	EventBus.run_failed.emit(reason)

func _pick_scheduled_crisis_id() -> String:
	if CRISIS_VARIANTS.is_empty():
		return "dust_storm"
	var crisis_index := (run_count - 1) % CRISIS_VARIANTS.size()
	var crisis_def: Dictionary = CRISIS_VARIANTS[crisis_index]
	return str(crisis_def.get("id", "dust_storm"))

func _get_scheduled_crisis_id() -> String:
	if scheduled_crisis_id != "":
		return scheduled_crisis_id
	return _pick_scheduled_crisis_id()

func _get_crisis_variant_value(crisis_id: String, key: String, fallback):
	for variant in CRISIS_VARIANTS:
		var crisis_variant: Dictionary = variant
		if str(crisis_variant.get("id", "")) == crisis_id:
			return crisis_variant.get(key, fallback)
	return fallback

func _format_time_brief(total_seconds: int) -> String:
	var minutes := int(total_seconds / 60)
	var seconds := total_seconds % 60
	return "%02d:%02d" % [minutes, seconds]
