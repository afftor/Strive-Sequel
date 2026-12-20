extends Control
#The Map Table's window: a treasure map, a party and the parties already out (src/core/expeditions.gd).

const GREY = preload("res://assets/sfx/bw_shader.tres")
#'default' is the mansion list's own order (game_party.character_order)
const SORTS = ['default', 'strength', 'gathering', 'name']
const SORT_KEYS = {default = 'MSLMSORTDEFAULT', strength = 'EXPEDITION_SORT_STRENGTH', gathering = 'EXPEDITION_SORT_GATHERING', name = 'EXPEDITION_SORT_NAME'}
const PROBLEM_KEYS = {map = 'EXPEDITION_NEED_MAP', leader = 'EXPEDITION_NEED_LEADER', weak = 'EXPEDITION_WEAK', limit = 'EXPEDITION_LIMIT', busy = 'EXPEDITION_BUSY'}
const MOD_UP = Color(0.678431, 0.890196, 0.552941)
const MOD_DOWN = Color(0.878431, 0.384314, 0.313726)
const MOD_EVEN = Color(0.752941, 0.72549, 0.67451)

var view
var selected_map = null
var team = {f = [null, null, null, null, null, null], w = [null, null, null]}
var active_slot = {kind = 'f', index = 0}
var sort_mode = 'default'
var sort_cache = {}
#where the Underway panel rests; the send animation slides it from below and puts it back here
var underway_home = Vector2()


func expeditions():
	return ResourceScripts.expeditions


func data():
	return ResourceScripts.expeditions.data


func setup(view_node):
	view = view_node
	$Window/CloseButton.connect("pressed", view, "close_expeditions")
	$Window/Side/SendButton.connect("pressed", self, "send")
	$Window/Side/SortButton.connect("pressed", self, "open_sort_menu")
	$Window/Side/SortMenu.connect("id_pressed", self, "sort_chosen")
	for kind in ['f', 'w']:
		for i in range(team[kind].size()):
			var slot = slot_node(kind, i)
			slot.connect("pressed", self, "slot_pressed", [kind, i])
			slot.get_node("Remove").connect("pressed", self, "slot_cleared", [kind, i])
			slot.set_meta('slot', {kind = kind, index = i})
			slot.set_drag_forwarding(self)
	$Window/Side/Scroll.set_drag_forwarding(self)
	$Window/Side/Scroll/Grid.set_drag_forwarding(self)
	expeditions().connect("expeditions_changed", self, "on_changed")
	globals.connect("hour_tick", self, "on_changed")
	set_static_texts()
	globals.connecttexttooltip($Window/TitleRow/HelpButton, tr("EXPEDITION_HELP"), false, view.get_node("Overlay/TextTooltip"))
	underway_home = $Underway.rect_position
	visible = false


func set_static_texts():
	$Window/TitleRow/Title.text = tr("EXPEDITION_TITLE")
	$Window/Team/DurationCaption.text = tr("EXPEDITION_DURATION")
	$Window/Team/DurationHint.text = tr("EXPEDITION_DURATION_HINT")
	$Window/Maps/Header.text = tr("EXPEDITION_MAPS")
	$Window/Maps/Empty.text = tr("EXPEDITION_NO_MAPS")
	$Window/Team/FightersHeader.text = tr("EXPEDITION_FIGHTERS")
	$Window/Team/GatherersHeader.text = tr("EXPEDITION_GATHERERS")
	$Window/Team/StrengthLabel.text = tr("EXPEDITION_STRENGTH")
	$Window/Team/GatherLabel.text = tr("EXPEDITION_GATHERING")
	$Window/Team/TooWeak.text = tr("EXPEDITION_TOO_WEAK")
	$Window/Team/TooWeakHint.text = tr("EXPEDITION_TOO_WEAK_HINT")
	$Window/Side/Header.text = tr("EXPEDITION_HOUSEHOLD")
	$Window/Side/SortButton/Label.text = tr(SORT_KEYS[sort_mode])
	$Window/Side/MonsterHeader.text = tr("EXPEDITION_MONSTER_LOOT")
	$Window/Side/GatherHeader.text = tr("EXPEDITION_GATHERED")
	$Window/Side/SendButton.text = tr("EXPEDITION_SEND")
	$Underway/Header.text = tr("EXPEDITION_UNDERWAY")


