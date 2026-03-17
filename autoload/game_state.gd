extends Node
class_name GameStateService

const META_SAVE_PATH := "user://meta_progression.save"
const UPGRADE_FIELD_RATIONS := "field_rations"
const UPGRADE_SALVAGE_PACKS := "salvage_packs"
const UPGRADE_BEACON_SCHEMATICS := "beacon_schematics"
const RESOURCE_FOOD := "food"
const RESOURCE_MEALS := "meals"
const RESOURCE_DATA := "data"
const UPGRADE_ORDER := [
	UPGRADE_FIELD_RATIONS,
	UPGRADE_SALVAGE_PACKS,
	UPGRADE_BEACON_SCHEMATICS,
]
const RESEARCH_BUILD_KITS := "build_kits"
const RESEARCH_EMERGENCY_DRILLS := "emergency_drills"
const RESEARCH_ORDER := [
	RESEARCH_BUILD_KITS,
	RESEARCH_EMERGENCY_DRILLS,
]
const UPGRADE_DEFS := {
	UPGRADE_FIELD_RATIONS: {
		"label": "Field Rations",
		"cost": 1,
		"description": "Future runs start with +2 food.",
		"starting_food_bonus": 2,
	},
	UPGRADE_SALVAGE_PACKS: {
		"label": "Salvage Packs",
		"cost": 1,
		"description": "Future runs start with +2 scrap.",
		"starting_scrap_bonus": 2,
	},
	UPGRADE_BEACON_SCHEMATICS: {
		"label": "Beacon Schematics",
		"cost": 2,
		"description": "Requires Field Rations and Salvage Packs. Future runs start with +2 wood.",
		"starting_wood_bonus": 2,
		"prerequisites": [UPGRADE_FIELD_RATIONS, UPGRADE_SALVAGE_PACKS],
	},
}
const RESEARCH_DEFS := {
	RESEARCH_BUILD_KITS: {
		"label": "Build Kits",
		"cost": 2,
		"description": "Build and craft work +25% speed this run.",
		"speed_bonus": 0.25,
		"speed_bonus_jobs": ["build", "craft"],
	},
	RESEARCH_EMERGENCY_DRILLS: {
		"label": "Emergency Drills",
		"cost": 2,
		"description": "Emergency work +25% speed this run.",
		"speed_bonus": 0.25,
		"speed_bonus_jobs": ["emergency"],
	},
}

var run_config: Dictionary = {}
var archive_points: int = 0
var resources: Dictionary = {}
var upgrades: Dictionary = {}
var run_research: Dictionary = {}

func _ready() -> void:
	run_config = _load_json("res://data/run_config.json")
	_load_meta_state()
	reset_run()

func reset_run() -> void:
	run_research = {}
	resources = {
		RESOURCE_FOOD: int(run_config.get("starting_food", 6)) + get_starting_resource_bonus(RESOURCE_FOOD),
		RESOURCE_MEALS: 0,
		RESOURCE_DATA: 0,
		"wood": get_starting_resource_bonus("wood"),
		"scrap": get_starting_resource_bonus("scrap"),
	}

func get_run_save_data() -> Dictionary:
	return {
		"resources": resources.duplicate(true),
		"run_research": run_research.duplicate(true),
		"archive_points": archive_points,
		"upgrades": upgrades.duplicate(true),
	}

func load_run_save_data(data: Dictionary) -> void:
	archive_points = maxi(int(data.get("archive_points", archive_points)), 0)
	var saved_upgrades: Dictionary = data.get("upgrades", {})
	upgrades = _sanitize_saved_upgrades(saved_upgrades) if typeof(saved_upgrades) == TYPE_DICTIONARY else {}
	var saved_resources: Dictionary = data.get("resources", {})
	if typeof(saved_resources) == TYPE_DICTIONARY:
		resources = _sanitize_saved_resources(saved_resources)
	var saved_research: Dictionary = data.get("run_research", {})
	run_research = _sanitize_saved_research(saved_research) if typeof(saved_research) == TYPE_DICTIONARY else {}
	_save_meta_state()

func add_resource(resource_id: String, amount: int) -> void:
	resources[resource_id] = int(resources.get(resource_id, 0)) + amount

func consume_resource(resource_id: String, amount: int) -> bool:
	var current := int(resources.get(resource_id, 0))
	if current < amount:
		return false
	resources[resource_id] = current - amount
	return true

