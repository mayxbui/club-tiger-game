class_name MapExit
extends Control

# One travel arrow on the edge of a map (world_map.gd builds them from MapData). The arrow is yellow, turns black
# when hovered or clicked, and shows the name of the map it leads to while hovered. Clicking it travels there.
# Hover and click signals are connected in map_exit.tscn.

const SIZE := 40.0           # the arrow is drawn in a SIZE x SIZE box (same as map_exit.tscn)
const LABEL_WIDTH := 520.0   # room for the longest name ("Roy O. West Library")

# The id of the map this arrow leads to (set by setup).
var target_map_id := ""

@onready var arrow: TextureButton = $Arrow
@onready var label: Label = $Label


# --- Public ---

# Puts the arrow at pos (its center), turns it to point at angle degrees (0 = right, see map_data.gd) and gives it
# the name of the map it leads to. The name sits above the arrow on the screen's inner side, so it is never cut off.
func setup(map_id: String, angle_degrees: float, pos: Vector2) -> void:
	target_map_id = map_id
	position = pos - Vector2(SIZE, SIZE) / 2
	arrow.rotation_degrees = angle_degrees
	label.text = MapData.display_name(map_id)
	label.visible = false
	if pos.x < 960.0:
		label.position.x = 0.0
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	else:
		label.position.x = SIZE - LABEL_WIDTH
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


# --- Handlers (connected in map_exit.tscn) ---

# Shows the name while the mouse is over the arrow.
func _on_arrow_mouse_entered() -> void:
	label.visible = true


# Hides the name when the mouse leaves.
func _on_arrow_mouse_exited() -> void:
	label.visible = false


# Travels to the map this arrow leads to.
func _on_arrow_pressed() -> void:
	Session.travel_to(target_map_id)
