extends CanvasLayer

class_name Player_UI

@onready var inventory_panel: MarginContainer = $Inventory_panel
@onready var world_drop: Control = $World_drop
@onready var crosshair : TextureRect = $TextureRect


func _ready() -> void:
	ObjectLink.player_ui = self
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

@onready var stamina_bar: ProgressBar = %Stamina_bar
@onready var hunger_bar: ProgressBar = %Hunger_bar
@onready var cold_bar: ProgressBar = %Cold_bar

@export var stamina_bar_length := 500.0

func update_survival(player : Player):
	var hunger_l : float = stamina_bar_length * player.hunger * 0.01
	update_bar_size(hunger_bar, hunger_l)
	var cold_l : float = stamina_bar_length * player.cold * 0.01
	update_bar_size(cold_bar, cold_l)
	var stamina_l : float = stamina_bar_length - hunger_l - cold_l
	update_bar_size(stamina_bar, stamina_l)
	
	stamina_bar.max_value = player.max_stamina - player.cold - player.hunger
	stamina_bar.value = player.stamina

func update_bar_size(bar : ProgressBar, value : float):
	bar.custom_maximum_size.x = value
	bar.custom_minimum_size.x = value

func highlight_cross():
	crosshair.self_modulate = Color(1.0, 1.0, 1.0, 1.0)

func shadow_cross():
	crosshair.self_modulate = Color(1.0, 1.0, 1.0, 0.451)





#
