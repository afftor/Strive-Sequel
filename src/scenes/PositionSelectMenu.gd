extends "res://src/scenes/ClosingPanel.gd"
# warning-ignore-all:return_value_discarded

#var active_location
var positiondict = {
	1 : "HBoxContainer/frontrow/1",
	2 : "HBoxContainer/frontrow/2",
	3 : "HBoxContainer/frontrow/3",
	4 : "HBoxContainer/backrow/4",
	5 : "HBoxContainer/backrow/5",
	6 : "HBoxContainer/backrow/6",
}

var pos_int
var group#dict: key - position (string), value - char's id
var confirm_call# = {target, method}
var allow_remote = false
var duel = false
var limit = 0
var group_fixed = false

signal group_changed

func _ready():
	$ConfirmButton.connect("pressed", self, "on_confirm")
	
	for i in positiondict:
		get_node(positiondict[i]).connect('pressed', self, 'selectfighter', [i])
	#so it works only for input_handler.get_spec_node() call
	if get_parent() == get_tree().get_root():
		input_handler.register_btn_source('pos_select_confirm', self, 'tut_get_ConfirmButton')

func tut_get_ConfirmButton():
	return $ConfirmButton

func open():#for default use
	set_duel(false)
	open_defined(input_handler.active_location.group)

func open_duel():
	set_duel(true)
	open_defined({})


func open_defined(new_group, con_target = null, con_method = null):
	group = new_group
	input_handler.active_location.group = group
	set_remote(variables.allow_remote_intereaction)
	set_limit(0)
	show()
	build_location_group()
	confirm_call = null
	if con_target != null:
		confirm_call = {
			target = con_target,
			method = con_method
		}



func selectfighter(position):
	pos_int = position
	var reqs
	if duel:
		reqs = [{code = 'is_master', check = true}]
	elif allow_remote:
		reqs = []
	else:
		reqs = [{code = 'is_at_location', value = input_handler.active_location.id, check = true}]
	input_handler.ShowSlaveSelectPanel(self, 'slave_position_selected', reqs, true)

func slave_position_selected(character):
	var pos = 'pos'+str(pos_int)
	if character == null:
		if group.has(pos):#removing old char
			if group_fixed:
				input_handler.SystemMessage(tr('PARTY_FIXED'))
				return
			ResourceScripts.game_party.characters[group[pos]].combat_position = 0
			group.erase(pos)
			build_location_group()
			emit_signal("group_changed")
		return
	if character.has_status('no_combat') and !duel:
		input_handler.SystemMessage(character.translate(tr('CHAR_NO_COMBAT')))
		return
	elif character.is_imprisoned() and !duel:
		input_handler.SystemMessage(character.translate(tr('MANSIONVIEW_ERR_IMPRISONED')))
		return
	elif !character.is_combatant():
		input_handler.SystemMessage(character.translate(tr('NO_FIGHT_LOW_OBED2'))) #2fix
		return
	var char_id = character.id
	var positiontakenby = null
	var oldheroposition = null
	if group.has(pos):
		var cur_char = ResourceScripts.game_party.characters[group[pos]]
		if allow_remote or cur_char.check_location(input_handler.active_location.id, true):
			positiontakenby = cur_char
	for i in group:
		if group[i] == char_id:
			if oldheroposition != null:
				print("error. Char double in PositionSelectMenu.gd")
			oldheroposition = i
	
	if oldheroposition == null:#adding new char to group
		if group_fixed:
			input_handler.SystemMessage(tr('PARTY_FIXED'))
			return
		if positiontakenby != null:#switching chars, old one goes out
			positiontakenby.combat_position = 0
		elif limit != 0 and group.size() >= limit:#increasing group size by adding new char
			input_handler.SystemMessage(tr('PARTY_LIMIT'))
			return
	else:#no new char in group
		if positiontakenby != null and oldheroposition != pos:#switching chars in group
			group[oldheroposition] = group[pos]
		else:#move char to another position
			group.erase(oldheroposition)
	
	group[pos] = char_id
	build_location_group()
	emit_signal("group_changed")


#A place keeps its group between visits, and leaving it by the map or a teleport takes nobody out
#of it, so it can still name people who are elsewhere by now. Only those standing here fight here -
#the same rule selectfighter offers candidates by.
func is_here(character):
	if allow_remote or duel:
		return true
	return character.check_location(input_handler.active_location.id, true)


func build_location_group():
	for i in positiondict:
		var position = 'pos'+str(i)
		var character
		var free_pos = false
		var position_node = get_node(positiondict[i])
		position_node.modulate.a = 1.0
		if group.has(position):
			character = ResourceScripts.game_party.characters.get(group[position])
			if character == null or !is_here(character):
				#combat_position is left alone: it is the slot they hold in the party where they are
				group.erase(position)
				free_pos = true
			elif !character.has_status('no_combat'):
				character.combat_position = i
				get_node(positiondict[i]+"/Image").texture = character.get_icon()
				get_node(positiondict[i]+"/Image").show()
				get_node(positiondict[i]+"/Image/hp").text = str(ceil(character.hp)) + '/' + str(ceil(character.get_stat('hpmax')))
				get_node(positiondict[i]+"/Image/mp").text = str(floor(character.mp)) + '/' + str(floor(character.get_stat('mpmax')))
			else:
				character.combat_position = 0
				group.erase(position)
				free_pos = true
		else:
			free_pos = true
		
		if free_pos:
			get_node(positiondict[i]+"/Image").texture = null
			get_node(positiondict[i]+"/Image").hide()
			if (limit != 0 and group.size() >= limit) or group_fixed:
				position_node.modulate.a = 0.0


func on_confirm():
	if confirm_call != null:
		confirm_call.target.call(confirm_call.method)
		return
	#by default
	start_event_combat()

func start_event_combat():
	# by default group must be input_handler.active_location.group
	if globals.check_location_group() == false:
		input_handler.SystemMessage(tr("SYSMESSAGEATLEAST1CHAR"))#)
		return
	hide()
	input_handler.get_spec_node(input_handler.NODE_DIALOGUE).close({finish_scene = false})
	if globals.current_enemy_group == 'random_local_group':
		globals.StartAreaCombat()
	else:
		globals.StartCombat(globals.current_enemy_group)

#for external tuneup, use after open_defined()
func strip_buttons():
	closebutton.queue_free()
	$ConfirmButton.queue_free()

func fix_group():
	group_fixed = true

func unfix_group():
	group_fixed = false

func set_remote(value):
	allow_remote = (value or variables.allow_remote_intereaction)

func set_duel(value):
	duel = value

func set_limit(new_limit):
	limit = new_limit
