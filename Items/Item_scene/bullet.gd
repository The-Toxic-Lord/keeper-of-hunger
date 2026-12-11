@tool extends Item_scene

func activate():
	var hand : Item_slot = get_oposite_hand()
	if hand.item_data.is_empty():
		return
	if hand.item_data.back().name in ["Hunter's rifle"]:
		if hand.item_data.back().item_node.charges == 5:
			return
		hand.item_data.back().item_node.reload(1, false)
		remove_item()
