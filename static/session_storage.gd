extends Node

signal conflicting_data(
	teams: Dictionary[StarlingTeam, StarlingTeam],
	matches: Dictionary[StarlingMatch, StarlingMatch],
	scouting_records: Dictionary[StarlingScoutingRecord, StarlingScoutingRecord]
)

const VERSION: int = 1

var teams: Dictionary[int, StarlingTeam] = {}
var matches: Dictionary[String, StarlingMatch] = {}
var scouters: Dictionary[String, StarlingScouter] = {}


func _ready() -> void:
	StarlingNetworkTransferManager.exchange_handler = _on_satellite_wifi_exchange


func from_transfer_dict(data: Dictionary) -> void:
	if data.get("version", 0) != VERSION:
		push_error("cannot load storage from datatype version " + str(data.get("version", 0)))
		return

	var team_data_array: Array = data.get("teams", [])
	var match_data_array: Array = data.get("matches", [])
	var scouter_data_array: Array = data.get("scouters", [])

	var conflicting_teams: Dictionary[StarlingTeam, StarlingTeam] = {}
	var conflicting_matches: Dictionary[StarlingMatch, StarlingMatch] = {}
	var conflicting_scouting_records: Dictionary[StarlingScoutingRecord, StarlingScoutingRecord] = {}

	for team_data: Dictionary in team_data_array:
		var team: StarlingTeam = StarlingTeam.from_transfer_dict(team_data)
		if team:
			if teams.has(team.team_number):
				var existing_team: StarlingTeam = teams[team.team_number]
				if team.team_name != existing_team.team_name:
					conflicting_teams.set(existing_team, team)
					continue
				if team.location != existing_team.location:
					conflicting_teams.set(existing_team, team)
					pass
				if team.avatar_image != existing_team.avatar_image:
					conflicting_teams.set(existing_team, team)
					pass
				
				for note: StarlingTeamNote in team.notes:
					var matching_note: StarlingTeamNote
					for existing_note: StarlingTeamNote in existing_team.notes:
						if (
							note.author == existing_note.author
							and note.team_number == existing_note.team_number
							and note.note_content == existing_note.note_content
						):
							matching_note = existing_note
							break
					if matching_note:
						continue
					existing_team.notes.append(note)
			else:
				teams.set(team.team_number, team)
	
	for match_data: Dictionary in match_data_array:
		var match_obj: StarlingMatch = StarlingMatch.from_transfer_dict(match_data)
		if match_obj:
			if match_obj.match_identifier:
				if matches.has(match_obj.match_name):
					var existing_match: StarlingMatch = matches[match_obj.match_name]
					var existing_scouting_records: Array[int] = existing_match.scouting_records.keys()
					var scouting_records: Array[int] = match_obj.scouting_records.keys()

					for record: int in scouting_records:
						if existing_scouting_records.has(record):
							if existing_match.scouting_records[record].to_transfer_dict() != match_obj.scouting_records[record].to_transfer_dict():
								conflicting_scouting_records.set(existing_match.scouting_records[record], match_obj.scouting_records[record])
								continue
						else:
							existing_match.scouting_records.set(record, match_obj.scouting_records[record])
				else:
					matches.set(match_obj.match_name, match_obj)
	
	for scouter_data: Dictionary in scouter_data_array:
		var scouter: StarlingScouter = StarlingScouter.from_transfer_dict(scouter_data)
		if scouter:
			if not scouters.has(scouter.uuid):
				scouters.set(scouter.uuid, scouter)
		else:
			push_error("failed to import scouter: " + scouter_data.get("uuid", "(unknown uuid)"))
	
	if conflicting_teams.size() > 0 or conflicting_matches.size() > 0 or conflicting_scouting_records.size() > 0:
		conflicting_data.emit(conflicting_teams, conflicting_matches, conflicting_scouting_records)
		return

	validate_storage()


func to_transfer_dict() -> Dictionary:
	var team_data_array: Array[Dictionary] = []
	
	for team: StarlingTeam in teams.values():
		if not team.validate_team(): continue
		team_data_array.append(team.to_transfer_dict())
	
	var match_data_array: Array[Dictionary] = []

	for match_obj: StarlingMatch in matches.values():
		if not match_obj.validate_match(): continue
		if not match_obj.match_identifier.validate_match_identifier(): continue
		match_data_array.append(match_obj.to_transfer_dict())
	
	var scouter_data_array: Array[Dictionary] = []

	for scouter: StarlingScouter in scouters.values():
		if not scouter.validate_scouter(): continue
		scouter_data_array.append(scouter.to_transfer_dict())
	
	return {
		"version": VERSION,
		"teams": team_data_array,
		"matches": match_data_array,
		"scouters": scouter_data_array,
	}


func validate_storage() -> void:
	var invalid_teams: Array[int] = []
	for team_number: int in teams.keys():
		var team: StarlingTeam = teams.get(team_number)
		if team == null or not team.validate_team():
			invalid_teams.append(team_number)
	
	for invalid_team: int in invalid_teams:
		teams.erase(invalid_team)

	var invalid_matches: Array[String] = []
	for match_name: String in matches.keys():
		var match_obj: StarlingMatch = matches.get(match_name)
		if match_obj == null or not match_obj.validate_match():
			invalid_matches.append(match_name)
	
	for invalid_match: String in invalid_matches:
		matches.erase(invalid_match)
	
	var invalid_scouters: Array[String] = []
	for scouter_uuid: String in scouters.keys():
		var scouter: StarlingScouter = scouters.get(scouter_uuid)
		if scouter == null or not scouter.validate_scouter():
			invalid_scouters.append(scouter_uuid)
	
	for invalid_scouter: String in invalid_scouters:
		scouters.erase(invalid_scouter)


func _on_satellite_wifi_exchange(from_satellite_dict: Dictionary) -> Dictionary:
	from_transfer_dict(from_satellite_dict)
	return to_transfer_dict()
