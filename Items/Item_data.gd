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

var item_node : Item_scene
var item_slot : Item_slot

var charge : float
var rate : float
var loaded := false
