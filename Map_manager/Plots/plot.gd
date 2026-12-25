extends Node3D

class_name Plot

@export var nav: NavigationRegion3D

var item_spawn_nodes: Node3D
@export var power_connector : Node3D

@export var item_chances : Dictionary[Item_data, float] = {}

@export var has_fence := true
@export var fence : Fence_data
@export var doors : Array[Door_node] = []

@export var plot_num : Plot_number

@export var plot_image : Texture2D
@export var plot_image_name : Texture2D

@export var patrol_nodes : Array[Node3D] = []

func _ready() -> void:
	if find_child("Item_spawn_nodes") != null:
		item_spawn_nodes = find_child("Item_spawn_nodes")

func populate():
	if item_spawn_nodes != null:
		populate_items()

func rebake_nav_mesh():
	if nav:
		nav.bake_navigation_mesh()

func populate_items():
	var sum : float = 0.0
	for value : float in item_chances.values():
		sum += value
	for child : Node3D in item_spawn_nodes.get_children():
		var chance : float = randf_range(0.0, sum)
		var item : Item_data
		for _item in item_chances:
			chance -= item_chances[_item]
			if chance <= 0.0:
				item = _item
				break
		if !item:
			continue
		var item_scene : Item_scene = load(item.item_scene_path).instantiate()
		add_child(item_scene)
		item_scene.position = child.position

func add_patrol(_body):
	ObjectLink.map_manager.add_patrol_nodes(patrol_nodes)

func remove_patrol(_body):
	ObjectLink.map_manager.remove_patrol_nodes(patrol_nodes)




#
