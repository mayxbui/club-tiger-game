extends Node
## Autoload that animates the hover look of the themed buttons.
##
## The themes (base-theme, sub-theme, sub-theme-2) used to give their Button
## hover StyleBox an AnimatedTexture, but that draws plain white in the web
## build (WebGL). The themes now hold the first frame as a normal texture,
## and this script swaps the frames on a timer instead, which works on every
## platform. Don't put AnimatedTexture back in a theme: add it here.

# Seconds each frame stays on screen (same as the old AnimatedTexture).
const FRAME_TIME := 0.2

# Each theme and the frames its Button hover StyleBox cycles through.
# preload returns the same cached Theme the scenes use, so changing its
# StyleBox changes every button that uses that theme at once.
const ANIMATIONS := [
	{
		"theme": preload("res://client/assets/base-theme.tres"),
		"frames": [
			preload("res://client/assets/buttons/gif-btn/gif-btn-yellow-0.png"),
			preload("res://client/assets/buttons/gif-btn/gif-btn-yellow-1.png"),
			preload("res://client/assets/buttons/gif-btn/gif-btn-yellow-2.png"),
		],
	},
	{
		"theme": preload("res://client/assets/sub-theme.tres"),
		"frames": [
			preload("res://client/assets/buttons/gif-btn/gif-btn-yellow-0.png"),
			preload("res://client/assets/buttons/gif-btn/gif-btn-yellow-1.png"),
			preload("res://client/assets/buttons/gif-btn/gif-btn-yellow-2.png"),
		],
	},
	{
		"theme": preload("res://client/assets/sub-theme-2.tres"),
		"frames": [
			preload("res://client/assets/buttons/gif-btn/gif-btn-white-0.png"),
			preload("res://client/assets/buttons/gif-btn/gif-btn-white-1.png"),
			preload("res://client/assets/buttons/gif-btn/gif-btn-white-2.png"),
		],
	},
]

# The hover StyleBox of each entry in ANIMATIONS (same order), or null if
# that theme has no StyleBoxTexture hover.
var _hover_styles: Array[StyleBoxTexture] = []
# How many frames have played so far; each animation uses it modulo its size.
var _frame := 0


# Finds each theme's hover StyleBox and starts the frame timer.
func _ready() -> void:
	for anim in ANIMATIONS:
		var style := (anim.theme as Theme).get_stylebox("hover", "Button") as StyleBoxTexture
		if style == null:
			push_warning("ButtonAnimator: a theme has no StyleBoxTexture hover for Button")
		_hover_styles.append(style)

	# Runtime-only node, so it is made here instead of in a scene.
	var timer := Timer.new()
	timer.wait_time = FRAME_TIME
	timer.timeout.connect(_on_timer_timeout)
	add_child(timer)
	timer.start()


# Moves every hover StyleBox on to its next frame.
func _on_timer_timeout() -> void:
	_frame += 1
	for i in ANIMATIONS.size():
		var style := _hover_styles[i]
		if style == null:
			continue
		var frames: Array = ANIMATIONS[i].frames
		style.texture = frames[_frame % frames.size()]
