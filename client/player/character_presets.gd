class_name CharacterPresets
extends Node

# Shared list of character options, used by the customizer and the player skeleton.
# Saved number for each part is the option's ID = its position in these arrays.
# Notes:
#   - The server's counts in server/src/validation.ts must equal the sizes of these lists:
#     SKIN_COUNT = SKIN.size() (7), HAIR_COUNT = HAIR.size() (5), EYES_COUNT = EYES.size() (5),
#     TOP_COUNT = TOPS.size() (15), BOTTOM_COUNT = BOTTOMS.size() (4).
#   - Every part except the eyes is drawn on the same 256x512 size.

const SKIN := [
	[preload("res://client/assets/skins/shade0-1.png"), preload("res://client/assets/skins/shade0-2.png")],
	[preload("res://client/assets/skins/shade1-1.png"), preload("res://client/assets/skins/shade1-2.png")],
	[preload("res://client/assets/skins/shade2-1.png"), preload("res://client/assets/skins/shade2-2.png")],
	[preload("res://client/assets/skins/shade3-1.png"), preload("res://client/assets/skins/shade3-2.png")],
	[preload("res://client/assets/skins/shade4-1.png"), preload("res://client/assets/skins/shade4-2.png")],
	[preload("res://client/assets/skins/shade5-1.png"), preload("res://client/assets/skins/shade5-2.png")],
	[preload("res://client/assets/skins/shade6-1.png"), preload("res://client/assets/skins/shade6-2.png")],
]

const HAIR := [
	preload("res://client/assets/hairs/hair-1.png"),
	preload("res://client/assets/hairs/hair-2.png"),
	preload("res://client/assets/hairs/hair-3.png"),
	preload("res://client/assets/hairs/hair-4.png"),
	preload("res://client/assets/hairs/hair-5.png"),
]

const EYES := [
	preload("res://client/assets/eyes/eye1.png"),
	preload("res://client/assets/eyes/eye2.png"),
	preload("res://client/assets/eyes/eye3.png"),
	preload("res://client/assets/eyes/eye4.png"),
	preload("res://client/assets/eyes/eye5.png"),
]

const TOPS := [
	preload("res://client/assets/tops/top-1.png"),
	preload("res://client/assets/tops/top-2.png"),
	preload("res://client/assets/tops/top-3.png"),
	preload("res://client/assets/tops/top-4.png"),
	preload("res://client/assets/tops/top-5.png"),
	preload("res://client/assets/tops/top-6.png"),
	preload("res://client/assets/tops/top-7.png"),
	preload("res://client/assets/tops/top-8.png"),
	preload("res://client/assets/tops/top-9.png"),
	preload("res://client/assets/tops/top-10.png"),
	preload("res://client/assets/tops/top-11.png"),
	preload("res://client/assets/tops/top-12.png"),
	preload("res://client/assets/tops/top-13.png"),
	preload("res://client/assets/tops/top-14.png"),
	preload("res://client/assets/tops/top-15.png"),
]

const BOTTOMS := [
	[preload("res://client/assets/bottoms/bottom0-1.png"), preload("res://client/assets/bottoms/bottom0-2.png")],
	[preload("res://client/assets/bottoms/bottom1-1.png"), preload("res://client/assets/bottoms/bottom1-2.png")],
	[preload("res://client/assets/bottoms/bottom2-1.png"), preload("res://client/assets/bottoms/bottom2-2.png")],
	[preload("res://client/assets/bottoms/bottom3-1.png"), preload("res://client/assets/bottoms/bottom3-2.png")],
]

static func get_texture(list: Array, id: int) -> Texture2D:
	if id <0 or id > list.size()-1:
		return list[0]
	return list[id]


static func get_pose(list: Array, id: int, frame: int) -> Texture2D:
	var option = list[0] if id < 0 or id > list.size() - 1 else list[id]
	if option is Array:
		return option[clampi(frame, 0, option.size() - 1)]
	return option

static func idle_previews(list: Array) -> Array:
	var previews := []
	for option in list:
		previews.append(cropped(option[0] if option is Array else option))
	return previews


static func cropped(texture: Texture2D) -> Texture2D:
	var used := texture.get_image().get_used_rect()
	if used.size.x <= 0 or used.size.y <= 0:
		return texture
	var atlas := AtlasTexture.new()
	atlas.atlas = texture
	atlas.region = used
	return atlas
