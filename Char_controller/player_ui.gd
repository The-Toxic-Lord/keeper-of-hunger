extends CanvasLayer

class_name Player_UI

@onready var inventory_panel: MarginContainer = $Inventory_panel
var player : Player
@onready var world_drop: Control = $World_drop

func _ready() -> void:
	ObjectLink.hand_right = %Right_hand
	ObjectLink.hand_left = %Left_hand

func inv_switch():
	if inventory_panel.visible:
		hide_inventory()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		show_inventory()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func show_inventory():
	world_drop.show()
	inventory_panel.show()

func hide_inventory():
	world_drop.hide()
	inventory_panel.hide()
