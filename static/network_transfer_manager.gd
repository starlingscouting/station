extends Node

@export var listen_port: int = 7673
@export var remote_ip: String = ""
@export var remote_port: int = 7674

var udp: PacketPeerUDP = PacketPeerUDP.new()

signal dictionary_received(dict: Dictionary, sender_ip: String)


func _ready():
	var err: Error = udp.bind(listen_port)
	if err != OK:
		push_error("failed to bind UDP socket to port %d: %s" % [listen_port, err])


func _process(delta: float) -> void:
	while udp.get_available_packet_count() > 0:
		var packet: PackedByteArray = udp.get_packet()
		var sender_ip: String = udp.get_packet_ip()
		var decoded: Dictionary = bytes_to_var(packet)

		if typeof(decoded) == TYPE_DICTIONARY:
			emit_signal("dictionary_received", decoded, sender_ip)


func send_dictionary(dict: Dictionary) -> void:
	var packet: PackedByteArray = var_to_bytes(dict)
	udp.set_dest_address(remote_ip, remote_port)
	udp.put_packet(packet)


func reply_to(sender_ip: String, data: Dictionary) -> void:
	var packet: PackedByteArray = var_to_bytes(data)
	udp.set_dest_address(sender_ip, remote_port)
	udp.put_packet(packet)