class_name StarlingUILaunchFileCreatorDataSourcePage
extends StarlingUILaunchFileCreatorPage

signal data_source_selected(source: int)


func _on_csv_button_pressed() -> void:
	data_source_selected.emit(1)


func _on_tba_button_pressed() -> void:
	data_source_selected.emit(2)


