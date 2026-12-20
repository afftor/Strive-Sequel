extends Panel

const LocationTasks = preload("res://gui_modules/mansion_view/mansion_location_tasks.gd")
const GOLD = preload("res://assets/images/iconsitems/gold.png")
const WARNING = Color(1, 0.65, 0.36)
const PROGRESS = Color(0.98, 0.83, 0.52)

onready var scroll = $ScrollContainer
onready var rows = $ScrollContainer/Rows
onready var max_height = rect_size.y
var folded = false
var row_count = 0
var has_rates = false
var storage_limit = 0


func _ready():
	$Header/Title.text = _translated("TASKINFOPRODUCTION", "TASKINFORESOURCES")
	$Header/Rate.text = tr("MANSIONVIEW_PERTURN")
	$Header.connect("pressed", self, "_toggle_fold")
	globals.connect("hour_tick", self, "update_progresses")
	globals.connect("task_removed", self, "update_progresses")
	globals.connect("update_clock", self, "update_progresses")
	get_parent().connect("visibility_changed", self, "on_mansion_visibility_changed")
	_update_fold_button()


func _translated(key, fallback = ""):
	var text = tr(key)
	return tr(fallback) if text == key else text


func _update_fold_button():
	$Header/Arrow.flip_v = !folded
	globals.connecttexttooltip($Header, tr("MANSION_ACTIVITY_SERVICE_EXPAND" if folded else "MANSION_ACTIVITY_SERVICE_COLLAPSE"), true)


func _toggle_fold():
	folded = !folded
	_update_fold_button()
	_fit_panel()


#The scene reserves the full space between the scope buttons and the bottom menu.
#Move just the top edge so the plan behind unused rows remains interactive.
func _fit_panel():
	$Header/Count.text = "(%d)" % row_count
	$Header/Rate.visible = !folded and has_rates
	$Divider.visible = !folded
	scroll.visible = !folded
	var height = $Header.margin_bottom
	if !folded:
		var lines = ceil(float(row_count) / rows.columns)
		var content = rows.get_node("Button").rect_min_size.y * lines
		content += rows.get_constant("vseparation") * max(0, lines - 1)
		height = min(max_height, scroll.margin_top + content - scroll.margin_bottom)
	margin_top = margin_bottom - height


var refresh_queued = false
#asked for while the mansion was hidden behind a town or a dungeon, spent on the way back
var refresh_owed = false


#gui_controller calls update() when a window over the mansion closes; CanvasItem's only redraws
func update():
	update_progresses()


#same burst as the slave list: task_removed fires once per deleted task, and each one
#used to clear and refill the whole task container. Coalesce to one refresh per frame via
#the deferred message queue, which still flushes before the frame is drawn.
func update_progresses():
	if _turn_production_layout_locked():
		return
	if refresh_queued:
		return
	refresh_queued = true
	call_deferred("flush_queued_refresh")


func flush_queued_refresh():
	#a rebuild already ran this frame (show_task_info clears the flag)
	if !refresh_queued:
		return
	refresh_queued = false
	if _turn_production_layout_locked():
		return
	if !get_parent().is_visible_in_tree():
		refresh_owed = true
		return
	#the parent also decides visibility: the first worker on a task brings the panel out
	get_parent().rebuild_task_info()


func on_mansion_visibility_changed():
	if refresh_owed and get_parent().is_visible_in_tree():
		update_progresses()


func _turn_production_layout_locked():
	var clock = gui_controller.clock
	return is_instance_valid(clock) and clock.turn_production_layout_locked


func show_task_info():
	if _turn_production_layout_locked():
		return row_count > 0
	refresh_queued = false
	refresh_owed = false
	input_handler.ClearContainer(rows)
	#ClearContainer queues old rows for deletion, so get_child_count includes the previous frame.
	row_count = 0
	has_rates = false
	var game = ResourceScripts.game_res
	storage_limit = game.storage_limit()
	#Keep resources together at the top even while several quests are running.
	_task_rows(game, 'gathering')
	_farm_row(game)
	_task_rows(game, 'service')
	_craft_rows(game)
	_task_rows(game, 'special')
	_task_rows(game, 'recruiting')
	for ch in ResourceScripts.game_party.characters.values():
		if !ch.is_on_quest() or ch.get_quest_time_remains() <= 0:
			continue
		var title = tr("SIBLINGMODULETRAININGS") if ch.get_work() == 'learning' else tr(ch.get_work())
		var remaining = "%s %d" % [tr("QUESTDAYSLEFT").capitalize(), ch.get_quest_time_remains()]
		var row = _row("quest_" + str(ch.id), title, ch.get_icon_small(), [ch], remaining)
		var duration = ch.get_quest_time_init()
		_progress(row, duration - ch.get_quest_time_remains(), duration)
	rows.columns = 1 if row_count == 1 else 2
	if row_count == 1:
		for row in rows.get_children():
			if row.visible:
				_widen_single_row(row)
	_fit_panel()
	return row_count > 0


