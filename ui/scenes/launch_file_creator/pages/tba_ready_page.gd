class_name StarlingUILaunchFileCreatorTBAReadyPage
extends StarlingUILaunchFileCreatorPage

signal creating_launch_file()


func _on_cancel_pressed() -> void:
	get_tree().quit()


func _on_create_pressed() -> void:
	creating_launch_file.emit()
