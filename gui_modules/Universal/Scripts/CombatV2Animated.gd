extends Control

#warning-ignore-all:return_value_discarded
# warning-ignore:unused_signal
var currentenemies
var area
var turns = 0
var global_turn = 0
var animationskip = false

var encountercode

var combatlog = ''

var instantanimation = null

var shotanimationarray = [] #supposedanimation = {code = 'code', runnext = false, delayuntilnext = 0}

var CombatAnimations = ResourceScripts.scriptdict.combat_animation.new()
var ActionQueue
var queue_script = preload("res://src/combat/action_queue.gd")
var popup_opened = null
#where the screen rests: every shake of it comes back here, not to a spot read while another shake had it moved
var rest_position = Vector2()

var debug = false

var combat_data = {}
var instant_mode = false #combat resolved without entering the battle
var allowaction = false
var highlightargets = false
var allowedtargets = {}
var turnorder = []
var next_turnorder = []
var current_turn_info = {}
var acted_chars = []
var last_order_id = -1
const turn_order_step = 54
const DISABLED_ICON_MATERIAL = preload("res://assets/sfx/bw_shader.tres")
const AURA_ICON_MATERIAL = preload("res://assets/book_shader.tres")
var fightover = false

var playergroup = {} #pos:hid
var enemygroup = {}
var currentactor

var summons = [] #pos
var dead_summons = [] #summons that died mid-fight - retired in FinishCombat, not here

var activeaction
var activeitem
var activecharacter
var customcursor = null

var autoskill = null
var autoskill_delay = 0
var autoskill_delay_rem = 0
var autoskill_times = 0
var autoskill_dummy

var enemypaneltextures = {
	normal = null,
	target = null,
}
var playerpaneltextures = {
	normal = null,
	target = null,
	disabled = null,
}
var battlefield = [] #hid/null
onready var battlefieldpositions = {1 : $Panel/PlayerGroup/Front/left, 2 : $Panel/PlayerGroup/Front/mid, 3 : $Panel/PlayerGroup/Front/right,
4 : $Panel/PlayerGroup/Back/left, 5 : $Panel/PlayerGroup/Back/mid, 6 : $Panel/PlayerGroup/Back/right,
7 : $Panel2/EnemyGroup/Front/left, 8 : $Panel2/EnemyGroup/Front/mid, 9 : $Panel2/EnemyGroup/Front/right,
10: $Panel2/EnemyGroup/Back/left, 11 : $Panel2/EnemyGroup/Back/mid, 12 : $Panel2/EnemyGroup/Back/right}
onready var battlefield_target_groups = {
	1 : {group = $Panel/PlayerGroup, line = $Panel/PlayerGroup/Front, row = $Panel/row1},
	2 : {group = $Panel/PlayerGroup, line = $Panel/PlayerGroup/Front, row = $Panel/row2},
	3 : {group = $Panel/PlayerGroup, line = $Panel/PlayerGroup/Front, row = $Panel/row3},
	4 : {group = $Panel/PlayerGroup, line = $Panel/PlayerGroup/Back, row = $Panel/row1},
	5 : {group = $Panel/PlayerGroup, line = $Panel/PlayerGroup/Back, row = $Panel/row2},
	6 : {group = $Panel/PlayerGroup, line = $Panel/PlayerGroup/Back, row = $Panel/row3},
	7 : {group = $Panel2/EnemyGroup, line = $Panel2/EnemyGroup/Front, row = $Panel2/row1},
	8 : {group = $Panel2/EnemyGroup, line = $Panel2/EnemyGroup/Front, row = $Panel2/row2},
	9 : {group = $Panel2/EnemyGroup, line = $Panel2/EnemyGroup/Front, row = $Panel2/row3},
	10 : {group = $Panel2/EnemyGroup, line = $Panel2/EnemyGroup/Back, row = $Panel2/row1},
	11 : {group = $Panel2/EnemyGroup, line = $Panel2/EnemyGroup/Back, row = $Panel2/row2},
	12 : {group = $Panel2/EnemyGroup, line = $Panel2/EnemyGroup/Back, row = $Panel2/row3},
}

var no_material_reward = false
var external_reward
var external_rewardchars
var only_show_mat_reward = false

var dummy = {
	triggered_effects = []
}

signal skill_use_finshed
signal rewards_anim_finished
signal combat_finished
signal combat_cleaned_up
signal turn_started

#var queue_size_max

onready var screen_block = $screen_block
onready var turnorder_cont = $Panel4/container

#Quitting mid-fight: the queue and its handlers hold each other (queuenode), so empty it or the pair outlives the node
func _notification(what):
	if what == NOTIFICATION_PREDELETE and ActionQueue != null:
		ActionQueue.force_clean()

func _ready():
	rest_position = rect_position
	if gui_controller.mansion != null:
		debug = gui_controller.mansion.in_test_mode
	autoskill_dummy = ResourceScripts.scriptdict.class_slave.new("combat_dummy")
	autoskill_dummy.position = 0
	autoskill_dummy.displaynode = ResourceScripts.scriptdict.fighternode.new()
	autoskill_dummy.displaynode.animation_node = CombatAnimations
	autoskill_dummy.displaynode.fighter = autoskill_dummy
	autoskill_dummy.npc_reference = 'combat_global'
	#test fix
	add_child(autoskill_dummy.displaynode)
	autoskill_dummy.displaynode.visible = false
	#----
	battlefield.resize(14)
	for i in range(1,13):
		battlefield[i] = null
	add_child(CombatAnimations)
	$ItemPanel/debugvictory.connect("pressed",self, 'cheatvictory')
	$Rewards/CloseButton.connect("pressed",self,'FinishCombat')
	$Menu/Items.connect("toggled", self, "open_items")
	$Menu/Run.connect("pressed", self, "run")
	#combat speed-up. The setting is the one the options panel writes, so the switch
	#here and the checkbox there are the same toggle seen from two places.
	$FastForward.pressed = input_handler.globalsettings.get("fast_combat", false)
	$FastForward.connect("toggled", self, "toggle_fast_combat")
	globals.connecttexttooltip($FastForward, tr("COMBATFASTFORWARDTOOLTIP"))
	$ItemPanel.hide()
	
	$Button.connect("pressed", self, "on_skillbook_click")
	$SkillBook.connect("closing", self, "RebuildSkillPanel")
	$SkillPanelRowSwitch/Up.connect("pressed", self, "change_skill_panel_row", [-1])
	$SkillPanelRowSwitch/Down.connect("pressed", self, "change_skill_panel_row", [1])
	
	for pos in battlefield_target_groups:
		var flip_val = (pos < 7)
		for node in battlefield_target_groups[pos].values():
			node.set_meta("anim_flip", flip_val)
	
	input_handler.register_btn_source('combat_close', self, 'tut_get_CloseButton')
	input_handler.register_btn_source('combat_rewards_signal', self, null, null, null, 'rewards_anim_finished')
	input_handler.register_btn_source('combat_turn_signal', self, null, null, null, 'turn_started')
	input_handler.register_btn_source('combat_finished_signal', self, null, null, null, 'combat_finished')
	input_handler.register_btn_source('combat_skill_1', self, 'tut_get_skill_bleed')
	input_handler.register_btn_source('combat_skill_2', self, 'tut_get_skill_shield')
	input_handler.register_btn_source('combat_enemy', self, 'tut_get_enemy')
	input_handler.register_btn_source('combat_ally', self, 'tut_get_master')

	if variables.anim_sandbox:
		var stand = load("res://src/combat/anim_sandbox.gd").new()
		add_child(stand)
		stand.setup(self)
	
#	queue_size_max = $Panel4/VBoxContainer.rect_size.x

func tut_get_CloseButton():
	return $Rewards/CloseButton
func tut_get_skill_bleed():
	return tut_get_skill('draw_blood')
func tut_get_skill_shield():
	return tut_get_skill('earth_shield')
func tut_get_skill(code):
	var res
	for btn in $SkillPanel.get_children():
		if btn.get_meta('skill', '') == code:
			res = btn
	if res == null:
		print("no skill for %s. Ignor this if debuging" % code)
		res = $SkillPanel.get_children()[0]
	return res
func tut_get_enemy():
	for i in range(7, 13):
		if battlefieldpositions[i].has_node('Character'):
			return battlefieldpositions[i].get_node('Character')
func tut_get_master():
	for i in range(1, 4):
		if battlefieldpositions[i].has_node('Character'):
			var chara = battlefieldpositions[i].get_node('Character')
			if chara.fighter.is_master():
				return chara

func on_skillbook_click():
	$SkillBook.activecharacter = activecharacter
	$SkillBook.toggle()
	RebuildSkillPanel()


#called by the hotkeys singleton while the combat context is the active one
func hotkey_action(code):
	if !allowaction:
		return false
	if code.begins_with('combat_skill_'):
		return use_skill_by_index(int(code.trim_prefix('combat_skill_')))
	match code:
		'combat_row_up':
			change_skill_panel_row(-1)
			return true
		'combat_row_down':
			change_skill_panel_row(1)
			return true
		'combat_skillbook':
			on_skillbook_click()
			return true
		'combat_items':
			if $Menu/Items.disabled: return false
			$Menu/Items.pressed = !$Menu/Items.pressed
			return true
		'combat_run':
			if $Menu/Run.disabled: return false
			run()
			return true
	return false


func use_skill_by_index(skill_index):
	if activecharacter == null:
		return false
	var src = activecharacter.skills.combat_skill_panel
	var offset = activecharacter.skills.get_combat_panel_row_offset()
	var pos = offset + skill_index
	if !src.has(pos):
		return false
	var skill = src[pos]
	var skill_data = Skilldata.get_template_combat(skill, activecharacter)
	if !activecharacter.can_use_skill(skill_data): return false
	#possible not reqired
	if !activecharacter.has_status('ignore_catalysts_for_%s' % skill):
		for i in skill_data.catalysts:
			if ResourceScripts.game_res.materials[i] < skill_data.catalysts[i]: return false
	if skill_data.charges > 0 and activecharacter.skills.combat_skill_charges.has(skill) and activecharacter.skills.combat_skill_charges[skill] >= skill_data.charges: return false
	SelectSkill(skill)
	return true


func run():
	defeat(true)


var norun_mode = false
func set_norun_mode(value):
	norun_mode = value


func open_items(pressed):
	$StatsPanel_v2.hide()
	$ItemPanel.visible = pressed


func cheatvictory():
	victory()
#	for i in enemygroup:
#		var tchar = characters_pool.get_char_by_id(enemygroup[i])
#		tchar.hp = 0
	#checkwinlose()


func reset_combat_data():
	combat_data.instawin = false
	combat_data.hpmod = 1.0
	combat_data.xp_mod = 1.0
	combat_data.enemy_stats_mod = 1.0


func start_combat(newplayergroup, newenemygroup, background, music = 'combattheme', t_combat_data = {}):
	reset_combat_data()
	for arg in combat_data:
		if t_combat_data.has(arg):
			combat_data[arg] = t_combat_data[arg]
	if combat_data.instawin or ResourceScripts.game_globals.skip_combat:
		resolve_without_combat(newplayergroup, newenemygroup)
		return
	ClearSkillPanel()
	ClearItemPanel()
	input_handler.ClearContainer(turnorder_cont)
	screen_block.hide()
	if images.backgrounds.has(background):
		$Background.texture = images.get_background(background)
	else:
		$Background.texture = images.get_background('dungeon')
	if music == "default":
		music = 'combattheme'
	no_material_reward = false
	only_show_mat_reward = false
	external_reward = null
	external_rewardchars = null
	hide()
	
	$ItemPanel/debugvictory.visible = OS.has_feature('editor')
	# if variables.combat_tests == false:
	# 	ResourceScripts.core_animations.BlackScreenTransition(0.5)
	# 	yield(get_tree().create_timer(0.5), 'timeout')
	input_handler.emit_signal("CombatStarted", encountercode)
	# input_handler.ActivateTutorial("combat")
	show()
	#the screen outlives the fight, so whatever moved or zoomed it in the last one must not carry over
	rect_position = rest_position
	rect_scale = Vector2(1, 1)
	input_handler.combat_node = self
	gui_controller.combat = self
	gui_controller.previous_screen = gui_controller.current_screen
	gui_controller.current_screen = self
	autoskill = null
	turns = 0
	global_turn = 0
	$Combatlog/RichTextLabel.clear()
	summons.clear()
	dead_summons.clear()
	enemygroup.clear()
	playergroup.clear()
	turnorder.clear()
	next_turnorder.clear()
	if music == 'combattheme':
		var temparray = ['battle1','battle2','battle3','battle4','arena_combat']
		music = temparray[randi()%temparray.size()]
	input_handler.SetMusic(music)
	fightover = false
	defeat_seq_run = false
	drop_orphan_panels() #whatever a teardown of an earlier fight failed to release
	$Rewards.visible = false
	allowaction = false
	$Button.disabled = true
	enemygroup = newenemygroup
	playergroup = newplayergroup
	for i in range(1,13):
		battlefield[i] = null
	buildenemygroup(enemygroup)
	buildplayergroup(playergroup)
	autoskill_dummy.is_active = true
	#victory()
	#start combat triggers
	CombatAnimations.force_end()
	ActionQueue = queue_script.new()
	ActionQueue.combatnode = self
	ActionQueue.animationnode = CombatAnimations
	for i in playergroup.values() + enemygroup.values():
		var tchar = characters_pool.get_char_by_id(i)
		tchar.process_event(variables.TR_COMBAT_S)
		ActionQueue.add_rebuildbuffs(tchar.displaynode)
	ActionQueue.add_start_combat()
	ActionQueue.invoke_resume()


