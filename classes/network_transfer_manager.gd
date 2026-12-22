class_name StarlingNetworkTransferManager
extends Node

signal scanning
signal handshake_completed(peer_info: Dictionary)
signal transfer_completed(peer_info: Dictionary, received_data: Dictionary)
signal transfer_failed(reason: String)

enum State {
	IDLE,
	LISTENING,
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
var _send_buffer: PackedByteArray = PackedByteArray()
var _recv_buffer: PackedByteArray = PackedByteArray()
var _sent_handshake: bool = false
var _sent_data: bool = false
var _got_data: bool = false
var _got_confirm: bool = false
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
		
		State.HANDSHAKING, State.TRANSFERRING:
			_peer.poll()
			if _peer.get_status() != StreamPeerTCP.STATUS_CONNECTED:
				_fail("peer disconnected unexpectedly.")
				return
			
			_send_pending_packets()
			_flush_send_buffer()
			_read_incoming_packets()
			_check_if_complete()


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
	if _peer == null or _peer.get_status() != StreamPeerTCP.STATUS_CONNECTED:
		return
	
	var avail: int = _peer.get_available_bytes()
	if avail > 0:
		var chunk: Array = _peer.get_data(avail)
		if chunk[0] != OK:
			_handle_disconnect("failed to read incoming bytes: %s" % error_string(chunk[0]))
			return
		_recv_buffer.append_array(chunk[1])
	
	while _peer != null:
		if _expected_size == -1:
			if _recv_buffer.size() < 4:
				return
			_expected_size = _recv_buffer.decode_u32(0)
			_recv_buffer = _recv_buffer.slice(4)
		
		if _recv_buffer.size() < _expected_size:
			return
		
		var packet_bytes: PackedByteArray = _recv_buffer.slice(0, _expected_size)
		_recv_buffer = _recv_buffer.slice(_expected_size)
		_expected_size = -1
		
		var msg: Variant = bytes_to_var(packet_bytes)
		if msg is Dictionary:
			_handle_message(msg)
			if _peer == null:
				return


func _handle_message(msg: Dictionary) -> void:
	match msg.get("type", ""):
		"hello":
			_peer_info = msg
			_state = State.TRANSFERRING
			handshake_completed.emit(_peer_info.duplicate(true))
			_send_pending_packets()
		"data":
			_received_data = msg.get("dict", {})
			_got_data = true
			_send_dict({ "type": "confirm" })
			_check_if_complete()
		"confirm":
			_got_confirm = true
			_check_if_complete()


func _check_if_complete() -> void:
	if _got_data and _got_confirm and _send_buffer.is_empty():
		_finalize_exchange()


func _finalize_exchange() -> void:
	_state = State.DONE
	var final_info: Dictionary = _peer_info.duplicate(true)
	var final_data: Dictionary = _received_data.duplicate(true)
	_close_connections()
	transfer_completed.emit(final_info, final_data)


func _handle_disconnect(reason: String) -> void:
	if _peer != null:
		_peer.disconnect_from_host()
		_peer = null
	
	transfer_failed.emit(reason)
	
	reset(true)
	_state = State.LISTENING
	


func _send_dict(data: Dictionary) -> void:
	var payload: PackedByteArray = var_to_bytes(data)
	var header: PackedByteArray = PackedByteArray()
	header.resize(4)
	header.encode_u32(0, payload.size())
	_send_buffer.append_array(header)
	_send_buffer.append_array(payload)


func _get_local_identity() -> String:
	return StarlingSessionConfig.station_name


func _flush_send_buffer() -> void:
	while not _send_buffer.is_empty():
		var result: Array = _peer.put_partial_data(_send_buffer)
		var err: int = result[0]
		var sent: int = result[1]
		
		if err != OK:
			_handle_disconnect("send failed: %s" % error_string)
			return
		
		if sent == 0:
			return
		if sent >= _send_buffer.size():
			_send_buffer.clear()
		else:
			_send_buffer = _send_buffer.slice(sent)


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


func reset(vars_only: bool = false) -> void:
	if not vars_only:
		_close_connections()
		_state = State.IDLE
	_peer_info.clear()
	_received_data.clear()
	_send_buffer.clear()
	_recv_buffer.clear()
	_sent_handshake = false
	_sent_data = false
	_got_data = false
	_got_confirm = false
	_expected_size = -1
