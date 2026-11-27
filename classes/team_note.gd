class_name StarlingTeamNote
extends StarlingNote

var team_key: String


func _init(scouter: StarlingScouter, new_team_key: String) -> void:
	super._init(scouter)
	team_key = new_team_key
