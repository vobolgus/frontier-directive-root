extends Node2D
class_name WorldController

const DEFAULT_DIRECTIVE := "Left click a resource node to designate gather, haul, or research work."
const DEFAULT_WORLD_RECT := Rect2(0.0, 0.0, 1920.0, 1088.0)
const BUILD_BLUEPRINT_SCENE := preload("res://scenes/world/BuildBlueprint.tscn")
const BUILDING_DATA_PATH := "res://data/buildings.json"
const DEFAULT_ACTION_TEXT := "No designation yet."
const DEFAULT_TILE_SIZE := 32.0
const HARVEST_NODE_SIZE := Vector2(32.0, 32.0)
const BLUEPRINT_SIZE := Vector2(64.0, 64.0)
const REPAIR_ANCHOR_SIZE := Vector2(64.0, 64.0)
const ARCHIVE_BEACON_SIZE := Vector2(64.0, 64.0)
const STOCKPILE_SIZE := Vector2(192.0, 96.0)
const BUILD_TYPE_SHELTER := "shelter"
const BUILD_TYPE_CAMPFIRE := "campfire"
const BUILD_TYPE_STOCKPILE := "stockpile"
const BUILDING_CONFIGS := {
    BUILD_TYPE_SHELTER: {
        "building_id": "shelter",
        "display_name": "Shelter Blueprint",
        "completed_name": "Shelter",
        "build_seconds": 4.0,
        "base_priority": 2,
        "blueprint_color": Color(0.32, 0.52, 0.72, 0.28),
        "built_color": Color(0.50, 0.44, 0.32, 1.0),
    },
    BUILD_TYPE_CAMPFIRE: {
        "building_id": "campfire",
        "display_name": "Campfire Blueprint",
        "completed_name": "Campfire",
        "build_seconds": 5.0,
        "base_priority": 2,
        "craft_seconds": 3.0,
        "craft_base_priority": 2,
        "craft_input_resource": "food",
        "craft_input_amount": 2,
        "craft_output_resource": "meals",
        "craft_output_amount": 2,
        "blueprint_color": Color(0.72, 0.44, 0.24, 0.28),
        "built_color": Color(0.68, 0.38, 0.18, 1.0),
    },
    BUILD_TYPE_STOCKPILE: {
        "building_id": "stockpile",
        "display_name": "Stockpile Blueprint",
        "completed_name": "Stockpile",
        "build_seconds": 4.0,
        "base_priority": 2,
        "blueprint_color": Color(0.48, 0.42, 0.26, 0.28),
        "built_color": Color(0.52, 0.46, 0.32, 1.0),
    },
}

var directive_text: String = DEFAULT_DIRECTIVE
var last_action_text: String = DEFAULT_ACTION_TEXT
var selected_target: Node2D = null
var hovered_target: Node2D = null
var build_mode_enabled: bool = false
var build_mode_type: String = BUILD_TYPE_SHELTER
var zone_paint_mode_enabled: bool = false
var zone_paint_start_set: bool = false
var zone_paint_start_position: Vector2 = Vector2.ZERO
var direct_order_colonist: Colonist = null
var building_costs_by_id: Dictionary = {}

func _ready() -> void:
    building_costs_by_id = _load_building_costs()
    if not EventBus.crisis_started.is_connected(_on_crisis_started):
        EventBus.crisis_started.connect(_on_crisis_started)
    if not EventBus.run_started.is_connected(_on_run_started):
        EventBus.run_started.connect(_on_run_started)
    _refresh_selection_visuals()
    _refresh_hover_visuals()
    _refresh_directive_text()

func _process(_delta: float) -> void:
    if not RunDirector.is_run_active:
        _set_hovered_target(null)
        return
    _set_hovered_target(_get_hover_target(get_global_mouse_position()))

func arm_direct_order_for_colonist(colonist: Colonist) -> void:
    if not is_instance_valid(colonist):
        return

    if direct_order_colonist == colonist:
        clear_direct_order()
        return

    direct_order_colonist = colonist
    build_mode_enabled = false
    _stop_zone_paint_mode()
    _set_selected_target(null)
    _refresh_directive_text()
    last_action_text = "Direct order armed for %s: click a node." % colonist.colonist_name

func clear_direct_order() -> void:
    direct_order_colonist = null
    _refresh_directive_text()
    last_action_text = "Direct order cleared."

func get_direct_order_colonist_name() -> String:
    if direct_order_colonist == null:
        return ""
    return direct_order_colonist.colonist_name

func is_direct_order_armed() -> bool:
    return direct_order_colonist != null

func get_world_rect() -> Rect2:
    var ground := get_node_or_null("Ground") as Polygon2D
    if ground == null or ground.polygon.is_empty():
        return DEFAULT_WORLD_RECT

    var min_point := Vector2(INF, INF)
    var max_point := Vector2(-INF, -INF)
    for point in ground.polygon:
        var world_point := ground.to_global(point)
        min_point.x = minf(min_point.x, world_point.x)
        min_point.y = minf(min_point.y, world_point.y)
        max_point.x = maxf(max_point.x, world_point.x)
        max_point.y = maxf(max_point.y, world_point.y)

    return Rect2(min_point, max_point - min_point)

