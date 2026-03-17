extends Node2D
class_name RepairAnchor

const COLOR_STABLE := Color(0.22, 0.44, 0.58, 1.0)
const COLOR_DAMAGED := Color(0.72, 0.30, 0.24, 1.0)
const COLOR_ALERT_RING := Color(0.82, 0.40, 0.34, 0.28)
const LABEL_COLOR_STABLE := Color(0.68, 0.74, 0.78, 0.78)
const LABEL_COLOR_DAMAGED := Color(0.88, 0.72, 0.64, 0.92)
const TEXTURE_RATION_COOLER := preload("res://assets/world/placeholders/ration_cooler.png")
const TEXTURE_SIGNAL_MAST := preload("res://assets/world/placeholders/signal_mast.png")
const SPRITE_SIZE_RATION_COOLER := Vector2(112.0, 72.0)
const SPRITE_SIZE_SIGNAL_MAST := Vector2(72.0, 128.0)

@export var display_name: String = "Ration Cooler"
@export var crisis_id: String = "dust_storm"
@export var emergency_task_seconds: float = 5.0
@export var emergency_base_priority: int = 5

var is_damaged: bool = false

@onready var alert_ring: Polygon2D = $AlertRing as Polygon2D
@onready var body: Polygon2D = $Body as Polygon2D
@onready var sprite: Sprite2D = $Sprite as Sprite2D
@onready var alert_chip: Panel = get_node_or_null("AlertChip") as Panel
@onready var alert_label: Label = $AlertLabel as Label
@onready var label: Label = $Label as Label

func _ready() -> void:
	add_to_group("repair_anchors")
	if sprite != null:
		var texture := _get_texture_for_anchor()
		sprite.texture = texture
		_fit_sprite_to_size(sprite, texture, _get_sprite_size_for_anchor())
	_refresh_visuals()

func _process(_delta: float) -> void:
	if not is_damaged:
		return
	_refresh_alert_visuals()

func activate_crisis() -> void:
	is_damaged = true
	_refresh_visuals()

func mark_complete() -> void:
	if not is_damaged:
		return

	is_damaged = false
	_refresh_visuals()
	EventBus.crisis_cleared.emit(crisis_id)

func reset_state() -> void:
	is_damaged = false
	_refresh_visuals()

func get_save_data() -> Dictionary:
	return {
		"is_damaged": is_damaged,
	}

func apply_save_data(data: Dictionary) -> void:
	is_damaged = bool(data.get("is_damaged", false))
	_refresh_visuals()

func _refresh_visuals() -> void:
	var show_label := is_damaged
	if alert_ring != null:
		alert_ring.visible = is_damaged
	if is_damaged:
		body.color = COLOR_DAMAGED
		if sprite != null:
			sprite.modulate = COLOR_DAMAGED
		label.text = "%s\nDamaged" % display_name
		label.modulate = LABEL_COLOR_DAMAGED
	else:
		body.color = COLOR_STABLE
		if sprite != null:
			sprite.modulate = COLOR_STABLE
		label.text = "%s\nStable" % display_name
		label.modulate = LABEL_COLOR_STABLE
	if alert_label != null:
		alert_label.visible = is_damaged
	if alert_chip != null:
		alert_chip.visible = is_damaged
	if label != null:
		label.visible = show_label
	_refresh_alert_visuals()

func _refresh_alert_visuals() -> void:
	if alert_ring != null:
		if is_damaged:
			var pulse := _get_alert_pulse(0.24, 0.18)
			alert_ring.color = COLOR_ALERT_RING
			alert_ring.color.a = pulse
		else:
			alert_ring.visible = false
	if alert_label != null:
		if is_damaged:
			var pulse_modulate := _get_alert_pulse(0.88, 0.22)
			alert_label.modulate = Color(pulse_modulate, 0.82, 0.74, 0.98)
		else:
			alert_label.visible = false
	if alert_chip != null and not is_damaged:
		alert_chip.visible = false

func _get_alert_pulse(base: float, amplitude: float) -> float:
	return base + amplitude * (0.5 + 0.5 * sin(Time.get_ticks_msec() / 180.0))

func _get_texture_for_anchor() -> Texture2D:
	if crisis_id == "signal_blackout":
		return TEXTURE_SIGNAL_MAST
	return TEXTURE_RATION_COOLER

func _get_sprite_size_for_anchor() -> Vector2:
	if crisis_id == "signal_blackout":
		return SPRITE_SIZE_SIGNAL_MAST
	return SPRITE_SIZE_RATION_COOLER

func _fit_sprite_to_size(target_sprite: Sprite2D, texture: Texture2D, max_size: Vector2) -> void:
	if target_sprite == null or texture == null:
		return
	var texture_size := texture.get_size()
	if texture_size.x <= 0.0 or texture_size.y <= 0.0:
		return
	var scale_factor := minf(max_size.x / texture_size.x, max_size.y / texture_size.y)
	target_sprite.scale = Vector2.ONE * scale_factor
