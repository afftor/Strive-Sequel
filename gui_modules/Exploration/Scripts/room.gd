extends Control
const size = 270
#2fix icons
#2add more content
func setup(room_id):
	set_meta('id', room_id)
	$main.connect("pressed", gui_controller.exploration_dungeon, 'room_pressed', [room_id, $main])
	var data = ResourceScripts.game_world.rooms[room_id]
	rect_position.x = data.col * size
	rect_position.y = data.row * size
	for i in range(data.subrooms.size()):
		if data.subrooms[i] == null:
			get_node("subroom%d"%(i + 1)).visible = false
		else:
			get_node("subroom%d"%(i + 1)).visible = true
			get_node("subroom%d"%(i + 1)).connect("pressed", gui_controller.exploration_dungeon, 'subroom_pressed', [room_id, i])
	update()


func update():
	if !has_meta('id'):
		return
	var room_id = get_meta('id')
	var data = ResourceScripts.game_world.rooms[room_id]
	for i in data.neighbours:
		if data.neighbours[i] == null:
			get_node(i).visible = false
		else:
			var tdata = ResourceScripts.game_world.rooms[data.neighbours[i]]
			if tdata.status == 'hidden':
				get_node(i).visible = false
			else:
				get_node(i).visible = true
				if data.status == 'cleared' or data.type in ['ladder_up', 'ladder_up_survival'] or (data.status == 'scouted' and data.type in ['ladder_down', 'ladder_down_survival'] and ResourceScripts.game_world.can_enter_room(room_id)):
					get_node(i).modulate = Color(variables.hexcolordict.green)
					continue
				if tdata.status == 'cleared' or tdata.type in ['ladder_up', 'ladder_up_survival'] or (tdata.status == 'scouted' and tdata.type in ['ladder_down', 'ladder_down_survival'] and ResourceScripts.game_world.can_enter_room(data.neighbours[i])):
					get_node(i).modulate = Color(variables.hexcolordict.green)
					continue
				get_node(i).modulate = Color(variables.hexcolordict.red)
	for i in range(data.subrooms.size()):
		if data.subrooms[i] == null:
			continue
		else:
			get_node("subroom%d"%(i + 1)).disabled = false
			var sb_text = ""
			match data.subrooms[i].type:
				'empty':
					get_node("subroom%d/icon"%(i + 1)).texture = null
					get_node("subroom%d"%(i + 1)).disabled = true
					sb_text += tr("SUBROOM_EMPTY_TOOLTIP")
				'event', 'unique_event', 'onetime_event':
					get_node("subroom%d"%(i + 1)).disabled = false
					var icon = data.subrooms[i].icon
					get_node("subroom%d/icon"%(i + 1)).texture = images.get_icon(icon)
					sb_text += tr("SUBROOM_EVENT_TOOLTIP") + "\n" + tr("COST_LABEL") + " - %d" % data.subrooms[i].stamina_cost
				'resource', 'resource_survival':
					get_node("subroom%d"%(i + 1)).disabled = false
					get_node("subroom%d/icon"%(i + 1)).texture = load("res://assets/Textures_v2/Universal/Icons/icon_resources_pressed.png")
					sb_text += tr("SUBROOM_RESOURCE_TOOLTIP") + "\n" + tr("COST_LABEL") + " - %d" % data.subrooms[i].stamina_cost
			globals.connecttexttooltip(get_node("subroom%d"%(i + 1)), sb_text)
			if data.subrooms[i].challenge != null:
				get_node("subroom%d/icon"%(i + 1)).modulate = Color(variables.hexcolordict.red)
			else:
				get_node("subroom%d/icon"%(i + 1)).modulate = Color(variables.hexcolordict.green)
	var text = ""
	$intimidate.visible = (data.has('intimidate') and data.intimidate)
	match data.status:
		'cleared':
			visible = true 
			$main/icon.texture = null
			text += tr("ROOM_EMPTY_TOOLTIP")
		'scouted':
			visible = true
			for i in range(data.subrooms.size()):
				if data.subrooms[i] == null:
					continue
				else:
					get_node("subroom%d"%(i + 1)).disabled = true
			match data.type:
				'empty':
					$main/icon.texture = null
					text += tr("ROOM_EMPTY_TOOLTIP")
				'combat':
					$main/icon.texture = load("res://assets/Textures_v2/DUNGEON/Icons/swords_fight.png")
					text += tr("ROOM_COMBAT_TOOLTIP") + "\n" + tr("COST_LABEL") + " - %d" % data.stamina_cost
					text += whispered_enemies(data)
				'combat_boss':
					$main/icon.texture = load("res://assets/Textures_v2/Universal/Icons/icon_weapon_pressed.png")
					text += tr("ROOM_BOSS_TOOLTIP") + "\n" + tr("COST_LABEL") + " - %d" % data.stamina_cost
					text += whispered_enemies(data)
				'event':
					$main/icon.texture = load("res://assets/Textures_v2/DUNGEON/Icons/exclaim.png")
					text += tr("ROOM_EVENT_TOOLTIP") + "\n" + tr("COST_LABEL") + " - %d" % data.stamina_cost
				'ladder_down', 'ladder_down_survival':
					$main/icon.texture = load("res://assets/Textures_v2/DUNGEON/Icons/steps.png")
					text += tr("ROOM_LADDER_DOWN_TOOLTIP")
				'ladder_up', 'ladder_up_survival':
					$main/icon.texture = load("res://assets/Textures_v2/DUNGEON/Icons/steps.png")
					$main/icon.flip_h = true
					text += tr("ROOM_LADDER_UP_TOOLTIP")
		'obscured':
			visible = true
			$main/icon.texture = load("res://assets/Textures_v2/DUNGEON/Icons/question.png")
			for i in range(data.subrooms.size()):
				if data.subrooms[i] == null:
					continue
				else:
					get_node("subroom%d"%(i + 1)).disabled = true
					get_node("subroom%d/icon"%(i + 1)).texture = load("res://assets/Textures_v2/DUNGEON/Icons/question.png")
					globals.connecttexttooltip(get_node("subroom%d"%(i + 1)), tr("SUBROOM_UNKNOWN_TOOLTIP"))
			text += tr("ROOM_UNKNOWN_TOOLTIP")
		'hidden':
			visible = false
		
	globals.connecttexttooltip($main, text)


#Far Whispers (Air tree) names the enemies of a scouted fight
func whispered_enemies(data):
	if !data.get('whispered', false) or !(data.get('enemies') is Dictionary):
		return ""
	var counts = {}
	var order = []
	for pos in data.enemies:
		var code = data.enemies[pos]
		if code == null:
			continue
		code = str(code)
		if !Enemydata.enemies.has(code):
			code = code.trim_suffix('_rare')
		if !Enemydata.enemies.has(code):
			continue
		var unit = tr(Enemydata.enemies[code].name)
		if !counts.has(unit):
			counts[unit] = 0
			order.append(unit)
		counts[unit] += 1
	if order.empty():
		return ""
	var parts = []
	for unit in order:
		parts.append(unit if counts[unit] == 1 else "%s x%d" % [unit, counts[unit]])
	return "\n" + tr("ROOM_WHISPERED_ENEMIES") + " " + PoolStringArray(parts).join(", ")


func highlight_spelltar(value):
	if !has_meta('id'):
		return
	var room_id = get_meta('id')
	var data = ResourceScripts.game_world.rooms[room_id]
	if !value or (data.status == "scouted" and data.type == 'combat'):
		get_node("mark").visible = value
