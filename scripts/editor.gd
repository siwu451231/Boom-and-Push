extends Control

enum EditorTool {
	FLOOR, WALL, BOX, GOAL, PLAYER, STONE, BOMB, BACK_GROUND, ERASER
}

const GRID_SIZE: int = 64
var level_width: int = 16
var level_height: int = 12

var current_tool: EditorTool = EditorTool.WALL
var current_variant: int = 0
var grid_data: Dictionary = {}

var tile_set: TileSet
var grid_layer: TileMapLayer
var back_ground_container: Node2D
var objects_container: Node2D

var mouse_held: bool = false
var mouse_right_held: bool = false
var last_grid: Vector2i = Vector2i(-1, -1)

var tilesheet: Texture2D = preload("res://assets/sokoban_tilesheet.png")

var wall_regions: Array[Rect2] = [
	Rect2(384, 448, 64, 64),
	Rect2(448, 448, 64, 64),
	Rect2(512, 448, 64, 64),
	Rect2(576, 448, 64, 64),
]
var box_regions: Array[Rect2] = [
	Rect2(384, 64, 64, 64),
	Rect2(448, 64, 64, 64),
	Rect2(512, 64, 64, 64),
	Rect2(576, 64, 64, 64),
]
var goal_regions: Array[Rect2] = [
	Rect2(768, 64, 64, 64),
	Rect2(768, 128, 64, 64),
	Rect2(768, 192, 64, 64),
	Rect2(768, 256, 64, 64),
]
var back_ground_regions: Array[Rect2] = [
	Rect2(704, 384, 64, 64),
	Rect2(768, 384, 64, 64),
]

var wall_scenes: Array[PackedScene] = [
	preload("res://scenes/objects/wall.tscn"),
	preload("res://scenes/objects/wall_2.tscn"),
	preload("res://scenes/objects/wall_3.tscn"),
	preload("res://scenes/objects/wall_4.tscn"),
]
var box_scenes: Array[PackedScene] = [
	preload("res://scenes/objects/box_1.tscn"),
	preload("res://scenes/objects/box_2.tscn"),
	preload("res://scenes/objects/box_3.tscn"),
	preload("res://scenes/objects/box_4.tscn"),
]
var goal_scenes: Array[PackedScene] = [
	preload("res://scenes/objects/dest_1.tscn"),
	preload("res://scenes/objects/dest_2.tscn"),
	preload("res://scenes/objects/dest_3.tscn"),
	preload("res://scenes/objects/dest_4.tscn"),
]
var player_scene: PackedScene = preload("res://scenes/objects/player.tscn")
var stone_scene: PackedScene = preload("res://scenes/objects/stone.tscn")
var bomb_scene: PackedScene = preload("res://scenes/objects/bomb.tscn")
var back_ground_scenes: Array[PackedScene] = [
	preload("res://scenes/objects/back_ground_1.tscn"),
	preload("res://scenes/objects/back_ground_2.tscn"),
]

func _ready() -> void:
	setup_grid()
	setup_objects_container()
	connect_signals()

func setup_grid() -> void:
	grid_layer = TileMapLayer.new()
	grid_layer.name = "GridLayer"
	add_child(grid_layer)

func setup_objects_container() -> void:
	back_ground_container = Node2D.new()
	back_ground_container.name = "BackGround"
	add_child(back_ground_container)
	
	objects_container = Node2D.new()
	objects_container.name = "Objects"
	add_child(objects_container)
	
	move_child(back_ground_container, 0)

func connect_signals() -> void:
	var save_btn = get_node_or_null("ToolBar/SaveButton")
	if save_btn:
		save_btn.pressed.connect(_on_save_pressed)
	
	var clear_btn = get_node_or_null("ToolBar/ClearButton")
	if clear_btn:
		clear_btn.pressed.connect(_on_clear_pressed)
	
	var back_btn = get_node_or_null("ToolBar/BackButton")
	if back_btn:
		back_btn.pressed.connect(_on_back_pressed)
	
	var confirm_btn = get_node_or_null("SaveDialog/VBoxContainer/HBoxContainer/ConfirmButton")
	if confirm_btn:
		confirm_btn.pressed.connect(_on_save_confirm)
	
	var cancel_btn = get_node_or_null("SaveDialog/VBoxContainer/HBoxContainer/CancelButton")
	if cancel_btn:
		cancel_btn.pressed.connect(_on_save_cancel)
	
	for tool in EditorTool.values():
		var btn_name = _get_tool_button_name(tool)
		var btn = get_node_or_null("Palette/" + btn_name)
		if btn:
			btn.pressed.connect(_on_tool_selected.bind(tool))

