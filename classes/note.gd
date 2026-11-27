class_name StarlingNote
extends Node

var scouter_uuid: String
var note_content: String


func _init(scouter: StarlingScouter) -> void:
	scouter_uuid = scouter.uuid
