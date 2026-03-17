extends Node2D
class_name Colonist

const STAT_SCORE_PER_LEVEL := 4
const STAT_WORK_SPEED_STEP := 0.15
const MAX_NEED_VALUE := 100.0
const FLOATING_TEXT_SCENE := preload("res://scenes/ui/FloatingText.tscn")
const COLONIST_TEXTURE := preload("res://assets/world/placeholders/colonist.png")
const COLONIST_SPRITE_SIZE := Vector2(42.0, 42.0)
const STATE_IDLE := "idle"
const STATE_MOVING := "moving"
const STATE_WORKING := "working"
const STATE_RECOVERING := "recovering"
const BODY_COLOR_IDLE := Color(0.52, 0.66, 0.78, 1.0)
const BODY_COLOR_MOVING := Color(0.78, 0.72, 0.48, 1.0)
const BODY_COLOR_WORKING := Color(0.84, 0.56, 0.32, 1.0)
const BODY_COLOR_RECOVERING := Color(0.48, 0.72, 0.56, 1.0)
const RING_COLOR_IDLE := Color(0.42, 0.56, 0.70, 0.18)
const RING_COLOR_MOVING := Color(0.72, 0.66, 0.40, 0.26)
const RING_COLOR_WORKING := Color(0.78, 0.54, 0.30, 0.32)
const RING_COLOR_RECOVERING := Color(0.44, 0.68, 0.52, 0.28)
const DANGER_RING_COLOR := Color(0.82, 0.40, 0.34, 0.30)
const WARNING_COLOR_WARNING := Color(0.90, 0.76, 0.42, 0.95)
const WARNING_COLOR_CRITICAL := Color(0.88, 0.44, 0.38, 1.0)
const TASK_LABEL_ACTIVE := Color(0.82, 0.86, 0.82, 0.95)
const PERSONAL_ACTION_EAT := "eat"
const PERSONAL_ACTION_REST := "rest"
const PERSONAL_ACTION_TAKE_COVER := "take_cover"
const ZONE_MODE_ALL := "all_map"
const ZONE_MODE_WORK_ONLY := "work_zone_only"

@export var colonist_name: String = "Colonist"
@export var move_speed: float = 80.0
@export var work_range: float = 12.0
@export var trait_label: String = "Generalist"
@export var trait_job_type: String = ""
@export var trait_score_bonus: int = 0
@export var labor_stat: int = 1
@export var craft_stat: int = 1
@export var tech_stat: int = 1
@export var grit_stat: int = 1
@export var tool_label: String = "No tool"
@export var tool_job_type: String = ""
@export var tool_score_bonus: int = 0
@export var tool_speed_bonus: float = 0.0

var job_priorities: Dictionary = {
    "emergency": 1,
    "gather": 2,
    "haul": 3,
    "build": 2,
    "craft": 3,
    "research": 3,
    "defend": 0,
}

var current_task_id: int = -1
var current_task_reason: String = "Idle"
var current_task_phase: String = ""
var direct_order_task_id: int = -1
var work_progress: float = 0.0
var hunger_need: float = MAX_NEED_VALUE
var rest_need: float = MAX_NEED_VALUE
var safety_need: float = MAX_NEED_VALUE
var morale_need: float = MAX_NEED_VALUE
var personal_action_type: String = ""
var personal_action_progress: float = 0.0
var personal_action_duration: float = 0.0
var personal_action_target_position: Vector2 = Vector2.ZERO
var personal_action_target_path: NodePath = NodePath("")
var allowed_zone_mode: String = ZONE_MODE_ALL

@onready var name_label: Label = get_node_or_null("NameLabel") as Label
@onready var name_chip: Panel = get_node_or_null("NameChip") as Panel
@onready var danger_ring: Polygon2D = get_node_or_null("DangerRing") as Polygon2D
@onready var body: Polygon2D = get_node_or_null("Body") as Polygon2D
@onready var state_ring: Polygon2D = get_node_or_null("StateRing") as Polygon2D
@onready var sprite: Sprite2D = get_node_or_null("Sprite") as Sprite2D
@onready var warning_chip: Panel = get_node_or_null("WarningChip") as Panel
@onready var warning_label: Label = get_node_or_null("WarningLabel") as Label
@onready var task_chip: Panel = get_node_or_null("TaskChip") as Panel
@onready var task_label: Label = get_node_or_null("TaskLabel") as Label
@onready var work_progress_bar: ProgressBar = get_node_or_null("WorkProgressBar") as ProgressBar

func _ready() -> void:
    if name_label != null:
        name_label.text = colonist_name
    if sprite != null:
        sprite.texture = COLONIST_TEXTURE
        _fit_sprite_to_size(sprite, COLONIST_TEXTURE, COLONIST_SPRITE_SIZE)
    _refresh_progress_visuals()
    _refresh_state_visuals()

func _fit_sprite_to_size(target_sprite: Sprite2D, texture: Texture2D, max_size: Vector2) -> void:
    if target_sprite == null or texture == null:
        return
    var texture_size := texture.get_size()
    if texture_size.x <= 0.0 or texture_size.y <= 0.0:
        return
    var scale_factor := minf(max_size.x / texture_size.x, max_size.y / texture_size.y)
    target_sprite.scale = Vector2.ONE * scale_factor

