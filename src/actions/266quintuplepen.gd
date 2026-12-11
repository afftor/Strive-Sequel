extends "res://src/actions/265triplepen.gd"

func _init():
	code = 'quintuplepen'
	order = 10.02
	taker_parts_by_giver = ['vagina', 'anus', 'mouth', 'hand_left', 'hand_right']
	taker_skill = ['pussy', 'anal', 'oral', 'petting']
	consent_level = 45
	consent_taker = 6
	taker_sensitivity = 390

func requirements():
	return .requirements() && takers[0].limbs
