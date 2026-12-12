@tool extends Item_scene

func activate():
	ObjectLink.player.can_move_items = false
	super()
	await sfx_player.finished
	ObjectLink.player.hit(-60)
	ObjectLink.player.can_move_items = true
	remove_item()
