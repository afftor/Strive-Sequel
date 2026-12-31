extends Node

#This script handles inputs, sounds, closes windows and plays animation
#warning-ignore-all:unused_signal
#warning-ignore-all:return_value_discarded
const BuildValidator = preload("res://src/core/build_validator.gd")

var file = File.new()
var dir = Directory.new()

var TranslationData = {}

var CloseableWindowsArray = []
var MousePositionScripts = []

var CurrentScreen = 'menu'
var GameStartNode

var CurrentScene #holds reference to instanced scene
var combat_node = null

var text_field_input = false

signal StartingSequenceComplete
signal ScreenChanged
signal BuildingEntered
signal ItemObtained
signal MaterialObtained
signal ExplorationStarted
signal CombatStarted
signal CombatEnded
signal WorkerAssigned
signal SpeedChanged
signal UpgradeUnlocked
signal EventFinished
signal QuestStarted
signal QuestCompleted
signal CharacterCreated
signal CharacterUpdated
signal EnemyKilled
signal ButtonUpdated (node)
signal LootGathered
signal LocationSlavesUpdate
signal PortraitUpdate
signal update_ragdoll
signal update_itemlist
signal survival_advance
signal fighter_changed
signal clear_cashed
signal SpellUsed
signal animatedbackground_changed
#one of the doll options changed; a doll on screen re-reads them
signal doll_settings_changed
#the window changed mode or size through apply_window_mode; the options panel re-reads it
signal window_mode_changed
#the player put an item on a character; a doll showing them may pull a face at it
signal character_item_equipped(character, item)

#animations queue
signal animation_finished
signal animations_compleated
var animations_queue = []

var last_action_data = {}
var text_characters = []

var slave_list_node
#Added
var skill_list_node
var Mansion
var SlaveModule
var PreviousScene
var interacted_character


var exploration_node
var active_character
var scene_characters = []
var scene_loot
var scene_bonus_materials = {} #materials a subroom was generated holding, merged into scene_loot once
var active_area
var selected_area
var active_location
var selected_location
var active_faction = {}

var activated_skill
var target_character

var ghost_items = []#probably not in use


var encounter_win_script = null
var encounter_lose_script = null
var explore_sound = 'exploration'

var musicfading = false
var musicraising = false
var musicvalue

var selectedquest

enum {
	NODE_CLASSINFO,
	NODE_CHAT,
	NODE_TUTORIAL,
	NODE_LOOTTABLE,
	NODE_DIALOGUE,
#	NODE_DIALOGUE_T2,
	NODE_INVENTORY,
	NODE_POPUP,
	NODE_ALERT_PANEL,
	NODE_CONFIRMPANEL,
	NODE_YESNOPANEL,
	NODE_YESORNOPANEL,
	NODE_SLAVESELECT,
	NODE_SKILLSELECT,
	NODE_EVENT,
	NODE_MUSIC,
	NODE_SOUND,
	NODE_BACKGROUND_SOUND,
	NODE_TEXTEDIT,
	NODE_SLAVETOOLTIP,
	NODE_SKILLTOOLTIP,
	NODE_ITEMTOOLTIP,
#	NODE_ITEMTOOLTIP_V2,
	NODE_TEXTTOOLTIP,
	NODE_GALLERYTOOLTIP,
	NODE_CLASSTOOLTIP,
	NODE_CHARCREATE,
	NODE_CHAREDIT,
	NODE_COMBATPOSITIONS,
	NODE_COMBATPOSITIONS_DUEL,
	NODE_SYSMESSAGE,
	NODE_SLAVEMODULE,
	NODE_INVENTORY_NEW,
	NODE_SPELLS,
	NODE_MANSION_NEW,
	NODE_CLOCK,
	NODE_NAVIGATION,
	NODE_EXPLORATION,
	NODE_EXPLORATION_CITY,
	NODE_EXPLORATION_DUNGEON,
	NODE_EXPLORE_SLAVEINFO,
	NODE_GAMEMENU,
	NODE_SEX,
	NODE_DATE,
	NODE_TUTORIAL_PANEL,
	NODE_ARENA,
	NODE_HARD_TUTORIAL_PANEL,
	NODE_HARD_TUTORIAL_LIST,
	NODE_ACHI_UNLOCK,
	NODE_NUMBERSELECT,
	#Animations
	ANIM_TASK_AQUARED,
	ANIM_BATTLE_START,
	ANIM_BATTLE_DEFEAT,
	ANIM_BATTLE_RUNAWAY,
	ANIM_CLASS_ACHIEVED,
	ANIM_CLASS_UNLOCKED,
	ANIM_TASK_COMPLETED,
	ANIM_LOOT,
	ANIM_SKILL_UNLOCKED,
	ANIM_MASTER_POINT,
	ANIM_ITEM_FLIGHT,
	ANIM_FACTOR_UPGRADE,
	NODE_RACETOOLTIP,
	NODE_TRAIT_REPLACE,
	NODE_TRAIT_TRANSFER,
	NODE_STARTING_TRAITS,
} #, NODE_TWEEN, NODE_REPEATTWEEN}


var globalsettings = {
	ActiveLocalization = 'en',
	animatedbackground = false,
	mastervol = -15,
	mastermute = false,
	musicvol = -20,
	musicmute = false,
	soundvol = -15,
	soundmute = false,
	ambientvol = -16, #60% of the -40..0 slider
	ambientmute = false,

	#Window settings
	fullscreen = true,
	#which fullscreen: a borderless window over the screen instead of the video driver's own
	#fullscreen, so switching to another window is instant
	borderless_fullscreen = false,
	#what a fullscreen game draws at before it is stretched over the screen; (0, 0) is the
	#screen's own resolution. A window always draws at its own size (window_size)
	fullscreen_resolution = Vector2(0,0),
	window_size = Vector2(1366,768),
	window_pos = Vector2(0,0),

	factors_as_words = true,
	show_full_consent = false,
	disable_paperdoll = false,
	no_damage_shake = false,
	#combat animations and delays play four times faster; damage numbers keep their pace
	fast_combat = false,
	item_flight_animation = false,
	#the frame counter in the corner, off unless it is asked for
	fps_meter = false,
	#the doll breathes on its own unless it is asked not to, and a heavily
	#pregnant character darkens - both on by default, both only about the doll
	doll_idle_animation = true,
	darker_pregnancy_nipples = true,

	textspeed = 60,
	skipread = false,
	textmonocolor = false,
	warnseen = false,
	disabletips = false,

	futa = false,
	furry = true,
	furry_multiple_nipples = false,
	futa_balls = true,
	futachance = 10,
	malechance = 50,
	meowing = true,
	#user_folders_settings
	portrait_folder = 'user://portraits/',
	body_folder = 'user://bodies/',
	#mod_folder = 'user://mods/',
	disable_mods_on_update = true,

	
	grid_inventory = true,
	#the mansion's character list as one-line strips instead of cards
	compact_slave_list = false,
	
	no_breed_incompatibility = false,
	turn_based_time_flow = true,


	autosave = true,
	autosave_number = 3,
	autosave_frequency = 4,
	
	sex_filter = false, # if true skips erotic scenes that doesn't match up with masters gender
	
	generate_portraits = true,
	
	stop_log_alert = false,
	
	tutorial_prompt_seen = false

} setget settings_save

# Progress data template
var progress_data = {
	story_scenes = [],
	ero_scenes = [],
	gallery_seq = [],
	characters = [],#'amelia','duncan','sigmund','myr'
	monochrome = [],
	unique_sprites = {},#daisy = [], cali = []
	achievements = [],
	achi_bonuses = [],
	achi_points = 0,
	seen_skills = [],
	seen_trait_stages = [], # growing trait stages some character has reached; the rest show as ???
	cheat_password = "", # password entered by the player, unlocks cheats on every save
	supporter_prompt_dismissed = false, # player pressed "Don't show again" on the main menu notice
	ngplus_unlocked = false, # cheat menu opened New Game+ without the act1 achievement
	update_check_consent = null # null = not asked yet, true/false = player's answer
} setget save_progress_data

#var combat_advance = false #if any result in combat cause advance
#var combat_explore = false #if we can advance at all

var mass_select_client
var mass_select# = [{btn_node, act_node, act_func, act_args}]
var mass_cur_selected
var mass_first_selected
signal mass_select_in_act
signal mass_select_end_act

var hard_tutorial_active = false
var hard_tutorial
var hard_tutorial_btns = {
	#name = {source, get_btn_func, rect_obj, rect_func}
}

var achievements

func set_previous_scene(scene):
	PreviousScene = scene

func settings_load():
	var config = ConfigFile.new()
	if file.file_exists(variables.userfolder + "Settings.ini") == false:
		settings_save(globalsettings)
	config.load(variables.userfolder + "Settings.ini")
	var settings = config.get_section_keys("settings")
	for i in settings:
		globalsettings[i] = config.get_value("settings", i, null)
	#ambience used to play through the sound bus, so an older file hands it the sound slider's level
	if !config.has_section_key("settings", "ambientvol"):
		globalsettings.ambientvol = globalsettings.soundvol
		globalsettings.ambientmute = globalsettings.soundmute
	#updatevolume
	var counter = 0
	for i in ['master','music','sound','ambient']:
		AudioServer.set_bus_mute(counter, globalsettings[i+'mute'])
		AudioServer.set_bus_volume_db(counter, globalsettings[i+'vol'])
		counter += 1

func settings_save(value):
	globalsettings = value
	var config = ConfigFile.new()
	config.load(variables.userfolder + "Settings.ini")
	for i in globalsettings:
		config.set_value('settings', i, globalsettings[i])
	config.save(variables.userfolder + "Settings.ini")
	if CurrentScene != null and weakref(CurrentScene) != null and CurrentScene.name == 'mansion':
		CurrentScene.set_time_buttons()

func load_progress_data():
	var text
	var file = File.new()
	var parse_result
	if file.file_exists(variables.userfolder + 'progress_data'):
		file.open(variables.userfolder + 'progress_data', file.READ)
		text = file.get_as_text()
#		parse_result = parse_json(text)
		parse_result = JSON.parse(text).result
		for key in parse_result:
			var value = parse_result[key]
			if progress_data[key] is int:
				value = int(value)
			progress_data[key] = value
#		progress_data = parse_result.result
	else:
		save_progress_data(progress_data)
	file.close()

func save_progress_data(data):
	progress_data = data
	store_progress()


func update_progress_data(field, value):
	if !progress_data.has(field):
		print("Warning: progress data has no '", str(field), "' field.")
		return
	if field == 'unique_sprites':
		if typeof(value) != TYPE_DICTIONARY:
			return
		var operating_dict = progress_data[field]
		var has_new_sprites = false
		for chara in value:
			if !operating_dict.has(chara):
				operating_dict[chara] = []
			for sprite in value[chara]:
				if operating_dict[chara].has(sprite):
					continue
				operating_dict[chara].append(sprite)
				has_new_sprites = true
		if !has_new_sprites:
			return
	elif field == 'achi_points':
		progress_data[field] += value
	elif typeof(progress_data[field]) == TYPE_STRING:
		if typeof(value) != TYPE_STRING:
			return
		if progress_data[field] == value:
			return
		progress_data[field] = value
	else:
		if typeof(value) != TYPE_STRING:
			return
		if progress_data[field].has(value):
			return
		progress_data[field].push_back(value)
	store_progress()


func store_progress():
	var text
	var file = File.new()
	file.open(variables.userfolder + 'progress_data', file.WRITE)
	text = JSON.print(progress_data)
	file.store_string(text)
	file.close()

