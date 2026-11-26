class_name StarlingUILaunchFileCreatorAPIKeyEntryPage
extends StarlingUILaunchFileCreatorPage

signal tba_test_status_changed(status: TestStatus)

enum TestStatus {
	INACTIVE,
	TESTING,
	COMPLETED,
	FAILED,
}

@export var failure_label: Label
@export var api_test_communicator: HTTPRequest


func _on_tba_key_text_submitted(new_text: String) -> void:
	tba_test_status_changed.emit(TestStatus.TESTING)
	TheBlueAllianceAPI.auth_key = new_text
	await get_tree().create_timer(1.5).timeout
	if await TheBlueAllianceAPI.test_connection(api_test_communicator):
		tba_test_status_changed.emit(TestStatus.COMPLETED)
	else:
		tba_test_status_changed.emit(TestStatus.FAILED)
		failure_label.visible = true