func _unhandled_input(event: InputEvent) -> void:
    if not RunDirector.is_run_active:
        return

    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_B:
        _toggle_build_mode(BUILD_TYPE_SHELTER)
        return

    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_C:
        _toggle_build_mode(BUILD_TYPE_CAMPFIRE)
        return

    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_V:
        _toggle_build_mode(BUILD_TYPE_STOCKPILE)
        return

    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_Z:
        _toggle_zone_paint_mode()
        return

    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        if zone_paint_mode_enabled:
            last_action_text = _handle_zone_paint_click(get_global_mouse_position())
            return

        if direct_order_colonist != null:
            var ordered_node := _find_clicked_harvest_node(get_global_mouse_position())
            _set_selected_target(ordered_node)
            if ordered_node == null:
                last_action_text = "Direct order: click a gather, haul, or research node."
                return

            last_action_text = _assign_direct_order(ordered_node)
            return

        if build_mode_enabled:
            var build_click_position := get_global_mouse_position()
            var clicked_build_target := _find_clicked_world_target(build_click_position)
            if clicked_build_target != null and not (clicked_build_target is WorkZone):
                _set_selected_target(clicked_build_target)
                last_action_text = "Build mode active: click an empty grid tile for a %s." % _get_build_blueprint_prompt()
                return

            _set_selected_target(null)
            last_action_text = _place_blueprint(build_click_position)
            return

        var clicked_target := _find_clicked_world_target(get_global_mouse_position())
        _set_selected_target(clicked_target)

        if clicked_target == null:
            last_action_text = "No node selected."
            return

        if clicked_target.is_in_group("archive_beacons"):
            var archive_beacon := clicked_target as Node2D
            last_action_text = _designate_archive_beacon(archive_beacon)
            return

        if clicked_target is BuildBlueprint:
            var structure := clicked_target as BuildBlueprint
            last_action_text = _designate_structure(structure)
            return

        if clicked_target is WorkZone:
            var work_zone := clicked_target as WorkZone
            last_action_text = "Selected %s. Press Z to repaint it." % work_zone.display_name
            return

        if clicked_target is HarvestNode:
            var harvest_node := clicked_target as HarvestNode
            last_action_text = _designate_harvest_node(harvest_node)
            return

        last_action_text = _get_selection_feedback(clicked_target)

func get_directive_text() -> String:
    return directive_text

func get_action_text() -> String:
    return last_action_text

func set_external_action_text(value: String) -> void:
    last_action_text = value

func get_selection_text() -> String:
    if selected_target == null:
        if zone_paint_mode_enabled:
            return "Selection: zone paint"
        if build_mode_enabled:
            return "Selection: build mode"
        return "Selection: none"
    if selected_target.has_method("get_status_text"):
        return "Selection: %s" % selected_target.call("get_status_text")
    return "Selection: %s" % selected_target.name

func _get_selection_feedback(target: Node2D) -> String:
    if target == null:
        return "No node selected."
    if target.has_method("get_designation_feedback"):
        return str(target.call("get_designation_feedback"))
    if target.has_method("get_status_text"):
        return str(target.call("get_status_text"))
    return "Selected %s." % target.name

func get_inspector_title_text() -> String:
    if zone_paint_mode_enabled:
        return "Work Zone"
    if build_mode_enabled:
        return "Build Mode"
    if direct_order_colonist != null:
        return "Direct Order"
    if selected_target != null:
        if selected_target.has_method("get"):
            var display_name = selected_target.get("display_name")
            if typeof(display_name) == TYPE_STRING and not str(display_name).is_empty():
                return str(display_name)
        return selected_target.name
    return "Inspector"

func get_inspector_status_text() -> String:
    if zone_paint_mode_enabled:
        return "Painting the work zone. Click two corners to resize it."
    if build_mode_enabled:
        return "Build mode active for %s." % _get_build_blueprint_prompt()
    if direct_order_colonist != null:
        return "Direct order armed for %s." % direct_order_colonist.colonist_name
    if selected_target != null:
        if selected_target.has_method("get_status_text"):
            return str(selected_target.call("get_status_text"))
        return selected_target.name
    return "Nothing selected."

func get_inspector_hint_text() -> String:
    if direct_order_colonist != null and selected_target is HarvestNode:
        return "Assign %s to the selected node immediately." % direct_order_colonist.colonist_name
    if direct_order_colonist != null:
        return "Click a gather, haul, or research node for %s." % direct_order_colonist.colonist_name
    if build_mode_enabled:
        return "Click an empty tile to place a %s." % _get_build_blueprint_prompt()
    if zone_paint_mode_enabled:
        if zone_paint_start_set:
            return "Choose the second corner to finish the work zone."
        return "Choose the first corner for the work zone."
    if selected_target != null and selected_target.has_method("get_designation_feedback"):
        return str(selected_target.call("get_designation_feedback"))
    return directive_text

func get_inspector_primary_action_label() -> String:
    if zone_paint_mode_enabled:
        return "Stop Paint"
    if build_mode_enabled:
        return "Cancel Build"
    if direct_order_colonist != null:
        if selected_target is HarvestNode and _can_assign_harvest_node_from_inspector(selected_target as HarvestNode):
            return "Assign Order"
        return "Clear Order"
    if selected_target is HarvestNode and _can_designate_harvest_node_from_inspector(selected_target as HarvestNode):
        return "Designate"
    if selected_target is BuildBlueprint:
        var structure := selected_target as BuildBlueprint
        if structure.can_designate():
            return "Cook"
        return ""
    if selected_target != null and selected_target.is_in_group("archive_beacons") and _can_charge_archive_beacon_from_inspector(selected_target):
        return "Charge"
    if selected_target is WorkZone:
        return "Repaint [Z]"
    return ""

func has_inspector_primary_action() -> bool:
    return not get_inspector_primary_action_label().is_empty()

