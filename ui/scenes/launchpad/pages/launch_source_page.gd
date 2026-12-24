class_name StarlingUILaunchpadLaunchSourcePage
extends Control

signal launch_source_selected(source: int)

@export var game_select_button: Button
@export var version_label: Label


func _ready() -> void:
	var game_text: String = "Unknown"
	
	match StarlingSessionConfig.game:
		StarlingEnums.Game.REBUILT:
			game_text = "REBUILT"
	
	game_select_button.text = game_text
	var version_string: String = str(
		"v",
		StarlingConstants.STARLING_STATION_VERSION.get(StarlingConstants.VersionNumber.MAJOR, "?"),
		".",
		StarlingConstants.STARLING_STATION_VERSION.get(StarlingConstants.VersionNumber.MINOR, "?"),
		".",
		StarlingConstants.STARLING_STATION_VERSION.get(StarlingConstants.VersionNumber.PATCH, "?"),
		"-",
		StarlingConstants.STARLING_STATION_VERSION.get(StarlingConstants.VersionNumber.TAG, "unknown"),
	)
	version_label.text = version_string


func _on_create_launch_file_pressed() -> void:
	launch_source_selected.emit(1)


func _on_load_launch_file_pressed() -> void:
	launch_source_selected.emit(2)


func _on_reload_previous_pressed() -> void:
	launch_source_selected.emit(3)


func _on_start_from_sample_pressed() -> void:
	launch_source_selected.emit(4)


func _on_start_using_internet_pressed() -> void:
	launch_source_selected.emit(5)


func _on_start_from_nothing_confirmed() -> void:
	launch_source_selected.emit(6)
