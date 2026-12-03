class_name MapExit
extends Control


signal pressed_exit(map_id: String)

## On: clicking travels straight to the map. Off: only pressed_exit is sent, and whoever listens decides.
@export var auto_travel := true

const SIZE := 40.0
const SCREEN_MARGIN := 20.0
var target_map_id := ""
var _label_bottom := 0.0

@onready var arrow: TextureButton = $Arrow
@onready var label: Label = $Label

func _ready() -> void:
	_label_bottom = label.position.y + label.get_minimum_size().y


# --- Public ---
func setup(map_id: String, angle_degrees: float, pos: Vector2) -> void:
	target_map_id = map_id
	position = pos - Vector2(SIZE, SIZE) / 2
	arrow.rotation_degrees = angle_degrees
	label.text = MapData.display_name(map_id)
	label.visible = false
	_keep_label_on_screen(pos.x)


# --- Handlers (connected in map_exit.tscn) ---

func _on_arrow_mouse_entered() -> void:
	label.visible = true

func _on_arrow_mouse_exited() -> void:
	label.visible = false

func _on_arrow_pressed() -> void:
	pressed_exit.emit(target_map_id)
	if auto_travel:
		Session.travel_to(target_map_id)


# --- Helpers ---

func _keep_label_on_screen(center_x: float) -> void:
	var screen_width := get_viewport_rect().size.x
	var origin_x := center_x - SIZE / 2.0
	var left := origin_x + label.position.x
	var right := left + label.size.x
	var fit_left := maxf(left, SCREEN_MARGIN)
	var fit_right := minf(right, screen_width - SCREEN_MARGIN)
	if fit_left == left and fit_right == right:
		return
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.position.x += fit_left - left
	label.size.x = fit_right - fit_left
	_grow_label_upward()
	# The wrapped height is only known after the label has laid itself out, so check again a moment later.
	await get_tree().process_frame
	_grow_label_upward()

func _grow_label_upward() -> void:
	label.size.y = label.get_minimum_size().y
	label.position.y = _label_bottom - label.size.y