func cheats_unlocked():
	return progress_data.cheat_password == BuildValidator.CHECKSUM


#stores the checksum if the password is correct, returns whether cheats are unlocked now
func try_cheat_password(text):
	if BuildValidator.validate(text):
		unlock_cheats()
	return cheats_unlocked()


func unlock_cheats():
	update_progress_data('cheat_password', BuildValidator.CHECKSUM)


#New Game+ normally waits on the act1 achievement; this is the cheat menu's way past it.
#The password is asked for again on every read, so a hand-edited progress file cannot turn
#the flag on by itself, and revoking the code takes the bonus panel back with it.
func ngplus_cheat_active():
	return cheats_unlocked() and progress_data.ngplus_unlocked


#update_progress_data only knows how to append to lists and replace strings, so the flag is
#written the way supporter_prompt_dismissed is - straight into the dictionary, then stored.
func unlock_ngplus():
	progress_data.ngplus_unlocked = true
	store_progress()


func is_unique_sprite_unlocked(chara, sprite):
	return progress_data['unique_sprites'].has(chara) and progress_data['unique_sprites'][chara].has(sprite)

func _notification(what):
	if what == MainLoop.NOTIFICATION_WM_QUIT_REQUEST:
		quit()
#		globalsettings.window_size = OS.window_size
#		globalsettings.window_pos = OS.window_position
#		settings_save(globalsettings)
#		get_tree().quit()


func quit():
	if globals._save_thread.is_active():
		globals._save_thread.wait_to_finish()
	characters_pool.cleanup(true)
	#only a plain window's size and place are the player's own; a fullscreen, maximized or
	#minimized one would overwrite the resolution picked in the options
	if !OS.window_fullscreen and !OS.window_borderless and !OS.window_maximized and !OS.window_minimized:
		globalsettings.window_size = OS.window_size
		globalsettings.window_pos = OS.window_position
	settings_save(globalsettings)
	#get_tree().get_root().queue_free()
	get_tree().quit()


#Resolutions the options offer, as a window's size or as what a fullscreen game draws at.
#All are 16:9 like the 1920x1080 layout, so none of them letterboxes the game.
const RESOLUTIONS = [Vector2(1280, 720), Vector2(1366, 768), Vector2(1600, 900), Vector2(1920, 1080), Vector2(2560, 1440), Vector2(3200, 1800), Vector2(3840, 2160)]


#a window as tall as its screen has nowhere to put its title bar
func window_fits_screen(size, screen_size):
	return size.x <= screen_size.x and size.y < screen_size.y


#`size` if a window of it fits on the screen, otherwise the largest offered size that does.
#Older versions saved the fullscreen size as the window size, which never fits
func fitting_window_size(size, screen_size):
	if window_fits_screen(size, screen_size):
		return size
	var result = (screen_size * 0.75).floor()
	for option in RESOLUTIONS:
		if window_fits_screen(option, screen_size):
			result = option
	return result


#the windowed sizes for the screen the game is on, plus the current one if the player
#dragged the window to a size of their own
func get_window_resolutions():
	var screen_size = OS.get_screen_size(OS.current_screen)
	var result = []
	for option in RESOLUTIONS:
		if window_fits_screen(option, screen_size):
			result.append(option)
	var current = fitting_window_size(globalsettings.window_size, screen_size)
	if !result.has(current):
		result.append(current)
		result.sort()
	return result


#the layout every screen is built for: project.godot's window size
func base_resolution():
	return Vector2(ProjectSettings.get_setting("display/window/size/width"), ProjectSettings.get_setting("display/window/size/height"))


#the part of a screen of this size the game fills; the rest is black bars
func game_area(screen_size):
	var base = base_resolution()
	if screen_size.x * base.y > screen_size.y * base.x:
		return Vector2(floor(screen_size.y * base.x / base.y), screen_size.y)
	return Vector2(screen_size.x, floor(screen_size.x * base.y / base.x))


#what a fullscreen game can draw at on the screen it is on: the offered resolutions below the
#screen's own, then the screen's own as (0, 0)
func get_fullscreen_resolutions():
	var area = game_area(OS.get_screen_size(OS.current_screen))
	var result = []
	for option in RESOLUTIONS:
		if option.x < area.x and option.y < area.y:
			result.append(option)
	result.append(Vector2())
	return result


#what the game draws at now; (0, 0) when that is just the size of the window or screen
func render_resolution():
	if !globalsettings.fullscreen:
		return Vector2()
	#one picked on a bigger screen is not offered on this one, which gets its own instead
	if !get_fullscreen_resolutions().has(globalsettings.fullscreen_resolution):
		return Vector2()
	return globalsettings.fullscreen_resolution


#project.godot's own stretch: the game drawn at the window's size
func restore_project_stretch():
	var modes = {'disabled': SceneTree.STRETCH_MODE_DISABLED, '2d': SceneTree.STRETCH_MODE_2D, 'viewport': SceneTree.STRETCH_MODE_VIEWPORT}
	var aspects = {'ignore': SceneTree.STRETCH_ASPECT_IGNORE, 'keep': SceneTree.STRETCH_ASPECT_KEEP,
		'keep_width': SceneTree.STRETCH_ASPECT_KEEP_WIDTH, 'keep_height': SceneTree.STRETCH_ASPECT_KEEP_HEIGHT, 'expand': SceneTree.STRETCH_ASPECT_EXPAND}
	#clears the bars apply_render_resolution drew; the stretch below draws its own if the
	#window needs any
	VisualServer.black_bars_set_margins(0, 0, 0, 0)
	get_tree().set_screen_stretch(modes[ProjectSettings.get_setting("display/window/stretch/mode")],
		aspects[ProjectSettings.get_setting("display/window/stretch/aspect")], base_resolution(),
		ProjectSettings.get_setting("display/window/stretch/shrink"))


#Draws a fullscreen game at the resolution picked for it and stretches that over the game's
#area of the screen. The engine's '2d' stretch only ever draws at the window's own size, so
#the root viewport is set up by hand the same way '2d' sets it, just with a smaller drawing -
#and set up again after each resize, which puts the engine's values back (_on_screen_resized).
#The 'disabled' stretch underneath is there for its font oversampling: text gets rasterised
#at the size it is finally drawn at, so it stays sharp at any resolution.
func apply_render_resolution():
	var res = render_resolution()
	if res == Vector2():
		restore_project_stretch()
		return
	var base = base_resolution()
	get_tree().set_screen_stretch(SceneTree.STRETCH_MODE_DISABLED, SceneTree.STRETCH_ASPECT_KEEP, base, res.x / base.x)
	var window = OS.window_size
	var area = game_area(window)
	var margin = ((window - area) / 2).floor()
	var root = get_tree().root
	root.size = res
	root.set_attach_to_screen_rect(Rect2(margin, area))
	root.size_override_stretch = true
	root.set_size_override(true, base)
	VisualServer.black_bars_set_margins(int(margin.x), int(margin.y), int(window.x - area.x - margin.x), int(window.y - area.y - margin.y))


func _on_screen_resized():
	if render_resolution() != Vector2():
		apply_render_resolution()


#Whether a window placed at `pos` has enough of its title bar on some screen to be dragged back.
#A saved place can be off every screen: its monitor unplugged, or the resolution lowered.
#A few pixels over the top edge are fine - that is where dragging up to the top leaves a window.
func title_bar_on_screen(pos):
	var bar = Rect2(pos, Vector2(OS.get_real_window_size().x, max(OS.get_real_window_size().y - OS.window_size.y, 1)))
	for screen in OS.get_screen_count():
		var shown = Rect2(OS.get_screen_position(screen), OS.get_screen_size(screen)).clip(bar)
		if shown.size.x >= min(100, bar.size.x) and shown.size.y >= bar.size.y / 2:
			return true
	return false


#Puts the window in the mode the settings ask for. A window goes back to its saved size and
#place, or with `center` - or when that place is off the screens - to the middle of the screen
#it is on.
func apply_window_mode(center = false):
	var screen = OS.current_screen
	var screen_pos = OS.get_screen_position(screen)
	var screen_size = OS.get_screen_size(screen)
	if globalsettings.fullscreen and !globalsettings.borderless_fullscreen:
		#fullscreen first, so a borderless window does not get its frame back on the way
		OS.window_fullscreen = true
		OS.window_borderless = false
	elif globalsettings.fullscreen:
		#borderless first: leaving fullscreen with it already set keeps the window frameless
		#instead of flashing the title bar
		OS.window_borderless = true
		OS.window_fullscreen = false
		OS.window_maximized = false
		OS.window_position = screen_pos
		#Windows video drivers take a window exactly the size of the screen for exclusive
		#fullscreen - the slow alt-tab this mode is there to avoid. One row past the bottom
		#edge keeps it an ordinary window
		if OS.get_name() == "Windows":
			screen_size.y += 1
		OS.window_size = screen_size
	else:
		OS.window_fullscreen = false
		OS.window_borderless = false
		OS.window_maximized = false
		globalsettings.window_size = fitting_window_size(globalsettings.window_size, screen_size)
		OS.window_size = globalsettings.window_size
		if center or !title_bar_on_screen(globalsettings.window_pos):
			var pos = screen_pos + ((screen_size - OS.get_real_window_size()) / 2).floor()
			pos.y = max(pos.y, screen_pos.y)
			globalsettings.window_pos = pos
		OS.window_position = globalsettings.window_pos
	apply_render_resolution()
	emit_signal("window_mode_changed")


func toggle_fullscreen():
	globalsettings.fullscreen = !globalsettings.fullscreen
	apply_window_mode(true)


func _init():
	settings_load()
	OS.window_size = fitting_window_size(globalsettings.window_size, OS.get_screen_size(OS.current_screen))
	OS.window_position = globalsettings.window_pos
	settings_load()
	load_progress_data()
	
	#Storing available translations
	for i in scanfolder(variables.LocalizationFolder):
		var loc_code = i.replace(variables.LocalizationFolder, '')
		TranslationData[loc_code] = {data = [i + "/main.gd"], info = i + "/info.gd"}
		for j in dir_contents(i):
			if j.ends_with("main.gd") or j.ends_with("info.gd"):
				continue
			TranslationData[loc_code].data.push_back(j)
#			file.open(ifile, File.READ)
#			var data = file.get_as_text()
#	for i in dir_contents(LocalizationFolder):
#		TranslationData[i.replace(LocalizationFolder + '/', '').replace('.gd','')] = i

	#Applying active translation
	var activetranslation = Translation.new()
	if globalsettings.ActiveLocalization == 'cn':
		globalsettings.ActiveLocalization = 'zh'
	if TranslationData.has(globalsettings.ActiveLocalization) == false:
		globalsettings.ActiveLocalization = 'en'
	activetranslation.set_locale(globalsettings.ActiveLocalization)
	for path in TranslationData[globalsettings.ActiveLocalization].data:
		if path.find('_.gd') != -1 and variables.in_censor_mode:
			continue
		var translationscript = load(path).new()
		for i in translationscript.TranslationDict:
			activetranslation.add_message(i, translationscript.TranslationDict[i])
	TranslationServer.add_translation(activetranslation)
	change_locale()

func change_locale(locale = globalsettings.ActiveLocalization):
	TranslationServer.set_locale(locale)