#encounter won outside of combat (avoid/intimidate skills, events, skip_combat cheat)
#no battle is entered - enemies are only built to roll rewards, and just the rewards panel is shown
func resolve_without_combat(newplayergroup, newenemygroup):
	instant_mode = true
	no_material_reward = false
	only_show_mat_reward = false
	external_reward = null
	external_rewardchars = null
	turns = 0
	global_turn = 0
	fightover = true
	summons.clear()
	dead_summons.clear()
	enemygroup.clear()
	playergroup.clear()
	turnorder.clear()
	next_turnorder.clear()
	input_handler.emit_signal("CombatStarted", encountercode)
	input_handler.combat_node = self
	gui_controller.combat = self
	gui_controller.previous_screen = gui_controller.current_screen
	gui_controller.current_screen = self
	enemygroup = newenemygroup
	playergroup = newplayergroup
	buildenemygroup(enemygroup, true)
	buildplayergroup_headless(playergroup)
	#gives callers a frame to set external rewards, same as the yields inside victory() did
	yield(get_tree(), 'idle_frame')
	hide_combat_ui()
	show()
	input_handler.lock_input()
	emit_signal("combat_finished")
	give_rewards()


#hides everything but the rewards panel, so the screen behind (dungeon map) stays visible
var hidden_combat_ui = []
func hide_combat_ui():
	hidden_combat_ui.clear()
	for node in get_children():
		if node == $Rewards or !(node is CanvasItem):
			continue
		if node.visible:
			hidden_combat_ui.push_back(node)
			node.hide()


func restore_combat_ui():
	for node in hidden_combat_ui:
		if is_instance_valid(node):
			node.show()
	hidden_combat_ui.clear()


func buildplayergroup_headless(group):
	playergroup = {}
	for i in group:
		if int(i) > 6: break
		if group[i] == null:
			continue
		var fighter = ResourceScripts.game_party.characters[group[i]]
		fighter.combatgroup = 'ally'
		playergroup[int(i)] = fighter.id


func buildenemygroup(enemygroup, headless = false):
	for i in range(1,7):
		if enemygroup[i] != null:
			enemygroup[i+6] = enemygroup[i]
		enemygroup.erase(i)
	
	for i in enemygroup:
		if enemygroup[i] == 'boss':
			continue
		if enemygroup[i] == null:
			continue
		var tempname = enemygroup[i]
		var rare = false
		var mboss = false
		if tempname.ends_with('_rare'):
			tempname = tempname.trim_suffix('_rare')
			rare = true
		if tempname.ends_with('_miniboss'):
			tempname = tempname.trim_suffix('_miniboss')
			mboss = true
		var tchar = ResourceScripts.scriptdict.class_slave.new("combat_enemy")
		enemygroup[i] = characters_pool.add_char(tchar)
		tchar.generate_simple_fighter(tempname)
		tchar.combatgroup = 'enemy'
		tchar.position = i
		
		var mas_lv = 1
		#Mastery levels a monster gets are normally worth 2.5 of a player's, which is
		#fine while a rare rolls two or three of them. The tower hands out twenty to
		#forty-five, and none of what they grant is bounded by the depth caps the way
		#hp and armour are - so there a level is worth exactly what it is worth to a
		#character, and the tier alone carries the difficulty.
		var mas_mul = 2.5
		if globals.char_roll_data.diff == 'medium':
			mas_lv = globals.rng.randi_range(2, 3)
		if globals.char_roll_data.diff == 'hard':
			mas_lv = globals.rng.randi_range(4, 5)
		if globals.char_roll_data.diff == 'infinite':
			mas_mul = 1.0
			if globals.char_roll_data.lvl > 30:
				mas_lv = 8
			elif globals.char_roll_data.lvl > 20:
				mas_lv = 7
			elif globals.char_roll_data.lvl > 10:
				mas_lv = 6
#			else:
#				mas_lv = 1
		#2add
		var mas_arr = []
		if Enemydata.enemies[tempname].has('allowed_mastery'):
			mas_arr = Enemydata.enemies[tempname].allowed_mastery.duplicate()
		if rare:
#			tchar.add_rare_trait()
			tchar.roll_static_masteries(mas_arr, mas_lv, mas_mul)
		if mboss:
			tchar.tags.push_back("miniboss")
			tchar.add_trait('miniboss')
#			tchar.roll_static_masteries(mas_arr, mas_lv)
		tchar.add_trait('core_trait')
	
	for i in enemygroup:
		if enemygroup[i] == null:
			continue
		var tchar = characters_pool.get_char_by_id(enemygroup[i])
		for stat in ['hpmax', 'xpreward']:
			tchar.mul_stat(stat, combat_data.enemy_stats_mod)
		for stat in ['atk', 'matk', 'armor','mdef']:
			tchar.mul_stat(stat, min(combat_data.enemy_stats_mod, variables.survival_cap_main))
		for stat in ['hitrate', 'evasion']:
			tchar.mul_stat(stat, min(combat_data.enemy_stats_mod, variables.survival_cap_secondary))
		tchar.hp = tchar.get_stat("hpmax") * combat_data.hpmod
		tchar.mp = tchar.get_stat("mpmax")
		if headless:
			continue
		battlefield[int(i)] = enemygroup[i]
		make_fighter_panel(tchar, i)



func buildplayergroup(group):
	#to remake getting data from state
	#operating this data was remade
	playergroup = {}
	for i in group:
		if int(i) > 6: break
		if group[i] == null:
			continue
		playergroupcounter += 1
		var fighter = ResourceScripts.game_party.characters[group[i]]
		fighter.combatgroup = 'ally'
		battlefield[int(i)] = fighter.id
		playergroup[int(i)] = fighter.id #only change
		fighter.setup_etb()
	
	for i in playergroup:
		var fighter = characters_pool.get_char_by_id(playergroup[i])
		make_fighter_panel(fighter, i)
	fill_summons()


func fill_summons(): 
	for i in [4, 5, 6, 1, 2, 3]:
		if battlefield[i] == null: 
			continue
		var tchar = get_char_by_pos(i)
		for summon in Enemydata.summons:
			if tchar.has_status(summon):
				var data = Enemydata.summons[summon]
				var amount = 0.0
				for rec in data.amount:
					if rec is Dictionary:
						amount += tchar.get_stat(rec.stat) * rec.mod
					else:
						amount += rec
				amount = int(ceil(amount))
				for ii in range(amount):
					summon(data.summon, 6, 'ally')


func make_fighter_panel(fighter, spot):
	spot = int(spot)
	var container = battlefieldpositions[int(spot)]
	var panel = $Panel/PlayerGroup/Back/left/Template.duplicate()
	panel.visible = true
	panel.material = load("res://assets/sfx/BarrierShader.tres").duplicate()
	#panel.material = $Panel/PlayerGroup/Back/left/Template.material.duplicate()
	panel.get_node('border').material = $Panel/PlayerGroup/Back/left/Template.get_node('border').material.duplicate()
	fighter.displaynode = panel
	panel.name = 'Character'
	panel.set_script(ResourceScripts.scriptdict.fighternode)
	panel.position = int(spot)
	panel.animation_node = CombatAnimations
	CombatAnimations.connect('alleffectsfinished', panel, 'check_active')
	fighter.position = int(spot)
	panel.fighter = fighter
	panel.hp = fighter.hp
	panel.mp = fighter.mp
	panel.connect("signal_RMB", self, "ShowFighterStats")
	# panel.connect("signal_RMB_release", self, 'HideFighterStats')
	panel.connect("signal_LMB", self, 'FighterPress')
	panel.connect("mouse_entered", self, 'FighterMouseOver', [fighter.id])
	panel.connect("mouse_exited", self, 'FighterMouseOverFinish', [fighter.id])
	if variables.CombatAllyHpAlwaysVisible && fighter.combatgroup == 'ally':
		panel.get_node("bars/HP/hplabel").show()
		panel.get_node("bars/MP/mplabel").show()
	if fighter.combatgroup != 'ally':
		panel.get_node("bars/MP").visible = false
#	panel.set_meta('character',fighter)
	panel.get_node("Icon").texture = fighter.get_icon()
	panel.get_node('Icon').material = load("res://assets/sfx/bw_shader.tres").duplicate()
	panel.turn_overlay(false)
	panel.get_node("bars/HP").value = input_handler.calculatepercent(fighter.hp, fighter.get_stat('hpmax'))
	panel.get_node("bars/MP").value = input_handler.calculatepercent(fighter.mp, fighter.get_stat('mpmax'))
	panel.hp = fighter.hp
	panel.update_hp_label(fighter.hp, 100.0)
	panel.update_mp_label(fighter.mp, 100.0)
	if fighter.get_stat('mpmax') == 0:
		panel.get_node("bars/MP").value = 0
	panel.get_node("Label").text = fighter.get_short_name()
	if fighter.get_short_name().length() > 10:
		panel.get_node('Label').set("custom_fonts/font",load("res://MainFont_Small.tres"))
	container.add_child(panel)
	panel.rect_position = Vector2(0,0)
	#setuping target glowing
	var g_color;
	if spot < 7:
		g_color = Color(0.0, 1.0, 0.0, 0.0);
	else:
		g_color = Color(1.0, 0.0, 0.0, 0.0);
	panel.material.set_shader_param('modulate', g_color);
	panel.turn_overlay(false)
	panel.noq_rebuildbuffs()
	update_slot_frames()


#The empty slot frame shows from under a card while it floats, so an occupied
#slot hides it. Cards are destroyed from several places (a summon dying,
#transform_unit, the end of combat), so instead of tracking each one we just
#re-sync all twelve slots.
func update_slot_frames():
	for slot in battlefieldpositions.values():
		if slot.has_node('Frame'):
			slot.get_node('Frame').visible = !slot.has_node('Character')


func stop_floating():
	for slot in battlefieldpositions.values():
		if slot.has_node('Character'):
			slot.get_node('Character').set_floating(false)


#The combat screen is a singleton that every fight reuses, so a panel left in a slot is there for
#the rest of the session - and the next fight's panel lands beside it rather than replacing it.
func drop_orphan_panels():
	for slot in battlefieldpositions.values():
		for node in slot.get_children():
			if node.name.find('Character') == -1: #a second panel in a slot is named @Character@N
				continue
			var owner_fighter = node.get('fighter')
			if owner_fighter != null and owner_fighter.displaynode == node:
				owner_fighter.displaynode = null
			node.queue_free()


func checkdeaths():
#	var update_queue_needed = false
	for i in range(battlefield.size()):
		if battlefield[i] == null: 
			continue
		var tchar = get_char_by_pos(i)
		if tchar.defeated != true && tchar.hp <= 0:
			#tchar.displaynode.defeat()
			#tchar.death()
			tchar.defeated = true
			tchar.hp = 0
			input_handler.emit_signal('fighter_changed')
			combatlogadd(tr("LOG_COMBAT_DEFEATED") % tchar.get_short_name())
			for order_cont in [next_turnorder, turnorder]:
				for j in range(order_cont.size() - 1, -1, -1):
					if order_cont[j].pos == i:
						order_cont.remove(j)
			if summons.has(i):
#				tchar.displaynode.queue_free()
				tchar.displaynode.is_active = false
				dead_summons.push_back(tchar.id)
#				tchar.displaynode = null
#				tchar.is_active = false
				battlefield[i] = null
				if tchar.combatgroup == 'enemy':
					enemygroup.erase(i)
				else:
					playergroup.erase(i)
				summons.erase(i)
		elif tchar.has_status('mark_for_escape'):
			enemy_escape(tchar)
#	if update_queue_needed:
#		update_queue_asynch()#probaly should be updated only on select_actor


func enemy_escape(escaper):
	escaper.defeated = true
	escaper.hp = 0
	input_handler.emit_signal('fighter_changed')
	combatlogadd(tr("LOG_COMBAT_ENEMY_ESCAPED") % escaper.get_short_name())
	var i = escaper.position
