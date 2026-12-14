@tool extends Item_scene

@onready var light: SpotLight3D = $SpotLight3D

@export var discharge_speed := 0.66
@export var energy := 100.0

func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	if item_data.loaded:
		return
	item_data.charge = energy
	item_data.rate = discharge_speed
	item_data.loaded = true

func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if energy > 0.0 and light.visible:
		energy -= delta * discharge_speed
		item_data.charge = energy
		return
	if energy < 0.0 and light.visible:
		activate()

func activate():
	super()
	if light.visible:
		light.hide()
		return
	if energy > 0.0:
		light.show()

func recharge():
	energy = 100.0

func write_data():
	item_data.charge = energy
	item_data.rate = discharge_speed

func load_data():
	energy = item_data.charge
	discharge_speed = item_data.rate



#
