extends Control

enum SelectMode { OFFICIAL, CUSTOM }

var current_mode: SelectMode = SelectMode.OFFICIAL

var progress_file: String = "user://progress.json"
var unlocked_levels: int = 1
var completed_levels: Array = []

var official_levels: Array = [
	{"name": "lv_1", "label": "第 1 关", "path": "res://scenes/offical/lv_1.tscn", "num": 1},
	{"name": "lv_2", "label": "第 2 关", "path": "res://scenes/offical/lv_2.tscn", "num": 2},
	{"name": "lv_3", "label": "第 3 关", "path": "res://scenes/offical/lv_3.tscn", "num": 3},
	{"name": "lv_4", "label": "第 4 关", "path": "res://scenes/offical/lv_4.tscn", "num": 4},
	{"name": "lv_5", "label": "第 5 关", "path": "res://scenes/offical/lv_5.tscn", "num": 5},
	{"name": "lv_6", "label": "第 6 关", "path": "res://scenes/offical/lv_6.tscn", "num": 6},
	{"name": "lv_7", "label": "第 7 关", "path": "res://scenes/offical/lv_7.tscn", "num": 7},
	{"name": "lv_8", "label": "第 8 关", "path": "res://scenes/offical/lv_8.tscn", "num": 8},
	{"name": "lv_9", "label": "第 9 关", "path": "res://scenes/offical/lv_9.tscn", "num": 9},
	{"name": "lv_10", "label": "第 10 关", "path": "res://scenes/offical/lv_10.tscn", "num": 10},
	{"name": "lv_11", "label": "第 11 关", "path": "res://scenes/offical/lv_11.tscn", "num": 11},
	{"name": "lv_12", "label": "第 12 关", "path": "res://scenes/offical/lv_12.tscn", "num": 12},
	{"name": "lv_13", "label": "第 13 关", "path": "res://scenes/offical/lv_13.tscn", "num": 13},
	{"name": "lv_14", "label": "第 14 关", "path": "res://scenes/offical/lv_14.tscn", "num": 14},
	{"name": "lv_15", "label": "第 15 关", "path": "res://scenes/offical/lv_15.tscn", "num": 15},
	{"name": "lv_16", "label": "第 16 关", "path": "res://scenes/offical/lv_16.tscn", "num": 16},
	{"name": "lv_17", "label": "第 17 关", "path": "res://scenes/offical/lv_17.tscn", "num": 17},
	{"name": "lv_18", "label": "第 18 关", "path": "res://scenes/offical/lv_18.tscn", "num": 18},
	{"name": "lv_19", "label": "第 19 关", "path": "res://scenes/offical/lv_19.tscn", "num": 19},
	{"name": "lv_20", "label": "第 20 关", "path": "res://scenes/offical/lv_20.tscn", "num": 20},
]

var custom_levels: Array = []

func _ready() -> void:
	var mode_str = get_tree().root.get_meta("level_select_mode", "official")
	get_tree().root.remove_meta("level_select_mode")
	current_mode = SelectMode.CUSTOM if mode_str == "custom" else SelectMode.OFFICIAL
	load_progress()
	_update_title()
	_build_level_list()
	_connect_signals()

func load_progress() -> void:
	if FileAccess.file_exists(progress_file):
		var file = FileAccess.open(progress_file, FileAccess.READ)
		if file:
			var json = JSON.new()
			var error = json.parse(file.get_as_text())
			file.close()
			if error == OK:
				var data = json.get_data()
				if data is Dictionary:
					unlocked_levels = data.get("unlocked", 1)
					completed_levels = data.get("completed", [])
					if completed_levels is Array:
						pass
					else:
						completed_levels = []

func save_progress() -> void:
	var data = {
		"unlocked": unlocked_levels,
		"completed": completed_levels
	}
	var file = FileAccess.open(progress_file, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		file.close()

func set_mode(mode: SelectMode) -> void:
	current_mode = mode

func _update_title() -> void:
	var title = get_node_or_null("TitleLabel")
	if title:
		title.text = "自制关卡" if current_mode == SelectMode.CUSTOM else "选择关卡"

func _build_level_list() -> void:
	var container = get_node_or_null("ScrollContainer/LevelList")
	if not container:
		return
	
	for child in container.get_children():
		child.queue_free()
	
	if current_mode == SelectMode.OFFICIAL:
		_build_official_list(container)
	else:
		_build_custom_list(container)

func _build_official_list(container: VBoxContainer) -> void:
	for i in range(official_levels.size()):
		var level = official_levels[i]
		var btn = Button.new()
		btn.text = level["label"]
		btn.custom_minimum_size = Vector2(300, 50)
		btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		
		var is_unlocked: bool = level["num"] <= unlocked_levels
		var is_completed: bool = level["num"] in completed_levels
		
		if not is_unlocked:
			btn.disabled = true
			btn.modulate = Color(0.3, 0.3, 0.3, 0.5)
			btn.text = level["label"] + "  🔒"
		elif is_completed:
			btn.modulate = Color(0.5, 0.8, 0.5, 1.0)
			btn.text = level["label"] + "  ✅"
		else:
			btn.modulate = Color(1.0, 1.0, 1.0, 1.0)
		
		if is_unlocked:
			btn.pressed.connect(_on_official_level_pressed.bind(i))
		
		container.add_child(btn)

func _build_custom_list(container: VBoxContainer) -> void:
	custom_levels.clear()
	_scan_custom_levels()
	
	if custom_levels.is_empty():
		var label = Label.new()
		label.text = "还没有自制关卡\n请先在编辑器中创建并保存"
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.custom_minimum_size = Vector2(300, 100)
		container.add_child(label)
		return
	
	for i in range(custom_levels.size()):
		var level = custom_levels[i]
		var hbox = HBoxContainer.new()
		hbox.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		hbox.custom_minimum_size = Vector2(350, 50)
		
		var btn = Button.new()
		btn.text = level["label"]
		btn.custom_minimum_size = Vector2(250, 50)
		btn.pressed.connect(_on_custom_level_pressed.bind(i))
		hbox.add_child(btn)
		
		var del_btn = Button.new()
		del_btn.text = "删除"
		del_btn.custom_minimum_size = Vector2(80, 50)
		del_btn.pressed.connect(_on_custom_level_deleted.bind(i))
		hbox.add_child(del_btn)
		
		container.add_child(hbox)

func _scan_custom_levels() -> void:
	var regex = RegEx.new()
	regex.compile("\\.json$")
	
	var dir = DirAccess.open("user://")
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if not dir.current_is_dir() and regex.search(file_name):
				var label = file_name.replace(".json", "")
				custom_levels.append({
					"label": label,
					"file": "user://" + file_name
				})
			file_name = dir.get_next()
		dir.list_dir_end()

func _on_official_level_pressed(index: int) -> void:
	var level = official_levels[index]
	get_tree().root.set_meta("start_level", level["num"])
	get_tree().change_scene_to_file(level["path"])

func _on_custom_level_pressed(index: int) -> void:
	var level = custom_levels[index]
	get_tree().root.set_meta("custom_level_file", level["file"])
	get_tree().change_scene_to_file("res://scenes/custom/custom_level.tscn")

func _on_custom_level_deleted(index: int) -> void:
	var level = custom_levels[index]
	var file_path = level["file"]
	if FileAccess.file_exists(file_path):
		DirAccess.remove_absolute(file_path)
	_build_level_list()

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _connect_signals() -> void:
	var back_btn = get_node_or_null("ToolBar/BackButton")
	if back_btn:
		back_btn.pressed.connect(_on_back_pressed)