class_name TerrainRenderer
extends TileMapLayer

## Renders MapData into a TileMapLayer.
##
## Each terrain type points at a real PNG sheet in res://assets/tilesets/bitmaps/.
## A sheet is sliced into 20x20 tiles; only fully opaque, plain tiles are used.
## This keeps the map data-driven without reading any .tsx/.tmx files.

const MapDataScript := preload("res://scripts/map_data.gd")

const TILE_PX := 20
const ATLAS_DIR := "res://assets/tilesets/bitmaps/"

const TERRAIN_TILES := {
	MapDataScript.Terrain.DEEP_WATER: {
		"sheet": "deepwater.png",
		"tiles": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)],
	},
	MapDataScript.Terrain.WATER: {
		"sheet": "water.png",
		"tiles": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)],
	},
	MapDataScript.Terrain.SHALLOW_WATER: {
		"sheet": "shallowwater.png",
		"tiles": [
			Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0),
			Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1),
		],
	},
	MapDataScript.Terrain.SAND: {
		"sheet": "sand.png",
		"tiles": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)],
	},
	MapDataScript.Terrain.GRASS: {
		"sheet": "longgrass.png",
		"tiles": [
			Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0),
			Vector2i(3, 0), Vector2i(4, 0),
		],
	},
	MapDataScript.Terrain.DIRT: {
		"sheet": "dirt.png",
		"tiles": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)],
	},
	MapDataScript.Terrain.STONE: {
		"sheet": "stone.png",
		"tiles": [Vector2i(1, 1), Vector2i(3, 5)],
	},
	MapDataScript.Terrain.CLIFF: {
		"sheet": "mountain.png",
		"tiles": [
			Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0),
			Vector2i(3, 0), Vector2i(4, 0),
		],
	},
	MapDataScript.Terrain.LAVA: {
		"sheet": "lava.png",
		"tiles": [Vector2i(1, 1)],
	},
	MapDataScript.Terrain.SNOW: {
		"sheet": "snow.png",
		"tiles": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)],
	},
	MapDataScript.Terrain.ICE: {
		"sheet": "ice.png",
		"tiles": [Vector2i(0, 0)],
	},
}

var _source_ids: Dictionary = {}
var _map: MapDataScript


func build(map: MapDataScript) -> void:
	if _map != null and _map.terrain_changed.is_connected(_on_terrain_changed):
		_map.terrain_changed.disconnect(_on_terrain_changed)

	_map = map
	clear()
	_source_ids.clear()

	tile_set = TileSet.new()
	tile_set.tile_size = Vector2i(TILE_PX, TILE_PX)

	for terrain in TERRAIN_TILES:
		var definition: Dictionary = TERRAIN_TILES[terrain]
		var path: String = ATLAS_DIR + String(definition["sheet"])
		var texture := load(path) as Texture2D
		if texture == null:
			push_error("TerrainRenderer: failed to load %s" % path)
			continue

		var source := TileSetAtlasSource.new()
		source.texture = texture
		source.texture_region_size = Vector2i(TILE_PX, TILE_PX)

		var tiles: Array = definition["tiles"]
		for coord in tiles:
			source.create_tile(coord)

		_source_ids[terrain] = tile_set.add_source(source)

	var scale_factor := float(MapDataScript.TILE_SIZE) / float(TILE_PX)
	scale = Vector2.ONE * scale_factor

	for y in map.height:
		for x in map.width:
			_place_cell(x, y, map.get_terrain(x, y))

	map.terrain_changed.connect(_on_terrain_changed)


func _place_cell(x: int, y: int, terrain: int) -> void:
	if not _source_ids.has(terrain):
		return

	var tiles: Array = TERRAIN_TILES[terrain]["tiles"]
	var atlas_coord: Vector2i = tiles[_variant_index(x, y, tiles.size())]
	set_cell(Vector2i(x, y), _source_ids[terrain], atlas_coord)


func _on_terrain_changed(x: int, y: int) -> void:
	if _map == null:
		return
	_place_cell(x, y, _map.get_terrain(x, y))


func _variant_index(x: int, y: int, variant_count: int) -> int:
	if variant_count <= 1:
		return 0
	var hash_value := (x * 73856093) ^ (y * 19349663)
	return absi(hash_value) % variant_count