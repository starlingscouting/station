class_name StarlingUILaunchFileCreatorEventKeyEntryPage
extends StarlingUILaunchFileCreatorPage

signal event_loading()
signal event_loading_failed()
signal event_selected(event: Variant) # TODO: make event class

@export var failure_label: Label
@export var api_event_communicator: HTTPRequest


func _on_event_key_text_submitted(new_text: String) -> void:
	event_loading.emit()