func request_inspector_primary_action() -> void:
    if zone_paint_mode_enabled:
        _toggle_zone_paint_mode()
        return
    if build_mode_enabled:
        _toggle_build_mode(build_mode_type)
        return
    if direct_order_colonist != null:
        if selected_target is HarvestNode:
            last_action_text = _assign_direct_order(selected_target as HarvestNode)
        else:
            clear_direct_order()
        return
    if selected_target is HarvestNode:
        last_action_text = _designate_harvest_node(selected_target as HarvestNode)
        return
    if selected_target is BuildBlueprint:
        var structure := selected_target as BuildBlueprint
        if structure.can_designate():
            last_action_text = _designate_structure(structure)
        return
    if selected_target != null and selected_target.is_in_group("archive_beacons"):
        last_action_text = _designate_archive_beacon(selected_target)
        return
    if selected_target is WorkZone:
        _toggle_zone_paint_mode()

func get_milestone_text() -> String:
    var archive_beacon := _get_archive_beacon()
    if archive_beacon == null:
        return "Milestone: Archive Beacon unavailable"
    return archive_beacon.get_milestone_text()

func get_debug_beacon_text() -> String:
    var archive_beacon := _get_archive_beacon()
    if archive_beacon == null:
        return "Beacon: missing"

    if not RunDirector.is_run_active:
        return "Beacon: inactive"

    var palette_state := _get_archive_beacon_palette_state()
    return _format_debug_beacon_state(palette_state, archive_beacon)

func get_debug_crisis_target_text() -> String:
    if not RunDirector.is_run_active:
        return "Target: inactive"

    var crisis_id := RunDirector.active_crisis_id
    if crisis_id != "":
        var active_anchor := _get_repair_anchor_for_crisis(crisis_id)
        if active_anchor == null:
            return "Target: missing"
        return "Target: %s %s" % [active_anchor.display_name, "damaged" if active_anchor.is_damaged else "stable"]

    if not RunDirector.crisis_fired:
        var scheduled_anchor := _get_repair_anchor_for_crisis(RunDirector.get_scheduled_crisis_id())
        if scheduled_anchor == null:
            return "Target: queued"
        return "Target: %s queued" % scheduled_anchor.display_name

    return "Target: cleared"

func _format_debug_beacon_state(palette_state: String, archive_beacon: ArchiveBeacon) -> String:
    match palette_state:
        "online":
            return "Beacon: online"
        "charging":
            return "Beacon: charging"
        "blocked":
            return "Beacon: blocked"
        "ready":
            return "Beacon: ready"
        "waiting":
            return "Beacon: waiting %s" % str(archive_beacon.call("get_missing_requirement_summary", true))
        "hidden":
            return "Beacon: pre-storm"
        _:
            return "Beacon: locked"

func request_build_mode(building_type: String) -> void:
    if not RunDirector.is_run_active:
        last_action_text = "Start a run before placing buildings."
        return
    _toggle_build_mode(building_type)

func is_build_mode_active() -> bool:
    return build_mode_enabled

func is_build_mode_active_for(building_type: String) -> bool:
    return build_mode_enabled and build_mode_type == building_type

func get_build_palette_button_text(building_type: String) -> String:
    var config := _get_building_config(building_type)
    var completed_name := str(config.get("completed_name", building_type.capitalize()))
    var hotkey := _get_build_hotkey_label(building_type)
    var cost_text := _format_cost_summary(_get_build_cost(config))
    return "%s [%s]\n%s" % [completed_name, hotkey, cost_text]

func get_build_palette_button_tooltip(building_type: String) -> String:
    var config := _get_building_config(building_type)
    return "Queue a %s. Cost: %s." % [
        str(config.get("completed_name", building_type.capitalize())).to_lower(),
        _format_cost_summary(_get_build_cost(config)),
    ]

func is_archive_beacon_palette_visible() -> bool:
    return _get_archive_beacon_palette_state() != "hidden"

func is_archive_beacon_palette_enabled() -> bool:
    return RunDirector.is_run_active and _get_archive_beacon_palette_state() == "ready"

func get_archive_beacon_palette_text() -> String:
    var archive_beacon := _get_archive_beacon()
    if archive_beacon == null:
        return "Beacon\nMissing"

    var palette_state := _get_archive_beacon_palette_state()
    match palette_state:
        "online":
            return "Beacon\nOnline"
        "charging":
            return "Beacon\nCharging"
        "blocked":
            return "Beacon\nBlocked"
        "ready":
            return "Beacon\nCharge"
        "waiting":
            return "Beacon\n%s" % str(archive_beacon.call("get_requirement_summary", true))
        _:
            return "Beacon\nLocked"

func get_archive_beacon_palette_state() -> String:
    return _get_archive_beacon_palette_state()

func request_archive_beacon_action() -> void:
    if not RunDirector.is_run_active:
        last_action_text = "Start a run before charging the Archive Beacon."
        return

    var archive_beacon := _get_archive_beacon()
    if archive_beacon == null:
        last_action_text = "No Archive Beacon found."
        return

    build_mode_enabled = false
    _stop_zone_paint_mode()
    direct_order_colonist = null
    _set_selected_target(archive_beacon)
    _refresh_directive_text()
    last_action_text = _designate_archive_beacon(archive_beacon)

func _can_designate_harvest_node_from_inspector(node: HarvestNode) -> bool:
    return node.can_designate()

func _can_assign_harvest_node_from_inspector(node: HarvestNode) -> bool:
    return TaskManager.get_active_task_for_target(node.get_path()) != null or node.can_designate()

func _can_charge_archive_beacon_from_inspector(beacon: Node2D) -> bool:
    return bool(beacon.call("can_designate"))

