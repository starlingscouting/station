class_name TBAEvent
extends RefCounted

var key: String
var event_name: String
var event_code: String
var event_type: int = 0
var city: String
var state_prov: String
var country: String
var start_date: String
var end_date: String
var year: int = 0


static func from_dict(simple_data: Dictionary) -> TBAEvent:
	var event: TBAEvent = TBAEvent.new()
	
	event.key = simple_data.get("key")
	event.event_name = simple_data.get("name", "")
	event.event_code = simple_data.get("event_code", "")
	event.event_type = simple_data.get("event_type", 0)
	event.city = simple_data.get("city", "")
	event.state_prov = simple_data.get("state_prov", "")
	event.country = simple_data.get("country", "")
	event.start_date = simple_data.get("start_date", "")
	event.end_date = simple_data.get("end_date", "")
	event.year = simple_data.get("year", 0)
	
	return event


static func fetch_event(communicator: HTTPRequest, event_key: String) -> TBAEvent:
	var url: String = TheBlueAllianceAPI.BASE_URL + "/event/" + event_key
	var data: Dictionary = await TheBlueAllianceAPI.fetch_dictionary(communicator, url)
	
	if not data.is_empty():
		var event_obj: TBAEvent = from_dict(data)
		return event_obj
	
	push_error("failed to fetch event " + event_key)
	return TBAEvent.new()
