class_name StarlingUILaunchpad
extends Control

enum Page {
	LAUNCH_SOURCE,
	LOADING,
	GAME_SELECT,
}

@export_group("Pages", "page")
@export var page_launch_source: StarlingUILaunchpadLaunchSourcePage
@export var page_loading: StarlingUILaunchpadLoadingPage
@export var page_game_select: StarlingUILaunchpadGameSelectPage

@onready var pages: Dictionary[Page, Control] = {
	Page.LAUNCH_SOURCE: page_launch_source,
	Page.LOADING: page_loading,
	Page.GAME_SELECT: page_game_select,
}


func _ready() -> void:
	_switch_to_page(Page.LAUNCH_SOURCE)
	page_loading.set_process(false)


func _on_launch_source_selected(source: int) -> void:
	match source:
		1:
			get_tree().change_scene_to_file("res://ui/scenes/launch_file_creator/launch_file_creator.tscn")
		3:
			if not FileAccess.file_exists("user://starling_temporary_storage.strl"):
				OS.alert("No data is saved.", "Starling Station")
				return
			await StarlingTransferManager.from_save_file()
			_to_dashboard()
		4:
			StarlingSampleData.load_sample_data()
			_to_dashboard()
		6:
			_to_dashboard()


func _to_dashboard() -> void:
	_switch_to_page(Page.LOADING)
	page_loading.start_loading()


func _on_game_pressed() -> void:
	_switch_to_page(Page.GAME_SELECT)
	page_game_select.start_selecting()


func _hide_all_pages() -> void:
	for page: Control in pages.values():
		page.visible = false


func _switch_to_page(page: Page) -> void:
	_hide_all_pages()
	pages[page].visible = true


func _on_game_selected(game: int) -> void:
	StarlingSessionConfig.game = (game as StarlingEnums.Game)
	_switch_to_page(Page.LAUNCH_SOURCE)