func get_resource(resource_id: String) -> int:
	return int(resources.get(resource_id, 0))

func get_total_edible_food() -> int:
	return get_resource(RESOURCE_FOOD) + get_resource(RESOURCE_MEALS)

func consume_edible_food(amount: int = 1) -> bool:
	if get_total_edible_food() < amount:
		return false

	var remaining := amount
	var stored_meals := get_resource(RESOURCE_MEALS)
	if stored_meals > 0:
		var meals_used := mini(stored_meals, remaining)
		resources[RESOURCE_MEALS] = stored_meals - meals_used
		remaining -= meals_used

	if remaining > 0:
		resources[RESOURCE_FOOD] = get_resource(RESOURCE_FOOD) - remaining

	return true

func consume_colony_food(amount: int = 1) -> bool:
	if get_total_edible_food() < amount:
		return false

	var remaining := amount
	var stored_food := get_resource(RESOURCE_FOOD)
	if stored_food > 0:
		var food_used := mini(stored_food, remaining)
		resources[RESOURCE_FOOD] = stored_food - food_used
		remaining -= food_used

	if remaining > 0:
		resources[RESOURCE_MEALS] = get_resource(RESOURCE_MEALS) - remaining

	return true

func consume_personal_food() -> String:
	if get_resource(RESOURCE_MEALS) > 0:
		resources[RESOURCE_MEALS] = get_resource(RESOURCE_MEALS) - 1
		return RESOURCE_MEALS
	if get_resource(RESOURCE_FOOD) > 0:
		resources[RESOURCE_FOOD] = get_resource(RESOURCE_FOOD) - 1
		return RESOURCE_FOOD
	return ""

func add_archive_points(amount: int) -> void:
	archive_points = maxi(archive_points + amount, 0)
	_save_meta_state()

func get_upgrade_level(upgrade_id: String) -> int:
	return int(upgrades.get(upgrade_id, 0))

func has_upgrade(upgrade_id: String) -> bool:
	return get_upgrade_level(upgrade_id) > 0

func get_upgrade_ids() -> Array[String]:
	return _duplicate_string_array(UPGRADE_ORDER)

func can_buy_upgrade(upgrade_id: String) -> bool:
	var upgrade_def := _get_upgrade_def(upgrade_id)
	if upgrade_def.is_empty():
		return false
	if RunDirector.is_run_active:
		return false
	if has_upgrade(upgrade_id):
		return false
	if not are_upgrade_prerequisites_met(upgrade_id):
		return false
	return archive_points >= int(upgrade_def.get("cost", 999))

func buy_upgrade(upgrade_id: String) -> bool:
	if not can_buy_upgrade(upgrade_id):
		return false

	var upgrade_def := _get_upgrade_def(upgrade_id)
	archive_points -= int(upgrade_def.get("cost", 0))
	upgrades[upgrade_id] = 1
	_save_meta_state()
	return true

func get_upgrade_label(upgrade_id: String) -> String:
	var upgrade_def := _get_upgrade_def(upgrade_id)
	return str(upgrade_def.get("label", upgrade_id))

func get_upgrade_description(upgrade_id: String) -> String:
	var upgrade_def := _get_upgrade_def(upgrade_id)
	return str(upgrade_def.get("description", ""))

func get_upgrade_cost(upgrade_id: String) -> int:
	var upgrade_def := _get_upgrade_def(upgrade_id)
	return int(upgrade_def.get("cost", 0))

func get_upgrade_prerequisites(upgrade_id: String) -> Array[String]:
	var upgrade_def := _get_upgrade_def(upgrade_id)
	var prerequisites: Array = upgrade_def.get("prerequisites", [])
	var prerequisite_ids: Array[String] = []
	for prerequisite in prerequisites:
		prerequisite_ids.append(str(prerequisite))
	return prerequisite_ids

func are_upgrade_prerequisites_met(upgrade_id: String) -> bool:
	for prerequisite_id in get_upgrade_prerequisites(upgrade_id):
		if not has_upgrade(prerequisite_id):
			return false
	return true

func get_starting_resource_bonus(resource_id: String) -> int:
	var bonus := 0
	for upgrade_id in UPGRADE_ORDER:
		if not has_upgrade(upgrade_id):
			continue
		var upgrade_def := _get_upgrade_def(upgrade_id)
		match resource_id:
			RESOURCE_FOOD:
				bonus += int(upgrade_def.get("starting_food_bonus", 0))
			"wood":
				bonus += int(upgrade_def.get("starting_wood_bonus", 0))
			"scrap":
				bonus += int(upgrade_def.get("starting_scrap_bonus", 0))
	return bonus

