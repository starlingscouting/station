extends Control

@export var animator: AnimationPlayer


func _ready() -> void:
	animator.play("appear_window")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_launch_source_selected(source: int) -> void:
	match source:
		1:
			animator.play_backwards("appear_window")
			await animator.animation_finished
			get_tree().change_scene_to_file("res://ui/scenes/launch_file_creator/launch_file_creator.tscn")
		5:
			animator.play_backwards("appear_window")
			await animator.animation_finished
