extends Node

var network_access_enabled: bool = false
var station_name: String
var game: StarlingEnums.Game = StarlingEnums.Game.REBUILT


func _ready() -> void:
	var id: String = OS.get_unique_id()
	station_name = "Station " + id.substr(0, 8)
