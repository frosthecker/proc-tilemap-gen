extends Node2D
## Demo-only controller for the in-game Generate Map button.
## Picks a fresh random seed on every click so each generation produces a new map.

@onready var _proc_tile_map: Node = $ProcTileMap2D


func _on_generate_button_pressed() -> void:
	_proc_tile_map.set("seed_value", randi())
	_proc_tile_map.call("generate")
