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

const POS_LEFT := Vector2(80, 540)
const POS_RIGHT := Vector2(1840, 540)
const POS_UPPER_LEFT := Vector2(80, 300)
const POS_LOWER_LEFT := Vector2(80, 800)
const POS_UPPER_RIGHT := Vector2(1840, 300)
const POS_LOWER_RIGHT := Vector2(1840, 800)

const MAPS := {
	"east_college": {
		"name": "East College",
		"background": preload("res://client/assets/backgrounds/east-college.png"),
		"exits": [
			{"to": "hoover", "angle": 180.0, "pos": POS_LEFT},
			{"to": "lilly", "angle": -135.0, "pos": POS_UPPER_LEFT},
			{"to": "roy", "angle": -45.0, "pos": POS_UPPER_RIGHT},
			{"to": "pi_phi", "angle": 0.0, "pos": POS_RIGHT},
			{"to": "ubben", "angle": 135.0, "pos": POS_LOWER_LEFT},
		],
	},
	"pi_phi":{
		"name": "Phi Beta Phi",
		"background": preload("res://client/assets/backgrounds/pi-phi.png"),
		"exits": [
			{"to": "roy", "angle": 180.0, "pos": POS_LEFT},
			{"to": "east_college", "angle": 135.0, "pos": POS_LOWER_LEFT},
		]
	},
	"ubben": {
		"name": "Ubben Quad",
		"background": preload("res://client/assets/backgrounds/ubben.png"),
		"exits": [
			{"to": "east_college", "angle": 180.0, "pos": POS_LEFT},
			{"to": "lilly", "angle": -45.0, "pos": POS_UPPER_RIGHT},
			{"to": "hoover", "angle": 45.0, "pos": POS_LOWER_RIGHT},
		],
	},
	"roy": {
		"name": "Roy O. West Library",
		"background": preload("res://client/assets/backgrounds/roy.png"),
		"exits": [
			{"to": "hoover", "angle": 180.0, "pos": POS_LEFT},
			{"to": "east_college", "angle": 135.0, "pos": POS_LOWER_LEFT},
			{"to": "pi_phi", "angle": 45.0, "pos": POS_LOWER_RIGHT},
		],
	},
	"hoover": {
		"name": "Hoover Dining Hall",
		"background": preload("res://client/assets/backgrounds/hoover.png"),
		"exits": [
			{"to": "lilly", "angle": -135.0, "pos": POS_UPPER_LEFT},
			{"to": "roy", "angle": -45.0, "pos": POS_UPPER_RIGHT},
			{"to": "east_college", "angle": 45.0, "pos": POS_LOWER_RIGHT},
			{"to": "ubben", "angle": 135.0, "pos": POS_LOWER_LEFT},
			{"to": "pi_phi", "angle": 0.0, "pos": POS_RIGHT},
		],
	},
	"lilly": {
		"name": "Lilly Center",
		"background": preload("res://client/assets/backgrounds/gym.png"),
		"exits": [
			{"to": "hoover", "angle": -45.0, "pos": POS_UPPER_RIGHT},
			{"to": "east_college", "angle": 45.0, "pos": POS_LOWER_RIGHT},
			{"to": "ubben", "angle": 0.0, "pos": POS_RIGHT},
		],
	},
}


static func has_map(id: String) -> bool:
	return MAPS.has(id)

static func get_map(id: String) -> Dictionary:
	return MAPS.get(id, MAPS[DEFAULT_MAP])

static func display_name(id: String) -> String:
	return str(get_map(id).get("name", ""))
