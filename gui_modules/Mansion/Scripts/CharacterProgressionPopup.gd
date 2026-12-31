extends Control

onready var progression = $Popup/Progression
#the character stands beside the window, as they do beside the training one
onready var portrait_band = $Portrait
onready var skill_loadout = $SkillLoadout
onready var card_tween = $Popup/CardTween

var popup_target_position = Vector2.ZERO
var popup_target_margins = Rect2()
var progression_target_position = Vector2.ZERO
var open_sequence = 0
#how far the left edge is slid out for the class card, and where the nodes that hold still sit without it
var card_shift = 0.0
var card_anchored = {}


func _ready():
	$Popup/ClassesSelector.connect("pressed", self, "open_tab", ["classes"])
	$Popup/MasteriesSelector.connect("pressed", self, "open_tab", ["masteries"])
	$Popup/CloseButton.connect("pressed", self, "close")
	popup_target_margins = Rect2(
		Vector2($Popup.margin_left, $Popup.margin_top),
		Vector2($Popup.margin_right - $Popup.margin_left, $Popup.margin_bottom - $Popup.margin_top)
	)
	progression_target_position = progression.rect_position
	for node in [$Popup/MasteriesSelector, $Popup/Footer/Combat, $Popup/Footer/Magic, $Popup/Footer/Universal]:
		card_anchored[node] = node.rect_position.x
	progression.connect("class_card_toggled", self, "set_card_open")
	progression.set_popup_owner(self)
	_reset_popup_visuals()
	input_handler.register_btn_source("progression_classes_tab", self, "tut_get_classes_tab")
	input_handler.register_btn_source("progression_masteries_tab", self, "tut_get_masteries_tab")
	input_handler.register_btn_source("progression_close_button", self, "tut_get_close_button")
	input_handler.register_btn_source("mastery_invest_point", self, "tut_get_invest_point")
	for pool in POOLS:
		get_footer_points(pool).connect("pressed", progression, "invest_point", [pool])


const POOLS = ['combat', 'magic', 'universal']

#the footer button a mastery point for the shown tree would come from: its own pool first, then universal
func tut_get_invest_point():
	var person = progression.person
	if person == null:
		return null
	var pool = person.dyn_stats.tree_point_pool(progression.selected_mastery)
	return get_footer_points(pool) if pool != '' else null


func tut_get_classes_tab():
	return $Popup/ClassesSelector


func tut_get_masteries_tab():
	return $Popup/MasteriesSelector


func tut_get_close_button():
	return $Popup/CloseButton


func open(person, tab = "classes"):
	if person == null:
		return
	if skill_loadout.visible:
		skill_loadout.close()
	input_handler.interacted_character = person
	open_sequence += 1
	var sequence = open_sequence
	_reset_popup_visuals()
	$Popup/Header/CharacterName.text = person.get_full_name()
	portrait_band.show_for(person)
	show()
	raise()
	_cover_clock()
	progression.reset_popup_state()
	progression.open(person)
	open_tab(tab, false)
	progression.call_deferred("reset_popup_scrolls")
	update_footer()
	$Popup/ClassesSelector/IconViewport.scroll_vertical = 0
	call_deferred("_play_open_animation", sequence)
	if !gui_controller.windows_opened.has(self):
		gui_controller.windows_opened.append(self)


func close():
	open_sequence += 1
	$Popup/Tween.stop_all()
	$Popup/Tween.remove_all()
	_reset_popup_visuals()
	hide()
	gui_controller.windows_opened.erase(self)
	if skill_loadout.visible:
		skill_loadout.close()
	progression.reset_popup_state()
	#the doll is expensive to keep drawing, and there is nothing to stand beside once the window
	#is away
	portrait_band.hide_band()
	_uncover_clock()
	#a class or mastery bought in here changes what the mansion card shows - the level-up mark,
	#the experience strip, the class icons. The X button closes the popup on its own, so it has
	#to ask for the refresh the RMB route gets from gui_controller
	gui_controller.request_screen_refresh()


func _custom_gui_controller_close():
	close()


