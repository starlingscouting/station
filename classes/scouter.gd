class_name StarlingScouter
extends RefCounted

var uuid: String
var scouter_name: String


func _init():
	uuid = StarlingUUID.v4()


static func find_by_uuid(search_uuid: String) -> StarlingScouter:
	for scouter: StarlingScouter in StarlingSessionStorage.scouters:
		if scouter.uuid == search_uuid:
			return scouter
	return null