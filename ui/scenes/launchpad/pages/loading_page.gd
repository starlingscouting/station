class_name StarlingUILaunchpadLoadingPage
extends Control

enum LoadState { IDLE, RESOURCE, INSTANTIATING }

@export var progress_bar: ProgressBar

var _state: LoadState = LoadState.IDLE
var _progress: Array = []
var _main_instance: Node = null


func _ready() -> void:
	set_process(false)


func start_loading() -> void:
	if _state != LoadState.IDLE:
		return
	
	_state = LoadState.RESOURCE
	
	var err: Error = ResourceLoader.load_threaded_request("res://ui/scenes/main/main.tscn")
	if err != OK:
		OS.alert("Failed to launch.", "Starling Station")
		_state = LoadState.IDLE
		get_tree().quit()
	
	set_process(true)


func _process(_delta: float) -> void:
	match _state:
		LoadState.RESOURCE:
			var status := ResourceLoader.load_threaded_get_status("res://ui/scenes/main/main.tscn", _progress)
			match status:
				ResourceLoader.THREAD_LOAD_IN_PROGRESS:
					progress_bar.value = _progress[0] * 100.0
				ResourceLoader.THREAD_LOAD_LOADED:
					progress_bar.value = _progress[0] * 100.0
					var packed: PackedScene = ResourceLoader.load_threaded_get("res://ui/scenes/main/main.tscn")
					_main_instance = packed.instantiate()
					_state = LoadState.INSTANTIATING
				ResourceLoader.THREAD_LOAD_FAILED, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
					set_process(false)
					OS.alert("Failed to launch.", "Starling Station")
					get_tree().quit()
					return
		LoadState.INSTANTIATING:
				_complete_launch()


func _complete_launch() -> void:
	_state = LoadState.IDLE
	set_process(false)
	
	get_tree().root.add_child(_main_instance)
	get_tree().current_scene = _main_instance
