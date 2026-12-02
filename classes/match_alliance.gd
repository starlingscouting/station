class_name StarlingMatchAlliance
extends RefCounted

var score: int
var teams: Array[int] = []
static func from_tba_dict(data: Dictionary) -> StarlingMatchAlliance:
	var alliance: StarlingMatchAlliance = StarlingMatchAlliance.new()
	alliance.score = data.get("score", -1)
	
	for team_key: String in data.get("team_keys", []):
		var team_number: int = int(team_key.trim_prefix("frc"))
		if team_number:
			alliance.teams.append(team_number)
	
	return alliance