#	var update_queue_needed = false
	for order_cont in [next_turnorder, turnorder]:
		for j in range(order_cont.size() - 1, -1, -1):
			if order_cont[j].pos == i:
				order_cont.remove(j)
	escaper.displaynode.is_active = false
#	escaper.displaynode = null
	escaper.is_active = false
	battlefield[i] = null
	enemygroup.erase(i)
	if summons.has(i):
		summons.erase(i)


var playergroupcounter = 0
func checkwinlose():
	#the sandbox lets fighters die so their death animation plays, then revives
	#them - combat itself must never end there
	if variables.anim_sandbox:
		return false
	if fightover == true:
		return true
	playergroupcounter = 0
	var enemygroupcounter = 0
	for i in range(battlefield.size()):
		if battlefield[i] == null:
			continue
		if get_char_by_pos(i).defeated or get_char_by_pos(i).has_status('non_win_con'):
			continue
		if i in range(1,7):
			playergroupcounter += 1
		else:
			enemygroupcounter += 1
	if playergroupcounter <= 0:
		ActionQueue.add_end_combat(false)
		if !ActionQueue.is_active:
			ActionQueue.invoke()
		return true
	elif enemygroupcounter <= 0:
		ActionQueue.add_end_combat(true)
		if !ActionQueue.is_active:
			ActionQueue.invoke()
		return true
	for i in range(battlefield.size()):
		if battlefield[i] == null:
			continue
		if get_char_by_pos(i).defeated:
			continue
	return false


func force_newturn():
	newturn()
	calculateorder()
	select_actor()


func select_actor():
	if !ActionQueue.is_empty():
		if !ActionQueue.is_active:
			ActionQueue.invoke()
		yield(ActionQueue, 'queue_empty')
	
	ActionQueue.reinit()
	ClearSkillTargets()
	ClearSkillPanel()
	ClearItemPanel()
	checkdeaths()
	if checkwinlose() == true:
		return
	var is_new_turn = false
	if turnorder.empty():
		#to test, maybe this is wrong decision
		newturn()
		calculateorder()
		is_new_turn = true
	else:
		acted_chars.push_back(current_turn_info)
		update_order()
	
	if !ActionQueue.is_empty():
		if !ActionQueue.is_active:
			ActionQueue.invoke()
		yield(ActionQueue, 'queue_empty')
	
	currentactor = turnorder[0].pos
	current_turn_info = turnorder.pop_front()
	update_queue_asynch(is_new_turn)
	#currentactor.update_timers()
	current_turn()


func current_turn(char_changed = true):
	if checkwinlose() == true:
		return
	update_slot_frames()
	emit_signal('turn_started')
	if currentactor <= 0:
		env_turn(char_changed)
	#in the sandbox an enemy is driven by hand just like an ally - no AI turn
	elif currentactor < 7 or variables.anim_sandbox:
		player_turn(char_changed)
	else:
		enemy_turn(char_changed)


func newturn():
	effects_pool.process_event(variables.TR_TURN_S)
	global_turn += 1
	for i in playergroup.values() + enemygroup.values():
		var tchar = characters_pool.get_char_by_id(i)
		tchar.process_event(variables.TR_TURN_S)
		tchar.displaynode.rebuildbuffs()
		#not sure about keeping all beyond - dis part, mb needs reworking
		var cooldowncleararray = []
		for k in tchar.skills.combat_cooldowns:
			if tchar.skills.combat_cooldowns[k] < 0: continue
			tchar.skills.combat_cooldowns[k] -= 1
			if tchar.skills.combat_cooldowns[k] <= 0:
				cooldowncleararray.append(k)
		for k in cooldowncleararray:
			tchar.skills.combat_cooldowns.erase(k)
		tchar.set_stat('counterattacks', tchar.get_stat('counterattacks_max'))
	acted_chars.clear()


func calculateorder():
	turnorder = next_turnorder
	next_turnorder = []
	var order_conts
	if turnorder.empty():
		order_conts = [turnorder, next_turnorder]
	else:
		order_conts = [next_turnorder]
	for order_cont in order_conts:
		if autoskill != null:
			order_cont.append({pos = 0, speed = 100, id = make_order_id(), autoskill = true})
		for pos in playergroup.keys() + enemygroup.keys():
			var tchar = get_char_by_pos(pos)
			if tchar.defeated == true:
				continue
			for i in range(tchar.get_stat('speed').size()):
				var dice = randf() * 5
				order_cont.append({speed = i + dice, dice = dice, pos = pos, id = make_order_id()})
	update_order()


func add_char_to_order(tchar):
	var speed_list = tchar.get_stat('speed')
	for i in range(speed_list.size()):
		var dice = randf() * 5
		next_turnorder.append({speed = speed_list[i] + dice, dice = dice, pos = tchar.position, id = make_order_id()})


func update_order():
#	for order_cont in [turnorder, next_turnorder]:
	var list_by_pos = {}
	var acted_by_pos = {}
	for i in range(acted_chars.size()):
		var entry = acted_chars[i]
		if entry.pos == 0: 
			continue
		if !acted_by_pos.has(entry.pos):
			acted_by_pos[entry.pos] = 0
		acted_by_pos[entry.pos] += 1
	for i in range(turnorder.size()):
		var entry = turnorder[i]
		if entry.pos == 0: 
			continue
		if !list_by_pos.has(entry.pos):
			list_by_pos[entry.pos] = []
		list_by_pos[entry.pos].append(i)
	
	for pos in list_by_pos:
		var tchar = get_char_by_pos(pos)
		if tchar.defeated == true: 
			continue
		var cur_list = list_by_pos[pos]
		var speed_list = tchar.get_stat('speed')
		var acted = 0
		if acted_by_pos.has(pos):
			acted = acted_by_pos[pos]
		for i in range(speed_list.size()):
			if i >= acted + cur_list.size():
				var dice = randf() * 5
				turnorder.append({speed = speed_list[i] + dice, dice = dice, pos = pos, id = make_order_id()})
			elif i >= acted:
				var entry = turnorder[cur_list[i - acted]]
				entry.speed = speed_list[i] + entry.dice
		if acted >= speed_list.size():
			for i in range(cur_list.size()):
				var entry = turnorder[cur_list[i]]
				entry.id = null
		elif acted + cur_list.size() > speed_list.size():
			for i in range(speed_list.size(), acted + cur_list.size()):
				var entry = turnorder[cur_list[i - acted]]
				entry.id = null
	for i in range(turnorder.size() - 1, -1, -1):
		if turnorder[i].id == null:
			turnorder.remove(i)
	
	turnorder.sort_custom(self, 'speedsort')
	
	list_by_pos.clear()
	for i in range(next_turnorder.size()):
		var entry = next_turnorder[i]
		if entry.pos == 0: 
			continue
		if !list_by_pos.has(entry.pos):
			list_by_pos[entry.pos] = []
		list_by_pos[entry.pos].append(i)
	
	for pos in list_by_pos:
		var tchar = get_char_by_pos(pos)
		if tchar.defeated == true: 
			continue
		var cur_list = list_by_pos[pos]
		var speed_list = tchar.get_stat('speed')
		for i in range(speed_list.size()):
			if cur_list.size() < i + 1:
				var dice = randf() * 5
				next_turnorder.append({speed = speed_list[i] + dice, dice = dice, pos = pos, id = make_order_id()})
			else:
				var entry = next_turnorder[cur_list[i]]
				entry.speed = speed_list[i] + entry.dice
		if cur_list.size() > speed_list.size():
			for i in range(speed_list.size(), cur_list.size()):
				var entry = next_turnorder[cur_list[i]]
				entry.id = null
	for i in range(next_turnorder.size() - 1, -1, -1):
		if next_turnorder[i].id == null:
			next_turnorder.remove(i)
	
	next_turnorder.sort_custom(self, 'speedsort')


func speedsort(first, second):
	return first.speed > second.speed


#A fighter with nothing legal to do would otherwise sit on its turn forever: the player screen
#waits for a click every button refuses, and an AI turn never gets around to select_actor.
#Passing the turn is what the !can_act() branches already do.
func pass_turn(fighter):
	fighter.process_event(variables.TR_TURN_F)
	effects_pool.process_event(variables.TR_TURN_F, fighter)
	if fighter.displaynode != null and is_instance_valid(fighter.displaynode):
		fighter.displaynode.rebuildbuffs()
	call_deferred('select_actor')


#Every character built through create() knows 'attack', which carries disable_immunity and so
#survives disarm, and setup_skills() hands simple fighters the same fallback. An empty result
#here therefore means a broken skill list, not an ordinary disable - pass the turn rather than
#hang on it.
func has_usable_skill(fighter):
	for s in fighter.get_combat_skills():
		if fighter.can_use_skill(Skilldata.get_template_combat(s, fighter)):
			return true
	return false


func player_turn(char_changed = true):
	var pos = currentactor
	# battlefieldpositions[pos].get_node("Character/Active").show()
	for position in battlefieldpositions.values():
		if position.get_node_or_null("Character"):
			position.get_node("Character/Active").visible = battlefieldpositions[pos] == position
			#floating goes on further down, once the turn actually waits on the player
			position.get_node("Character").set_floating(false)
	turns += 1
	var selected_character = get_char_by_pos(pos)
	activecharacter = selected_character
	#selected_character.update_timers()
	if char_changed:
		selected_character.process_event(variables.TR_TURN_GET)
		effects_pool.process_event(variables.TR_TURN_GET, selected_character)
	if !ActionQueue.is_empty():
		if !ActionQueue.is_active:
			ActionQueue.invoke()
		yield(ActionQueue, 'queue_empty')
	selected_character.displaynode.rebuildbuffs()
	CombatAnimations.check_start()
#	$Panel3.texture = load("res://assets/Textures_v2/BATTLE/Panels/panel_battle_nameturn_l.png")
#	$Panel3/Label.text = selected_character.get_short_name()
	if CombatAnimations.is_busy: 
		yield(CombatAnimations, 'alleffectsfinished')
	turns += 1
	if !selected_character.can_act():
		#combatlogadd("%s cannot act" % selected_character.name)
		selected_character.process_event(variables.TR_TURN_F)
		effects_pool.process_event(variables.TR_TURN_F, selected_character)
		selected_character.displaynode.rebuildbuffs()
		call_deferred('select_actor')
		return

	if !has_usable_skill(selected_character):
		print('warning - %s has no usable combat skill, passing the turn' % selected_character.get_short_name())
		pass_turn(selected_character)
		return
	if selected_character.has_status('confuse'):
		activeaction = selected_character.get_skill_by_tag('basic')
		var activeaction_data = Skilldata.get_template_combat(activeaction, selected_character)
		UpdateSkillTargets(selected_character, activeaction_data, true)
		var targ = get_random_target()
		use_skill(activeaction, selected_character, targ)
		return
	if selected_character.has_status('taunt_hard'):
		var tchar = characters_pool.get_char_by_id(selected_character.get_stat('taunt'))
#		selected_character.taunt = null
		if can_be_taunted(selected_character, tchar):
			use_skill(selected_character.get_skill_by_tag('basic'), selected_character, tchar)
			return
		else:
			selected_character.process_event(variables.TR_TAUNT_FAIL)
	CombatAnimations.check_start()
	if CombatAnimations.is_busy: 
		yield(CombatAnimations, 'alleffectsfinished')
	$Panel3.visible = true
	$Menu/Run.disabled = norun_mode
	#allowaction = true
	RebuildSkillPanel()
	RebuildItemPanel()
	SelectSkill(selected_character.selectedskill)
	#Only now does the turn stand still and wait for a decision. Before this point
	#the start-of-turn effects were running, and floating would have fought their
	#animations over the same rect_position.
	if selected_character.displaynode != null:
		selected_character.displaynode.set_floating(true)



func enemy_turn(char_changed = true):
	var pos = currentactor
	for position in battlefieldpositions.values():
		if position.get_node_or_null("Character"):
			position.get_node("Character/Active").visible = battlefieldpositions[pos] == position
			#allies only - an enemy turn waits for nothing, so there is nothing to mark
			position.get_node("Character").set_floating(false)
	$Menu/Run.disabled = true
	turns += 1
	var fighter = get_char_by_pos(pos)
	$Panel3.visible = false