func _ready():
	GUISoundManagerInit()
	#Storing available translations
	for i in scanfolder(variables.LocalizationFolder):
		var loc_code = i.replace(variables.LocalizationFolder, '')
		TranslationData[loc_code] = {data = [i + "/main.gd"], info = i + "/info.gd"}
		for j in dir_contents(i):
			if j.ends_with("main.gd") or j.ends_with("info.gd"):
				continue
			TranslationData[loc_code].data.push_back(j)
	
	connect("UpgradeUnlocked", self, "upgrade_unlocked")
	connect("animation_finished", self, "animation_queue_start_force")
	get_tree().connect("screen_resized", self, "_on_screen_resized")
	achievements = load("res://src/core/achievements.gd").new()
	achievements.prepare_data()
	start_anim_autopilot()


#Scripted animation run, only when --anim-plan is on the command line. See
#src/combat/anim_autopilot.gd; does nothing in a normal launch.
func start_anim_autopilot():
	var script = load("res://src/combat/anim_autopilot.gd")
	var path = script.plan_path()
	if path == null: return
	var pilot = script.new()
	pilot.name = 'anim_autopilot'
	add_child(pilot)
	pilot.setup(path)


func gather_skills_effects():
	for i in dir_contents(variables.SkilldataFolder):
		var tlib = load(i).new()
		for id in tlib.skills:
			Skilldata.Skilllist[id] = tlib.skills[id].duplicate(true)
		for id in tlib.effects:
			Effectdata.effect_table[id] = tlib.effects[id].duplicate(true)
		for id in tlib.atomic_effects:
			Effectdata.atomic[id] = tlib.atomic_effects[id].duplicate(true)
		for id in tlib.buffs:
			Effectdata.buffs[id] = tlib.buffs[id].duplicate(true)
		for id in tlib.stacks:
			Effectdata.stacks[id] = tlib.stacks[id].duplicate(true)


#CurrentScene keeps pointing at a screen that is already out of the tree while one
#screen is being swapped for another, and get_focus_owner() errors out on a node
#that is not in a tree. Nothing has focus at that point anyway.
func text_field_focused():
	if CurrentScene == null or !is_instance_valid(CurrentScene):
		return false
	if !(CurrentScene is Control) or !CurrentScene.is_inside_tree():
		return false
	var focused = CurrentScene.get_focus_owner()
	return focused is LineEdit or focused is TextEdit

#func _unhandled_input(event):
func _input(event):
	#the options panel is waiting for a key to bind - let it through untouched
	if hotkeys.capturing:
		return
	#a turn is processed across several frames now, so gameplay input has to stay out until
	#it finishes. gui_disable_input only covers Control input - ESC (menu -> save/load) and
	#the dialogue number keys arrive here, and would otherwise run against a half-ticked party
	if gui_controller.clock != null and is_instance_valid(gui_controller.clock) and gui_controller.clock.turn_in_progress:
		get_tree().set_input_as_handled()
		return
	if hard_tutorial_active:
		var pass_event = false
		if !hard_tutorial.active_btns.empty():
			if event.is_action_pressed("ESC"):
				hard_tutorial.on_esc()
			pass_event = event is InputEventMouseMotion
			if event.is_action("RMB"):
				#The whole gesture, not only its end. Nodes that close on a right click do it
				#from their own _input, which runs ahead of this one, so passing the release
				#alone was enough for them - but a context menu is opened from gui_input, and
				#the GUI is only dispatched after this. Swallowed here, a step that teaches
				#right clicking a portrait could never show the menu it is about.
				if hard_tutorial.is_RMB_pass():
					pass_event = true
					if event.is_action_released("RMB"):
						#this is not right, as such signal should be emited per action, not event passing
						#but for now it will do
						hard_tutorial.emit_signal("close_by_RMB")
			elif event.is_action("LMB"):
				var action
				if event.is_pressed(): action = "pressed"
				else: action = "released"
				var banned = false
				for btn_name in hard_tutorial.active_btns:
					hard_tutorial.validate_btn(btn_name)
					if hard_tutorial.get_true_rect(btn_name).has_point(event.position):
						#a barred button wins over every other rect covering the same point -
						#it is usually inside one of them, which is the whole reason it is
						#named
						if hard_tutorial.is_btn_banned(btn_name):
							banned = true
						pass_event = pass_event or hard_tutorial.is_action_pass(btn_name, action)
				if banned:
					pass_event = false
		if !pass_event:
			get_tree().set_input_as_handled()
			return
	if event.is_echo() == true && !event.is_action_type():
		return
	#rebindable keys (quicksave, mansion categories, combat skills, ...) all go through the
	#hotkeys singleton, which picks the handler by the active context. Runs ahead of the
	#current_screen guard so the global ones still work outside a loaded game
	if hotkeys.dispatch(event):
		get_tree().set_input_as_handled()
		return
	if gui_controller.current_screen == null:
		return
	for action in ['ui_accept', 'ui_left', 'ui_right']:
		if event.is_action(action) and !text_field_focused():
			get_tree().set_input_as_handled()
	for action in ['ui_cancel', 'ui_up', 'ui_down']:
		if event.is_action(action):
			get_tree().set_input_as_handled()
	#ESC/RMB are not rebindable - they are the generic 'close whatever is on top'
	if (event.is_action_pressed("ESC") || event.is_action_released("RMB")):
#		get_tree().get_root().print_tree_pretty()
		for i in get_tree().get_nodes_in_group("disable_rmb_esc"):
			if i.is_visible_in_tree():
				if gui_controller.windows_opened.size() > 0:
					gui_controller.close_top_window()
				return
		var ignore_rightclick = false
		for i in get_tree().get_nodes_in_group("ignore_rightclicks"):
			if i.get_global_rect().has_point(i.get_global_mouse_position()) && i.is_visible():
				ignore_rightclick = true
				continue
		if ignore_rightclick == false:
			if gui_controller.windows_opened.size() > 0:
				#close_top_window() asks for the screen sweep itself now, so the panel's own X
				#button reaches the same refresh this path always had
				gui_controller.close_top_window()
				return
			else:
				match gui_controller.current_screen:
					gui_controller.mansion:
						if gui_controller.mansion.Journal.is_visible_in_tree():
							gui_controller.mansion.MenuModule.open_journal(false)
							return
						if event.is_action("ESC") && gui_controller.mansion.mansion_state in ["default", "skills"]:
							if gui_controller.mansion_tutorial_panel != null && gui_controller.mansion_tutorial_panel.is_visible():
								gui_controller.mansion_tutorial_panel.hide()
								return
							gui_controller.mansion.show_menu()
						else:
							gui_controller.mansion.mansion_state_set("default")
						gui_controller.clock.raise()
					gui_controller.inventory:
						gui_controller.inventory.hide()
						gui_controller.current_screen = gui_controller.previous_screen
						if gui_controller.previous_screen == gui_controller.slavepanel:
							gui_controller.previous_screen = gui_controller.mansion
							gui_controller.slavepanel.update()
						gui_controller.current_screen.show()
						gui_controller.mansion.set_active_person(interacted_character)
						gui_controller.mansion.SlaveListModule.selected_location = "show_all"
						gui_controller.mansion.SlaveListModule.prev_selected_location = "show_all"
						gui_controller.mansion.SlaveListModule.show_location_characters()
					gui_controller.game_menu:
						gui_controller.game_menu.hide()
#						gui_controller.current_screen = gui_controller.previous_screen
					gui_controller.slavepanel:
						gui_controller.slavepanel.hide()
						# gui_controller.slavepanel.SummaryModule.selected_person = null
						gui_controller.current_screen = gui_controller.mansion
						gui_controller.mansion.set_active_person(interacted_character)
						gui_controller.current_screen.show()
						gui_controller.mansion.mansion_state_set("default")
						gui_controller.mansion.SlaveListModule.selected_location = "show_all"
						gui_controller.mansion.SlaveListModule.prev_selected_location = "show_all"
						gui_controller.mansion.SlaveListModule.show_location_characters()
					gui_controller.explore_slaveinfo:
						gui_controller.explore_slaveinfo.hide()
						gui_controller.current_screen = gui_controller.previous_screen
						gui_controller.update_modules()
						gui_controller.current_screen.show()

			if gui_controller.current_screen == gui_controller.mansion:
				gui_controller.clock.raise()
			if gui_controller.current_screen == gui_controller.exploration or gui_controller.current_screen == gui_controller.exploration_city or gui_controller.current_screen == gui_controller.exploration_dungeon:
#				var location = active_location
				var capital = false
				capital = active_location.type == "capital"
				if capital:
					gui_controller.clock.raise()
					gui_controller.clock.show()
		gui_controller.update_modules()
#	if !text_field_input:
	#dialogue options are positional ("the Nth answer"), not commands, so they stay on the
	#plain number row instead of going through the rebindable hotkey table
	if CurrentScene is Control and !text_field_focused():
		if str(event.as_text().replace("Kp ",'')) in str(range(1,9)):
			var num = event.as_text().replace("Kp ",'')
#			var tnode = get_tree().get_root().get_node_or_null("dialogue")
			var tnode = gui_controller.dialogue
			if tnode != null and tnode.visible:
				tnode.select_option(int(num) - 1)

	if mass_select_client != null:
		if (mass_select_client.get_ref() == null
				or !mass_select_client.get_ref().is_visible_in_tree()
				or (hard_tutorial_active and hard_tutorial.is_mass_select_banned())):
			stop_mass_select()
		elif event is InputEventMouseButton:
			if event.is_action_pressed("LMB"):
				emit_signal("mass_select_in_act")
				for act in mass_select:
					var btn_node = act.btn_node.get_ref()
					if (btn_node != null
							and btn_node.is_visible_in_tree()
							and btn_node.get_global_rect().has_point(event.position)
						):
						mass_cur_selected = act
						mass_first_selected = act
						break
			elif event.is_action_released("LMB"):
				mass_cur_selected = null
				mass_first_selected = null
				emit_signal("mass_select_end_act")
		elif (event is InputEventMouseMotion) and Input.is_action_pressed("LMB"):
			var new_selected
			for act in mass_select:
				var btn_node = act.btn_node.get_ref()
				if (btn_node != null
						and btn_node.is_visible_in_tree()
						and btn_node.get_global_rect().has_point(event.position)
					):
					new_selected = act
					break
			if mass_first_selected:
				if (!new_selected
						or mass_first_selected.btn_node.get_ref() != new_selected.btn_node.get_ref()):
					mass_first_selected.act_node.get_ref().callv(mass_first_selected.act_func, mass_first_selected.act_args)
					mass_first_selected = null
			if (new_selected
					and (!mass_cur_selected
					or mass_cur_selected.btn_node.get_ref() != new_selected.btn_node.get_ref())
				):
				new_selected.act_node.get_ref().callv(new_selected.act_func, new_selected.act_args)
			mass_cur_selected = new_selected



func _process(delta):
	for i in CloseableWindowsArray:
		if typeof(i) == TYPE_STRING: continue
		if i.is_visible_in_tree() == false:
			i.hide()
	soundcooldown -= delta

	for i in MousePositionScripts:
		if check_mouse_in_nodes(i.nodes) == false:
			i.targetnode.call(i.script)
			MousePositionScripts.erase(i)

	if musicfading:
		AudioServer.set_bus_volume_db(1, AudioServer.get_bus_volume_db(1) - delta*50)
		if AudioServer.get_bus_volume_db(1) <= -80:
			musicfading = false
	if musicraising:
		AudioServer.set_bus_volume_db(1, AudioServer.get_bus_volume_db(1) + delta*100)
		if AudioServer.get_bus_volume_db(1) >= input_handler.globalsettings.musicvol:
			AudioServer.set_bus_volume_db(1, input_handler.globalsettings.musicvol)
			musicraising = false




