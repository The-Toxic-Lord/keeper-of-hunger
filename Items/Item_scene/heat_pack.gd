@tool extends Item_scene

var activated := false
func activate():
	if activated:
		return
	super()
	await sfx_player.finished
	ObjectLink.player.heat(50.0)
	remove_item()