func _task_rows(game, kind):
	for task_id in game.active_tasks[kind]:
		var task = game.tasks_progresses.get(task_id)
		if task == null or task.status == 'completed':
			continue
		var workers = _workers(task)
		if workers.empty():
			continue
		match kind:
			'service':
				_service_row(task_id, task, workers)
			'gathering':
				_gather_row(task_id, task, workers)
			_:
				var details = tr(task.get("descript", ""))
				if kind == "recruiting":
					details = LocationTasks.location_name(task.location) + "\n" + details
				var row = _row(task_id, tr(task.name), task.icon, workers, details)
				_progress(row, task.progress, task.progress_limit)


func _widen_single_row(row):
	row.get_node("Workers").rect_position.y = 15
	var stats = row.get_node("Stats")
	stats.margin_left = 54
	stats.margin_right = -40
	stats.margin_top = 14
	var output = stats.get_node("Output")
	if row.get_meta("task_id") == "farm_idle":
		output.text = _translated("TASKINFONOPRODUCT", "CRAFTPANEL_IDLE")
	output.autowrap = false
	output.margin_top = 0
	output.margin_bottom = 28
	if stats.get_node("Stock").visible:
		output.align = Label.ALIGN_RIGHT
		output.margin_left = 80
	row.get_node("ProgressBar").margin_left = 54


func _workers(task):
	var workers = []
	for id in task.get("workers", []):
		var person = ResourceScripts.game_party.characters.get(id)
		if person != null:
			workers.append(person)
	return workers


func _row(task_id, title, texture, workers, details = "", rates = {}):
	var row = input_handler.DuplicateContainerTemplate(rows)
	row_count += 1
	row.set_meta("task_id", str(task_id))
	if texture is String:
		texture = load(texture) if texture != "" else null
	row.get_node("Icon").texture = texture
	row.get_node("Workers/Count").text = str(workers.size())
	row.get_node("Workers").visible = !workers.empty()
	if !rates.empty():
		has_rates = true
	var text = "[center]" + title + "[/center]"
	if details != "":
		text += "\n" + details
	if !workers.empty():
		text += "\n" + tr("TASKINFOWORKERS")
		if !rates.empty():
			text += "  " + tr("MANSIONVIEW_PERTURN")
		for ch in workers:
			text += "\n" + ch.get_short_name()
			if rates.has(ch.id):
				text += "  " + _rate(rates[ch.id])
			elif !rates.empty():
				text += "  " + tr("CRAFTPANEL_IDLE")
	globals.connecttexttooltip(row, text, true)
	return row


func _number(value):
	if value >= 1000:
		var magnitude = 0
		while value >= 999.5 and magnitude < ResourceScripts.custom_text.magLabels.size() - 1:
			value /= 1000.0
			magnitude += 1
		return str(stepify(value, 1.0 if value >= 10 else 0.1)) + ResourceScripts.custom_text.magLabels[magnitude]
	if value > 0 and value < 0.1:
		return "<0.1"
	return str(stepify(value, 0.1))


func _rate(value):
	return ("+" if value >= 0.1 else "") + _number(value)


func _stock_text(amount, material):
	var text = tr("TASKINFOINVENTORY") + " " + str(int(amount))
	if material:
		text += " / " + str(storage_limit)
		if amount >= storage_limit:
			text += "\n" + _translated("TASKINFOFULL")
	return text