func LockOpenWindow():
	CloseableWindowsArray.append('lock')

func UnlockOpenWindow():
	var node = CloseableWindowsArray.back()
	if typeof(node) == TYPE_STRING:
		CloseableWindowsArray.pop_back();

func OpenClose(node):
	node.show()
	ResourceScripts.core_animations.OpenAnimation(node)
	CloseableWindowsArray.append(node)

func Close(node):
	if gui_controller.windows_opened.has(node):
		gui_controller.windows_opened.erase(node)
	CloseableWindowsArray.erase(node)
	ResourceScripts.core_animations.CloseAnimation(node)

func Open(node):
	if CloseableWindowsArray.has(node):
		return
	ResourceScripts.core_animations.OpenAnimation(node)
	CloseableWindowsArray.append(node)

func ShowLoadScreen():
	CloseableWindowsArray.clear()
	dialogue_array.clear()
	#the dialogue node is destroyed by the swap and will never call event_finished(), so the
	#flag has to be dropped here or nothing ever drains the queue again
	event_is_active = false
	active_event_code = ''
	var loadscreen = load(ResourceScripts.scenedict.loadscreen).instance()
	get_tree().get_root().add_child(loadscreen)
	CurrentScene = loadscreen
	return loadscreen


func ShowLoadScreenWithTransition(duration = 0.3):
	# Swap screens at the opaque midpoint. Adding LoadScreen immediately after the old
	# BlackScreenTransition() put it above the black overlay and made the fade invisible.
	var blackscreen = load(ResourceScripts.scenedict.black).instance()
	var root = get_tree().get_root()
	root.add_child(blackscreen)
	yield(ResourceScripts.core_animations.UnfadeAnimation(blackscreen, duration), "completed")
	var loadscreen = ShowLoadScreen()
	loadscreen.prepare_loading(0)
	root.move_child(blackscreen, root.get_child_count() - 1)
	ResourceScripts.core_animations.FadeAnimation(blackscreen, duration)
	yield(get_tree().create_timer(duration + 0.05), "timeout")
	blackscreen.queue_free()
	return loadscreen


func ChangeScene(name):
	var loadscreen = yield(ShowLoadScreenWithTransition(0.3), "completed")
	loadscreen.goto_scene(ResourceScripts.scenedict[name])

func GetTweenNode(node): #not compartible with get_spec_node due to not linking new node to root
	var tweennode
	if node.has_node('tween'):
#	if false:
		tweennode = node.get_node('tween')
	else:
		tweennode = Tween.new()
		tweennode.name = 'tween'
		node.add_child(tweennode)
	return tweennode

func GetRepeatTweenNode(node): #not compartible with get_spec_node due to not linking new node to root
	var pos = node.rect_position
	var tweennode
	if node.has_node('repeatingtween'):
		tweennode = node.get_node("repeatingtween")
		tweennode.repeat = true
	else:
		tweennode = Tween.new()
		tweennode.repeat = true
		tweennode.name = 'repeatingtween'
		node.add_child(tweennode)
	return tweennode

func StopTweenRepeat(node):
	var tween = GetRepeatTweenNode(node)
	tween.seek(0)
	tween.set_active(false)
	tween.remove_all()

#Music
func SetMusicRandom(category):
	var track = audio.music_categories[category]
	track = random_from_array(track)
	SetMusic(track)

func SetMusic(name, store = false, delay = 0):
	if name == "stop":
		StopMusic()
		return
	if !audio.music.has(name):
		print("can't find track: " + name)
		return
	yield(get_tree().create_timer(delay), 'timeout')
	musicraising = true
	var musicnode = get_spec_node(self.NODE_MUSIC) #GetMusicNode()
	var tmp = audio.get_music(name)
	if  musicnode.stream != null and musicnode.stream.resource_path == tmp.resource_path:
		return
	musicnode.stream = tmp
	if store:
		explore_sound = name
	musicnode.play(0)

func StopMusic(instant = false):
	if instant:
		musicfading = false
		#before the first track there is no player to stop, and making one here would fail when
		#called from a _ready: the root takes no children while it sets up the scene
		var musicnode = get_tree().get_root().get_node_or_null(ResourceScripts.node_data[self.NODE_MUSIC].name)
		if musicnode != null:
			musicnode.stop()
			musicnode.stream = null #SetMusic skips the track it finds loaded, so a stopped one must go
		return
	musicfading = true

func GetMusicNode(): #get_spec_node(input_handler.NODE_MUSIC)
	var node = get_tree().get_root()
	var musicnode
	if node.has_node('music'):
		musicnode = node.get_node('music')
	else:
		musicnode = AudioStreamPlayer.new()
		musicnode.name = 'music'
		musicnode.bus = 'Music'
		node.call_deferred('add_child', musicnode)
	return musicnode

#Sounds
func GUISoundManagerInit():
	get_tree().connect("node_added", self, 'GUISoundManager')


func GUISoundManager(nd):
	for group in variables.GUISounds:
		if nd.is_in_group(group):
			nd.connect('pressed', self, 'PlaySound', [variables.GUISounds[group]])


func PlaySound(name, delay = 0):
	yield(get_tree().create_timer(delay), 'timeout')
	var soundnode = get_spec_node(self.NODE_SOUND) #GetSoundNode()
	soundnode.stream = audio.sounds[name]
	soundnode.pitch_scale = 1.0
	if audio.random_pitch_sounds.has(name):
		var pitch_randomness = audio.random_pitch_sounds[name]
		soundnode.pitch_scale = rand_range(1.0 - pitch_randomness, 1.0 + pitch_randomness)
	soundnode.seek(0)
	soundnode.play(0)
	yield(soundnode, 'finished')
	soundnode.queue_free()


func PlayBackgroundSound(name):
	var soundnode = get_spec_node(self.NODE_BACKGROUND_SOUND) #GetSoundNode()
	soundnode.stream = audio.background_noise[name]
	soundnode.seek(0)
	soundnode.play(0)

func StopBackgroundSound():
	var soundnode = get_spec_node(self.NODE_BACKGROUND_SOUND) #GetSoundNode()
	soundnode.stop()

func ResumeBackgroundSound():
	var soundnode = get_spec_node(self.NODE_BACKGROUND_SOUND) #GetSoundNode()
	soundnode.play(0)

var soundcooldown = 0

func PlaySoundIsolated(sound, cooldown):
	if soundcooldown > 0:
		return
	PlaySound(sound)
	soundcooldown = cooldown


func ShowSkillSelectPanel(person, type, TargetNode, TargetFunction): #very strange container method
	var node = get_spec_node(self.NODE_SKILLSELECT) #GetSkillSelectNode()
	node.open(person, type, TargetNode, TargetFunction)

func ShowSlaveSelectPanel(TargetNode, TargetFunction, reqs = [], allowcancel = false, challenge = null, prompt = ''): #just a strange container method
	var node = get_spec_node(self.NODE_SLAVESELECT) #GetSlaveSelectNode()
	append_not_duplicate(gui_controller.windows_opened, node)
	node.open(TargetNode, TargetFunction, reqs, allowcancel, challenge, prompt)



#Item shading function

func itemshadeimage(node, item):
	var shader = preload("res://assets/ItemShader.tres").duplicate()
	var icon
	var is_template = false
	if typeof(item.icon) == TYPE_STRING:
		icon = load(item.icon)
	else:
		icon = item.icon
		is_template = true
	if node.get_class() == "TextureButton":
		node.texture_normal = icon
	else:
		node.texture = icon
	if node.material != shader:
		node.material = shader
	else:
		shader = node.material
	if is_template == false:
		for i in item.parts:
			var part = 'part' +  str(item.partcolororder[i]) + 'color'
			var color = Items.materiallist[item.parts[i]].color
			node.material.set_shader_param(part, color)


func operate(operation, value1, value2):
	var result

	match operation:
		'eq':
			result = value1 == value2
		'neq':
			result = value1 != value2
		'gte':
			result = value1 >= value2
		'gt':
			result = value1 > value2
		'lte':
			result = value1 <= value2
		'lt':
			result = value1 < value2
		'has':
			result = value1.has(value2)
		'hasno':
			result = !value1.has(value2)
		'mask':
			result = (int(value1) & int(value2)) != 0
		'in':
			result = value1 in value2
	return result


func operant_translation(operant):
	var text = ''
	match operant:
		'gte':
			text = tr("OPERANTATLEAST")
		'lte':
			text = tr("OPERANTATMOST")
		'in':
			text = ""#tr("OPERANTONEOF")
		'gt':
			text = tr("OPERANTMORE")
		'lt':
			text = tr("OPERANTLESS")
		'eq':
			text = tr("OPERANTEQ")
		'neq':
			text = tr("OPERANTNEQ")
	return text

func math(operation, value1, value2):
	match operation:
		'+':
			value1 += value2
		'-':
			value1 -= value2
		'*':
			value1 *= value2
		'/':
			value1 /= value2
		'=':
			value1 = value2
	return value1

func string_to_math(value = 0, string = ''):
	var modvalue = float(string.substr(1, string.length()))
	var operator = string[0]

	match operator:
		'+':value += modvalue
		'-':value -= modvalue
		'*':value *= modvalue
		'/':value /= modvalue
		'_':value = max(value, modvalue)
		'^':value = min(value, modvalue)
		_: value = string
	return value


func weightedrandom_dict(dict, generator = null): #uses dict of value:weight, returns value
	var temp = []
	for i in dict:
		temp.push_back([i, dict[i]])
	return weightedrandom(temp, generator)


func weightedrandom(array, generator = null): #uses an array of [value, weight] with value being returned according to weight change
	if array.empty(): return null
	var total = 0
	var counter = 0
	for i in array:
		total += i[1]
	var random
	if generator != null:
		random = generator.randf_range(0, total)
	else:
		random = rand_range(0,total)
	for i in array:
		if counter + i[1] >= random:
			return i[0]
		counter += i[1]


func random_from_array(array, generator = null):
	var id
	if generator != null:
		id = generator.randi_range(0, array.size() - 1)
	else:
		id = randi() % array.size()
	return array[id]


func array_shuffle(arr, generator): #for deterministic shuffling
	var res = []
	var pool = []
	for i in range(arr.size()):
		pool.push_back(i)
	while !pool.empty():
		var id = random_from_array(pool, generator)
		pool.erase(id)
		res.push_back(arr[id])
	return res


func open_shell(string):
	var path = string
	match string:
		'Itch':
			path = 'https://strive4power.itch.io/strive-conquest'
		'Patreon':
			path = 'https://www.patreon.com/maverik'
		'PatreonCode':
			path = 'https://www.patreon.com/posts/new-password-18830450'
		'SubscribestarCode':
			path = "https://subscribestar.adult/posts/1394420"
		'Discord':
			path = "https://discord.gg/VXSx9Zk"
		'Wiki':
			path = "https://strivegames.miraheze.org/wiki/Main_Page"
		'Subscribestar':
			path = "https://subscribestar.adult/maverik"
		'X':
			path = "https://x.com/maveriks4p"
	OS.shell_open(path)

func SystemMessage(text, time = 4):
	get_spec_node(self.NODE_SYSMESSAGE).show_message(text, time)

func ShowOutline(node):
	node.material = load('res://assets/portret_shader.tres').duplicate()
	node.material.set_shader_param('opacity', 1)