func get_save_data() -> Dictionary:
    var harvest_states: Dictionary = {}
    for node in get_tree().get_nodes_in_group("harvest_nodes"):
        if node is HarvestNode:
            var harvest_node := node as HarvestNode
            harvest_states[harvest_node.name] = harvest_node.get_save_data()

    var repair_anchor_states: Dictionary = {}
    for repair_anchor in _get_repair_anchors():
        repair_anchor_states[repair_anchor.name] = repair_anchor.get_save_data()

    var blueprint_states: Array[Dictionary] = []
    var blueprints_root := get_node_or_null("Blueprints")
    if blueprints_root != null:
        for child in blueprints_root.get_children():
            if child is BuildBlueprint:
                blueprint_states.append((child as BuildBlueprint).get_save_data())

    var archive_beacon := _get_archive_beacon()
    var work_zone := _get_work_zone()
    return {
        "harvest_nodes": harvest_states,
        "archive_beacon": archive_beacon.get_save_data() if archive_beacon != null else {},
        "work_zone": work_zone.get_save_data() if work_zone != null else {},
        "repair_anchors": repair_anchor_states,
        "blueprints": blueprint_states,
    }

func apply_save_data(data: Dictionary) -> void:
    _reset_interaction_state()
    _reset_world_nodes()

    var harvest_states: Dictionary = data.get("harvest_nodes", {})
    for node in get_tree().get_nodes_in_group("harvest_nodes"):
        if not (node is HarvestNode):
            continue
        var harvest_node := node as HarvestNode
        var harvest_state: Dictionary = harvest_states.get(harvest_node.name, {})
        if typeof(harvest_state) == TYPE_DICTIONARY:
            harvest_node.apply_save_data(harvest_state)

    var archive_beacon_state: Dictionary = data.get("archive_beacon", {})
    var archive_beacon := _get_archive_beacon()
    if archive_beacon != null and typeof(archive_beacon_state) == TYPE_DICTIONARY:
        archive_beacon.call("apply_save_data", archive_beacon_state)

    var work_zone_state: Dictionary = data.get("work_zone", {})
    var work_zone := _get_work_zone()
    if work_zone != null and typeof(work_zone_state) == TYPE_DICTIONARY:
        work_zone.apply_save_data(work_zone_state)

    var repair_anchor_states: Dictionary = data.get("repair_anchors", {})
    for repair_anchor in _get_repair_anchors():
        var repair_anchor_state: Dictionary = repair_anchor_states.get(repair_anchor.name, {})
        if typeof(repair_anchor_state) == TYPE_DICTIONARY:
            repair_anchor.apply_save_data(repair_anchor_state)

    _restore_blueprints(data.get("blueprints", []))
    _refresh_selection_visuals()
    _refresh_directive_text()

func _find_clicked_harvest_node(world_position: Vector2) -> HarvestNode:
    var closest_node: HarvestNode = null
    var closest_distance := INF

    for node in get_tree().get_nodes_in_group("harvest_nodes"):
        if not (node is HarvestNode):
            continue

        var harvest_node := node as HarvestNode
        if not harvest_node.contains_point(world_position):
            continue

        var distance := harvest_node.global_position.distance_to(world_position)
        if distance < closest_distance:
            closest_node = harvest_node
            closest_distance = distance

    return closest_node

func _find_clicked_archive_beacon(world_position: Vector2) -> Node2D:
    for node in get_tree().get_nodes_in_group("archive_beacons"):
        if node is Node2D:
            var archive_beacon := node as Node2D
            if bool(archive_beacon.call("contains_point", world_position)):
                return archive_beacon
    return null

func _find_clicked_world_target(world_position: Vector2) -> Node2D:
    var archive_beacon := _find_clicked_archive_beacon(world_position)
    if archive_beacon != null:
        return archive_beacon
    var structure := _find_clicked_structure(world_position)
    if structure != null:
        return structure
    var stockpile := _find_clicked_stockpile(world_position)
    if stockpile != null:
        return stockpile
    var harvest_node := _find_clicked_harvest_node(world_position)
    if harvest_node != null:
        return harvest_node
    return _find_clicked_work_zone(world_position)

func _get_hover_target(world_position: Vector2) -> Node2D:
    if zone_paint_mode_enabled:
        return _get_work_zone()
    if direct_order_colonist != null:
        return _get_direct_order_hover_target(world_position)
    if build_mode_enabled:
        var hovered_build_target := _find_clicked_world_target(world_position)
        if hovered_build_target is WorkZone:
            return null
        return hovered_build_target
    return _find_clicked_world_target(world_position)

func _get_direct_order_hover_target(world_position: Vector2) -> HarvestNode:
    var harvest_node := _find_clicked_harvest_node(world_position)
    if harvest_node == null:
        return null
    if not _can_assign_harvest_node_from_inspector(harvest_node):
        return null
    return harvest_node

func _find_clicked_structure(world_position: Vector2) -> BuildBlueprint:
    var closest_structure: BuildBlueprint = null
    var closest_distance := INF

    for node in get_tree().get_nodes_in_group("world_structures"):
        if not (node is BuildBlueprint):
            continue

        var structure := node as BuildBlueprint
        if not structure.contains_point(world_position):
            continue

        var distance := structure.global_position.distance_to(world_position)
        if distance < closest_distance:
            closest_distance = distance
            closest_structure = structure

    return closest_structure

func _find_clicked_stockpile(world_position: Vector2) -> StockpileZone:
    for node in get_tree().get_nodes_in_group("stockpiles"):
        if not (node is StockpileZone):
            continue

        var stockpile := node as StockpileZone
        if stockpile.contains_point(world_position):
            return stockpile

    return null

func _set_selected_target(node: Node2D) -> void:
    selected_target = node
    _refresh_selection_visuals()

func _set_hovered_target(node: Node2D) -> void:
    if hovered_target == node:
        return
    hovered_target = node
    _refresh_hover_visuals()

