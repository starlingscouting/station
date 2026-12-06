class_name StarlingUILaunchpad
extends Control


func _on_launch_source_selected(source: int) -> void:
	match source:
		1:
			get_tree().change_scene_to_file("res://ui/scenes/launch_file_creator/launch_file_creator.tscn")
		4:
			StarlingSampleData.load_sample_data()
			get_tree().change_scene_to_file("res://ui/scenes/main/main.tscn")
		6:
			get_tree().change_scene_to_file("res://ui/scenes/main/main.tscn")