func _get_tool_button_name(tool: EditorTool) -> String:
	match tool:
		EditorTool.FLOOR: return "FloorButton"
		EditorTool.WALL: return "WallButton"
		EditorTool.BOX: return "BoxButton"
		EditorTool.GOAL: return "GoalButton"
		EditorTool.PLAYER: return "PlayerButton"
		EditorTool.STONE: return "StoneButton"
		EditorTool.BOMB: return "BombButton"
		EditorTool.BACK_GROUND: return "BackGroundButton"
		EditorTool.ERASER: return "EraserButton"
	return ""

func _has_variants(tool: EditorTool) -> bool:
	return tool == EditorTool.WALL or tool == EditorTool.BOX or tool == EditorTool.GOAL or tool == EditorTool.BACK_GROUND

func _get_variant_count(tool: EditorTool) -> int:
	match tool:
		EditorTool.WALL: return wall_scenes.size()
		EditorTool.BOX: return box_scenes.size()
		EditorTool.GOAL: return goal_scenes.size()
		EditorTool.BACK_GROUND: return back_ground_scenes.size()
	return 1

func _get_variant_label(tool: EditorTool, variant: int) -> String:
	match tool:
		EditorTool.WALL: return "墙" + str(variant + 1)
		EditorTool.BOX: return "箱" + str(variant + 1)
		EditorTool.GOAL: return "目标" + str(variant + 1)
		EditorTool.BACK_GROUND: return "背景" + str(variant + 1)
	return ""

func _get_variant_regions(tool: EditorTool) -> Array[Rect2]:
	match tool:
		EditorTool.WALL: return wall_regions
		EditorTool.BOX: return box_regions
		EditorTool.GOAL: return goal_regions
		EditorTool.BACK_GROUND: return back_ground_regions
	return []

func _update_variant_panel() -> void:
	var panel = get_node_or_null("VariantPanel")
	if not panel:
		return
	
	var list = panel.get_node_or_null("VariantList")
	if not list:
		return
	
	for child in list.get_children():
		if child.name.begins_with("Variant"):
			list.remove_child(child)
			child.queue_free()
	
	if not _has_variants(current_tool):
		panel.visible = false
		return
	
	panel.visible = true
	var regions = _get_variant_regions(current_tool)
	var count = _get_variant_count(current_tool)
	
	for i in range(count):
		var btn = Button.new()
		btn.name = "Variant" + str(i + 1)
		btn.custom_minimum_size = Vector2(120, 48)
		
		var icon = AtlasTexture.new()
		icon.atlas = tilesheet
		icon.region = regions[i]
		icon.filter_clip = true
		btn.icon = icon
		btn.expand_icon = true
		btn.text = ""
		
		btn.pressed.connect(_on_variant_selected.bind(i))
		list.add_child(btn)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			mouse_held = event.pressed
			if event.pressed:
				_do_action_at_mouse(event.position)
			else:
				last_grid = Vector2i(-1, -1)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			mouse_right_held = event.pressed
			if event.pressed:
				_do_action_at_mouse(event.position, true)
			else:
				last_grid = Vector2i(-1, -1)
	elif event is InputEventMouseMotion and (mouse_held or mouse_right_held):
		_do_action_at_mouse(event.position, mouse_right_held)

func _process(_delta: float) -> void:
	_update_grid_size()

func _update_grid_size() -> void:
	var viewport_size = get_viewport().get_visible_rect().size
	level_width = maxi(1, floori(viewport_size.x / GRID_SIZE))
	level_height = maxi(1, floori(viewport_size.y / GRID_SIZE))

func _do_action_at_mouse(mouse_pos: Vector2, erase: bool = false) -> void:
	if _is_mouse_over_ui(mouse_pos):
		return
	if not _is_inside_grid(mouse_pos):
		return
	var grid_pos = _mouse_to_grid(mouse_pos)
	if grid_pos == last_grid:
		return
	last_grid = grid_pos
	
	if erase or current_tool == EditorTool.ERASER:
		_erase_at(grid_pos)
	else:
		_place_at(grid_pos)

func _is_mouse_over_ui(mouse_pos: Vector2) -> bool:
	var viewport_size = get_viewport().get_visible_rect().size
	var palette_width = 140.0
	var toolbar_height = 40.0
	
	if mouse_pos.y < toolbar_height:
		return true
	
	if mouse_pos.x > viewport_size.x - palette_width:
		return true
	
	var dialog = get_node_or_null("SaveDialog")
	if dialog and dialog.visible:
		return true
	
	return false

func _is_inside_grid(mouse_pos: Vector2) -> bool:
	var grid_pos = _mouse_to_grid(mouse_pos)
	return grid_pos.x >= 0 and grid_pos.x < level_width and grid_pos.y >= 0 and grid_pos.y < level_height

func _mouse_to_grid(mouse_pos: Vector2) -> Vector2i:
	return Vector2i(floori(mouse_pos.x / GRID_SIZE), floori(mouse_pos.y / GRID_SIZE))

func _grid_to_world(grid_pos: Vector2i) -> Vector2:
	return Vector2(grid_pos.x * GRID_SIZE + GRID_SIZE / 2, grid_pos.y * GRID_SIZE + GRID_SIZE / 2)

