# Tactical Command Grid

![Eight-by-eight board showing a seven-step A* route and BFS move range](docs/preview.png)

**Godot 4.3 · GDScript · [MIT](LICENSE) · Micky**  ·  [简体中文](README.zh-CN.md)

Preview how far a unit can move on an 8×8 board. Breadth-first search (BFS) returns a cost map, A* finds a shortest route, and a command stack records legal moves. The model runs without a scene tree.

## Try the demo

1. Clone this repository and import its `project.godot`, or copy [`addons/tactical_command_grid/`](addons/tactical_command_grid/) into an existing project's `addons/` directory.
2. Open [`addons/tactical_command_grid/demo.tscn`](addons/tactical_command_grid/demo.tscn) and press **F6**. The demo draws everything in code.

Hover over blue cells to preview a route. Click to spend up to eight steps per move. Hatched cells block movement. Press **Z** to undo, **Y** to redo or **R** to reset. The undo and redo buttons also work with the mouse.

The [core script](addons/tactical_command_grid/tactical_grid.gd) works on its own. To add an **Open Demo** shortcut to **Project → Tools**, enable **Tactical Command Grid** under **Project → Project Settings → Plugins**.

## Route around a blocker

Attach this script to a **Node**. The blocked tile forces a four-step detour. The path includes five cells and redo returns the unit to `(2, 0)`.

```gdscript
extends Node

const Board := preload("res://addons/tactical_command_grid/tactical_grid.gd")
var grid := Board.new()


func _ready() -> void:
	var walls: Array[Vector2i] = [Vector2i(1, 0)]
	grid.reset(Vector2i.ZERO, walls)
	var goal := Vector2i(2, 0)
	print(grid.reachable(4)[goal])
	print(grid.route(goal))
	if grid.move_to(goal, 4):
		grid.undo()
		grid.redo()
		print(grid.actor)
```

Coordinates run from 0 to 7 on each axis. Each horizontal or vertical step costs 1. `reachable(budget)` maps cells to minimum costs, including the origin at 0. `route(goal)` includes both endpoints or returns an empty array when unreachable.

Use `move_to(goal, budget)` to change position. A rejected move preserves history. A new move after undo clears the redo branch. A valid `reset(start, walls)` clears both stacks. Read `actor`, `undo_count()` and `redo_count()` to update your view.

## Starter vs Full Pro Starter Kit

| | Starter · MIT | [TacticsForge · Full Pro Starter Kit](https://lsk12345.itch.io/tacticsforge-godot4-tactical-grid-kit) |
| --- | --- | --- |
| Scope | BFS, A* and undo/redo for one unit | Playable turn-based tactics with A* |
| Included | One board with static obstacles | Tactical grid game project with knockback |
| Price | Free | **[$9.99 on itch.io](https://lsk12345.itch.io/tacticsforge-godot4-tactical-grid-kit)** |

Use the model for movement prototypes. For a playable turn-based grid with knockback, start with **[TacticsForge — Godot 4 Turn-Based Grid, A* Pathfinding & Knockback Starter Kit](https://lsk12345.itch.io/tacticsforge-godot4-tactical-grid-kit)**.

The MIT license covers the files in this repository. The separate kit has its own terms on itch.io.

[More from Micky](https://lsk12345.itch.io)
