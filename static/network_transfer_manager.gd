extends Node

signal wifi_mode_changed(is_active: bool)
signal exchange_completed(satellite_ip: String, received_dict: Dictionary, sent_dict: Dictionary)
signal network_error(message: String)

const DISCOVERY_PORT: int = 7673
const BEACON_MAGIC: String = "StarlingStationBeacon"
const BEACON_INTERVAL: float = 0.5
const CLIENT_TIMEOUT_MSEC: int = 10000

var station_id: String = OS.get_unique_id()
var station_name: String = ""

var exchange_handler: Callable = func(_incoming: Dictionary) -> Dictionary: return {}

var tcp_server: TCPServer = TCPServer.new()
var udp_broadcaster: PacketPeerUDP = PacketPeerUDP.new()
var clients: Array[Dictionary] = []
var beacon_timer: float = 0.5
var is_online: bool = false


func _ready() -> void:
	station_name = "Station " + station_id.substr(0, 6)
	set_process(false)


func start_wifi_mode() -> Error:
	if is_online:
		return OK
	
	var err: Error = tcp_server.listen(0)
	if err != OK:
		network_error.emit("failed to bind to tcp port: %d" % err)
		return err
	
	udp_broadcaster.set_broadcast_enabled(true)
	udp_broadcaster.set_dest_address("255.255.255.255", DISCOVERY_PORT)

	is_online = true
	beacon_timer = 0.0
	set_process(true)
	wifi_mode_changed.emit(true)
	return OK


func stop_wifi_mode() -> void:
	if not is_online:
		return
	is_online = false
	set_process(false)

	for entry: Dictionary in clients:
		(entry["peer"] as StreamPeerTCP).disconnect_from_host()
	
	clients.clear()

	tcp_server.stop()
	udp_broadcaster.close()
	wifi_mode_changed.emit(false)


func _process(delta: float) -> void:
	beacon_timer -= delta
	if beacon_timer <= 0.0:
		beacon_timer = BEACON_INTERVAL
		var beacon: Dictionary = {
			"magic": BEACON_MAGIC,
			"station_id": station_id,
			"station_name": station_name,
			"tcp_port": tcp_server.get_local_port(),
		}
		udp_broadcaster.put_var(beacon, false)
	
	while tcp_server.is_connection_available():
		var peer: StreamPeerTCP = tcp_server.take_connection()
		if peer != null:
			clients.append({
				"peer": peer,
				"reader": StarlingNetworkPacketFramer.DictReader.new(),
				"deadline": Time.get_ticks_msec() + CLIENT_TIMEOUT_MSEC,
				"replied": false,
			})
	
	var now: int = Time.get_ticks_msec()
	for i: int in range(clients.size() - 1, -1, -1):
		var entry: Dictionary = clients[i]
		var peer: StreamPeerTCP = entry["peer"]
		peer.poll()
		var status: int = peer.get_status()

		if status == StreamPeerTCP.STATUS_NONE or status == StreamPeerTCP.STATUS_ERROR or now > entry["deadline"]:
			peer.disconnect_from_host()
			clients.remove_at(i)
			continue
		
		if status == StreamPeerTCP.STATUS_CONNECTED and not entry["replied"]:
			var reader: StarlingNetworkPacketFramer = entry["reader"]
			var incoming: Variant = reader.poll_dict(peer)
			if incoming is Dictionary:
				var outgoing: Dictionary = {}
				if exchange_handler.is_valid():
					outgoing = exchange_handler.call(incoming)

				StarlingNetworkPacketFramer.send_dict(peer, outgoing)
				entry["replied"] = true
				exchange_completed.emit(peer.get_connected_host(), incoming, outgoing)


func _exit_tree() -> void:
	stop_wifi_mode()
