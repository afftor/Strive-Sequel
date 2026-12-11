extends Control

var target_node
var target_function
var metadata

func can_drop_data(position, data):
	#not "is class_slave": a mod rebuilds that class on a copy, and characters made before it fail "is"
	if data is Object and data.has_method("is_master"):
		return true
	else:
		return false

func drop_data(position, data):
	data.combat_position = 0
	if target_node != null && target_function != null && !metadata is Dictionary:
		if metadata != null:
			target_node.call(target_function, metadata, data)
		else:
			target_node.call(target_function, data)