func _process(delta: float) -> void:
    if not RunDirector.is_run_active:
        _refresh_progress_visuals()
        _refresh_state_visuals()
        return

    _update_needs(delta)

    if personal_action_type != "":
        _advance_personal_need_action(delta)
    elif current_task_id != -1 and _maybe_interrupt_for_urgent_need():
        pass
    elif current_task_id == -1:
        choose_task()
    else:
        _advance_work(delta)

    _refresh_progress_visuals()
    _refresh_state_visuals()

func choose_task() -> void:
    if _try_take_direct_order_task():
        return
    if _try_start_personal_need_action():
        return

    var best_task: TaskData = null
    var best_score: int = -999999

    for task in TaskManager.get_open_tasks():
        if not _is_task_allowed_by_zone(task):
            continue
        var priority := get_job_priority(task.job_type)
        if priority <= 0:
            continue
        var travel_cost := int(global_position.distance_to(task.target_position) / 80.0)
        var score: int = (40 - priority * 10) + task.base_priority * 5 - travel_cost
        score += _get_trait_score_bonus(task.job_type)
        score += _get_tool_score_bonus(task.job_type)
        score += _get_stat_score_bonus(task)
        score += _get_need_task_bonus(task)
        if score > best_score:
            best_task = task
            best_score = score

    if best_task == null:
        current_task_reason = _build_idle_reason()
        return

    var claimed: bool = TaskManager.claim_task(best_task.task_id, colonist_name)
    if not claimed:
        current_task_reason = "Idle: task lost to another colonist"
        return

    current_task_id = best_task.task_id
    current_task_phase = _get_start_phase(best_task)
    work_progress = 0.0
    current_task_reason = _build_task_selection_reason(best_task)

func _advance_work(delta: float) -> void:
    var task: TaskData = TaskManager.get_task_by_id(current_task_id) as TaskData
    if task == null:
        _reset_current_task_state("Idle: task disappeared")
        return
    if not _validate_task_target(task):
        return
    if not _can_continue_current_task(task):
        return

    if task.job_type == "haul":
        _advance_haul_task(task, delta)
        return

    if _move_toward_position(task.target_position, delta):
        current_task_reason = "Moving to %s (%s)" % [task.target_name, task.job_type]
        return

    if task.state == TaskManager.STATE_CLAIMED:
        TaskManager.start_task(task.task_id)

    work_progress += delta * _get_work_speed_multiplier(task)
    if work_progress < task.required_seconds:
        current_task_reason = "Working %s at %s" % [task.job_type, task.target_name]
        return

    _complete_current_task(task, "Completed %s at %s" % [task.job_type, task.target_name])

func get_job_priority(job_type: String) -> int:
    return int(job_priorities.get(job_type, 0))

func set_job_priority(job_type: String, value: int) -> void:
    job_priorities[job_type] = value

func configure_trait(label_text: String, focused_job_type: String, score_bonus: int) -> void:
    trait_label = label_text
    trait_job_type = focused_job_type
    trait_score_bonus = score_bonus

func configure_core_stats(labor: int, craft: int, tech: int, grit: int) -> void:
    labor_stat = maxi(labor, 1)
    craft_stat = maxi(craft, 1)
    tech_stat = maxi(tech, 1)
    grit_stat = maxi(grit, 1)

func configure_tool(label_text: String, focused_job_type: String, score_bonus: int, speed_bonus: float) -> void:
    tool_label = label_text
    tool_job_type = focused_job_type
    tool_score_bonus = maxi(score_bonus, 0)
    tool_speed_bonus = maxf(speed_bonus, 0.0)

func get_allowed_zone_mode() -> String:
    return allowed_zone_mode

func set_allowed_zone_mode(value: String) -> void:
    if value != ZONE_MODE_WORK_ONLY:
        allowed_zone_mode = ZONE_MODE_ALL
        return
    allowed_zone_mode = value

func get_zone_summary() -> String:
    if allowed_zone_mode == ZONE_MODE_WORK_ONLY:
        return "Work zone only"
    return "All map"

func reset_for_new_run(spawn_position: Vector2) -> void:
    global_position = spawn_position
    direct_order_task_id = -1
    allowed_zone_mode = ZONE_MODE_ALL
    _reset_needs()
    _clear_personal_need_action()
    _reset_current_task_state("Idle: awaiting designation")
    _refresh_progress_visuals()
    _refresh_state_visuals()

func set_direct_order_task(task_id: int) -> void:
    if current_task_id != -1 and current_task_id != task_id:
        TaskManager.reopen_task(current_task_id)
        _reset_current_task_state()

    direct_order_task_id = task_id
    current_task_reason = "Direct order queued"

func debug_status() -> String:
    if personal_action_type != "":
        return "%s (%.1fs)" % [current_task_reason, personal_action_progress]
    if current_task_id == -1:
        return current_task_reason
    if current_task_phase == "deliver":
        return current_task_reason
    return "%s (%.1fs)" % [current_task_reason, work_progress]

func get_debug_reason_summary() -> String:
    return current_task_reason

func get_roster_name() -> String:
    return "%s [%s]" % [colonist_name, trait_label]

func get_stat_summary() -> String:
    return "L%d C%d T%d G%d" % [labor_stat, craft_stat, tech_stat, grit_stat]

func get_need_summary() -> String:
    return "H%s R%s S%s M%s" % [
        _format_need_value(hunger_need),
        _format_need_value(rest_need),
        _format_need_value(safety_need),
        _format_need_value(morale_need),
    ]

func get_roster_need_values() -> Dictionary:
    return {
        "hunger": hunger_need,
        "rest": rest_need,
        "safety": safety_need,
        "morale": morale_need,
    }

func get_roster_task_summary() -> String:
    return debug_status()

