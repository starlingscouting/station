class_name StarlingUILaunchpad
extends Control


func _on_launch_source_selected(source: int) -> void:
	match source:
		1:
			get_tree().change_scene_to_file("res://ui/scenes/launch_file_creator/launch_file_creator.tscn")
		3:
			if not FileAccess.file_exists("user://starling_temporary_storage.strl"):
				OS.alert("No data is saved.", "Starling Station")
				return
			await StarlingTransferManager.from_save_file()
			get_tree().change_scene_to_file("res://ui/scenes/main/main.tscn")
		4:
			StarlingSampleData.load_sample_data()
			get_tree().change_scene_to_file("res://ui/scenes/main/main.tscn")
		6:
			get_tree().change_scene_to_file("res://ui/scenes/main/main.tscn")
