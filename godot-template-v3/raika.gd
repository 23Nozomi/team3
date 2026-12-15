extends Actor

@export var speed: float = 100.0
@export var wall_collision_layer: int = 1

@onready var screen_size: Vector2 = get_viewport_rect().size

func _physics_process(delta: float) -> void:
	var input_dir := Vector2.ZERO
	if Input.is_action_pressed("right"):
		input_dir.x += 1.0
	if Input.is_action_pressed("left"):
		input_dir.x -= 1.0
	if Input.is_action_pressed("down"):
		input_dir.y += 1.0
	if Input.is_action_pressed("up"):
		input_dir.y -= 1.0

	var move_step := input_dir.normalized() * speed * delta
	if move_step != Vector2.ZERO:
		# X方向とY方向を分けて判定すると、壁に沿ってスライドしやすくなる
		if move_step.x != 0.0 and not _is_blocked(Vector2(move_step.x, 0.0)):
			position.x += move_step.x

		if move_step.y != 0.0 and not _is_blocked(Vector2(0.0, move_step.y)):
			position.y += move_step.y

	position = position.clamp(Vector2.ZERO, screen_size)

func _is_blocked(motion: Vector2) -> bool:
	var space_state := get_world_2d().direct_space_state
	var query := PhysicsShapeQueryParameters2D.new()

	# Area2D の子にある CollisionShape2D の形状を取得
	var col_shape := _get_collision_shape()
	if col_shape == null or col_shape.shape == null:
		return false

	query.shape = col_shape.shape
	query.transform = col_shape.global_transform.translated(motion)
	query.collision_mask = wall_collision_layer

	var results := space_state.intersect_shape(query, 1)
	return not results.is_empty()

func _get_collision_shape() -> CollisionShape2D:
	for child in get_children():
		if child is CollisionShape2D:
			return child as CollisionShape2D
	return null