func is_idle_for_debug() -> bool:
    return current_task_id == -1 and personal_action_type == "" and _get_active_direct_order_task() == null

func is_exposed_for_debug() -> bool:
    return RunDirector.is_run_active and _is_exposed_to_active_threat()

func has_critical_need_for_debug() -> bool:
    var critical_threshold := _get_need_critical_threshold()
    return (
        hunger_need <= critical_threshold
        or rest_need <= critical_threshold
        or safety_need <= critical_threshold
        or morale_need <= critical_threshold
    )

func get_debug_flag_summary() -> String:
    var flags: Array[String] = []
    if _get_active_direct_order_task() != null:
        flags.append("ORDER")
    if is_exposed_for_debug():
        flags.append("EXPOSED")
    if has_critical_need_for_debug():
        flags.append("CRITICAL")
    elif get_roster_warning_summary() != "Stable":
        flags.append("WARNING")
    if flags.is_empty():
        return "Stable"
    return " | ".join(flags)

func get_roster_warning_summary() -> String:
    var warnings: Array[String] = []
    var warning_threshold := _get_need_warning_threshold()
    var critical_threshold := _get_need_critical_threshold()

    _append_need_warning(warnings, "Hungry", hunger_need, warning_threshold, critical_threshold)
    _append_need_warning(warnings, "Tired", rest_need, warning_threshold, critical_threshold)
    _append_need_warning(warnings, "Unsafe", safety_need, warning_threshold, critical_threshold)
    _append_need_warning(warnings, "Low morale", morale_need, warning_threshold, critical_threshold)

    if warnings.is_empty():
        return "Stable"
    return ", ".join(warnings)

func get_tool_summary() -> String:
    if tool_job_type == "" or tool_label == "":
        return "Tool none"
    return "Tool %s" % tool_label

func get_save_data() -> Dictionary:
    return {
        "global_position": global_position,
        "job_priorities": job_priorities.duplicate(true),
        "current_task_id": current_task_id,
        "current_task_reason": current_task_reason,
        "current_task_phase": current_task_phase,
        "direct_order_task_id": direct_order_task_id,
        "work_progress": work_progress,
        "hunger_need": hunger_need,
        "rest_need": rest_need,
        "safety_need": safety_need,
        "morale_need": morale_need,
        "personal_action_type": personal_action_type,
        "personal_action_progress": personal_action_progress,
        "personal_action_duration": personal_action_duration,
        "personal_action_target_position": personal_action_target_position,
        "personal_action_target_path": personal_action_target_path,
        "allowed_zone_mode": allowed_zone_mode,
    }

func apply_save_data(data: Dictionary) -> void:
    global_position = data.get("global_position", global_position)
    var saved_priorities: Dictionary = data.get("job_priorities", {})
    for job_type in saved_priorities.keys():
        job_priorities[str(job_type)] = int(saved_priorities[job_type])
    current_task_id = int(data.get("current_task_id", -1))
    current_task_reason = str(data.get("current_task_reason", "Idle"))
    current_task_phase = str(data.get("current_task_phase", ""))
    direct_order_task_id = int(data.get("direct_order_task_id", -1))
    work_progress = float(data.get("work_progress", 0.0))
    hunger_need = float(data.get("hunger_need", MAX_NEED_VALUE))
    rest_need = float(data.get("rest_need", MAX_NEED_VALUE))
    safety_need = float(data.get("safety_need", MAX_NEED_VALUE))
    morale_need = float(data.get("morale_need", MAX_NEED_VALUE))
    personal_action_type = str(data.get("personal_action_type", ""))
    personal_action_progress = float(data.get("personal_action_progress", 0.0))
    personal_action_duration = float(data.get("personal_action_duration", 0.0))
    personal_action_target_position = data.get("personal_action_target_position", Vector2.ZERO)
    personal_action_target_path = NodePath(data.get("personal_action_target_path", NodePath("")))
    set_allowed_zone_mode(str(data.get("allowed_zone_mode", ZONE_MODE_ALL)))
    _refresh_progress_visuals()
    _refresh_state_visuals()

func _apply_world_completion(task: TaskData) -> void:
    if task.target_node_path == NodePath(""):
        return

    var target_node := get_node_or_null(task.target_node_path)
    if target_node is HarvestNode:
        var harvest_node := target_node as HarvestNode
        harvest_node.consume_harvest()
    elif task.job_type == "craft" and target_node != null and target_node.has_method("complete_craft_task"):
        target_node.call("complete_craft_task")
    elif target_node != null and target_node.has_method("mark_complete"):
        target_node.call("mark_complete")

func _advance_haul_task(task: TaskData, delta: float) -> void:
    if current_task_phase == "":
        current_task_phase = "pickup"

    if current_task_phase == "pickup":
        if _move_toward_position(task.target_position, delta):
            current_task_reason = "Moving to %s for haul pickup" % task.target_name
            return

        if task.state == TaskManager.STATE_CLAIMED:
            TaskManager.start_task(task.task_id)

        work_progress += delta * _get_work_speed_multiplier(task)
        if work_progress < task.required_seconds:
            current_task_reason = "Loading %s for %s" % [task.target_name, task.destination_name]
            return

        work_progress = 0.0
        current_task_phase = "deliver"
        current_task_reason = "Carrying %s to %s" % [task.target_name, task.destination_name]
        return

    if _move_toward_position(task.destination_position, delta):
        current_task_reason = "Carrying %s to %s" % [task.target_name, task.destination_name]
        return

    _complete_current_task(task, "Delivered %s to %s" % [task.target_name, task.destination_name])

