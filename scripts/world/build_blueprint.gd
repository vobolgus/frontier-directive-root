extends Node2D
class_name BuildBlueprint

const BUILDING_SHELTER := "shelter"
const BUILDING_CAMPFIRE := "campfire"
const BUILDING_STOCKPILE := "stockpile"
const TEXTURE_SHELTER := preload("res://assets/world/placeholders/shelter.png")
const TEXTURE_CAMPFIRE := preload("res://assets/world/placeholders/campfire.png")
const TEXTURE_STOCKPILE := preload("res://assets/world/placeholders/stockpile.png")
const SPRITE_SIZE_SHELTER := Vector2(88.0, 64.0)
const SPRITE_SIZE_CAMPFIRE := Vector2(54.0, 54.0)
const SPRITE_SIZE_STOCKPILE := Vector2(136.0, 76.0)
const LABEL_COLOR_FOCUS := Color(0.92, 0.94, 0.92, 1.0)
const LABEL_COLOR_IDLE := Color(0.68, 0.72, 0.70, 0.85)
const ICON_COLOR_FOCUS := Color(0.90, 0.92, 0.88, 1.0)
const ICON_COLOR_COMPLETE := Color(0.12, 0.14, 0.16, 0.88)
const ICON_COLOR_BLUEPRINT := Color(0.60, 0.72, 0.82, 0.88)

@export var building_id: String = BUILDING_SHELTER
@export var display_name: String = "Shelter Blueprint"
@export var completed_name: String = "Shelter"
@export var build_seconds: float = 4.0
@export var base_priority: int = 2
@export var build_cost: Dictionary = {}
@export var craft_seconds: float = 3.0
@export var craft_base_priority: int = 2
@export var craft_input_resource: String = ""
@export var craft_input_amount: int = 0
@export var craft_output_resource: String = ""
@export var craft_output_amount: int = 0
@export var interaction_radius: float = 38.0
@export var blueprint_color: Color = Color(0.39, 0.67, 0.95, 0.35)
@export var built_color: Color = Color(0.63, 0.52, 0.36, 1.0)

var is_complete: bool = false
var is_selected: bool = false
var is_hovered: bool = false

@onready var blueprint_body: Polygon2D = $BlueprintBody as Polygon2D
@onready var built_body: Polygon2D = $BuiltBody as Polygon2D
@onready var sprite: Sprite2D = $Sprite as Sprite2D
@onready var selection_ring: Polygon2D = $SelectionRing as Polygon2D
@onready var accent: Polygon2D = $Accent as Polygon2D
@onready var icon_label: Label = $IconLabel as Label
@onready var label: Label = $Label as Label

func _ready() -> void:
	if not is_in_group("world_structures"):
		add_to_group("world_structures")
	_refresh_runtime_state()

func configure_building(config: Dictionary) -> void:
	building_id = str(config.get("building_id", BUILDING_SHELTER))
	display_name = str(config.get("display_name", display_name))
	completed_name = str(config.get("completed_name", completed_name))
	build_seconds = float(config.get("build_seconds", build_seconds))
	base_priority = int(config.get("base_priority", base_priority))
	build_cost = config.get("cost", build_cost).duplicate(true) if typeof(config.get("cost", build_cost)) == TYPE_DICTIONARY else {}
	craft_seconds = float(config.get("craft_seconds", craft_seconds))
	craft_base_priority = int(config.get("craft_base_priority", craft_base_priority))
	craft_input_resource = str(config.get("craft_input_resource", craft_input_resource))
	craft_input_amount = int(config.get("craft_input_amount", craft_input_amount))
	craft_output_resource = str(config.get("craft_output_resource", craft_output_resource))
	craft_output_amount = int(config.get("craft_output_amount", craft_output_amount))
	interaction_radius = float(config.get("interaction_radius", interaction_radius))
	blueprint_color = config.get("blueprint_color", blueprint_color)
	built_color = config.get("built_color", built_color)
	_refresh_runtime_state()

func mark_complete() -> void:
	is_complete = true
	_refresh_runtime_state()

func complete_craft_task() -> void:
	_refresh_runtime_state()

func contains_point(world_position: Vector2) -> bool:
	if not is_node_ready():
		return global_position.distance_to(world_position) <= interaction_radius

	var local_point := to_local(world_position)
	var shape_polygon := _get_active_shape_polygon()
	if shape_polygon.is_empty():
		return global_position.distance_to(world_position) <= interaction_radius

	return Geometry2D.is_point_in_polygon(local_point, shape_polygon)

func set_selected(value: bool) -> void:
	is_selected = value
	_refresh_runtime_state()

func set_hovered(value: bool) -> void:
	if is_hovered == value:
		return
	is_hovered = value
	_refresh_runtime_state()

