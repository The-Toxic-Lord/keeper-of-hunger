@tool extends Item_scene

@onready var light: SpotLight3D = $SpotLight3D

@export var discharge_speed := 0.1
@export var energy := 100.0

func _process(delta: float) -> void:
	if energy > 0.0 and light.visible:
		energy -= delta * discharge_speed
		return
	if energy < 0.0:
		light.hide()
		remove_item()

func activate():
	if light.visible:
		light.hide()
		return
	if energy > 0.0:
		light.show()

func recharge():
	energy = 100.0
