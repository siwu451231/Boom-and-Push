extends "res://scripts/object.gd"

enum BombState { ON_GROUND, IN_INVENTORY, PLACED }

var state: BombState = BombState.ON_GROUND
var animated_sprite: AnimatedSprite2D
var boom_scene: PackedScene = preload("res://scenes/boom.tscn")

func _ready() -> void:
	object_type = ObjectType.FLOOR
	is_movable = false
	is_passable = true
	animated_sprite = $AnimatedSprite2D
	if animated_sprite and animated_sprite.sprite_frames.has_animation("idle"):
		animated_sprite.play("idle")

func can_pickup() -> bool:
	return state == BombState.ON_GROUND

func can_pickup_placed() -> bool:
	return state == BombState.PLACED

func can_ignite() -> bool:
	return state == BombState.PLACED

func pickup() -> void:
	state = BombState.IN_INVENTORY
	hide()

func pickup_placed() -> void:
	state = BombState.IN_INVENTORY
	hide()
	var parent = get_parent()
	if parent:
		for child in parent.get_children():
			if child.has_method("increment_bomb"):
				child.increment_bomb()
				break

func place(pos: Vector2) -> void:
	state = BombState.PLACED
	global_position = pos
	show()
	if animated_sprite and animated_sprite.sprite_frames.has_animation("idle"):
		animated_sprite.play("idle")

func ignite() -> void:
	decrement_player_bomb_count()
	_play_boom_sound()
	if animated_sprite and animated_sprite.sprite_frames.has_animation("boom"):
		animated_sprite.sprite_frames.set_animation_loop("boom", false)
		animated_sprite.play("boom")
		await animated_sprite.animation_finished
		animated_sprite.stop()
	explode()

func _play_boom_sound() -> void:
	var boom = boom_scene.instantiate()
	boom.global_position = global_position
	boom.finished.connect(boom.queue_free)
	get_parent().add_child(boom)
	boom.play()

func decrement_player_bomb_count() -> void:
	var parent = get_parent()
	if not parent:
		return
	for child in parent.get_children():
		if child.has_method("decrement_bomb"):
			child.decrement_bomb()
			break

func explode() -> void:
	var directions = [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]
	var parent = get_parent()
	if not parent:
		queue_free()
		return
	
	for dir in directions:
		var check_pos = global_position + dir * move_distance
		for child in parent.get_children():
			if child.has_method("break_stone"):
				if child.global_position.distance_to(check_pos) < move_distance / 2:
					child.break_stone()
	
	queue_free()

func reset_position() -> void:
	if state == BombState.ON_GROUND:
		global_position = original_position
		has_moved = false
		show()
		if animated_sprite and animated_sprite.sprite_frames.has_animation("idle"):
			animated_sprite.play("idle")
	elif state == BombState.PLACED:
		queue_free()