func _refresh_selection_visuals() -> void:
    for node in get_tree().get_nodes_in_group("harvest_nodes"):
        if node is HarvestNode:
            var harvest_node := node as HarvestNode
            harvest_node.set_selected(harvest_node == selected_target)

    for node in get_tree().get_nodes_in_group("archive_beacons"):
        if node is Node2D:
            var archive_beacon := node as Node2D
            archive_beacon.call("set_selected", archive_beacon == selected_target)

    for node in get_tree().get_nodes_in_group("world_structures"):
        if node is BuildBlueprint:
            var structure := node as BuildBlueprint
            structure.set_selected(structure == selected_target)

    for node in get_tree().get_nodes_in_group("work_zones"):
        if node is WorkZone:
            var work_zone := node as WorkZone
            work_zone.set_selected(work_zone == selected_target)

    for node in get_tree().get_nodes_in_group("stockpiles"):
        if node is StockpileZone:
            var stockpile := node as StockpileZone
            stockpile.set_selected(stockpile == selected_target)

func _refresh_hover_visuals() -> void:
    for node in get_tree().get_nodes_in_group("harvest_nodes"):
        if node is HarvestNode:
            var harvest_node := node as HarvestNode
            harvest_node.set_hovered(harvest_node == hovered_target)

    for node in get_tree().get_nodes_in_group("archive_beacons"):
        if node is Node2D:
            var archive_beacon := node as Node2D
            archive_beacon.call("set_hovered", archive_beacon == hovered_target)

    for node in get_tree().get_nodes_in_group("world_structures"):
        if node is BuildBlueprint:
            var structure := node as BuildBlueprint
            structure.set_hovered(structure == hovered_target)

    for node in get_tree().get_nodes_in_group("work_zones"):
        if node is WorkZone:
            var work_zone := node as WorkZone
            work_zone.set_hovered(work_zone == hovered_target)

    for node in get_tree().get_nodes_in_group("stockpiles"):
        if node is StockpileZone:
            var stockpile := node as StockpileZone
            stockpile.set_hovered(stockpile == hovered_target)

func _designate_harvest_node(node: HarvestNode) -> String:
    if not node.can_designate():
        return node.get_designation_feedback()

    var target_path := node.get_path()
    if TaskManager.has_active_task_for_target(target_path):
        return "%s already has active work assigned." % node.display_name

    var stockpile := _get_preferred_haul_destination(node.global_position)
    var destination_name := ""
    var destination_position := Vector2.ZERO
    if node.job_type == "haul" and stockpile != null:
        destination_name = _get_stockpile_name(stockpile)
        destination_position = stockpile.global_position
    elif node.job_type == "haul":
        return "No stockpile available for hauling."

    var task: TaskData = TaskManager.create_task(
        node.job_type,
        node.display_name,
        node.base_priority,
        node.task_seconds,
        node.resource_id,
        node.reward_amount,
        node.global_position,
        target_path,
        destination_name,
        destination_position,
        "labor"
    )

    node.mark_designated(task.task_id)
    if node.job_type == "haul":
        return "Designated %s for hauling to %s." % [node.display_name, destination_name]
    if node.job_type == "research":
        return "Designated %s for research." % node.display_name
    return "Designated %s for gathering." % node.display_name

func _designate_archive_beacon(beacon: Node2D) -> String:
    if not bool(beacon.call("can_designate")):
        return str(beacon.call("get_designation_feedback"))
    if not bool(beacon.call("try_allocate_materials")):
        return str(beacon.call("get_designation_feedback"))

    var task := TaskManager.create_task(
        "build",
        str(beacon.get("display_name")),
        int(beacon.get("base_priority")),
        float(beacon.get("task_seconds")),
        "",
        0,
        beacon.global_position,
        beacon.get_path(),
        "",
        Vector2.ZERO,
        "tech"
    )

    beacon.call("mark_designated", task.task_id)
    return "Allocated %s to charge the Archive Beacon." % str(beacon.call("get_requirement_summary"))

func _assign_direct_order(node: HarvestNode) -> String:
    if direct_order_colonist == null:
        return "No colonist selected for direct order."

    var task := _get_or_create_task_for_node(node)
    if task == null:
        return "Could not create a direct order for %s." % node.display_name
    if task.state != TaskManager.STATE_OPEN and task.claimed_by != direct_order_colonist.colonist_name:
        return "%s is already claimed by %s." % [node.display_name, task.claimed_by]

    direct_order_colonist.set_direct_order_task(task.task_id)
    var colonist_name := direct_order_colonist.colonist_name
    direct_order_colonist = null
    _refresh_directive_text()
    return "Direct ordered %s to %s." % [colonist_name, node.display_name]

func _get_or_create_task_for_node(node: HarvestNode) -> TaskData:
    var existing_task := TaskManager.get_active_task_for_target(node.get_path())
    if existing_task != null:
        return existing_task

    _designate_harvest_node(node)
    return TaskManager.get_active_task_for_target(node.get_path())