func get_starting_food_bonus() -> int:
	return get_starting_resource_bonus(RESOURCE_FOOD)

func get_research_ids() -> Array[String]:
	return _duplicate_string_array(RESEARCH_ORDER)

func is_research_unlocked(research_id: String) -> bool:
	return bool(run_research.get(research_id, false))

func get_research_label(research_id: String) -> String:
	var research_def: Dictionary = RESEARCH_DEFS.get(research_id, {})
	return str(research_def.get("label", research_id))

func get_research_description(research_id: String) -> String:
	var research_def: Dictionary = RESEARCH_DEFS.get(research_id, {})
	return str(research_def.get("description", ""))

func get_research_cost(research_id: String) -> int:
	var research_def: Dictionary = RESEARCH_DEFS.get(research_id, {})
	return int(research_def.get("cost", 0))

func can_unlock_research(research_id: String) -> bool:
	var research_def: Dictionary = RESEARCH_DEFS.get(research_id, {})
	if research_def.is_empty():
		return false
	if not RunDirector.is_run_active:
		return false
	if is_research_unlocked(research_id):
		return false
	return get_resource(RESOURCE_DATA) >= get_research_cost(research_id)

func unlock_research(research_id: String) -> bool:
	if not can_unlock_research(research_id):
		return false
	if not consume_resource(RESOURCE_DATA, get_research_cost(research_id)):
		return false
	run_research[research_id] = true
	return true

func get_research_task_speed_bonus(job_type: String) -> float:
	var bonus := 0.0
	for research_id in RESEARCH_ORDER:
		if not is_research_unlocked(research_id):
			continue
		var research_def: Dictionary = RESEARCH_DEFS.get(research_id, {})
		var jobs: Array = research_def.get("speed_bonus_jobs", [])
		if jobs.has(job_type):
			bonus += float(research_def.get("speed_bonus", 0.0))
	return bonus

func _load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) == TYPE_DICTIONARY:
		return parsed
	return {}

func _load_meta_state() -> void:
	archive_points = 0
	upgrades = {}

	if not FileAccess.file_exists(META_SAVE_PATH):
		return

	var file := FileAccess.open(META_SAVE_PATH, FileAccess.READ)
	if file == null:
		return

	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return

	archive_points = maxi(int(parsed.get("archive_points", 0)), 0)
	var saved_upgrades: Dictionary = parsed.get("upgrades", {})
	if typeof(saved_upgrades) == TYPE_DICTIONARY:
		upgrades = _sanitize_saved_upgrades(saved_upgrades)

func _save_meta_state() -> void:
	var file := FileAccess.open(META_SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return

	var payload: Dictionary = {
		"archive_points": archive_points,
		"upgrades": upgrades,
	}
	file.store_string(JSON.stringify(payload))

func _get_upgrade_def(upgrade_id: String) -> Dictionary:
	return UPGRADE_DEFS.get(upgrade_id, {})

func _sanitize_saved_upgrades(saved_upgrades: Dictionary) -> Dictionary:
	var sanitized_upgrades: Dictionary = {}
	for upgrade_id in UPGRADE_ORDER:
		var raw_value = saved_upgrades.get(upgrade_id, 0)
		sanitized_upgrades[upgrade_id] = maxi(int(raw_value), 0)
	return sanitized_upgrades

func _sanitize_saved_resources(saved_resources: Dictionary) -> Dictionary:
	var sanitized_resources := {
		RESOURCE_FOOD: 0,
		RESOURCE_MEALS: 0,
		RESOURCE_DATA: 0,
		"wood": 0,
		"scrap": 0,
	}
	for resource_id in sanitized_resources.keys():
		sanitized_resources[resource_id] = maxi(int(saved_resources.get(resource_id, 0)), 0)
	return sanitized_resources

func _sanitize_saved_research(saved_research: Dictionary) -> Dictionary:
	var sanitized_research: Dictionary = {}
	for research_id in RESEARCH_ORDER:
		sanitized_research[research_id] = bool(saved_research.get(research_id, false))
	return sanitized_research

func _duplicate_string_array(source: Array) -> Array[String]:
	var result: Array[String] = []
	for value in source:
		result.append(str(value))
	return result
