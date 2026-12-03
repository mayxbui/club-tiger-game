extends Room

# A campus map. Walking, other players, chat and the HUD come from Room (client/room/room.gd). This one scene is used
# for every map in MapData (map_data.gd): _ready draws the background of Session.current_map_id and puts a MapExit
# arrow on each exit. Travelling reloads this scene with a new current_map_id (Session.travel_to).
#
# Server side (world.ts): join_world {mapId, x, y} puts you in that map's room; world_state / player_* as in room.gd.

# Where the player can walk: the 1920x1080 screen minus a margin, so the character (head above, name tag below) is
# never cut off at the edge. Same on every map. Must match MAP_BOUNDS in server/src/world.ts, and the Walkable polygon.
const EDGE_MARGIN_SIDE := 60.0
const EDGE_MARGIN_TOP := 130.0
const EDGE_MARGIN_BOTTOM := 100.0
const PLAY_AREA := Rect2(EDGE_MARGIN_SIDE, EDGE_MARGIN_TOP, 1920.0 - 2 * EDGE_MARGIN_SIDE, 1080.0 - EDGE_MARGIN_TOP - EDGE_MARGIN_BOTTOM)
# You appear at a random spot along the bottom path.
const SPAWN_MIN_X := 800.0
const SPAWN_MAX_X := 1120.0
const SPAWN_Y := 880.0

const MAP_EXIT_SCENE := preload("res://client/map/map_exit.tscn")

@onready var map_sprite: Sprite2D = $Map
@onready var exits: Node2D = $Exits


# --- Setup ---

# Draws the current map first, then Room's setup joins it.
func _ready() -> void:
	_build_map()
	super()


# Puts you at a random spot on the bottom path and tells the server which map you're on (it answers with world_state).
func _join_room() -> void:
	local_player.global_position = Vector2(randf_range(SPAWN_MIN_X, SPAWN_MAX_X), SPAWN_Y)
	local_player.move_to(local_player.global_position)
	Network.send({
		"type": "join_world",
		"mapId": Session.current_map_id,
		"x": local_player.global_position.x,
		"y": local_player.global_position.y,
	})


# The map's walkable area (Room clamps clicks and key walks into it).
func _play_area() -> Rect2:
	return PLAY_AREA


# --- Handlers ---

# The HUD's "My Dorm" button opens your own dorm (connected in world_map.tscn). Shown on every map.
func _on_hud_place_pressed() -> void:
	Session.go_to_dorm()


# --- Helpers ---

# Sets the background and creates one arrow per exit of Session.current_map_id.
func _build_map() -> void:
	var data := MapData.get_map(Session.current_map_id)
	var background: Texture2D = data["background"]
	map_sprite.texture = background
	# Backgrounds come in different sizes, so stretch each one to fill the 1920x1080 screen (Map is not centered).
	map_sprite.scale = Vector2(1920, 1080) / background.get_size()
	for exit_data in data["exits"]:
		var map_exit: MapExit = MAP_EXIT_SCENE.instantiate()
		exits.add_child(map_exit)
		map_exit.setup(exit_data["to"], exit_data["angle"], exit_data["pos"])
