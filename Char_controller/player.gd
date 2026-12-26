class_name Player extends CharacterBody3D
## A first-person controller: mouse look, walk, sprint and jump.
## Speeds are in metres per second. 
## Acceleration, friction and air control are in metres per second, per second: how much speed changes in one second.

@export_group("Look")
## How far the view turns for each pixel the mouse moves, in radians.
@export_range(0.0005, 0.01, 0.0005) var mouse_sensitivity : float = 0.0025
## How far the camera can tilt up or down, in degrees.
@export_range(0.0, 90.0, 1.0) var max_pitch : float = 89.0

@export_group("Move")
@export var walk_speed : float = 5.0
@export var sprint_speed : float = 8.0
@export var crouch_speed : float = 3.0
## How quickly you reach full speed on the ground.
@export var acceleration : float = 40.0
## How quickly you stop on the ground when you let go.
@export var friction : float = 60.0
## How much you can steer in the air. With no input you keep your speed.
@export var air_control : float = 10.0

@export_group("Jump")
## How high a jump goes, in metres.
@export var jump_height : float = 1.0

@onready var camera : Camera3D = $Camera3D

@export_group("Heights")
@onready var collision_shape_3d: CollisionShape3D = $CollisionShape3D
var is_crouching := false
@export var standing_height := 1.8
@export var crouch_height := 1.0
@export var camera_stand := 1.6
@export var camera_crouch := 0.8

@export_group("Survival stats")
@export var health := 100.0
@export var max_stamina := 100.0
var stamina := 100.0
@export var stamina_cooldown := 2.0
@export var stamina_restore_speed := 5.0
@export var stamina_sprint_cost := 5.0
@onready var Stamina_cooldown_timer: Timer = $Stamina_cooldown_timer
var hunger_rate := 0.0
var hunger := 0.0
var cold_rate := 0.0
var cold := 0.0

@onready var footsteps: AudioStreamPlayer3D = %Footsteps

# Inventory stuff
@onready var hand_right: Node3D = %Hand_right
@onready var hand_left: Node3D = %Hand_left
@onready var player_ui: Player_UI = $Player_UI
@onready var drop_node: Node3D = $Drop_node

var save : Save

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	ObjectLink.player = self
	
	set_cold(0)
	set_hunger(0)
	
	if ResourceLoader.exists(save_path):
		save = ResourceLoader.load(save_path)
	else:
		save = Save.new()
	if save.game_completed:
		get_tree().quit()
	if save.deaths_num != 0:
		set_hunger(1)
	ObjectLink.deth_num = save.deaths_num


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		look(event.screen_relative)
	#elif player_ui.is_hidden():
		#Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	#elif event.is_action_pressed("pause"):
		#Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	#elif event is InputEventMouseButton and event.is_pressed():
		#Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Turns the view by how far the mouse moved, in pixels. Left and right turns
## the whole body; up and down only tilts the camera, so walking stays level.
func look(pixels: Vector2) -> void:
	rotate_y(-pixels.x * mouse_sensitivity)
	var limit := deg_to_rad(max_pitch)
	camera.rotation.x = clampf(camera.rotation.x - pixels.y * mouse_sensitivity, -limit, limit)


