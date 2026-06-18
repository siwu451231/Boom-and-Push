extends Node

signal level_completed
signal all_boxes_placed

var current_level: int = 1
var total_dests: int = 0
var activated_dests: int = 0
var is_custom_level: bool = false
var level_completed_flag: bool = false

var bomb_hud_layer: CanvasLayer = null
var bomb_hud_container: Control = null
var bomb_count_label: Label = null
var has_ever_picked_bomb: bool = false

func _ready() -> void:
	if get_tree().root.has_meta("start_level"):
		current_level = get_tree().root.get_meta("start_level")
		get_tree().root.remove_meta("start_level")
	check_level_ready()
	create_bomb_hud()

func refresh_level() -> void:
	level_completed_flag = false
	total_dests = 0
	activated_dests = 0
	if get_tree().root.has_meta("start_level"):
		current_level = get_tree().root.get_meta("start_level")
		get_tree().root.remove_meta("start_level")
	check_level_ready()

func create_bomb_hud() -> void:
	bomb_hud_layer = CanvasLayer.new()
	bomb_hud_layer.name = "BombHUDLayer"
	bomb_hud_layer.layer = 128
	
	bomb_hud_container = Control.new()
	bomb_hud_container.name = "BombHUD"
	bomb_hud_container.position = Vector2(750, 10)
	bomb_hud_container.size = Vector2(250, 120)
	bomb_hud_layer.add_child(bomb_hud_container)
	
	var hint_drop = Label.new()
	hint_drop.name = "HintDrop"
	hint_drop.text = "点击E：放下"
	hint_drop.position = Vector2(0, 0)
	hint_drop.size = Vector2(250, 30)
	hint_drop.add_theme_font_size_override("font_size", 20)
	hint_drop.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	bomb_hud_container.add_child(hint_drop)
	
	var hint_ignite = Label.new()
	hint_ignite.name = "HintIgnite"
	hint_ignite.text = "点击F：引爆"
	hint_ignite.position = Vector2(0, 30)
	hint_ignite.size = Vector2(250, 30)
	hint_ignite.add_theme_font_size_override("font_size", 20)
	hint_ignite.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	bomb_hud_container.add_child(hint_ignite)
	
	bomb_count_label = Label.new()
	bomb_count_label.name = "BombCount"
	bomb_count_label.text = "炸弹数量：0"
	bomb_count_label.position = Vector2(0, 70)
	bomb_count_label.size = Vector2(250, 30)
	bomb_count_label.add_theme_font_size_override("font_size", 20)
	bomb_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	bomb_hud_container.add_child(bomb_count_label)
	
	bomb_hud_container.visible = false
	
	var root = get_tree().root
	root.add_child.call_deferred(bomb_hud_layer)

func update_bomb_count(count: int) -> void:
	if count > 0:
		has_ever_picked_bomb = true
	
	if bomb_hud_container:
		bomb_hud_container.visible = has_ever_picked_bomb
		if bomb_count_label:
			bomb_count_label.text = "炸弹数量：" + str(count)

func _get_objects_node() -> Node:
	var node = get_node_or_null("/root/Lv" + str(current_level) + "/Objects")
	if node:
		return node
	node = get_node_or_null("/root/lv" + str(current_level) + "/Objects")
	if node:
		return node
	return get_node_or_null("/root/CustomLevel/Objects")

func check_level_ready() -> void:
	var objects_node = _get_objects_node()
	if objects_node:
		is_custom_level = false
		var root_name = objects_node.get_parent().name
		if str(root_name).begins_with("CustomLevel"):
			is_custom_level = true
		count_dests(objects_node)

func check_custom_level_ready() -> void:
	var objects_node = get_node_or_null("/root/CustomLevel/Objects")
	if objects_node:
		is_custom_level = true
		count_dests(objects_node)

func count_dests(parent_node: Node) -> void:
	total_dests = 0
	activated_dests = 0
	
	for child in parent_node.get_children():
		if child.has_method("check_box_on_dest"):
			total_dests += 1

	if total_dests == 0:
		print("No destination nodes found")

func update_game_state() -> void:
	if level_completed_flag:
		return
	
	var objects_node = _get_objects_node()
	if not objects_node:
		return
	
	total_dests = 0
	activated_dests = 0
	
	for child in objects_node.get_children():
		if child.has_method("check_box_on_dest"):
			total_dests += 1
			if child.check_box_on_dest():
				activated_dests += 1
	
	print("Activated: ", activated_dests, "/", total_dests)
	
	if total_dests > 0 and activated_dests == total_dests:
		level_completed_flag = true
		emit_signal("all_boxes_placed")
		emit_signal("level_completed")
		show_level_complete()

func show_level_complete() -> void:
	print("Level ", current_level, " completed!")
	
	if not is_custom_level:
		save_progress(current_level)
	
	var completion_label = Label.new()
	completion_label.text = "关卡完成!"
	completion_label.position = Vector2(400, 300)
	completion_label.size = Vector2(400, 100)
	completion_label.add_theme_font_size_override("font_size", 48)
	
	var root = get_tree().root
	root.add_child(completion_label)
	
	get_tree().create_timer(2.0).timeout.connect(func():
		completion_label.queue_free()
		load_next_level()
	)

func load_next_level() -> void:
	if is_custom_level:
		get_tree().root.set_meta("level_select_mode", "custom")
		get_tree().change_scene_to_file("res://scenes/level_select.tscn")
		return
	
	current_level += 1
	var level_path = "res://scenes/offical/lv_" + str(current_level) + ".tscn"
	
	if not FileAccess.file_exists(level_path):
		level_path = "res://scenes/offical/lv" + str(current_level) + ".tscn"
	
	if FileAccess.file_exists(level_path):
		print("Loading: ", level_path)
		get_tree().change_scene_to_file(level_path)
	else:
		print("All official levels completed! Returning to main menu.")
		show_game_complete()
		get_tree().create_timer(3.0).timeout.connect(func():
			get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
	)

func show_game_complete() -> void:
	var completion_label = Label.new()
	completion_label.text = "您已通关！"
	completion_label.position = Vector2(400, 300)
	completion_label.size = Vector2(400, 100)
	completion_label.add_theme_font_size_override("font_size", 48)
	completion_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	var root = get_tree().root
	root.add_child(completion_label)

func save_progress(level: int) -> void:
	var progress_file = "user://progress.json"
	var data = {"unlocked": 1, "completed": []}
	
	if FileAccess.file_exists(progress_file):
		var file = FileAccess.open(progress_file, FileAccess.READ)
		if file:
			var json = JSON.new()
			var error = json.parse(file.get_as_text())
			file.close()
			if error == OK:
				var parsed = json.get_data()
				if parsed is Dictionary:
					data = parsed
	
	if level not in data["completed"]:
		data["completed"].append(level)
	
	var next_level = level + 1
	if next_level > data["unlocked"]:
		data["unlocked"] = next_level
	
	var file = FileAccess.open(progress_file, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		file.close()

func reset_level() -> void:
	level_completed_flag = false
	activated_dests = 0
	var objects_node = _get_objects_node()
	
	if objects_node:
		for child in objects_node.get_children():
			if child.has_method("reset"):
				child.reset()
			if child.has_method("reset_position"):
				child.reset_position()
