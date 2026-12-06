class_name StarlingTransferManager


static func from_save_file() -> Error:
	return from_file("user://starling_temporary_storage.strl")


static func to_save_file() -> Error:
	return to_file("user://starling_temporary_storage.strl")


static func from_file(path: String) -> Error:
	if not FileAccess.file_exists(path):
		printerr("file does not exist.")
		return Error.ERR_FILE_NOT_FOUND
	
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		printerr("failed to open file for loading: ", FileAccess.get_open_error())
		return Error.ERR_FILE_CANT_OPEN
	
	var session_storage: Dictionary = file.get_var()

	StarlingSessionStorage.from_transfer_dict(session_storage)

	return OK


static func to_file(path: String) -> Error:
	var session_storage: Dictionary = StarlingSessionStorage.to_transfer_dict()
	if session_storage.is_empty():
		printerr("could not create save file content.")
		return Error.ERR_INVALID_DATA


	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		printerr("failed to open file for saving: ", FileAccess.get_open_error())
		return Error.ERR_FILE_CANT_OPEN
	
	file.store_var(session_storage)

	return OK