@tool
extends TileMapLayer

# Size of generated area (in tiles)
@export_range(1, 1024) var width: int = 80
@export_range(1, 1024) var height: int = 80

# Noise parameters 
@export_range(0.001, 1.0, 0.001) var frequency: float = 0.05   	# smaller => larger feature
@export_range(1, 8) var octaves: int = 4
@export_range(0.0, 1.0) var persistence: float = 0.5		# amplitude decrease of successive noise ocataves 
@export_range(0.5, 4.0, 0.01) var lacunarity: float = 2.0	# frequency increase between octaves
@export var map_seed: int = 0				# 0 means randomise on generate

#Tile ids (set to match TileSet)
@export var water_tile_id: int = 0
@export var sand_tile_id: int = 1
@export var grass_tile_id: int = 2
@export var rock_tile_id: int = 3

#Thresholds (normalised noise 0..1)
@export_range(0.0, 1.0) var water_threshold: float = 0.4
@export_range(0.0, 1.0) var sand_threshold: float = 0.5
@export_range(0.0, 1.0) var grass_threshold: float = 0.75
# rock is anything above grass_threshold

@export var autogenerate_on_ready: bool = false

func generate_map():
	print("Inside Generate Map")
	if not is_inside_tree():
		return
	_clear_region()

	var noise: FastNoiseLite = _make_noise()

	for y in range(height):
		for x in range(width):
			var nx: float = x - width / 2.0
			var ny: float = y - height / 2.0

			var n: float = noise.get_noise_2d(nx, ny)   # returns -1..1
			var v: float = clamp((n * 0.5) + 0.5, 0.0, 1.0)  # normalize to 0..1

			var tile := _value_to_tile(v)
			set_cell(Vector2i(x, y), tile, Vector2i(0, 0))

# Editor Button
@export_tool_button("Generate")
var _generate_map: Callable = generate_map
@export_tool_button("Clear")
var _clear_map: Callable = _clear_region

func _ready() -> void:

	if Engine.is_editor_hint():
		# don't auto-run in running game unless user asked
		if autogenerate_on_ready:
			generate_map()
	else:
		# runtime generation
		generate_map()


func _make_noise() -> FastNoiseLite:
	var noise := FastNoiseLite.new()
	noise.seed = map_seed if map_seed != 0 else randi()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = frequency
	noise.fractal_octaves = octaves
	noise.fractal_gain = persistence
	noise.fractal_lacunarity = lacunarity
	
	return noise


func _value_to_tile(v: float) -> int:
	if v < water_threshold:
		return water_tile_id
	elif v < sand_threshold:
		return sand_tile_id
	elif v < grass_threshold:
		return grass_tile_id
	else:
		return rock_tile_id


func _clear_region():
	for y in range(height):
		for x in range(width):
			set_cell(Vector2i(x, y), -1)  # -1 clears the cell


func randomize_seed_and_generate():
	map_seed = randi()
	generate_map()
	
