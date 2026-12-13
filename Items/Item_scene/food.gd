@tool extends Item_scene

class_name Food

@export var food_value := 30.0

var activated := false
func activate():
	if activated:
		return
	activated = true
	if sfx_player:
		sfx_player.play()
		await sfx_player.finished
	ObjectLink.player.feed(food_value)
	remove_item()
