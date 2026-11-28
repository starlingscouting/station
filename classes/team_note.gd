class_name StarlingTeamNote
extends StarlingNote

var team: StarlingTeam


func _init(scouter: StarlingScouter, ref_team: StarlingTeam) -> void:
	super._init(scouter)
	team = ref_team
