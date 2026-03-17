extends Node2D
class_name HarvestNode

const COLOR_READY := Color(0.28, 0.56, 0.34, 1.0)
const COLOR_READY_SELECTED := Color(0.36, 0.66, 0.42, 1.0)
const COLOR_READY_HOVER := Color(0.32, 0.62, 0.38, 1.0)
const COLOR_DESIGNATED := Color(0.68, 0.58, 0.28, 1.0)
const COLOR_DEPLETED := Color(0.34, 0.36, 0.36, 0.8)
const COLOR_RING_SELECTED := Color(0.86, 0.80, 0.56, 0.35)
const COLOR_RING_HOVER := Color(0.62, 0.72, 0.56, 0.25)
const COLOR_RING_DESIGNATED := Color(0.82, 0.72, 0.36, 0.40)
const COLOR_RING_DEPLETED := Color(0.52, 0.54, 0.54, 0.22)
const LABEL_COLOR_FOCUS := Color(0.92, 0.94, 0.92, 1.0)
const LABEL_COLOR_IDLE := Color(0.72, 0.76, 0.72, 0.85)
const ICON_COLOR_FOCUS := Color(0.90, 0.92, 0.88, 1.0)
const ICON_COLOR_READY := Color(0.10, 0.14, 0.16, 0.88)
const ICON_COLOR_DEPLETED := Color(0.48, 0.50, 0.50, 0.80)
const TEXTURE_FOOD := preload("res://assets/world/placeholders/food_bush.png")
const TEXTURE_WOOD := preload("res://assets/world/placeholders/wood_tree.png")
const TEXTURE_SCRAP := preload("res://assets/world/placeholders/scrap_crate.png")
const TEXTURE_DATA := preload("res://assets/world/placeholders/data_cache.png")
const VARIANT_FOOD := "food"
const VARIANT_WOOD := "wood"
const VARIANT_SCRAP := "scrap"
const VARIANT_DATA := "data"
const SPRITE_SIZE_FOOD := Vector2(56.0, 56.0)
const SPRITE_SIZE_WOOD := Vector2(64.0, 72.0)
const SPRITE_SIZE_SCRAP := Vector2(56.0, 44.0)
const SPRITE_SIZE_DATA := Vector2(60.0, 60.0)

@export var display_name: String = "Berry Bush"
@export_enum("gather", "haul", "research") var job_type: String = "gather"
@export var resource_id: String = "food"
@export var task_seconds: float = 2.0
@export var reward_amount: int = 1
@export var base_priority: int = 3
@export var max_harvests: int = 3
@export var radius: float = 16.0

var remaining_harvests: int = 0
var is_selected: bool = false
var is_hovered: bool = false
var is_designated: bool = false
var active_task_id: int = -1

@onready var body: Polygon2D = $Body as Polygon2D
@onready var selection_ring: Polygon2D = $SelectionRing as Polygon2D
@onready var sprite: Sprite2D = $Sprite as Sprite2D
@onready var designation_marker: Polygon2D = $DesignationMarker as Polygon2D
@onready var accent: Polygon2D = $Accent as Polygon2D
@onready var icon_label: Label = $IconLabel as Label
@onready var label: Label = $Label as Label

func _ready() -> void:
    remaining_harvests = max_harvests
    add_to_group("harvest_nodes")
    if not EventBus.task_cancelled.is_connected(_on_task_cancelled):
        EventBus.task_cancelled.connect(_on_task_cancelled)
    _refresh_visuals()

func contains_point(world_position: Vector2) -> bool:
    var local_point := to_local(world_position)
    var click_polygon := _get_click_polygon()
    if not click_polygon.is_empty() and Geometry2D.is_point_in_polygon(local_point, click_polygon):
        return true
    return global_position.distance_to(world_position) <= radius

func can_designate() -> bool:
    return remaining_harvests > 0 and not is_designated

func set_selected(value: bool) -> void:
    is_selected = value
    _refresh_visuals()

func set_hovered(value: bool) -> void:
    if is_hovered == value:
        return
    is_hovered = value
    _refresh_visuals()

