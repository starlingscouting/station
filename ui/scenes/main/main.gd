class_name StarlingUIMain
extends Control

enum Page {
	HOME,
	TEAMS,
	MATCHES,
	LEADERBOARD,
	SCOUTERS,
	TRANSFER,
	SETTINGS,
}

@export_group("Pages", "page")
@export var page_home: StarlingUIMainHomePage
@export var page_teams: StarlingUIMainTeamsPage
@export var page_scouters: StarlingUIMainScoutersPage


@onready var pages: Dictionary[Page, Control] = {
	Page.HOME: page_home,
	Page.TEAMS: page_teams,
	Page.SCOUTERS: page_scouters,
}


func _ready() -> void:
	_switch_to_page(Page.HOME)


func _hide_all_pages() -> void:
	for page_control: Control in pages.values():
		page_control.visible = false


func _switch_to_page(page: Page) -> void:
	_hide_all_pages()
	pages.get(page).visible = true


func _on_home_going_to_teams() -> void:
	_switch_to_page(Page.TEAMS)


func _on_home_going_to_leaderboard() -> void:
	_switch_to_page(Page.LEADERBOARD)
	(pages[Page.LEADERBOARD] as StarlingUIMainLeaderboardPage).populate_scouter_list()


func _on_home_going_to_scouters() -> void:
	_switch_to_page(Page.SCOUTERS)


func _on_teams_going_back() -> void:
	_switch_to_page(Page.HOME)


func _on_leaderboard_going_back() -> void:
	_switch_to_page(Page.HOME)


func _on_scouters_going_back() -> void:
	_switch_to_page(Page.HOME)
