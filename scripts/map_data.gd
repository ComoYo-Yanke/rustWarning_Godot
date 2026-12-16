class_name MapData
extends RefCounted

## Per-cell terrain data for the RTS map.
##
## DEMO_MAP is the authoritative layout: one character per cell.
## TerrainRenderer maps each terrain value to a PNG tile from
## res://assets/tilesets/bitmaps/ and renders the grid with TileMapLayer.
##
## The demo map is 64 x 36 cells. Edit the rows below to change it; every row
## must be exactly 64 characters.
## Legend:
##   ~ deep water    w water         s shallow water
##   . sand          , grass         d dirt
##   # stone         ^ cliff         L lava
##   * snow          i ice

enum Terrain {
	DEEP_WATER,
	WATER,
	SHALLOW_WATER,
	SAND,
	GRASS,
	DIRT,
	STONE,
	CLIFF,
	LAVA,
	SNOW,
	ICE,
}

## World size of one cell in pixels (textures are 20x20, rendered at 2x).
const TILE_SIZE := 40

## Lava otherwise blocks movement cell-by-cell. A unit is allowed to overlap
## this many pixels into a lava cell when that edge touches walkable ground,
## which keeps units from freezing on the lava border.
const LAVA_EDGE_MARGIN := 10.0

const DEMO_MAP := [
	"~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~",
	"~~~~~~~~~~~.,,.~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~.,,,.~~~~~~~~~~~~",
	"~~~~~~~~~~.,,,,.~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~.,,,#,.~~~~~~~~~~~",
	"~~~~~~~~~~.,,##,~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~.,,,#,.~~~~~~~~~~~",
	"~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~**~~~~~~~~~~~~~~~~~~~~~~~~~~",
	"~~~~~~~~~~~~~~~~~~~~~~~******************~~~~~~~~~~~~~~~~~~~~~~~",
	"~~~~~~~~~~~~~~~~iiiiiiiii**********************ss~~~~~~~~~~~~~~~",
	"~~~~~~~~~~~~~*iiiiiiiiiii*********^^***********ss***~~~~~~~~~~~~",
	"~~~~~~~~~~~~*i**iiiiiiiii**************^^******ss****~~~~~~~~~~~",
	"~~~~~~~~~~*******iiiiiii***********************ss*****~~~~~~~~~~",
	"~~~~~~~~~.,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,^,,,,ss,,,,,.~~~~~~~~~",
	"~~~~~~~~.,,,,,,,,,,,,,,,,,^^^^^^^,,,,,,,,,^,,,,ss,,,,,,.~~~~~~~~",
	"~~~~~~~.,,,,###,,,,,,,,,,^^LLLLL^^,,,^^,,,,,,,,ss,,##,,,..~~~~~~",
	"~~~~~..,,,,,###,,,,,,,,,^^LLLLLLL^^,,,,,,,,,,,,##,,##,,,,,..~~~~",
	"~~~~.,,,,,,,,,,,,,,,,,,,^LLLLLLLLL^,,,,,,,,,,ddddd,,,,,,,,,,.~~~",
	"~~~.,,,,,,,,,,,,,,,,,,,,LLLLLLLLL^^,,,,,,,,^^d,ssdddd,,,,,,,,.~~",
	"~~~.,,,,,,,,,,ddddd,,,,,,^^LLLLL^^,,,,,,,,d^^,,ss,,,dd,,,,,,,.~~",
	"~~~.,,,,,,ddddd,,,ddddd,,,^^^^^^^,,,,,,,,dd,,,,ss,,,,dd,,,,,,.~~",
	"~~~.,,,,ddd,,,,,,,,,,,ddddddd,,,,,,,dddddd,,,,,ss,,,,,d,,,,,,.~~",
	"~~~.,,,,,,ddd,,,,,,,,,,,,,,,ddddddddd,,^^,,,,,,ss,,,,dd,,,,,,.~~",
	"~~~.,,,,,,,,,dddddd,,,,,,,,,,,,,,,,,,,,^^,,,,,,ss,,,,d,,,,,,.~~~",
	"~~~.,,,,,,,,,,,,,,ddddddd,,,,,,,,,,,,,,,,,,,,^,ss,,,dd,,,,,,.~~~",
	"~~~~.,,,,,,,,,,,,,,,,,,,ddddd,,,,,,,,,,,,,,,,^,ss,,dd,,,,,,,.~~~",
	"~~~~..,,,,,,,,,,,,,,,,,,##,,ddddddd,,,,,,,,,,,,ssdd,,,,,,,,.~~~~",
	"~~~~~~..,,,,,,,,,,,,,,,,,,,,,,,,,,dddddddddddddd#,,,,,,,##..~~~~",
	"~~~~~~~~..,,,..w..,,,,,,,,,,,,,,,###,,,,,,,,,,,##,,,,,,...~~~~~~",
	"~~~~~~~~~~.,wwwwwww,,,,,,,,,,,,,,###,,,,,,,,,,,ss,,,,,.~~~~~~~~~",
	"~~.,,~~~~~~.wwwwwww.,,,,,,,,,,,,,,,,,,,,,,,,,,,ss,,,..~~~~~~~~~~",
	"~.,,.,~~~~~~wwwwwww,,,,,,,,,,,,,,,,,,,,,,,,,,,,ss,,.~~~~~~~~~~~~",
	"~~.,,~~~~~~~~~.w..,,,,,,,,,,,,,,,,,,,,,,,,,,,,,ss..~~~~~~~~~~~~~",
	"~~~~~~~~~~~~~~~~~~....,,,,,,,,,,,,,,,,,,,,,....ss~~~~~~~~~~~~~~~",
	"~~~~~~~~~~~~~~~~~~~~~~...,,,,,,....,,,,....~~~~~~~~~~~~~~~~~~~~~",
	"~~~~~~~~~~~~~~~~~~~~~~~~~......~~~~....~~~~~~~~~~~~~~~~~~~~~~~~~",
	"~~~~~~~~~.,,,.~~~~~~~~~~~~~~.,,.,~~~~~~~~~~~~~~~~.,,.,.~~~~~~~~~",
	"~~~~~~~~.,,#,,.~~~~~~~~~~~~.,,,,.,~~~~~~~~~~~~~~.,,,#,,.~~~~~~~~",
	"~~~~~~~~~.,,,.~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~.,,.,.~~~~~~~~~",
]

