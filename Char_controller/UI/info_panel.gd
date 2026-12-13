extends MarginContainer

class_name Info_panel

@onready var item_name: Label = %Item_name
@onready var item_desc: Label = %Item_desc

func _ready() -> void:
	ObjectLink.info_panel = self

func update(item : Item_data):
	show()
	item_name.text = item.name
	var st := item.get_description()
	if st == "":
		item_desc.hide()
		return
	item_desc.show()
	item_desc.text = st
