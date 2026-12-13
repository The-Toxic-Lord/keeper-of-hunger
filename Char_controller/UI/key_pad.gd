extends MarginContainer

class_name Key_pad

func _ready() -> void:
	var grid_container: GridContainer = $MarginContainer/GridContainer
	var temp : Array = grid_container.get_children()

	for id in temp.size():
		if id in [9, 11]:
			continue
		var node : BaseButton = temp[id]
		if id < 10:
			node.pressed.connect(add_number.bind(str(id+1)))
		else:
			node.pressed.connect(add_number.bind(str(0)))

func set_check(st : String, _door : Door_node):
	check_str = st
	current_str = ""
	door = _door
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	show()

var check_str : String = ""
var current_str : String = ""
var door : Door_node

func add_number(st : String):
	sfx.play()
	current_str += st

func _on_reset_pressed() -> void:
	sfx_error.play()
	current_str = ""

@onready var sfx: AudioStreamPlayer = $sfx
@onready var sfx_error: AudioStreamPlayer = $sfx_error


func _on_enter_pressed() -> void:
	if check_str == current_str:
		sfx.play()
		door.unlock()
	else:
		sfx_error.play()
	current_str = ""
	hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
