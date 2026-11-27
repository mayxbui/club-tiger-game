class_name MapData
extends Object

# The campus maps and how they connect. Every map is the same scene (world_map.tscn) drawn with a different
# background; the arrows on the screen's edges (map_exit.tscn) travel to the next map through Session.travel_to.
# Each map: name (shown on its neighbours' arrows), background, and exits = [{to, angle, pos}]:
#   to     the id of the map this arrow leads to
#   angle  which way the arrow points, in degrees: 0 right, 180 left, -45 upper right, 45 lower right,
#          -135 upper left, 135 lower left (the arrow art points right and is rotated)
#   pos    where the arrow sits on the 1920x1080 screen
# Ids must match the map ids the server accepts in join_world (server/src/world.ts).

const DEFAULT_MAP := "east_college"

# Arrow spots, so every map puts the same direction in the same place.
const POS_LEFT := Vector2(110, 540)
const POS_RIGHT := Vector2(1810, 540)
const POS_UPPER_LEFT := Vector2(130, 300)
const POS_LOWER_LEFT := Vector2(130, 800)
const POS_UPPER_RIGHT := Vector2(1790, 300)
const POS_LOWER_RIGHT := Vector2(1790, 800)

const MAPS := {
	"east_college": {
		"name": "East College",
		"background": preload("res://client/assets/backgrounds/east-college.png"),
		"exits": [
			{"to": "ubben", "angle": 180.0, "pos": POS_LEFT},
			{"to": "roy", "angle": 0.0, "pos": POS_RIGHT},
		],
	},
	"ubben": {
		"name": "Ubben Quad",
		"background": preload("res://client/assets/backgrounds/ubben.png"),
		"exits": [
			{"to": "lilly", "angle": 180.0, "pos": POS_LEFT},
			{"to": "hoover", "angle": -45.0, "pos": POS_UPPER_RIGHT},
			{"to": "east_college", "angle": 45.0, "pos": POS_LOWER_RIGHT},
		],
	},
	"roy": {
		"name": "Roy O. West Library",
		"background": preload("res://client/assets/backgrounds/roy.png"),
		"exits": [
			{"to": "hoover", "angle": -135.0, "pos": POS_UPPER_LEFT},
			{"to": "east_college", "angle": 135.0, "pos": POS_LOWER_LEFT},
		],
	},
	"hoover": {
		"name": "Hoover Dining Hall",
		"background": preload("res://client/assets/backgrounds/hoover.png"),
		"exits": [
			{"to": "lilly", "angle": 180.0, "pos": POS_LEFT},
			{"to": "roy", "angle": -45.0, "pos": POS_UPPER_RIGHT},
			{"to": "east_college", "angle": 45.0, "pos": POS_LOWER_RIGHT},
			{"to": "ubben", "angle": 135.0, "pos": POS_LOWER_LEFT},
		],
	},
	"lilly": {
		"name": "Lilly Center",
		"background": preload("res://client/assets/backgrounds/gym.png"),
		"exits": [
			{"to": "hoover", "angle": -45.0, "pos": POS_UPPER_RIGHT},
			{"to": "east_college", "angle": 45.0, "pos": POS_LOWER_RIGHT},
		],
	},
}


# True if this is a map id we know.
static func has_map(id: String) -> bool:
	return MAPS.has(id)


# Returns a map's data, or the default map's if the id is unknown, so a bad id never leaves the screen blank.
static func get_map(id: String) -> Dictionary:
	return MAPS.get(id, MAPS[DEFAULT_MAP])


# The name shown to players for a map id.
static func display_name(id: String) -> String:
	return str(get_map(id).get("name", ""))
