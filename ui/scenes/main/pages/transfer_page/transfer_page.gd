class_name StarlingUIMainTransferPage
extends Control

enum Page {
	TRANSFER_METHOD,
	TRANSFER_DIRECTION,
	WIFI_TRANSFER,
}

enum TransferMethod {
	QR_CODE,
	BLUETOOTH,
	WIFI,
	FILE,
}

@export_group("Pages", "page")
@export var page_transfer_method: Control
@export var page_transfer_direction: Control
@export var page_wifi_transfer: Control

var transfer_method: TransferMethod

@onready var pages: Dictionary[Page, Control] = {
	Page.TRANSFER_METHOD: page_transfer_method,
	Page.TRANSFER_DIRECTION: page_transfer_direction,
	Page.WIFI_TRANSFER: page_wifi_transfer,
}


func _ready() -> void:
	# _switch_to_page(Page.TRANSFER_METHOD)
	pass


func _hide_all_pages() -> void:
	for page: Control in pages.values():
		page.visible = false


func _switch_to_page(page: Page) -> void:
	_hide_all_pages()
	pages[page].visible = true
