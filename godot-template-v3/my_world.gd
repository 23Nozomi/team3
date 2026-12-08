extends World

@onready var _meiro := get_node_or_null("MEIRO")
@onready var _raika := get_node_or_null("RAIKA")

func _ready() -> void:
	reset_to_start()

func _process(_delta: float) -> void:
	pass

func _unhandled_input(event: InputEvent) -> void:
	# Rキーで迷路を再生成し、RAIKAもスタート位置に戻す（動作確認用）
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		if _meiro != null and _meiro.has_method("generate_maze"):
			_meiro.generate_maze()
		reset_to_start()

func reset_to_start() -> void:
	if _meiro == null or _raika == null:
		return

	if _meiro.has_method("get_start_world_position"):
		_raika.global_position = _meiro.get_start_world_position()

	# RAIKA が迷路より手前に表示されるように調整
	if "z_index" in _raika and "z_index" in _meiro:
		_raika.z_index = max(_raika.z_index, _meiro.z_index + 1)
