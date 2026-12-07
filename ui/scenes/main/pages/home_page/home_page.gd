class_name StarlingUIMainHomePage
extends PanelContainer

signal going_to_teams()
signal going_to_matches()
signal going_to_leaderboard()
signal going_to_scouters()
signal going_to_transfer()
signal going_to_settings()

var quit_failure_timer: SceneTreeTimer
var quit_failure_cooldown_active: bool = false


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
	if StarlingTransferManager.to_save_file() == OK or quit_failure_cooldown_active:
		get_tree().quit()
	else:
		quit_failure_cooldown_active = true
		quit_failure_timer = get_tree().create_timer(5.0)
		quit_failure_timer.timeout.connect(func() -> void: quit_failure_cooldown_active = false)
		OS.alert("Failed to save data to file. Press Quit again to exit without saving. Wait 5 seconds and press Quit to try again.", "Starling Station")