func _get_start_phase(task: TaskData) -> String:
    if task.job_type == "haul":
        return "pickup"
    return "work"

func _get_trait_score_bonus(job_type: String) -> int:
    if trait_job_type == "" or trait_score_bonus <= 0:
        return 0
    if trait_job_type != job_type:
        return 0
    return trait_score_bonus

func _get_tool_score_bonus(job_type: String) -> int:
    if tool_job_type == "" or tool_score_bonus <= 0:
        return 0
    if tool_job_type != job_type:
        return 0
    return tool_score_bonus

func _get_stat_score_bonus(task: TaskData) -> int:
    var stat_name := _get_task_stat_focus(task)
    var stat_value := _get_core_stat(stat_name)
    return maxi(stat_value - 1, 0) * STAT_SCORE_PER_LEVEL

func _get_need_task_bonus(task: TaskData) -> int:
    var bonus := 0
    var warning_threshold := _get_need_warning_threshold()
    if hunger_need <= warning_threshold and (
        task.reward_resource == GameState.RESOURCE_FOOD
        or task.reward_resource == GameState.RESOURCE_MEALS
    ):
        bonus += 22 + int(warning_threshold - hunger_need)
    if safety_need <= warning_threshold and task.job_type == "emergency":
        bonus += 12 + int(warning_threshold - safety_need)
    return bonus

func _get_work_speed_multiplier(task: TaskData) -> float:
    var stat_name := _get_task_stat_focus(task)
    var stat_value := _get_core_stat(stat_name)
    var need_penalty := _get_need_speed_penalty()
    var research_bonus := GameState.get_research_task_speed_bonus(task.job_type)
    var tool_bonus := tool_speed_bonus if tool_job_type == task.job_type else 0.0
    var work_multiplier := 1.0 + maxf(float(stat_value - 1) * STAT_WORK_SPEED_STEP, 0.0) + research_bonus + tool_bonus - need_penalty
    if _is_exposed_to_active_threat():
        var storm_multiplier := float(GameState.run_config.get("storm_outdoor_work_speed_multiplier", 0.7))
        if task.job_type == "emergency":
            storm_multiplier = maxf(storm_multiplier, 0.85)
        work_multiplier *= storm_multiplier
    return maxf(
        0.35,
        work_multiplier
    )

func _build_task_selection_reason(task: TaskData) -> String:
    var trait_bonus := _get_trait_score_bonus(task.job_type)
    var tool_bonus := _get_tool_score_bonus(task.job_type)
    var stat_name := _get_task_stat_focus(task)
    var stat_bonus := _get_stat_score_bonus(task)
    var reason_bits: Array[String] = ["priority %d" % get_job_priority(task.job_type)]
    var need_bonus := _get_need_task_bonus(task)
    if stat_bonus > 0:
        reason_bits.append("%s %d bonus %d" % [
            stat_name.capitalize(),
            _get_core_stat(stat_name),
            stat_bonus,
        ])
    if trait_bonus > 0:
        reason_bits.append("%s bonus %d" % [trait_label, trait_bonus])
    if tool_bonus > 0:
        reason_bits.append("%s bonus %d" % [tool_label, tool_bonus])
    if need_bonus > 0:
        reason_bits.append("need bonus %d" % need_bonus)
    var reason_suffix := "%s scored best" % " + ".join(reason_bits)

    if task.job_type == "haul":
        return "Heading to %s to haul to %s because %s" % [
            task.target_name,
            task.destination_name,
            reason_suffix,
        ]

    return "Heading to %s because %s %s" % [
        task.target_name,
        task.job_type,
        reason_suffix,
    ]

func _get_task_stat_focus(task: TaskData) -> String:
    if task.stat_focus != "":
        return task.stat_focus

    match task.job_type:
        "gather", "haul":
            return "labor"
        "build", "craft":
            return "craft"
        "research":
            return "tech"
        "emergency", "defend":
            return "grit"
        _:
            return "labor"

func _get_core_stat(stat_name: String) -> int:
    match stat_name:
        "craft":
            return craft_stat
        "tech":
            return tech_stat
        "grit":
            return grit_stat
        _:
            return labor_stat

func _try_take_direct_order_task() -> bool:
    if direct_order_task_id == -1:
        return false

    var direct_task: TaskData = TaskManager.get_task_by_id(direct_order_task_id) as TaskData
    if direct_task == null:
        direct_order_task_id = -1
        current_task_reason = "Idle: direct order task missing"
        return false

    if direct_task.state == TaskManager.STATE_COMPLETE or direct_task.state == TaskManager.STATE_CANCELLED:
        direct_order_task_id = -1
        current_task_reason = "Idle: direct order task closed"
        return false

    if direct_task.state != TaskManager.STATE_OPEN:
        if direct_task.claimed_by != colonist_name:
            direct_order_task_id = -1
            current_task_reason = "Idle: direct order already claimed"
            return false
    else:
        var claimed: bool = TaskManager.claim_task(direct_task.task_id, colonist_name)
        if not claimed:
            current_task_reason = "Idle: direct order claim failed"
            return false

    current_task_id = direct_task.task_id
    current_task_phase = _get_start_phase(direct_task)
    work_progress = 0.0
    direct_order_task_id = -1
    current_task_reason = "Direct order: %s" % direct_task.target_name
    return true

func _move_toward_position(target_position: Vector2, delta: float) -> bool:
    if global_position.distance_to(target_position) <= work_range:
        return false

    global_position = global_position.move_toward(
        target_position,
        move_speed * _get_move_speed_multiplier() * delta
    )
    return true

