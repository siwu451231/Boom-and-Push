extends "res://scripts/object.gd"

@export var is_activated: bool = false
@export var target_box_name: String = ""

func _ready():
	object_type = ObjectType.GOAL
	is_passable = true
	is_target = true
	
	if target_box_name == "":
		var clean_name = _get_clean_name(name)
		var num = clean_name.to_lower().replace("dest", "")
		target_box_name = "Box" + num
	
	print("Dest ", name, " initialized, target box: ", target_box_name)

func _get_clean_name(node_name: String) -> String:
	var at_pos = node_name.find("@")
	if at_pos != -1:
		var inner = node_name.substr(at_pos + 1)
		var end_at = inner.find("@")
		if end_at != -1:
			return inner.substr(0, end_at)
	return node_name

func check_box_on_dest():
	var parent = get_parent()
	if not parent:
		return false
	
	for child in parent.get_children():
		if child == self:
			continue
		
		if _node_name_matches(child.name, target_box_name):
			var distance = child.global_position.distance_to(global_position)
			print("Dest ", name, " checking ", child.name, " distance: ", distance)
			
			if distance < move_distance / 2:
				is_activated = true
				print("Dest ", name, " ACTIVATED!")
				return true
			else:
				is_activated = false
				return false
	
	is_activated = false
	return false

func _node_name_matches(actual_name: String, target_name: String) -> bool:
	if actual_name == target_name:
		return true
	var clean_name = actual_name
	var at_pos = clean_name.find("@")
	if at_pos != -1:
		clean_name = clean_name.substr(at_pos + 1)
		var end_at = clean_name.find("@")
		if end_at != -1:
			clean_name = clean_name.substr(0, end_at)
	return clean_name == target_name

func reset():
	is_activated = false