func _place_blueprint(world_position: Vector2) -> String:
    var blueprints_root := get_node_or_null("Blueprints")
    if blueprints_root == null:
        return "No blueprint root found."

    var snapped_position := _snap_to_build_anchor(world_position)
    if not _can_place_blueprint_inside_world(snapped_position):
        return "Cannot place a %s outside the map grid." % _get_build_blueprint_label()
    if _is_build_tile_occupied(snapped_position):
        return "That tile is already occupied."

    var config := _get_building_config(build_mode_type)
    var build_cost := _get_build_cost(config)
    if not _can_afford_cost(build_cost):
        return "Need %s to place a %s." % [_format_cost_summary(build_cost), _get_build_blueprint_label()]
    if not _consume_cost(build_cost):
        return "Could not reserve %s for that build." % _format_cost_summary(build_cost)

    var blueprint: BuildBlueprint = BUILD_BLUEPRINT_SCENE.instantiate() as BuildBlueprint
    blueprint.configure_building(config)
    blueprint.position = snapped_position
    blueprints_root.add_child(blueprint)

    TaskManager.create_task(
        "build",
        blueprint.display_name,
        blueprint.base_priority,
        blueprint.build_seconds,
        "",
        0,
        blueprint.global_position,
        blueprint.get_path(),
        "",
        Vector2.ZERO,
        "craft"
    )

    build_mode_enabled = false
    _refresh_directive_text()
    return "Placed %s for %s." % [blueprint.display_name, _format_cost_summary(build_cost)]

func _designate_structure(structure: BuildBlueprint) -> String:
    if not structure.can_designate():
        return structure.get_designation_feedback()
    if not structure.reserve_craft_inputs():
        return structure.get_designation_feedback()

    TaskManager.create_task(
        "craft",
        structure.completed_name,
        structure.craft_base_priority,
        structure.craft_seconds,
        structure.craft_output_resource,
        structure.craft_output_amount,
        structure.global_position,
        structure.get_path(),
        "",
        Vector2.ZERO,
        "craft"
    )
    return "Queued cooking at %s: %d %s -> %d %s." % [
        structure.completed_name,
        structure.craft_input_amount,
        structure.craft_input_resource,
        structure.craft_output_amount,
        structure.craft_output_resource,
    ]

func _snap_to_build_anchor(world_position: Vector2) -> Vector2:
    var tile_size: float = _get_tile_size()
    var tile_x: float = round(world_position.x / tile_size)
    var tile_y: float = round(world_position.y / tile_size)
    return Vector2(
        tile_x * tile_size,
        tile_y * tile_size
    )

func _get_tile_size() -> float:
    return maxf(float(GameState.run_config.get("tile_size", DEFAULT_TILE_SIZE)), 1.0)

func _can_place_blueprint_inside_world(snapped_position: Vector2) -> bool:
    var world_rect := get_world_rect()
    var blueprint_rect := _make_centered_rect(snapped_position, BLUEPRINT_SIZE)
    return world_rect.encloses(blueprint_rect)

func _is_build_tile_occupied(snapped_position: Vector2) -> bool:
    var blueprint_rect := _make_centered_rect(snapped_position, BLUEPRINT_SIZE)
    var blueprints_root := get_node_or_null("Blueprints")
    if blueprints_root != null:
        for child in blueprints_root.get_children():
            if child is Node2D and _rects_overlap(
                blueprint_rect,
                _make_centered_rect((child as Node2D).global_position, _get_structure_footprint_size(child))
            ):
                return true

    for stockpile in _get_stockpiles():
        if _rects_overlap(blueprint_rect, _make_centered_rect(stockpile.global_position, STOCKPILE_SIZE)):
            return true

    for repair_anchor in _get_repair_anchors():
        if _rects_overlap(blueprint_rect, _make_centered_rect(repair_anchor.global_position, REPAIR_ANCHOR_SIZE)):
            return true

    var archive_beacon := get_node_or_null("ArchiveBeacon") as Node2D
    if archive_beacon != null and _rects_overlap(blueprint_rect, _make_centered_rect(archive_beacon.global_position, ARCHIVE_BEACON_SIZE)):
        return true

    for node in get_tree().get_nodes_in_group("harvest_nodes"):
        if node is HarvestNode:
            var harvest_node := node as HarvestNode
            if _rects_overlap(blueprint_rect, _make_centered_rect(harvest_node.global_position, HARVEST_NODE_SIZE)):
                return true

    return false

func _make_centered_rect(center: Vector2, size: Vector2) -> Rect2:
    return Rect2(center - size * 0.5, size)

func _rects_overlap(a: Rect2, b: Rect2) -> bool:
    return a.intersects(b)

func _refresh_directive_text() -> void:
    if zone_paint_mode_enabled:
        if zone_paint_start_set:
            directive_text = "Zone paint: click the opposite corner to resize the work zone."
        else:
            directive_text = "Zone paint: click the first corner for the work zone."
    elif build_mode_enabled:
        directive_text = "Build mode: left click an empty grid tile to place a %s." % _get_build_blueprint_prompt()
    elif direct_order_colonist != null:
        directive_text = "Direct order: click a node for %s." % direct_order_colonist.colonist_name
    else:
        directive_text = _get_default_directive_text()

func _on_crisis_started(crisis_id: String) -> void:
    var repair_anchor := _get_repair_anchor_for_crisis(crisis_id)
    if repair_anchor == null:
        return
    if repair_anchor.is_damaged:
        return

    repair_anchor.activate_crisis()
    TaskManager.create_task(
        "emergency",
        repair_anchor.display_name,
        repair_anchor.emergency_base_priority,
        repair_anchor.emergency_task_seconds,
        "",
        0,
        repair_anchor.global_position,
        repair_anchor.get_path(),
        "",
        Vector2.ZERO,
        "grit"
    )
    last_action_text = "Crisis: %s damaged. Repair it now." % repair_anchor.display_name

func _on_run_started() -> void:
    _reset_interaction_state()
    _reset_world_nodes()

func _reset_interaction_state() -> void:
    direct_order_colonist = null
    build_mode_enabled = false
    build_mode_type = BUILD_TYPE_SHELTER
    _stop_zone_paint_mode()
    _set_selected_target(null)
    _set_hovered_target(null)
    directive_text = _get_default_directive_text()
    last_action_text = DEFAULT_ACTION_TEXT

