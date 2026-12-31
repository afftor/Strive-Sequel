extends Control

var target_node
var target_function
var metadata
var character
var position
signal dropped

func can_drop_data(position, data):
	#not "is class_slave": a mod rebuilds that class on a copy, and characters made before it fail "is"
	if data is Object and data.has_method("is_master"):
		return true
	elif data is Item || data is Dictionary:
		if character != null:
			return true
		else:
			return false

func drop_data(position, data):
	if data is Object and data.has_method("is_master"):
		if target_node != null && target_function != null:
			if metadata != null:
#				data.combat_position = metadata
				target_node.call(target_function, metadata, data)
			else:
				target_node.call(target_function, data)
			emit_signal("dropped")
#	elif data is Item:
#		if character != null:
#			target_node.use_item_on_character(character, data)
#			emit_signal("dropped")
#	elif data is Dictionary:
#		if character != null:
#			target_node.use_e_combat_skill(data.caster, character, data.skill)
#			#target_node.use_skill_explore(data.character, data.skill)
#			emit_signal("dropped")
