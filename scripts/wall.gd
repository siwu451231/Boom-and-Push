extends "res://scripts/object.gd"

func _ready() -> void:
	object_type = ObjectType.WALL
	is_movable = false
	is_passable = false
	is_wall = true
