class_name StarlingUIMainTransferQRTransferFromSatellitePage
extends Control

signal transfer_data_received(data: Dictionary)

@export_group("Components")
@export var camera_preview_rect: TextureRect
@export var progress_label: Label
@export var progress_bar: ProgressBar
@export var status_label: Label

@export_group("Scanner Settings")
@export var scan_interval: float = 0.05

var expected_k: int = 0
var original_size: int = 0
var chunk_size: int = 720
var cdf: PackedFloat32Array = []

var solved_chunks: Array[PackedInt64Array] = []
var solved_mask: PackedByteArray = PackedByteArray()
var solved_count: int = 0
var seen_seeds: Dictionary = {}
var pending_droplets: Array[Dictionary] = []
var is_complete: bool = false

var _camera_ext: CameraServerExtension
var _feed: CameraFeed
var _camera_tex: CameraTexture
var _decoder: ZXingScanner
var _scan_timer: Timer


func init_transfer() -> void:
	_decoder = ZXingScanner.new()
	_scan_timer = Timer.new()
	_scan_timer.wait_time = scan_interval
	_scan_timer.one_shot = false
	_scan_timer.timeout.connect(_on_scan_tick)
	add_child(_scan_timer)

	CameraServer.monitoring_feeds = true
	_camera_ext = CameraServerExtension.new()

	if _camera_ext.permission_granted():
		_init_camera()
	else:
		_camera_ext.permission_result.connect(func(granted: bool) -> void:
			if granted:
				_init_camera.call_deferred()
		)
		_camera_ext.request_permission()
	
	reset_decoder()


func _init_camera() -> void:
	if CameraServer.get_feed_count() == 0:
		if not CameraServer.camera_feeds_updated.is_connected(_on_feeds_updated):
			CameraServer.camera_feeds_updated.connect(_on_feeds_updated, CONNECT_ONE_SHOT)
		return
	_start_feed()


func _on_feeds_updated() -> void:
	if CameraServer.get_feed_count() > 0:
		_start_feed()


func _start_feed() -> void:
	_feed = CameraServer.get_feed(0)
	for f: CameraFeed in CameraServer.feeds():
		if f.get_position() == CameraFeed.FEED_BACK:
			_feed = f
			break
	
	var formats: Array = _feed.formats
	if not formats.is_empty():
		var chosen_index: int = 0
		for i: int in range(formats.size()):
			if formats[i].get("width", 0) >= 640:
				chosen_index = i
				break
		_feed.set_format(chosen_index, {})
	
	_feed.feed_is_active = true
	_camera_tex = CameraTexture.new()
	_camera_tex.camera_feed_id = _feed.get_id()

	camera_preview_rect.texture = _camera_tex

	_scan_timer.start()


func _on_scan_tick() -> void:
	if is_complete or _camera_tex == null:
		return
	
	var img: Image = _camera_tex.get_image()
	if img == null or img.is_empty():
		return
	
	var packet: PackedByteArray = _decoder.scan_image(img)
	if not packet.is_empty():
		if process_scanned_packet(packet):
			_scan_timer.stop()
			_feed.feed_is_active = false


func reset_decoder() -> void:
	expected_k = 0
	original_size = 0
	cdf.clear()
	solved_chunks.clear()
	solved_mask.clear()
	solved_count = 0
	seen_seeds.clear()
	pending_droplets.clear()
	is_complete = false
	_update_ui()


