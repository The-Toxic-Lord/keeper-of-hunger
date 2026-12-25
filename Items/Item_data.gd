extends Resource

class_name Item_data

@export var name : String
@export_file_path() var item_scene_path : String
@export var ground_scene : Transform3D
@export var hand_scene_r : Transform3D
@export var hand_scene_l : Transform3D
@export var icon : Texture2D

enum Size { MICRO, SMALL, MEDIUM, BIG }
@export var size := Size.SMALL
@export var used_on_activation := true
var item_node : Item_scene
var item_slot : Item_slot

var charge : float = -1.0
var rate : float = -1.0
var loaded := false

func get_description() -> String:
	var st : String = ""
	match name:
		"Flashlight":
			st = "Charge left : " + str(snappedi(charge, 1)) + "%"
		"Camera":
			st = "Charges left : " + str(snappedi(charge, 1))
		"Hunter's rifle":
			st = "Bullets left : " + str(snappedi(charge, 1))
	return st




#
