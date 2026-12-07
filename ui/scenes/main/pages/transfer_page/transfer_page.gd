class_name StarlingUIMainTransferPage
extends PanelContainer

signal going_back()

enum Page {
	TRANSFER_METHOD,
	TRANSFER_DIRECTION,
	WIFI_TRANSFER,
	QR_TRANSFER_TO_SATELLITE,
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
@export var page_qr_transfer_to_satellite: StarlingUIMainTransferQRTransferToSatellitePage

var transfer_method: TransferMethod

@onready var pages: Dictionary[Page, Control] = {
	Page.TRANSFER_METHOD: page_transfer_method,
	Page.TRANSFER_DIRECTION: page_transfer_direction,
	Page.WIFI_TRANSFER: page_wifi_transfer,
	Page.QR_TRANSFER_TO_SATELLITE: page_qr_transfer_to_satellite,
}


func start_transfer() -> void:
	_switch_to_page(Page.TRANSFER_METHOD)


func _hide_all_pages() -> void:
	for page: Control in pages.values():
		page.visible = false


func _switch_to_page(page: Page) -> void:
	_hide_all_pages()
	pages[page].visible = true


func _on_transfer_method_selected(method: StarlingUIMainTransferPage.TransferMethod) -> void:
	transfer_method = method
	match transfer_method:
		TransferMethod.QR_CODE:
			_switch_to_page(Page.TRANSFER_DIRECTION)
		TransferMethod.BLUETOOTH:
			pass
		TransferMethod.WIFI:
			_switch_to_page(Page.WIFI_TRANSFER)
		TransferMethod.FILE:
			_switch_to_page(Page.TRANSFER_METHOD)


func _on_transfer_direction_selected(direction: int) -> void:
	match direction:
		1:
			match transfer_method:
				TransferMethod.QR_CODE:
					pass
				TransferMethod.FILE:
					pass
		2:
			match transfer_method:
				TransferMethod.QR_CODE:
					_switch_to_page(Page.QR_TRANSFER_TO_SATELLITE)
					page_qr_transfer_to_satellite.begin_transfer()
				TransferMethod.FILE:
					pass


func _on_back_pressed() -> void:
	# TODO: ensure transfer is stopped before going back
	going_back.emit()
