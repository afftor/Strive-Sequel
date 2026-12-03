extends Control
#One returned party at a time; src/core/expeditions.gd queues the reports and hands the next one on Collect.

const GOLD_ICON = preload("res://assets/images/iconsitems/gold.png")

var report = null
#where the banner texts rest, so a replay cut short never shifts them
var banner_home = {}


func _ready():
	$Window/CollectButton.connect("pressed", self, "collect")
	$Window/Title.text = tr("EXPEDITION_RETURNED")
	$Window/Team/Fighters/Header.text = tr("EXPEDITION_FIGHTERS")
	$Window/Team/Gatherers/Header.text = tr("EXPEDITION_GATHERERS")
	$Window/LootHeader.text = tr("EXPEDITION_LOOT")
	$Window/GatheredHeader.text = tr("EXPEDITION_GATHERED")
	$Window/CollectButton.text = tr("EXPEDITION_COLLECT")
	for node in banner_texts():
		banner_home[node] = node.rect_position
	visible = false


func expeditions():
	return ResourceScripts.expeditions


func banner_texts():
	return [$Window/Banner/Name, $Window/Banner/TierIcon, $Window/Banner/Tier, $Window/Banner/Away]


func show_report(value):
	finish_appear()
	report = value
	var code = report.map
	$Window/Banner.texture = expeditions().map_background(code)
	$Window/Banner/Name.text = expeditions().place_name(code)
	$Window/Banner/Tier.text = expeditions().tier_name(code)
	$Window/Banner/TierIcon.texture = expeditions().map_icon(code)
	$Window/Banner/Away.text = tr("EXPEDITION_AWAY") + ": " + expeditions().hours_text(int(report.hours))
	build_team()
	build_loot()
	build_gathered()
	visible = true
	input_handler.PlaySound("questcomplete")
	play_appear()


func build_team():
	var fighters = $Window/Team/Fighters/Cards
	var gatherers = $Window/Team/Gatherers/Cards
	input_handler.ClearContainer(fighters, ['Card'])
	input_handler.ClearContainer(gatherers, ['Card'])
	for i in range(report.fighters.size()):
		add_card(fighters, report.fighters[i], i == 0)
	for id in report.gatherers:
		add_card(gatherers, id, false)
	var has_gatherers = !report.gatherers.empty()
	$Window/Team/Gatherers.visible = has_gatherers
	$Window/Team/Sep.visible = has_gatherers


func add_card(row, id, leader):
	var person = expeditions().character(id)
	if person == null:
		return
	var card = input_handler.DuplicateContainerTemplate(row, 'Card')
	card.get_node("Portrait").texture = person.get_icon()
	card.get_node("LeaderFrame").visible = leader
	globals.connectslavetooltip(card, person, $SlaveTooltip)
	card.get_node("Name").text = person.get_short_name()
	card.get_node("Xp").text = "+" + str(int(report.xp.get(id, 0))) + " " + tr("EXPEDITION_XP")
	var fame = leader and str(report.fame) != ''
	card.get_node("Fame").visible = fame
	if fame:
		card.get_node("Fame").text = tr("EXPEDITION_FAME_UP") + "\n" + tr(report.fame)


func build_loot():
	var grid = $Window/Loot
	input_handler.ClearContainer(grid, ['Item'])
	if int(report.gold) > 0:
		add_tile(grid, GOLD_ICON, int(report.gold))
	for mat in report.materials:
		var tile = add_tile(grid, Items.materiallist[mat].icon, int(report.materials[mat]))
		globals.connectmaterialtooltip(tile, Items.materiallist[mat], '', 'material', $ItemTooltip)
	for entry in merged_items():
		var tile = add_tile(grid, input_handler.loadimage(entry.icon, 'icons'), int(entry.amount))
		var item = ResourceScripts.game_res.items.get(entry.id) if entry.id != null else null
		if item != null:
			#paints the gear parts in their materials and gives the tile the enchanted glow
			item.set_icon(tile.get_node("Icon"))
			globals.connectitemtooltip_v2(tile, item, $ItemTooltip)
		elif entry.get('base') != null and Items.itemlist.has(entry.base):
			globals.connecttempitemtooltip(tile, Items.itemlist[entry.base], 'geartemplate', $ItemTooltip)


