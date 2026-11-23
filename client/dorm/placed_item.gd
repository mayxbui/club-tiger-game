class_name PlacedItem
extends Node2D

# One item placed in a dorm. In edit mode the owner can select it: a frame with a handle on each of its 4 corners is
# drawn around it (drag a corner to scale, drag the item to move), a round handle above it turns it (#28: freely, or in
# 15° steps while Shift is held), and a small toolbar above it has Remove, Flip (mirror left to right), Up and Down
# (placeholder buttons until they get icons). dorm_room.gd decides which item a click hits and does the dragging through hit_test / begin_drag /
# drag_to; this script only draws and keeps the item's numbers. Only the Sprite turns, so the toolbar stays upright.

# A toolbar button was pressed: "remove", "flip", "up" or "down" (dorm_room.gd acts on it).
signal action_pressed(action: String)

# Size of a corner handle and how close a click must be to grab it, in screen pixels.
const HANDLE_SIZE := 18.0
const FRAME_COLOR := Color(0.11, 0.58, 0.89)
# The whole room picture: an item's center can be anywhere on it (posters go on the wall). Must match DORM_WIDTH /
# DORM_HEIGHT in server/src/validation.ts.
const ROOM_RECT := Rect2(0, 0, 1920, 1080)
# How far the round rotate handle sits above the frame, and the step it snaps to while Shift is held (degrees).
const ROTATE_HANDLE_GAP := 40.0
const ROTATE_SNAP := 15.0
# Space between the toolbar and the item's frame or rotate handle.
const TOOLBAR_GAP := 12.0
# The angle range the server accepts (MIN_ROTATION / MAX_ROTATION in server/src/validation.ts).
const MIN_ROTATION := -180.0
const MAX_ROTATION := 180.0

var item_id := 0
var sprite_key := ""
# Layer order: higher is drawn in front. dorm_room.gd keeps the Items children sorted by it.
var z := 0
var item_scale := 1.0
# The item's angle in degrees, -180..180.
var item_rotation := 0.0
# True when the picture is mirrored left to right (the toolbar's Flip button).
var flipped := false
var min_scale := 0.1
var max_scale := 10.0
var selected := false

var _drag_mode := ""          # "move", "scale", "rotate" or "" when not dragging
var _drag_offset := Vector2.ZERO
var _drag_start_position := Vector2.ZERO
var _drag_start_scale := 1.0
var _drag_start_distance := 1.0
var _drag_start_rotation := 0.0
var _drag_start_angle := 0.0

@onready var sprite: Sprite2D = $Sprite
@onready var toolbar: HBoxContainer = $Toolbar


# Hides the toolbar until the item is selected.
func _ready() -> void:
	toolbar.visible = false


# --- Public ---

# Fills the item from a placed item ({itemId, spriteKey, x, y, z, scale, rotation}) and its catalog limits (minScale /
# maxScale; visitors don't get the catalog, so the limits are optional).
func setup(data: Dictionary, limits: Dictionary = {}) -> void:
	if not is_node_ready():
		await ready
	item_id = int(data.get("itemId", 0))
	sprite_key = str(data.get("spriteKey", ""))
	z = int(data.get("z", 0))
	min_scale = float(limits.get("minScale", 0.1))
	max_scale = float(limits.get("maxScale", 10.0))
	position = Vector2(float(data.get("x", 0.0)), float(data.get("y", 0.0)))
	sprite.texture = DormItems.texture(sprite_key)
	_set_item_scale(float(data.get("scale", 1.0)))
	_set_item_rotation(float(data.get("rotation", 0.0)))
	set_flipped(bool(data.get("flipped", false)))


# This item as the server stores it, for save_dorm.
func to_dict() -> Dictionary:
	return {
		"itemId": item_id, "x": position.x, "y": position.y, "z": z, "scale": item_scale,
		"rotation": item_rotation, "flipped": flipped,
	}


# Mirrors the picture left to right (or back). The frame and handles don't change, since the picture keeps its size.
func set_flipped(on: bool) -> void:
	flipped = on
	sprite.flip_h = on


