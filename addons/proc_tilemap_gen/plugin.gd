@tool
extends EditorPlugin
## Registers the ProcTileMap2D custom node type and adds Generate Map / Clear
## Map buttons to its Inspector while this plugin is enabled.

const ProcTileMap2D := preload("res://addons/proc_tilemap_gen/proc_tilemap_2d.gd")

var _inspector_plugin: EditorInspectorPlugin = null


func _enter_tree() -> void:
	# Use Godot's built-in Node2D icon so the custom node looks native in the
	# Add Node dialog and Scene tree without shipping an extra icon file.
	var icon: Texture2D = null
	var editor_theme: Theme = EditorInterface.get_editor_theme()
	if editor_theme != null:
		icon = editor_theme.get_icon("Node2D", "EditorIcons")
	add_custom_type("ProcTileMap2D", "Node2D", ProcTileMap2D, icon)

	# EditorInspectorPlugin buttons work in Godot 4.3+, whereas the
	# @export_tool_button annotation is only available from Godot 4.4 onward.
	_inspector_plugin = ProcTileMapInspector.new()
	add_inspector_plugin(_inspector_plugin)


func _exit_tree() -> void:
	if _inspector_plugin != null:
		remove_inspector_plugin(_inspector_plugin)
		_inspector_plugin = null
	remove_custom_type("ProcTileMap2D")


## Adds the Generate Map / Clear Map action buttons to ProcTileMap2D's Inspector.
class ProcTileMapInspector extends EditorInspectorPlugin:
	const TARGET_SCRIPT := preload("res://addons/proc_tilemap_gen/proc_tilemap_2d.gd")

	func _can_handle(object: Object) -> bool:
		return object != null and object.get_script() == TARGET_SCRIPT

	func _parse_begin(object: Object) -> void:
		var buttons: HBoxContainer = HBoxContainer.new()
		buttons.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		var generate_button: Button = Button.new()
		generate_button.text = "Generate Map"
		generate_button.tooltip_text = "Generate and preview the map on the assigned TileMapLayer nodes."
		generate_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		generate_button.pressed.connect(func() -> void:
			if object.has_method("generate"):
				object.generate()
		)
		buttons.add_child(generate_button)

		var clear_button: Button = Button.new()
		clear_button.text = "Clear Map"
		clear_button.tooltip_text = "Clear all cells from the water, sand, and grass layers."
		clear_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		clear_button.pressed.connect(func() -> void:
			if object.has_method("clear_map"):
				object.clear_map()
		)
		buttons.add_child(clear_button)

		add_custom_control(buttons)
