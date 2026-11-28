class_name StarlingUIMainTeamsPage
extends MarginContainer

signal going_back()

@export var back_button: Button


func _ready() -> void:
	back_button.pressed.connect(going_back.emit)
