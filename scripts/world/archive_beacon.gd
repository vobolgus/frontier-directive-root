extends Node2D
class_name ArchiveBeacon

const BUILDING_DATA_PATH := "res://data/buildings.json"
const BUILDING_ID := "archive_beacon"

const COLOR_IDLE := Color(0.26, 0.36, 0.48, 1.0)
const COLOR_SELECTED := Color(0.36, 0.48, 0.62, 1.0)
const COLOR_HOVER := Color(0.32, 0.42, 0.56, 1.0)
const COLOR_DESIGNATED := Color(0.68, 0.58, 0.28, 1.0)
const COLOR_COMPLETE := Color(0.48, 0.68, 0.52, 1.0)
const COLOR_RING_SELECTED := Color(0.56, 0.68, 0.80, 0.32)
const COLOR_RING_HOVER := Color(0.50, 0.66, 0.58, 0.22)
const COLOR_RING_DESIGNATED := Color(0.82, 0.72, 0.36, 0.40)
const COLOR_RING_COMPLETE := Color(0.48, 0.72, 0.52, 0.30)
const LABEL_COLOR_FOCUS := Color(0.92, 0.94, 0.92, 1.0)
const LABEL_COLOR_IDLE := Color(0.68, 0.74, 0.78, 0.85)
const ICON_COLOR_FOCUS := Color(0.90, 0.92, 0.90, 1.0)
const ICON_COLOR_IDLE := Color(0.12, 0.14, 0.18, 0.88)
const BEACON_TEXTURE := preload("res://assets/world/placeholders/archive_beacon.png")
const BEACON_SPRITE_SIZE := Vector2(104.0, 104.0)

@export var display_name: String = "Archive Beacon"
@export var task_seconds: float = 6.0
@export var base_priority: int = 4
@export var required_wood: int = 6
@export var required_scrap: int = 4
@export var required_data: int = 2
@export var radius: float = 32.0

var is_selected: bool = false
var is_hovered: bool = false
var is_designated: bool = false
var is_complete: bool = false
var active_task_id: int = -1

@onready var body: Polygon2D = $Body as Polygon2D
@onready var selection_ring: Polygon2D = $SelectionRing as Polygon2D
@onready var sprite: Sprite2D = $Sprite as Sprite2D
@onready var accent: Polygon2D = $Accent as Polygon2D
@onready var icon_label: Label = $IconLabel as Label
@onready var label: Label = $Label as Label

func _ready() -> void:
    add_to_group("archive_beacons")
    _apply_cost_from_building_data()
    if sprite != null:
        sprite.texture = BEACON_TEXTURE
        _fit_sprite_to_size(sprite, BEACON_TEXTURE, BEACON_SPRITE_SIZE)
    _refresh_visuals()

func _process(_delta: float) -> void:
    if not is_designated and not is_complete:
        _refresh_visuals()

func contains_point(world_position: Vector2) -> bool:
    return global_position.distance_to(world_position) <= radius

func can_designate() -> bool:
    return not is_complete and not is_designated and _is_beacon_unlocked() and _has_required_resources()

func set_selected(value: bool) -> void:
    is_selected = value
    _refresh_visuals()

func set_hovered(value: bool) -> void:
    if is_hovered == value:
        return
    is_hovered = value
    _refresh_visuals()

func try_allocate_materials() -> bool:
    var consumed_resources: Array[Dictionary] = []
    for requirement in _get_required_resources():
        var resource_id := str(requirement.get("id", ""))
        var amount := int(requirement.get("amount", 0))
        if amount <= 0:
            continue
        if GameState.consume_resource(resource_id, amount):
            consumed_resources.append({"id": resource_id, "amount": amount})
            continue
        for consumed_requirement in consumed_resources:
            GameState.add_resource(
                str(consumed_requirement.get("id", "")),
                int(consumed_requirement.get("amount", 0))
            )
        return false
    return true

func mark_designated(task_id: int) -> void:
    is_designated = true
    active_task_id = task_id
    _refresh_visuals()

func mark_complete() -> void:
    if is_complete:
        return

    is_complete = true
    is_designated = false
    active_task_id = -1
    _refresh_visuals()
    EventBus.archive_beacon_completed.emit()

