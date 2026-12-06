class_name StarlingUICreateScouterWindow
extends Window

signal scouter_created()

@export var scouter_name_edit: LineEdit


func create_scouter() -> void:
	var scouter: StarlingScouter = StarlingScouter.new()
	scouter.scouter_name = scouter_name_edit.text
	
	var existing_scouter: StarlingScouter = StarlingSessionStorage.scouters.get(scouter.uuid)

	if existing_scouter:
		StarlingSessionStorage.scouters[scouter.uuid] = scouter
	else:
		StarlingSessionStorage.scouters.set(scouter.uuid, scouter)

	scouter_created.emit()
	hide()