func slot_node(kind, index):
	if kind == 'f':
		return get_node("Window/Team/Fighters/Slot%d" % index)
	return get_node("Window/Team/Gatherers/Slot%d" % index)


func open():
	if selected_map == null or expeditions().map_count(selected_map) <= 0:
		var owned = expeditions().owned_maps()
		selected_map = owned[0].code if !owned.empty() else null
	for kind in ['f', 'w']:
		for i in range(team[kind].size()):
			if !expeditions().can_assign(team[kind][i], kind):
				team[kind][i] = null
	visible = true
	#a window of gui_controller's, so Esc and the right click close it like any other
	if !gui_controller.windows_opened.has(self):
		gui_controller.windows_opened.append(self)
	rebuild()


func close():
	$SendFx.finish_now()
	visible = false
	$Window/Side/SortMenu.hide()
	$SlaveTooltip.hide()
	gui_controller.windows_opened.erase(self)


#the right click and Esc first skip a send animation that is still playing
func _custom_gui_controller_close():
	if $SendFx.playing:
		$SendFx.finish_now()
		return
	view.close_expeditions()


func on_changed():
	if visible:
		open()


func rebuild():
	build_maps()
	build_slots()
	build_grid()
	build_meters()
	build_finds()
	build_send()
	build_underway()


#### maps ####

func build_maps():
	var list = $Window/Maps/Scroll/List
	input_handler.ClearContainer(list)
	var owned = expeditions().owned_maps()
	var total = 0
	for entry in owned:
		total += entry.count
		var row = input_handler.DuplicateContainerTemplate(list)
		row.pressed = entry.code == selected_map
		row.get_node("Icon").texture = expeditions().map_icon(entry.code)
		row.get_node("Name").text = expeditions().place_name(entry.code)
		row.get_node("Tier").text = expeditions().tier_name(entry.code)
		row.get_node("Count").text = "×" + str(entry.count)
		row.connect("pressed", self, "select_map", [entry.code])
		globals.connectitemtooltip_v2(row, entry.item, view.get_node("Overlay/ItemTooltip"))
	$Window/Maps/Count.text = str(total)
	$Window/Maps/Empty.visible = owned.empty()


func select_map(code):
	selected_map = code
	rebuild()


#### the party ####

func build_slots():
	for i in range(data().FIGHTERS):
		fill_slot(slot_node('f', i), team.f[i], 'f', i)
	for i in range(data().GATHERERS):
		fill_slot(slot_node('w', i), team.w[i], 'w', i)
	$Window/Team/FightersCount.text = str(expeditions().compact(team.f).size()) + " / " + str(data().FIGHTERS)
	$Window/Team/GatherersCount.text = str(expeditions().compact(team.w).size()) + " / " + str(data().GATHERERS)


func fill_slot(slot, id, kind, index):
	var person = expeditions().character(id)
	var filled = person != null
	for path in ["Portrait", "Remove", "Power", "Gather"]:
		slot.get_node(path).visible = filled
	slot.get_node("Plus").visible = !filled
	slot.get_node("Active").visible = active_slot.kind == kind and active_slot.index == index
	slot.get_node("Name").text = person.get_short_name() if filled else ""
	var empty_key = "EXPEDITION_PICK_LEADER" if kind == 'f' and index == 0 else "EXPEDITION_EMPTY_SLOT"
	slot.get_node("Sub").text = "" if filled else tr(empty_key)
	var leader_slot = kind == 'f' and index == 0
	if leader_slot:
		slot.get_node("Authority").visible = filled
	person_tooltip(slot, person)
	if filled:
		slot.get_node("Portrait").texture = person.get_icon()
		fill_ratings(slot, person, expeditions().leader_mod(team.f))
		if leader_slot:
			show_mod(slot.get_node("Authority/Value"), expeditions().authority_mod(person))