func _validate_task_target(task: TaskData) -> bool:
    if task.target_node_path == NodePath(""):
        return true

    var target_node := get_node_or_null(task.target_node_path)
    if target_node != null:
        return true

    TaskManager.cancel_task(task.task_id, "target missing")
    _reset_current_task_state("Idle: task target missing")
    return false

func _can_continue_current_task(task: TaskData) -> bool:
    if task.state == TaskManager.STATE_COMPLETE or task.state == TaskManager.STATE_CANCELLED:
        _reset_current_task_state("Idle: task closed")
        return false
    if task.state == TaskManager.STATE_OPEN:
        _reset_current_task_state("Idle: task reopened")
        return false
    if task.claimed_by != "" and task.claimed_by != colonist_name:
        _reset_current_task_state("Idle: task reassigned")
        return false
    return true

func _complete_current_task(task: TaskData, completion_text: String) -> void:
    if not TaskManager.complete_task(task.task_id, colonist_name):
        _reset_current_task_state("Idle: completion failed")
        return

    if task.reward_resource != "":
        GameState.add_resource(task.reward_resource, task.reward_amount)
        _spawn_resource_feedback(task.reward_resource, task.reward_amount)
    _apply_world_completion(task)
    _reset_current_task_state(completion_text)

func _reset_current_task_state(reason: String = "") -> void:
    if reason != "":
        current_task_reason = reason
    current_task_id = -1
    current_task_phase = ""
    work_progress = 0.0

func _update_needs(delta: float) -> void:
    hunger_need = clampf(
        hunger_need - delta * float(GameState.run_config.get("colonist_hunger_decay_per_second", 0.75)),
        0.0,
        MAX_NEED_VALUE
    )

    var rest_decay_key := "colonist_rest_decay_idle_per_second"
    if current_task_id != -1:
        rest_decay_key = "colonist_rest_decay_work_per_second"
    rest_need = clampf(
        rest_need - delta * float(GameState.run_config.get(rest_decay_key, 0.45)),
        0.0,
        MAX_NEED_VALUE
    )

    if _is_exposed_to_active_threat():
        safety_need = clampf(
            safety_need - delta * float(GameState.run_config.get("colonist_safety_decay_crisis_per_second", 1.0)),
            0.0,
            MAX_NEED_VALUE
        )
    else:
        safety_need = minf(
            safety_need + delta * float(GameState.run_config.get("colonist_safety_recovery_per_second", 0.65)),
            MAX_NEED_VALUE
        )

    var morale_target := clampf((hunger_need + rest_need + safety_need) / 3.0, 0.0, MAX_NEED_VALUE)
    var morale_adjust := delta * float(GameState.run_config.get("colonist_morale_adjust_per_second", 6.0))
    morale_need = move_toward(morale_need, morale_target, morale_adjust)

func _reset_needs() -> void:
    hunger_need = MAX_NEED_VALUE
    rest_need = MAX_NEED_VALUE
    safety_need = MAX_NEED_VALUE
    morale_need = MAX_NEED_VALUE

func _maybe_interrupt_for_urgent_need() -> bool:
    var urgent_action := _get_critical_need_action()
    if urgent_action == "":
        return false

    var task := TaskManager.get_task_by_id(current_task_id) as TaskData
    if task != null and task.job_type == "emergency":
        return false

    TaskManager.reopen_task(current_task_id)
    _reset_current_task_state()
    _start_personal_need_action(urgent_action)
    return personal_action_type != ""

func _try_start_personal_need_action() -> bool:
    var urgent_action := _get_critical_need_action()
    if urgent_action == "":
        return false
    _start_personal_need_action(urgent_action)
    return personal_action_type != ""

func _get_critical_need_action() -> String:
    var critical_threshold := _get_need_critical_threshold()
    if hunger_need <= critical_threshold and GameState.get_total_edible_food() > 0:
        return PERSONAL_ACTION_EAT
    if rest_need <= critical_threshold and _find_nearest_completed_shelter() != null:
        return PERSONAL_ACTION_REST
    if safety_need <= critical_threshold and RunDirector.active_crisis_id != "" and _find_nearest_completed_shelter() != null:
        return PERSONAL_ACTION_TAKE_COVER
    return ""

func _start_personal_need_action(action_type: String) -> void:
    personal_action_type = action_type
    personal_action_progress = 0.0
    personal_action_target_position = global_position
    personal_action_target_path = NodePath("")

    match action_type:
        PERSONAL_ACTION_EAT:
            personal_action_duration = float(GameState.run_config.get("colonist_eat_seconds", 2.0))
            current_task_reason = "Critical hunger: eating from stores"
        PERSONAL_ACTION_REST:
            var shelter := _find_nearest_completed_shelter()
            if shelter == null:
                _clear_personal_need_action("Exhausted: no shelter built")
                return
            personal_action_duration = float(GameState.run_config.get("colonist_rest_seconds", 4.0))
            personal_action_target_position = shelter.global_position
            personal_action_target_path = shelter.get_path()
            current_task_reason = "Exhausted: heading to shelter"
        PERSONAL_ACTION_TAKE_COVER:
            var safe_shelter := _find_nearest_completed_shelter()
            if safe_shelter == null:
                _clear_personal_need_action("Unsafe: no shelter available")
                return
            personal_action_duration = float(GameState.run_config.get("colonist_take_cover_seconds", 2.5))
            personal_action_target_position = safe_shelter.global_position
            personal_action_target_path = safe_shelter.get_path()
            current_task_reason = "Unsafe: taking cover in shelter"
        _:
            _clear_personal_need_action()

