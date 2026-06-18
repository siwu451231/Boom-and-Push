extends Control

var events_node: Node = null

func _ready() -> void:
	_create_back_button()
	_ensure_bgm()
	setup_events()

func _ensure_bgm() -> void:
	if get_tree().root.has_node("GlobalMusic"):
		return
	
	var bgm_scene = load("res://scenes/global_music.tscn")
	if bgm_scene:
		var bgm_node = bgm_scene.instantiate()
		bgm_node.name = "GlobalMusic"
		get_tree().root.add_child(bgm_node)

func _create_back_button() -> void:
	var btn = Button.new()
	btn.name = "BackButton"
	btn.text = "返回菜单"
	btn.custom_minimum_size = Vector2(100, 36)
	btn.position = Vector2(10, 10)
	btn.pressed.connect(_on_back_pressed)
	add_child(btn)

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func setup_events() -> void:
	events_node = get_node_or_null("/root/Events")
	
	if not events_node:
		events_node = Node.new()
		events_node.name = "Events"
		get_tree().root.add_child(events_node)
		events_node.script = load("res://scripts/events.gd")
	else:
		if events_node.has_method("refresh_level"):
			events_node.refresh_level()
	
	if events_node:
		if not events_node.level_completed.is_connected(_on_level_completed):
			events_node.level_completed.connect(_on_level_completed)
		if not events_node.all_boxes_placed.is_connected(_on_all_boxes_placed):
			events_node.all_boxes_placed.connect(_on_all_boxes_placed)

func _on_level_completed() -> void:
	print("Game: Level completed signal received")

func _on_all_boxes_placed() -> void:
	print("Game: All boxes placed signal received")

func _process(delta: float) -> void:
	pass

func reset_current_level() -> void:
	if events_node and events_node.has_method("reset_level"):
		events_node.reset_level()

func get_current_level() -> int:
	if events_node:
		return events_node.current_level
	return 1
