class_name StarlingNetworkTransferManager
extends Node

signal scanning
signal handshake_completed(peer_info: Dictionary)
signal transfer_completed(peer_info: Dictionary, received_data: Dictionary)
signal transfer_failed(reason: String)

enum State {
	IDLE,
	LISTENING,
	CONNECTING,
	HANDSHAKING,
	TRANSFERRING,
	DONE,
}

const TCP_PORT: int = 7673
const UDP_PORT: int = 7674
const BROADCAST_MAGIC: String = "STARLING_STATION_BEACON"
const BROADCAST_INTERVAL: float = 1.0

var _state: State = State.IDLE

var _server: TCPServer = null
var _peer: StreamPeerTCP = null
var _udp: PacketPeerUDP = null
var _broadcast_timer: float = 0.0

var _peer_info: Dictionary = {}
var _received_data: Dictionary = {}
var _sent_handshake: bool = false
var _sent_data: bool = false
var _expected_size: int = -1


func start_station() -> void:
	reset()
	
	_server = TCPServer.new()
	var err: Error = _server.listen(TCP_PORT)
	if err != OK:
		_fail("failed to listen on TCP port %d: %s" % [TCP_PORT, error_string(err)])
		return
	
	_udp = PacketPeerUDP.new()
	_udp.set_broadcast_enabled(true)
	_udp.set_dest_address("255.255.255.255", UDP_PORT)
	_broadcast_timer = 0.0
	
	_state = State.LISTENING
	scanning.emit()


func _process(delta: float) -> void:
	match _state:
		State.LISTENING:
			_broadcast_beacon(delta)
			if _server.is_connection_available():
				_peer = _server.take_connection()
				_peer.set_no_delay(true)
				_stop_discovery()
				_server.stop()
				_state = State.HANDSHAKING
		
		State.CONNECTING:
			_peer.poll()
			var status: StreamPeerTCP.Status = _peer.get_status()
			if status == StreamPeerTCP.STATUS_CONNECTED:
				_peer.set_no_delay(true)
				_state = State.HANDSHAKING
			elif status == StreamPeerTCP.STATUS_ERROR or status == StreamPeerTCP.STATUS_NONE:
				_fail("TCP connection failed.")
		
		State.HANDSHAKING, State.TRANSFERRING:
			_peer.poll()
			if _peer.get_status() != StreamPeerTCP.STATUS_CONNECTED:
				_fail("peer disconnected unexpectedly.")
				return
			
			_send_pending_packets()
			_read_incoming_packets()


func _broadcast_beacon(delta: float) -> void:
	_broadcast_timer -= delta
	if _broadcast_timer > 0.0:
		return
	_broadcast_timer = BROADCAST_INTERVAL
	
	var beacon: Dictionary = {
		"magic": BROADCAST_MAGIC,
		"port": TCP_PORT,
		"name": StarlingSessionConfig.station_name,
	}
	
	_udp.put_packet(var_to_bytes(beacon))


func _send_pending_packets() -> void:
	if _state == State.HANDSHAKING and not _sent_handshake:
		var handshake: Dictionary = {
			"type": "hello",
			"name": _get_local_identity(),
		}
		_send_dict(handshake)
		_sent_handshake = true
	
	if _state == State.TRANSFERRING and not _sent_data:
		var payload: Dictionary = {
			"type": "data",
			"dict": StarlingSessionStorage.to_transfer_dict(),
		}
		_send_dict(payload)
		_sent_data = true


func _read_incoming_packets() -> void:
	while true:
		if _expected_size == -1:
			if _peer.get_available_bytes() < 4:
				return
			_expected_size = _peer.get_u32()
		
		if _peer.get_available_bytes() < _expected_size:
			return
		
		var res: Array = _peer.get_data(_expected_size)
		_expected_size = -1
		if res[0] != OK:
			_fail("failed to read packet bytes.")
			return
		
		var msg: Variant = bytes_to_var(res[1])
		if msg is Dictionary:
			_handle_message(msg)
		else:
			push_warning("received unexpected data.")


func _handle_message(msg: Dictionary) -> void:
	match msg.get("type", ""):
		"hello":
			_peer_info = msg
			_state = State.TRANSFERRING
			handshake_completed.emit(_peer_info.duplicate(true))
			_send_pending_packets()
		"data":
			_received_data = msg.get("dict", {})
			_finalize_exchange()


func _finalize_exchange() -> void:
	_state = State.DONE
	var final_info: Dictionary = _peer_info.duplicate(true)
	var final_data: Dictionary = _received_data.duplicate(true)
	_close_connections()
	transfer_completed.emit(final_info, final_data)


func _send_dict(data: Dictionary) -> void:
	var bytes: PackedByteArray = var_to_bytes(data)
	_peer.put_u32(bytes.size())
	_peer.put_data(bytes)


func _get_local_identity() -> String:
	return StarlingSessionConfig.station_name


func _fail(reason: String) -> void:
	_close_connections()
	transfer_failed.emit(reason)


func _stop_discovery() -> void:
	if _udp != null:
		_udp.close()
		_udp = null


func _close_connections() -> void:
	_stop_discovery()
	if _peer != null:
		_peer.disconnect_from_host()
		_peer = null
	if _server != null:
		_server.stop()
		_server = null


func reset() -> void:
	_close_connections()
	_state = State.IDLE
	_peer_info.clear()
	_received_data.clear()
	_sent_handshake = false
	_sent_data = false
	_expected_size = -1
