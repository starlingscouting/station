class_name StarlingUIScouterTeamNotesBoard
extends PanelContainer

enum Page {
	TEAM_SELECTOR,
	NOTE_EDITOR,
}

@export var team_selector_list: VBoxContainer
@export var team_selector_card: PackedScene

@export_group("Pages", "page")
@export var page_team_selector: Control
@export var page_note_editor: StarlingUIScouterTeamNotesBoardEditor

@onready var pages: Dictionary[Page, Control] = {
	Page.TEAM_SELECTOR: page_team_selector,
	Page.NOTE_EDITOR: page_note_editor,
}

var scouter: StarlingScouter


func _ready() -> void:
	_switch_to_page(Page.TEAM_SELECTOR)


func populate_list(new_scouter: StarlingScouter) -> void:
	scouter = new_scouter

	for child: Node in team_selector_list.get_children():
		child.queue_free()
	
	for team: StarlingTeam in StarlingSessionStorage.teams.values():
		for note: StarlingTeamNote in team.notes.values():
			if note.author == new_scouter.uuid:
				var card_instance: StarlingUITeamSelectorCard = team_selector_card.instantiate()
				card_instance.set_data(team)
				card_instance.pressed.connect(_on_note_pressed.bind(note))
				team_selector_list.add_child(card_instance)


func _on_note_pressed(note: StarlingTeamNote) -> void:
	page_note_editor.set_data(note)
	_switch_to_page(Page.NOTE_EDITOR)


func _hide_all_pages() -> void:
	for page_control: Control in pages.values():
		page_control.visible = false


func _switch_to_page(page: Page) -> void:
	_hide_all_pages()
	pages.get(page).visible = true


func _on_note_editor_going_back() -> void:
	_switch_to_page(Page.TEAM_SELECTOR)
	populate_list(scouter)