const CHAR_TO_TERRAIN := {
	"~": Terrain.DEEP_WATER,
	"w": Terrain.WATER,
	"s": Terrain.SHALLOW_WATER,
	".": Terrain.SAND,
	",": Terrain.GRASS,
	"d": Terrain.DIRT,
	"#": Terrain.STONE,
	"^": Terrain.CLIFF,
	"L": Terrain.LAVA,
	"*": Terrain.SNOW,
	"i": Terrain.ICE,
}

## Ordinary land units are blocked by all water, lava and cliffs. Walkable
## terrain has no speed difference (ice, snow, sand, dirt, stone = 1.0).
const TERRAIN_INFO := {
	Terrain.DEEP_WATER: {"name": "深水", "walkable": false, "buildable": false, "speed": 1.0},
	Terrain.WATER: {"name": "水域", "walkable": false, "buildable": false, "speed": 1.0},
	Terrain.SHALLOW_WATER: {"name": "浅水", "walkable": false, "buildable": false, "speed": 1.0},
	Terrain.SAND: {"name": "沙滩", "walkable": true, "buildable": true, "speed": 1.0},
	Terrain.GRASS: {"name": "草地", "walkable": true, "buildable": true, "speed": 1.0},
	Terrain.DIRT: {"name": "泥土", "walkable": true, "buildable": true, "speed": 1.0},
	Terrain.STONE: {"name": "石地", "walkable": true, "buildable": true, "speed": 1.0},
	Terrain.CLIFF: {"name": "悬崖", "walkable": false, "buildable": false, "speed": 1.0},
	Terrain.LAVA: {"name": "岩浆", "walkable": false, "buildable": false, "speed": 1.0},
	Terrain.SNOW: {"name": "雪地", "walkable": true, "buildable": true, "speed": 1.0},
	Terrain.ICE: {"name": "冰面", "walkable": true, "buildable": false, "speed": 1.0},
}

const TERRAIN_COLORS := {
	Terrain.DEEP_WATER: Color(0.02, 0.08, 0.25),
	Terrain.WATER: Color(0.05, 0.21, 0.54),
	Terrain.SHALLOW_WATER: Color(0.1, 0.36, 0.7),
	Terrain.SAND: Color(0.76, 0.62, 0.5),
	Terrain.GRASS: Color(0.2, 0.44, 0.15),
	Terrain.DIRT: Color(0.42, 0.26, 0.15),
	Terrain.STONE: Color(0.36, 0.36, 0.36),
	Terrain.CLIFF: Color(0.55, 0.4, 0.32),
	Terrain.LAVA: Color(0.72, 0.08, 0.03),
	Terrain.SNOW: Color(0.8, 0.86, 0.92),
	Terrain.ICE: Color(0.55, 0.66, 0.76),
}

