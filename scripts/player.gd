extends "res://scripts/object.gd"

@export var move_speed: float = 200.0
@export var move_cooldown: float = 0.2

var is_moving: bool = false
var target_position: Vector2 = Vector2.ZERO
var current_direction: String = "down"
var last_move_time: float = 0.0

var bomb_count: int = 0
var bomb_scene: PackedScene = preload("res://scenes/objects/bomb.tscn")

var animated_sprite: AnimatedSprite2D

func _ready() -> void:
	object_type = ObjectType.PLAYER
	is_movable = true
	is_passable = false
	original_position = global_position
	animated_sprite = $AnimatedSprite2D
	_clamp_position()

func _process(delta: float) -> void:
	if is_moving:
		move_towards_target(delta)
	else:
		handle_input()
		check_bomb_pickup()
		handle_bomb_actions()
	_clamp_position()

func handle_input() -> void:
	var input_dir: Vector2 = Vector2.ZERO
	var now: float = Time.get_ticks_msec() / 1000.0
	
	if Input.is_action_pressed("ui_up") or Input.is_action_pressed("moveUp"):
		input_dir = Vector2.UP
		current_direction = "up"
	elif Input.is_action_pressed("ui_down") or Input.is_action_pressed("moveDown"):
		input_dir = Vector2.DOWN
		current_direction = "down"
	elif Input.is_action_pressed("ui_left") or Input.is_action_pressed("moveLeft"):
		input_dir = Vector2.LEFT
		current_direction = "left"
	elif Input.is_action_pressed("ui_right") or Input.is_action_pressed("moveRight"):
		input_dir = Vector2.RIGHT
		current_direction = "right"
	
	if input_dir != Vector2.ZERO:
		if now - last_move_time >= move_cooldown:
			try_move(input_dir)
			last_move_time = now

func try_move(direction: Vector2) -> void:
	var new_position: Vector2 = global_position + direction * move_distance
	
	if not _is_in_bounds(new_position):
		return
	
	if can_move_to_position(new_position):
		target_position = new_position
		is_moving = true
		play_animation()

func _is_in_bounds(pos: Vector2) -> bool:
	var viewport_size = get_viewport().get_visible_rect().size
	var half_cell = move_distance / 2
	return pos.x >= half_cell and pos.x <= viewport_size.x - half_cell and pos.y >= half_cell and pos.y <= viewport_size.y - half_cell

func _clamp_position() -> void:
	var viewport_size = get_viewport().get_visible_rect().size
	var half_cell = move_distance / 2
	global_position.x = clampf(global_position.x, half_cell, viewport_size.x - half_cell)
	global_position.y = clampf(global_position.y, half_cell, viewport_size.y - half_cell)

func can_move_to_position(pos: Vector2) -> bool:
	var parent = get_parent()
	if not parent:
		return true
	
	var hit_box: Node2D = null
	
	for child in parent.get_children():
		if child == self:
			continue
		
		if child.global_position.distance_to(pos) < move_distance - 1:
			if child.has_method("is_wall_block") and child.is_wall_block():
				return false
			elif child.has_method("process_move"):
				if hit_box == null:
					hit_box = child
				else:
					return false
	
	if hit_box:
		var box_new_pos = pos + (pos - global_position).normalized() * move_distance
		if can_box_move(box_new_pos):
			hit_box.process_move(box_new_pos)
		else:
			return false
	
	return true

func can_box_move(pos: Vector2) -> bool:
	var parent = get_parent()
	if not parent:
		return true
	
	for child in parent.get_children():
		if child.global_position.distance_to(pos) < move_distance - 1:
			if child.has_method("is_wall_block") and child.is_wall_block():
				return false
			elif child.has_method("process_move"):
				return false
	
	return true

func move_towards_target(delta: float) -> void:
	var direction: Vector2 = (target_position - global_position).normalized()
	var move_amount: Vector2 = direction * move_speed * delta
	
	global_position += move_amount
	
	if global_position.distance_to(target_position) < 5.0:
		global_position = target_position
		is_moving = false
		has_moved = true
		animated_sprite.stop()
		check_game_state()

func play_animation() -> void:
	var anim_name: String = ""
	
	match current_direction:
		"up": anim_name = "moveUp"
		"down": anim_name = "moveDown"
		"left": anim_name = "moveLeft"
		"right": anim_name = "moveRight"
	
	if anim_name != "" and animated_sprite.sprite_frames.has_animation(anim_name):
		animated_sprite.play(anim_name)

func check_game_state() -> void:
	var events_node = get_node_or_null("/root/Events")
	if events_node and events_node.has_method("update_game_state"):
		events_node.update_game_state()

func check_bomb_pickup() -> void:
	var parent = get_parent()
	if not parent:
		return
	
	for child in parent.get_children():
		if child.has_method("can_pickup") and child.can_pickup():
			if child.global_position.distance_to(global_position) < move_distance / 2:
				child.pickup()
				bomb_count += 1
				update_bomb_hud()

func handle_bomb_actions() -> void:
	if Input.is_action_just_pressed("putDown"):
		if pickup_nearby_placed_bomb():
			return
		if bomb_count > 0:
			place_bomb()
	
	if Input.is_action_just_pressed("ignite"):
		ignite_nearby_bomb()

func pickup_nearby_placed_bomb() -> bool:
	var parent = get_parent()
	if not parent:
		return false
	
	for child in parent.get_children():
		if child.has_method("can_pickup_placed") and child.can_pickup_placed():
			var dist = child.global_position.distance_to(global_position)
			if dist < move_distance * 1.5:
				child.pickup_placed()
				bomb_count += 1
				update_bomb_hud()
				return true
	return false

func place_bomb() -> void:
	var bomb = bomb_scene.instantiate()
	get_parent().add_child(bomb)
	bomb.place(global_position)
	# Bomb count is decremented when ignited, not when placed
	update_bomb_hud()

func ignite_nearby_bomb() -> void:
	var parent = get_parent()
	if not parent:
		return
	
	for child in parent.get_children():
		if child.has_method("can_ignite") and child.can_ignite():
			var dist = child.global_position.distance_to(global_position)
			if dist < move_distance * 1.5:
				child.ignite()
				return

func update_bomb_hud() -> void:
	var events_node = get_node_or_null("/root/Events")
	if events_node and events_node.has_method("update_bomb_count"):
		events_node.update_bomb_count(bomb_count)

func decrement_bomb() -> void:
	bomb_count -= 1
	update_bomb_hud()

func increment_bomb() -> void:
	bomb_count += 1
	update_bomb_hud()

func reset() -> void:
	bomb_count = 0
	update_bomb_hud()