func HideOutline(node):
	node.material.set_shader_param('opacity', 0)

func ConnectSound(node, sound, action):
	node.connect(action, self, 'PlaySound', [sound])

#Slave Panel

func ShowSlavePanel(person): #not fully node getter
	if gui_controller.slavepanel == null:
		gui_controller.slavepanel = get_spec_node(self.NODE_SLAVEMODULE)
	gui_controller.slavepanel.raise()
	gui_controller.slavepanel.open(person)


func calculate_number_from_string_array(arr, caster, target):
	var array = arr.duplicate()
	if array is Dictionary:
		if target.checkreqs(array.condition):
			array = array.value
		else:
			array = array.altvalue
	if typeof(array) != TYPE_ARRAY:
		return float(array)
	var endvalue = 0
	var singleop = ''
	var firstrun = true
	for i in array:
		if typeof(i) == TYPE_ARRAY:
			i = str(calculate_number_from_string_array(i, caster, target))
		if i in ['+','-','*','/']:
			singleop = i
			continue
		var modvalue = i
		if (i.find('caster') >= 0) or (i.find('target') >= 0):
			i = i.split('.')
			if i[0] == 'caster':
				modvalue = str(caster.get_stat(i[1]))
			elif i[0] == 'target':
				modvalue = str(target.get_stat(i[1]))
		elif (i.find('random') >= 0):
			i = i.split(' ')
			modvalue = str(globals.rng.randi_range(0, int(i[1])))
		if singleop != '':
			endvalue = string_to_math(endvalue, singleop+modvalue)
			singleop = ''
			continue
		if !modvalue[0].is_valid_float():
			if modvalue[0] == '-' && firstrun == true:
				endvalue += float(modvalue)
			else:
				endvalue = string_to_math(endvalue, modvalue)
		else:
			endvalue += float(modvalue)
		firstrun = false
	return endvalue


var dialogue_array = []
var event_is_active = false
var active_event_code = '' #scene code currently on screen, '' for direct-type scenes


func interactive_message(code, type = '', args = {}):
	dialogue_array.append({code = code, type = type, args = args})
	start_event_attempt()

func interactive_message_follow(code, type, args): #not safe
	start_event(code, type, args)

func event_finished():
	event_is_active = false
	active_event_code = ''
	start_event_attempt()

#true while the scene is either on screen or still waiting its turn in dialogue_array
func event_awaiting_display(code):
	if event_is_active and active_event_code == code:
		return true
	for i in dialogue_array:
		if typeof(i.code) == TYPE_STRING and i.code == code:
			return true
	return false

func start_event_attempt():
	if gui_controller.clock != null:
		gui_controller.clock.continue_timer = true
	if dialogue_array.size() > 0:
		if event_is_active == true:
#			yield(self, "EventFinished")
			#yield is pointless here because of no code after it
			return
		else:
			var event = dialogue_array[0]
			start_event(event.code, event.type, event.args)
			dialogue_array.erase(event)



func start_event(code, type, args):
	event_is_active = true
	var data
	if type == 'direct':
		data = code
		active_event_code = ''
	else:
		#last line of defence for a code nothing answers to. The callers that queue events now
		#drop such codes themselves, but reaching the lookup below with one used to abort this
		#function and leave event_is_active set, which stops every later event from opening.
		#start_event_attempt() is deliberately not re-entered here - it has not struck this
		#entry off dialogue_array yet, so calling it would pick the same code straight back up
		if !scenedata.scenedict.has(code):
			print("event requested with no scene for code: " + str(code))
			event_is_active = false
			active_event_code = ''
			return
		data = scenedata.scenedict[code].duplicate(true)
		active_event_code = code
		if !ResourceScripts.game_progress.seen_events.has(code):
			ResourceScripts.game_progress.seen_events.push_back(code)
		if args.has('timed_event'):
			ResourceScripts.game_progress.consume_timed_event(code)
		if args.has('start_dialogue_option'):
			data.start_dialogue_option = args.start_dialogue_option
	#it seems to be a good idea, to set scene_characters and active_character here
	#instead of setting them manually prior interactive_message()
	if args.has('scene_characters_add'):
		for char_id in args.scene_characters_add:
			var chara = characters_pool.get_char_by_id(char_id)
			if !scene_characters.has(chara):
				scene_characters.push_back(chara)
	if args.has('set_active_character'):
		active_character = characters_pool.get_char_by_id(args.set_active_character)
	
	gui_controller.dialogue = get_spec_node(self.NODE_DIALOGUE)
#	if data.has('opp_characters'):
#		for i in data.opp_characters:
#			match i.type:
#				'pregen':
#					scene_characters.append(make_story_character(i.value))
	match type:
		'social_skill':
			#chars can now translate() text by numbered tags. Refactor advised
			for i in variables.dynamic_text_vars:
				data.text = data.text.replace("[" + i + '1' + ']', "[" + i + "]")
			data.text = args.name1.translate(data.text)
			for i in variables.dynamic_text_vars:
				data.text = data.text.replace("[" + i + '2' + ']', "[" + i + "]")
			data.text = args.name2.translate(data.text)
			scene_characters.append(args.name1)
			if args.has("bonustext"):
				data.text += args.bonustext
			if args.has('repeat'):
				data.options.append({code ='repeat', text = tr('DIALOGUEREPEATACTION'), disabled = !args.repeat})
		'scene_character_event':
			for i in range(0, scene_characters.size()):
				data.text = scene_characters[i].translate(data.text)
		'char_translate':
			active_character = args.ch
		'multichar_event':
			scene_characters.clear()
			scene_characters.push_back(characters_pool.get_char_by_id(args.char1))
			scene_characters.push_back(characters_pool.get_char_by_id(args.char2))
			active_character = characters_pool.get_char_by_id(args.char2)
		'char_event':
			scene_characters.clear()
			for ch in args.scene_chars:
				scene_characters.push_back(characters_pool.get_char_by_id(ch))
		'quest_finish_event':
			data.text = data.text.replace("[dungeonname]", args.locationname)
		'childbirth':
			active_character = args.pregchar
			active_character.set_stat('metrics_birth', active_character.get_stat('metrics_birth') + 1)
			var baby = ResourceScripts.game_party.babies[active_character.get_stat('pregnancy_baby')]
			#select_tutelage checks scene_characters[0] and sends everyone in the list to the course
			#picked, so nobody left over from an earlier scene may stand in front of the baby
			scene_characters.clear()
			scene_characters.append(baby)
		'event_selection':
			data.location = active_location
		'loot':
			match args.loot_data.type:
				'tableloot':
#					scene_loot = world_gen.make_chest_loot(weightedrandom(args.loot_data.pool))
					pass
		'area_oneshot_event':
			for i in active_area.events:
				if i.code == code:
					active_area.events.erase(i)
					break
		'location_purchase_event':
			var loc_data = ResourceScripts.world_gen.get_location_from_code(selected_location)
			data.text = tr(data.text)
			data.text = data.text.replace("[areaname]", tr(selected_area.name)).replace('[locationname]', tr(loc_data.name)).replace('[locationdescript]',tr(loc_data.descript)).replace("[locationtypename]", tr(loc_data.classname))
	
	gui_controller.dialogue.open(data)


func interactive_message_custom(data): #not safe
	event_is_active = true
	var scene = get_spec_node(self.NODE_DIALOGUE)
	scene.open(data.duplicate(true))

func interactive_dialogue_start(code, stage): #not safe
	event_is_active = true
	var scene = get_spec_node(self.NODE_DIALOGUE)
	scene.dialogue_next(code, stage)


func ActivateTutorial(code):
	if ResourceScripts.game_progress.active_tutorials.has(code) == false && ResourceScripts.game_progress.seen_tutorials.has(code) == false:
		ResourceScripts.game_progress.active_tutorials.append(code)
	if gui_controller.mansion_tutorial_panel == null:
		gui_controller.mansion_tutorial_panel = get_spec_node(self.NODE_TUTORIAL_PANEL, null, false, false)
	if ResourceScripts.game_progress.show_tutorial && !ResourceScripts.game_progress.seen_tutorials.has(code):
		gui_controller.mansion_tutorial_panel.open(code)
		if !gui_controller.windows_opened.has(gui_controller.mansion_tutorial_panel):
			gui_controller.windows_opened.append(gui_controller.mansion_tutorial_panel)


func get_combat_node():
	var window
	var node = get_tree().get_root()
	if node.has_node('combat'):
		window = node.get_node('combat')
	else:
		window = load(ResourceScripts.scenedict.combat).instance()
		window.name = 'combat'
		node.add_child(window)
		#node.call_deferred('add_child',window)
	window.raise()
	return window

func AddPanelOpenCloseAnimation(node): #idk how this should work overall, but i cant remove it (and i want to remove it)
	if node.get_script() == null:
		node.set_script(ResourceScripts.scriptdict.closingpanel)
		node._ready() #i dont care about breaking anything with commenting this line - _ready SHOULD NEVER BE CALLED MANUALLY!!

func get_person_for_chat(array, event, bonus_args = []):
	var allowed_array = []
	var weight = 0
	for i in array:
		var person = characters_pool.get_char_by_id(i)
		if person.has_profession('master'):
			continue
		weight = 1
		allowed_array.append([person, weight])

	var person = weightedrandom(allowed_array)
	if person != null:
		add_random_chat_message(person, event, bonus_args)

func add_random_chat_message(person, event, bonus_args = []):
	if person.has_profession('master'): return
	var node = get_spec_node(self.NODE_CHAT)
	node.show_chat_line(person, event)

func get_random_chat_line(person, event):
	var node = get_spec_node(self.NODE_CHAT)
	return node.return_chat_line(person, event)

func repeat_social_skill():
	if last_action_data.code == 'social_skill':
		last_action_data.caster.use_social_skill(last_action_data.skill,last_action_data.target)
		rebuild_skill_list()

func update_slave_list():
	slave_list_node.update()
	if gui_controller.mansion.has_method("update_legacy_slave_panel"):
		gui_controller.mansion.update_legacy_slave_panel()
	else:
		gui_controller.mansion.SlaveModule.show_slave_info()

func rebuild_slave_list():
	slave_list_node.rebuild()

#a bedless night can send several people away at once - one rebuild at the end of the frame, not one each
func queue_slave_list_rebuild():
	slave_list_node.queue_rebuild()


func rebuild_skill_list():
	skill_list_node.build_skill_panel()

func update_slave_panel():
	if gui_controller.slavepanel == null:
		gui_controller.slavepanel = get_spec_node(self.NODE_SLAVEMODULE)
	if gui_controller.slavepanel.visible == true:
		gui_controller.slavepanel.update()

func check_mouse_in_nodes(nodes):
	var check = false
	for i in nodes:
		if weakref(i) != null:
			if i.get_global_rect().has_point(CurrentScene.get_global_mouse_position()):
				check = true
	return check

func text_cut_excessive_lines(text:String):
	while text.ends_with(" ") || text.ends_with("\n"):
		text.erase(text.length()-1, text.length())
	return text

func text_form_recitation(string_array):
	var text = ""
	if string_array.size() == 1:
		text = string_array[0]
	else:
		for i in string_array:
			var last = false
			if i == string_array.back():
				text = text.substr(0,text.length()-2)
				if string_array.size() > 1:
					text += ' and ' + i
			else:
				text += i + ", "

	return text

#set while a _ready builds something that talks back: the root takes no children mid-_ready
var defer_spec_node_mount = false
var deferred_spec_nodes = {}
var spec_node_layers = {}