func can_designate() -> bool:
	if not is_complete:
		return false
	if not _has_craft_recipe():
		return false
	if TaskManager.has_active_task_for_target(get_path()):
		return false
	return _has_craft_inputs_available()

func reserve_craft_inputs() -> bool:
	if craft_input_resource == "" or craft_input_amount <= 0:
		return false
	return GameState.consume_resource(craft_input_resource, craft_input_amount)

func get_status_text() -> String:
	if not is_complete:
		if build_cost.is_empty():
			return "%s | pending build" % display_name
		return "%s | pending build | costs %s" % [display_name, _get_build_cost_summary()]
	if building_id == BUILDING_CAMPFIRE:
		if not _has_craft_recipe():
			return "%s | ready" % completed_name
		if TaskManager.has_active_task_for_target(get_path()):
			return "%s | cooking | %d %s committed" % [completed_name, craft_input_amount, craft_input_resource]
		if _has_craft_inputs_available():
			return "%s | ready | %s | hot meals restore more hunger" % [completed_name, _get_craft_order_summary()]
		return "%s | waiting | need %d %s" % [completed_name, craft_input_amount, craft_input_resource]
	if building_id == BUILDING_STOCKPILE:
		return "%s | ready | haul destination" % completed_name
	return "%s | ready | rest and storm cover" % completed_name

func get_designation_feedback() -> String:
	if not is_complete:
		return "%s still needs to be built." % display_name
	if not _has_craft_recipe():
		return "%s has no active order." % completed_name
	if TaskManager.has_active_task_for_target(get_path()):
		return "%s is already cooking." % completed_name
	if _has_craft_inputs_available():
		return "Click %s to %s. Hot meals restore more hunger than raw food." % [completed_name, _get_craft_order_summary()]
	return "Need %d %s to cook at %s." % [craft_input_amount, craft_input_resource, completed_name]

func get_save_data() -> Dictionary:
	return {
		"name": name,
		"position": position,
		"building_id": building_id,
		"is_complete": is_complete,
	}

func apply_save_data(data: Dictionary) -> void:
	name = str(data.get("name", name))
	position = data.get("position", position)
	is_complete = bool(data.get("is_complete", false))
	is_selected = false
	_refresh_runtime_state()

func _refresh_runtime_state() -> void:
	if not is_node_ready():
		return
	_refresh_visuals()
	_refresh_groups()

func _refresh_visuals() -> void:
	_refresh_variant_visuals()
	var show_label := _should_show_world_label()
	blueprint_body.color = blueprint_color
	built_body.color = built_color
	blueprint_body.visible = not is_complete
	built_body.visible = is_complete
	if show_label:
		if is_complete:
			if building_id == BUILDING_CAMPFIRE:
				label.text = "%s\nCook hot meals" % completed_name
			elif building_id == BUILDING_STOCKPILE:
				label.text = "%s\nHaul destination" % completed_name
			elif building_id == BUILDING_SHELTER:
				label.text = "%s\nRest + cover" % completed_name
			else:
				label.text = completed_name
		else:
			if build_cost.is_empty():
				label.text = "%s\nPending build" % display_name
			else:
				label.text = "%s\nBuild %s" % [display_name, _get_build_cost_summary()]

	var selected_tint := Color(1.12, 1.12, 1.12, 1.0) if is_selected else Color(1.0, 1.0, 1.0, 1.0)
	if is_hovered and not is_selected:
		selected_tint = Color(1.06, 1.06, 1.06, 1.0)
	blueprint_body.self_modulate = selected_tint
	built_body.self_modulate = selected_tint
	if selection_ring != null:
		selection_ring.visible = is_selected or is_hovered
		selection_ring.color = Color(0.62, 0.72, 0.82, 0.32) if is_selected else Color(0.56, 0.68, 0.60, 0.20)
	if label != null:
		label.visible = show_label
		if show_label:
			label.modulate = LABEL_COLOR_FOCUS if is_selected or is_hovered else LABEL_COLOR_IDLE

func _refresh_variant_visuals() -> void:
	var body_polygon := _get_body_polygon_for_building()
	if blueprint_body != null:
		blueprint_body.polygon = body_polygon
	if built_body != null:
		built_body.polygon = body_polygon
	if sprite != null:
		var texture := _get_texture_for_building()
		sprite.texture = texture
		_fit_sprite_to_size(sprite, texture, _get_sprite_size_for_building())
		sprite.modulate = Color(1.0, 1.0, 1.0, 1.0) if is_complete else Color(0.74, 0.88, 1.0, 0.92)
	if accent != null:
		accent.polygon = _get_accent_polygon_for_building()
		accent.color = _get_accent_color_for_building()
		accent.self_modulate = Color(1.10, 1.10, 1.10, 1.0) if is_selected else Color(1.0, 1.0, 1.0, 1.0)
	if icon_label != null:
		icon_label.text = _get_icon_text_for_building()
		icon_label.modulate = _get_icon_label_modulate()