func _stock(row, amount, full):
	var stock = row.get_node("Stats/Stock")
	stock.show()
	stock.text = _number(amount)
	#The narrowest card is 129 px with the scrollbar visible. Give large stocks
	#and two-digit crews the room normally used by the bag.
	var count = row.get_node("Workers/Count")
	var width = stock.get_font("font").get_string_size(stock.text).x + count.get_font("font").get_string_size(count.text).x
	if width <= 45:
		row.get_node("Stats/Bag").show()
	else:
		stock.margin_left = 1
	if full:
		stock.add_color_override("font_color", WARNING)
		row.get_node("Stats/Bag").modulate = WARNING


func _progress(row, value, limit):
	var bar = row.get_node("ProgressBar")
	bar.visible = limit > 0
	if limit > 0:
		bar.value = 100.0 * value / limit
	var output = row.get_node("Stats/Output")
	output.add_color_override("font_color", PROGRESS)
	output.rect_position.y = 18
	output.text = "%s/%s" % [_number(value), _number(limit)]
	if output.get_font("font").get_string_size(output.text).x > 76 and limit > 0:
		output.text = "%d%%" % int(value * 100.0 / limit)


func _warning(row, message):
	var output = row.get_node("Stats/Output")
	output.add_color_override("font_color", WARNING)
	output.text = message
	if !row.get_node("Workers").visible:
		output.add_font_override("font", preload("res://assets/Themes_v2/UNIVERSAL/PT_18.tres"))
		output.autowrap = true
		output.margin_top = -1
		output.margin_bottom = 49


func _service_row(task_id, task, workers):
	var pool = LocationTasks.service_pool_state(task_id)
	var status = pool.status if pool != null else 'ok'
	var total = 0.0
	var rates = {}
	for ch in workers:
		var value = ch.get_estimated_current_service_value()
		if status == 'empty':
			value *= variables.service_gold_exhausted_mult
		rates[ch.id] = value
		total += value
	var money = ResourceScripts.game_res.money
	var details = tr(task.name) + "\n" + _stock_text(money, false)
	if pool != null:
		details += "\n%s  %d / %d" % [tr("MANSIONVIEW_SERVICEPOOL_BAR"), pool.current, pool.max]
	var row = _row(task_id, LocationTasks.location_name(task.location), GOLD, workers, details, rates)
	_stock(row, money, false)
	var output = row.get_node("Stats/Output")
	output.text = "≈" + _number(total)
	if status != 'ok':
		output.add_color_override("font_color", WARNING)


func _gather_row(task_id, task, workers):
	var rates = {}
	for ch in workers:
		rates[ch.id] = LocationTasks.production_of(task_id, ch)
	var details = LocationTasks.location_name(task.location)
	if task.type == 'gather_limited':
		var location = ResourceScripts.world_gen.get_location_from_code(task.location)
		if location != null and location.get('gather_limit_resources', {}).has(task.job):
			details += "\n%s %d" % [tr("MANSIONVIEW_REMAINING"), location.gather_limit_resources[task.job]]
	else:
		details += "\n" + _translated("TASKINFOBATCH")
	_product_row(task_id, task.job, workers, rates, details)


func _product_row(task_id, product, workers, rates, details):
	var material = product != 'gold'
	var title = tr(Items.materiallist[product].name) if material else tr("GOLD")
	var icon = Items.materiallist[product].icon if material else GOLD
	var game = ResourceScripts.game_res
	var amount = game.materials.get(product, 0) if material else game.money
	var total = 0.0
	for value in rates.values():
		total += value
	var row = _row(task_id, title, icon, workers, details + "\n" + _stock_text(amount, material), rates)
	_stock(row, amount, material and amount >= storage_limit)
	row.get_node("Stats/Output").text = _rate(total)


