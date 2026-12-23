extends Area3D

class_name Decal_test

var canvas : DrawableTexture2D
@export var spray_texture : Texture2D
@onready var decal: Decal = $Decal

func _ready() -> void:
	canvas = DrawableTexture2D.new()
	canvas.setup(1024, 1024, DrawableTexture2D.DRAWABLE_FORMAT_RGBA8, Color(0.0, 0.0, 0.0, 0.0))
	decal.texture_albedo = canvas
	await get_tree().process_frame

func draw(collision_point : Vector3):
	pass














#
