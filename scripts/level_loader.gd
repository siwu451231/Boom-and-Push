extends Control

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
var back_ground_scenes: Array[PackedScene] = [
	preload("res://scenes/objects/back_ground_1.tscn"),
	preload("res://scenes/objects/back_ground_2.tscn"),
]
var player_scene: PackedScene = preload("res://scenes/objects/player.tscn")
var stone_scene: PackedScene = preload("res://scenes/objects/stone.tscn")
var bomb_scene: PackedScene = preload("res://scenes/objects/bomb.tscn")

const GRID_SIZE: int = 64

func _ready() -> void:
	_create_back_button()
	var path = "user://custom_level.json"
	if get_tree().root.has_meta("custom_level_file"):
		path = get_tree().root.get_meta("custom_level_file")
		get_tree().root.remove_meta("custom_level_file")
	load_level(path)
	setup_events()

func _create_back_button() -> void:
	var btn = Button.new()
	btn.name = "BackButton"
	btn.text = "返回列表"
	btn.custom_minimum_size = Vector2(100, 36)
	btn.position = Vector2(10, 10)
	btn.pressed.connect(_on_back_pressed)
	add_child(btn)

func _on_back_pressed() -> void:
	get_tree().root.set_meta("level_select_mode", "custom")
	get_tree().change_scene_to_file("res://scenes/level_select.tscn")

func load_level(path: String) -> void:
	if not FileAccess.file_exists(path):
		return
	
	var file = FileAccess.open(path, FileAccess.READ)
	if not file:
		return
	
	var json_text = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var error = json.parse(json_text)
	if error != OK:
		return
	
	var data = json.get_data()
	if not data is Dictionary:
		return
	
	var objects = Node2D.new()
	objects.name = "Objects"
	add_child(objects)
	
	var back_ground = Node2D.new()
	back_ground.name = "BackGround"
	add_child(back_ground)
	move_child(back_ground, 0)
	
	var grid_data = data.get("grid", {})
	for pos_key in grid_data:
		var entry = grid_data[pos_key]
		var tool_name: String
		var variant: int = 0
		
		if entry is Dictionary:
			tool_name = entry.get("tool", "")
			variant = entry.get("variant", 0)
		else:
			tool_name = str(entry)
		
		var parts = pos_key.split(",")
		if parts.size() != 2:
			continue
		var x = int(parts[0])
		var y = int(parts[1])
		var world_pos = Vector2(x * GRID_SIZE + GRID_SIZE / 2, y * GRID_SIZE + GRID_SIZE / 2)
		
		var scene: PackedScene = null
		match tool_name:
			"WALL": scene = wall_scenes[variant % wall_scenes.size()]
			"BOX": scene = box_scenes[variant % box_scenes.size()]
			"GOAL": scene = goal_scenes[variant % goal_scenes.size()]
			"PLAYER": scene = player_scene
			"STONE": scene = stone_scene
			"BOMB": scene = bomb_scene
			"BACK_GROUND": scene = back_ground_scenes[variant % back_ground_scenes.size()]
		
		if scene:
			var instance = scene.instantiate()
			instance.global_position = world_pos
			if tool_name == "BACK_GROUND":
				instance.z_index = -1
				back_ground.add_child(instance)
			else:
				objects.add_child(instance)

func setup_events() -> void:
	var events_node = get_node_or_null("/root/Events")
	if not events_node:
		events_node = Node.new()
		events_node.name = "Events"
		get_tree().root.add_child(events_node)
		events_node.set_script.call_deferred(load("res://scripts/events.gd"))
	else:
		if events_node.has_method("refresh_level"):
			events_node.refresh_level()
	
	if events_node:
		call_deferred("_connect_events", events_node)

func _connect_events(events_node: Node) -> void:
	if events_node.has_method("update_game_state"):
		events_node.update_game_state()