#	$Panel3.texture = load("res://assets/Textures_v2/BATTLE/Panels/panel_battle_nameturn_r.png")
#	$Panel3/Label.text = fighter.get_short_name()
	#fighter.update_timers()
	if char_changed:
		fighter.process_event(variables.TR_TURN_GET)
		effects_pool.process_event(variables.TR_TURN_GET, fighter)
	if !ActionQueue.is_empty():
		if !ActionQueue.is_active:
			ActionQueue.invoke()
		yield(ActionQueue, 'queue_empty')
	fighter.displaynode.rebuildbuffs()
	CombatAnimations.check_start()
	if CombatAnimations.is_busy: 
		yield(CombatAnimations, 'alleffectsfinished')
	if !fighter.can_act():
		#combatlogadd("%s cannot act" % fighter.name)
		fighter.process_event(variables.TR_TURN_F)
		effects_pool.process_event(variables.TR_TURN_F, fighter)
		fighter.displaynode.rebuildbuffs() #I got error here once @SphinxKingStone
		call_deferred('select_actor')
		return
	#Selecting active skill
	
	Highlight(pos, 'enemy')
	
	turns += 1
	#_get_action answers null when even the basic attack is blocked - feeding that to
	#_get_target would index skill_targets with null, and returning outright would leave the
	#fight standing on this fighter's turn with nothing left to move it on.
	var castskill = fighter.ai._get_action()
	var target = null
	if castskill != null:
		target = fighter.ai._get_target(castskill)
	if target == null:
		castskill = fighter.ai._get_action(true)
		if castskill != null:
			target = fighter.ai._get_target(castskill)
	if target == null:
		if !checkwinlose():
			print("AI ERROR")
			pass_turn(fighter)
		return
	target = get_char_by_pos(target)

	if fighter.has_status('confuse'):
		castskill = fighter.get_skill_by_tag('basic')
		activeaction = castskill
		var activeaction_data = Skilldata.get_template_combat(activeaction, fighter)
		UpdateSkillTargets(fighter, activeaction_data, true)
		target = get_random_target()
	if fighter.has_status('taunt_hard'):
		var targ = characters_pool.get_char_by_id(fighter.get_stat('taunt'))
#		fighter.taunt = null
		if can_be_taunted(fighter, targ):
			target = targ;
			castskill = fighter.get_skill_by_tag('basic')
		else:
			fighter.process_event(variables.TR_TAUNT_FAIL)
	if target == null:
		print(fighter.get_short_name(), ' no target found')
		return
	use_skill(castskill, fighter, target)



func env_turn(char_changed = true):
	if autoskill == null: 
		call_deferred('select_actor')
		return
	if autoskill_delay_rem <= 0:
		autoskill_delay_rem = autoskill_delay
		turns += 1
		activecharacter = autoskill_dummy
		autoskill_times -= 1
		use_skill(autoskill, autoskill_dummy, get_proper_target_for_autoskill(), variables.SKILL_AUTO)
		if autoskill_times == 0: 
			autoskill = null
			for i in range (next_turnorder.size()):
				if next_turnorder[i].has('autoskill'):
					next_turnorder.remove(i)
					break
		CombatAnimations.check_start()
		if CombatAnimations.is_busy: 
			yield(CombatAnimations, 'alleffectsfinished')
	else:
		autoskill_delay_rem -= 1


#rangetypes melee, any, backmelee

func UpdateSkillTargets(caster, skill, glow_skip = false, ignore_stealth = false):
#	var skill = Skilldata.get_template(activeaction, caster)
	var fighter = caster
	var targetgroups = skill.target
	var rangetype = skill.target_range
	ClearSkillTargets()

	for i in $SkillPanel.get_children() + $ItemPanel/ScrollContainer/GridContainer.get_children():
		if i.has_meta('skill'):
			i.pressed = i.get_meta('skill') == skill.code

	#not sure if this is correct
	if rangetype == 'weapon': rangetype = fighter.get_weapon_range()
	highlightargets = true
	allowedtargets.clear()
	allowedtargets = {ally = [], enemy = []}

	#assuming no player skills are battlefield-scale
	if targetgroups == 'enemy' or targetgroups == 'all':
		var t_targets
		if rangetype == 'any': t_targets = get_enemy_targets_all(fighter, ignore_stealth)
		if rangetype == 'melee': t_targets = get_enemy_targets_melee(fighter, ignore_stealth)
		for t in t_targets:
			if skill.has('targetreqs') and !t.checkreqs(skill.targetreqs):
				continue
#			if !t.can_be_damaged(skill): 
#				continue
			allowedtargets.enemy.push_back(t.position)
	if targetgroups == 'ally' or targetgroups == 'all':
		var t_targets = get_allied_targets(fighter)
		if rangetype == 'dead':
			t_targets = get_allied_targets(fighter, true)
		for t in t_targets:
			if rangetype == 'not_caster' and t.id == caster.id:
				continue
			if skill.has('targetreqs') and !t.checkreqs(skill.targetreqs):
				continue
			allowedtargets.ally.push_back(t.position)
	if targetgroups == 'self':
		if skill.has('targetreqs'):
			if fighter.checkreqs(skill.targetreqs):
				allowedtargets.ally.append(int(fighter.position))
		else:
			allowedtargets.ally.append(int(fighter.position))
	if caster.is_support_self_only(skill):
		allowedtargets.enemy.clear()
		var own = []
		for pos in allowedtargets.ally:
			if pos == caster.position:
				own.push_back(pos)
		allowedtargets.ally = own

	if glow_skip: return

	Highlight(currentactor,'selected')
	Off_Target_Glow();
	for f in allowedtargets.enemy:
		Target_Glow(f);
	for f in allowedtargets.ally:
		Target_Glow(f);


func ClearSkillTargets():
	for pos in range(battlefield.size()):
		if battlefield[pos] == null: continue
		if get_char_by_pos(pos).displaynode == null: continue #this check obviosly covers some bug still needed to be found and fixen
		StopHighlight(pos)


func FindFighterRow(fighter):
	var pos = fighter.position
	if pos in range(4,7) || pos in range(10,13):
		pos = 'backrow'
	else:
		pos = 'frontrow'
	return pos


func CheckMeleeRange(group, hide_ignore = false): #Check if group front row is still in place
	var rval = false
	var counter = 0
	#reqires adding hide checks
	match group:
		'enemy':
			for pos in range(7,10):
				if battlefield[pos] == null:
					continue
				var tchar = get_char_by_pos(pos)
				if tchar.defeated == true: 
					continue
#				if tchar.has_status('hide') and !hide_ignore: continue
				counter += 1
		'ally':
			for pos in range(1,4):
				if battlefield[pos] == null:
					continue
				var tchar = get_char_by_pos(pos)
				if tchar.defeated == true: 
					continue
#				if tchar.has_status('hide') and !hide_ignore: continue
				counter += 1
	if counter > 0: rval = true
	return rval


func can_be_taunted(caster, target):
	if target.defeated: return false
	match target.combatgroup:
		'ally':
			if target.position < 4: return true
			if !CheckMeleeRange('ally'): return true
		'enemy':
			if target.position < 10: return true
			if !CheckMeleeRange('enemy'): return true
	var s_code = caster.get_skill_by_tag('basic')
	var skill = Skilldata.get_template_combat(s_code, caster)
	return (skill.target_range == 'any')



func setup_autoskill(data, person):
	var update = false
	if autoskill != null:
		update = true
	autoskill = data.skill
	if data.has('delay'):
		autoskill_delay = data.delay
	else:
		autoskill_delay = 0
	autoskill_delay_rem = autoskill_delay
	if data.has('number'):
		autoskill_times = data.number
	else:
		autoskill_times = -1
	autoskill_dummy.combatgroup = "_" + person.combatgroup
	autoskill_dummy.set_stat('atk', person.get_stat('atk'))
	autoskill_dummy.set_stat('matk', person.get_stat('matk'))
	if !update:
		next_turnorder.append({pos = 0, speed = 100, id = make_order_id(), autoskill = true})


var fighterhighlighted = false
func FighterShowStats(fighter):
	var panel = fighter.displaynode
	if panel == null:
		return
	panel.get_node("bars/HP/hplabel").show()
	panel.get_node("bars/MP/mplabel").show()
	
	$StatsPanelLeft.fill(fighter)
	$StatsPanelRight.fill(fighter)


func FighterMouseOver(id, no_press = false):
	var fighter = characters_pool.get_char_by_id(id)
	FighterShowStats(fighter)
	$StatsPanelLeft.visible = fighter.combatgroup != 'enemy'
	$StatsPanelRight.visible = fighter.combatgroup == 'enemy'
	if allowaction == true && no_press == false && (allowedtargets.enemy.has(fighter.position) || allowedtargets.ally.has(fighter.position)):
		if customcursor != null:
			Input.set_custom_mouse_cursor(images.cursors[customcursor])
		elif fighter.combatgroup == 'enemy':
			Input.set_custom_mouse_cursor(images.cursors.attack)
		else:
			Input.set_custom_mouse_cursor(images.cursors.support)
		var cur_targets = [];
		cur_targets = CalculateTargets(Skilldata.get_template_combat(activeaction, activecharacter), fighter);
		Stop_Target_Glow();
		for c in cur_targets:
			Target_eff_Glow(c.position);
	elif no_press:
		Stop_Target_Glow()
		Target_Glow(fighter.position)


func FighterMouseOverFinish(id):
	var fighter = characters_pool.get_char_by_id(id)
	fighterhighlighted = false
	$StatsPanelRight.visible = false
	$StatsPanelLeft.visible = false
	#The card can be gone by the time the cursor leaves it - a fighter that died under the mouse
	#has its displaynode cleared, and the pool no longer answers for a summon that was retired.
	#Everything below still has to run: this is where the cursor and the target glow are put back.
	var panel = null
	if fighter != null:
		panel = fighter.displaynode
	if panel != null and (variables.CombatAllyHpAlwaysVisible == false || fighter.combatgroup == 'enemy'):
		panel.get_node("bars/HP/hplabel").hide()
		panel.get_node("bars/MP/mplabel").hide()
	Input.set_custom_mouse_cursor(images.cursors.default)
	if !allowaction: return
	Stop_Target_Glow()
	for f in allowedtargets.enemy:
		Target_Glow(f)
	for f in allowedtargets.ally:
		Target_Glow(f)


func ShowFighterStats(id):
	var fighter = characters_pool.get_char_by_id(id)
	$ItemPanel.hide()
	$Menu/Items.pressed = false
	if fightover == true:
		return
	$StatsPanel_v2.show()
	$StatsPanel_v2.open(fighter)


func HideFighterStats():
	$StatsPanel_v2.hide()


func FighterPress(pos):
	#in the sandbox a click on a card only picks caster and target - the panel
	#drives what gets cast, so a click must never fire a skill by itself
	if variables.anim_sandbox:
		return
	if allowaction == false || (!allowedtargets.enemy.has(pos) && !allowedtargets.ally.has(pos)):
		return
	ClearSkillTargets()
	ClearItemPanel()
	ClearSkillPanel()
	use_skill(activeaction, activecharacter, get_char_by_pos(pos))


func transform_unit(position, id):
	var combatgroup = 'enemy'
	if position < 7:
		print('warning - transforming player character, may be error')
		combatgroup = 'ally'
	var ch_id = battlefield[position]
	if ch_id == null:
		print('error - transforming wrong position')
		return
	
	var tchar = characters_pool.get_char_by_id(ch_id)
	tchar.displaynode.name = 'temp'
	tchar.displaynode.queue_free()
	tchar.displaynode = null
	tchar.is_active = false
	battlefield[position] = null
	if tchar.combatgroup == 'enemy':
		enemygroup.erase(position)
	else:
		playergroup.erase(position)
	for order_cont in [next_turnorder, turnorder]:
		for j in range(order_cont.size() - 1, -1, -1):
			if order_cont[j].pos == position:
				order_cont.remove(j)
	
	tchar = ResourceScripts.scriptdict.class_slave.new("combat_transform");
#	tchar.createfromenemy(montype);
	match combatgroup:
		'enemy':
			tchar.generate_simple_fighter(id)
			tchar.combatgroup = 'enemy'
			enemygroup[position] = characters_pool.add_char(tchar)
			battlefield[position] = enemygroup[position]
		'ally':
			tchar.generate_simple_fighter(id, false)
			tchar.combatgroup = 'ally'
			playergroup[position] = characters_pool.add_char(tchar)
			battlefield[position] = playergroup[position]
			tchar.selectedskill = tchar.get_skill_by_tag('basic')
	tchar.position = position
	tchar.hp = tchar.get_stat("hpmax")
	tchar.mp = tchar.get_stat("mpmax")
	tchar.add_trait('core_trait')
	
	make_fighter_panel(tchar, position)
	tchar.process_event(variables.TR_COMBAT_S)
	ActionQueue.add_rebuildbuffs(tchar.displaynode)
	add_char_to_order(tchar)


