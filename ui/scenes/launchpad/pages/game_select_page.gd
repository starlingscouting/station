class_name StarlingUILaunchpadGameSelectPage
extends Control

signal game_selected(game: StarlingEnums.Game)

@export var rebuilt_card: StarlingUIGameSelectorCard


func start_selecting() -> void:
	rebuilt_card.game_name = "REBUILT"
	rebuilt_card.selected = StarlingSessionConfig.game == StarlingEnums.Game.REBUILT


func _on_rebuilt_selected() -> void:
	game_selected.emit(StarlingEnums.Game.REBUILT)
