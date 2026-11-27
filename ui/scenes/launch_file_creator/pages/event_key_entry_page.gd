class_name StarlingUILaunchFileCreatorEventKeyEntryPage
extends StarlingUILaunchFileCreatorPage

signal event_loading()
signal event_loading_failed()
signal event_selected(event: TBAEvent)

@export var failure_label: Label
@export var api_event_communicator: HTTPRequest


func _on_event_key_text_submitted(new_text: String) -> void:
	event_loading.emit()
	await get_tree().create_timer(1.5).timeout
	var event: TBAEvent = await TBAEvent.fetch_event(api_event_communicator, new_text)
	
	if not event or not event.key:
		push_error("failed to fetch event", new_text)
		event_loading_failed.emit()
		failure_label.visible = true
		return
	
	event_selected.emit(event)
