class_name StarlingUILaunchFileCreatorCSVFileSelectPage
extends StarlingUILaunchFileCreatorPage


func _on_team_csv_file_selected(path: String) -> void:
	if not path.ends_with(".csv"):
		OS.alert("Selected file is not a CSV file.", "Starling Station")
		return


func _on_match_csv_file_selected(path: String) -> void:
	if not path.ends_with(".csv"):
		OS.alert("Selected file is not a CSV file.", "Starling Station")
		return
