@tool extends Item_scene

func activate():
	var hand : Item_slot = get_oposite_hand()
	if hand.item_data.is_empty():
		return
	if hand.item_data.back().name in ["Flashlight", "Camera"]:
		hand.item_data.back().item_node.recharge()
		remove_item()
