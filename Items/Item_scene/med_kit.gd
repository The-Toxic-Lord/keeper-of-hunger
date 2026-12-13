@tool extends Item_scene

var activated := false
func activate():
	if activated:
		return
	activated = true
	ObjectLink.player.can_move_items = false
	super()
	await sfx_player.finished
	ObjectLink.player.hit(-60)
	ObjectLink.player.can_move_items = true
	remove_item()