func summon(montype, limit, combatgroup, incombat = false): #reworked
	if summons.size() >= limit: return
	#find empty slot in group
	if montype is String:
		montype = [montype, montype]
	var group
	var group2 = null
	var slot = 2
	match combatgroup:
		'enemy':
			if montype[0] == null:
				group = [10, 11, 12]
				group2 = [7, 8, 9]
				slot = 1
			elif montype[1] == null:
				group = [7, 8, 9]
				group2 = [10, 11, 12]
				slot = 0
			else:
				group = [7, 8, 9, 10, 11, 12]
		'ally':
			if montype[0] == null:
				group = [4, 5, 6]
				group2 = [1, 2, 3]
				slot = 1
			elif montype[1] == null:
				group = [1, 2, 3]
				group2 = [4, 5, 6]
				slot = 0
			else:
				group = [1, 2, 3, 4, 5, 6]
	var pos = [];
	for p in group:
		if battlefield[p] == null: 
			pos.push_back(p)
	if pos.size() == 0: 
		if group2 == null:
			return
		for p in group2:
			if battlefield[p] == null: 
				pos.push_back(p)
		if pos.size() == 0: 
			return
	var sum_pos = input_handler.random_from_array(pos)
	summons.push_back(sum_pos)
	if slot == 2:
		if sum_pos in [1, 2, 3, 7, 8, 9]:
			slot = 0
		else:
			slot = 1
	var tchar = ResourceScripts.scriptdict.class_slave.new("combat_summon");
#	tchar.createfromenemy(montype);
	match combatgroup:
		'enemy':
			enemygroup[sum_pos] = characters_pool.add_char(tchar)
			tchar.generate_simple_fighter(montype[slot])
			tchar.combatgroup = 'enemy'
			battlefield[sum_pos] = enemygroup[sum_pos]
		'ally':
			playergroup[sum_pos] = characters_pool.add_char(tchar)
			tchar.generate_simple_fighter(montype[slot], false)
			tchar.combatgroup = 'ally'
			tchar.is_players_character = true
			battlefield[sum_pos] = playergroup[sum_pos]
			tchar.selectedskill = tchar.get_skill_by_tag('basic')
	tchar.position = sum_pos
	tchar.hp = tchar.get_stat("hpmax")
	tchar.mp = tchar.get_stat("mpmax")
	tchar.add_trait('core_trait')
	
	make_fighter_panel(tchar, sum_pos)
	if incombat:
		tchar.process_event(variables.TR_COMBAT_S)
		ActionQueue.add_rebuildbuffs(tchar.displaynode)
		add_char_to_order(tchar)


func get_group_amount(combatgroup, alive = true): #First made to make a skill for Dwarf king that only be use if there aint space to summon. 
	var amount = 0
	var search_array
	match combatgroup:
		'enemy':
			search_array = [7, 8, 9, 10, 11, 12] 
		'ally':
			if alive:
				return playergroupcounter
			else:
				search_array = [1, 2, 3, 4, 5, 6]
	for i in search_array:
		if battlefield[i] == null:
			continue
		if !alive or !get_char_by_pos(i).defeated:
			amount += 1
	return amount

func use_skill(skill_code, caster, target, mode = variables.SKILL_BASE):
	if !ActionQueue.is_empty():
		print('error - activating skill on non-empty queue')
		return
	$ItemPanel.hide()
	hide_popup_skill()
	$Menu/Items.pressed = false
	#Floating means "waiting on this fighter to decide". The decision is made, so
	#drop it now - otherwise the card keeps bobbing in the gaps between the
	#animations of its own attack.
	stop_floating()
	if activeaction != skill_code:
		activeaction = skill_code
	allowaction = false
	$Button.disabled = true
	var template = Skilldata.get_template_combat(skill_code, caster)
	if template.ability_type == 'item':
		mode = variables.SKILL_ITEM
	var tmp_handler = ActionQueue.add_skill_callback()
	tmp_handler.mode = mode
	tmp_handler.parent = self
	tmp_handler.createfromskill(template)
	tmp_handler.setup_caster(caster)
	tmp_handler.setup_target(target)
	ActionQueue.invoke()
	if (caster.combatgroup == 'enemy'
			and template.has("tags")
			and !template.tags.has("recognizable")
			and !template.tags.has("descript_hidden")):
		input_handler.update_progress_data("seen_skills", skill_code)


func get_char_by_pos(pos):
	return characters_pool.get_char_by_id(battlefield[pos])


#autoskills should have no variations
func get_proper_target_for_autoskill():
	var skill = Skilldata.Skilllist[autoskill]
	var temp = []
	match skill.target:
		'ally':
			if autoskill_dummy.combatgroup == '_ally':
				for p in playergroup.values():
					if !characters_pool.get_char_by_id(p).defeated: temp.push_back(characters_pool.get_char_by_id(p))
			elif autoskill_dummy.combatgroup == '_enemy':
				for p in enemygroup.values():
					if !characters_pool.get_char_by_id(p).defeated: temp.push_back(characters_pool.get_char_by_id(p))
		'enemy':
			if autoskill_dummy.combatgroup == '_ally':
				for p in enemygroup.values():
					if !characters_pool.get_char_by_id(p).defeated: temp.push_back(characters_pool.get_char_by_id(p))
			elif autoskill_dummy.combatgroup == '_enemy':
				for p in playergroup.values():
					if !characters_pool.get_char_by_id(p).defeated: temp.push_back(characters_pool.get_char_by_id(p))
		'full':
			for p in enemygroup.values():
				if !characters_pool.get_char_by_id(p).defeated: temp.push_back(characters_pool.get_char_by_id(p))
			for p in playergroup.values():
				if !characters_pool.get_char_by_id(p).defeated: temp.push_back(characters_pool.get_char_by_id(p))
	if !temp.empty():
		return temp[globals.rng.randi_range(0, temp.size()-1)]
	else: return null


func get_allied_targets(fighter, dead = false):
	var res = []
	if fighter.position in range(1, 7):
		for p in playergroup.values():
			var tchar = characters_pool.get_char_by_id(p)
			if tchar.defeated == dead:
				res.push_back(tchar)
	else:
		for p in enemygroup.values():
			var tchar = characters_pool.get_char_by_id(p)
			if tchar.defeated == dead:
				res.push_back(tchar)
	return res


func get_enemy_targets_all(fighter, ignore_immune = false):
	var res = []
	if fighter.position in range(1, 7):
		for p in enemygroup.values():
			var tchar = characters_pool.get_char_by_id(p)
			if tchar.defeated: 
				continue
#			if tchar.has_status('hide') and !ignore_immune: 
#				continue
			if tchar.has_status('warded') and !ignore_immune: 
				continue
			res.push_back(tchar)
	else:
		for p in playergroup.values():
			var tchar = characters_pool.get_char_by_id(p)
			if tchar.defeated: 
				continue
#			if tchar.has_status('hide') and !ignore_immune: 
#				continue
			if tchar.has_status('warded') and !ignore_immune: 
				continue
			res.push_back(tchar)
	return res


func get_enemy_targets_melee(fighter, ignore_immune = false):
	var res = []
	if fighter.position in range(1, 7):
		for p in enemygroup.values():
			var tchar = characters_pool.get_char_by_id(p)
			if tchar.defeated: 
				continue
#			if tchar.has_status('hide') and !ignore_immune: 
#				continue
			if CheckMeleeRange('enemy', ignore_immune) and tchar.position > 9: 
				continue
			if tchar.has_status('warded') and !ignore_immune: 
				continue
			res.push_back(tchar)
	else:
		for p in playergroup.values():
			var tchar = characters_pool.get_char_by_id(p)
			if tchar.defeated: 
				continue
#			if tchar.has_status('hide') and !ignore_immune: 
#				continue
			if CheckMeleeRange('ally', ignore_immune) and tchar.position > 3: 
				continue
			if tchar.has_status('warded') and !ignore_immune: 
				continue
			res.push_back(tchar)
	return res



func CalculateTargets(skill, target, finale = false):
	var array = []
	if target == null: 
		return array
	
	var targetgroup
	if int(target.position) in range(1,7):
		targetgroup = 'player'
	else:
		targetgroup = 'enemy'
#	if skill.target == 'full':
#		targetgroup = 'full'
	
	match skill.target_number:
		'single':
			var tchar = get_char_by_pos(target.position)
			#A defeated summon leaves the battlefield outright - checkdeaths() nulls its slot and
			#drops it from its group, which a defeated hero never does - so a skill still holding
			#it as its target finds an empty slot on a later iteration. That is reached by any
			#repeating single-target skill: the gryphon's swipe_en (repeat 2) kills a summon on
			#its first hit and resolves the second against the slot just cleared. Every other
			#branch below already skips an empty slot; this one indexed it, and the throw turned
			#this function's return into Nil for combat_skill_iteration_handler to call .empty() on.
			if tchar == null:
				array = []
			elif tchar.defeated:
				if skill.target_range == 'dead':
					array = [target]
				else:
					array = []
			elif !tchar.can_be_damaged(skill) and !finale:
				array = []
			else:
				array = [target]
		'row':
			for i in variables.rows:
				if variables.rows[i].has(target.position):
					for j in variables.rows[i]:
						if battlefield[j] == null : continue
						var tchar = get_char_by_pos(j)
						if tchar.defeated: continue
						if !tchar.can_be_damaged(skill) and !finale: continue
						array.append(tchar)
		'line':
			for i in variables.lines:
				if variables.lines[i].has(target.position):
					for j in variables.lines[i]:
						if battlefield[j] == null : continue
						var tchar = get_char_by_pos(j)
						if tchar.defeated: continue
						if !tchar.can_be_damaged(skill) and !finale: continue
						array.append(tchar)
		'wave': #this is basically a better line.
			var i = 3
			if targetgroup == 'player': i = 1
			for j in variables.lines[i]:
				var tchar
				if battlefield[j] == null :
					if battlefield[j + 3] == null:
						continue
					tchar = get_char_by_pos(j + 3)
				else:
					tchar = get_char_by_pos(j)
				if tchar.defeated:
					if battlefield[j + 3] == null:
						continue
					tchar = get_char_by_pos(j+3)
					if tchar.defeated: continue
				if !tchar.can_be_damaged(skill) and !finale: continue
				array.append(tchar)
		'all':
			for j in range(1, 13):
				if j in range(1,7) && targetgroup == 'player':
					if battlefield[j] == null : continue
					var tchar = get_char_by_pos(j)
					if tchar.defeated: continue
					if !tchar.can_be_damaged(skill) and !finale: continue
					array.append(tchar)
				elif j in range(7, 13) && targetgroup == 'enemy':
					if battlefield[j] == null : continue
					var tchar = get_char_by_pos(j)
					if tchar.defeated: continue
					if !tchar.can_be_damaged(skill) and !finale: continue
					array.append(tchar)
				elif targetgroup == 'full':
					if battlefield[j] == null : continue
					var tchar = get_char_by_pos(j)
					if tchar.defeated: continue
					if !tchar.can_be_damaged(skill) and !finale: continue
					array.append(tchar)
		'all_allowed':
			array.clear()
			for pos in allowedtargets.enemy + allowedtargets.ally:
				var tchar = get_char_by_pos(pos)
				if tchar == null: continue #an allowed position a summon has just vacated
				array.push_back(tchar)
		'nontarget':
			for j in range(1, 13):
				if target.position == j: 
					continue
				if j in range(1,7) && targetgroup == 'player':
					if battlefield[j] == null : continue
					var tchar = get_char_by_pos(j)
					if tchar.defeated: continue
					if !tchar.can_be_damaged(skill) and !finale: continue
					array.append(tchar)
				elif j in range(7, 13) && targetgroup == 'enemy':
					if battlefield[j] == null : continue
					var tchar = get_char_by_pos(j)
					if tchar.defeated: continue
					if !tchar.can_be_damaged(skill) and !finale: continue
					array.append(tchar)
				elif targetgroup == 'full':
					if battlefield[j] == null : continue
					var tchar = get_char_by_pos(j)
					if tchar.defeated: continue
					if !tchar.can_be_damaged(skill) and !finale: continue
					array.append(tchar)
		'nontarget_group':
			for j in range(1, 13):
				if target.position == j: continue
				if j in range(1,7) && targetgroup == 'enemy':
					if battlefield[j] == null : continue
					var tchar = get_char_by_pos(j)
					if tchar.defeated: continue
					if !tchar.can_be_damaged(skill) and !finale: continue
					array.append(tchar)
				elif j in range(7, 13) && targetgroup == 'player':
					if battlefield[j] == null : continue
					var tchar = get_char_by_pos(j)
					if tchar.defeated: continue
					if !tchar.can_be_damaged(skill) and !finale: continue
					array.append(tchar)
		'single_nontarget':
			for j in range(1, 13):
				if target.position == j: continue
				if j in range(1,7) && targetgroup == 'player':
					if battlefield[j] == null : continue
					var tchar = get_char_by_pos(j)
					if tchar.defeated: continue
					if !tchar.can_be_damaged(skill) and !finale: continue
					array.append(tchar)
				elif j in range(7, 13) && targetgroup == 'enemy':
					if battlefield[j] == null : continue
					var tchar = get_char_by_pos(j)
					if tchar.defeated: continue
					if !tchar.can_be_damaged(skill) and !finale: continue
					array.append(tchar)
				elif targetgroup == 'full':
					if battlefield[j] == null : continue
					var tchar = get_char_by_pos(j)
					if tchar.defeated: continue
					if !tchar.can_be_damaged(skill) and !finale: continue
					array.append(tchar)
			if !array.empty():
				var tmp = array[globals.rng.randi_range(0, array.size()-1)]
				array.clear()
				array = [tmp]
		'x_random':
			for j in range(1, 13):
				if j in range(1,7) && targetgroup == 'player':
					if battlefield[j] == null : continue
					var tchar = get_char_by_pos(j)
					if tchar.defeated: continue
					if !tchar.can_be_damaged(skill) and !finale: continue
					array.append(tchar)
				elif j in range(7, 13) && targetgroup == 'enemy':
					if battlefield[j] == null : continue
					var tchar = get_char_by_pos(j)
					if tchar.defeated: continue
					if !tchar.can_be_damaged(skill) and !finale: continue
					array.append(tchar)
				elif targetgroup == 'full':
					if battlefield[j] == null : continue
					var tchar = get_char_by_pos(j)
					if tchar.defeated: continue
					if !tchar.can_be_damaged(skill) and !finale: continue
					array.append(tchar)
			#Twin Flames' extra flame looks for someone other than the target it is cast at
			if skill.tags.has('random_other'):
				array.erase(target)
			if finale:
				while array.size() > skill.number_rnd_targets:
					var tmp = globals.rng.randi_range(0, array.size() - 1)
					array.remove(tmp)
	if (!finale) and skill.tags.has('random_target'):
		array.clear()
		for pos in allowedtargets.enemy + allowedtargets.ally:
			var tchar = get_char_by_pos(pos)
			if tchar == null: continue #somehow this can happen
			array.push_back(tchar)
	return array