func open_tab(tab, animate = true):
	#a click on the tab already shown keeps it as it is, without playing the switch again
	var already_open = progression.active_tab == tab
	progression.set_active_tab(tab)
	$Popup/ClassesSelector.pressed = tab == "classes"
	$Popup/MasteriesSelector.pressed = tab == "masteries"
	update_invest_buttons()
	if animate and visible and !already_open:
		_play_tab_animation(tab)


func update_footer():
	var person = progression.person
	if person == null:
		return
	var current_exp = floor(person.get_stat("base_exp"))
	var required_exp = person.get_next_class_exp()
	$Popup/Footer/Experience.text = tr("EXPREQUIRED") + ": %d / %d" % [
		current_exp, required_exp
	]
	if current_exp >= required_exp:
		$Popup/Footer/Experience.set("custom_colors/font_color", Color(variables.hexcolordict.levelup_text_color))
	else:
		$Popup/Footer/Experience.set("custom_colors/font_color", Color(variables.hexcolordict.k_yellow))
	$Popup/Footer/Combat/Value.text = str(person.get_stat("mastery_point_combat"))
	$Popup/Footer/Magic/Value.text = str(person.get_stat("mastery_point_magic"))
	$Popup/Footer/Universal/Value.text = str(person.get_stat("mastery_point_universal"))
	$Popup/Footer/Combat/Icon.texture = images.get_icon("mastery_point_combat")
	$Popup/Footer/Magic/Icon.texture = images.get_icon("mastery_point_magic")
	$Popup/Footer/Universal/Icon.texture = images.get_icon("mastery_point_universal")
	for pool in POOLS:
		globals.connecttexttooltip(get_footer_points(pool), tr("STATMASTERY_POINT_" + pool.to_upper()) + "\n" + tr("SKILLTREE_INVEST_HINT_" + pool.to_upper()))
	update_invest_buttons()
	update_learned_classes(person)
	update_learned_masteries(person)


#on the Masteries tab a point that can go into the shown tree lights up and puts it in when clicked
func update_invest_buttons():
	var person = progression.person
	for pool in POOLS:
		var button = get_footer_points(pool)
		var can = person != null and progression.active_tab == 'masteries' and person.can_invest_tree_point(progression.selected_mastery, pool)
		button.disabled = !can
		button.get_node('Glow').visible = can


#the footer counter of a mastery point pool ('combat', 'magic', 'universal'); the skill tree page animates it
func get_footer_points(pool):
	return get_node_or_null("Popup/Footer/" + pool.capitalize())


func update_learned_classes(person):
	var container = $Popup/ClassesSelector/IconViewport/Icons
	input_handler.ClearContainer(container, ["ClassTemplate"])
	for class_code in person.get_professions():
		if !classesdata.professions.has(class_code):
			continue
		var class_data = classesdata.professions[class_code]
		var class_icon = input_handler.DuplicateContainerTemplate(container, "ClassTemplate")
		class_icon.get_node("Icon").texture = class_data.icon
		globals.connectclasstooltip(class_icon, person, class_code)


func update_learned_masteries(person):
	var container = $Popup/MasteriesSelector/IconViewport/Icons
	input_handler.ClearContainer(container, ["MasteryTemplate"])
	var learned_masteries = []
	for mastery_code in Skilldata.masteries:
		var level = int(person.get_stat("mastery_" + mastery_code))
		if level <= 0:
			continue
		learned_masteries.append({"code": mastery_code, "level": level})
	learned_masteries.sort_custom(self, "_sort_masteries_descending")
	for mastery in learned_masteries:
		var mastery_code = mastery.code
		var level = mastery.level
		var mastery_data = Skilldata.masteries[mastery_code]
		var mastery_icon = input_handler.DuplicateContainerTemplate(container, "MasteryTemplate")
		mastery_icon.get_node("Icon").texture = images.get_icon(mastery_data.icon)
		mastery_icon.get_node("Level").text = str(level)
		globals.connecttexttooltip(mastery_icon, tr(mastery_data.name))


func _sort_masteries_descending(first, second):
	if first.level == second.level:
		return str(first.code) < str(second.code)
	return first.level > second.level


func open_skill_loadout(person):
	skill_loadout.open(person)