#the game's character tooltip on a portrait; an emptied slot drops it
func person_tooltip(node, person):
	if node.is_connected("mouse_entered", globals, "slavetooltip"):
		node.disconnect("mouse_entered", globals, "slavetooltip")
	if person != null:
		globals.connectslavetooltip(node, person, $SlaveTooltip)


#a party slot shows the ratings after the leader's multiplier, the household grid the person's own
func fill_ratings(node, person, mod = 1.0):
	node.get_node("Power/Value").text = str(int(round(expeditions().hero_power(person) * mod)))
	var gather = "-"
	if selected_map != null:
		gather = str(stepify(expeditions().gather_rate(person, selected_map) * mod, 0.1))
	node.get_node("Gather/Value").text = gather


func show_mod(label, mod):
	label.text = "×%.1f" % mod
	var color = MOD_EVEN
	if mod > 1.0:
		color = MOD_UP
	elif mod < 1.0:
		color = MOD_DOWN
	label.set("custom_colors/font_color", color)


func authority_tooltip(person):
	var text = tr("EXPEDITION_AUTHORITY") + ": {color=yellow|" + tr("FACTORDESCRIPTS" + str(expeditions().authority_of(person))) + "}"
	return text + "\n" + tr("EXPEDITION_AUTHORITY_TIP")


func slot_pressed(kind, index):
	active_slot = {kind = kind, index = index}
	rebuild()


func slot_cleared(kind, index):
	team[kind][index] = null
	active_slot = {kind = kind, index = index}
	rebuild()


func assign(person_id):
	if !expeditions().can_assign(person_id, active_slot.kind):
		return
	for kind in ['f', 'w']:
		for i in range(team[kind].size()):
			if team[kind][i] == person_id:
				team[kind][i] = null
	team[active_slot.kind][active_slot.index] = person_id
	var next = team[active_slot.kind].find(null)
	if next >= 0:
		active_slot.index = next
	rebuild()


#### household ####

func build_grid():
	var grid = $Window/Side/Scroll/Grid
	input_handler.ClearContainer(grid, ['Tile'])
	var used = team.f + team.w
	var people = []
	sort_cache = {}
	for person in expeditions().household():
		if !used.has(person.id):
			people.append(person)
			sort_cache[person.id] = sort_key(person)
	people.sort_custom(self, "sort_people")
	#while the leader is being picked, the tiles trade gathering for authority
	var leader_pick = active_slot.kind == 'f' and active_slot.index == 0
	for person in people:
		var tile = input_handler.DuplicateContainerTemplate(grid, 'Tile')
		var free = sort_cache[person.id].free
		tile.get_node("Portrait").texture = person.get_icon()
		tile.get_node("Portrait").material = null if free else GREY
		tile.modulate = Color(1, 1, 1) if free else Color(0.6, 0.6, 0.6)
		tile.disabled = !free
		fill_ratings(tile, person)
		tile.get_node("Gather").visible = !leader_pick
		tile.get_node("Authority").visible = leader_pick
		if leader_pick:
			show_mod(tile.get_node("Authority/Value"), expeditions().authority_mod(person))
		tile.set_meta('person', person.id)
		tile.set_drag_forwarding(self)
		person_tooltip(tile, person)
		if free:
			tile.connect("pressed", self, "assign", [person.id])


#stat reads are not free, so each person is scored once per rebuild
func sort_key(person):
	var value
	match sort_mode:
		'gathering':
			value = expeditions().gather_rate(person, selected_map) if selected_map != null else 0.0
		'name':
			value = person.get_short_name()
		'strength':
			value = expeditions().hero_power(person)
		_:
			value = ResourceScripts.game_party.character_order.find(person.id)
	return {free = expeditions().can_assign(person.id, active_slot.kind), value = value}


func sort_people(a, b):
	var key_a = sort_cache[a.id]
	var key_b = sort_cache[b.id]
	if key_a.free != key_b.free:
		return key_a.free
	if sort_mode in ['name', 'default']:
		return key_a.value < key_b.value
	return key_a.value > key_b.value


#### dragging ####
#tiles, slots and the grid forward their drag calls here (set_drag_forwarding)

