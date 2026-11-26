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


func _on_tba_key_text_submitted(new_text: String) -> void:
	tba_test_status_changed.emit(TestStatus.TESTING)
	await get_tree().create_timer(5.0).timeout
	if false:
		tba_test_status_changed.emit(TestStatus.COMPLETED)
	else:
		tba_test_status_changed.emit(TestStatus.FAILED)
		failure_label.visible = true
