class_name StarlingUIScouterTeamNotesBoardEditor
extends Control

signal going_back()

@export var note_text_field: TextEdit

var active_note: StarlingTeamNote


func set_data(note: StarlingTeamNote) -> void:
	active_note = note
	note_text_field.text = note.note_content


func _on_back_pressed() -> void:
	going_back.emit()


func _on_save_pressed() -> void:
	active_note.note_content = note_text_field.text
	going_back.emit()
