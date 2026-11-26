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


## Returns required headers.
func _get_default_headers() -> PackedStringArray:
	return [
		"X-TBA-Auth-Key: " + auth_key,
		"accept: application/json",
	]
