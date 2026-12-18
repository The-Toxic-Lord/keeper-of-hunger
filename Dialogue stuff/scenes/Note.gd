extends Area3D

class_name Note

@warning_ignore("native_method_override")
func get_class() -> String:
	return "Note"

@export var dialogue_data : DialogueResource
@export var cue : String = ""

func _ready() -> void:
	set_collision_layer_value(3, true)
	set_collision_mask_value(3, true)

func switch():
	LetterReader.start(dialogue_data, cue)

#
