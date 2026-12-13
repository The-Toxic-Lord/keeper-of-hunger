extends StaticBody3D

class_name Win

var active := false
func start():
	if active:
		return
	active = true
	for enemy in ObjectLink.map_manager.enemies:
		enemy.set_physics_process(false)
		enemy.queue_free()
	
	ObjectLink.map_manager.ambient.stop()
	DialogueBalloon.start(preload("res://Dialogue stuff/All_stuff.dialogue"), "win")
	await DialogueManager.dialogue_ended
	ObjectLink.player.win()