func mark_designated(task_id: int) -> void:
    is_designated = true
    active_task_id = task_id
    _refresh_visuals()

func clear_designation() -> void:
    is_designated = false
    active_task_id = -1
    _refresh_visuals()

func consume_harvest() -> void:
    if remaining_harvests > 0:
        remaining_harvests -= 1
    clear_designation()

func reset_state() -> void:
    remaining_harvests = max_harvests
    is_selected = false
    is_hovered = false
    is_designated = false
    active_task_id = -1
    _refresh_visuals()

func get_status_text() -> String:
    if remaining_harvests <= 0:
        return "%s | depleted" % display_name
    if is_designated:
        return "%s | %s designated | %d left" % [display_name, job_type, remaining_harvests]
    return "%s | %s ready | %d left" % [display_name, job_type, remaining_harvests]

func get_designation_feedback() -> String:
    if remaining_harvests <= 0:
        return "%s is depleted." % display_name
    if is_designated:
        return "%s is already designated." % display_name
    if job_type == "haul":
        return "Designate %s for hauling." % display_name
    if job_type == "research":
        return "Designate %s for research." % display_name
    return "Designate %s for gathering." % display_name

func get_save_data() -> Dictionary:
    return {
        "remaining_harvests": remaining_harvests,
        "is_designated": is_designated,
        "active_task_id": active_task_id,
    }

func apply_save_data(data: Dictionary) -> void:
    remaining_harvests = clampi(int(data.get("remaining_harvests", max_harvests)), 0, max_harvests)
    is_designated = bool(data.get("is_designated", false))
    active_task_id = int(data.get("active_task_id", -1))
    is_selected = false
    _refresh_visuals()

func _on_task_cancelled(task_id: int, _reason: String) -> void:
    if task_id != active_task_id:
        return
    clear_designation()

func _refresh_visuals() -> void:
    _refresh_variant_visuals()
    var show_label := _should_show_world_label()

    if remaining_harvests <= 0:
        body.color = COLOR_DEPLETED
        selection_ring.color = COLOR_RING_DEPLETED
        selection_ring.visible = is_selected or is_hovered
    elif is_designated:
        body.color = COLOR_DESIGNATED
        selection_ring.color = COLOR_RING_DESIGNATED
        selection_ring.visible = true
    elif is_selected:
        body.color = COLOR_READY_SELECTED
        selection_ring.color = COLOR_RING_SELECTED
        selection_ring.visible = true
    elif is_hovered:
        body.color = COLOR_READY_HOVER
        selection_ring.color = COLOR_RING_HOVER
        selection_ring.visible = true
    else:
        body.color = COLOR_READY
        selection_ring.visible = false

    if designation_marker != null:
        designation_marker.visible = is_designated and remaining_harvests > 0
        designation_marker.self_modulate = Color(1.08, 1.08, 1.08, 1.0) if is_selected else Color(1.0, 1.0, 1.0, 1.0)

    label.visible = show_label
    if show_label:
        label.text = "%s\nx%d" % [display_name, remaining_harvests]
        label.modulate = LABEL_COLOR_FOCUS if is_selected or is_hovered else LABEL_COLOR_IDLE

func _refresh_variant_visuals() -> void:
    var variant := _get_visual_variant()
    if body != null:
        body.polygon = _get_body_polygon_for_variant(variant)
    if sprite != null:
        var texture := _get_texture_for_variant(variant)
        sprite.texture = texture
        _fit_sprite_to_size(sprite, texture, _get_sprite_size_for_variant(variant))
        sprite.modulate = Color(1.0, 1.0, 1.0, 1.0) if remaining_harvests > 0 else Color(0.55, 0.55, 0.55, 0.92)
    if accent != null:
        accent.polygon = _get_accent_polygon_for_variant(variant)
        accent.color = _get_accent_color_for_variant(variant)
        accent.self_modulate = Color(1.10, 1.10, 1.10, 1.0) if is_selected else Color(1.0, 1.0, 1.0, 1.0)
    if icon_label != null:
        icon_label.text = _get_icon_text_for_variant(variant)
        icon_label.modulate = _get_icon_label_modulate()

