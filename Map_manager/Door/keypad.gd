extends Area3D

class_name Keypad

@warning_ignore("native_method_override")
func get_class() -> String:
	return "Keypad"

@export var door_node: Door_node

func _ready() -> void:
	set_collision_layer_value(3, true)
	set_collision_mask_value(3, true)

var keyword : String = ""

func switch():
	if !get_parent().powered:
		return
	ObjectLink.player_ui.keypad.set_check(keyword, door_node)
