extends Node2D

enum ObjectType {
	FLOOR,
	WALL,
	PLAYER,
	BOX,
	GOAL,
	BOX_ON_GOAL,
	PLAYER_ON_GOAL
}

@export var object_type: ObjectType = ObjectType.FLOOR
@export var is_movable: bool = false
@export var is_passable: bool = true
@export var is_target: bool = false
@export var is_wall: bool = false
@export var move_distance: float = 64.0

var original_position: Vector2 = Vector2.ZERO
var has_moved: bool = false

func _ready() -> void:
	original_position = global_position

func get_object_type_name() -> String:
	match object_type:
		ObjectType.FLOOR:
			return "floor"
		ObjectType.WALL:
			return "wall"
		ObjectType.PLAYER:
			return "player"
		ObjectType.BOX:
			return "box"
		ObjectType.GOAL:
			return "goal"
		ObjectType.BOX_ON_GOAL:
			return "box_on_goal"
		ObjectType.PLAYER_ON_GOAL:
			return "player_on_goal"
		_:
			return "unknown"

func is_wall_block() -> bool:
	return object_type == ObjectType.WALL or is_wall

func reset_position() -> void:
	global_position = original_position
	has_moved = false

func can_move_to(target_pos: Vector2) -> bool:
	if not is_movable:
		return false
	
	var area = get_world_2d().direct_space_state
	var query = PhysicsShapeQueryParameters2D.new()
	query.shape = CollisionShape2D.new().shape
	query.transform = Transform2D(0, target_pos)
	query.collision_mask = 1
	
	var results = area.intersect_shape(query)
	return results.empty()

func _on_body_entered(body: Node2D) -> void:
	pass

func _on_body_exited(body: Node2D) -> void:
	pass