func get_drag_data_fw(_position, from):
	var person_id = null
	var source = null
	if from.has_meta('slot'):
		source = from.get_meta('slot')
		person_id = team[source.kind][source.index]
	elif from.has_meta('person'):
		person_id = from.get_meta('person')
		#A click targets the selected slot, but a drag can go straight to either role.
		if !expeditions().can_assign(person_id, 'f') and !expeditions().can_assign(person_id, 'w'):
			return null
	var person = expeditions().character(person_id)
	if person == null:
		return null
	from.set_drag_preview(view.make_drag_preview(person.get_icon()))
	return {expedition_person = person_id, source = source}


func can_drop_data_fw(_position, value, to):
	if typeof(value) != TYPE_DICTIONARY or !value.has('expedition_person'):
		return false
	var source = value.source
	if source != null and team[source.kind][source.index] != value.expedition_person:
		return false
	if !to.has_meta('slot'):
		return source != null
	var target = to.get_meta('slot')
	if !expeditions().can_assign(value.expedition_person, target.kind):
		return false
	#Swapping occupied slots must work for both people before either one moves.
	var displaced = team[target.kind][target.index]
	return source == null or displaced == null or expeditions().can_assign(displaced, source.kind)


func drop_data_fw(_position, value, to):
	if !can_drop_data_fw(_position, value, to):
		return
	var person_id = value.expedition_person
	var source = value.source
	if !to.has_meta('slot'):
		team[source.kind][source.index] = null
		active_slot = source.duplicate()
		rebuild()
		return
	var target = to.get_meta('slot')
	if source != null:
		team[source.kind][source.index] = team[target.kind][target.index]
	else:
		for kind in ['f', 'w']:
			var at = team[kind].find(person_id)
			if at >= 0:
				team[kind][at] = null
	team[target.kind][target.index] = person_id
	var next = team[active_slot.kind].find(null)
	if next >= 0:
		active_slot.index = next
	rebuild()


#the same drop-down as the mansion's character list
func open_sort_menu():
	var menu = $Window/Side/SortMenu
	menu.clear()
	for i in range(SORTS.size()):
		menu.add_item(tr(SORT_KEYS[SORTS[i]]), i)
		menu.set_item_as_radio_checkable(i, true)
		menu.set_item_checked(i, SORTS[i] == sort_mode)
	var button_rect = $Window/Side/SortButton.get_global_rect()
	menu.hide()
	menu.rect_global_position = button_rect.position + Vector2(0, button_rect.size.y)
	menu.popup()
	menu.set_as_minsize()
	menu.rect_size.x = max(menu.rect_size.x, button_rect.size.x)


func sort_chosen(index):
	sort_mode = SORTS[index]
	$Window/Side/SortButton/Label.text = tr(SORT_KEYS[sort_mode])
	build_grid()


#### strength, time and finds ####

func build_meters():
	var power = expeditions().party_power(team.f)
	var has_party = !expeditions().compact(team.f).empty()
	var hours = -1
	var capped = false
	var ratio = 0.0
	var share = 0.0
	if selected_map != null:
		hours = expeditions().duration_hours(selected_map, power)
		capped = expeditions().is_capped(selected_map, power)
		ratio = expeditions().strength_ratio(selected_map, power)
		share = expeditions().gather_share(selected_map, team.w, team.f)
	var leader = expeditions().character(team.f[0])
	for tag in [$Window/Team/StrengthMod, $Window/Team/GatherMod]:
		tag.visible = leader != null
		if leader != null:
			show_mod(tag.get_node("Value"), expeditions().authority_mod(leader))
			globals.connecttexttooltip(tag, authority_tooltip(leader), false, view.get_node("Overlay/TextTooltip"))
	$Window/Team/StrengthBar.value = ratio * 100.0
	$Window/Team/StrengthBar.visible = !capped
	$Window/Team/StrengthCapped.visible = capped
	$Window/Team/GatherBar.value = share / data().STOCK_CAP * 100.0
	build_min_mark()
	$Window/Team/StrengthSum/Value.text = str(int(round(power)))
	var gather_total = 0.0
	if selected_map != null:
		for id in expeditions().compact(team.w):
			gather_total += expeditions().gather_rate(expeditions().character(id), selected_map)
	$Window/Team/GatherSum/Value.text = str(stepify(gather_total * expeditions().leader_mod(team.f), 0.1))
	var weak = selected_map != null and has_party and hours < 0
	$Window/Team/TooWeak.visible = weak
	$Window/Team/TooWeakHint.visible = weak
	$Window/Team/TimeRow.visible = !weak
	$Window/Team/DurationHint.visible = !weak
	$Window/Team/TimeRow/TimeLabel.text = expeditions().hours_text(hours) if hours > 0 else "—"


