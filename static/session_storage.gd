extends Node

const VERSION: int = 1

var teams: Dictionary[int, StarlingTeam] = {}
var matches: Dictionary[StarlingMatchIdentifier, StarlingMatch] = {}
var scouters: Dictionary[String, StarlingScouter] = {}


func to_transfer_dict() -> Dictionary:
	var team_data_array: Array = []
	var match_data_array: Array = []
	var scouter_data_array: Array = []

	for team: StarlingTeam in teams.values():
		team_data_array.append(team.to_transfer_dict())
	
	for match_obj: StarlingMatch in matches.values():
		match_data_array.append(match_obj.to_transfer_dict())

	for scouter: StarlingScouter in scouters.values():
		scouter_data_array.append(scouter.to_transfer_dict())

	return {
		"version": VERSION,
		"teams": team_data_array,
		"matches": match_data_array,
		"scouters": scouter_data_array,
	}
