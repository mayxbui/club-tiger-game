class_name CharacterPresets
extends Node

# Shared list of character options, used by the customizer and player.gd.
# Saved number for each part is the option's ID = its position in these arrays.
# Notes:
#   - Only add new options at the end. Never reorder or delete, or every saved character changes look.
#   - The server's SKIN_COUNT / HAIR_COUNT / EYES_COUNT in server/src/validation.ts must equal SKIN.size(),
#     HAIR.size() and EYES.size() (4, 6, 5).

# Skins size: 454x425 (even width, so hframes = 2 splits it into two whole 227 px poses)
const SKIN := [ # 2 frames each: walk + idle
	preload("res://client/assets/skin/shade0.png"),
	preload("res://client/assets/skin/shade1.png"),
	preload("res://client/assets/skin/shade2.png"),
	preload("res://client/assets/skin/shade3.png"),
  ]
const HAIR := [
	preload("res://client/assets/hair/hair1.png"),
	preload("res://client/assets/hair/hair2.png"),
	preload("res://client/assets/hair/hair3.png"),
	preload("res://client/assets/hair/hair4.png"),
	preload("res://client/assets/hair/hair5.png"),
	preload("res://client/assets/hair/hair6.png"),
]

const EYES  := [
	preload("res://client/assets/eyes/eye1.png"),
	preload("res://client/assets/eyes/eye2.png"),
	preload("res://client/assets/eyes/eye3.png"),
	preload("res://client/assets/eyes/eye4.png"),
	preload("res://client/assets/eyes/eye5.png"),
]

# Clothes (placeholders): each option is a pair of textures [idle pose, walking pose] (top0-1 / top0-2), the same two
# poses as the skin sheet, so the clothes swap frames together with the skin when the player walks (player_skeleton.gd).
# The server's TOP_COUNT / BOTTOM_COUNT in server/src/validation.ts must equal TOPS.size() and BOTTOMS.size() (1 / 1).
const TOPS := [
	[preload("res://client/assets/tops/top0-1.png"), preload("res://client/assets/tops/top0-2.png")],
]
const BOTTOMS := [
	[preload("res://client/assets/bottoms/bottom0-1.png"), preload("res://client/assets/bottoms/bottom0-2.png")],
]

# Returns the texture for a part and ID, or the ID 0 texture if the ID is out of range, so the player never shows up blank.
static func get_texture(list: Array, id: int) -> Texture2D:
	if id <0 or id > list.size()-1:
		return list[0]
	return list[id]


# Returns one pose (0 = idle, 1 = walking) of a clothing option from TOPS or BOTTOMS; ID 0 if the ID is out of range.
static func get_pose(list: Array, id: int, frame: int) -> Texture2D:
	var pair: Array = list[0] if id < 0 or id > list.size() - 1 else list[id]
	return pair[clampi(frame, 0, pair.size() - 1)]


# Returns the idle pose of every option in a clothing list, for the customizer's preview boxes.
static func idle_previews(list: Array) -> Array:
	var previews := []
	for pair in list:
		previews.append(pair[0])
	return previews
