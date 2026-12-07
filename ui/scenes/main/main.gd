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
@export var page_matches: StarlingUIMainMatchesPage
@export var page_leaderboard: StarlingUIMainLeaderboardPage
@export var page_scouters: StarlingUIMainScoutersPage
@export var page_transfer: StarlingUIMainTransferPage


@onready var pages: Dictionary[Page, Control] = {
	Page.HOME: page_home,
	Page.TEAMS: page_teams,
	Page.MATCHES: page_matches,
	Page.LEADERBOARD: page_leaderboard,
	Page.SCOUTERS: page_scouters,
	Page.TRANSFER: page_transfer,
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
	(pages[Page.TEAMS] as StarlingUIMainTeamsPage).populate_teams_list()


func _on_home_going_to_matches() -> void:
	_switch_to_page(Page.MATCHES)
	(pages[Page.MATCHES] as StarlingUIMainMatchesPage).populate_matches_list()


func _on_home_going_to_leaderboard() -> void:
	_switch_to_page(Page.LEADERBOARD)
	(pages[Page.LEADERBOARD] as StarlingUIMainLeaderboardPage).populate_scouter_list()


func _on_home_going_to_scouters() -> void:
	_switch_to_page(Page.SCOUTERS)
	(pages[Page.SCOUTERS] as StarlingUIMainScoutersPage).populate_scouter_list()


func _on_home_going_to_transfer() -> void:
	_switch_to_page(Page.TRANSFER)
	page_transfer.start_transfer()


func _on_teams_going_back() -> void:
	_switch_to_page(Page.HOME)


func _on_matches_going_back() -> void:
	_switch_to_page(Page.HOME)


func _on_leaderboard_going_back() -> void:
	_switch_to_page(Page.HOME)


func _on_scouters_going_back() -> void:
	_switch_to_page(Page.HOME)


func _on_transfer_going_back() -> void:
	_switch_to_page(Page.HOME)