# Shows or hides the frame, handles and toolbar.
func set_selected(on: bool) -> void:
	selected = on
	toolbar.visible = on
	_place_toolbar()
	queue_redraw()


# What a point (in room coordinates) is over: "rotate" (the round handle of the selected item), "corner" (a corner
# handle of the selected item), "body", or "" (missed). The point is turned back by the item's angle first, so the
# test works on the unturned frame.
func hit_test(point: Vector2) -> String:
	var local := (point - position).rotated(-deg_to_rad(item_rotation))
	var rect := _frame_rect()
	if selected:
		if local.distance_to(_rotate_handle(rect)) <= HANDLE_SIZE:
			return "rotate"
		for corner in _corners(rect):
			if local.distance_to(corner) <= HANDLE_SIZE:
				return "corner"
	return "body" if rect.has_point(local) else ""


# Starts dragging from a point: "move" keeps the grab point under the mouse, "scale" grows or shrinks the item as the
# mouse moves away from or toward its center, "rotate" turns it as the mouse goes around its center.
func begin_drag(point: Vector2, mode: String) -> void:
	_drag_mode = mode
	_drag_offset = position - point
	_drag_start_position = position
	_drag_start_scale = item_scale
	_drag_start_distance = maxf(point.distance_to(position), 1.0)
	_drag_start_rotation = item_rotation
	_drag_start_angle = (point - position).angle()


# Follows the mouse while dragging (scales stay inside the item's limits, turns are free or snap to ROTATE_SNAP steps
# while Shift is held). Whatever the drag does, the whole item is then pushed back inside the room.
func drag_to(point: Vector2) -> void:
	match _drag_mode:
		"move":
			position = point + _drag_offset
		"scale":
			_set_item_scale(_drag_start_scale * point.distance_to(position) / _drag_start_distance)
		"rotate":
			var angle := _drag_start_rotation + rad_to_deg((point - position).angle() - _drag_start_angle)
			if Input.is_key_pressed(KEY_SHIFT):
				angle = snappedf(angle, ROTATE_SNAP)
			_set_item_rotation(angle)
	_keep_inside()
	_place_toolbar()   # it flips below the item and stays on screen depending on where the item is
	queue_redraw()


# Stops dragging. Returns true if the drag changed the item (dorm_room.gd uses it to know there are unsaved changes).
func end_drag() -> bool:
	_drag_mode = ""
	return position != _drag_start_position or item_scale != _drag_start_scale \
		or item_rotation != _drag_start_rotation


# True while the mouse is moving or scaling this item.
func is_dragging() -> bool:
	return _drag_mode != ""


# The box around the item's (turned) picture in room coordinates (dorm_room.gd uses it to find overlapping items for
# Up/Down).
func room_rect() -> Rect2:
	return Transform2D(deg_to_rad(item_rotation), position) * _frame_rect()


# --- Scene signals (connected in placed_item.tscn) ---

# Toolbar: take this item out of the room (its copy goes back to the belt).
func _on_btn_remove_pressed() -> void:
	action_pressed.emit("remove")


# Toolbar: mirror this item left to right (dorm_room.gd flips it and marks the room as changed).
func _on_btn_flip_pressed() -> void:
	action_pressed.emit("flip")


# Toolbar: bring this item in front of the item it overlaps.
func _on_btn_up_pressed() -> void:
	action_pressed.emit("up")


# Toolbar: send this item behind the item it overlaps.
func _on_btn_down_pressed() -> void:
	action_pressed.emit("down")


# --- Drawing ---