signal terrain_changed(x: int, y: int)

var width: int = 0
var height: int = 0
var cells: PackedByteArray = PackedByteArray()


func _init(template: Array = DEMO_MAP) -> void:
	if template.is_empty():
		push_error("MapData: template is empty")
		return

	var first_row := String(template[0])
	width = first_row.length()
	height = template.size()
	cells.resize(width * height)

	for y in height:
		var row := String(template[y])
		if row.length() != width:
			push_error("MapData: row %d has %d cells, expected %d" % [y, row.length(), width])
		for x in width:
			var terrain := Terrain.GRASS
			if x < row.length():
				terrain = int(CHAR_TO_TERRAIN.get(row.substr(x, 1), Terrain.GRASS))
			cells[y * width + x] = terrain


static func create_demo() -> MapData:
	return MapData.new(DEMO_MAP)


func in_bounds(x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < width and y < height


func get_terrain(x: int, y: int) -> int:
	if not in_bounds(x, y):
		return -1
	return cells[y * width + x]


func set_terrain(x: int, y: int, terrain: int) -> void:
	if not in_bounds(x, y):
		return

	var index := y * width + x
	if cells[index] == terrain:
		return

	cells[index] = terrain
	terrain_changed.emit(x, y)


func get_info(terrain: int) -> Dictionary:
	return TERRAIN_INFO.get(terrain, {})


func get_terrain_color(terrain: int) -> Color:
	return TERRAIN_COLORS.get(terrain, Color.MAGENTA)


func is_walkable(x: int, y: int) -> bool:
	return bool(get_info(get_terrain(x, y)).get("walkable", false))


func is_water(x: int, y: int) -> bool:
	var terrain := get_terrain(x, y)
	return terrain == Terrain.DEEP_WATER or terrain == Terrain.WATER or terrain == Terrain.SHALLOW_WATER


## Domain-aware walkability: ordinary land units use is_walkable; naval units
## can travel on all water cells; air units can fly over any in-bounds terrain.
func is_walkable_for_domain(x: int, y: int, domain: String = "land") -> bool:
	if not in_bounds(x, y):
		return false
	match domain:
		"water":
			return is_water(x, y)
		"air":
			return true
		_:
			return is_walkable(x, y)


func is_walkable_world_for_domain(
	world_position: Vector2,
	domain: String = "land",
	edge_margin: float = 0.0
) -> bool:
	if domain == "land":
		return is_walkable_world(world_position, edge_margin)
	var cell := world_to_cell(world_position)
	if not in_bounds(cell.x, cell.y):
		return false
	if domain == "water":
		return is_water(cell.x, cell.y)
	return true


## Walkability for a world position. With a positive edge margin, a point just
## inside a lava cell is accepted when that cell border touches walkable
## ground, so unit bodies may graze the lava without being snapped back.
func is_walkable_world(world_position: Vector2, edge_margin: float = 0.0) -> bool:
	var cell := world_to_cell(world_position)
	if not in_bounds(cell.x, cell.y):
		return false
	if is_walkable(cell.x, cell.y):
		return true
	if edge_margin <= 0.0:
		return false
	if get_terrain(cell.x, cell.y) != Terrain.LAVA:
		return false

	var local_x := world_position.x - float(cell.x * TILE_SIZE)
	var local_y := world_position.y - float(cell.y * TILE_SIZE)
	if local_y <= edge_margin and is_walkable(cell.x, cell.y - 1):
		return true
	if local_y >= float(TILE_SIZE) - edge_margin and is_walkable(cell.x, cell.y + 1):
		return true
	if local_x <= edge_margin and is_walkable(cell.x - 1, cell.y):
		return true
	if local_x >= float(TILE_SIZE) - edge_margin and is_walkable(cell.x + 1, cell.y):
		return true
	return false


func is_buildable(x: int, y: int) -> bool:
	return bool(get_info(get_terrain(x, y)).get("buildable", false))


func get_speed_multiplier(x: int, y: int) -> float:
	return float(get_info(get_terrain(x, y)).get("speed", 1.0))


func world_to_cell(world_position: Vector2) -> Vector2i:
	return Vector2i(
		floori(world_position.x / TILE_SIZE),
		floori(world_position.y / TILE_SIZE)
	)


func cell_to_world_center(cell: Vector2i) -> Vector2:
	return Vector2(
		cell.x * TILE_SIZE + TILE_SIZE * 0.5,
		cell.y * TILE_SIZE + TILE_SIZE * 0.5
	)