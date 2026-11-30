class_name StarlingUIMainHomePage
extends Control

signal going_to_teams()
signal going_to_matches()
signal going_to_leaderboard()
signal going_to_scouters()
signal going_to_transfer()
signal going_to_settings()


func _on_teams_pressed() -> void:
	going_to_teams.emit()


func _on_matches_pressed() -> void:
	going_to_matches.emit()


func _on_leaderboard_pressed() -> void:
	going_to_leaderboard.emit()


func _on_scouters_pressed() -> void:
	going_to_scouters.emit()


func _on_transfer_pressed() -> void:
	going_to_transfer.emit()


func _on_settings_pressed() -> void:
	going_to_settings.emit()


func _on_quit_dialog_confirmed() -> void:
	# TODO: save dataset to temporary file
	get_tree().quit()

