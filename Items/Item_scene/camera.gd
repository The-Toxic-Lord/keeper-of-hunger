@tool extends Item_scene

@export var charges := 5
@onready var spot_light_3d: SpotLight3D = $SpotLight3D
@onready var area_3d: Area3D = $Area3D


func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	if item_data.loaded:
		return
	item_data.charge = charges as int
	item_data.loaded = true

var hit := false
func activate():
	if hit:
		return
	if charges > 0:
		super()
		charges -= 1
		item_data.charge = charges
		hit = true
		spot_light_3d.show()
		stun_targets()
		await get_tree().create_timer(0.2).timeout
		spot_light_3d.hide()
		hit = false

func recharge():
	charges = 5

func stun_targets():
	var targets = area_3d.get_overlapping_bodies()
	for target in targets:
		if target is Enemy:
			target.stun(5.0)

func write_data():
	item_data.charge = charges

func load_data():
	charges = item_data.charge as int

#