#A window that has to clear the mansion's room card needs a canvas layer of its own: the card
#sits on layer 3 (mansion_view.tscn's Overlay) and in Godot 3 the layer number beats tree order
#outright, so raise() among the root's children can never lift a window past it. An entry in
#node_data asks for one with 'layer'; the layer becomes the window's parent rather than a node
#inside its scene, because a CanvasLayer has no visibility of its own in this engine - hung
#inside the window it would leave show() and hide() controlling nothing.
func get_spec_node_parent(type):
	var root = get_tree().get_root()
	var data = ResourceScripts.node_data[type]
	if !data.has('layer'):
		return root
	var holder_name = data.name + '_layer'
	var holder = root.get_node_or_null(holder_name)
	#The holder is asked for again before it is in the tree whenever the mount is deferred.
	if holder == null and is_instance_valid(spec_node_layers.get(holder_name)):
		holder = spec_node_layers[holder_name]
	if holder == null:
		holder = CanvasLayer.new()
		holder.name = holder_name
		spec_node_layers[holder_name] = holder
		if defer_spec_node_mount:
			root.call_deferred("add_child", holder)
		else:
			root.add_child(holder)
	holder.layer = data.layer
	return holder


func get_spec_node(type, args = null, raise = true, unhide = true):
	var window
	var node = get_spec_node_parent(type)
	for n in modding_core.gui_nodes:
		if n.name == ResourceScripts.node_data[type].name and !ResourceScripts.node_data[type].has('no_return'):
			window = n
			node.add_child(window)
			modding_core.gui_nodes.erase(window)
			break

	if node.has_node(ResourceScripts.node_data[type].name) and !ResourceScripts.node_data[type].has('no_return'):
		window = node.get_node(ResourceScripts.node_data[type].name)
		#node.remove_child(window)
	elif window == null and is_instance_valid(deferred_spec_nodes.get(ResourceScripts.node_data[type].name)):
		window = deferred_spec_nodes[ResourceScripts.node_data[type].name]
	elif window == null:
		match ResourceScripts.node_data[type].mode:
			'scene':
				window = ResourceScripts.node_data[type].scene.instance()
				window.visible = unhide
			'node':
				window = ResourceScripts.node_data[type].node.new()
		window.name = ResourceScripts.node_data[type].name
		if defer_spec_node_mount:
			deferred_spec_nodes[window.name] = window
			node.call_deferred("add_child", window)
		else:
			node.add_child(window) #adding more than one sysmessages at one frame causes error here
	if raise: 
#		print(window.name)
		window.raise()
	if ResourceScripts.node_data[type].has('args'):
		for param in ResourceScripts.node_data[type].args:
			window.set(param, ResourceScripts.node_data[type].args[param])
	if ResourceScripts.node_data[type].has('calls'):
		if args == null: args = []
		window.callv(ResourceScripts.node_data[type].calls, args)
	elif args != null:
		for param in args:
			window.set(param, args[param])
	return window


func finish_combat():
	emit_signal("CombatEnded", combat_node.encountercode, true)
	SetMusic(explore_sound, true)
	
	if encounter_win_script != null and !encounter_win_script.empty():
		globals.common_effects(encounter_win_script.duplicate(true))
		encounter_win_script = null
		globals.check_events("finish_combat")
		return
	if active_location.has('scriptedevents') && globals.check_events("finish_combat") == true:
		yield(input_handler, 'EventFinished') #actually not correct, but fail case never fires
	
	if gui_controller.exploration_dungeon != null:
		gui_controller.exploration_dungeon.move_to_room()
#	combat_explore = false


func finish_quest_dungeon(args):
	autocomplete_quest(args.id)


func finish_quest_location(args):
	autocomplete_quest(args.id)
	#autocomplete_quest() can now remove location
#	exploration_node.clear_dungeon_confirm()

func mark_quest_location_completed(args):
	var questdata = ResourceScripts.game_world.get_quest_by_id(args.id)
	if questdata == null:
		return
	for req in questdata.requirements:
		if req.code == 'complete_location':
			req.completed = true

func autocomplete_quest(q_id):
	var questdata = ResourceScripts.game_world.get_quest_by_id(q_id)
	#a cleared location outlives its quest now, so a second fight in it must not pay again
	if questdata == null or questdata.state != 'taken':
		return
	selectedquest = questdata
	play_animation("repeatable_quest_completed")
	PlaySound("questcomplete")
	globals.Reward(questdata)
	globals.text_log_add("quest", "Quest Complete: " + questdata.name)
	ResourceScripts.game_world.complete_quest(questdata, 'complete')
	



func start_scene(scene):
	interactive_message(scene.code, 'event_selection', scene.args)

func combat_defeat():
	emit_signal("CombatEnded", combat_node.encountercode, false)
	if encounter_lose_script != null and !encounter_lose_script.empty():
		globals.common_effects(encounter_lose_script)
		encounter_lose_script = null
		return
	if gui_controller.exploration_dungeon != null:
		gui_controller.exploration_dungeon.build_location_group()
		gui_controller.exploration_dungeon.deny_combat()
		gui_controller.exploration_dungeon.update_map()

func character_boss_defeat():
	interactive_message('character_boss_defeat', 'character_event', {})

#Godot drops a texture once nothing shows it, and throwaway skill templates (get_template) used to
#read the same icon from disk again for every character - ~1.5 ms a read against ~0.01 ms here
var icon_cache = {}

func loadimage(path, type = ""):
	#var file = File.new()
	if typeof(path) == TYPE_OBJECT:
		return path
	if path == null || path == '':
		return null
	if type == 'icons' and icon_cache.has(path):
		return icon_cache[path]
	#indexed image check
	if type != "":
		var lib = images.get(type)
		if lib != null:
			if lib.has(path): 
				var res = lib[path]
				if res is String:
					res = load(res)
				return res
	#indexed resource check
	if ResourceLoader.exists(path):
		var res = load(path)
		#the size cap keeps art passed in by mistake out of a session-long cache
		if type == 'icons' and res is Texture and res.get_width() <= 512 and res.get_height() <= 512:
			icon_cache[path] = res
		return res
	#custom path loader
	return load_image_from_path(path)


func load_image_from_path(path:String):
	if !(path.is_abs_path() or path.is_rel_path()): return null
	if !File.new().file_exists(path): return null
	var temp = Image.new()
	temp.load(path)
	var prew = ImageTexture.new()
	prew.create_from_image(temp)
	return prew


#generated portraits live outside res://, so every reader used to hit the disk and decode
#the png again - lists ask for one per character per rebuild. Keyed by path rather than by
#character, so a hand picked or story portrait simply looks up a different entry
var portrait_cache = {}


func store_portrait(path:String, image:Image): #hands the fresh shot over without a disk round trip
	var tex = ImageTexture.new()
	tex.create_from_image(image)
	portrait_cache[path] = tex
	return tex


func get_portrait(path:String):
	if portrait_cache.has(path):
		return portrait_cache[path]
	var tex = load_image_from_path(path)
	if tex != null:
		portrait_cache[path] = tex
	return tex


func clear_portrait_cache():
	portrait_cache.clear()
	if portrait_booth != null:
		portrait_booth.reset_session()


var portrait_booth = null


#Forwarded from the booth: a character's picture has been taken, so a screen
#showing them can ask for the icon again.  Screens listen here rather than to
#the booth, which does not exist until the first portrait is asked for.
signal portrait_taken(id)


func queue_portrait(person): #generate a portrait for someone whose ragdoll nobody opened
	if person == null or globalsettings.disable_paperdoll: #dolls switched off: nothing to photograph
		return
	if portrait_booth == null:
		portrait_booth = load("res://src/core/portrait_booth.gd").new()
		portrait_booth.name = "PortraitBooth"
		add_child(portrait_booth)
		portrait_booth.connect('portrait_taken', self, '_on_portrait_taken')
	portrait_booth.enqueue(person)


func _on_portrait_taken(id):
	emit_signal('portrait_taken', id)


func reshoot_portrait(person): #their look changed while the doll was open
	if person == null or globalsettings.disable_paperdoll:
		return
	queue_portrait(person) #builds the booth if this is the first one
	portrait_booth.reshoot(person)

func load_sound_from_path(path:String): #not sure if works, needs testing
	if !(path.is_abs_path() or path.is_rel_path()): return null
#	if path.is_rel_path() and path.begins_with("res"):
#		return load(path)
	if !File.new().file_exists(path): return null

	if path.to_lower().ends_with(".ogg"):
		var temp = AudioStreamOGGVorbis.new()
		temp.load(path)
		return temp
	elif path.to_lower().ends_with(".wav"):
		var temp = AudioStreamSample.new()
		temp.load(path)
		return temp
	else: return null


func copy_dict(from:Dictionary, to:Dictionary):
	to.clear()
	for key in from: to[key] = from[key]

func select_value_in_OB(node, value):
	if !(node is OptionButton): return
	for i in range(node.get_item_count()):
		if node.get_item_text(i) == value:
			node.select(i)
			return
	node.select(0)

func get_value_node(node):
	if node is OptionButton:
		if node.get_selected_metadata() != null: return node.get_selected_metadata()
		else: return node.get_item_text(node.selected)
	if node is ItemList:
		var tmp = node.get_selected_items()
		if node.select_mode == ItemList.SELECT_SINGLE:
			if tmp.size() == 0: return null
			if node.get_item_metadata(tmp[0]): return node.get_item_metadata(tmp[0])
			else: return node.get_item_text(tmp[0])
		else:
			var res = []
			for i in tmp:
				if node.get_item_metadata(i) != null: res.push_back(node.get_item_metadata(i))
				else: res.push_back(node.get_item_text(i))
			return res
	if node is CheckBox: return node.pressed
	#node has text field
	if node.name == 'number':
		return float(node.text)
	if node.name == 'index': return int(node.text)
	if node.name == 'formula': return parse_json(node.text)
	return node.text

func meowingcondition(character):
	var allow = false
	if input_handler.globalsettings.meowing == true && character.checkreqs([{code = 'one_of_races', value = ['BeastkinCat','HalfkinCat']}]) && character.has_profession('master') == false && !character.get_stat('unique') == 'Amelia':
		allow = true
	return allow

func dir_contents(target):
	var dir = Directory.new()
	var array = []
	if dir.open(target) == OK:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if !dir.current_is_dir():
				array.append(target + "/" + file_name)
			elif !file_name in ['.','..', null] && dir.current_is_dir():
				array += dir_contents(target + "/" + file_name)
			file_name = dir.get_next()
		array.sort()
		return array
	else:
		print("An error occurred when trying to access the path:"+target)
		return array


func evaluate(input): #used to read strings as conditions when needed
	#qickfix for moving charclass stat template
	var res = ''
	input = input.replace('  ', ' ')
	var temp = input.split(' == ')
	if temp[0].match("active_slave.*"):
		var temp1 = temp[0].split('.')
		temp[0] = "%s.get_stat('%s')" % [temp1[0], temp1[1]]
	if temp.size() > 1: res = "%s == %s" % [temp[0], temp[1]]
	else: res = temp[0]

	var script = GDScript.new()
	script.set_source_code("var active_slave\nfunc eval():\n\treturn " + res)
	script.reload()
	var obj = Reference.new()
	obj.set_script(script)
	obj.active_slave = text_characters[0]
	return obj.eval()

func ClearContainer(container, template = ['Button']):
	for i in container.get_children():
		if !(i is CanvasItem):
			continue
		if !template.has(i.name):
			i.hide()
			i.queue_free()
	emit_signal("ButtonUpdated", container)

