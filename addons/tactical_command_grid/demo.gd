extends Control
## One logical canvas, aspect-fitted to the host viewport.

const VIEW := Vector2(1200, 630)
const INK := Color("f5f6ff")
const MUTED := Color("adb7d0")
const LINE := Color("343951")
const PAPER := Color("10121f")
const BUTTON := Color("21263b")
const GOLD := Color("ffca70")
const ACCENT := Color("83c6ff")
const TITLE := ["Tactical", "Grid"]
const STEPS := ["BFS move range", "A* shortest path", "Undo / redo stack"]
const Grid := preload("res://addons/tactical_command_grid/tactical_grid.gd")
const BOARD := Rect2(456, 83, 448, 448)
const BACK := Rect2(50, 478, 137, 44)
const FORWARD := Rect2(198, 478, 137, 44)
const CELL := 56.0
const BUDGET := 8
const OPEN := Color("285280")
const WALL := Color("434561")
const TOKEN := Color("62f0c4")
const WALLS: Array[Vector2i] = [
	Vector2i(1, 1), Vector2i(2, 1), Vector2i(6, 1), Vector2i(0, 3), Vector2i(3, 3),
	Vector2i(3, 4), Vector2i(6, 4), Vector2i(3, 5), Vector2i(4, 5), Vector2i(6, 6),
	Vector2i(1, 7)
]

var _grid := Grid.new()
var _costs: Dictionary = {}
var _path: Array[Vector2i] = []
var _goal := Vector2i(5, 2)


func _zoom() -> float:
	return maxf(0.001, minf(size.x / VIEW.x, size.y / VIEW.y))


func _origin() -> Vector2:
	return (size - VIEW * _zoom()) * 0.5


func _pointer() -> Vector2:
	return (get_local_mouse_position() - _origin()) / _zoom()


func _canvas() -> void:
	draw_set_transform(_origin(), 0.0, Vector2.ONE * _zoom())


func _text(at: Vector2, value: String, pixels: int, ink: Color = INK) -> void:
	draw_string(ThemeDB.fallback_font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels, ink)


func _frame(status: String, hint: String) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), PAPER)
	_canvas()
	draw_rect(Rect2(390, 0, 810, 630), Color(ACCENT, 0.032))
	for i in range(3):
		var offset := Vector2(49 + i * 9, 62)
		draw_line(offset, offset + Vector2(8, -21), ACCENT, 5.0, true)
	_text(Vector2(96, 60), "Micky", 21)
	_text(Vector2(46, 153), TITLE[0], 54)
	_text(Vector2(46, 211), TITLE[1], 54, ACCENT)
	draw_line(Vector2(50, 251), Vector2(338, 251), LINE, 1.0)
	draw_line(Vector2(65, 302), Vector2(65, 414), LINE, 2.0)
	for i in range(3):
		var y := 302 + 56 * i
		draw_circle(Vector2(65, y), 15, BUTTON)
		_text(Vector2(60, y + 5), str(i + 1), 14, ACCENT)
		_text(Vector2(98, y + 7), STEPS[i], 20)
	_text(Vector2(50, 584), "GODOT 4.3     /     MIT", 15, MUTED)
	draw_circle(Vector2(441, 54), 5, ACCENT)
	_text(Vector2(458, 60), status, 17, ACCENT)
	_text(Vector2(1075, 60), "03   /   03", 16, MUTED)
	draw_line(Vector2(438, 545), Vector2(1152, 545), LINE, 1.0)
	_text(Vector2(438, 585), hint, 19, MUTED)


func _button(box: Rect2, caption: String, enabled := true) -> void:
	var hot := enabled and box.has_point(_pointer())
	draw_rect(box, ACCENT if hot else BUTTON)
	var ink := INK if enabled else MUTED
	_text(box.position + Vector2(15, 29), caption, 17, PAPER if hot else ink)


func _ready() -> void:
	_reset()


func _reset() -> void:
	_grid.reset(Vector2i(1, 5), WALLS)
	_goal = Vector2i(5, 2)
	_refresh()


func _refresh() -> void:
	_costs = _grid.reachable(BUDGET)
	_path.clear()
	if _costs.has(_goal):
		_path = _grid.route(_goal)
	queue_redraw()


func _input(event: InputEvent) -> void:
	var point := _pointer()
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_Z:
			_grid.undo()
		elif event.keycode == KEY_Y:
			_grid.redo()
		elif event.keycode == KEY_R:
			_reset()
			return
	elif event is InputEventMouseMotion and BOARD.has_point(point):
		_goal = Vector2i((point - BOARD.position) / CELL)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if BACK.has_point(point):
			_grid.undo()
		elif FORWARD.has_point(point):
			_grid.redo()
		elif BOARD.has_point(point):
			_goal = Vector2i((point - BOARD.position) / CELL)
			_grid.move_to(_goal, BUDGET)
	else:
		return
	_refresh()


func _center(tile: Vector2i) -> Vector2:
	return BOARD.position + (Vector2(tile) + Vector2(0.5, 0.5)) * CELL


func _draw() -> void:
	var label := "8 × 8 GRID    /    %d REACHABLE    /    %d MOVES" % [
		_costs.size() - 1, _grid.undo_count()
	]
	_frame(label, "Hover to preview. Click a blue tile to move. Press R to reset.")
	_button(BACK, "Z    Undo", _grid.undo_count() > 0)
	_button(FORWARD, "Y    Redo", _grid.redo_count() > 0)
	for y in range(Grid.SIZE):
		for x in range(Grid.SIZE):
			_tile(Vector2i(x, y))
	if _path.size() > 1:
		for i in range(1, _path.size()):
			var a := _center(_path[i - 1])
			var b := _center(_path[i])
			draw_line(a, b, GOLD, 5.0, true)
			draw_circle(b, 6, GOLD)
		var end := _center(_goal)
		draw_circle(end, 16, PAPER)
		draw_arc(end, 16, 0.0, TAU, 40, GOLD, 3.0, true)
		draw_circle(end, 7, GOLD)
	var actor := _center(_grid.actor)
	draw_circle(actor, 21, PAPER)
	draw_circle(actor, 16, TOKEN)
	draw_circle(actor, 8, PAPER)
	var labels := ["Origin", "In range", "Blocked", "Route"]
	var colors := [TOKEN, ACCENT, WALL, GOLD]
	for i in range(4):
		draw_circle(Vector2(964, 185 + 45 * i), 7, colors[i])
		_text(Vector2(988, 192 + 45 * i), labels[i], 19)
	var cost := str(_path.size() - 1) if not _path.is_empty() else "–"
	_text(Vector2(956, 399), "STEP COST", 15, MUTED)
	_text(Vector2(956, 441), cost + " / " + str(BUDGET), 33, GOLD)


func _tile(tile: Vector2i) -> void:
	var pos := _center(tile)
	var box := Rect2(pos - Vector2(26, 26), Vector2(52, 52))
	if not _grid.walkable(tile):
		draw_rect(box, WALL)
		for i in range(4):
			var p := pos + Vector2(-19 + 8 * i, 7)
			draw_line(p, p + Vector2(14, -14), MUTED, 2.0, true)
	elif _costs.has(tile):
		draw_rect(box, OPEN)
		draw_rect(box, Color(ACCENT, 0.42), false, 1.0)
		if tile not in _path:
			draw_circle(pos, 2.5, ACCENT)
	else:
		draw_rect(box, BUTTON)
