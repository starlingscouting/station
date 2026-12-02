class_name StarlingUIMainScoutersPage
extends Control

signal going_back()

@export var scouters_list: VBoxContainer
@export var scouter_selector_card_scene: PackedScene


func _ready() -> void:
	populate_scouter_list()


func populate_scouter_list() -> void:
	for child: Node in scouters_list.get_children():
		child.queue_free()
	
	for scouter: StarlingScouter in StarlingSessionStorage.scouters.values():
		var scouter_selector_card_instance: StarlingUIScouterSelectorCard = scouter_selector_card_scene.instantiate()
		scouter_selector_card_instance.set_data(scouter)
		scouters_list.add_child(scouter_selector_card_instance)


func _on_back_pressed() -> void:
	going_back.emit()


func _on_create_scouter_window_scouter_created() -> void:
	populate_scouter_list()