func ClearContainerForced(container, template = ['Button']):
	for i in container.get_children():
		if !(i is CanvasItem):
			continue
		if !template.has(i.name):
			i.hide()
			i.free()

func DuplicateContainerTemplate(container, template = 'Button'):
	var newbutton = container.get_node(template).duplicate()
	newbutton.show()
	container.add_child(newbutton)
	container.move_child(container.get_node(template), newbutton.get_position_in_parent()) #this CAN break something in difficult cases
	emit_signal("ButtonUpdated", container)
	return newbutton


func CloseSelection(panel):
	panel.hide()

func calculatepercent(value1, value2):
	return value1*100/max(value2,1)

func AddOrIncrementDict(dict, newdict):
	for i in newdict:
		if dict.has(i):
			dict[i] += newdict[i]
		else:
			dict[i] = newdict[i]

func MergeDicts(dict1, dict2, overwrite = false):
	var returndict = dict1
	for i in dict2:
		if returndict.has(i) && overwrite == false:
			returndict[i] += dict2[i]
		else:
			returndict[i] = dict2[i]

	return returndict

func scanfolder(path): #makes an array of all folders in modfolder
	var dir = Directory.new()
	var array = []
	if dir.dir_exists(path) == false:
		dir.make_dir(path)
	if dir.open(path) == OK:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if dir.current_is_dir() && !file_name in ['.','..',null]:
				array.append(path + file_name)
			file_name = dir.get_next()
		return array


func scanfolder_files(path): #makes an array of all files in a folder
	var dir = Directory.new()
	var array = []
	if dir.open(path) != OK:
		return array
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		if !dir.current_is_dir() && file_name.ends_with(".gd"):
			array.append(path + "/" + file_name)
		file_name = dir.get_next()
	array.sort()
	return array


func CenterNode(node):
	node.set_global_position((Vector2(ProjectSettings.get_setting("display/window/size/width"), ProjectSettings.get_setting("display/window/size/height")) - node.rect_size) / 2)

func swap_items(arr: Array, pos1, pos2):
	if pos1 < 0 or pos2 < 0: return
	if pos1 >= arr.size() or pos2 >= arr.size(): return
	var tmp = arr[pos1]
	arr[pos1] = arr[pos2]
	arr[pos2] = tmp

func repeat_string(ch, n):
	var res = ""
	for i in range(n): res += ch
	return res


func get_active_party():
	var res = []
	for ch in active_location.group.values():
		if ResourceScripts.game_party.characters[ch] != null: res.push_back(ResourceScripts.game_party.characters[ch])
	return res

func get_location_characters():
	return get_location_characters_by_id(active_location.id)

func get_location_characters_by_id(loc_id):
	var array = []
	for id in ResourceScripts.game_party.character_order:
		var i = ResourceScripts.game_party.characters[id]
		if i.check_location(loc_id, true):
			array.append(i)
	return array

func play_animation(animation, args = {}):
	animations_queue.push_back({animation = animation, args = args})
	animation_queue_start_attempt()


func animation_queue_start_attempt(): #animation added, onto empty or not empty queue
	if animations_queue.empty():
		print("error - try to start empty animation queue")
		return
	if animations_queue.size() != 1: #added animation is not first - so animation is playing
		return
	var anim_to_play = animations_queue.front()
	play_animation_noq(anim_to_play.animation, anim_to_play.args)


func animation_queue_start_force(): #animtion just ended
	if animations_queue.empty():
#		print("error - try to start empty animation queue")
		#as an end animation trigger it is not guaranteed that queue is not empty
		return
	yield(get_tree(), 'idle_frame')
	animations_queue.pop_front()
	if animations_queue.empty():
		emit_signal("animations_compleated")
		return
	var anim_to_play = animations_queue.front()
	play_animation_noq(anim_to_play.animation, anim_to_play.args)


func play_animation_noq(animation, args = {}):
	var anim_scene
	match animation:
		"fight":
			PlaySound("battle_start")
			anim_scene = get_spec_node(ANIM_BATTLE_START)
			anim_scene.play("battle_start")
		"quest":
			anim_scene = get_spec_node(ANIM_TASK_AQUARED)
			if args.has("sound"):
				anim_scene.sound = args.sound
			anim_scene.get_node("Label").text = args.label
			anim_scene.get_node("SelectedQuest").text = args.info
			anim_scene.play("task_aquared")
		"settlement_management": #(where) - the capitals whose Settlement Management just opened
			anim_scene = get_spec_node(ANIM_TASK_AQUARED)
			anim_scene.sound = "class_aquired"
			anim_scene.get_node("Label").text = tr("EXPLORESETTLEMENTMANAGEMENT")
			anim_scene.get_node("SelectedQuest").text = globals._report_text("SETTLEMENT_MANAGEMENT_UNLOCKED", [args.where])
			#two capitals open at once, and the title runs long in some languages
			font_size_adjust(anim_scene.get_node("Label"), 0)
			font_size_adjust(anim_scene.get_node("SelectedQuest"), 0)
			anim_scene.play("task_aquared")
		"class_unlocked": #(new_class)
			anim_scene = get_spec_node(ANIM_CLASS_UNLOCKED)
			anim_scene.get_node("TextureRect11").texture = classesdata.professions[args.new_class].icon
			anim_scene.get_node("Label2").text = args.new_class.capitalize()
			anim_scene.play("class_unlocked")
		"class_aquired":
			anim_scene = get_spec_node(ANIM_CLASS_ACHIEVED)
			anim_scene.get_node("TextureRect").texture = classesdata.professions[args.current_class].icon
			anim_scene.get_node("Label").text = "Class Acquired"
			anim_scene.get_node("Label2").text = args.current_class.capitalize()
			anim_scene.get_node("Label3").text = args.person.get_full_name()
			play_class_achieved(anim_scene)
		"trait_aquired":
			var tdata = Traitdata.traits[args.current_trait]
			anim_scene = get_spec_node(ANIM_CLASS_ACHIEVED)
			if tdata.icon is String:
				anim_scene.get_node("TextureRect").texture = load(tdata.icon)
			else:
				anim_scene.get_node("TextureRect").texture = tdata.icon
			anim_scene.get_node("Label").text = tr("TRAIT_ACQUIRED_TITLE")
			anim_scene.get_node("Label2").text = tdata.name
			anim_scene.get_node("Label3").text = args.person.get_full_name()
			play_class_achieved(anim_scene)
		"slave_spec_aquired":
			var tdata = Traitdata.slave_profs[args.current_trait]
			anim_scene = get_spec_node(ANIM_CLASS_ACHIEVED)
			if tdata.icon is String:
				anim_scene.get_node("TextureRect").texture = load(tdata.icon)
			else:
				anim_scene.get_node("TextureRect").texture = tdata.icon
			anim_scene.get_node("Label").text = "Training"
			anim_scene.get_node("Label2").text = tdata.name
			anim_scene.get_node("Label3").text = args.person.get_full_name()
			play_class_achieved(anim_scene)
		"mastery_aquired":
			var masdata = Skilldata.masteries[args.mastery]
			anim_scene = get_spec_node(ANIM_CLASS_ACHIEVED)
			if masdata.icon is String:
				anim_scene.get_node("TextureRect").texture = images.get_icon(masdata.icon)
			else:
				anim_scene.get_node("TextureRect").texture = masdata.icon
			anim_scene.get_node("Label").text = "Mastery"
			anim_scene.get_node("Label2").text = masdata.name
			anim_scene.get_node("Label3").text = args.person.get_full_name()
			play_class_achieved(anim_scene)
		"body_upgrade": #(person, upgrade or icon + name, title) - a body rite, or a succubus power learned
			var rite_icon = args.get('icon')
			var rite_name = args.get('name')
			if !args.has('icon'):
				rite_icon = Traitdata.body_upgrades[args.upgrade].icon
				rite_name = Traitdata.body_upgrades[args.upgrade].name
			anim_scene = get_spec_node(ANIM_CLASS_ACHIEVED)
			if rite_icon is String:
				anim_scene.get_node("TextureRect").texture = load(rite_icon)
			else:
				anim_scene.get_node("TextureRect").texture = rite_icon
			anim_scene.get_node("Label").text = tr(args.get('title', "BODYRITE_ANIM_TITLE"))
			anim_scene.get_node("Label2").text = tr(rite_name)
			anim_scene.get_node("Label3").text = args.person.get_full_name()
			play_class_achieved(anim_scene)
		"enchanted": #(item, subtitle) - gear enchanted in the ritual room
			anim_scene = get_spec_node(ANIM_CLASS_ACHIEVED)
			args.item.set_icon(anim_scene.get_node("TextureRect"))
			anim_scene.get_node("Label").text = tr("ENCHANTING_ANIM_TITLE")
			anim_scene.get_node("Label2").text = tr(args.item.name)
			anim_scene.get_node("Label3").text = args.get('subtitle', "")
			play_class_achieved(anim_scene)
		"quest_completed":
			anim_scene = get_spec_node(ANIM_TASK_COMPLETED)
			anim_scene.get_node("Label3").text = args.name
			anim_scene.play("task_completed")
		"repeatable_quest_completed":
			anim_scene = get_spec_node(ANIM_TASK_COMPLETED)
			#the caller passes the quest where it has one; an error here would stall the queue for good
			var quest = args.get('quest', selectedquest)
			var name = ''
			if quest != null:
				name = tr(quest.name)
				if quest.has("source") and worlddata.factiondata.has(quest.source):
					name += " (" + tr(worlddata.factiondata[quest.source].name) + ")"
			anim_scene.get_node("Label3").text = name
			anim_scene.play("task_completed")
		"skill_unlocked":
			anim_scene = get_spec_node(ANIM_SKILL_UNLOCKED)
			anim_scene.get_node("TextureRect7").texture = args["skill"].icon
			anim_scene.get_node("Label2").text = tr("SKILL" + args["skill"].code.to_upper())
			anim_scene.get_node("Label3").text = args.person.get_full_name()
			anim_scene.play("Ability_unlocked")
		"factor_upgrade": #(character, raised = [{code, from, to}], area)
			anim_scene = get_spec_node(ANIM_FACTOR_UPGRADE)
			anim_scene.play_upgrade(args.character, args.raised, args.get('area'))
		"master_points":
			anim_scene = get_spec_node(ANIM_MASTER_POINT)
			if args.has("sound"):
				anim_scene.sound = args.sound
			var master_points = args.master_points
			if master_points > 1:
				anim_scene.get_node("TopLabel").text = tr("MASTERPOINTSTOP")
				anim_scene.get_node("BottomLabel").text = tr("MASTERPOINTSBOTTOM") % master_points
			else:
				anim_scene.get_node("TopLabel").text = tr("MASTERPOINTTOP")
				anim_scene.get_node("BottomLabel").text = tr("MASTERPOINTBOTTOM") % master_points
			anim_scene.play("master_point")
		"defeat":
			anim_scene = input_handler.get_spec_node(input_handler.ANIM_BATTLE_DEFEAT)
			anim_scene.play("defeated")
		"runaway":
			anim_scene = input_handler.get_spec_node(input_handler.ANIM_BATTLE_RUNAWAY)
			anim_scene.play("runaway")


#only the title's label spans the whole frame, so only it keeps the standard padding
func play_class_achieved(anim_scene):
	font_size_adjust(anim_scene.get_node("Label"))
	font_size_adjust(anim_scene.get_node("Label2"), 0)
	font_size_adjust(anim_scene.get_node("Label3"), 0)
	anim_scene.play("class_achieved")




