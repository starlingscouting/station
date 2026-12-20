class_name StarlingUIMainTransferWifiTransferPage
extends Control

signal wifi_data_received(incoming: Dictionary)
signal wifi_error(message: String)

enum Page {
	INITIALIZING,
	WAITING_FOR_CONNECTION,
	TRANSFERRING,
}

@export var network_transfer_manager: StarlingNetworkTransferManager
@export var station_name_label: Label
@export var transfer_target_label: Label

@export_group("Pages", "page")
@export var page_initializing: Control
@export var page_waiting_for_connection: Control
@export var page_transferring: Control

@onready var pages: Dictionary[Page, Control] = {
	Page.INITIALIZING: page_initializing,
	Page.WAITING_FOR_CONNECTION: page_waiting_for_connection,
	Page.TRANSFERRING: page_transferring,
}


func start_transfer() -> void:
	_switch_to_page(Page.INITIALIZING)
	network_transfer_manager.start_station()


func stop_transfer() -> void:
	network_transfer_manager.reset()


func _on_scanning() -> void:
	station_name_label.text = StarlingSessionConfig.station_name
	_switch_to_page(Page.WAITING_FOR_CONNECTION)


func _on_handshake_completed(peer_info: Dictionary) -> void:
	var peer_name: String = peer_info["name"]
	if peer_name.is_empty():
		peer_name = "Unknown"
	
	transfer_target_label.text = "Transferring to " + peer_name + "..."
	_switch_to_page(Page.TRANSFERRING)


func _on_transfer_completed(_peer_info: Dictionary, received_data: Dictionary) -> void:
	wifi_data_received.emit(received_data)


func _on_transfer_failed(reason: String) -> void:
	wifi_error.emit(reason)


func _hide_all_pages() -> void:
	for page: Control in pages.values():
		page.visible = false


func _switch_to_page(page: Page) -> void:
	_hide_all_pages()
	pages[page].visible = true
