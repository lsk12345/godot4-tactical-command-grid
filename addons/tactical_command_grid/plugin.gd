@tool
extends EditorPlugin

const MENU := "Micky · Tactical Command Grid · Open Demo"
const SCENE := "res://addons/tactical_command_grid/demo.tscn"


func _enter_tree() -> void:
	add_tool_menu_item(MENU, _open_demo)


func _exit_tree() -> void:
	remove_tool_menu_item(MENU)


func _open_demo() -> void:
	EditorInterface.open_scene_from_path(SCENE)