func _get_active_shape_polygon() -> PackedVector2Array:
	if is_complete and built_body != null:
		return built_body.polygon
	if blueprint_body != null:
		return blueprint_body.polygon
	return PackedVector2Array()

func _refresh_groups() -> void:
	_sync_completion_group("shelters", is_complete and building_id == BUILDING_SHELTER)
	_sync_completion_group("campfires", is_complete and building_id == BUILDING_CAMPFIRE)
	_sync_completion_group("stockpiles", is_complete and building_id == BUILDING_STOCKPILE)

func _sync_completion_group(group_name: String, should_be_present: bool) -> void:
	if should_be_present:
		if not is_in_group(group_name):
			add_to_group(group_name)
	elif is_in_group(group_name):
		remove_from_group(group_name)

func _has_craft_recipe() -> bool:
	return building_id == BUILDING_CAMPFIRE and craft_output_resource != ""

func _has_craft_inputs_available() -> bool:
	if craft_input_resource == "" or craft_input_amount <= 0:
		return false
	return GameState.get_resource(craft_input_resource) >= craft_input_amount

func _get_craft_order_summary() -> String:
	return "cook %d %s into %d %s" % [
		craft_input_amount,
		craft_input_resource,
		craft_output_amount,
		craft_output_resource,
	]

func _get_build_cost_summary() -> String:
	var parts: Array[String] = []
	for resource_id in build_cost.keys():
		parts.append("%d %s" % [int(build_cost[resource_id]), str(resource_id)])
	parts.sort()
	return ", ".join(parts)

func _get_body_polygon_for_building() -> PackedVector2Array:
	match building_id:
		BUILDING_CAMPFIRE:
			return PackedVector2Array([-22, 16, 0, -18, 22, 16])
		BUILDING_STOCKPILE:
			return PackedVector2Array([-40, -20, 40, -20, 40, 20, -40, 20])
		_:
			return PackedVector2Array([-32, -28, 32, -28, 32, 28, -32, 28])

func _get_accent_polygon_for_building() -> PackedVector2Array:
	match building_id:
		BUILDING_CAMPFIRE:
			return PackedVector2Array([0, -16, 8, 0, 0, 12, -8, 0])
		BUILDING_STOCKPILE:
			return PackedVector2Array([-16, 0, 0, -12, 16, 0, 0, 12])
		_:
			return PackedVector2Array([-12, 8, -12, -8, 12, -8, 12, 8])

func _get_accent_color_for_building() -> Color:
	match building_id:
		BUILDING_CAMPFIRE:
			return Color(0.82, 0.60, 0.32, 0.85)
		BUILDING_STOCKPILE:
			return Color(0.70, 0.64, 0.44, 0.85)
		_:
			return Color(0.62, 0.72, 0.54, 0.85)

func _get_icon_text_for_building() -> String:
	match building_id:
		BUILDING_CAMPFIRE:
			return "FIRE"
		BUILDING_STOCKPILE:
			return "STOCK"
		_:
			return "HUT"

func _get_texture_for_building() -> Texture2D:
	match building_id:
		BUILDING_CAMPFIRE:
			return TEXTURE_CAMPFIRE
		BUILDING_STOCKPILE:
			return TEXTURE_STOCKPILE
		_:
			return TEXTURE_SHELTER

func _get_sprite_size_for_building() -> Vector2:
	match building_id:
		BUILDING_CAMPFIRE:
			return SPRITE_SIZE_CAMPFIRE
		BUILDING_STOCKPILE:
			return SPRITE_SIZE_STOCKPILE
		_:
			return SPRITE_SIZE_SHELTER

func _fit_sprite_to_size(target_sprite: Sprite2D, texture: Texture2D, max_size: Vector2) -> void:
	if target_sprite == null or texture == null:
		return
	var texture_size := texture.get_size()
	if texture_size.x <= 0.0 or texture_size.y <= 0.0:
		return
	var scale_factor := minf(max_size.x / texture_size.x, max_size.y / texture_size.y)
	target_sprite.scale = Vector2.ONE * scale_factor

func _should_show_world_label() -> bool:
	if not is_complete:
		return true
	return is_selected or is_hovered or TaskManager.has_active_task_for_target(get_path())

func _get_icon_label_modulate() -> Color:
	if is_selected or is_hovered:
		return ICON_COLOR_FOCUS
	if is_complete:
		return ICON_COLOR_COMPLETE
	return ICON_COLOR_BLUEPRINT
