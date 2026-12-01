class_name StarlingUIScouterRankCard
extends PanelContainer

signal pressed()

@export var scouter_rank_label: Label
@export var scouter_icon_texturerect: TextureRect
@export var scouter_name_label: Label
@export var scouter_rank_details_label: Label


func set_data(scouter: StarlingScouter, rank: int) -> void:
	scouter_rank_label.text = "#" + str(rank)
	scouter_name_label.text = scouter.scouter_name
	
	var scouted_matches: int = 0
	for match_obj: StarlingMatch in StarlingSessionStorage.matches.values():
		for record: StarlingScoutingRecord in match_obj.scouting_records.values():
			if record.scouter == scouter:
				scouted_matches += 1
	
	scouter_rank_details_label.text = str(scouted_matches) + " matches scouted"


func _on_button_pressed() -> void:
	pressed.emit()
