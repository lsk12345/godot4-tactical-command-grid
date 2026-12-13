extends RefCounted
## Four directions, one point per step. All public cell coordinates are zero-based.

const SIZE := 8
const STEPS := [Vector2i.RIGHT, Vector2i.UP, Vector2i.LEFT, Vector2i.DOWN]


class Move:
	var origin: Vector2i
	var destination: Vector2i

	func _init(source: Vector2i, target: Vector2i) -> void:
		origin = source
		destination = target


var actor := Vector2i.ZERO
var _walls: Dictionary = {}
var _past: Array[Move] = []
var _future: Array[Move] = []


## An invalid reset leaves the current board and history intact.
func reset(start: Vector2i, obstacles: Array[Vector2i]) -> bool:
	if not _inside(start) or start in obstacles:
		return false
	_walls.clear()
	for tile in obstacles:
		if _inside(tile):
			_walls[tile] = true
	actor = start
	_past.clear()
	_future.clear()
	return true


func _inside(tile: Vector2i) -> bool:
	return tile.x >= 0 and tile.y >= 0 and tile.x < SIZE and tile.y < SIZE


func walkable(tile: Vector2i) -> bool:
	return _inside(tile) and not _walls.has(tile)


## BFS returns cell -> minimum cost. The current tile costs zero.
func reachable(budget: int) -> Dictionary:
	var costs: Dictionary = {}
	if budget < 0:
		return costs
	var queue: Array[Vector2i] = [actor]
	costs[actor] = 0
	var cursor := 0
	while cursor < queue.size():
		var tile := queue[cursor]
		cursor += 1
		var cost: int = costs[tile] + 1
		if cost > budget:
			continue
		for step in STEPS:
			var next: Vector2i = tile + step
			if walkable(next) and not costs.has(next):
				costs[next] = cost
				queue.append(next)
	return costs


func _estimate(tile: Vector2i, goal: Vector2i) -> int:
	return absi(tile.x - goal.x) + absi(tile.y - goal.y)


## A* with Manhattan distance. A linear minimum scan is small on 64 cells.
## Both endpoints are included. An empty path means no route exists.
func route(goal: Vector2i) -> Array[Vector2i]:
	var path: Array[Vector2i] = []
	if not walkable(goal):
		return path
	var frontier: Array[Vector2i] = [actor]
	var parent: Dictionary = {}
	var cost: Dictionary = {}
	var score: Dictionary = {}
	cost[actor] = 0
	score[actor] = _estimate(actor, goal)
	while not frontier.is_empty():
		var best := 0
		for i in range(1, frontier.size()):
			if score[frontier[i]] < score[frontier[best]]:
				best = i
		var tile := frontier[best]
		frontier.remove_at(best)
		if tile == goal:
			path.append(tile)
			while tile != actor:
				tile = parent[tile]
				path.append(tile)
			path.reverse()
			return path
		var candidate: int = cost[tile] + 1
		for step in STEPS:
			var next: Vector2i = tile + step
			if walkable(next) and candidate < cost.get(next, 65):
				parent[next] = tile
				cost[next] = candidate
				score[next] = candidate + _estimate(next, goal)
				if next not in frontier:
					frontier.append(next)
	return path


func move_to(goal: Vector2i, budget: int) -> bool:
	var path := route(goal)
	if path.size() < 2 or path.size() - 1 > budget:
		return false
	_past.append(Move.new(actor, goal))
	_future.clear()
	actor = goal
	return true


func undo() -> bool:
	if _past.is_empty():
		return false
	var command: Move = _past.pop_back()
	actor = command.origin
	_future.append(command)
	return true


func redo() -> bool:
	if _future.is_empty():
		return false
	var command: Move = _future.pop_back()
	actor = command.destination
	_past.append(command)
	return true


func undo_count() -> int:
	return _past.size()


func redo_count() -> int:
	return _future.size()