func get_random_target():
	var tmparr = []
	for pos in allowedtargets.enemy + allowedtargets.ally:
		var tchar = get_char_by_pos(pos)
		tmparr.push_back(tchar)
	if tmparr.empty(): return null
	return input_handler.random_from_array(tmparr)


func Highlight(pos, type):
	var node = battlefieldpositions[pos].get_node("Character")
#	match type:
#		'selected':
#			ResourceScripts.core_animations.SelectionGlow(node)
#		'target':
#			input_handler.TargetGlow(node)
#		'targetsupport':
#			input_handler.TargetSupport(node)
#		'enemy':
#			input_handler.TargetEnemyTurn(node)


func StopHighlight(pos):
	var node = battlefieldpositions[pos].get_node("Character")
	input_handler.StopTweenRepeat(node)


func Target_eff_Glow (pos):
	var node = battlefieldpositions[pos].get_node("Character");
	if node == null: return;
	var temp
	
	temp = Color(1.0,0.0,1.0,1.0);
	node.get_node('border').material.set_shader_param('modulate', temp);


func Target_Glow (pos):
	var node = battlefieldpositions[pos].get_node("Character");
	if node == null: return;
	var temp
	if pos in range(1,7):
		temp = Color(0.0,1.0,0.0,1.0);
	else:
		temp = Color(1.0,0.0,0.0,1.0);
	node.get_node('border').visible = true;
	node.get_node('border').material.set_shader_param('modulate', temp);


func Stop_Target_Glow ():
	for pos in range(1,13):
		var p_node = battlefieldpositions[pos];
		if !p_node.has_node('Character'): continue;
		var node = p_node.get_node("Character");
		#if node == null: continue;
		#node.material.shader_param.Modulate.a = 0.0;
		var temp = node.get_node('border').material.get_shader_param('modulate');
		temp.a = 0.0;
		node.get_node('border').material.set_shader_param('modulate', temp);


func Off_Target_Glow ():
	for pos in range(1,13):
		var p_node = battlefieldpositions[pos];
		if !p_node.has_node('Character'): continue;
		var node = p_node.get_node("Character");
		#if node == null: continue;
		#node.material.shader_param.Modulate.a = 0.0;
		#var temp = node.get_node('border').material.get_shader_param('modulate');
		#temp.a = 0.0;
		node.get_node('border').visible = false;


func ClearSkillPanel():
	input_handler.ClearContainer($SkillPanel)


#the statuses that grey a skill out, read once per panel: each has_status walks every trait and effect, and a full row
#used to ask ~130 times, half of the ~100 ms a turn start spent here
func skill_blocks():
	var res = {}
	for status in ['silence', 'disarm', 'no_combat_skills', 'no_combat_spells', 'no_combat_attack']:
		res[status] = activecharacter.has_status(status)
	return res


func setup_skill_button(newbutton, skill_id, blocks = null):
	if blocks == null:
		blocks = skill_blocks()
	var skill = Skilldata.get_template_combat(skill_id, activecharacter)
	newbutton.get_node("Icon").texture = skill.icon
	newbutton.set_meta('skill', skill.code)
	
	if skill.tags.has('aura_active'):
		newbutton.get_node("Icon").material = AURA_ICON_MATERIAL
	if skill.has('container'):
		newbutton.connect('pressed', self, 'SelectContainer', [newbutton])
		for id in skill.container:
			var nbutton = input_handler.DuplicateContainerTemplate(newbutton.get_node('popup'))
			setup_skill_button(nbutton, id, blocks)
			nbutton.set_meta('display_only', true)
		globals.connecttexttooltip(newbutton, tr(skill.descript))
		return
	if skill.cost.has('mp'):
		newbutton.get_node("manacost").text = str(int(skill.cost.mp))
		newbutton.get_node("manacost").visible = true
	if !activecharacter.check_cost(skill.cost):
#			newbutton.get_node("Icon").modulate = Color(0,0,1)
		newbutton.disabled = true
		newbutton.get_node("Icon").material = DISABLED_ICON_MATERIAL
	if activecharacter.skills.combat_cooldowns.has(skill.code):
		newbutton.disabled = true
		newbutton.get_node("Icon").material = DISABLED_ICON_MATERIAL
		newbutton.get_node("cooldown").visible = true
		newbutton.get_node("cooldown").text = str(activecharacter.skills.combat_cooldowns[skill.code])
		newbutton.get_node("cooldown").set("custom_colors/font_color", variables.hexcolordict.magenta)
	if skill.charges > 0:
		var leftcharges = skill.charges
		if activecharacter.skills.combat_skill_charges.has(skill.code):
			leftcharges -= activecharacter.skills.combat_skill_charges[skill.code]
		newbutton.get_node("charge").visible = true
		newbutton.get_node("charge").text = str(leftcharges)+"/"+str(skill.charges)
		if leftcharges <= 0:
			newbutton.disabled = true
			newbutton.get_node("Icon").material = DISABLED_ICON_MATERIAL
			newbutton.get_node("cooldown").visible = true
			newbutton.get_node("cooldown").text = str(activecharacter.skills.daily_cooldowns[skill.code])
			newbutton.get_node("cooldown").set("custom_colors/font_color", variables.hexcolordict.red)
	if !activecharacter.checkreqs(skill.reqs):
		newbutton.disabled = true
		newbutton.get_node("Icon").material = DISABLED_ICON_MATERIAL
	if blocks.silence and skill.ability_type == 'spell' and !skill.tags.has('disable_immunity'):
		newbutton.disabled = true
		newbutton.get_node("Icon").material = DISABLED_ICON_MATERIAL
	if blocks.disarm and skill.ability_type == 'skill' and !skill.tags.has('disable_immunity'):
		newbutton.disabled = true
		newbutton.get_node("Icon").material = DISABLED_ICON_MATERIAL
	if blocks.no_combat_skills and skill.ability_type == 'skill':
		newbutton.disabled = true
		newbutton.get_node("Icon").material = DISABLED_ICON_MATERIAL
	if blocks.no_combat_spells and skill.ability_type == 'spell':
		newbutton.disabled = true
		newbutton.get_node("Icon").material = DISABLED_ICON_MATERIAL
	#is_support_self_only asks a status too, and it can only hold back a support skill
	if skill.tags.has('support') and activecharacter.is_support_self_only(skill) and !activecharacter.can_support_self(skill):
		newbutton.disabled = true
		newbutton.get_node("Icon").material = DISABLED_ICON_MATERIAL
	if blocks.no_combat_attack and skill.tags.has('damage'):
		newbutton.disabled = true
		newbutton.get_node("Icon").material = DISABLED_ICON_MATERIAL
#			if !activecharacter.check_cost(skill.cost):
#				newbutton.disabled = true
#				newbutton.get_node("Icon").material = load("res://assets/sfx/bw_shader.tres")
	#there definetely should be catalyst check, but i'd seen no one, so added a new
	if !skill.catalysts.empty() and !activecharacter.has_status('ignore_catalysts_for_%s' % skill.code):
		for res in skill.catalysts:
			if ResourceScripts.game_res.materials[res] < skill.catalysts[res]:
				newbutton.disabled = true
				newbutton.get_node("Icon").material = DISABLED_ICON_MATERIAL
	
	globals.connectskilltooltip(newbutton, skill_id, activecharacter)
	newbutton.connect('pressed', self, 'SelectSkill', [skill.code])


func RebuildSkillPanel():
	if activecharacter == null: 
		update_skill_panel_row_display()
		return
	ClearSkillPanel()
#	var counter = 0
	var src = activecharacter.skills.combat_skill_panel
	var row_offset = activecharacter.skills.get_combat_panel_row_offset()
	var row_size = variables.combat_panel_row_size
	var blocks = skill_blocks()
	for i in range(1, row_size + 1):
		var pos = row_offset + i
		var newbutton = input_handler.DuplicateContainerTemplate($SkillPanel)
		newbutton.connect('signal_RMB_release',self,'select_skill_for_position', [pos])
		if src.has(pos):
			setup_skill_button(newbutton, src[pos], blocks)
	update_skill_panel_row_display()


func SelectContainer(button):
	if popup_opened == button.get_node('popup'):
		hide_popup_skill()
		return
	hide_popup_skill()
	popup_opened = button.get_node('popup')
	popup_opened.visible = true



#Every "this one will not do" branch below falls back on the basic attack. The basic attack can
#be blocked too - disarm stops any ability_type 'skill' that is not tagged disable_immunity, and
#ranged_attack carries no such tag - and then the fallback lands back in the branch it came from
#and defers itself again. Deferred calls pushed during a message-queue flush are handled inside
#that same flush and their bytes are not reclaimed until it ends, so the loop never reaches a
#frame boundary: it grows the queue until the 4MB buffer is full and the engine dies outright
#("Message queue out of memory", 87k queued calls). Fall back only to a skill we have not just
#refused, and otherwise leave the turn waiting on the player.
func fallback_to_basic(refused_code):
	var basic = activecharacter.get_skill_by_tag('basic')
	if basic == null or basic == refused_code:
		return
	call_deferred('SelectSkill', basic)


func SelectSkill(skill, user_act = true):
	hide_popup_skill()
	if activecharacter == null:
		return

	var requested = skill
	skill = Skilldata.get_template_combat(skill, activecharacter)

	Input.set_custom_mouse_cursor(images.cursors.default)

	$Panel3/TextureRect.texture = skill.icon
	$Panel3/Label.text = skill.name
	#need to add daily restriction check
	if !activecharacter.can_use_skill(skill)  :
		#SelectSkill('attack')
		fallback_to_basic(requested)
		return
	if !activecharacter.has_status('ignore_catalysts_for_%s' % skill.code):
		for i in skill.catalysts:
			if ResourceScripts.game_res.materials[i] < skill.catalysts[i]:
				input_handler.SystemMessage("Missing catalyst: " + Items.materiallist[i].name)
				fallback_to_basic(requested)
				break
	if skill.charges > 0 && activecharacter.skills.combat_skill_charges.has(skill.code) && activecharacter.skills.combat_skill_charges[skill.code] >= skill.charges:
		#input_handler.SystemMessage("No charges left: " + skill.name)
		fallback_to_basic(requested)
		return
	#remember what was asked for, not what it resolved to: a 'replace' variation (disarm turning
	#ranged_attack into the unarmed attack) is true for this turn only, and storing the
	#replacement would leave the fighter defaulting to it once the status is gone.
	activecharacter.selectedskill = requested
	activeaction = skill.code
	UpdateSkillTargets(activecharacter, skill)
	allowaction = true
	$Button.disabled = false
	if allowedtargets.ally.size() == 0 and allowedtargets.enemy.size() == 0:
		if checkwinlose():
			return
		else:
			UpdateSkillTargets(activecharacter, skill, false, true)
			if allowedtargets.ally.size() == 0 and allowedtargets.enemy.size() == 0:
				if checkwinlose():
					return
				else:
					input_handler.SystemMessage(tr("NO_TARGETS"))
					fallback_to_basic(requested)
					return
	if skill.has('cursor'): 
		customcursor = skill.cursor
	else: 
		customcursor = null
	if skill.target == 'self':
		if !user_act:
			fallback_to_basic(requested)
			return
		globals.closeskilltooltip()
		activecharacter.selectedskill = activecharacter.get_skill_by_tag('basic')
		ClearSkillTargets()
		ClearItemPanel()
		ClearSkillPanel()
		call_deferred('use_skill', activeaction, activecharacter, activecharacter)


