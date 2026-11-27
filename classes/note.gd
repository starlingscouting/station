class_name StarlingNote
extends Node

var author: StarlingScouter
var note_content: String


func _init(scouter: StarlingScouter) -> void:
	author = scouter
