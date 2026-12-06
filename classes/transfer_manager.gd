class_name StarlingTransferManager

const STORAGE_VERSION: int = 1


static func to_save_file() -> Error:
	var session_storage: Dictionary = StarlingSessionStorage.to_transfer_dict()
	if session_storage.is_empty():
		printerr("could not create save file content.")
		return Error.ERR_INVALID_DATA


	var file: FileAccess = FileAccess.open("user://starling_temporary_storage.json", FileAccess.WRITE)
	if file == null:
		printerr("failed to open file for saving: ", FileAccess.get_open_error())
		return Error.ERR_FILE_CANT_OPEN
	
	var storage_string: String = JSON.stringify(session_storage, "\t")
	file.store_string(storage_string)

	return OK