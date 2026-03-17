extends Node2D
class_name FloatingText

@export var rise_speed: float = 26.0
@export var lifetime: float = 1.0

var remaining_lifetime: float = 0.0

@onready var chip: Panel = get_node_or_null("Chip") as Panel
@onready var label: Label = $Label as Label

func _ready() -> void:
	remaining_lifetime = lifetime

func configure(text_value: String, color: Color) -> void:
	if label == null:
		return
	label.text = text_value
	label.modulate = color

func _process(delta: float) -> void:
	if lifetime <= 0.0:
		queue_free()
		return

	remaining_lifetime -= delta
	position.y -= rise_speed * delta
	var alpha := clampf(remaining_lifetime / lifetime, 0.0, 1.0)
	if chip != null:
		var chip_modulate := chip.modulate
		chip_modulate.a = alpha
		chip.modulate = chip_modulate
	if label != null:
		var next_color := label.modulate
		next_color.a = alpha
		label.modulate = next_color

	if remaining_lifetime <= 0.0:
		queue_free()
