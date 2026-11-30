class_name StarlingUICreateScouterWindow
extends Window

signal scouter_created()

@export var scouter_name_edit: LineEdit


func create_scouter() -> void:
	var scouter: StarlingScouter = StarlingScouter.new()
	scouter.scouter_name = scouter_name_edit.text
	
	for existing_scouter: StarlingScouter in StarlingSessionStorage.scouters:
		if existing_scouter.scouter_name == scouter.scouter_name:
			var existing_index: int = StarlingSessionStorage.scouters.find(existing_scouter)
			StarlingSessionStorage.scouters.set(existing_index, scouter)
			scouter_created.emit()
			hide()
			return

	StarlingSessionStorage.scouters.append(scouter)
	
	scouter_created.emit()
	hide()