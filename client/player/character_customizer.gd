extends Control

# Each signal carries the chosen option's ID (its position in the CharacterPresets lists).
signal skin_changed(id: int)
signal hair_changed(id: int)
signal eyes_changed(id: int)
signal top_changed(id: int)
signal bottom_changed(id: int)

## On: smaller selector boxes, for the player card's edit page. Off: full size (create-account screen).
@export var compact := false
var selection := {"skin": 0, "hair": 0, "eyes": 0, "top": 0, "bottom": 0}

# True = selectors have their images (set_selection before that just remembers the choice).
var _initialized := false
@onready var selectors := {
	"skin": $Columns/Column1/SkinGroup/SpriteSelector,
	"eyes": $Columns/Column1/EyesGroup/SpriteSelector3,
	"hair": $Columns/Column1/HairGroup/SpriteSelector2,
	"top": $Columns/Column2/TopGroup/SpriteSelector4,
	"bottom": $Columns/Column2/BottomGroup/SpriteSelector5,
}

func _ready() -> void:
	if compact:
		_use_single_column()
	_initialize_selectors.call_deferred()


func _initialize_selectors() -> void:
	var previews = {
		"skin": CharacterPresets.idle_previews(CharacterPresets.SKIN),
		"hair": CharacterPresets.idle_previews(CharacterPresets.HAIR),
		"eyes": CharacterPresets.EYES,
		"top": CharacterPresets.idle_previews(CharacterPresets.TOPS),
		"bottom": CharacterPresets.idle_previews(CharacterPresets.BOTTOMS),
	}
	for i in selectors:
		var sprite_selector: SpriteSelector = selectors[i]
		sprite_selector.sprite_changed.connect(_on_sprite_selector_sprite_changed.bind(i))
		sprite_selector.set_compact(compact)
		sprite_selector.setup(previews[i], selection[i])
	_initialized = true

func _on_sprite_selector_sprite_changed(_texture: Texture2D, index: int, key: String) -> void:
	selection[key] = index
	match key:
		"skin": skin_changed.emit(index)
		"hair": hair_changed.emit(index)
		"eyes": eyes_changed.emit(index)
		"top": top_changed.emit(index)
		"bottom": bottom_changed.emit(index)

func get_selection() -> Dictionary:
	return selection.duplicate()

func set_selection(character: Dictionary) -> void:
	for key in selection:
		selection[key] = int(character.get(key, 0))
	if _initialized:
		for key in selectors:
			selectors[key].select(selection[key])

# Compact mode
func _use_single_column() -> void:
	var column1: VBoxContainer = $Columns/Column1
	var column2: VBoxContainer = $Columns/Column2
	for group in column2.get_children():
		group.reparent(column1)
	column2.visible = false
	column1.add_theme_constant_override("separation", 6)
