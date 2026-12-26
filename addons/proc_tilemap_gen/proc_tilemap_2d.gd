@tool
extends Node2D
## Procedural three-layer terrain generator using Godot 4.3+ TileMapLayer nodes.
##
## Generates a water base across the whole map, then uses FastNoiseLite height
## values to place sand and grass cells via TileMapLayer.set_cells_terrain_connect()
## so terrain edges and corners autotile. Works both in the editor (through the
## Inspector action buttons) and at runtime in _ready().
##
## The Inspector buttons are added by plugin.gd using an EditorInspectorPlugin,
## which keeps the addon compatible with Godot 4.3 (the @export_tool_button
## annotation was only introduced in Godot 4.4). The generate_now/clear_now
## boolean triggers below are an additional 4.3-compatible fallback.

@export_group("TileMap Layers")
## TileMapLayer that receives the water base tile on every cell (bottom layer).
@export var water_layer: TileMapLayer
## TileMapLayer that receives sand terrain cells (middle layer).
@export var sand_layer: TileMapLayer
## TileMapLayer that receives grass terrain cells (top layer).
@export var grass_layer: TileMapLayer

@export_group("Generation")
## Map dimensions in cells (width, height).
@export var map_size: Vector2i = Vector2i(64, 64)
## Deterministic seed passed to FastNoiseLite. Ignored at runtime when
## randomize_seed_on_ready is enabled.
@export var seed_value: int = 0
## When enabled, picks a random seed in _ready() at runtime before generating.
@export var randomize_seed_on_ready: bool = true
## Noise sampling frequency; lower values create larger landmasses.
@export var noise_frequency: float = 0.04
## Height at or below this value stays water. Sand is placed above this value.
@export var water_threshold: float = -0.1
## Height above this value gets grass. Cells between the two thresholds are sand.
@export var sand_threshold: float = 0.05

@export_group("TileSet Terrains")
## Terrain set index in the sand/grass TileSets.
@export var terrain_set_id: int = 0
## Terrain ID used for the sand layer.
@export var sand_terrain_id: int = 0
## Terrain ID used for the grass layer.
@export var grass_terrain_id: int = 1

@export_group("Water Tile")
## TileSet source ID of the water tile.
@export var water_source_id: int = 0
## Atlas coordinates of the water tile inside water_source_id.
@export var water_atlas_coords: Vector2i = Vector2i(0, 0)

@export_group("Editor Actions")
## Toggle to true to generate and preview the map in the edited scene. Resets
## itself to false immediately after running. Save the scene to bake the cells.
@export var generate_now: bool = false:
	set(value):
		if value:
			generate()
		generate_now = false
## Toggle to true to clear all cells from the water, sand, and grass layers.
## Resets itself to false immediately after running.
@export var clear_now: bool = false:
	set(value):
		if value:
			clear_map()
		clear_now = false


func _ready() -> void:
	# Editor preview is explicit via the Inspector buttons so opening a scene
	# never silently rewrites its TileMapLayer cells. In the running game the
	# node generates automatically when it enters the tree.
	if Engine.is_editor_hint():
		return
	if randomize_seed_on_ready:
		seed_value = randi()
	generate()


## Generates the complete terrain on the three configured layers.
## Always validates layer/TileSet references first so missing exports produce
## readable editor warnings instead of engine errors.
func generate() -> void:
	# Strict null checks first: layers and their TileSets must all be assigned.
	if not _validate_required_assignments():
		return

	if map_size.x <= 0 or map_size.y <= 0:
		push_warning("ProcTileMap2D: map_size must be greater than zero on both axes (got %s)." % str(map_size))
		return

	if not _validate_terrain_setup():
		return

	if not _validate_water_tile():
		return

	# Clear every layer before generating so repeated clicks never leave stale cells.
	water_layer.clear()
	sand_layer.clear()
	grass_layer.clear()

	var noise: FastNoiseLite = _create_noise()
	var sand_cells: Array[Vector2i] = []
	var grass_cells: Array[Vector2i] = []

	for y in map_size.y:
		for x in map_size.x:
			var cell: Vector2i = Vector2i(x, y)
			# Water is the full-map base layer underneath sand and grass.
			water_layer.set_cell(cell, water_source_id, water_atlas_coords)

			var height: float = noise.get_noise_2d(float(x), float(y))
			if height > water_threshold:
				sand_cells.append(cell)
			if height > sand_threshold:
				grass_cells.append(cell)

	# Terrain connect assigns autotile pieces (including borders against empty
	# neighbours showing the water or sand layer below) in one batched call.
	if not sand_cells.is_empty():
		sand_layer.set_cells_terrain_connect(sand_cells, terrain_set_id, sand_terrain_id)
	if not grass_cells.is_empty():
		grass_layer.set_cells_terrain_connect(grass_cells, terrain_set_id, grass_terrain_id)


