extends Node

const BASE_URL = "https://www.thebluealliance.com/api/v3"
var auth_key: String

var active_event: TBAEvent


## Tests connection by sending a GET request to /status. Returns test result.
func test_connection(communicator: HTTPRequest) -> bool:
	var url: String = BASE_URL + "/teams/0/simple"
	var error: Error = communicator.request(url, _get_default_headers())
	if error != OK:
		print("Error: could not request status")
		return false
	
	var response: Array = await communicator.request_completed
	var result: int = response[0]
	var response_code: int = response[1]
	
	if result == HTTPRequest.RESULT_SUCCESS and response_code == 200:
		return true
	else:
		return false


func fetch_data(communicator: HTTPRequest, url: String) -> PackedByteArray:
	var error: Error = communicator.request(url, _get_default_headers())
	if error != OK:
		return PackedByteArray()
	
	var response: Array = await communicator.request_completed
	var result: int = response[0]
	var response_code: int = response[1]
	var body: PackedByteArray = response[3]
	
	if result == HTTPRequest.RESULT_SUCCESS and response_code == 200:
		return body
	
	push_error("failed to request data. response code: ", response_code)
	return PackedByteArray()


## GETs an array from the TBA API.
func fetch_array(communicator: HTTPRequest, url: String) -> Array:
	var data: PackedByteArray = await fetch_data(communicator, url)
	var json: JSON = JSON.new()
	if json.parse(data.get_string_from_utf8()) == OK:
		if json.get_data() is Array:
			return json.get_data()
		else:
			push_error("GET request to ", url, " did not return an array.")
			return []
	else:
		push_error("failed to parse data.")
		return []


## GETs a dictionary from the TBA API.
func fetch_dictionary(communicator: HTTPRequest, url: String) -> Dictionary:
	var data: PackedByteArray = await fetch_data(communicator, url)
	var json: JSON = JSON.new()
	if json.parse(data.get_string_from_utf8()) == OK:
		if json.get_data() is Dictionary:
			return json.get_data()
		else:
			push_error("GET request to ", url, " did not return an dictionary.")
			return {}
	else:
		push_error("failed to parse data.")
		return {}


## Returns required headers.
func _get_default_headers() -> PackedStringArray:
	return [
		"X-TBA-Auth-Key: " + auth_key,
		"accept: application/json",
	]
