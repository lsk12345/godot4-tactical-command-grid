# Tactical Command Grid

![8×8 棋盘上的七步 A* 路线与 BFS 可移动范围](docs/preview.png)

**Godot 4.3 · GDScript · [MIT](LICENSE) · Micky**  ·  [English](README.md)

在 8×8 棋盘上预览单位能走到哪里。广度优先搜索（BFS）给出移动代价，A* 找出最短路径，命令栈记录有效移动。逻辑层可以脱离场景树运行。

## 运行演示

1. 克隆本仓库并导入 `project.godot`，或把 [`addons/tactical_command_grid/`](addons/tactical_command_grid/) 复制到已有项目的 `addons/` 目录。
2. 打开 [`addons/tactical_command_grid/demo.tscn`](addons/tactical_command_grid/demo.tscn)，按 **F6** 运行。所有画面均由代码绘制。

悬停蓝色格子预览路线，单击移动，每次最多走八步。斜纹格不可通行。按 **Z** 撤销、**Y** 重做、**R** 重置，也可用鼠标点击撤销和重做按钮。

[核心脚本](addons/tactical_command_grid/tactical_grid.gd) 可以独立使用。如需在「项目 → 工具」菜单增加 **Open Demo** 快捷入口，可在「项目 → 项目设置 → 插件」中启用 **Tactical Command Grid**。

## 绕过障碍物

把脚本挂到 **Node** 上。由于中间有障碍，单位需要绕行四步。路径包含五个格子，重做后单位回到 `(2, 0)`。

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

两个坐标轴的取值均为 0 到 7。上下左右移动一步消耗 1 点。`reachable(budget)` 返回每格最低代价，起点代价为 0。`route(goal)` 包含起点和终点，不可达时返回空数组。

通过 `move_to(goal, budget)` 改变位置。无效移动不影响历史，撤销后改走新路线会清空重做栈。有效的 `reset(start, walls)` 会清空两栈。读取 `actor`、`undo_count()` 和 `redo_count()` 即可更新界面。

## Starter 与 Full Pro Starter Kit 对比

| | Starter · MIT | [TacticsForge · Full Pro Starter Kit](https://lsk12345.itch.io/tacticsforge-godot4-tactical-grid-kit) |
| --- | --- | --- |
| 功能 | 单个单位的 BFS、A* 和撤销重做 | 含 A* 寻路的可玩回合制战术玩法 |
| 内容 | 一个带固定障碍的棋盘 | 包含击退机制的战术网格游戏工程 |
| 价格 | 免费 | **[itch.io · $9.99](https://lsk12345.itch.io/tacticsforge-godot4-tactical-grid-kit)** |

制作移动原型可以直接使用逻辑层。需要带击退机制的可玩回合制网格工程，可查看 **[TacticsForge — Godot 4 Turn-Based Grid, A* Pathfinding & Knockback Starter Kit](https://lsk12345.itch.io/tacticsforge-godot4-tactical-grid-kit)**。

本仓库中的文件按 MIT 许可发布。另售工程的许可条款以其 itch.io 页面为准。

[浏览 Micky 的其他作品](https://lsk12345.itch.io)
