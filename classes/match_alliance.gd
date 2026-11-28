class_name StarlingMatchAlliance
extends RefCounted

var score: int
var teams: Array[StarlingTeam] = []
var surrogate_teams: Array[StarlingTeam] = []
var dq_teams: Array[StarlingTeam] = []


static func from_dict(data: Dictionary) -> StarlingMatchAlliance:
	var alliance: StarlingMatchAlliance = StarlingMatchAlliance.new()
	alliance.score = data.get("score", -1)
	
	for team_key: String in data.get("team_keys", []):
		var team: StarlingTeam = await StarlingTeam.fetch_team(
			HTTPRequest.new(),
			int(team_key.trim_prefix("frc")),
			StarlingEnums.CacheMode.EXCLUSIVE
		)
		
		if team:
			alliance.teams.append(team)
	for team_key: String in data.get("surrogate_team_keys", []):
		var team: StarlingTeam = await StarlingTeam.fetch_team(
			HTTPRequest.new(),
			int(team_key.trim_prefix("frc")),
			StarlingEnums.CacheMode.EXCLUSIVE
		)
		
		if team:
			alliance.surrogate_teams.append(team)
	for team_key: String in data.get("dq_team_keys", []):
		var team: StarlingTeam = await StarlingTeam.fetch_team(
			HTTPRequest.new(),
			int(team_key.trim_prefix("frc")),
			StarlingEnums.CacheMode.EXCLUSIVE
		)
		
		if team:
			alliance.dq_teams.append(team)
	
	return alliance
