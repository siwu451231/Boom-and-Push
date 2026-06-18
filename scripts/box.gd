extends "res://scripts/object.gd"

@export var move_speed: float = 200.0

var is_moving: bool = false
var target_position: Vector2 = Vector2.ZERO
var dest_node: Node2D = null

func _ready() -> void:
	object_type = ObjectType.BOX
	is_movable = true
	is_passable = false
	original_position = global_position
	
	find_matching_dest()

func find_matching_dest() -> void:
	var box_name = name
	var dest_name = box_name.replace("box", "dest")
	
	var parent = get_parent()
	if parent:
		dest_node = parent.get_node_or_null(dest_name)
		if dest_node:
			is_target = true

func process_move(new_pos: Vector2) -> void:
	target_position = new_pos
	is_moving = true

func _process(delta: float) -> void:
	if is_moving:
		move_towards_target(delta)

func move_towards_target(delta: float) -> void:
	var direction: Vector2 = (target_position - global_position).normalized()
	var move_amount: Vector2 = direction * move_speed * delta
	
	global_position += move_amount
	
	if global_position.distance_to(target_position) < 5.0:
		global_position = target_position
		is_moving = false
		has_moved = true
		update_box_state()

func update_box_state() -> void:
	if dest_node:
		var distance_to_dest = global_position.distance_to(dest_node.global_position)
		if distance_to_dest < move_distance / 2:
			object_type = ObjectType.BOX_ON_GOAL
		else:
			object_type = ObjectType.BOX

func is_on_dest() -> bool:
	return object_type == ObjectType.BOX_ON_GOAL

func reset_position() -> void:
	global_position = original_position
	has_moved = false
	object_type = ObjectType.BOX
