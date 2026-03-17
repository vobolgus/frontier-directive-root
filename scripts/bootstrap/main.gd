extends Node2D

const COLONIST_SCENE := preload("res://scenes/entities/Colonist.tscn")
const RUN_SAVE_PATH := "user://run_snapshot.save"
const ALL_JOB_TYPES := ["emergency", "gather", "haul", "build", "craft", "research", "defend"]
const BASE_PRIORITY_PROFILE := {
    "emergency": 0,
    "gather": 0,
    "haul": 0,
    "build": 0,
    "craft": 0,
    "research": 3,
    "defend": 0,
}

@onready var world: WorldController = $World as WorldController
@onready var hud: HUD = $HUD as HUD

var colonists: Array[Colonist] = []
var colonist_spawn_positions: Array[Vector2] = []
var colonist_priority_profiles: Array[Dictionary] = []
var colonist_trait_profiles: Array[Dictionary] = []
var colonist_stat_profiles: Array[Dictionary] = []
var colonist_tool_profiles: Array[Dictionary] = []

func _ready() -> void:
    _spawn_starting_colonists()
    hud.bind_colonists(colonists)
    hud.bind_world(world)
    hud.direct_order_requested.connect(world.arm_direct_order_for_colonist)
    hud.priority_preset_requested.connect(_on_priority_preset_requested)
    if not EventBus.run_started.is_connected(_on_run_started):
        EventBus.run_started.connect(_on_run_started)

func _process(_delta: float) -> void:
    var lines: Array[String] = []
    for colonist in colonists:
        lines.append("%s | %s | %s | Zone %s - %s" % [
            colonist.get_roster_name(),
            colonist.get_stat_summary(),
            "%s | %s" % [colonist.get_need_summary(), colonist.get_tool_summary()],
            colonist.get_zone_summary(),
            colonist.debug_status()
        ])
    hud.set_colonist_lines(lines)
    hud.set_world_lines(
        world.get_directive_text(),
        world.get_action_text(),
        world.get_selection_text()
    )
    hud.set_milestone_line(world.get_milestone_text())
    hud.set_direct_order_status(
        world.get_direct_order_colonist_name(),
        world.is_direct_order_armed()
    )

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F5:
        _save_run_snapshot()
        return

    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F9:
        _load_run_snapshot()
        return

    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
        if not RunDirector.is_run_active:
            RunDirector.start_run()

func _spawn_starting_colonists() -> void:
    var names := ["Avery", "Mika", "Tess"]
    var spawn_names := ["ColonistSpawnA", "ColonistSpawnB", "ColonistSpawnC"]
    colonist_priority_profiles = [
        {"gather": 1, "haul": 3, "build": 2, "research": 4, "emergency": 1},
        {"gather": 2, "haul": 1, "build": 3, "research": 4, "emergency": 1},
        {"gather": 3, "haul": 2, "build": 1, "research": 2, "emergency": 1},
    ]
    colonist_trait_profiles = [
        {"label": "Forager", "job_type": "gather", "score_bonus": 12},
        {"label": "Mule", "job_type": "haul", "score_bonus": 12},
        {"label": "Builder", "job_type": "build", "score_bonus": 12},
    ]
    colonist_stat_profiles = [
        {"labor": 3, "craft": 1, "tech": 1, "grit": 2},
        {"labor": 2, "craft": 1, "tech": 1, "grit": 3},
        {"labor": 1, "craft": 3, "tech": 2, "grit": 1},
    ]
    colonist_tool_profiles = [
        {"label": "Field Knife", "job_type": "gather", "score_bonus": 8, "speed_bonus": 0.10},
        {"label": "Pack Frame", "job_type": "haul", "score_bonus": 8, "speed_bonus": 0.10},
        {"label": "Builder Rig", "job_type": "build", "score_bonus": 8, "speed_bonus": 0.10},
    ]

    for index in range(names.size()):
        var colonist: Colonist = COLONIST_SCENE.instantiate() as Colonist
        colonist.colonist_name = names[index]
        var marker := world.get_node_or_null(spawn_names[index])
        if marker != null:
            colonist.position = marker.position
            colonist_spawn_positions.append(marker.position)
        else:
            colonist_spawn_positions.append(Vector2.ZERO)
        world.add_child(colonist)
        colonists.append(colonist)

    _apply_starting_colonist_profiles()

func _on_run_started() -> void:
    for index in range(mini(colonists.size(), colonist_spawn_positions.size())):
        var colonist := colonists[index]
        if not is_instance_valid(colonist):
            continue
        colonist.reset_for_new_run(colonist_spawn_positions[index])

    _apply_starting_colonist_profiles()

func _apply_starting_colonist_profiles() -> void:
    _apply_priority_profiles(_get_priority_preset_profiles("starter_roles"))
    _apply_starting_traits()
    _apply_starting_stats()
    _apply_starting_tools()

func _apply_priority_profiles(profiles: Array[Dictionary]) -> void:
    for index in range(mini(colonists.size(), profiles.size())):
        var colonist := colonists[index]
        var profile := _make_complete_priority_profile(profiles[index])
        if not is_instance_valid(colonist):
            continue
        for job_type in ALL_JOB_TYPES:
            colonist.set_job_priority(job_type, int(profile.get(job_type, 0)))

