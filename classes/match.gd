class_name StarlingMatch
extends RefCounted

const VERSION: int = 1

var uuid: String = StarlingUUID.v4()
var match_name: String
var red_alliance: StarlingMatchAlliance
var blue_alliance: StarlingMatchAlliance
var winning_alliance: StarlingEnums.AllianceColor
var start_timestamp: int
var end_timestamp: int
var scouting_records: Dictionary[int, StarlingScoutingRecord] = {}


static func from_tba_dict(data: Dictionary) -> StarlingMatch:
	if data.get("version", 0) != VERSION:
		push_error("cannot load match from datatype version " + str(data.get("version", 0)))
		return null
	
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


static func from_transfer_dict(data: Dictionary) -> StarlingMatch:
	var match_obj: StarlingMatch = StarlingMatch.new()
	match_obj.uuid = data.get("uuid", StarlingUUID.v4())
	match_obj.match_name = data.get("match_name", "")
	match_obj.winning_alliance = data.get("winning_alliance", StarlingEnums.AllianceColor.RED)
	match_obj.start_timestamp = data.get("start_timestamp", 0)
	match_obj.end_timestamp = data.get("end_timestamp", 0)
	
	var red_alliance_data: Dictionary = data.get("red_alliance", {})
	if not red_alliance_data.is_empty():
		match_obj.red_alliance = StarlingMatchAlliance.from_transfer_dict(red_alliance_data)
	var blue_alliance_data: Dictionary = data.get("blue_alliance", {})
	if not blue_alliance_data.is_empty():
		match_obj.blue_alliance = StarlingMatchAlliance.from_transfer_dict(blue_alliance_data)
	
	return match_obj


func to_transfer_dict() -> Dictionary:
	return {
		"version": VERSION,
		"uuid": uuid,
		"match_name": match_name,
		"red_alliance": red_alliance.to_transfer_dict() if red_alliance != null else {},
		"blue_alliance": blue_alliance.to_transfer_dict() if blue_alliance != null else {},
		"winning_alliance": winning_alliance,
		"start_timestamp": start_timestamp,
		"end_timestamp": end_timestamp,
	}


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
