extends Panel

class_name Item_slot

var size_to_fill : Dictionary[Item_data.Size, int] = {
	Item_data.Size.SMALL : 2,
	Item_data.Size.MEDIUM : 4,
	Item_data.Size.BIG : 8,
	Item_data.Size.MICRO : 1
}
@export var slot_size := Item_data.Size.BIG
@export var item_data : Array[Item_data] = []
@export var fill : int = 0

@onready var texture_rect: TextureRect = $TextureRect

func _ready() -> void:
	weight_bar.max_value = size_to_fill[slot_size]
	weight_bar.value = 0.0
	weight_bar.custom_maximum_size.y = 135.0 / 8 * weight_bar.max_value
	if item_data.is_empty():
		return
	texture_rect.texture = item_data.back().icon
	update_weight_bar()

func _get_drag_data(_at_position: Vector2) -> Variant:
	if !ObjectLink.player.can_move_items:
		return
	if item_data.is_empty():
		return
	
	var preview = duplicate()
	var c := Control.new()
	c.add_child(preview)
	preview.position = -size / 2
	c.modulate = Color(c.modulate, 0.5)
	set_drag_preview(c)
	return self

func can_add_item(item : Item_data):
	var item_fill : int = size_to_fill[item.size]
	if fill + item_fill > size_to_fill[slot_size]:
		return false
	return true

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if data == self:
		return false
	var item : Item_data = data.item_data.back()
	var item_fill : int = size_to_fill[item.size]
	if fill + item_fill > size_to_fill[slot_size]:
		if !item_data.is_empty():
			var self_swap_fill : int = fill - size_to_fill[item_data.back().size]
			var slot_swap_fill : int = data.fill - size_to_fill[data.item_data.back().size]
			if self_swap_fill + item_fill > size_to_fill[slot_size] or\
			slot_swap_fill + size_to_fill[item_data.back().size] > size_to_fill[data.slot_size]:
				return false
		else:
			return false
	return true

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var item : Item_data = data.item_data.back()
	await data.remove_item()
	fill += size_to_fill[item.size]
	if fill > size_to_fill[slot_size]:
		ObjectLink.player.item_swaped(data, self, item, item_data.back())
		data.add_item(item_data.back())
		await remove_item()
	else:
		ObjectLink.player.item_moved(data, self, item)
	item_data.append(item)
	update_weight_bar()
	item.item_slot = self
	texture_rect.texture = item.icon

func remove_item():
	var item : Item_data = item_data.back()
	fill -= size_to_fill[item.size]
	update_weight_bar()
	item_data.remove_at(item_data.size() - 1)
	if item_data.is_empty():
		texture_rect.texture = null
	else:
		texture_rect.texture = item_data.back().icon
		if item_data.back().item_node != null:
			item_data.back().item_node.show()

func add_item(item : Item_data):
	if !item_data.is_empty():
		if item_data.back().item_node != null:
			item_data.back().item_node.hide()
	fill += size_to_fill[item.size]
	item_data.append(item)
	item.item_slot = self
	texture_rect.texture = item.icon
	update_weight_bar()

@onready var weight_bar: ProgressBar = $ProgressBar
func update_weight_bar():
	weight_bar.value = fill

func cycle_through():
	if item_data.is_empty() or item_data.size() == 1:
		return
	var item : Item_data = item_data.back()
	item_data.remove_at(item_data.size()-1)
	item_data.insert(0, item)
	item.item_node.hide()
	item_data.back().item_node.show()
	texture_rect.texture = item_data.back().icon


func _on_mouse_entered() -> void:
	if item_data.is_empty():
		return
	ObjectLink.info_panel.update(item_data.back())

func _on_mouse_exited() -> void:
	ObjectLink.info_panel.hide()


#