func _apply_starting_traits() -> void:
    for index in range(mini(colonists.size(), colonist_trait_profiles.size())):
        var colonist := colonists[index]
        var profile := colonist_trait_profiles[index]
        if not is_instance_valid(colonist):
            continue
        colonist.configure_trait(
            str(profile.get("label", "Generalist")),
            str(profile.get("job_type", "")),
            int(profile.get("score_bonus", 0))
        )

func _apply_starting_stats() -> void:
    for index in range(mini(colonists.size(), colonist_stat_profiles.size())):
        var colonist := colonists[index]
        var profile := colonist_stat_profiles[index]
        if not is_instance_valid(colonist):
            continue
        colonist.configure_core_stats(
            int(profile.get("labor", 1)),
            int(profile.get("craft", 1)),
            int(profile.get("tech", 1)),
            int(profile.get("grit", 1))
        )

func _apply_starting_tools() -> void:
    for index in range(mini(colonists.size(), colonist_tool_profiles.size())):
        var colonist := colonists[index]
        var profile := colonist_tool_profiles[index]
        if not is_instance_valid(colonist):
            continue
        colonist.configure_tool(
            str(profile.get("label", "No tool")),
            str(profile.get("job_type", "")),
            int(profile.get("score_bonus", 0)),
            float(profile.get("speed_bonus", 0.0))
        )

func _on_priority_preset_requested(preset_id: String) -> void:
    _apply_priority_profiles(_get_priority_preset_profiles(preset_id))
    hud.refresh_labor_ui()

func _get_priority_preset_profiles(preset_id: String) -> Array[Dictionary]:
    match preset_id:
        "salvage_push":
            return [
                {"emergency": 1, "gather": 1, "haul": 2, "build": 3},
                {"emergency": 1, "gather": 2, "haul": 1, "build": 3},
                {"emergency": 2, "gather": 3, "haul": 2, "build": 1, "craft": 1},
            ]
        "crisis_focus":
            return [
                {"emergency": 1, "gather": 2, "haul": 3, "build": 2},
                {"emergency": 1, "gather": 2, "haul": 2, "build": 3},
                {"emergency": 1, "gather": 3, "haul": 3, "build": 1, "craft": 1},
            ]
        _:
            return colonist_priority_profiles.duplicate(true)

func _make_complete_priority_profile(profile: Dictionary) -> Dictionary:
    var complete_profile := BASE_PRIORITY_PROFILE.duplicate()
    for job_type in profile.keys():
        complete_profile[str(job_type)] = int(profile[job_type])
    return complete_profile

func _save_run_snapshot() -> void:
    if not RunDirector.is_run_active:
        world.set_external_action_text("No active run to save.")
        return

    var file := FileAccess.open(RUN_SAVE_PATH, FileAccess.WRITE)
    if file == null:
        world.set_external_action_text("Could not write run save.")
        return

    file.store_var(_build_run_snapshot(), true)
    world.set_external_action_text("Saved run snapshot. Press F9 to load.")

func _load_run_snapshot() -> void:
    if not FileAccess.file_exists(RUN_SAVE_PATH):
        world.set_external_action_text("No saved run snapshot found.")
        return

    var file := FileAccess.open(RUN_SAVE_PATH, FileAccess.READ)
    if file == null:
        world.set_external_action_text("Could not open run save.")
        return

    var snapshot = file.get_var(true)
    if typeof(snapshot) != TYPE_DICTIONARY:
        world.set_external_action_text("Run save is invalid.")
        return
    if int(snapshot.get("version", 0)) != 1:
        world.set_external_action_text("Run save version is unsupported.")
        return

    _apply_run_snapshot(snapshot)
    world.set_external_action_text("Loaded saved run snapshot.")

func _build_run_snapshot() -> Dictionary:
    var colonist_states: Array[Dictionary] = []
    for colonist in colonists:
        if not is_instance_valid(colonist):
            continue
        colonist_states.append(colonist.get_save_data())

    return {
        "version": 1,
        "run_director": RunDirector.get_save_data(),
        "game_state": GameState.get_run_save_data(),
        "task_manager": TaskManager.get_save_data(),
        "world": world.get_save_data(),
        "colonists": colonist_states,
    }

func _apply_run_snapshot(snapshot: Dictionary) -> void:
    GameState.load_run_save_data(_get_snapshot_dictionary(snapshot, "game_state"))
    world.apply_save_data(_get_snapshot_dictionary(snapshot, "world"))
    TaskManager.load_save_data(_get_snapshot_dictionary(snapshot, "task_manager"))
    _apply_colonist_save_data(_get_snapshot_array(snapshot, "colonists"))
    RunDirector.load_save_data(_get_snapshot_dictionary(snapshot, "run_director"))
    hud.prepare_loaded_run_state()
    hud.refresh_labor_ui()

func _apply_colonist_save_data(saved_colonists: Array) -> void:
    for index in range(mini(colonists.size(), saved_colonists.size())):
        var colonist := colonists[index]
        var saved_colonist = saved_colonists[index]
        if not is_instance_valid(colonist):
            continue
        if typeof(saved_colonist) != TYPE_DICTIONARY:
            continue
        colonist.apply_save_data(saved_colonist)

func _get_snapshot_dictionary(snapshot: Dictionary, key: String) -> Dictionary:
    var value = snapshot.get(key, {})
    if typeof(value) == TYPE_DICTIONARY:
        return value
    return {}

func _get_snapshot_array(snapshot: Dictionary, key: String) -> Array:
    var value = snapshot.get(key, [])
    if typeof(value) == TYPE_ARRAY:
        return value
    return []
