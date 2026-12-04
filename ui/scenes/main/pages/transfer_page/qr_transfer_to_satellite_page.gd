class_name StarlingUIMainTransferQRTransferToSatellitePage
extends Control

@export_group("Components")
@export var qr_code_rect: QRCodeRect
@export var progress_label: Label
@export var progress_bar: ProgressBar

var chunks: Array[PackedByteArray] = []
var chunk_size: int = 720
var original_size: int = 0
var cdf: PackedFloat32Array = []


func begin_transfer() -> void:
	var source_dict: Dictionary = StarlingSessionStorage.to_transfer_dict()
	if source_dict.is_empty():
		return
	
	var source_data: PackedByteArray = var_to_bytes(source_dict)
	
	original_size = source_data.size()
	chunks.clear()

	var num_chunks: int = ceili(float(original_size) / chunk_size)
	for i: int in range(num_chunks):
		var start: int = i * chunk_size
		var slice: PackedByteArray = source_data.slice(start, mini(start + chunk_size, original_size))
		if slice.size() < chunk_size:
			slice.resize(chunk_size)
		chunks.append(slice)
	
	_build_cdf(num_chunks)


func next_droplet() -> PackedByteArray:
	var k: int = chunks.size()
	var seed_val: int = randi()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_val

	var degree: int = sample_degree(rng.randf())
	var indices: Array[int] = range(k)
	for i: int in range(degree):
		var swap_idx: int = rng.randi_range(i, k - 1)
		var tmp: int = indices[i]
		indices[i] = indices[swap_idx]
		indices[swap_idx] = tmp
	
	var payload: PackedByteArray = PackedByteArray()
	payload.resize(chunk_size)
	for i: int in range(degree):
		var chunk: PackedByteArray = chunks[indices[i]]
		for b: int in range(chunk_size):
			payload[b] ^= chunk[b]
	
	var packet: PackedByteArray = PackedByteArray()
	packet.resize(10)
	packet.encode_u32(0, seed_val)
	packet.encode_u16(4, k)
	packet.encode_u32(6, original_size)
	packet.append_array(payload)
	return packet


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
	return 1