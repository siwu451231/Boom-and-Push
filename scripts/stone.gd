extends "res://scripts/object.gd"

var animated_sprite: AnimatedSprite2D

func _ready() -> void:
	object_type = ObjectType.WALL
	is_movable = false
	is_passable = false
	animated_sprite = $AnimatedSprite2D
	if animated_sprite and animated_sprite.sprite_frames.has_animation("idle"):
		animated_sprite.play("idle")

func break_stone() -> void:
	if animated_sprite and animated_sprite.sprite_frames.has_animation("break"):
		animated_sprite.sprite_frames.set_animation_loop("break", false)
		animated_sprite.play("break")
		await animated_sprite.animation_finished
		animated_sprite.stop()
	queue_free()

func reset_position() -> void:
	global_position = original_position
	has_moved = false
	if animated_sprite and animated_sprite.sprite_frames.has_animation("idle"):
		animated_sprite.play("idle")