func _play_open_animation(sequence):
	if !visible or sequence != open_sequence:
		return
	var popup = $Popup
	var tween = $Popup/Tween
	tween.stop_all()
	tween.remove_all()
	popup.rect_pivot_offset = popup.rect_size * 0.5
	var target_position = popup_target_position
	popup.rect_position = target_position + Vector2(0, 24)
	popup.rect_scale = Vector2(0.94, 0.94)
	popup.modulate = Color(1, 1, 1, 0)
	$Dim.modulate = Color(1, 1, 1, 0)
	tween.interpolate_property(popup, "rect_position", popup.rect_position, target_position, 0.28, Tween.TRANS_QUAD, Tween.EASE_OUT)
	tween.interpolate_property(popup, "rect_scale", popup.rect_scale, Vector2(1, 1), 0.28, Tween.TRANS_QUAD, Tween.EASE_OUT)
	tween.interpolate_property(popup, "modulate:a", 0.0, 1.0, 0.22, Tween.TRANS_QUAD, Tween.EASE_OUT)
	tween.interpolate_property($Dim, "modulate:a", 0.0, 1.0, 0.22, Tween.TRANS_QUAD, Tween.EASE_OUT)
	tween.start()


func _play_tab_animation(tab):
	var tween = $Popup/TabTween
	tween.stop_all()
	tween.remove_all()
	var direction = -1 if tab == "classes" else 1
	progression.rect_position = progression_target_position + Vector2(72 * direction, 0)
	progression.modulate = Color(1, 1, 1, 0)
	tween.interpolate_property(progression, "rect_position", progression.rect_position, progression_target_position, 0.24, Tween.TRANS_QUAD, Tween.EASE_OUT)
	tween.interpolate_property(progression, "modulate:a", 0.0, 1.0, 0.18, Tween.TRANS_QUAD, Tween.EASE_OUT)
	tween.start()


func _reset_popup_visuals():
	$Popup/TabTween.stop_all()
	$Popup/TabTween.remove_all()
	$Popup.margin_left = popup_target_margins.position.x
	$Popup.margin_top = popup_target_margins.position.y
	$Popup.margin_right = popup_target_margins.position.x + popup_target_margins.size.x
	$Popup.margin_bottom = popup_target_margins.position.y + popup_target_margins.size.y
	card_tween.stop_all()
	card_tween.remove_all()
	_set_card_shift(0.0)
	popup_target_position = $Popup.rect_position
	$Popup.rect_scale = Vector2.ONE
	$Popup.modulate = Color.white
	$Dim.modulate = Color.white
	progression.rect_position = progression_target_position
	progression.modulate = Color.white


#A class card opens inside the window: the left edge and the learned-classes strip slide out by its
#width while the board, the masteries strip and the point counters hold still
func set_card_open(open, animate = true):
	var target = float(progression.CARD_WIDTH) if open else 0.0
	card_tween.stop_all()
	card_tween.remove_all()
	_settle_tweens()
	if !animate or !visible:
		_set_card_shift(target)
		return
	card_tween.interpolate_method(self, "_set_card_shift", card_shift, target, 0.22, Tween.TRANS_QUAD, Tween.EASE_OUT)
	card_tween.start()


func _set_card_shift(shift):
	card_shift = shift
	$Popup.margin_left = popup_target_margins.position.x - shift
	progression.rect_position.x = progression_target_position.x + shift
	for node in card_anchored:
		node.rect_position.x = card_anchored[node] + shift
	progression.set_card_reveal(shift)


#the opening and tab animations move the same nodes: finish them at once before the edge slides
func _settle_tweens():
	if $Popup/Tween.is_active():
		$Popup/Tween.stop_all()
		$Popup/Tween.remove_all()
		$Popup.rect_scale = Vector2.ONE
		$Popup.rect_position = popup_target_position - Vector2(card_shift, 0)
		$Popup.modulate = Color.white
		$Dim.modulate = Color.white
	if $Popup/TabTween.is_active():
		$Popup/TabTween.stop_all()
		$Popup/TabTween.remove_all()
		progression.rect_position = progression_target_position + Vector2(card_shift, 0)
		progression.modulate = Color.white


func _cover_clock():
	if is_instance_valid(gui_controller.clock):
		gui_controller.clock.cover_with(self)


func _uncover_clock():
	if is_instance_valid(gui_controller.clock):
		gui_controller.clock.uncover_from(self)