func _get_visual_variant() -> String:
    if resource_id == "food":
        return VARIANT_FOOD
    if resource_id == "wood":
        return VARIANT_WOOD
    if resource_id == "scrap":
        return VARIANT_SCRAP
    if resource_id == "data" or job_type == "research":
        return VARIANT_DATA
    return VARIANT_FOOD

func _get_body_polygon_for_variant(variant: String) -> PackedVector2Array:
    match variant:
        VARIANT_WOOD:
            return PackedVector2Array([-10, 14, 0, -18, 10, 14])
        VARIANT_SCRAP:
            return PackedVector2Array([-16, -12, 16, -12, 16, 12, -16, 12])
        VARIANT_DATA:
            return PackedVector2Array([-14, 0, -6, -14, 8, -14, 16, 0, 8, 14, -6, 14])
        _:
            return PackedVector2Array([-16, 0, 0, -16, 16, 0, 0, 16])

func _get_click_polygon() -> PackedVector2Array:
    if selection_ring != null and not selection_ring.polygon.is_empty():
        return selection_ring.polygon
    if body != null and not body.polygon.is_empty():
        return body.polygon
    return PackedVector2Array()

func _get_accent_polygon_for_variant(variant: String) -> PackedVector2Array:
    match variant:
        VARIANT_WOOD:
            return PackedVector2Array([-6, 6, 0, -10, 6, 6])
        VARIANT_SCRAP:
            return PackedVector2Array([-10, -4, 10, -4, 10, 4, -10, 4])
        VARIANT_DATA:
            return PackedVector2Array([0, -10, 8, 0, 0, 10, -8, 0])
        _:
            return PackedVector2Array([-10, 0, 0, -10, 10, 0, 0, 10])

func _get_accent_color_for_variant(variant: String) -> Color:
    match variant:
        VARIANT_WOOD:
            return Color(0.62, 0.72, 0.44, 0.85)
        VARIANT_SCRAP:
            return Color(0.64, 0.70, 0.74, 0.85)
        VARIANT_DATA:
            return Color(0.46, 0.72, 0.80, 0.85)
        _:
            return Color(0.78, 0.50, 0.58, 0.85)

func _get_icon_text_for_variant(variant: String) -> String:
    match variant:
        VARIANT_WOOD:
            return "WOOD"
        VARIANT_SCRAP:
            return "SCRAP"
        VARIANT_DATA:
            return "DATA"
        _:
            return "FOOD"

func _get_texture_for_variant(variant: String) -> Texture2D:
    match variant:
        VARIANT_WOOD:
            return TEXTURE_WOOD
        VARIANT_SCRAP:
            return TEXTURE_SCRAP
        VARIANT_DATA:
            return TEXTURE_DATA
        _:
            return TEXTURE_FOOD

func _get_sprite_size_for_variant(variant: String) -> Vector2:
    match variant:
        VARIANT_WOOD:
            return SPRITE_SIZE_WOOD
        VARIANT_SCRAP:
            return SPRITE_SIZE_SCRAP
        VARIANT_DATA:
            return SPRITE_SIZE_DATA
        _:
            return SPRITE_SIZE_FOOD

func _fit_sprite_to_size(target_sprite: Sprite2D, texture: Texture2D, max_size: Vector2) -> void:
    if target_sprite == null or texture == null:
        return
    var texture_size := texture.get_size()
    if texture_size.x <= 0.0 or texture_size.y <= 0.0:
        return
    var scale_factor := minf(max_size.x / texture_size.x, max_size.y / texture_size.y)
    target_sprite.scale = Vector2.ONE * scale_factor

func _should_show_world_label() -> bool:
    return remaining_harvests <= 0 or is_designated or is_selected or is_hovered

func _get_icon_label_modulate() -> Color:
    if remaining_harvests <= 0:
        return ICON_COLOR_DEPLETED
    if is_selected or is_hovered:
        return ICON_COLOR_FOCUS
    return ICON_COLOR_READY
