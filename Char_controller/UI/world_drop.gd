extends Control

@onready var player_ui: Player_UI = $".."

func _can_drop_data(_at_position: Vector2, _data: Variant) -> bool:
	return true

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var item : Item_data = data.item_data.back()
	var node : Item_scene
	if !data.item_data.back().item_node:
		node = load(item.item_scene_path).instantiate()
		ObjectLink.player.add_child(node)
	else:
		node = data.item_data.back().item_node
	node.reparent(ObjectLink.map_manager)
	data.remove_item()
	node.drop()
	var pos : Vector3 = ObjectLink.player.drop_node.global_position
	var q : Quaternion = Quaternion(Basis.IDENTITY) *\
	 Quaternion(Vector3.UP, ObjectLink.player.rotation.y + PI/2) * Quaternion(item.ground_scene.basis)
	var tween := create_tween()
	tween.tween_property(node, "position", pos, 0.25)
	tween.parallel().tween_property(node, "quaternion", q , 0.25)