# Draws the selection frame, its 4 corner handles and the round rotate handle, all turned with the item.
func _draw() -> void:
	if not selected:
		return
	var rect := _frame_rect()
	draw_set_transform(Vector2.ZERO, deg_to_rad(item_rotation))
	draw_rect(rect, FRAME_COLOR, false, 2.0)
	for corner in _corners(rect):
		var handle := Rect2(corner - Vector2.ONE * HANDLE_SIZE / 2, Vector2.ONE * HANDLE_SIZE)
		draw_rect(handle, Color.WHITE)
		draw_rect(handle, FRAME_COLOR, false, 2.0)
	var knob := _rotate_handle(rect)
	var edge_y := rect.position.y if knob.y < 0 else rect.end.y
	draw_line(Vector2(0, edge_y), knob, FRAME_COLOR, 2.0)
	draw_circle(knob, HANDLE_SIZE / 2, Color.WHITE)
	draw_arc(knob, HANDLE_SIZE / 2, 0, TAU, 24, FRAME_COLOR, 2.0)
	draw_set_transform(Vector2.ZERO, 0)


# --- Helpers ---

# Sets the item's size (kept inside its limits) and redraws the frame.
func _set_item_scale(value: float) -> void:
	item_scale = clampf(value, min_scale, max_scale)
	sprite.scale = Vector2(item_scale, item_scale)
	_place_toolbar()
	queue_redraw()


# Sets the item's angle (kept in -180..180, the range the server accepts), turns the picture and redraws the frame.
func _set_item_rotation(degrees: float) -> void:
	item_rotation = wrapf(degrees, MIN_ROTATION, MAX_ROTATION)
	sprite.rotation_degrees = item_rotation
	_place_toolbar()
	queue_redraw()


# Moves the item so its whole (turned) picture is inside the room. An item bigger than the room on one side is centered
# on that side instead.
func _keep_inside() -> void:
	var box := room_rect()
	var shift := Vector2.ZERO
	for axis in [0, 1]:
		if box.size[axis] > ROOM_RECT.size[axis]:
			shift[axis] = ROOM_RECT.get_center()[axis] - box.get_center()[axis]
		elif box.position[axis] < ROOM_RECT.position[axis]:
			shift[axis] = ROOM_RECT.position[axis] - box.position[axis]
		elif box.end[axis] > ROOM_RECT.end[axis]:
			shift[axis] = ROOM_RECT.end[axis] - box.end[axis]
	position += shift


# Where the round rotate handle sits (unturned, relative to the item): above the middle of the frame's top edge, or
# below the bottom edge when above would be off the screen (an item pushed against the top of the room).
func _rotate_handle(rect: Rect2) -> Vector2:
	var above := Vector2(0, rect.position.y - ROTATE_HANDLE_GAP)
	var on_screen := ROOM_RECT.grow(-HANDLE_SIZE).has_point(position + above.rotated(deg_to_rad(item_rotation)))
	return above if on_screen else Vector2(0, rect.end.y + ROTATE_HANDLE_GAP)


# The item's picture as a rectangle around its center, at its current size.
func _frame_rect() -> Rect2:
	var size := sprite.texture.get_size() * item_scale if sprite.texture else Vector2.ONE * 64
	return Rect2(-size / 2, size)


# The 4 corners of a rectangle.
func _corners(rect: Rect2) -> Array[Vector2]:
	return [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]


# Keeps the toolbar upright and centered just above the turned frame and its rotate handle. If that would go off the
# top of the screen it goes below them instead, and it's always kept inside the screen from left to right.
func _place_toolbar() -> void:
	if not is_node_ready():
		return
	var rect := _frame_rect()
	var angle := deg_to_rad(item_rotation)
	var box := Transform2D(angle, Vector2.ZERO) * rect
	var knob := _rotate_handle(rect).rotated(angle)
	var top := minf(box.position.y, knob.y - HANDLE_SIZE / 2)
	var bottom := maxf(box.end.y, knob.y + HANDLE_SIZE / 2)
	var y := top - toolbar.size.y - TOOLBAR_GAP
	if position.y + y < ROOM_RECT.position.y:
		y = bottom + TOOLBAR_GAP
	var x := clampf(-toolbar.size.x / 2, ROOM_RECT.position.x - position.x, ROOM_RECT.end.x - position.x - toolbar.size.x)
	toolbar.position = Vector2(x, y)
