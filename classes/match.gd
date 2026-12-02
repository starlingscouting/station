class_name StarlingMatch
extends RefCounted

var uuid: String = StarlingUUID.v4()
var match_name: String
var red_alliance: StarlingMatchAlliance
var blue_alliance: StarlingMatchAlliance
var winning_alliance: StarlingEnums.AllianceColor
var start_timestamp: int
var end_timestamp: int
var scouting_records: Dictionary[int, StarlingScoutingRecord] = {}


static func from_tba_dict(data: Dictionary) -> StarlingMatch:
	var match_obj: StarlingMatch = StarlingMatch.new()
	
	if data.get("winning_alliance") == "blue":
		match_obj.winning_alliance = StarlingEnums.AllianceColor.BLUE
	else:
		match_obj.winning_alliance = StarlingEnums.AllianceColor.RED
	
	var alliances_data: Dictionary = data.get("alliances", {})
	if alliances_data.has("red"):
		var alliance_data: Dictionary = alliances_data["red"]
		match_obj.red_alliance = StarlingMatchAlliance.from_tba_dict(alliance_data)
	if alliances_data.has("blue"):
		var alliance_data: Dictionary = alliances_data["blue"]
		match_obj.blue_alliance = StarlingMatchAlliance.from_tba_dict(alliance_data)
	
	return match_obj


func contains_team(team: StarlingTeam) -> bool:
	if (
		red_alliance.teams.has(team) or
		blue_alliance.teams.has(team)
	):
		return true
	return false


static func find_by_uuid(search_uuid: String) -> StarlingMatch:
	for match_obj: StarlingMatch in StarlingSessionStorage.matches.values():
		if match_obj.uuid == search_uuid:
			return match_obj
	return null