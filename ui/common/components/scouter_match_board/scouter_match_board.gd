class_name StarlingUIScouterMatchBoard
extends PanelContainer

@export var scouter_match_card_list: VBoxContainer
@export var scouter_match_card_scene: PackedScene
@export var rebuilt_scouting_data_viewer_window: StarlingRebuiltScoutingDataViewer


func populate_list(scouter: StarlingScouter) -> void:
	for child: Node in scouter_match_card_list.get_children():
		child.queue_free()
	
	for match_obj: StarlingMatch in StarlingSessionStorage.matches.values():
		for scouting_record: StarlingScoutingRecord in match_obj.scouting_records.values():
			if scouting_record.scouter == scouter.uuid:
				var team: StarlingTeam = StarlingSessionStorage.teams.get(scouting_record.scouted_team)
				var match_card_instance: StarlingUIScouterMatchCard = scouter_match_card_scene.instantiate()
				match_card_instance.set_data(match_obj, team)
				match_card_instance.pressed.connect(_on_match_card_pressed.bind(match_obj, team))
				scouter_match_card_list.add_child(match_card_instance)


func _on_match_card_pressed(match_obj: StarlingMatch, team: StarlingTeam) -> void:
	var scouting_record: StarlingScoutingRecord = match_obj.scouting_records.get(team.team_number)
	if scouting_record:
		rebuilt_scouting_data_viewer_window.set_data(scouting_record)
		rebuilt_scouting_data_viewer_window.popup_centered()
