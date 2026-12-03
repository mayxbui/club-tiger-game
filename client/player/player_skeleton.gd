class_name PlayerSkeleton
extends Control

# Draws player (skin, bottom, top, hair, eyes) from a saved data. Used on the map (player.tscn, fit_to_size off) and in
# the UI (edit page, friend rows, search pop-up, fit_to_size on), so a player looks the same everywhere.

## On: Body is centered and scaled to fit this Control's size (UI). Off: Body stays at (0, 0) at full size (map).
@export var fit_to_size := false

# Size and center of the drawing at scale 1 (every part is drawn on the same 256x512 canvas).
const DRAWING_SIZE := Vector2(256, 512)
const DRAWING_CENTER := Vector2(0, 0)

@onready var body: Node2D = $Body
@onready var skin: Sprite2D = $Body/Skin
@onready var bottom: Sprite2D = $Body/Bottom
@onready var top: Sprite2D = $Body/Top
@onready var hair: Sprite2D = $Body/Hair
@onready var eye: Sprite2D = $Body/Eye

# A character set before this node was ready (e.g. right after instantiate()); drawn in _ready.
var _pending_character = null
# The chosen clothing option IDs, kept so set_frame can swap their poses.
var _skin_id := 0
var _top_id := 0
var _bottom_id := 0

# 0 = idle, 1 = walking (change in set_frame)
var frame := 0

func _ready() -> void:
	resized.connect(_fit)
	_fit()
	if _pending_character != null:
		apply_character(_pending_character)
		_pending_character = null


# Centers Body and scales it so the whole drawing fits inside this Control (only when fit_to_size is on).
func _fit() -> void:
	if not fit_to_size or size.x <= 0 or size.y <= 0:
		return
	var s := minf(size.x / DRAWING_SIZE.x, size.y / DRAWING_SIZE.y)
	body.scale = Vector2(s, s)
	body.position = size / 2 - DRAWING_CENTER * s

func apply_character(character: Dictionary) -> void:
	if not is_node_ready():
		_pending_character = character
		return
	change_skin(int(character.get("skin", 0)))
	change_hair(int(character.get("hair", 0)))
	change_eyes(int(character.get("eyes", 0)))
	change_top(int(character.get("top", 0)))
	change_bottom(int(character.get("bottom", 0)))

func change_top(id: int) -> void:
	_top_id = id
	top.texture = CharacterPresets.get_pose(CharacterPresets.TOPS, id, frame)

func change_bottom(id: int) -> void:
	_bottom_id = id
	bottom.texture = CharacterPresets.get_pose(CharacterPresets.BOTTOMS, id, frame)

func set_frame(new_frame: int) -> void:
	frame = new_frame
	skin.texture = CharacterPresets.get_pose(CharacterPresets.SKIN, _skin_id, frame)
	top.texture = CharacterPresets.get_pose(CharacterPresets.TOPS, _top_id, frame)
	bottom.texture = CharacterPresets.get_pose(CharacterPresets.BOTTOMS, _bottom_id, frame)

func change_skin(id: int) -> void:
	_skin_id = id
	skin.texture = CharacterPresets.get_pose(CharacterPresets.SKIN, id, frame)

func change_hair(id: int) -> void:
	hair.texture = CharacterPresets.get_texture(CharacterPresets.HAIR, id)

func change_eyes(id: int) -> void:
	eye.texture = CharacterPresets.get_texture(CharacterPresets.EYES, id)