func RebuildItemPanel():
	var array = []
	
	ClearItemPanel()
	
	for i in ResourceScripts.game_res.items.values():
		if i.itemtype == 'usable' && Items.itemlist[i.itembase].has('combat_effect'):
			array.append(i)
	
	for i in array:
		var newbutton = input_handler.DuplicateContainerTemplate($ItemPanel/ScrollContainer/GridContainer)
		newbutton.get_node("Icon").texture = input_handler.loadimage(i.icon, 'icons')
		newbutton.get_node("Label").text = str(i.amount)
		newbutton.set_meta('skill', i.useskill)
		newbutton.set_meta('item', i)
		newbutton.connect('pressed', self, 'ActivateItem', [i])
		globals.connectitemtooltip_v2(newbutton, i)


func ClearItemPanel():
	input_handler.ClearContainer($ItemPanel/ScrollContainer/GridContainer)


func ActivateItem(item):
	for button in $ItemPanel/ScrollContainer/GridContainer.get_children():
		if !button.has_meta("item"): continue
		button.pressed = button.get_meta("item") == item
	activeaction = Items.itemlist[item.code].combat_effect
	activeitem = item
	SelectSkill(activeaction)
	#UpdateSkillTargets()


func combatlogadd(text):
	var data = {node = self, time = turns, type = 'c_log', slot = 'c_log', params = {text = text}}
	CombatAnimations.add_new_data(data)


func combatlogadd_q(text):
	$Combatlog/RichTextLabel.append_bbcode(text)

func update_queue_asynch(new_turn = false):
	var new_queue = [current_turn_info] + turnorder + [{next_turn = true, id = -1}] + next_turnorder
	var old_queue = turnorder_cont.get_children()
	for queue_icon in old_queue:
		if (!queue_icon.visible
				or queue_icon.get_meta("marked_to_remove", false)
				or !is_instance_valid(queue_icon)):
			continue
		var moved = false
		var id = queue_icon.get_meta("id")
		for i in range(new_queue.size()):
			var is_next_turn_icon = new_queue[i].has("next_turn")
			if (!is_next_turn_icon
					and (new_queue[i].pos < 0
					or new_queue[i].pos > 0 and battlefield[new_queue[i].pos] == null)):
				continue
			if new_queue[i].id == id and !(is_next_turn_icon and new_turn):
				CombatAnimations.add_new_data({
					node = queue_icon, time = turns,
					type = 'order_move', slot = 'order',
					params = {new_x = turn_order_step * i}})
				if !new_queue[i].has("next_turn") and !new_queue[i].has("autoskill"):
					var person = get_char_by_pos(new_queue[i].pos)
					var hp_bar = queue_icon.get_node('hpbar')
					if hp_bar.value != person.hp:
						CombatAnimations.add_new_data({
							node = hp_bar, time = turns,
							type = 'bar_val_change', slot = 'order',
							params = {value = person.hp}})
				moved = true
		if !moved:
			queue_icon.set_meta("marked_to_remove", true)
			CombatAnimations.add_new_data({
				node = queue_icon, time = turns,
				type = 'order_remove', slot = 'order',
				params = {parent = self}})
	for i in range(new_queue.size()):
		var is_next_turn_icon = new_queue[i].has("next_turn")
		if (!is_next_turn_icon
				and (new_queue[i].pos < 0
				or new_queue[i].pos > 0 and battlefield[new_queue[i].pos] == null)):
			continue
		var has_icon = false
		for queue_icon in old_queue:
			if (!queue_icon.visible
					or queue_icon.get_meta("marked_to_remove", false)
					or !is_instance_valid(queue_icon)):
				continue
			if new_queue[i].id == queue_icon.get_meta("id") and !(is_next_turn_icon and new_turn):
				has_icon = true
				break
		if !has_icon:
			var new_icon = make_new_queue_icon(new_queue[i], i)
			CombatAnimations.add_new_data({
				node = new_icon, time = turns,
				type = 'order_add', slot = 'order',
				params = {}})
	
#	var data = {node = self, time = turns, type = 'order', slot = 'order', params = {queue = turnorder.duplicate(), next_queue = next_turnorder.duplicate(), current = currentactor}}
#	CombatAnimations.add_new_data(data)

func make_new_queue_icon(order_entry, order_num):
	var tmp = input_handler.DuplicateContainerTemplate(turnorder_cont, 'Button')
	tmp.rect_position.x = turn_order_step * order_num
	tmp.set_meta("id", order_entry.id)
	if order_entry.has("next_turn"):
		tmp.get_node('icon').texture = load("res://assets/Textures_v2/craft/exchant.png")
		tmp.get_node('hpbar').hide()
		return tmp
	var icon
	if order_entry.pos == 0:
		tmp.disabled = true
		var skill = Skilldata.get_template_combat(autoskill, autoskill_dummy)
		tmp.get_node('hpbar').visible = false
		icon = skill.icon
	else:
		var person = get_char_by_pos(order_entry.pos)
		if order_entry.pos > 6:
			tmp.disabled = true
		icon = person.get_icon()
		if person.combatgroup == 'enemy':
			tmp.self_modulate = Color(1.0,0.5,0.5,1.0)
		else:
			tmp.self_modulate = Color(0.5,1.0,0.5,1.0)
		tmp.get_node('hpbar').max_value = person.get_stat('hpmax')
		tmp.get_node('hpbar').value = person.hp
		tmp.connect("mouse_entered", self, 'FighterMouseOver', [person.id, true])
		tmp.connect("mouse_exited", self, 'FighterMouseOverFinish', [person.id])
	tmp.rect_position.x = turn_order_step * order_num
	if icon != null:
		tmp.get_node('icon').texture = icon
	return tmp

func remove_queue_icon(node):
	#probably should do it by id instead of object, but this will do for now
	node.queue_free()

#func update_queue(queue, next_queue, current): #don't call in asynchroned state
#	var container = $Panel4/container/VBoxContainer
#	input_handler.ClearContainer(container)
#
#	for ch in [{pos = current}] + queue + [{next_turn = true}] + next_queue:
#		if ch.has("next_turn"):
#			var tmp = input_handler.DuplicateContainerTemplate(container, 'Button')
#			tmp.get_node('icon').texture = load("res://assets/Textures_v2/craft/exchant.png")
#			tmp.get_node('hpbar').hide()
#			continue
#		if ch.pos < 0 : continue
#		if battlefield[ch.pos] == null:
#			continue
#		var person = get_char_by_pos(ch.pos)
#		var tmp = input_handler.DuplicateContainerTemplate(container, 'Button')
#		if ch.pos > 6:
#			tmp.disabled = true
#		var icon = person.get_icon()
#		if icon != null:
#			tmp.get_node('icon').texture = icon
#		if person.combatgroup == 'enemy':
#			tmp.self_modulate = Color(1.0,0.5,0.5,1.0)
#		else:
#			tmp.self_modulate = Color(0.5,1.0,0.5,1.0)
#		tmp.get_node('hpbar').max_value = person.get_stat('hpmax')
#		tmp.get_node('hpbar').value = person.hp
#		tmp.connect("mouse_entered", self, 'FighterMouseOver', [person.id, true])
#		tmp.connect("mouse_exited", self, 'FighterMouseOverFinish', [person.id])
	
#	yield(get_tree(), 'idle_frame')
#	var queue_cont = $Panel4/VBoxContainer
#	queue_cont.rect_scale.x = 1.0
#	if queue_cont.rect_size.x > queue_size_max:
#		queue_cont.rect_scale.x -= (queue_cont.rect_size.x - queue_size_max) / queue_cont.rect_size.x


var active_position
func toggle_fast_combat(value):
	input_handler.globalsettings.fast_combat = value
	#animations already in flight switch pace with it
	CombatAnimations.refresh_rate()


func change_skill_panel_row(delta):
	if activecharacter == null:
		return
	activecharacter.skills.change_combat_panel_row(delta)
	RebuildSkillPanel()


func update_skill_panel_row_display():
	if activecharacter == null:
		$SkillPanelRowSwitch/Label.text = "--/--"
		return
	var current = activecharacter.skills.clamp_combat_panel_row()
	$SkillPanelRowSwitch/Label.text = str(current) + "/" + str(variables.combat_panel_rows)


func select_skill_for_position(position):
	if !allowaction: 
		return
	active_position = position
	var person = activecharacter
	var active_panel = 1
	input_handler.ShowSkillSelectPanel(person, active_panel, self, 'skill_selected')


func skill_selected(skill):
	var person = activecharacter
	if skill == null:
		person.skills.combat_skill_panel.erase(active_position)
	else:
		person.skills.combat_skill_panel[active_position] = skill
	RebuildSkillPanel()


func FinishCombat(victory = true):
	victory_seq_run = false
	if instant_mode:
		finish_instant_combat()
		return
	HideFighterStats()
	if is_instance_valid(gui_controller.dialogue) && gui_controller.dialogue.is_visible():
		gui_controller.dialogue.close() #for test
	autoskill_dummy.is_active = false
	#a null anywhere below used to abort the whole teardown, leaving the fight's panels and its
	#enemies behind for the rest of the session - and in the next save
	for i in playergroup.values() + enemygroup.values():
		var tchar = characters_pool.get_char_by_id(i)
		if tchar == null:
			continue
		tchar.skills.combat_cooldowns.clear()

	for p in playergroup.values():
		var ch = characters_pool.get_char_by_id(p)
		if ch == null:
			continue
		var alive = true
		if ch.hp <=0:
			alive = false
			if !ResourceScripts.game_globals.diff_permadeath:
				ch.hp = 1
				ch.is_active = true
				ch.defeated = false
				ch.combat_position = 0
				var eff = effects_pool.e_createfromtemplate(Effectdata.effect_table.e_grave_injury)
				if ch.has_status('fastheal'):
					ch.apply_effect_code('e_grave_injury', {duration = 8})
				else:
					ch.apply_effect_code('e_grave_injury', {duration = 12})
				#no check_breakdown_on_char_loss() here - the char is only grave injured,
				#not lost, so friends/lovers/relatives have nothing to grieve over.
				#permadeath still rolls it from killed()
				ch.try_breakdown('brk_grave_injury')
			else:
				ch.killed()
		ch.process_event(variables.TR_COMBAT_F)
		#not sure, if it's safe way to check resurrected chars, and furthermore perilous
		#as e_g_injury_delay triger must be able to apply e_grave_injury on TR_COMBAT_F in time
		if alive and ch.has_status('injury'):
			ch.try_breakdown('brk_grave_injury_res')
	effects_pool.process_event(variables.TR_COMBAT_F)
		#add permadeath check here
	
	for i in range(battlefield.size()):
		if battlefield[i] != null:
			var tchar = get_char_by_pos(i)
			if tchar != null and tchar.displaynode != null:
				tchar.displaynode.queue_free()
				tchar.displaynode = null
			battlefield[i] = null
	drop_orphan_panels() #a panel whose fighter the pool can no longer name would stay for good
	for i in enemygroup.values():
		#mark enemy characters for clearing
		#mb to change this part when dealing with captured enemies
		var tchar = characters_pool.get_char_by_id(i)
		if tchar == null:
			continue
		if tchar.displaynode != null:
			tchar.displaynode.check_active()
		tchar.is_active = false
	#summons that died during the fight left their groups in checkdeaths(), so the loop
	#above never reaches them. They are retired here, once check_active() has released the
	#display node - deactivating them mid-combat would pull the character out from under
	#effects still queued on it.
	for id in dead_summons:
		var summon_char = characters_pool.get_char_by_id(id)
		if summon_char == null:
			continue
		if summon_char.displaynode != null and is_instance_valid(summon_char.displaynode):
			summon_char.displaynode.check_active()
		summon_char.is_active = false
	dead_summons.clear()
	if victory:
		CombatAnimations.force_end()
		ResourceScripts.core_animations.BlackScreenTransition(0.5)
		yield(get_tree().create_timer(0.5), 'timeout')
		hide()
		input_handler.finish_combat()
	else:
		hide()
		input_handler.combat_defeat()
	
	if input_handler.event_is_active:
		yield(input_handler, "EventFinished")
	
	input_handler.combat_node = null
	gui_controller.current_screen = gui_controller.previous_screen
	gui_controller.combat = null
	characters_pool.cleanup()
	emit_signal("combat_cleaned_up")


