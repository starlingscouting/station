class_name StarlingNote
extends RefCounted

var author: StarlingScouter
var note_content: String


func _init(scouter: StarlingScouter) -> void:
	author = scouter