func reset_state() -> void:
    is_selected = false
    is_hovered = false
    is_designated = false
    is_complete = false
    active_task_id = -1
    _refresh_visuals()

func get_status_text() -> String:
    if is_complete:
        return "%s | online | archive uplink ready" % display_name
    if is_designated:
        return "%s | charging | materials committed" % display_name
    if not RunDirector.crisis_fired:
        return "%s | locked | survive the first threat before charging" % display_name
    if RunDirector.active_crisis_id != "":
        return "%s | blocked | clear the current threat first" % display_name
    if _has_required_resources():
        return "%s | ready | costs %s" % [display_name, get_requirement_summary()]
    return "%s | waiting | needs %s" % [display_name, get_requirement_summary()]

func get_designation_feedback() -> String:
    if is_complete:
        return "%s is already online." % display_name
    if is_designated:
        return "%s is already charging." % display_name
    if not RunDirector.crisis_fired:
        return "Survive the first threat before charging %s." % display_name
    if RunDirector.active_crisis_id != "":
        return "Clear the current threat before charging %s." % display_name
    if _has_required_resources():
        return "Charge %s for %s." % [display_name, get_requirement_summary()]
    return "Need %s to charge %s." % [get_requirement_summary(), display_name]

func get_milestone_text() -> String:
    if is_complete:
        return "Milestone: Archive Beacon online"
    if is_designated:
        return "Milestone: Archive Beacon charging"
    if not RunDirector.crisis_fired:
        return "Milestone: survive the first threat before charging the Archive Beacon"
    if RunDirector.active_crisis_id != "":
        return "Milestone: clear the active threat before charging the Archive Beacon"
    if _has_required_resources():
        return "Milestone: Archive Beacon ready to charge"
    return "Milestone: gather %s for the Archive Beacon" % get_requirement_summary()

func get_save_data() -> Dictionary:
    return {
        "is_designated": is_designated,
        "is_complete": is_complete,
        "active_task_id": active_task_id,
    }

func apply_save_data(data: Dictionary) -> void:
    is_selected = false
    is_designated = bool(data.get("is_designated", false))
    is_complete = bool(data.get("is_complete", false))
    active_task_id = int(data.get("active_task_id", -1))
    _refresh_visuals()

func _has_required_resources() -> bool:
    for requirement in _get_required_resources():
        var resource_id := str(requirement.get("id", ""))
        var amount := int(requirement.get("amount", 0))
        if amount <= 0:
            continue
        if GameState.get_resource(resource_id) < amount:
            return false
    return true

func get_requirement_summary(compact: bool = false) -> String:
    var parts: Array[String] = []
    for requirement in _get_required_resources():
        var amount := int(requirement.get("amount", 0))
        if amount <= 0:
            continue
        if compact:
            parts.append("%d%s" % [amount, str(requirement.get("short", ""))])
        else:
            parts.append("%d %s" % [amount, str(requirement.get("id", ""))])
    return " / ".join(parts)

func get_missing_requirement_summary(compact: bool = false) -> String:
    var parts: Array[String] = []
    for requirement in _get_required_resources():
        var resource_id := str(requirement.get("id", ""))
        var amount := int(requirement.get("amount", 0))
        if amount <= 0:
            continue
        var missing_amount := maxi(amount - GameState.get_resource(resource_id), 0)
        if missing_amount <= 0:
            continue
        if compact:
            parts.append("%d%s" % [missing_amount, str(requirement.get("short", ""))])
        else:
            parts.append("%d %s" % [missing_amount, resource_id])
    return " / ".join(parts)

func _is_beacon_unlocked() -> bool:
    return RunDirector.crisis_fired and RunDirector.active_crisis_id == ""

