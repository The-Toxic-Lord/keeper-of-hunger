extends AudioStreamPlayer3D

class_name Player_Footsteps

var _audio_bus_idx = null
var _audio_bus_name = ""

var _reverb_effect : AudioEffectReverb
var _collision_mask

@export var sound_dict : Dictionary[String, AudioStreamRandomizer] = {}
@export var audio_collision_layers : Array[int] = [5]

@onready var material_change: Area3D = $material_change


func _ready() -> void:
	#Create an audio bus to control the effects
		
		_audio_bus_idx = AudioServer.bus_count
		_audio_bus_name = "SpatialBus#"+str(_audio_bus_idx)
		AudioServer.add_bus(_audio_bus_idx)
		AudioServer.set_bus_name(_audio_bus_idx,_audio_bus_name)
		AudioServer.set_bus_send(_audio_bus_idx,bus)
		self.bus = _audio_bus_name
		
		#Add the effects to the custom audio bus
		AudioServer.add_bus_effect(_audio_bus_idx,AudioEffectReverb.new(),0)
		_reverb_effect = AudioServer.get_bus_effect(_audio_bus_idx,0)
		_reverb_effect.wet = 0.0
		_reverb_effect.room_size = 0.0
		set_material('SNOW')
		_collision_mask = 0xFFFFFFFF
		for layer in audio_collision_layers:
			_collision_mask &= (1 << (layer-1)) 

func _on_material_change_area_entered(area: Area3D) -> void:	
	if area is not Reverb_data:
		update_material(area, true)
		return
	update_reverb(area, true)

func _on_material_change_area_exited(area: Area3D) -> void:
	if area is not Reverb_data:
		update_material(area, false)
		return
	update_reverb(area, false)

func update_material(area : Area3D, enter := true):
	if enter:
		var groups := area.get_groups()
		for group in groups:
			if sound_dict.has(group):
				set_material(group)
				return
		return
	var areas := material_change.get_overlapping_areas()
	if areas.is_empty():
		set_material('SNOW')
		return
	for _area in areas:
		if area == _area:
			continue
		var groups := _area.get_groups()
		for group in groups:
			if sound_dict.has(group):
				set_material(group)
				return

func set_material(mat_name : String):
	if stream == sound_dict[mat_name]:
		return
	stream = sound_dict[mat_name]

func update_reverb(area : Reverb_data, enter := true):
	if enter:
		set_reverb(area.wet, area.room_size)
		return
	var areas := material_change.get_overlapping_areas()
	areas.erase(area)
	var delete : Array = []
	for _area in areas:
		if _area is not Reverb_data:
			delete.append(_area)
	for _area in delete:
		areas.erase(_area)
	if areas.is_empty():
		set_reverb(0.0, 0.0)
		return
	set_reverb(areas[0].wet, areas[0].room_size)

func set_reverb(wet : float, room_size : float):
	_reverb_effect.wet = wet
	_reverb_effect.room_size = room_size





#
