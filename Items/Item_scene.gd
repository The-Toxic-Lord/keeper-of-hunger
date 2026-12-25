@tool extends Area3D

class_name Item_scene

@export_tool_button("load_scene_trans") var ld_bt = load_q

@warning_ignore("native_method_override")
func get_class() -> String:
	return "Item_scene"

func load_q():
	quaternion = get_parent().quaternion * item_data.ground_scene.basis.get_rotation_quaternion()
	if get_parent().name == "Hand_right":
		transform = item_data.hand_scene_r
	if get_parent().name == "Hand_left":
		transform = item_data.hand_scene_l

@export var trans : Transform3D
@export var meshs_inst : Array[MeshInstance3D] = []
var sfx_player : AudioStreamPlayer3D

func _ready() -> void:
	if !Engine.is_editor_hint():
		set_collision_layer_value(3, true)
		set_collision_mask_value(3, true)
		if find_child("AudioStreamPlayer3D") != null:
			sfx_player = find_child("AudioStreamPlayer3D")
			sfx_player.bus = "Sfx"
		if get_parent().name.find("Hand") >= 0:
			item_data.item_node = self
			return
		item_data = item_data.duplicate(true)
		item_data.item_node = self
		#quaternion = get_parent().quaternion * item_data.ground_scene.basis.get_rotation_quaternion()
		drop()

func set_data(_item_data : Item_data):
	item_data = _item_data
	item_data.item_node = self
	load_data()

@warning_ignore("unused_parameter")
func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		trans = transform

@export_tool_button("bake_hand_r") var bt_r = bake_r
@export_tool_button("bake_hand_l") var bt_l = bake_l
@export_tool_button("bake_ground") var bt_g = bake_g

@export var item_data : Item_data

func bake_r():
	if item_data:
		item_data.hand_scene_r = transform

func bake_l():
	if item_data:
		item_data.hand_scene_l = transform

func bake_g():
	if item_data:
		item_data.ground_scene = transform

func drop():
	for mesh_inst in meshs_inst:
		var mesh : ArrayMesh = mesh_inst.mesh
		for i in mesh.get_surface_count():
			if mesh.surface_get_material(i) is StandardMaterial3D:
				var mat : StandardMaterial3D = mesh.surface_get_material(i)
				mat.use_z_clip_scale = false
			else:
				var mat : ShaderMaterial = mesh.surface_get_material(i)
				mat.set_shader_parameter("z_clip_scale", 1.0)

func pick_up():
	for mesh_inst in meshs_inst:
		var mesh : ArrayMesh = mesh_inst.mesh
		for i in mesh.get_surface_count():
			if mesh.surface_get_material(i) is StandardMaterial3D:
				var mat : StandardMaterial3D = mesh.surface_get_material(i)
				mat.use_z_clip_scale = true
				mat.z_clip_scale = 0.9
			else:
				var mat : ShaderMaterial = mesh.surface_get_material(i)
				mat.set_shader_parameter("z_clip_scale", 0.9)

func activate():
	if sfx_player:
		sfx_player.play()

func remove_item():
	var hand := get_hand()
	ObjectLink.player.hand_remove_item(hand)

func get_oposite_hand() -> Item_slot:
	if item_data.item_slot == ObjectLink.hand_left:
		return ObjectLink.hand_right
	return ObjectLink.hand_left

func get_hand() -> Item_slot:
	if item_data.item_slot == ObjectLink.hand_left:
		return ObjectLink.hand_left
	return ObjectLink.hand_right

func write_data():
	pass

func load_data():
	pass



#
