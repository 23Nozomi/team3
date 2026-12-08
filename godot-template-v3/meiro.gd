extends Node2D

@export var grid_width: int = 11       # 必ず奇数（横幅）
@export var grid_height: int = 7       # 必ず奇数（縦幅）
@export var cell_size: int = 56        # 1マスの大きさ（RAIKAが通りやすいサイズ）

@export var wall_color: Color = Color(0.10, 0.14, 0.28, 0.95)       # 濃い壁
@export var wall_border_color: Color = Color(0.35, 0.55, 0.90, 0.8) # 壁の枠線
@export var path_color: Color = Color(0.92, 0.96, 1.00, 0.28)       # 明るい通路
@export var start_color: Color = Color(0.25, 0.85, 0.55, 0.55)      # スタート（緑）
@export var goal_color: Color = Color(0.95, 0.75, 0.20, 0.70)       # ゴール（黄）

const PATH := 0
const WALL := 1

var _grid: Array = []
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	generate_maze()

func _unhandled_input(event: InputEvent) -> void:
	# Rキーで迷路を再生成（動作確認用）
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		generate_maze()

func generate_maze() -> void:
	_rng.randomize()
	_grid = _create_connected_maze(grid_width, grid_height)
	_render_maze()

func get_start_world_position() -> Vector2:
	return global_position + Vector2(cell_size * 1.5, cell_size * 1.5)

func get_goal_world_position() -> Vector2:
	var h := _grid.size()
	var w: int = _grid[0].size()
	return global_position + Vector2((w - 2) * cell_size + cell_size * 0.5, (h - 2) * cell_size + cell_size * 0.5)

# 必ず全通路が繋がる純粋な穴掘り法（壁の斜め接触や分断が起きない）
func _create_connected_maze(w: int, h: int) -> Array:
	var width := w if w % 2 == 1 else w + 1
	var height := h if h % 2 == 1 else h + 1
	width = max(width, 5)
	height = max(height, 5)

	var grid: Array = []
	for y in range(height):
		var row: Array = []
		row.resize(width)
		row.fill(WALL)
		grid.append(row)

	var start := Vector2i(1, 1)
	grid[start.y][start.x] = PATH
	var stack: Array[Vector2i] = [start]
	var dirs: Array[Vector2i] = [
		Vector2i(0, -2),
		Vector2i(2, 0),
		Vector2i(0, 2),
		Vector2i(-2, 0),
	]

	while not stack.is_empty():
		var current: Vector2i = stack[-1]
		var candidates: Array[Vector2i] = []

		for d in dirs:
			var next_pos: Vector2i = current + d
			if next_pos.x > 0 and next_pos.x < width - 1 and next_pos.y > 0 and next_pos.y < height - 1:
				if grid[next_pos.y][next_pos.x] == WALL:
					candidates.append(d)

		if candidates.is_empty():
			stack.pop_back()
		else:
			var chosen_dir: Vector2i = candidates[_rng.randi_range(0, candidates.size() - 1)]
			var between: Vector2i = current + chosen_dir / 2
			var target: Vector2i = current + chosen_dir
			grid[between.y][between.x] = PATH
			grid[target.y][target.x] = PATH
			stack.append(target)

	return grid

func _render_maze() -> void:
	for child in get_children():
		child.queue_free()

	var height := _grid.size()
	var width: int = _grid[0].size()
	var start_cell := Vector2i(1, 1)
	var goal_cell := Vector2i(width - 2, height - 2)

	for y in range(height):
		for x in range(width):
			var cell := Vector2i(x, y)
			var cell_pos := Vector2(x * cell_size, y * cell_size)
			var cell_vec_size := Vector2(cell_size, cell_size)

			# ベースの色描画
			var rect := ColorRect.new()
			rect.position = cell_pos
			rect.size = cell_vec_size

			if _grid[y][x] == WALL:
				rect.color = wall_color
			elif cell == start_cell:
				rect.color = start_color
			elif cell == goal_cell:
				rect.color = goal_color
			else:
				rect.color = path_color
			add_child(rect)

			# 壁マスには枠線と当たり判定（StaticBody2D）を追加
			if _grid[y][x] == WALL:
				var border := ReferenceRect.new()
				border.position = cell_pos
				border.size = cell_vec_size
				border.border_color = wall_border_color
				border.border_width = 2.0
				border.editor_only = false
				add_child(border)

				var body := StaticBody2D.new()
				body.position = cell_pos + cell_vec_size * 0.5

				var shape := CollisionShape2D.new()
				var rect_shape := RectangleShape2D.new()
				rect_shape.size = cell_vec_size
				shape.shape = rect_shape

				body.add_child(shape)
				add_child(body)