## Clears all cells from the three configured layers without touching TileSets.
func clear_map() -> void:
	var missing: PackedStringArray = PackedStringArray()

	if water_layer == null:
		missing.append("water_layer")
	else:
		water_layer.clear()

	if sand_layer == null:
		missing.append("sand_layer")
	else:
		sand_layer.clear()

	if grass_layer == null:
		missing.append("grass_layer")
	else:
		grass_layer.clear()

	if not missing.is_empty():
		push_warning("ProcTileMap2D: clear_map() skipped unassigned layer(s): %s." % ", ".join(missing))


# ---------------------------------------------------------------------------
# Validation helpers
# ---------------------------------------------------------------------------


func _validate_required_assignments() -> bool:
	var valid: bool = true

	if water_layer == null:
		push_warning("ProcTileMap2D: water_layer is not assigned. Assign a TileMapLayer before generating.")
		valid = false
	elif water_layer.tile_set == null:
		push_warning("ProcTileMap2D: water_layer has no TileSet assigned.")
		valid = false

	if sand_layer == null:
		push_warning("ProcTileMap2D: sand_layer is not assigned. Assign a TileMapLayer before generating.")
		valid = false
	elif sand_layer.tile_set == null:
		push_warning("ProcTileMap2D: sand_layer has no TileSet assigned.")
		valid = false

	if grass_layer == null:
		push_warning("ProcTileMap2D: grass_layer is not assigned. Assign a TileMapLayer before generating.")
		valid = false
	elif grass_layer.tile_set == null:
		push_warning("ProcTileMap2D: grass_layer has no TileSet assigned.")
		valid = false

	return valid


func _validate_terrain_setup() -> bool:
	var valid: bool = true
	if not _validate_layer_terrain(sand_layer, "sand_layer", sand_terrain_id):
		valid = false
	if not _validate_layer_terrain(grass_layer, "grass_layer", grass_terrain_id):
		valid = false
	return valid


func _validate_layer_terrain(layer: TileMapLayer, layer_name: String, terrain_id: int) -> bool:
	var tile_set: TileSet = layer.tile_set
	var terrain_set_count: int = tile_set.get_terrain_sets_count()
	if terrain_set_id < 0 or terrain_set_id >= terrain_set_count:
		push_warning("ProcTileMap2D: terrain_set_id %d is out of range for %s's TileSet (terrain sets: %d)." % [terrain_set_id, layer_name, terrain_set_count])
		return false

	var terrain_count: int = tile_set.get_terrains_count(terrain_set_id)
	if terrain_id < 0 or terrain_id >= terrain_count:
		push_warning("ProcTileMap2D: terrain id %d is out of range in terrain set %d for %s's TileSet (terrains: %d)." % [terrain_id, terrain_set_id, layer_name, terrain_count])
		return false

	return true


func _validate_water_tile() -> bool:
	var tile_set: TileSet = water_layer.tile_set
	if not tile_set.has_source(water_source_id):
		push_warning("ProcTileMap2D: water_layer's TileSet has no source with id %d." % water_source_id)
		return false

	var source: TileSetSource = tile_set.get_source(water_source_id)
	if not (source is TileSetAtlasSource):
		push_warning("ProcTileMap2D: water source %d must be a TileSetAtlasSource." % water_source_id)
		return false

	var atlas_source: TileSetAtlasSource = source as TileSetAtlasSource
	if not atlas_source.has_tile(water_atlas_coords):
		push_warning("ProcTileMap2D: water tile at atlas coords %s does not exist in source %d." % [str(water_atlas_coords), water_source_id])
		return false

	return true


func _create_noise() -> FastNoiseLite:
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.seed = seed_value
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = noise_frequency
	return noise
