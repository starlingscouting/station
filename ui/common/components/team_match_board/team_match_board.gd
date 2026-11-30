class_name StarlingUITeamMatchBoard
extends PanelContainer

@export var team_match_card_list: VBoxContainer
@export var team_match_card_scene: PackedScene


func populate_list(team: StarlingTeam) -> void:
	for child: Node in team_match_card_list.get_children():
		child.queue_free()
	
	for match_obj: StarlingMatch in StarlingSessionStorage.matches.values():
		if match_obj.contains_team(team):
			var match_card_instance: StarlingUITeamMatchCard = team_match_card_scene.instantiate()
			match_card_instance.set_data(match_obj, team)
			team_match_card_list.add_child(match_card_instance)