func _reset_world_nodes() -> void:
    for node in get_tree().get_nodes_in_group("harvest_nodes"):
        if node is HarvestNode:
            var harvest_node := node as HarvestNode
            harvest_node.reset_state()

    _clear_blueprints_root()

    for node in get_tree().get_nodes_in_group("archive_beacons"):
        if node is Node2D:
            var archive_beacon := node as Node2D
            archive_beacon.call("reset_state")

    for node in get_tree().get_nodes_in_group("work_zones"):
        if node is WorkZone:
            var work_zone := node as WorkZone
            work_zone.reset_state()

    for repair_anchor in _get_repair_anchors():
        repair_anchor.reset_state()

func _get_archive_beacon() -> ArchiveBeacon:
    var beacon := get_node_or_null("ArchiveBeacon")
    if beacon is ArchiveBeacon:
        return beacon as ArchiveBeacon
    return null

func _get_archive_beacon_palette_state() -> String:
    var archive_beacon := _get_archive_beacon()
    if archive_beacon == null:
        return "hidden"
    if bool(archive_beacon.get("is_complete")):
        return "online"
    if bool(archive_beacon.get("is_designated")):
        return "charging"
    if not RunDirector.crisis_fired:
        return "hidden"
    if RunDirector.active_crisis_id != "":
        return "blocked"
    if bool(archive_beacon.call("can_designate")):
        return "ready"
    return "waiting"

func _toggle_build_mode(next_build_type: String) -> void:
    var is_same_type := build_mode_enabled and build_mode_type == next_build_type
    build_mode_enabled = not is_same_type
    build_mode_type = next_build_type
    _stop_zone_paint_mode()
    direct_order_colonist = null
    _set_selected_target(null)
    _refresh_directive_text()

    if build_mode_enabled:
        last_action_text = "Build mode: click an empty grid tile to place a %s." % _get_build_blueprint_prompt()
    else:
        last_action_text = "Build mode off."

func _toggle_zone_paint_mode() -> void:
    zone_paint_mode_enabled = not zone_paint_mode_enabled
    _clear_zone_paint_anchor()
    build_mode_enabled = false
    direct_order_colonist = null
    _set_selected_target(_get_work_zone() if zone_paint_mode_enabled else null)
    _refresh_directive_text()

    if zone_paint_mode_enabled:
        last_action_text = "Zone paint: click the first corner for the work zone."
    else:
        last_action_text = "Zone paint off."

func _get_building_config(building_type: String) -> Dictionary:
    var base_config: Dictionary = BUILDING_CONFIGS.get(building_type, BUILDING_CONFIGS[BUILD_TYPE_SHELTER])
    var config := base_config.duplicate(true)
    config["cost"] = _get_building_cost(str(config.get("building_id", BUILD_TYPE_SHELTER)))
    return config

func _get_build_blueprint_label() -> String:
    var config := _get_building_config(build_mode_type)
    var display_name := str(config.get("display_name", "%s Blueprint" % build_mode_type.capitalize()))
    return display_name.to_lower()

func _get_build_blueprint_prompt() -> String:
    var config := _get_building_config(build_mode_type)
    var build_cost := _get_build_cost(config)
    if build_cost.is_empty():
        return _get_build_blueprint_label()
    return "%s (%s)" % [_get_build_blueprint_label(), _format_cost_summary(build_cost)]

func _get_build_hotkey_label(building_type: String) -> String:
    match building_type:
        BUILD_TYPE_CAMPFIRE:
            return "C"
        BUILD_TYPE_STOCKPILE:
            return "V"
        _:
            return "B"

func _get_build_cost(config: Dictionary) -> Dictionary:
    var raw_cost = config.get("cost", {})
    if typeof(raw_cost) == TYPE_DICTIONARY:
        return (raw_cost as Dictionary).duplicate(true)
    return {}

func _get_building_cost(building_id: String) -> Dictionary:
    var raw_cost = building_costs_by_id.get(building_id, {})
    if typeof(raw_cost) == TYPE_DICTIONARY:
        return (raw_cost as Dictionary).duplicate(true)
    return {}

func _can_afford_cost(cost: Dictionary) -> bool:
    for resource_id in cost.keys():
        if GameState.get_resource(str(resource_id)) < int(cost[resource_id]):
            return false
    return true

func _consume_cost(cost: Dictionary) -> bool:
    if not _can_afford_cost(cost):
        return false
    for resource_id in cost.keys():
        GameState.consume_resource(str(resource_id), int(cost[resource_id]))
    return true

func _format_cost_summary(cost: Dictionary) -> String:
    if cost.is_empty():
        return "no cost"
    var parts: Array[String] = []
    for resource_id in cost.keys():
        parts.append("%d %s" % [int(cost[resource_id]), str(resource_id)])
    parts.sort()
    return ", ".join(parts)

