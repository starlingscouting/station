class_name StarlingUILaunchFileCreator
extends Control

enum Page {
	DATA_SOURCE,
	CSV_FILE_SELECT,
	API_KEY_ENTRY,
	LOADING_PROGRESS,
	LOADING_INDETERMINATE,
	EVENT_KEY_ENTRY,
	TBA_READY,
}

@export var bg_particles: GPUParticles2D
@export var animator: AnimationPlayer
@export var api_event_team_communicator: HTTPRequest

@export_group("Pages", "page")
@export var page_data_source: StarlingUILaunchFileCreatorDataSourcePage
@export var page_csv_file_select: StarlingUILaunchFileCreatorCSVFileSelectPage
@export var page_api_key_entry: StarlingUILaunchFileCreatorAPIKeyEntryPage
@export var page_loading_progress: StarlingUILaunchFileCreatorLoadingProgressPage
@export var page_loading_indeterminate: StarlingUILaunchFileCreatorLoadingIndeterminatePage
@export var page_event_key_entry: StarlingUILaunchFileCreatorEventKeyEntryPage
@export var page_tba_ready: StarlingUILaunchFileCreatorTBAReadyPage

@onready var pages: Dictionary[Page, Control] = {
	Page.DATA_SOURCE: page_data_source,
	Page.CSV_FILE_SELECT: page_csv_file_select,
	Page.API_KEY_ENTRY: page_api_key_entry,
	Page.LOADING_PROGRESS: page_loading_progress,
	Page.LOADING_INDETERMINATE: page_loading_indeterminate,
	Page.EVENT_KEY_ENTRY: page_event_key_entry,
	Page.TBA_READY: page_tba_ready,
}


func _ready() -> void:
	_on_scene_resize()
	resized.connect(_on_scene_resize)
	_switch_to_page(Page.DATA_SOURCE)
	animator.play("appear_window")


func _on_scene_resize() -> void:
	bg_particles.position = size / 2.0
	(bg_particles.process_material as ParticleProcessMaterial).emission_box_extents.x = size.x / 2.0
	(bg_particles.process_material as ParticleProcessMaterial).emission_box_extents.y = size.y / 2.0


func _hide_all_pages() -> void:
	for page_control: Control in pages.values():
		page_control.visible = false


func _switch_to_page(page: Page) -> void:
	_hide_all_pages()	
	pages.get(page).visible = true


func _on_data_source_selected(source: int) -> void:
	match source:
		1:
			_switch_to_page(Page.CSV_FILE_SELECT)
		2:
			_switch_to_page(Page.API_KEY_ENTRY)


func _on_tba_test_status_changed(status: StarlingUILaunchFileCreatorAPIKeyEntryPage.TestStatus) -> void:
	if status == StarlingUILaunchFileCreatorAPIKeyEntryPage.TestStatus.INACTIVE:
		pass
	elif status == StarlingUILaunchFileCreatorAPIKeyEntryPage.TestStatus.TESTING:
		_switch_to_page(Page.LOADING_INDETERMINATE)
		page_loading_indeterminate.status_label.text = "Connecting to The Blue Alliance..."
	elif status == StarlingUILaunchFileCreatorAPIKeyEntryPage.TestStatus.COMPLETED:
		_switch_to_page(Page.EVENT_KEY_ENTRY)
	elif status == StarlingUILaunchFileCreatorAPIKeyEntryPage.TestStatus.FAILED:
		_switch_to_page(Page.API_KEY_ENTRY)


func _on_event_loading() -> void:
	_switch_to_page(Page.LOADING_INDETERMINATE)
	page_loading_indeterminate.status_label.text = "Loading event..."


func _on_event_loading_failed() -> void:
	_switch_to_page(Page.EVENT_KEY_ENTRY)


func _on_entry_event_selected(event: TBAEvent) -> void:
	TheBlueAllianceAPI.active_event = event
	_switch_to_page(Page.TBA_READY)


func _on_tba_creating_launch_file() -> void:
	_create_tba_launch_file()


func _create_tba_launch_file() -> void:
	_switch_to_page(Page.LOADING_INDETERMINATE)
	page_loading_indeterminate.status_label.text = "Please wait..."
	await get_tree().create_timer(2.5).timeout
	page_loading_indeterminate.status_label.text = "Getting all event teams..."
	var simple_team_url: String = TheBlueAllianceAPI.BASE_URL + "/events/" + TheBlueAllianceAPI.active_event.key + "/teams/simple"
	var simple_teams: Array = await TheBlueAllianceAPI.fetch_array(api_event_team_communicator, simple_team_url)
