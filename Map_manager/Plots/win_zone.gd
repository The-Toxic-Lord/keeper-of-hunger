extends Area3D

class_name Lab_tele

@onready var ded_home: Enemy = $"../Ded_home"

var active := false
func start():
	if active:
		return
	active = true
	for enemy in ObjectLink.map_manager.enemies:
		enemy.set_physics_process(false)
		enemy.queue_free()
	
	#ObjectLink.map_manager.ambient.stop()
	#DialogueBalloon.start(preload("res://Dialogue stuff/All_stuff.dialogue"), "win")
	#await DialogueManager.dialogue_ended
	#ObjectLink.player.win()

@onready var visible_on_screen_notifier_3d: VisibleOnScreenNotifier3D = $VisibleOnScreenNotifier3D


func _ready() -> void:
	set_physics_process(false)

func _on_body_entered(body: Node3D) -> void:
	if body is not Player:
		return
	set_physics_process(true)

@onready var skeleton_33: Node3D = $"../skeleton33"

func _physics_process(_delta: float) -> void:
	var stuff := get_overlapping_bodies()
	var player : Player
	for targ in stuff:
		if targ is Player:
			player = targ
	if player == null:
		return
	
	if visible_on_screen_notifier_3d.is_on_screen():
		
		ded_home.set_to_idle()
		set_physics_process(false)
		var disp : Vector3 = player.global_position - skeleton_33.global_position
		var new_pos : Vector3 = ObjectLink.map_manager.labyrinth.skeleton.global_position + disp
		new_pos.y = ObjectLink.map_manager.labyrinth.teleport_position.y
		player.global_position = new_pos
		ObjectLink.map_manager.labyrinth.activate(ded_home)
		
		for enemy in ObjectLink.map_manager.enemies:
			enemy.set_physics_process(false)
		ObjectLink.map_manager.map_holder.hide()
		ObjectLink.map_manager.pole_holder.hide()
		
		










#