#closes an encounter resolved by resolve_without_combat() - no battle state to unwind
func finish_instant_combat():
	instant_mode = false
	$Rewards.hide()
	if is_instance_valid(gui_controller.dialogue) && gui_controller.dialogue.is_visible():
		gui_controller.dialogue.close()
	for i in enemygroup.values():
		if i == null:
			continue
		var tchar = characters_pool.get_char_by_id(i)
		if tchar != null:
			tchar.is_active = false
	restore_combat_ui()
	hide()
	input_handler.finish_combat()
	if input_handler.event_is_active:
		yield(input_handler, "EventFinished")
	input_handler.combat_node = null
	gui_controller.current_screen = gui_controller.previous_screen
	gui_controller.combat = null
	characters_pool.cleanup()
	emit_signal("combat_cleaned_up")


#traits that grow with won fights: how many fought (summons aside), and whether the master was one
func grow_traits_on_victory():
	var fighters = []
	var master_fought = false
	for p in range(1, 7):
		var ch = get_char_by_pos(p)
		if ch == null or summons.has(p):
			continue
		fighters.push_back(ch)
		if ch.is_master():
			master_fought = true
	for ch in fighters:
		if !ch.is_koed():
			ch.dyn_stats.grow_by_victory(fighters.size() == 1, master_fought)


#to check next functions
var victory_seq_run = false
func victory():
	if victory_seq_run:
		return
	emit_signal("combat_finished")
	victory_seq_run = true
	input_handler.lock_input()
	
	autoskill_dummy.is_active = false
	CombatAnimations.check_start()
	if CombatAnimations.is_busy: 
		yield(CombatAnimations, 'alleffectsfinished')
	if ActionQueue != null:
		ActionQueue.force_clean()
		ActionQueue = null
	Input.set_custom_mouse_cursor(images.cursors.default)
	yield(get_tree().create_timer(0.5), 'timeout')
	fightover = true
	input_handler.StopMusic()
	grow_traits_on_victory()
	#on combat ends triggers
	for p in range(1, 7):
		if battlefield[p] == null:
			continue
		var t_p = get_char_by_pos(p)
		if summons.has(p):
			t_p.is_active = false
			playergroup.erase(p)
			summons.erase(p)
		else:
			t_p.process_event(variables.TR_VICTORY)
	effects_pool.process_event(variables.TR_VICTORY)
	#add permadeath check here
	give_rewards()


#reward roll and rewards panel, shared by a normal victory and by resolve_without_combat()
func give_rewards():
	$Rewards/CloseButton.disabled = true
	input_handler.PlaySound("battle_victory")
	update_defeated_enemy_icons()

	var rewardsdict = {gold = 0, materials = {}, items = [], xp = 0}
	for i in enemygroup.values():
		if i == null: #not sure why was this check added
			continue
		var tchar = characters_pool.get_char_by_id(i)
		tchar.is_active = false
		var count = 1
		if tchar.tags.has('rare'):
			count = 2
			rewardsdict.xp += 3 * tchar.get_stat('xpreward')
		elif tchar.tags.has('miniboss'):
			count = 2
			rewardsdict.xp += 2 * tchar.get_stat('xpreward')
		else:
			rewardsdict.xp += tchar.get_stat('xpreward')
		if !no_material_reward and external_reward == null:
			var loot_processor = Items.get_loot()
			var rewards = loot_processor.get_reward(tchar.get_stat('loottable'), count)
			loot_processor.merge_reward_dict(rewardsdict, rewards)
	
	if !no_material_reward and external_reward != null:
		var loot_processor = Items.get_loot()
		loot_processor.merge_reward_dict(rewardsdict, external_reward)
	
	input_handler.ClearContainer($Rewards/ScrollContainer/HBoxContainer)
	input_handler.ClearContainer($Rewards/ScrollContainer2/HBoxContainer)
	rewardsdict.xp *= combat_data.xp_mod
	var exp_per_character = rewardsdict.xp/playergroup.size()
	for i in playergroup.values():
		var tchar = characters_pool.get_char_by_id(i)
		var gained_exp = exp_per_character# * tchar.get_stat('exp_gain_mod')
		tchar.add_stat('base_exp', gained_exp)
#		tchar.add_stat('abil_exp', gained_exp)
		tchar.add_stat('metrics_win', 1)
		var newbutton = input_handler.DuplicateContainerTemplate($Rewards/ScrollContainer2/HBoxContainer)
		newbutton.hide()
		newbutton.modulate.a = 0
		newbutton.show()
		newbutton.get_node("Icon").texture = tchar.get_icon()
		newbutton.get_node("name").text = tchar.get_short_name()
		if gained_exp > 0:
			gained_exp *= tchar.get_stat('exp_gain_mod')
		gained_exp = int(gained_exp)
		newbutton.get_node("amount").text = str(gained_exp)
	
	var rewardchars
	if external_rewardchars != null:
		rewardchars = external_rewardchars
	else:
		rewardchars = globals.roll_characters()
	for id in rewardchars:
		var tchar = characters_pool.get_char_by_id(id)
		var newbutton = input_handler.DuplicateContainerTemplate($Rewards/ScrollContainer/HBoxContainer)
		newbutton.hide()
		newbutton.modulate.a = 0
		newbutton.show()
		var ttex = tchar.get_icon_small()
		if ttex != null: 
			newbutton.get_node('Icon').texture = ttex
		else:
			newbutton.get_node('Icon').texture = load("res://assets/images/gui/explore/Captured Characters/icons/icon_hero.png")
		newbutton.get_node('name').text = tr("COMBAT_CHARACTER_CAPTURED") + ": " + tchar.get_full_name()
		newbutton.get_node('name').set("custom_colors/font_color", variables.hexcolordict['factor'+str(int(tchar.get_stat('growth_factor')))])
		newbutton.get_node("amount").text = ""
		globals.connectslavetooltip(newbutton, tchar)
		var quest_star = newbutton.get_node_or_null('QuestStar')
		if quest_star != null:
			var fit = ResourceScripts.slave_quests.best_match_for(tchar)
			quest_star.visible = fit.status != ''
			if quest_star.visible:
				quest_star.self_modulate = Color(variables.hexcolordict[fit.status])
				globals.connecttexttooltip(quest_star, ResourceScripts.slave_quests.star_tooltip(fit))
	if input_handler.exploration_node != null:
		input_handler.exploration_node.add_rolled_chars(rewardchars)
	for i in rewardsdict.materials:
		var item = Items.materiallist[i]
		var newbutton = input_handler.DuplicateContainerTemplate($Rewards/ScrollContainer/HBoxContainer)
		newbutton.hide()
		newbutton.modulate.a = 0
		newbutton.show()
		newbutton.get_node("Icon").texture = item.icon
		newbutton.get_node("name").text = item.name
		newbutton.get_node("amount").text = str(rewardsdict.materials[i])
		if !only_show_mat_reward:
			ResourceScripts.game_res.gain_material(i, rewardsdict.materials[i])
		globals.connectmaterialtooltip(newbutton, item)
	for i in rewardsdict.items:
		var newnode = input_handler.DuplicateContainerTemplate($Rewards/ScrollContainer/HBoxContainer)
		newnode.hide()
		newnode.modulate.a = 0
		newnode.show()
		i.set_icon(newnode.get_node("Icon"))
#		newnode.get_node("Icon").texture = input_handler.loadimage(i.icon, 'icons')
		if !only_show_mat_reward:
			globals.AddItemToInventory(i)
		newnode.get_node("name").text = i.name
#		globals.connectitemtooltip_v2(newnode, ResourceScripts.game_res.items[globals.get_item_id_by_code(i.itembase)])
		globals.connectitemtooltip_v2(newnode, i)
		if i.amount == null || i.amount == 0:
			newnode.get_node("amount").visible = false
		else:
			newnode.get_node("amount").text = str(i.amount)
	
	$Rewards/CloseButton.disabled = false
	var array = []
	for i in playergroup.values():
		array.append(i)
	#instawin = sneaked/talked/scared past the enemies; the skip_combat cheat keeps the win lines
	if combat_data.instawin:
		input_handler.get_person_for_chat(array, 'combat_avoided')
	elif global_turn < 3:
		input_handler.get_person_for_chat(array, 'combat_won_fast')
	else:
		input_handler.get_person_for_chat(array, 'combat_won_slow')
	# yield($Rewards/AnimationPlayer, "animation_finished")
	$Rewards/gold/Label.text = '+0'
	$Rewards.set_meta("result", 'victory')
	$Rewards/gold/Label.text = str("+") + str(rewardsdict.gold)
	if !only_show_mat_reward:
		ResourceScripts.game_res.money += rewardsdict.gold
	$Rewards.modulate.a = 0
	$Rewards.show()
	$Rewards/AnimationPlayer.play("Victory")
	$Rewards.modulate.a = 1
	yield(get_tree().create_timer(1.5), "timeout")
	$Rewards/ScrollContainer/HBoxContainer.hide()
	$Rewards/ScrollContainer2/HBoxContainer.hide()
	$Rewards/ScrollContainer/HBoxContainer.show()
	$Rewards/ScrollContainer2/HBoxContainer.show()
	globals.show_buttons($Rewards/ScrollContainer/HBoxContainer)
	globals.show_buttons($Rewards/ScrollContainer2/HBoxContainer)
	input_handler.unlock_input()
	$Rewards/CloseButton.grab_click_focus()
	emit_signal('rewards_anim_finished')


func update_defeated_enemy_icons():
	var icons_container = $Rewards/DefeatedEnemies/HBoxContainer
	input_handler.ClearContainer(icons_container)
	$Rewards/DefeatedEnemies.visible = instant_mode
	if !instant_mode:
		return
	for id in enemygroup.values():
		if id == null:
			continue
		var enemy = characters_pool.get_char_by_id(id)
		if enemy == null:
			continue
		var icon = enemy.get_icon()
		if icon == null:
			continue
		var icon_panel = input_handler.DuplicateContainerTemplate(icons_container)
		icon_panel.get_node("Icon").texture = icon
		globals.connecttexttooltip(icon_panel, enemy.get_short_name())


var defeat_seq_run = false
func defeat(runaway = false): #runaway is a temporary variable until run() method not fully implemented
	#FinishCombat(false) is the last line of this function, so anything that throws on the way
	#there skips the entire teardown - and victory() guards the same two spots already
	if defeat_seq_run:
		return
	defeat_seq_run = true
	emit_signal("combat_finished")
	for p in range(1, 7):
		if battlefield[p] == null:
			continue
		if !summons.has(p):
			continue
		var t_p = get_char_by_pos(p)
		if t_p != null:
			t_p.is_active = false
		playergroup.erase(p)
		summons.erase(p)
	screen_block.show()
	if runaway:
		input_handler.play_animation_noq("runaway")
		yield(get_tree().create_timer(4), 'timeout')
		ResourceScripts.core_animations.BlackScreenTransition(1.5)
		yield(get_tree().create_timer(1.5), 'timeout')
	else:
		input_handler.play_animation_noq("defeat")
		yield(get_tree().create_timer(3), 'timeout')
		ResourceScripts.core_animations.BlackScreenTransition(1.5)
		yield(get_tree().create_timer(1.5), 'timeout')
	screen_block.hide()
	
	CombatAnimations.force_end()
	Input.set_custom_mouse_cursor(images.cursors.default)
	fightover = true
	if ActionQueue != null:
		ActionQueue.force_clean()
	ActionQueue = null
	FinishCombat(false)
	input_handler.SetMusic(input_handler.explore_sound, true)

#for now it's for extornal use after start_combat()
func set_no_reward():
	no_material_reward = true

func set_only_show_reward():
	only_show_mat_reward = true

func set_external_reward(new_reward):
	external_reward = new_reward

func set_external_reward_chars(new_reward):
	external_rewardchars = new_reward

func get_target_node(pos, type):
	return battlefield_target_groups[pos][type]


func hide_popup_skill():
	if popup_opened != null:
		popup_opened.visible = false
		popup_opened = null

func get_current_actor():#for external use
	return get_char_by_pos(currentactor)

func make_order_id():
	last_order_id += 1
	if last_order_id > 10000:
		last_order_id = 0
	return last_order_id

func get_downed_opponent_amount(combatgroup):
	var num = 0
	var list_by_pos
	if combatgroup == 'ally':
		list_by_pos = enemygroup.keys()
	else:
		list_by_pos = playergroup.keys()
	for pos in list_by_pos:
		var tchar = get_char_by_pos(pos)
		if tchar == null:
			continue
		if tchar.defeated == true: 
			num += 1
	return num