func _advance_personal_need_action(delta: float) -> void:
    if personal_action_type == "":
        return

    if personal_action_target_path != NodePath(""):
        var target_node := get_node_or_null(personal_action_target_path) as Node2D
        if target_node == null:
            _clear_personal_need_action("Idle: recovery target missing")
            return
        personal_action_target_position = target_node.global_position
        if _move_toward_position(personal_action_target_position, delta):
            current_task_reason = _build_personal_action_move_reason()
            return

    personal_action_progress += delta
    if personal_action_progress < personal_action_duration:
        current_task_reason = _build_personal_action_progress_reason()
        return

    _complete_personal_need_action()

func _complete_personal_need_action() -> void:
    match personal_action_type:
        PERSONAL_ACTION_EAT:
            var food_type := GameState.consume_personal_food()
            if food_type == "":
                _clear_personal_need_action("Hungry: ration used by someone else")
                return
            if food_type == GameState.RESOURCE_MEALS:
                hunger_need = minf(hunger_need + 90.0, MAX_NEED_VALUE)
                morale_need = minf(morale_need + 14.0, MAX_NEED_VALUE)
                safety_need = minf(safety_need + 6.0, MAX_NEED_VALUE)
                _clear_personal_need_action("Ate a hot meal")
                return
            hunger_need = minf(hunger_need + 60.0, MAX_NEED_VALUE)
            morale_need = minf(morale_need + 4.0, MAX_NEED_VALUE)
            _clear_personal_need_action("Ate a ration")
        PERSONAL_ACTION_REST:
            rest_need = minf(rest_need + 70.0, MAX_NEED_VALUE)
            safety_need = minf(safety_need + 10.0, MAX_NEED_VALUE)
            morale_need = minf(morale_need + 10.0, MAX_NEED_VALUE)
            _clear_personal_need_action("Recovered in shelter")
        PERSONAL_ACTION_TAKE_COVER:
            safety_need = minf(safety_need + 65.0, MAX_NEED_VALUE)
            rest_need = minf(rest_need + 8.0, MAX_NEED_VALUE)
            morale_need = minf(morale_need + 8.0, MAX_NEED_VALUE)
            _clear_personal_need_action("Recovered safety in shelter")
        _:
            _clear_personal_need_action()

func _clear_personal_need_action(reason: String = "") -> void:
    personal_action_type = ""
    personal_action_progress = 0.0
    personal_action_duration = 0.0
    personal_action_target_position = Vector2.ZERO
    personal_action_target_path = NodePath("")
    if reason != "":
        current_task_reason = reason

func _is_personal_shelter_action_active() -> bool:
    return personal_action_type == PERSONAL_ACTION_REST or personal_action_type == PERSONAL_ACTION_TAKE_COVER

func _find_nearest_completed_shelter() -> Node2D:
    var best_shelter: Node2D = null
    var best_distance := INF

    for node in get_tree().get_nodes_in_group("shelters"):
        if not (node is Node2D):
            continue
        var shelter := node as Node2D
        var distance := global_position.distance_to(shelter.global_position)
        if distance < best_distance:
            best_distance = distance
            best_shelter = shelter

    return best_shelter

func _build_personal_action_move_reason() -> String:
    match personal_action_type:
        PERSONAL_ACTION_REST:
            return "Moving to shelter to recover rest"
        PERSONAL_ACTION_TAKE_COVER:
            return "Moving to shelter to recover safety"
        _:
            return current_task_reason

func _build_personal_action_progress_reason() -> String:
    match personal_action_type:
        PERSONAL_ACTION_EAT:
            return "Eating a ration"
        PERSONAL_ACTION_REST:
            return "Resting in shelter"
        PERSONAL_ACTION_TAKE_COVER:
            return "Taking cover in shelter"
        _:
            return current_task_reason

func _build_idle_reason() -> String:
    var critical_threshold := _get_need_critical_threshold()
    if hunger_need <= critical_threshold and GameState.get_total_edible_food() <= 0:
        return "Idle: hungry, no ration available"
    if rest_need <= critical_threshold and _find_nearest_completed_shelter() == null:
        return "Idle: exhausted, build a shelter"
    if safety_need <= critical_threshold and RunDirector.active_crisis_id != "":
        if _find_nearest_completed_shelter() == null:
            return "Idle: unsafe outside, build a shelter"
        return "Idle: unsafe outside, take cover"
    if allowed_zone_mode == ZONE_MODE_WORK_ONLY and _has_open_task_outside_zone():
        return "Idle: no task inside work zone"
    return "Idle: no designated task"

func _get_move_speed_multiplier() -> float:
    var move_multiplier := 1.0
    if _is_exposed_to_active_threat():
        move_multiplier *= float(GameState.run_config.get("storm_outdoor_move_speed_multiplier", 0.72))
    return maxf(move_multiplier, 0.35)

func _is_exposed_to_active_threat() -> bool:
    return RunDirector.active_crisis_id != "" and not _is_protected_from_active_threat()

func _is_protected_from_active_threat() -> bool:
    if RunDirector.active_crisis_id == "":
        return false

    var shelter := _find_nearest_completed_shelter()
    if shelter == null:
        return false

    var shelter_radius := maxf(float(GameState.run_config.get("storm_shelter_radius", 54.0)), work_range)
    return global_position.distance_to(shelter.global_position) <= shelter_radius

