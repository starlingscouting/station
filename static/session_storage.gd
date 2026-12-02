extends Node

const VERSION: int = 1

var teams: Dictionary[int, StarlingTeam] = {}
var matches: Dictionary[String, StarlingMatch] = {}
var scouters: Array[StarlingScouter] = []


func from_transfer_dict(data: Dictionary) -> void:
    if data.get("version", 0) != VERSION:
        push_error("cannot load session from datatype version " + str(data.get("version", 0)))
        return

    for team_data: Dictionary in data.get("teams", []):
        var team: StarlingTeam = StarlingTeam.from_transfer_dict(team_data)
        if team:
            teams[team.team_number] = team
    
    for match_data: Dictionary in data.get("matches", []):
        var match_obj: StarlingMatch = StarlingMatch.from_transfer_dict(match_data)
        if match_obj:
            matches[match_obj.match_key] = match_obj

    for scouter_data: Dictionary in data.get("scouters", []):
        var scouter: StarlingScouter = StarlingScouter.from_transfer_dict(scouter_data)
        if scouter:
            scouters.append(scouter)


func to_transfer_dict() -> Dictionary:
    var team_data_array: Array = []
    var match_data_array: Array = []
    var scouter_data_array: Array = []

    for team: StarlingTeam in teams.values():
        team_data_array.append(team.to_transfer_dict())
    
    for match_obj: StarlingMatch in matches.values():
        match_data_array.append(match_obj.to_transfer_dict())

    for scouter: StarlingScouter in scouters:
        scouter_data_array.append(scouter.to_transfer_dict())

    return {
        "version": VERSION,
        "teams": team_data_array,
        "matches": match_data_array,
        "scouters": scouter_data_array,
    }