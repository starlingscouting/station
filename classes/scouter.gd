class_name StarlingScouter
extends RefCounted

var uuid: String
var scouter_name: String


func _init():
	uuid = StarlingUUID.v4()