func _get_need_speed_penalty() -> float:
    var penalty := 0.0
    if hunger_need <= _get_need_warning_threshold():
        penalty += 0.12
    if rest_need <= _get_need_warning_threshold():
        penalty += 0.12
    if safety_need <= _get_need_warning_threshold():
        penalty += 0.08
    return minf(penalty, 0.45)

func _get_need_warning_threshold() -> float:
    return float(GameState.run_config.get("colonist_need_warning_threshold", 45.0))

func _get_need_critical_threshold() -> float:
    return float(GameState.run_config.get("colonist_need_critical_threshold", 18.0))

func _format_need_value(need_value: float) -> String:
    var suffix := ""
    if need_value <= _get_need_critical_threshold():
        suffix = "!"
    elif need_value <= _get_need_warning_threshold():
        suffix = "~"
    return "%d%s" % [int(round(need_value)), suffix]

func _append_need_warning(warnings: Array[String], label_text: String, need_value: float, warning_threshold: float, critical_threshold: float) -> void:
    if need_value <= critical_threshold:
        warnings.append("%s!" % label_text)
    elif need_value <= warning_threshold:
        warnings.append(label_text)

func _refresh_progress_visuals() -> void:
    if work_progress_bar == null:
        return

    var progress_ratio := _get_visible_progress_ratio()
    work_progress_bar.visible = progress_ratio >= 0.0
    if not work_progress_bar.visible:
        work_progress_bar.value = 0.0
        return

    work_progress_bar.value = clampf(progress_ratio * 100.0, 0.0, 100.0)

func _get_visible_progress_ratio() -> float:
    if not RunDirector.is_run_active:
        return -1.0

    if personal_action_type != "" and personal_action_duration > 0.0 and personal_action_progress > 0.0:
        return personal_action_progress / personal_action_duration

    if current_task_id == -1 or current_task_phase == "deliver" or work_progress <= 0.0:
        return -1.0

    var task := TaskManager.get_task_by_id(current_task_id) as TaskData
    if task == null or task.required_seconds <= 0.0:
        return -1.0

    return work_progress / task.required_seconds

func _refresh_state_visuals() -> void:
    var visual_state := _get_visual_state()
    var body_color := BODY_COLOR_IDLE
    var ring_color := RING_COLOR_IDLE

    match visual_state:
        STATE_MOVING:
            body_color = BODY_COLOR_MOVING
            ring_color = RING_COLOR_MOVING
        STATE_WORKING:
            body_color = BODY_COLOR_WORKING
            ring_color = RING_COLOR_WORKING
        STATE_RECOVERING:
            body_color = BODY_COLOR_RECOVERING
            ring_color = RING_COLOR_RECOVERING

    if body != null:
        body.color = body_color
    if sprite != null:
        sprite.modulate = body_color
    if state_ring != null:
        state_ring.color = ring_color
    _refresh_danger_visuals()
    _refresh_warning_visuals()
    _refresh_task_visuals()
    _refresh_name_visuals(visual_state)

func _refresh_name_visuals(visual_state: String) -> void:
    if name_label == null:
        return

    name_label.visible = _can_show_world_name()
    _refresh_chip_visibility(name_chip, name_label.visible)
    if not name_label.visible:
        return

    name_label.modulate = Color(1.0, 1.0, 1.0, 1.0) if visual_state != STATE_IDLE else Color(0.92, 0.96, 1.0, 0.96)

func _can_show_world_name() -> bool:
    if not RunDirector.is_run_active:
        return false
    if _get_active_direct_order_task() != null:
        return true
    if task_label != null and task_label.visible:
        return true
    if warning_label != null and warning_label.visible:
        return true
    return _should_show_danger_ring()

func _refresh_danger_visuals() -> void:
    if danger_ring == null:
        return

    var is_exposed := _should_show_danger_ring()
    danger_ring.visible = is_exposed
    if not is_exposed:
        return

    var pulse := 0.16 + 0.18 * (0.5 + 0.5 * sin(Time.get_ticks_msec() / 180.0))
    danger_ring.color = DANGER_RING_COLOR
    danger_ring.color.a = pulse

func _refresh_task_visuals() -> void:
    if task_label == null:
        return

    var task_text := _get_world_task_text()
    task_label.visible = not task_text.is_empty()
    _refresh_chip_visibility(task_chip, task_label.visible)
    if not task_label.visible:
        return

    task_label.text = task_text
    task_label.modulate = TASK_LABEL_ACTIVE

func _refresh_warning_visuals() -> void:
    if warning_label == null:
        return

    if not _can_show_world_warning():
        warning_label.visible = false
        _refresh_chip_visibility(warning_chip, false)
        return

    var warning_text := _get_world_warning_text()
    warning_label.visible = not warning_text.is_empty()
    _refresh_chip_visibility(warning_chip, warning_label.visible)
    if not warning_label.visible:
        return

    warning_label.text = warning_text
    warning_label.modulate = WARNING_COLOR_CRITICAL if _has_critical_world_warning() else WARNING_COLOR_WARNING

func _refresh_chip_visibility(chip: Control, is_visible: bool) -> void:
    if chip == null:
        return
    chip.visible = is_visible

func _get_visual_state() -> String:
    if not RunDirector.is_run_active:
        return STATE_IDLE

    if personal_action_type != "":
        if _is_moving_to_position(personal_action_target_position):
            return STATE_MOVING
        return STATE_RECOVERING

    if current_task_id == -1:
        return STATE_IDLE

    var task := TaskManager.get_task_by_id(current_task_id) as TaskData
    if task == null:
        return STATE_IDLE

    var target_position := task.target_position
    if task.job_type == "haul" and current_task_phase == "deliver":
        target_position = task.destination_position

    if _is_moving_to_position(target_position):
        return STATE_MOVING
    return STATE_WORKING