func _load_building_costs() -> Dictionary:
    if not FileAccess.file_exists(BUILDING_DATA_PATH):
        return {}
    var file := FileAccess.open(BUILDING_DATA_PATH, FileAccess.READ)
    if file == null:
        return {}
    var parsed = JSON.parse_string(file.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY:
        return {}

    var cost_map: Dictionary = {}
    var building_entries: Array = parsed.get("buildings", [])
    for entry in building_entries:
        if typeof(entry) != TYPE_DICTIONARY:
            continue
        var building_entry: Dictionary = entry
        var building_id := str(building_entry.get("id", ""))
        if building_id == "":
            continue
        var raw_cost = building_entry.get("cost", {})
        if typeof(raw_cost) != TYPE_DICTIONARY:
            continue
        var sanitized_cost: Dictionary = {}
        for resource_id in raw_cost.keys():
            sanitized_cost[str(resource_id)] = maxi(int(raw_cost[resource_id]), 0)
        cost_map[building_id] = sanitized_cost
    return cost_map

func _handle_zone_paint_click(world_position: Vector2) -> String:
    var work_zone := _get_work_zone()
    if work_zone == null:
        _stop_zone_paint_mode()
        _refresh_directive_text()
        return "No work zone found."

    var snapped_position := _snap_to_zone_anchor(world_position)
    _set_selected_target(work_zone)

    if not zone_paint_start_set:
        zone_paint_start_set = true
        zone_paint_start_position = snapped_position
        _refresh_directive_text()
        return "Zone paint: first corner set. Click the opposite corner."

    work_zone.set_zone_from_world_rect(_make_work_zone_rect(zone_paint_start_position, snapped_position))
    _stop_zone_paint_mode()
    _refresh_directive_text()
    return "Updated %s to %s." % [work_zone.display_name, work_zone.get_tile_summary()]

func _get_preferred_haul_destination(origin: Vector2) -> Node2D:
    var closest_stockpile: Node2D = null
    var closest_distance := INF

    for node in get_tree().get_nodes_in_group("stockpiles"):
        if not (node is Node2D):
            continue

        var stockpile := node as Node2D
        var distance := origin.distance_to(stockpile.global_position)
        if distance < closest_distance:
            closest_distance = distance
            closest_stockpile = stockpile

    return closest_stockpile

func _get_stockpile_name(stockpile: Node2D) -> String:
    if stockpile == null:
        return "Stockpile"
    var display_name = stockpile.get("display_name")
    if display_name != null:
        return str(display_name)
    return stockpile.name

func _get_stockpiles() -> Array[Node2D]:
    var stockpiles: Array[Node2D] = []
    for node in get_tree().get_nodes_in_group("stockpiles"):
        if node is Node2D:
            stockpiles.append(node as Node2D)
    return stockpiles

func _clear_blueprints_root() -> void:
    var blueprints_root := get_node_or_null("Blueprints")
    if blueprints_root == null:
        return
    for child in blueprints_root.get_children():
        child.free()

func _restore_blueprints(saved_blueprints: Array) -> void:
    var blueprints_root := get_node_or_null("Blueprints")
    if blueprints_root == null:
        return
    for saved_blueprint in saved_blueprints:
        if typeof(saved_blueprint) != TYPE_DICTIONARY:
            continue
        var building_id := str(saved_blueprint.get("building_id", BUILD_TYPE_SHELTER))
        var blueprint: BuildBlueprint = BUILD_BLUEPRINT_SCENE.instantiate() as BuildBlueprint
        blueprint.configure_building(_get_building_config(building_id))
        blueprint.apply_save_data(saved_blueprint)
        blueprints_root.add_child(blueprint)

func _get_structure_footprint_size(node: Node) -> Vector2:
    if node is BuildBlueprint:
        var structure := node as BuildBlueprint
        if structure.is_complete and structure.building_id == BuildBlueprint.BUILDING_STOCKPILE:
            return STOCKPILE_SIZE
    return BLUEPRINT_SIZE

func _get_repair_anchors() -> Array[RepairAnchor]:
    var repair_anchors: Array[RepairAnchor] = []
    for node in get_tree().get_nodes_in_group("repair_anchors"):
        if node is RepairAnchor:
            repair_anchors.append(node as RepairAnchor)
    return repair_anchors

func _get_repair_anchor_for_crisis(crisis_id: String) -> RepairAnchor:
    for repair_anchor in _get_repair_anchors():
        if repair_anchor.crisis_id == crisis_id:
            return repair_anchor
    return null

func _get_default_directive_text() -> String:
    return "%s Press B for shelter, C for campfire, V for stockpile, or Z for work zone." % DEFAULT_DIRECTIVE

func _stop_zone_paint_mode() -> void:
    zone_paint_mode_enabled = false
    _clear_zone_paint_anchor()

func _clear_zone_paint_anchor() -> void:
    zone_paint_start_set = false
    zone_paint_start_position = Vector2.ZERO

func _find_clicked_work_zone(world_position: Vector2) -> WorkZone:
    for node in get_tree().get_nodes_in_group("work_zones"):
        if node is WorkZone:
            var work_zone := node as WorkZone
            if work_zone.contains_point(world_position):
                return work_zone
    return null

func _get_work_zone() -> WorkZone:
    for node in get_tree().get_nodes_in_group("work_zones"):
        if node is WorkZone:
            return node as WorkZone
    return null

func _snap_to_zone_anchor(world_position: Vector2) -> Vector2:
    var snapped_position := _snap_to_build_anchor(world_position)
    var world_rect := get_world_rect()
    var tile_half := _get_tile_size() * 0.5
    var max_x := world_rect.position.x + world_rect.size.x - tile_half
    var max_y := world_rect.position.y + world_rect.size.y - tile_half
    return Vector2(
        clampf(snapped_position.x, world_rect.position.x + tile_half, max_x),
        clampf(snapped_position.y, world_rect.position.y + tile_half, max_y)
    )

func _make_work_zone_rect(first_corner: Vector2, second_corner: Vector2) -> Rect2:
    var min_corner := Vector2(minf(first_corner.x, second_corner.x), minf(first_corner.y, second_corner.y))
    var max_corner := Vector2(maxf(first_corner.x, second_corner.x), maxf(first_corner.y, second_corner.y))
    var tile_size := _get_tile_size()
    var tile_half_vector := Vector2.ONE * tile_size * 0.5
    return Rect2(
        min_corner - tile_half_vector,
        (max_corner - min_corner) + Vector2.ONE * tile_size
    ).intersection(get_world_rect())
