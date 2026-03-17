extends Node2D
class_name StockpileZone

@export var display_name: String = "Stockpile"

const STOCKPILE_TEXTURE := preload("res://assets/world/placeholders/stockpile.png")
const STOCKPILE_SPRITE_SIZE := Vector2(160.0, 80.0)
const LABEL_COLOR_IDLE := Color(0.91, 0.88, 0.80, 0.72)
const LABEL_COLOR_FOCUS := Color(1.0, 0.98, 0.92, 0.98)
const ICON_COLOR_IDLE := Color(0.88, 0.84, 0.74, 0.92)
const ICON_COLOR_FOCUS := Color(1.0, 0.98, 0.92, 1.0)
const AREA_COLOR_IDLE := Color(0.33, 0.29, 0.20, 0.90)
const AREA_COLOR_HOVER := Color(0.40, 0.34, 0.22, 0.94)
const AREA_COLOR_SELECTED := Color(0.47, 0.40, 0.24, 0.98)
const BORDER_COLOR_IDLE := Color(0.58, 0.50, 0.32, 0.35)
const BORDER_COLOR_HOVER := Color(0.78, 0.68, 0.42, 0.55)
const BORDER_COLOR_SELECTED := Color(0.90, 0.78, 0.48, 0.70)

var is_selected: bool = false
var is_hovered: bool = false

@onready var area: Polygon2D = $Area as Polygon2D
@onready var border: Polygon2D = $Border as Polygon2D
@onready var icon_label: Label = get_node_or_null("IconLabel") as Label
@onready var label: Label = $Label as Label
@onready var sprite: Sprite2D = $Sprite as Sprite2D

func _ready() -> void:
	add_to_group("stockpiles")
	if sprite != null:
		sprite.texture = STOCKPILE_TEXTURE
		_fit_sprite_to_size(sprite, STOCKPILE_TEXTURE, STOCKPILE_SPRITE_SIZE)
	_refresh_visuals()

func contains_point(world_position: Vector2) -> bool:
	var local_point := to_local(world_position)
	return absf(local_point.x) <= 96.0 and absf(local_point.y) <= 48.0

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

func get_status_text() -> String:
	return "%s | haul destination" % display_name

func get_designation_feedback() -> String:
	return "%s stores hauled materials for builders and colony tasks." % display_name

func _refresh_visuals() -> void:
	var show_label := is_selected or is_hovered
	if area != null:
		area.color = AREA_COLOR_SELECTED if is_selected else AREA_COLOR_HOVER if is_hovered else AREA_COLOR_IDLE
	if border != null:
		border.color = BORDER_COLOR_SELECTED if is_selected else BORDER_COLOR_HOVER if is_hovered else BORDER_COLOR_IDLE
	if sprite != null:
		sprite.modulate = ICON_COLOR_FOCUS if is_selected or is_hovered else Color(1.0, 1.0, 1.0, 1.0)
	if icon_label != null:
		icon_label.text = "PILE"
		icon_label.modulate = ICON_COLOR_FOCUS if is_selected or is_hovered else ICON_COLOR_IDLE
	if label != null:
		label.visible = show_label
		label.text = "%s\nHaul destination" % display_name
		label.modulate = LABEL_COLOR_FOCUS if is_selected or is_hovered else LABEL_COLOR_IDLE

func _fit_sprite_to_size(target_sprite: Sprite2D, texture: Texture2D, max_size: Vector2) -> void:
	if target_sprite == null or texture == null:
		return
	var texture_size := texture.get_size()
	if texture_size.x <= 0.0 or texture_size.y <= 0.0:
		return
	var scale_factor := minf(max_size.x / texture_size.x, max_size.y / texture_size.y)
	target_sprite.scale = Vector2.ONE * scale_factor