var until_next_step := 0.5
var is_jumping := false
func _physics_process(delta: float) -> void:
	var jump := false
	var fall := false
	
	if is_on_floor():
		if is_jumping:
			fall = true
			is_jumping = false
		if Input.is_action_just_pressed("crouch"):
			change_height(crouch_height)
		elif Input.is_action_just_released("crouch"):
			change_height(standing_height)
	
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and player_ui.is_hidden():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if not is_on_floor():
		velocity += get_gravity() * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = sqrt(2.0 * get_gravity().length() * jump_height)
		jump = true
		is_jumping = true

	

	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := transform.basis * Vector3(input.x, 0.0, input.y)
	
	
	var speed : float = 0.0
	if is_crouching:
		speed = crouch_speed
	elif Input.is_action_pressed("sprint") and !height_changing and stamina > 0.0 and is_on_floor():
		speed = sprint_speed
		Stamina_cooldown_timer.start(stamina_cooldown)
		stamina -= delta * stamina_sprint_cost
		heat(0.1 * delta)
		feed(0.05 * delta)
		#camera.fov = 90
	else:
		speed = walk_speed
		#camera.fov = 75
	
	if direction == Vector3.ZERO:
		speed = 0.0
	handle_step_sfx(delta, speed, jump, fall)
	
	if height_changing:
		var cap_shape : CapsuleShape3D = collision_shape_3d.shape
		speed = lerp(crouch_speed, walk_speed, inverse_lerp(crouch_height, standing_height, cap_shape.height))
	
	
	var target := direction * speed

	var rate := acceleration if input else friction
	if not is_on_floor():
		rate = air_control if input else 0.0

	var horizontal := Vector3(velocity.x, 0.0, velocity.z).move_toward(target, rate * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	

	move_and_slide()
	handle_survival(delta)
	if interact_check.is_colliding():
		var int_target = interact_check.get_collider()
		if !int_target:
			return
		var target_class : String = int_target.get_class()
		if target_class in ["Door_test", "Switch", "Note", "Keypad", "Item_scene"]:
			player_ui.highlight_cross()
		else:
			player_ui.shadow_cross()
	else:
		player_ui.shadow_cross()

func handle_step_sfx(delta : float, speed := 0.0, jump := false, fall := false):
	if jump:
		footsteps.play()
		until_next_step = 0.5
		return
	if fall:
		footsteps.play()
		until_next_step = 0.5
		return
	if !is_on_floor():
		return
	if speed == 0.0:
		return
	var value := 1.0
	match speed:
		crouch_speed:
			value = 0.5
		sprint_speed:
			value = 2
	
	until_next_step -= delta * value
	if until_next_step <= 0.0:
		until_next_step = 0.5
		footsteps.play()

var height_changing := false
var height_tween : Tween
func change_height(new_height : float):
	height_changing = true
	var cap_shape : CapsuleShape3D = collision_shape_3d.shape
	if height_tween and height_tween.is_running():
		height_tween.kill()
	height_tween = create_tween()
	var time : float = abs(cap_shape.height - new_height) * 0.5
	height_tween.tween_property(cap_shape, "height", new_height, time)
	height_tween.tween_callback(height_changed)

func height_changed():
	height_changing = false
	var cap_shape : CapsuleShape3D = collision_shape_3d.shape
	is_crouching = cap_shape.height == crouch_height

@onready var interact_check: RayCast3D = %Interact_check
func _input(event: InputEvent) -> void:
	#if event.is_action_pressed("screenshot"):
		#var image : Image = get_viewport().get_texture().get_image()
		#image.resize(630, 500)
		#image.save_png("res://screen.png")
	if DialogueBalloon.visible:
		return
	if event.is_action_pressed("Interact"):
		var target = interact_check.get_collider()
		if !target:
			return
		var target_class : String = target.get_class()
		if target_class in ["Door_test", "Switch", "Note", "Keypad"]:
			target.switch()
		elif target_class == "Item_scene":
			pick_up(target)
		
	if event.is_action_pressed("inventory"):
		player_ui.inv_switch()
	if event.is_action_pressed("hand_right"):
		if ObjectLink.hand_right.item_data.is_empty() or !can_move_items:
			return
		if ObjectLink.player_ui.inventory_panel.visible:
			return
		if DialogueBalloon.visible or LetterReader.visible:
			return
		ObjectLink.hand_right.item_data.back().item_node.activate()
	if event.is_action_pressed("hand_left"):
		if ObjectLink.hand_left.item_data.is_empty() or !can_move_items:
			return
		if ObjectLink.player_ui.inventory_panel.visible:
			return
		if DialogueBalloon.visible or LetterReader.visible:
			return
		ObjectLink.hand_left.item_data.back().item_node.activate()
	if event.is_action_pressed("cycle_right") and can_move_items:
		ObjectLink.hand_right.cycle_through()
	if event.is_action_pressed("cycle_left") and can_move_items:
		ObjectLink.hand_left.cycle_through()

var pick_up_tween : Tween
var can_move_items := true

func pick_up(item : Item_scene):
	if ObjectLink.hand_right.can_add_item(item.item_data):
		pick_up_item(hand_right, item)
		ObjectLink.hand_right.add_item(item.item_data)
	elif ObjectLink.hand_left.can_add_item(item.item_data):
		pick_up_item(hand_left, item)
		ObjectLink.hand_left.add_item(item.item_data)

func pick_up_item(hand : Node3D, item : Item_scene, swap := false):
	can_move_items = false
	item.reparent(hand)
	item.pick_up()
	if pick_up_tween and pick_up_tween.is_running() and !swap:
		await pick_up_tween.finished
	pick_up_tween = create_tween()
	var trans : Transform3D
	match hand:
		hand_left:
			trans = item.item_data.hand_scene_l
		hand_right:
			trans = item.item_data.hand_scene_r
	pick_up_tween.tween_property(item, "transform", trans, 0.25)
	await pick_up_tween.finished
	can_move_items = true

func item_moved(item_slot_from : Item_slot, item_slot_to : Item_slot, item : Item_data):
	can_move_items = false
	# if item in hand
	if item_slot_from in [ObjectLink.hand_left, ObjectLink.hand_right]:
		# if item moved to other hand
		if item_slot_to in [ObjectLink.hand_left, ObjectLink.hand_right]:
			if !item_slot_to.item_data.is_empty():
				item_slot_to.item_data.back().item_node.hide()
			var hand_to : Node3D = get_hand_from_slot(item_slot_to)
			await pick_up_item(hand_to, item.item_node)
		# if item moved to bag
		else:
			var hand : Node3D = get_hand_from_slot(item_slot_from)
			await remove_item(hand, item)
			await hand_back(hand)
	else:
		# from bag to hand
		if item_slot_to in [ObjectLink.hand_left, ObjectLink.hand_right]:
			var hand_to : Node3D = get_hand_from_slot(item_slot_to)
			if !item_slot_to.item_data.is_empty():
				await remove_item(hand_to, item_slot_to.item_data.back())
			else:
				await remove_item(hand_to)
			await hand_back(hand_to, item)
	can_move_items = true

func item_swaped(item_slot_from : Item_slot, item_slot_to : Item_slot, item_1 : Item_data, item_2 : Item_data):
	can_move_items = false
	if item_slot_from in [ObjectLink.hand_left, ObjectLink.hand_right] and\
	item_slot_to in [ObjectLink.hand_left, ObjectLink.hand_right]:
		var hand_to : Node3D = get_hand_from_slot(item_slot_to)
		var hand_from : Node3D = hand_left if hand_to == hand_right else hand_right
		pick_up_item(hand_to, item_1.item_node, true)
		await pick_up_item(hand_from, item_2.item_node, true)
		can_move_items = true
		return
	
	if item_slot_from in [ObjectLink.hand_left, ObjectLink.hand_right]:
		var hand : Node3D = get_hand_from_slot(item_slot_from)
		await remove_item(hand, item_1)
		await hand_back(hand, item_2)
	
	if item_slot_to in [ObjectLink.hand_left, ObjectLink.hand_right]:
		var hand : Node3D = get_hand_from_slot(item_slot_to)
		await remove_item(hand, item_2)
		await hand_back(hand, item_1)
	
	can_move_items = true

func get_hand_from_slot(item_slot : Item_slot) -> Node3D:
	match item_slot:
		ObjectLink.hand_left:
			return hand_left
		ObjectLink.hand_right:
			return hand_right
	return null

func remove_item(hand : Node3D, item : Item_data = null):
	if item and item.item_node:
		item.item_node.write_data()
	var tween := create_tween()
	tween.set_parallel()
	tween.tween_property(hand, "position", hand.position + Vector3(0, -0.25, 0), 0.5)
	tween.tween_property(hand, "rotation_degrees", hand.rotation_degrees + Vector3(-40, 0, 0), 0.5)
	await tween.finished
	if item:
		item.item_node.queue_free()

func hand_back(hand : Node3D, item : Item_data = null):
	if item:
		var item_scene : Item_scene = load(item.item_scene_path).instantiate()
		hand.add_child(item_scene)
		item_scene.set_data(item)
		item_scene.pick_up()
		match hand:
			hand_right:
				item_scene.transform = item.hand_scene_r
			hand_left:
				item_scene.transform = item.hand_scene_l
	var tween := create_tween()
	tween.set_parallel()
	tween.tween_property(hand, "position", hand.position + Vector3(0, 0.25, 0), 0.5)
	tween.tween_property(hand, "rotation_degrees", hand.rotation_degrees + Vector3(40, 0, 0), 0.5)

func handle_survival(delta : float):
	cold += delta * cold_rate
	hunger += delta * hunger_rate
	if cold + hunger >= 100.0:
		death()
	stamina = clampf(stamina, 0.0, max_stamina - cold - hunger)
	if Stamina_cooldown_timer.time_left == 0.0:
		stamina = clampf(stamina + stamina_restore_speed * delta, 0.0, max_stamina)
	ObjectLink.player_ui.update_survival(self)

func hit(damage : float):
	health = clampf(health - damage, 0.0, 100.0)
	player_ui.update_health(health)
	if health == 0.0:
		death()
		#pass

func heat(value : float):
	cold = clampf(cold - value, 0.0, 100.0)

func feed(value : float):
	hunger = clampf(hunger - value, 0.0, 100.0)

var cold_power : int = 0
func set_cold(power : int):
	cold_power = power
	player_ui.update_effects(cold_power, hunger_power)
	match power:
		0:
			cold_rate = 0.0
		1:
			cold_rate = 0.1
		2:
			cold_rate = 0.3
		3:
			cold_rate = 0.8

var hunger_power : int = 0
func set_hunger(power : int):
	hunger_power = power
	player_ui.update_effects(cold_power, hunger_power)
	match power:
		0:
			hunger_rate = 0.0
		1:
			hunger_rate = 0.1
		2:
			hunger_rate = 0.3
		3:
			hunger_rate = 0.55

var save_path : String = "user://save.res"
func death():
	save.deaths_num += 1
	ResourceSaver.save(save, save_path)
	get_tree().quit()

func win():
	save.game_completed = true
	ResourceSaver.save(save, save_path)
	get_tree().quit()

func hand_remove_item(hand : Item_slot):
	can_move_items = false
	var hand_node : Node3D
	if hand == ObjectLink.hand_left:
		hand_node = hand_left
	else:
		hand_node = hand_right
	
	await remove_item(hand_node, hand.item_data.back())
	await hand.remove_item()
	if hand.item_data.is_empty():
		await hand_back(hand_node)
		can_move_items = true
		return
	await hand_back(hand_node, hand.item_data.back())
	can_move_items = true






#
