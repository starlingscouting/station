class_name StarlingTeamNote
extends RefCounted

var author: StarlingScouter
var note_content: String
var team: StarlingTeam


func _init(scouter: StarlingScouter, ref_team: StarlingTeam) -> void:
	author = scouter
	team = ref_team

