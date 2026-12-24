class_name StarlingUIMainLeaderboardPage
extends PanelContainer

signal going_back()

@export var scouters_list: VBoxContainer
@export var scouter_rank_card_scene: PackedScene


func _ready() -> void:
	populate_scouter_list()


func populate_scouter_list() -> void:
	for child: Node in scouters_list.get_children():
		child.queue_free()
	
	var scouter_scores: Dictionary[String, int] = {}

	for scouter: String in StarlingSessionStorage.scouters.keys():
		scouter_scores[scouter] = 0

	for match_obj: StarlingMatch in StarlingSessionStorage.matches.values():
		for record: StarlingScoutingRecord in match_obj.scouting_records.values():
			if scouter_scores.has(record.scouter):
				scouter_scores[record.scouter] += 1
	
	for team: StarlingTeam in StarlingSessionStorage.teams.values():
		for note: StarlingTeamNote in team.notes.values():
			if scouter_scores.has(note.author):
				scouter_scores[note.author] += 1
	
	var sorted_scouters: Array[String] = scouter_scores.keys()
	sorted_scouters.sort_custom(func(a: String, b: String) -> bool:
		var score_a: int = scouter_scores[a]
		var score_b: int = scouter_scores[b]

		var scouter_a: StarlingScouter = StarlingSessionStorage.scouters[a]
		var scouter_b: StarlingScouter = StarlingSessionStorage.scouters[b]

		if score_a == score_b:
			return scouter_a.scouter_name.naturalnocasecmp_to(scouter_b.scouter_name) < 0

		return score_a > score_b
	)

	var current_rank: int = 1

	for i: int in range(sorted_scouters.size()):
		var scouter: String = sorted_scouters[i]

		if i > 0 and scouter_scores[scouter] < scouter_scores[sorted_scouters[i - 1]]:
			current_rank += 1
		
		var scouter_obj: StarlingScouter = StarlingSessionStorage.scouters[scouter]

		var scouter_rank_card_instance: StarlingUIScouterRankCard = scouter_rank_card_scene.instantiate()
		scouter_rank_card_instance.set_data(scouter_obj, current_rank)
		scouters_list.add_child(scouter_rank_card_instance)


func _on_back_pressed() -> void:
	going_back.emit()