func _get_world_task_text() -> String:
    if not RunDirector.is_run_active:
        return ""

    if personal_action_type != "":
        match personal_action_type:
            PERSONAL_ACTION_EAT:
                return "EAT"
            PERSONAL_ACTION_REST:
                return "REST"
            PERSONAL_ACTION_TAKE_COVER:
                return "COVER"
            _:
                return ""

    if _get_active_direct_order_task() != null:
        return "ORDER"

    if current_task_id == -1:
        return ""

    var task := TaskManager.get_task_by_id(current_task_id) as TaskData
    if task == null:
        return ""

    if task.job_type == "haul" and current_task_phase == "deliver":
        return "DELIVER"

    match task.job_type:
        "gather":
            return "GATHER"
        "haul":
            return "HAUL"
        "build":
            return "BUILD"
        "craft":
            return "COOK"
        "research":
            return "DATA"
        "emergency":
            return "REPAIR"
        "defend":
            return "DEFEND"
        _:
            return task.job_type.to_upper()

func _get_world_warning_text() -> String:
    var critical_threshold := _get_need_critical_threshold()
    var warning_threshold := _get_need_warning_threshold()

    if _is_exposed_to_active_threat() and safety_need <= critical_threshold:
        return "Unsafe!"
    if hunger_need <= critical_threshold:
        return "Hungry!"
    if rest_need <= critical_threshold:
        return "Exhausted!"
    if safety_need <= critical_threshold:
        return "Unsafe!"
    if morale_need <= critical_threshold:
        return "Shaken!"

    if _is_exposed_to_active_threat() and safety_need <= warning_threshold:
        return "Exposed"
    if hunger_need <= warning_threshold:
        return "Hungry"
    if rest_need <= warning_threshold:
        return "Tired"
    if safety_need <= warning_threshold:
        return "Unsafe"
    if morale_need <= warning_threshold:
        return "Low morale"
    return ""

func _get_active_direct_order_task() -> TaskData:
    if direct_order_task_id == -1:
        return null

    var direct_task := TaskManager.get_task_by_id(direct_order_task_id) as TaskData
    if direct_task == null:
        return null
    if direct_task.state == TaskManager.STATE_COMPLETE or direct_task.state == TaskManager.STATE_CANCELLED:
        return null
    if direct_task.state != TaskManager.STATE_OPEN and direct_task.claimed_by != colonist_name:
        return null
    return direct_task

func _has_critical_world_warning() -> bool:
    var critical_threshold := _get_need_critical_threshold()
    return (
        hunger_need <= critical_threshold
        or rest_need <= critical_threshold
        or safety_need <= critical_threshold
        or morale_need <= critical_threshold
    )

func _can_show_world_warning() -> bool:
    return RunDirector.is_run_active

func _should_show_danger_ring() -> bool:
    return RunDirector.is_run_active and _is_exposed_to_active_threat()

func _is_moving_to_position(target_position: Vector2) -> bool:
    return global_position.distance_to(target_position) > work_range

func _spawn_resource_feedback(resource_id: String, amount: int) -> void:
    if amount <= 0:
        return

    var floating_text = FLOATING_TEXT_SCENE.instantiate()
    if floating_text == null:
        return

    var parent_node := get_parent()
    if parent_node == null:
        return

    parent_node.add_child(floating_text)
    if floating_text is Node2D:
        var floating_text_node := floating_text as Node2D
        floating_text_node.position = global_position + Vector2(0.0, -28.0)
    if floating_text.has_method("configure"):
        floating_text.call(
            "configure",
            _build_resource_feedback_text(resource_id, amount),
            _get_resource_feedback_color(resource_id)
        )

func _build_resource_feedback_text(resource_id: String, amount: int) -> String:
    return "+%d %s" % [amount, resource_id.capitalize()]

func _get_resource_feedback_color(resource_id: String) -> Color:
    match resource_id:
        GameState.RESOURCE_FOOD:
            return Color(0.86, 0.95, 0.67, 1.0)
        GameState.RESOURCE_MEALS:
            return Color(0.99, 0.81, 0.62, 1.0)
        GameState.RESOURCE_DATA:
            return Color(0.66, 0.89, 0.93, 1.0)
        "wood":
            return Color(0.91, 0.84, 0.65, 1.0)
        "scrap":
            return Color(0.82, 0.87, 0.89, 1.0)
        _:
            return Color(0.96, 0.94, 0.86, 1.0)

func _is_task_allowed_by_zone(task: TaskData) -> bool:
    if allowed_zone_mode != ZONE_MODE_WORK_ONLY:
        return true
    if task.job_type == "emergency":
        return true

    var work_zone := _get_work_zone()
    if work_zone == null:
        return true
    return work_zone.contains_point(task.target_position)

func _has_open_task_outside_zone() -> bool:
    var has_restricted_task := false
    for task in TaskManager.get_open_tasks():
        if task.job_type == "emergency":
            continue
        has_restricted_task = true
        if _is_task_allowed_by_zone(task):
            return false
    return has_restricted_task

func _get_work_zone() -> WorkZone:
    for node in get_tree().get_nodes_in_group("work_zones"):
        if node is WorkZone:
            return node as WorkZone
    return null
