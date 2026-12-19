@tool extends Item_scene

class_name Key

@export var id := 0:
	set(value):
		id = value
		if Engine.is_editor_hint():
			return
		item_data.charge = id

func _ready() -> void:
	super()
	if item_data.loaded:
		return
	item_data.charge = id
	item_data.loaded = true

func activate():
	var ray_cast : RayCast3D = ObjectLink.player.interact_check
	var target = ray_cast.get_collider()
	if target is Door_test:
		target.switch_lock_id(id)
		sfx_player.play()

func write_data():
	item_data.charge = id

func load_data():
	id = item_data.charge as int
