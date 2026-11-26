class_name StarlingUILaunchFileCreatorEventKeyEntryPage
extends StarlingUILaunchFileCreatorPage

signal event_selected(event: Variant) # TODO: make event class

@export var failure_label: Label
@export var api_event_communicator: HTTPRequest