func _refresh_visuals() -> void:
    var show_label := _should_show_world_label()
    if accent != null:
        accent.color = Color(0.78, 0.95, 0.98, 0.92)
        accent.self_modulate = Color(1.08, 1.08, 1.08, 1.0) if is_selected else Color(1.0, 1.0, 1.0, 1.0)
    if sprite != null:
        sprite.modulate = COLOR_COMPLETE if is_complete else COLOR_DESIGNATED if is_designated else COLOR_SELECTED if is_selected else COLOR_IDLE
    if icon_label != null:
        icon_label.modulate = _get_icon_label_modulate()

    if is_complete:
        body.color = COLOR_COMPLETE
        selection_ring.color = COLOR_RING_COMPLETE
        selection_ring.visible = true
        label.visible = show_label
        label.text = "%s\nOnline" % display_name
        label.modulate = _get_label_modulate()
        if icon_label != null:
            icon_label.text = "LIVE"
        return

    if is_designated:
        body.color = COLOR_DESIGNATED
        selection_ring.color = COLOR_RING_DESIGNATED
        selection_ring.visible = true
        label.visible = show_label
        label.text = "%s\nCharging" % display_name
        label.modulate = _get_label_modulate()
        if icon_label != null:
            icon_label.text = "ARCH"
        return

    if is_selected:
        body.color = COLOR_SELECTED
        selection_ring.color = COLOR_RING_SELECTED
        selection_ring.visible = true
    elif is_hovered:
        body.color = COLOR_HOVER
        selection_ring.color = COLOR_RING_HOVER
        selection_ring.visible = true
    else:
        body.color = COLOR_IDLE
        selection_ring.visible = false

    label.visible = show_label
    label.text = "%s\n%s" % [display_name, _get_label_suffix()]
    label.modulate = _get_label_modulate()
    if icon_label != null:
        icon_label.text = "ARCH"

func _get_label_modulate() -> Color:
    return LABEL_COLOR_FOCUS if is_selected or is_hovered else LABEL_COLOR_IDLE

func _get_icon_label_modulate() -> Color:
    if is_selected or is_hovered:
        return ICON_COLOR_FOCUS
    return ICON_COLOR_IDLE

func _fit_sprite_to_size(target_sprite: Sprite2D, texture: Texture2D, max_size: Vector2) -> void:
    if target_sprite == null or texture == null:
        return
    var texture_size := texture.get_size()
    if texture_size.x <= 0.0 or texture_size.y <= 0.0:
        return
    var scale_factor := minf(max_size.x / texture_size.x, max_size.y / texture_size.y)
    target_sprite.scale = Vector2.ONE * scale_factor

func _get_label_suffix() -> String:
    if not RunDirector.crisis_fired:
        return "Locked"
    if RunDirector.active_crisis_id != "":
        return "Blocked"
    if _has_required_resources():
        return "Ready"
    return get_requirement_summary(true)

func _should_show_world_label() -> bool:
    return is_complete or is_designated or is_selected or is_hovered

func _get_required_resources() -> Array[Dictionary]:
    return [
        {"id": "wood", "amount": required_wood, "short": "W"},
        {"id": "scrap", "amount": required_scrap, "short": "S"},
        {"id": GameState.RESOURCE_DATA, "amount": required_data, "short": "D"},
    ]

func _apply_cost_from_building_data() -> void:
    var cost := _load_cost_from_building_data()
    if cost.is_empty():
        return
    required_wood = maxi(int(cost.get("wood", required_wood)), 0)
    required_scrap = maxi(int(cost.get("scrap", required_scrap)), 0)
    required_data = maxi(int(cost.get(GameState.RESOURCE_DATA, required_data)), 0)

func _load_cost_from_building_data() -> Dictionary:
    if not FileAccess.file_exists(BUILDING_DATA_PATH):
        return {}
    var file := FileAccess.open(BUILDING_DATA_PATH, FileAccess.READ)
    if file == null:
        return {}
    var parsed = JSON.parse_string(file.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY:
        return {}

    var building_entries: Array = parsed.get("buildings", [])
    for entry in building_entries:
        if typeof(entry) != TYPE_DICTIONARY:
            continue
        var building_entry: Dictionary = entry
        if str(building_entry.get("id", "")) != BUILDING_ID:
            continue
        var raw_cost = building_entry.get("cost", {})
        if typeof(raw_cost) == TYPE_DICTIONARY:
            return (raw_cost as Dictionary).duplicate(true)
        return {}
    return {}
