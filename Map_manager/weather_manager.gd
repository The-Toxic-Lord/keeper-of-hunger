extends Node

class_name Weather_manager

var cables : Array[Cable] = []
var snow : GPUParticles3D
signal stage_change

func _ready() -> void:
	ObjectLink.weather_manager = self
	set_physics_process(false)
	sky_mat = world_environment.environment.sky.sky_material
	env = world_environment.environment

func get_objects_links():
	for child in %Cables.get_children():
		if child is Cable:
			cables.append(child)
	snow = %Snow

@export var cable_param_sets : Dictionary[String, Dictionary] = {}
func set_cables_sway(_set_name : String):
	var wind : Vector2 = cable_param_sets[_set_name]["wind"]
	var deform : float = cable_param_sets[_set_name]["deform"]
	for cable in cables:
		cable.set_cable_param(wind, deform)

var game_time := 0.0
@onready var world_environment: WorldEnvironment = $WorldEnvironment
var sky_mat : ProceduralSkyMaterial
var env : Environment
@onready var sun : DirectionalLight3D = $DirectionalLight3D

@export var stage_time := 180.0

@export var sun_angle : Array[float] = []
@export var sun_color : Array[Color] = []
@export var sun_power : Array[float] = []
@export var sky_color : Array[Color] = []
@export var horizon_color : Array[Color] = []
@export var ambient_power : Array[float] = []
@export var snow_amount : Array[int] = []
@export var player_cold : Array[int] = []
@export var cable_sway : Array[String] = []

func start():
	set_physics_process(true)

var disabled := false
func disable():
	disabled = true
	snow.amount_ratio = 0.0
	await get_tree().physics_frame
	update_weather(1, stage_time)

var prev_stage := -1
func _physics_process(delta: float) -> void:
	if disabled:
		return
	game_time += delta
	@warning_ignore("narrowing_conversion")
	var stage : int = game_time / stage_time
	if stage > 4:
		return
	var time_into_stage : float = game_time - stage * stage_time
	match stage:
		0, 1:
			sun.light_color = lerp(sun_color[stage], sun_color[stage+1], time_into_stage / stage_time)
			sun.rotation.x = deg_to_rad(lerp(sun_angle[stage], sun_angle[stage+1], time_into_stage / stage_time))
			sun.light_energy = lerp(sun_power[stage], sun_power[stage+1], time_into_stage / stage_time)
			sky_mat.sky_top_color = lerp(sky_color[stage], sky_color[stage+1], time_into_stage / stage_time)
			sky_mat.sky_horizon_color = lerp(horizon_color[stage], horizon_color[stage+1], time_into_stage / stage_time)
			env.ambient_light_sky_contribution = lerp(ambient_power[stage], ambient_power[stage+1], time_into_stage / stage_time)
			sky_mat.ground_energy_multiplier = sun.light_energy
	
	if stage < 4:
		await update_snow(stage, time_into_stage / stage_time)
	
	if prev_stage != stage:
		if stage == 2:
			sun.hide()
		prev_stage = stage
		stage_change.emit()
		ObjectLink.player.set_cold(player_cold[stage])
		set_cables_sway(cable_sway[stage])

func update_weather(stage : int, time_into_stage : float):
	match stage:
		0, 1:
			sun.light_color = lerp(sun_color[stage], sun_color[stage+1], time_into_stage / stage_time)
			sun.rotation.x = deg_to_rad(lerp(sun_angle[stage], sun_angle[stage+1], time_into_stage / stage_time))
			sun.light_energy = lerp(sun_power[stage], sun_power[stage+1], time_into_stage / stage_time)
			sky_mat.sky_top_color = lerp(sky_color[stage], sky_color[stage+1], time_into_stage / stage_time)
			sky_mat.sky_horizon_color = lerp(horizon_color[stage], horizon_color[stage+1], time_into_stage / stage_time)
			env.ambient_light_sky_contribution = lerp(ambient_power[stage], ambient_power[stage+1], time_into_stage / stage_time)
			sky_mat.ground_energy_multiplier = sun.light_energy

var snow_stage := -1
func update_snow(stage : int, time_ratio : float):
	var ratio : float
	if snow_amount[stage] > snow_amount[stage+1]:
		ratio = snow_amount[stage+1] as float / snow_amount[stage]
		#print(snow.amount_ratio)
		snow.amount_ratio = lerp(1.0, ratio, time_ratio)
	else:
		ratio = snow_amount[stage] as float / snow_amount[stage+1]
		snow.amount_ratio = lerp(ratio, 1.0, time_ratio)
	
	if snow_stage != stage:
		snow_stage = stage
		if snow_amount[stage] > snow_amount[stage+1]:
			snow.amount = snow_amount[stage]
		else:
			snow.amount = snow_amount[stage+1]





#
