class_name StarlingRebuiltScoutingDataViewer
extends Window


func set_data(scouting_record: StarlingScoutingRecord) -> void:
	if not scouting_record.scouting_data is StarlingScoutingData:
		push_error("REBUILT data viewer was called on record that does not contain REBUILT data.")
		hide()
		return