#All plots share one card. Count each worker once, and each product's stock once
#even when several people make it.
func _farm_row(game):
	var workers = {}
	var rates = {}
	var products = {}
	for task_id in game.tasks_progresses:
		if !game.is_farming_work(task_id):
			continue
		for ch in _workers(game.tasks_progresses[task_id]):
			if workers.has(ch.id):
				continue
			workers[ch.id] = ch
			for product in ch.get_farming_rules():
				var rate = ch.get_progress_farm(product)
				products[product] = products.get(product, 0.0) + rate
				rates[ch.id] = rates.get(ch.id, 0.0) + rate
	if workers.empty():
		return
	var icon = preload("res://assets/images/iconsclasses/farmer.png")
	if products.empty():
		var idle = _row("farm_idle", tr("FARM_LABEL"), icon, workers.values(),
			_translated("TASKINFOFARMHINT", "MANSIONVIEW_FARMPICKHINT"))
		_warning(idle, tr("CRAFTPANEL_IDLE"))
		return
	var total = 0.0
	var stock = 0
	var full = false
	var details = tr("MANSIONVIEW_PERTURN")
	for product in products:
		var amount = game.materials.get(product, 0)
		total += products[product]
		stock += amount
		full = full or amount >= storage_limit
		details += "\n%s  [color=#83e8bf]%s[/color]   ·   %s" % [
			tr(Items.materiallist[product].name), _rate(products[product]), _stock_text(amount, true)]
	var row = _row("farming", tr("FARM_LABEL"), icon, workers.values(), details, rates)
	row.set_meta("farm_products", products.keys())
	_stock(row, stock, full)
	row.get_node("Stats/Output").text = _rate(total)


#Read the first workable order for each trade without predict_active_task(): that calls
#_active_task_find(), which pays for a recipe and changes its status just by looking at it.
func _craft_rows(game):
	var heads = {}
	var assigned = {}
	for job in game.CRAFT_JOBS:
		for id in game.crafting_lists[job]:
			var task = game.tasks_progresses.get(id)
			if task == null or task.status == 'completed':
				continue
			if !game.is_improve_task(task) and !Items.recipes.has(task.id):
				continue
			if !Items.recipe_in_season(task.id):
				_craft_row(game, id, [], "CRAFTPANEL_STATUS_OFFSEASON")
				continue
			if task.status == 'stopped' and !game.keep_order_restarts(task):
				continue
			if task.has('cap_up') and game.crafted_amount(task) >= task.cap_up:
				continue
			if task.status != 'active' and game.check_recipe_amount(task) <= 0:
				var reason = "CRAFTPANEL_STATUS_NOMAT"
				if game.is_improve_task(task):
					var cost = game.improve_step_cost(task)
					if cost != null and game.improving().short_of(cost) == ['gold']:
						reason = "CRAFTPANEL_STATUS_NOGOLD"
				_craft_row(game, id, [], reason)
				continue
			heads[job] = id
			assigned[job] = []
			break
	if heads.empty():
		return
	for task in game.tasks_progresses.values():
		if task.get('type') == 'room_work' and heads.has(task.job):
			assigned[task.job] += _workers(task)
	for ch in _workers(game.tasks_progresses.get("crafting", {})):
		for job in ch.get_job_order(false) + ch.get_job_order(true):
			if heads.has(job):
				assigned[job].append(ch)
				break
	for job in heads:
		_craft_row(game, heads[job], assigned[job], "CRAFTPANEL_STATUS_NOWORKERS" if assigned[job].empty() else "")


func _craft_row(game, id, workers, warning):
	var task = game.tasks_progresses[id]
	var details = tr(tasks.tasklist[task.job].name)
	var recipe = Items.recipes.get(task.id)
	var material = recipe != null and recipe.resultitemtype == 'material'
	var amount = game.crafted_amount(task) if recipe != null else null
	if amount != null:
		details += "\n" + _stock_text(amount, material)
	if warning != "":
		details += "\n" + tr(warning)
	var row = _row(id, game.craft_result_name(id), game.craft_result_icon(id), workers, details)
	if recipe != null and recipe.crafttype == 'modular':
		row.get_node("Icon").material = preload("res://assets/ItemShader.tres").duplicate()
	if warning != "":
		_warning(row, tr(warning))
		return
	if amount != null:
		_stock(row, amount, material and amount >= storage_limit)
	_progress(row, task.progress, task.progress_limit)


func get_turn_animation_target(task_id):
	return get_turn_animation_targets().get(str(task_id), null)


func get_turn_animation_targets():
	var targets = {}
	if !scroll.is_visible_in_tree():
		return targets
	var bounds = scroll.get_global_rect()
	for row in rows.get_children():
		if !row.visible:
			continue
		var icon = row.get_node("Icon")
		var center = icon.get_global_rect().get_center()
		if !bounds.has_point(center):
			continue
		targets[row.get_meta("task_id")] = center
		for product in row.get_meta("farm_products", []):
			targets["farming_" + product] = center
	return targets