#reports saved before items were merged at the source still list one row per drop
func merged_items():
	var res = []
	var by_id = {}
	for entry in report.items:
		if entry.id != null and by_id.has(entry.id):
			by_id[entry.id].amount += int(entry.amount)
			continue
		var copy = entry.duplicate()
		copy.amount = int(entry.amount)
		if entry.id != null:
			by_id[entry.id] = copy
		res.append(copy)
	return res


func build_gathered():
	var grid = $Window/Gathered
	input_handler.ClearContainer(grid, ['Item'])
	$Window/NothingGathered.visible = report.gathered.empty()
	$Window/NothingGathered.text = tr("EXPEDITION_NOTHING_GATHERED")
	for mat in report.gathered:
		var tile = add_tile(grid, Items.materiallist[mat].icon, int(report.gathered[mat]))
		globals.connectmaterialtooltip(tile, Items.materiallist[mat], '', 'material', $ItemTooltip)


func add_tile(grid, texture, amount):
	var tile = input_handler.DuplicateContainerTemplate(grid, 'Item')
	tile.get_node("Icon").texture = texture
	tile.get_node("Icon").material = null
	tile.material = null
	tile.get_node("Count").text = str(amount) if amount > 1 else ""
	return tile


#### appearing ####

func shown_children(container, template):
	var res = []
	for node in container.get_children():
		if node.name != template and node.visible and !node.is_queued_for_deletion():
			res.append(node)
	return res


func play_appear():
	var tween = $Appear
	var win = $Window
	win.rect_pivot_offset = win.rect_size / 2
	fade_in(tween, $Dim, 0.0, 0.25)
	fade_in(tween, win, 0.0, 0.25)
	tween.interpolate_property(win, "rect_scale", Vector2(0.92, 0.92), Vector2.ONE, 0.35, Tween.TRANS_BACK, Tween.EASE_OUT)
	var delay = 0.2
	for node in banner_texts():
		var home = banner_home[node]
		node.rect_position = home - Vector2(36, 0)
		fade_in(tween, node, delay, 0.3)
		tween.interpolate_property(node, "rect_position", home - Vector2(36, 0), home, 0.35, Tween.TRANS_QUART, Tween.EASE_OUT, delay)
		delay += 0.06
	delay = 0.45
	for row in [$Window/Team/Fighters/Cards, $Window/Team/Gatherers/Cards]:
		for card in shown_children(row, 'Card'):
			pop_in(tween, card, delay, 0.75)
			delay += 0.07
	delay += 0.1
	for grid in [$Window/Loot, $Window/Gathered]:
		for tile in shown_children(grid, 'Item'):
			pop_in(tween, tile, delay, 0.5)
			delay += 0.04
	fade_in(tween, $Window/CollectButton, delay, 0.3)
	tween.start()


func fade_in(tween, node, delay, length):
	node.modulate.a = 0.0
	tween.interpolate_property(node, "modulate:a", 0.0, 1.0, length, Tween.TRANS_SINE, Tween.EASE_OUT, delay)


func pop_in(tween, node, delay, from_scale):
	node.rect_pivot_offset = node.rect_min_size / 2
	node.rect_scale = Vector2(from_scale, from_scale)
	fade_in(tween, node, delay, 0.2)
	tween.interpolate_property(node, "rect_scale", Vector2(from_scale, from_scale), Vector2.ONE, 0.3, Tween.TRANS_BACK, Tween.EASE_OUT, delay)


#everything at rest, for Collect pressed while it was still coming in
func finish_appear():
	$Appear.remove_all()
	$Dim.modulate.a = 1.0
	$Window.modulate.a = 1.0
	$Window.rect_scale = Vector2.ONE
	$Window/CollectButton.modulate.a = 1.0
	for node in banner_texts():
		node.modulate.a = 1.0
		if banner_home.has(node):
			node.rect_position = banner_home[node]
	for row in [$Window/Team/Fighters/Cards, $Window/Team/Gatherers/Cards, $Window/Loot, $Window/Gathered]:
		for node in row.get_children():
			node.modulate.a = 1.0
			node.rect_scale = Vector2.ONE


func collect():
	finish_appear()
	visible = false
	$ItemTooltip.hide()
	$SlaveTooltip.hide()
	report = null
	expeditions().report_closed()
