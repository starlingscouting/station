class_name StarlingUIScouterInfoSection
extends MarginContainer

@export var scouter_match_board: StarlingUIScouterMatchBoard
@export var scouter_notes_board: StarlingUIScouterTeamNotesBoard


func set_data(scouter: StarlingScouter) -> void:	
	scouter_match_board.populate_list(scouter)
	scouter_notes_board.populate_list(scouter)