#the least strength the map takes, marked on the bar with the number under it
func build_min_mark():
	var mark = $Window/Team/MinMark
	var value = $Window/Team/MinValue
	mark.visible = selected_map != null
	value.visible = selected_map != null
	if selected_map == null:
		return
	var bar = $Window/Team/StrengthBar
	var least = expeditions().anchors(selected_map).power_min
	var x = bar.rect_position.x + bar.rect_size.x * expeditions().strength_ratio(selected_map, least)
	mark.rect_position.x = round(x - mark.rect_size.x / 2)
	value.rect_position.x = round(x - value.rect_size.x / 2)
	value.text = tr("EXPEDITION_MIN") + " " + str(int(round(least)))


func build_finds():
	var monster = $Window/Side/MonsterLoot
	var gathered = $Window/Side/Gathered
	input_handler.ClearContainer(monster, ['Item', 'Unknown'])
	input_handler.ClearContainer(gathered, ['Item'])
	monster.get_node("Unknown").visible = selected_map != null
	if selected_map == null:
		return
	var item_tooltip = view.get_node("Overlay/ItemTooltip")
	for mat in data().MAPS[selected_map].mob_loot:
		if !Items.materiallist.has(mat):
			continue
		var tile = input_handler.DuplicateContainerTemplate(monster, 'Item')
		tile.get_node("Icon").texture = Items.materiallist[mat].icon
		globals.connectmaterialtooltip(tile, Items.materiallist[mat], '', 'material', item_tooltip)
	monster.move_child(monster.get_node("Unknown"), monster.get_child_count() - 1)
	globals.connecttexttooltip(monster.get_node("Unknown"), tr("EXPEDITION_UNKNOWN_FINDS"), true, view.get_node("Overlay/TextTooltip"))
	var share = expeditions().gather_share(selected_map, team.w, team.f)
	var stock = data().MAPS[selected_map].stock
	for mat in stock:
		var tile = input_handler.DuplicateContainerTemplate(gathered, 'Item')
		tile.get_node("Icon").texture = Items.materiallist[mat].icon
		tile.get_node("Count").text = "~" + str(int(round(stock[mat] * share))) if share > 0 else "–"
		globals.connectmaterialtooltip(tile, Items.materiallist[mat], '', 'material', item_tooltip)


func build_send():
	var problems = expeditions().problems(selected_map, team.f, team.w)
	$Window/Side/SendButton.disabled = !problems.empty()
	$Window/Side/Why.text = tr(PROBLEM_KEYS[problems[0]]) if !problems.empty() else ""


func send():
	var plan = send_plan()
	if !expeditions().start(selected_map, team.f, team.w):
		open()
		return
	team = {f = [null, null, null, null, null, null], w = [null, null, null]}
	active_slot = {kind = 'f', index = 0}
	if view.has_method("queue_refresh"):
		view.queue_refresh()
	open()
	link_live_nodes(plan)
	$SendFx.play(plan)


#### the send animation (expedition_send_fx.gd) ####