func process_scanned_packet(packet: PackedByteArray) -> bool:
	if is_complete or packet.size() <= 10:
		return is_complete
	
	var seed_val: int = packet.decode_u32(0)
	var k: int = packet.decode_u16(4)
	var orig_size: int = packet.decode_u16(6)

	if k <= 0 or orig_size <= 0:
		return false
	
	if seen_seeds.has(seed_val):
		return is_complete
	
	seen_seeds[seed_val] = true
	
	if expected_k == 0:
		expected_k = k
		original_size = orig_size
		chunk_size = packet.size() - 10
		assert(chunk_size % 8 == 0, "incoming chunk_size must be a multiple of 8")

		solved_chunks.resize(expected_k)
		solved_mask.resize(expected_k)
		solved_mask.fill(0)
		_build_cdf(expected_k)
	elif k != expected_k or orig_size != original_size:
		reset_decoder()
		return process_scanned_packet(packet)
	
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_val

	var degree: int = sample_degree(rng.randf())
	var indices: Array = range(k)
	for i: int in range(degree):
		var swap_idx: int = rng.randi_range(i, k - 1)
		var tmp: int = indices[i]
		indices[i] = indices[swap_idx]
		indices[swap_idx] = tmp
	
	var payload_bytes: PackedByteArray = packet.slice(10)
	var payload_words: PackedInt64Array = payload_bytes.to_int64_array()

	var unknown_indices: Array[int] = []
	for i: int in range(degree):
		var chunk_idx: int = indices[i]
		if solved_mask[chunk_idx] == 1:
			_xor_into(payload_words, solved_chunks[chunk_idx])
		else:
			unknown_indices.append(chunk_idx)
	
	if not unknown_indices.is_empty():
		pending_droplets.append({
			"indices": unknown_indices,
			"payload": payload_words
		})
		_peel()
	
	_update_ui()

	if solved_count == expected_k and not is_complete:
		is_complete = true
		_finalize_transfer()

	return is_complete


func _peel() -> void:
	var progress_made: bool = true
	while progress_made:
		progress_made = false
		var i: int = pending_droplets.size() - 1
		while i >= 0:
			var droplet: Dictionary = pending_droplets[i]
			var indices: Array[int] = droplet["indices"]
			var payload: PackedInt64Array = droplet["payload"]
			
			var remaining: Array[int] = []
			for idx: int in indices:
				if solved_mask[idx] == 1:
					_xor_into(payload, solved_chunks[idx])
				else:
					remaining.append(idx)

			if remaining.is_empty():
				pending_droplets.remove_at(i)
			elif remaining.size() == 1:
				var solved_idx: int = remaining[0]
				solved_chunks[solved_idx] = payload
				solved_mask[solved_idx] = 1
				solved_count += 1
				pending_droplets.remove_at(i)
				progress_made = true
			else:
				droplet["indices"] = remaining
			
			i -= 1


func _xor_into(target: PackedInt64Array, source: PackedInt64Array) -> void:
	for w: int in range(target.size()):
		target[w] ^= source[w]


func _finalize_transfer() -> void:
	var full_bytes: PackedByteArray = PackedByteArray()
	for i: int in range(expected_k):
		full_bytes.append_array(solved_chunks[i].to_byte_array())
	
	full_bytes.resize(original_size)

	var decoded_variant: Variant = bytes_to_var(full_bytes)
	if typeof(decoded_variant) == TYPE_DICTIONARY:
		var decoded_dict: Dictionary = decoded_variant
		transfer_data_received.emit(decoded_dict)
		status_label.text = "Transfer complete."
	else:
		push_error("failed to deserialize fountain payload.")


func _update_ui() -> void:
	progress_bar.min_value = 0
	progress_bar.max_value = maxi(1, expected_k)
	progress_bar.value = solved_count

	if expected_k == 0:
		progress_label.text = "Waiting for first packet..."
	else:
		progress_label.text = "Loaded %d of %d chunks (%d unique)" % [
			solved_count, expected_k, seen_seeds.size()
		]


func _build_cdf(k: int, c: float = 0.1, delta: float = 0.05) -> void:
	var rho: PackedFloat32Array = PackedFloat32Array()
	rho.resize(k + 1)
	rho[1] = 1.0 / k
	for d: int in range(2, k + 1):
		rho[d] = 1.0 / (d * (d - 1))
	
	var r: float = c * log(k / delta) * sqrt(k)
	var spike: int = maxi(1, int(round(k / r)))
	var tau: PackedFloat32Array = PackedFloat32Array()
	tau.resize(k + 1)
	for d: int in range(1, k + 1):
		if d < spike:
			tau[d] = r / (d * k)
		elif d == spike:
			tau[d] = (r * log(r / delta)) / k
	
	var z: float = 0.0
	for d: int in range(1, k + 1):
		z += rho[d] + tau[d]
	
	cdf.resize(k + 1)
	var cumulative: float = 0.0
	for d: int in range(1, k + 1):
		cumulative += (rho[d] + tau[d]) / z
		cdf[d] = cumulative


func sample_degree(u: float) -> int:
	for d: int in range(1, cdf.size()):
		if u <= cdf[d]:
			return d
	
	return cdf.size() - 1