class_name StarlingUICreateScouterWindow
extends Window

signal scouter_created()

@export var scouter_name_edit: LineEdit


func create_scouter() -> void:
	var scouter: StarlingScouter = StarlingScouter.new()
	scouter.scouter_name = scouter_name_edit.text
	
	var existing_index: int = StarlingSessionStorage.scouters.find_custom(func(existing_scouter: StarlingScouter): return existing_scouter.scouter_name == scouter.scouter_name)

	if existing_index != -1:
		StarlingSessionStorage.scouters[existing_index] = scouter
	else:
		StarlingSessionStorage.scouters.append(scouter)

	scouter_created.emit()
	hide()