func _place_at(grid_pos: Vector2i) -> void:
	var key = str(grid_pos.x) + "," + str(grid_pos.y)
	
	if current_tool == EditorTool.PLAYER:
		_remove_all_of_type(EditorTool.PLAYER)
	
	grid_data[key] = {"tool": current_tool, "variant": current_variant}
	_refresh_objects()

func _erase_at(grid_pos: Vector2i) -> void:
	var key = str(grid_pos.x) + "," + str(grid_pos.y)
	if key in grid_data:
		grid_data.erase(key)
	_refresh_objects()

func _remove_all_of_type(tool: EditorTool) -> void:
	for key in grid_data.keys():
		if grid_data[key]["tool"] == tool:
			grid_data.erase(key)

func _refresh_objects() -> void:
	for child in back_ground_container.get_children():
		child.queue_free()
	for child in objects_container.get_children():
		child.queue_free()
	
	for key in grid_data:
		var entry = grid_data[key]
		_spawn_object(key, entry["tool"], entry.get("variant", 0))

func _spawn_object(key: String, tool: EditorTool, variant: int) -> void:
	var parts = key.split(",")
	if parts.size() != 2:
		return
	var grid_pos = Vector2i(int(parts[0]), int(parts[1]))
	
	var scene: PackedScene = null
	match tool:
		EditorTool.WALL: scene = wall_scenes[variant % wall_scenes.size()]
		EditorTool.BOX: scene = box_scenes[variant % box_scenes.size()]
		EditorTool.GOAL: scene = goal_scenes[variant % goal_scenes.size()]
		EditorTool.PLAYER: scene = player_scene
		EditorTool.STONE: scene = stone_scene
		EditorTool.BOMB: scene = bomb_scene
		EditorTool.BACK_GROUND: scene = back_ground_scenes[variant % back_ground_scenes.size()]
	
	if scene:
		var instance = scene.instantiate()
		instance.global_position = _grid_to_world(grid_pos)
		if tool == EditorTool.BACK_GROUND:
			instance.z_index = -1
			back_ground_container.add_child(instance)
		else:
			objects_container.add_child(instance)

func _on_tool_selected(tool: EditorTool) -> void:
	current_tool = tool
	current_variant = 0
	_update_variant_panel()
	var status_label = get_node_or_null("StatusBar")
	if status_label:
		status_label.text = "当前工具: " + _get_tool_name(tool)

func _on_variant_selected(variant: int) -> void:
	current_variant = variant
	_update_variant_panel()
	var status_label = get_node_or_null("StatusBar")
	if status_label:
		status_label.text = "当前工具: " + _get_tool_name(current_tool) + " " + _get_variant_label(current_tool, variant)

func _get_tool_name(tool: EditorTool) -> String:
	match tool:
		EditorTool.FLOOR: return "地板"
		EditorTool.WALL: return "墙壁"
		EditorTool.BOX: return "箱子"
		EditorTool.GOAL: return "目标点"
		EditorTool.PLAYER: return "玩家"
		EditorTool.STONE: return "石头"
		EditorTool.BOMB: return "炸弹"
		EditorTool.ERASER: return "橡皮擦"
	return ""

func _on_save_pressed() -> void:
	var dialog = get_node_or_null("SaveDialog")
	if dialog:
		dialog.visible = true
		var name_input = dialog.get_node_or_null("VBoxContainer/NameInput")
		if name_input:
			name_input.text = ""
			name_input.grab_focus()

func _on_save_confirm() -> void:
	var dialog = get_node_or_null("SaveDialog")
	if not dialog:
		return
	var name_input = dialog.get_node_or_null("VBoxContainer/NameInput")
	if not name_input:
		return
	var level_name = name_input.text.strip_edges()
	if level_name == "":
		level_name = "未命名关卡"
	dialog.visible = false
	
	var json_data = _generate_json()
	var file_path = "user://" + level_name + ".json"
	var file = FileAccess.open(file_path, FileAccess.WRITE)
	if file:
		file.store_string(json_data)
		file.close()
		print("关卡已保存: ", file_path)
		var status_label = get_node_or_null("StatusBar")
		if status_label:
			status_label.text = "关卡已保存: " + level_name

func _on_save_cancel() -> void:
	var dialog = get_node_or_null("SaveDialog")
	if dialog:
		dialog.visible = false

func _generate_json() -> String:
	var data = {}
	var grid = {}
	for key in grid_data:
		var entry = grid_data[key]
		grid[key] = {"tool": EditorTool.keys()[entry["tool"]], "variant": entry.get("variant", 0)}
	data["grid"] = grid
	data["width"] = level_width
	data["height"] = level_height
	return JSON.stringify(data, "\t")

func _on_clear_pressed() -> void:
	grid_data.clear()
	_refresh_objects()
	var status_label = get_node_or_null("StatusBar")
	if status_label:
		status_label.text = "已清空"

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