#what the march needs from the window as it was, taken before the send rebuilds it
func send_plan():
	var vp = get_viewport()
	var img = vp.get_texture().get_data()
	#the root viewport reads back upside down
	if !vp.render_target_v_flip:
		img.flip_y()
	var snapshot = ImageTexture.new()
	snapshot.create_from_image(img, Texture.FLAG_FILTER)
	var team_rect = $Window/Team.get_global_rect()
	var plan = {snapshot = snapshot, scale = Vector2(img.get_width(), img.get_height()) / vp.get_visible_rect().size,
		send_rect = $Window/Side/SendButton.get_global_rect(), team_rect = team_rect,
		background = expeditions().map_background(selected_map),
		caption = expeditions().place_name(selected_map) + " · " + $Window/Team/TimeRow/TimeLabel.text,
		underway = $Underway, underway_home = underway_home, underway_was_visible = $Underway.visible,
		members = [], crops = []}
	var order = 0
	for kind in ['f', 'w']:
		for i in range(team[kind].size()):
			var slot = slot_node(kind, i)
			var person = expeditions().character(team[kind][i])
			var start = 0.35
			if person != null:
				start = 0.35 + order * 0.055
				plan.members.append({texture = person.get_icon(), from = slot.get_node("Portrait").get_global_rect()})
				order += 1
			var r = slot.get_global_rect()
			#the laurels and the remove cross reach past the slot
			var grown = r.grow_individual(16, 18, 16, 0) if kind == 'f' and i == 0 else r.grow_individual(0, 12, 12, 0)
			plan.crops.append({rect = grown, start = start, length = 0.08})
	var fighters = expeditions().compact(team.f).size()
	var crops = [
		[$Window/Team/FightersHeader.get_global_rect().merge($Window/Team/FightersCount.get_global_rect()), 0.55 + (fighters - 1) * 0.055, 0.15],
		[$Window/Team/GatherersHeader.get_global_rect().merge($Window/Team/GatherersCount.get_global_rect()), 0.55 + (order - 1) * 0.055, 0.15],
		[Rect2(team_rect.position + Vector2(2, 458), team_rect.size - Vector2(4, 460)), 2.0, 0.3],
		[$Window/Maps.get_global_rect(), 0.25, 0.2],
		[$Window/Side/Scroll.get_global_rect(), 1.9, 0.3],
		[$Window/Side/MonsterHeader.get_global_rect().merge($Window/Side/Gathered.get_global_rect()), 1.9, 0.3],
		[$Window/Side/SendButton.get_global_rect().merge($Window/Side/Why.get_global_rect()), 1.9, 0.3],
	]
	for crop in crops:
		plan.crops.append({rect = crop[0], start = crop[1], length = crop[2]})
	return plan


#the rebuilt window's nodes the march animates: the spent map's count and the new Underway card
func link_live_nodes(plan):
	for row in $Window/Maps/Scroll/List.get_children():
		if row.name != 'Button' and row.visible and !row.is_queued_for_deletion() and row.pressed:
			plan.count_label = row.get_node("Count")
	var card = null
	for node in $Underway/Scroll/List.get_children():
		if node.name != 'Card' and node.visible and !node.is_queued_for_deletion():
			card = node
	if card != null:
		plan.card = card
		plan.people = card.get_node("People")
		plan.bar = card.get_node("Bar")


#### parties out ####

func build_underway():
	var list = $Underway/Scroll/List
	input_handler.ClearContainer(list, ['Card'])
	var away = expeditions().away()
	$Underway.visible = !away.empty()
	$Underway/Count.text = str(away.size()) + " / " + str(expeditions().party_limit())
	var now = ResourceScripts.game_globals.get_turn()
	for entry in away:
		var card = input_handler.DuplicateContainerTemplate(list, 'Card')
		card.get_node("Icon").texture = expeditions().map_icon(entry.map)
		card.get_node("Name").text = expeditions().place_name(entry.map)
		card.get_node("Left").text = expeditions().hours_text(max(0, int(entry.end) - now)) + " " + tr("EXPEDITION_LEFT")
		var length = max(1, int(entry.end) - int(entry.start))
		card.get_node("Bar").value = clamp(float(now - int(entry.start)) / length, 0.0, 1.0) * 100.0
		var people = card.get_node("People")
		for id in entry.fighters:
			add_underway_portrait(people, id)
		if !entry.gatherers.empty():
			input_handler.DuplicateContainerTemplate(people, 'Sep')
		for id in entry.gatherers:
			add_underway_portrait(people, id)


func add_underway_portrait(people, id):
	var person = expeditions().character(id)
	if person == null:
		return
	var portrait = input_handler.DuplicateContainerTemplate(people, 'Portrait')
	portrait.texture = person.get_icon()
