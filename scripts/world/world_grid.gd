extends Node2D
class_name WorldGrid

const DEFAULT_TILE_SIZE := 32
const DEFAULT_MAP_SIZE_TILES := Vector2i(60, 34)
const DEFAULT_GRID_COLOR := Color(0.62, 0.70, 0.74, 0.11)
const DEFAULT_AXIS_COLOR := Color(0.82, 0.88, 0.92, 0.18)

var world_size: Vector2 = Vector2(1920.0, 1088.0)
var tile_size: int = DEFAULT_TILE_SIZE

func _ready() -> void:
	_sync_from_config()
	queue_redraw()

func _draw() -> void:
	var width := int(world_size.x)
	var height := int(world_size.y)
	var step := maxi(tile_size, 1)

	for x in range(0, width + 1, step):
		var color := DEFAULT_AXIS_COLOR if x == 0 else DEFAULT_GRID_COLOR
		draw_line(Vector2(x, 0.0), Vector2(x, height), color, 1.0)

	for y in range(0, height + 1, step):
		var color := DEFAULT_AXIS_COLOR if y == 0 else DEFAULT_GRID_COLOR
		draw_line(Vector2(0.0, y), Vector2(width, y), color, 1.0)

func _sync_from_config() -> void:
	tile_size = int(GameState.run_config.get("tile_size", DEFAULT_TILE_SIZE))
	var map_size_tiles: Variant = GameState.run_config.get("map_size_tiles", [DEFAULT_MAP_SIZE_TILES.x, DEFAULT_MAP_SIZE_TILES.y])
	if map_size_tiles is Array and map_size_tiles.size() >= 2:
		world_size = Vector2(
			float(map_size_tiles[0]) * tile_size,
			float(map_size_tiles[1]) * tile_size
		)
		return

	world_size = Vector2(
		float(DEFAULT_MAP_SIZE_TILES.x * tile_size),
		float(DEFAULT_MAP_SIZE_TILES.y * tile_size)
	)
