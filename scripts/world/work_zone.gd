extends Node2D
class_name WorkZone

const DEFAULT_AREA_COLOR := Color(0.18, 0.34, 0.30, 0.16)
const SELECTED_AREA_COLOR := Color(0.24, 0.45, 0.38, 0.26)
const HOVER_AREA_COLOR := Color(0.22, 0.40, 0.34, 0.20)
const DEFAULT_BORDER_COLOR := Color(0.42, 0.78, 0.68, 0.18)
const SELECTED_BORDER_COLOR := Color(0.58, 0.92, 0.78, 0.34)
const HOVER_BORDER_COLOR := Color(0.50, 0.86, 0.74, 0.26)
const LABEL_COLOR_FOCUS := Color(1.0, 1.0, 1.0, 1.0)
const LABEL_COLOR_IDLE := Color(0.89, 0.94, 0.91, 0.90)
const ICON_COLOR_FOCUS := Color(0.84, 0.98, 0.92, 0.96)
const ICON_COLOR_IDLE := Color(0.70, 0.94, 0.86, 0.90)

@export var display_name: String = "Work Zone"
@export var zone_size: Vector2 = Vector2(704.0, 512.0)

var is_selected: bool = false
var is_hovered: bool = false
var default_global_position: Vector2 = Vector2.ZERO
var default_zone_size: Vector2 = Vector2.ZERO

@onready var area: Polygon2D = $Area as Polygon2D
@onready var border: Polygon2D = $Border as Polygon2D
@onready var sprite: Sprite2D = get_node_or_null("Sprite") as Sprite2D
@onready var icon_label: Label = get_node_or_null("IconLabel") as Label
@onready var label: Label = $Label as Label

func _ready() -> void:
	add_to_group("work_zones")
	default_global_position = global_position
	default_zone_size = zone_size
	_refresh_visuals()

func contains_point(world_position: Vector2) -> bool:
	var local_point := to_local(world_position)
	var half_size := zone_size * 0.5
	return absf(local_point.x) <= half_size.x and absf(local_point.y) <= half_size.y

func set_selected(value: bool) -> void:
	if is_selected == value:
		return
	is_selected = value
	_refresh_visuals()

func set_hovered(value: bool) -> void:
	if is_hovered == value:
		return
	is_hovered = value
	_refresh_visuals()

func set_zone_from_world_rect(zone_rect: Rect2) -> void:
	if zone_rect.size.x <= 0.0 or zone_rect.size.y <= 0.0:
		return
	global_position = zone_rect.position + zone_rect.size * 0.5
	zone_size = zone_rect.size
	_refresh_visuals()

func reset_state() -> void:
	global_position = default_global_position
	zone_size = default_zone_size
	is_selected = false
	is_hovered = false
	_refresh_visuals()

func get_status_text() -> String:
	return "%s | %s | colonists can be restricted here" % [display_name, get_tile_summary()]

func get_tile_summary() -> String:
	var tile_counts := _get_tile_counts()
	return "%dx%d tiles" % [tile_counts.x, tile_counts.y]

func get_save_data() -> Dictionary:
	return {
		"global_position": global_position,
		"zone_size": zone_size,
	}

func apply_save_data(data: Dictionary) -> void:
	global_position = data.get("global_position", default_global_position)
	zone_size = data.get("zone_size", default_zone_size)
	is_selected = false
	_refresh_visuals()

func _refresh_visuals() -> void:
	var half_size := zone_size * 0.5
	var show_label := is_selected or is_hovered
	area.polygon = PackedVector2Array([
		Vector2(-half_size.x, -half_size.y),
		Vector2(half_size.x, -half_size.y),
		Vector2(half_size.x, half_size.y),
		Vector2(-half_size.x, half_size.y),
	])
	border.polygon = PackedVector2Array([
		Vector2(-(half_size.x + 16.0), -(half_size.y + 16.0)),
		Vector2(half_size.x + 16.0, -(half_size.y + 16.0)),
		Vector2(half_size.x + 16.0, half_size.y + 16.0),
		Vector2(-(half_size.x + 16.0), half_size.y + 16.0),
	])
	area.color = SELECTED_AREA_COLOR if is_selected else HOVER_AREA_COLOR if is_hovered else DEFAULT_AREA_COLOR
	border.color = SELECTED_BORDER_COLOR if is_selected else HOVER_BORDER_COLOR if is_hovered else DEFAULT_BORDER_COLOR
	_refresh_overlay_visuals(show_label)
	label.visible = show_label
	if show_label:
		label.modulate = LABEL_COLOR_FOCUS if is_selected or is_hovered else LABEL_COLOR_IDLE
		label.text = "%s\n%s work area" % [display_name, get_tile_summary()]

func _refresh_overlay_visuals(show_label: bool) -> void:
	if sprite != null:
		sprite.visible = show_label
		sprite.modulate = ICON_COLOR_FOCUS if is_selected or is_hovered else ICON_COLOR_IDLE
	if icon_label != null:
		icon_label.visible = show_label
		icon_label.modulate = LABEL_COLOR_FOCUS if is_selected or is_hovered else LABEL_COLOR_IDLE

func _get_tile_counts() -> Vector2i:
	var tile_size := maxf(float(GameState.run_config.get("tile_size", 32.0)), 1.0)
	return Vector2i(
		maxi(int(round(zone_size.x / tile_size)), 1),
		maxi(int(round(zone_size.y / tile_size)), 1)
	)
