extends CanvasLayer

class_name Player_UI

@onready var inventory_panel: MarginContainer = $Inventory_panel
@onready var world_drop: Control = $World_drop
@onready var crosshair : TextureRect = $TextureRect
@onready var keypad: Key_pad = $Keypad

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
@onready var health_bar: ProgressBar = %Health_bar

@export var stamina_bar_length := 500.0

func update_survival(player : Player):
	var hunger_l : float = stamina_bar_length * player.hunger * 0.01
	update_bar_size(hunger_bar, hunger_l)
	var cold_l : float = stamina_bar_length * player.cold * 0.01
	update_bar_size(cold_bar, cold_l)
	#var stamina_l : float = stamina_bar_length - hunger_l - cold_l
	#update_bar_size(stamina_bar, stamina_l)
	
	
	stamina_bar.max_value = player.max_stamina - player.cold - player.hunger
	stamina_bar.value = player.stamina

var bar_to_tween : Dictionary[ProgressBar, Tween] = {}
func update_bar_size(bar : ProgressBar, value : float):
	if bar_to_tween.has(bar) and bar_to_tween[bar] and bar_to_tween[bar].is_running():
		await bar_to_tween[bar].finished
	var current_l : float = bar.custom_minimum_size.x
	if snappedi(current_l, 10) != snappedi(value, 10):
		var tween := create_tween()
		if bar_to_tween.has(bar) and bar_to_tween[bar] and bar_to_tween[bar].is_running():
			bar_to_tween[bar].kill()
		bar_to_tween[bar] = tween
		var new_value := Vector2(value, 40)
		tween.tween_property(bar, "custom_maximum_size", new_value, 0.5)
		tween.tween_property(bar, "custom_minimum_size", new_value, 0.5)

func highlight_cross():
	crosshair.self_modulate = Color(1.0, 1.0, 1.0, 1.0)

func shadow_cross():
	crosshair.self_modulate = Color(1.0, 1.0, 1.0, 0.451)

@onready var hp_low: AudioStreamPlayer = $AudioStreamPlayer
var health_tween : Tween
func update_health(value : float):
	if value <= 40.0:
		hp_low.play()
	else:
		hp_low.stop()
	if health_tween and health_tween.is_running():
		health_tween.kill()
	health_bar.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
	health_bar.show()
	health_tween = create_tween()
	health_tween.set_ease(Tween.EASE_IN)
	health_tween.set_trans(Tween.TRANS_CUBIC)
	health_tween.tween_property(health_bar, "value", value, 0.25)
	await health_tween.finished
	if value != 100.0:
		return
	health_tween = create_tween()
	health_tween.tween_property(health_bar, "self_modulate", Color(1.0, 1.0, 1.0, 0.0), 1.0)
	await health_tween.finished
	if ObjectLink.player.health == 100.0:
		health_bar.hide()

@onready var settings: Settings = $Settings

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("menu"):
		if settings.visible:
			get_tree().paused = false
			settings._on_back_pressed()
			#settings.hide()
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		else:
			get_tree().paused = true
			settings.show()
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

@onready var cold_eff: TextureRect = $MarginContainer/VBoxContainer/HBoxContainer2/Cold_eff
@onready var hunger_eff: TextureRect = $MarginContainer/VBoxContainer/HBoxContainer2/Hunger_eff

func update_effects(cold_rate : int, hunger_rate : int):
	var atl_text : AtlasTexture = cold_eff.texture
	match cold_rate:
		0:
			cold_eff.hide()
		_:
			cold_eff.show()
			atl_text.region = Rect2((cold_rate - 1) * 32, 0, 32, 64)
	atl_text = hunger_eff.texture
	match hunger_rate:
		0:
			hunger_eff.hide()
		_:
			hunger_eff.show()
			atl_text.region = Rect2((hunger_rate - 1) * 32, 0, 32, 64)


func deblind():
	var color_rect: ColorRect = $ColorRect
	var tween := create_tween()
	tween.tween_property(color_rect, "modulate", Color(0.0, 0.0, 0.0, 0.0), 1.0)
	await tween.finished
	color_rect.hide()

func is_hidden() -> bool:
	if inventory_panel.visible:
		return false
	if keypad.visible:
		return false
	if settings.visible:
		return false
	return true







#
