extends Control

var bgm_node: Node = null

func _ready() -> void:
	_start_bgm()

func _start_bgm() -> void:
	if get_tree().root.has_node("GlobalMusic"):
		return
	
	var bgm_scene = load("res://scenes/global_music.tscn")
	if bgm_scene:
		bgm_node = bgm_scene.instantiate()
		bgm_node.name = "GlobalMusic"
		get_tree().root.add_child(bgm_node)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/offical/lv_1.tscn")


func _on_choice_2_pressed() -> void:
	get_tree().root.set_meta("level_select_mode", "official")
	get_tree().change_scene_to_file("res://scenes/level_select.tscn")


func _on_exit_5_pressed() -> void:
	get_tree().quit()


func _on_mine_3_pressed() -> void:
	get_tree().root.set_meta("level_select_mode", "custom")
	get_tree().change_scene_to_file("res://scenes/level_select.tscn")


func _on_edit_4_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/custom/editor.tscn")


func _on_setting_6_pressed() -> void:
	pass # Replace with function body.
