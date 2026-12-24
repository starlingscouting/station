@tool
class_name StarlingUIGameSelectorCard
extends PanelContainer

signal pressed()

@export var game_name: String:
	set(new_name):
		if is_node_ready():
			game_name = new_name
			game_name_label.text = game_name
@export var selected: bool:
	set(new_value):
		if is_node_ready():
			selected = new_value
			check_icon.visible = selected

@export var game_name_label: Label
@export var check_icon: TextureRect


func _ready() -> void:
	game_name_label.text = game_name
	check_icon.visible = selected


func _on_button_pressed() -> void:
	pressed.emit()