const PADDINGS = 40
#this function did not work properly
#idk how this was supposed to work - so i remade it into my best assumtion of used math to avoid multiple text rendering in binary-search approach

#func font_size_calculator(label): #, text, font):
#	var font = label.get_font("font")
#	var new_font = DynamicFont.new()
#	new_font.use_filter = true
#	new_font.font_data = load(font.get_font_data().get_font_path())
#	new_font.size = font.get_size()
#	var text_width = new_font.get_string_size(label.get_text()).x
#	var label_width = label.get_size().x
#	var diff = (text_width / (label_width * 0.01)) - 100
#	if text_width >= (label_width - PADDINGS):
#		var old_size = new_font.get_size()
#		var new_size = round((old_size - (old_size * 0.01 * (abs(diff) + PADDINGS / 2))))
#		new_font.size = new_size
#	return new_font

func font_size_adjust(node, padding = PADDINGS):
	var new_font = font_size_calculator(node, padding)
	node.set("custom_fonts/font", new_font)

#`padding` is how much of the label's width is not available to the text. The
#default suits the wide buttons this was written for; a narrow label has to pass
#its own, or the default would eat more room than the label has and shrink the
#text away to nothing.
func font_size_calculator(label, padding = PADDINGS): #, text, font):
	var font = label.get_font("font")
	var new_font = DynamicFont.new()
	new_font.use_filter = true
	new_font.font_data = load(font.get_font_data().get_font_path())
	for i in range(font.get_fallback_count()):
		new_font.add_fallback(font.get_fallback(i))
	new_font.size = font.get_size()
	var text_width = new_font.get_string_size(label.get_text()).x
	var label_text_width = label.get_size().x - padding
	#nothing to fit into - leave the size alone rather than divide by zero or
	#hand back a font of size 0
	if label_text_width <= 0 or text_width <= 0:
		return new_font
	var diff = text_width / label_text_width
	if text_width >= label_text_width:
		var old_size = new_font.get_size()
		var new_size = round(old_size / diff)
		new_font.size = new_size
	return new_font


func RTLabel_height_fix(label): #bugged and wrong
	var font = label.get("custom_fonts/normal_font")
	var new_font = DynamicFont.new()
	new_font.use_filter = true
	new_font.font_data = load(font.get_font_data().get_font_path())
	var new_size = font.get_size()
	var text_height = label.get_content_height()
	var label_height = label.get_size().y
#	var diff = (text_he / (label_width * 0.01)) - 100
	if text_height > label_height:
		new_size *= label_height
		new_size /= text_height
	new_font.size = new_size
	label.set("custom_fonts/normal_font", new_font)


func append_not_duplicate(list, value):
	if !list.has(value):
		list.append(value)


func get_actual_size_for_container(node):
	var res = Vector2(0, 0)
	if !(node is VBoxContainer) and !(node is HBoxContainer):
		return node.rect_size
	var separation = node.get("custom_constants/separation")
	if separation == null: separation = 4 #don't know how to get default separation value
	if node is VBoxContainer:
		for tnode in node.get_children():
			if !(tnode is CanvasItem): continue
			if !tnode.visible: continue
			res.x = tnode.rect_size.x
			res.y += tnode.rect_size.y + separation
		if res.y > 0: res.y -= separation
	if node is HBoxContainer:
		for tnode in node.get_children():
			if !tnode.visible: continue
			res.x += tnode.rect_size.x + separation
			res.y = tnode.rect_size.y
		if res.x > 0: res.x -= separation
	return res


func if_translation_key(text:String):
	var ntext = tr(text)
	return ntext != text


#Nothing unlocks upgrades any more - the tree is gone. This stays as the signal's landing
#place because the connection is made in _ready(); the one thing it used to do, raising the
#exotic trader's stock, never worked: it wrote a 'slavelevel' onto the faction, while the
#generator reads the one on each hireable_characters entry (world_gen.rebuild_guild_slaves).
func upgrade_unlocked(_upgrade):
	pass

func print_order():
	print("{")
	for node in get_tree().get_root().get_children():
		print ("\t" + node.name)
	print("}")


#func lock_focus(node:Control):
#	node.focus_neighbour_bottom = node.get_path()
#	node.focus_neighbour_left = node.get_path()
#	node.focus_neighbour_right = node.get_path()
#	node.focus_neighbour_top = node.get_path()
#	node.grab_focus()

func import_recolor_parameter(to_mat, from_mat, ids = [1,2,3]):
	for param in ["target%dcolor", "part%dcolor", "part%d"]:
		for i in ids:
			var parname = param % (i)
			to_mat.set_shader_param(parname, from_mat.get_shader_param(parname))
	to_mat.set_shader_param('overlay', from_mat.get_shader_param('overlay'))


func import_recolor_mask(to_mat, from_mat, ids = [1,2,3]):
	for param in ["part%d"]:
		for i in ids:
			var parname = param % (i)
			to_mat.set_shader_param(parname, from_mat.get_shader_param(parname))


func import_recolor_mask_path(to_mat, mask, ids = [1,2,3]):
	for param in ["part%d"]:
		for i in ids:
			if mask == null:
				var oldcolorparam = "target%dcolor" % (i)
				var newcolorparam = "part%dcolor" % (i)
				to_mat.set_shader_param(newcolorparam, to_mat.get_shader_param(oldcolorparam))
			var parname = param % (i)
			to_mat.set_shader_param(parname, mask)


func import_deform_parameter(to_mat, from_mat, ids = [1,2,3,4,5,6]):
	for param in ["anchor%d", "move%d", "range%d"]:
		for i in ids:
			var parname = param % (i)
			to_mat.set_shader_param(parname, from_mat.get_shader_param(parname))
	to_mat.set_shader_param('power', from_mat.get_shader_param('power'))

func is_descendant_of_current_screen(nd):
	if gui_controller.current_screen == null:
		return true
	while nd != null:
		if nd == gui_controller.current_screen:
			return true
		nd = nd.get_parent()
	return false


func array_replace(arr, from, to):
	for i in range(arr.size()):
		if arr[i] == from:
			arr[i] = to


#set_disable_input is one global bool, so nested holders released it early and, worse, a
#holder that waits across a yield dies together with its node and never releases it at all -
#leaving the game deaf to mouse and keyboard. Counted here, on a singleton nothing can free.
var input_lock_count = 0


func lock_input():
	input_lock_count += 1
	get_tree().get_root().set_disable_input(true)


func unlock_input():
	input_lock_count = max(input_lock_count - 1, 0)
	if input_lock_count == 0:
		get_tree().get_root().set_disable_input(false)


#the timer belongs to the tree, so the release happens even if the caller is gone by then
func lock_input_briefly(duration = 0.15):
	lock_input()
	yield(get_tree().create_timer(duration), "timeout")
	unlock_input()


func reset_input_lock():
	input_lock_count = 0
	if get_tree() != null:
		get_tree().get_root().set_disable_input(false)


func _reset_mouse_events(): #stub, not, STUB - for set_disable_input is bugged
	get_tree().get_root().notification(MainLoop.NOTIFICATION_WM_FOCUS_OUT)
	get_tree().get_root().notification(MainLoop.NOTIFICATION_WM_FOCUS_IN)


func get_real_global_rect(nd, ignore_vp = false):
	var rect = nd.get_global_rect()
	var transform = nd.get_global_transform()
	var transform2 = nd.get_viewport_transform()
	
	if !ignore_vp:
		transform.origin = transform2.basis_xform(transform.origin)
		transform.x = transform2.basis_xform(transform.x)
		transform.y = transform2.basis_xform(transform.y)
	
	var res: Rect2
	res.position = transform.get_origin()
	res.size = transform.basis_xform(rect.size)
	if res.size.x < 0:
		res.position.x += res.size.x
		res.size.x = -res.size.x
	if res.size.y < 0:
		res.position.y += res.size.y
		res.size.y = -res.size.y
	return res


func node_children_visible(node, exception, value):
	for nd in node.get_children():
		if nd == exception:
			continue
		if nd is CanvasItem:
			nd.visible = value


func roman_number_converter(number): #only supports numbers up to 10 currently. INT > STRING
	if variables.roman_numbers.has(number) == false:
		#print("number does not exist in dictionary")
		return str(number)
	else:
		return variables.roman_numbers[number]


func rect2rombus(vec : Vector2):
	if vec.length() == 0.0:
		return vec
	var k1 = max(abs(vec.x), abs(vec.y))
	var vec1 = vec / k1
	var res
	if vec.x * vec.y > 0:
		res = vec1.project(Vector2(1.0, 1.0))
	else:
		res = vec1.project(Vector2(1.0, -1.0))
	var k = res.length()
	k *= sqrt(2.0)
	
	return vec / k


func timestamp_sort(a, b):
	return a[1] < b[1]


func timestamp_sort_dict(a, b):
	return a.timestamp < b.timestamp


func compare_list(list_new, list_old):
	var res_add = []
	var res_remove = []
	for i in list_new:
		if !list_old.has(i):
			res_add.push_back(i)
	for i in list_old:
		if !list_new.has(i):
			res_remove.push_back(i)
	return {add = res_add, remove = res_remove}


func if_has_translation(key):
	if !variables.translation_check:
		return true
	if tr(key) == key:
		return false
	return true


#mass select module
#mind, that mass select will correctly work only with release-activated buttons
func start_mass_select(client, actions):
	if actions.empty():
		return
	mass_select_client = weakref(client)
	mass_select = actions.duplicate(true)
	mass_cur_selected = null
	mass_first_selected = null
	for act in mass_select:
		act.btn_node = weakref(act.btn_node)
		if act.has('act_node'):
			act.act_node = weakref(act.act_node)
		else:
			act.act_node = mass_select_client
		if !act.has('act_args'):
			act.act_args = []

func stop_mass_select():
	mass_select_client = null
	mass_select = null
	mass_cur_selected = null
	mass_first_selected = null


func activate_hard_tutorial():
	if hard_tutorial_active:
		return
	hard_tutorial_active = true
	hard_tutorial = ResourceScripts.scriptdict.hard_tutorial.new()
	hard_tutorial.remembered_soft_tutorial_state = ResourceScripts.game_progress.show_tutorial
	ResourceScripts.game_progress.show_tutorial = false

func deactivate_hard_tutorial():
	hard_tutorial_active = false
	if hard_tutorial != null:
		ResourceScripts.game_progress.show_tutorial = hard_tutorial.remembered_soft_tutorial_state
	hard_tutorial = null

func register_btn_source(btn_name, source, get_btn_func, rect_obj = null, rect_func = null, conf_signal = null):
	if is_btn_exists(btn_name):
		push_error("register_btn_source: tutorial btn %s already exists!" % btn_name)
		return
	hard_tutorial_btns[btn_name] = {
		source = weakref(source),
		get_btn_func = get_btn_func
	}
	if rect_obj != null:
		hard_tutorial_btns[btn_name].rect_obj = weakref(rect_obj)
		hard_tutorial_btns[btn_name].rect_func = rect_func
	if conf_signal != null:
		hard_tutorial_btns[btn_name].conf_signal = conf_signal

func is_btn_exists(btn_name):
	return (hard_tutorial_btns.has(btn_name)
			and hard_tutorial_btns[btn_name].source.get_ref()
			and is_instance_valid(hard_tutorial_btns[btn_name].source.get_ref()))
