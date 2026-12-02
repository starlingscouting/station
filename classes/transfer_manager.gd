class_name StarlingTransferManager

const STORAGE_VERSION: int = 1


func from_session_storage_transfer_dict(data: Dictionary) -> void:
	if data.get("version", 0) != STORAGE_VERSION:
		push_error("cannot load session from datatype version " + str(data.get("version", 0)))
		return

	var team_data_array: Array = data.get("teams", [])
	var match_data_array: Array = data.get("matches", [])
	var scouter_data_array: Array = data.get("scouters", [])

	var teams: Dictionary[int, StarlingTeam] = {}
	var matches: Dictionary[String, StarlingMatch] = {}
	var scouters: Dictionary[String, StarlingScouter] = {}

	for team_data: Dictionary in team_data_array:
		var team: StarlingTeam = StarlingTeam.from_transfer_dict(team_data)
		if team:
			teams[team.team_number] = team
	
	for match_data: Dictionary in match_data_array:
		var match_obj: StarlingMatch = StarlingMatch.from_transfer_dict(match_data)
		if match_obj:
			matches[match_obj.uuid] = match_obj

	for scouter_data: Dictionary in scouter_data_array:
		var scouter: StarlingScouter = StarlingScouter.from_transfer_dict(scouter_data)
		if scouter:
			scouters[scouter.uuid] = scouter
	
	for team: StarlingTeam in teams.values():
		if StarlingSessionStorage.teams.has(team.team_number):
			# TODO: handle merging team data
			pass
		else:
			StarlingSessionStorage.teams[team.team_number] = team
	
	for match_obj: StarlingMatch in matches.values():
		if StarlingSessionStorage.matches.has(match_obj.uuid):
			# TODO: handle merging match data
			pass
		else:
			StarlingSessionStorage.matches[match_obj.uuid] = match_obj
	
	for scouter: StarlingScouter in scouters.values():
		StarlingSessionStorage.scouters[scouter.uuid] = scouter