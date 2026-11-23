class_name ItemBelt
extends Control

# The bar along the bottom of the screen in a dorm's edit mode: a search box on the left, category tabs (text
# placeholders until they get sprites), a scrolling row of item boxes (item_slot.tscn), and Save / Cancel on the right.
# The arrow tab above its right end (BtnToggle, text until it gets a sprite) slides the bar down out of the way and back
# up. It only shows things and reports clicks; dorm_room.gd places items and talks to the server.

# A box was clicked while copies of its item are left.
signal item_chosen(item_id: int)
signal save_pressed
signal cancel_pressed

const SLOT_SCENE := preload("res://client/dorm/item_slot.tscn")
# How close a misspelled search must be to a name (or one word of it) to still match, from 0 to 1.
const SIMILAR_ENOUGH := 0.5
# How long the bar takes to slide down or up, in seconds, and the bar's height (offset_top = -BELT_HEIGHT in
# item_belt.tscn).
const FOLD_TIME := 0.25
const BELT_HEIGHT := 250.0

var _category := "all"
var _query := ""
var _slots: Array[ItemSlot] = []
# True while the bar is slid down (only the arrow tab shows).
var _folded := false
var _fold_tween: Tween

@onready var search_bar: LineEdit = $Panel/HBox/Left/SearchBar
@onready var label_notice: Label = $Panel/HBox/Left/LabelNotice
@onready var slots_row: HBoxContainer = $Panel/HBox/Middle/Scroll/Slots
@onready var label_empty: Label = $Panel/HBox/Left/LabelEmpty
@onready var btn_save: Button = $Panel/HBox/Right/BtnSave
@onready var btn_all: Button = $Panel/HBox/Middle/Tabs/BtnAll
@onready var btn_toggle: Button = $BtnToggle


# --- Public ---

# Makes one box per catalog item ({itemId, name, category, spriteKey}), in catalog order.
func setup(catalog: Array) -> void:
	for slot in _slots:
		slot.queue_free()
	_slots.clear()
	for item in catalog:
		var slot: ItemSlot = SLOT_SCENE.instantiate()
		slots_row.add_child(slot)
		slot.setup(item)
		slot.chosen.connect(func(id): item_chosen.emit(id))   # runtime node, so connected in code
		_slots.append(slot)
	_apply_filter()


# Updates every box's "copies left" number: item_id -> count.
func set_counts(left: Dictionary) -> void:
	for slot in _slots:
		slot.set_left(int(left.get(slot.item_id, 0)))


# Clears the search, goes back to the All tab and slides the bar up (when edit mode opens).
func reset_filter() -> void:
	search_bar.clear()
	_query = ""
	_category = "all"
	btn_all.button_pressed = true
	_apply_filter()
	set_folded(false, false)


# Slides the bar down (folded: only the arrow tab stays on screen, so items under it can be clicked) or back up.
# animate = false jumps straight there.
func set_folded(folded: bool, animate: bool = true) -> void:
	_folded = folded
	btn_toggle.text = "▲" if folded else "▼"
	btn_toggle.tooltip_text = "Show items" if folded else "Hide items"
	var height := BELT_HEIGHT
	var top := 0.0 if folded else -height
	if _fold_tween:
		_fold_tween.kill()
	if not animate:
		offset_top = top
		offset_bottom = top + height
		return
	_fold_tween = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_fold_tween.tween_property(self, "offset_top", top, FOLD_TIME)
	_fold_tween.tween_property(self, "offset_bottom", top + height, FOLD_TIME)


# Shows a short message under the search box (the server's error, "Saving...").
func show_notice(text: String) -> void:
	label_notice.text = text


# Turns Save off while a save is on its way.
func set_saving(on: bool) -> void:
	btn_save.disabled = on


# --- Scene signals (connected in item_belt.tscn) ---

# Filters the boxes as the player types.
func _on_search_bar_text_changed(text: String) -> void:
	_query = text.strip_edges().to_lower()
	_apply_filter()


# A category tab was picked ("all", "furniture", "decoration" or "plant"; bound in item_belt.tscn).
func _on_category_pressed(category: String) -> void:
	_category = category
	_apply_filter()


# Save sends the layout (dorm_room.gd).
func _on_btn_save_pressed() -> void:
	save_pressed.emit()


# Cancel puts back the last saved layout (dorm_room.gd).
func _on_btn_cancel_pressed() -> void:
	cancel_pressed.emit()


# The arrow tab slides the bar down or back up.
func _on_btn_toggle_pressed() -> void:
	set_folded(not _folded)


# --- Helpers ---

# Shows only the boxes in the picked category whose name matches the search, and a message if none do.
func _apply_filter() -> void:
	var shown := 0
	for slot in _slots:
		var visible_now := (_category == "all" or slot.category == _category) and _matches(slot.item_name)
		slot.visible = visible_now
		if visible_now:
			shown += 1
	label_empty.visible = shown == 0
	label_empty.text = "No items match." if not _query.is_empty() else "No items here yet."


# True if an item name matches the search: it contains the text, or the text is spelled close to the name or to one
# of its words ("bookshelve" finds Bookshelf, "polaroid" finds Night Sky Polaroid).
func _matches(item_name: String) -> bool:
	if _query.is_empty():
		return true
	var name_lower := item_name.to_lower()
	if name_lower.contains(_query) or name_lower.similarity(_query) >= SIMILAR_ENOUGH:
		return true
	for word in name_lower.split(" ", false):
		if word.similarity(_query) >= SIMILAR_ENOUGH:
			return true
	return false
