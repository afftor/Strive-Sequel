extends Reference
#Designer-authored mansion floors for gui_modules/mansion_view.
#Plain script, not an autoload - use preload("res://assets/data/mansion_floor_plans.gd").LIST
#
#A floor is two things, both in FIELD_TILES x FIELD_TILES coordinates:
#
#	areas - the painted shell of the building. Purely visual. Rectangles drawn in order,
#	        later ones overriding earlier ones, anything uncovered being outside.
#	slots - the fixed room positions. This is the level map: the player never chooses
#	        where a room goes, only what goes into a slot and which two slots trade
#	        contents. Whatever falls between slots reads as corridor and structure and
#	        carries no mechanics.
#
#and, where the floor has one, a third:
#
#	backdrop - where the floor's picture goes, when it stands on one instead of the painted
#	           slab. It is a layer of gui_modules/mansion_view/backdrop/mansion_backdrop.tscn:
#	           the one named by the floor's code, or another floor's when 'layer' names it.
#
#Coordinates rather than a character mask: at this resolution a mask would be a hundred
#lines of a hundred characters, unreadable to edit, and a handful of rectangles also
#draws in a handful of calls instead of ten thousand.
#
#Every slot is the same size, which is what makes them freely interchangeable.
#
#Slot flag, optional:
#	broken - starts unavailable. Has to be repaired into an empty slot before use; that
#	         conversion is a mechanic for later, the model just carries the state.
#
#Floor flags, optional:
#	locked      - starts shut: in the save but not in the house - the staircase does not lead there
#	              and nothing is put up on it - until mansion_layout.unlock_floors() opens it.
#	storey      - where the floor stands in the house, 0 for the ground floor; the staircase walks
#	              the floors in this order, not in list order. Missing, the list place stands in.
#	underground - the dungeon: shut until the ground floor's staircase has 'dungeon_access' built
#	              (mansion_layout.dungeon_open()), only prison rooms go there and only there, and
#	              the screen sinks the house's picture into darkness while it is on show.

#The coordinate field every floor is expressed in. Wider than the house needs to be: a tile is
#a fixed nine pixels (mansion_floor_grid.TILE_PX), so a larger field spaces the rooms out rather
#than shrinking them, and the drawing they stand on is wider still than the house itself.
const FIELD_TILES = 160

#A slot on a floor that stands on a picture is the room drawn for it, to a fraction of a tile, so
#slots are not all one size. Nothing about two slots trading contents looks at their shapes: a
#room carries no position or size of its own, only the slot it is in does.
#
#On such a floor the room is drawn where the slot's mark in the backdrop scene puts it -
#gui_modules/mansion_view/backdrop/mansion_backdrop.tscn, <floor code>/Rooms/<slot code> - which is
#moved and sized in the editor. The rect here is only what a slot without a mark falls back on, and
#what a saved floor's shape records; which slots a floor has is still decided here.

#The house is a wide manor of two floors over its own grounds. Its offset wings leave irregular
#corridors around the staircase, which stays in the exact middle so it meets between floors.
#
#Most of the house starts under rubble. The estate is inherited half-ruined: four rooms on the
#ground floor are open, everything else has to be cleared before it can be used, and clearing
#is how the mansion grows rather than the plan handing out more slots later.
#The house is a wide manor of two floors over its own grounds. Both floors are the same five
#columns by three rows with a seven-tile gap all round, and the staircase in the very middle
#with the landing above and below it left as hall - so the stairs is in the same place
#whichever floor you are looking at, and no room shares a wall with its neighbour.
#
#Most of the house starts under rubble. The estate is inherited half-ruined: four rooms on the
#ground floor are open, everything else has to be cleared before it can be used, and clearing
#is how the mansion grows rather than the plan handing out more slots later.
const LIST = {
	default_manor = {
		code = 'default_manor',
		floors = [
			#Ten rooms: a two-by-two around the staircase, and a wing of three at either end.
			#Open at the start: the master's own room and a bedroom in the centre, the store
			#room in the left wing and one bare room in the right. The other six are rubble.
			{
				code = '1F',
				storey = 0,
				#The floor is a picture of itself: the manor seen from above, rooms drawn as outlined
				#squares of tiling in one continuous floor. 'yard' is the box the rooms fill inside
				#that picture, as shares of it; 'over' is the tiles that box is laid on. Every slot
				#below is one of those outlines converted by the same numbers, outline included, so a
				#card covers its room edge to edge - which is also why the slots are no longer one
				#shared size, and why the two must be measured together if either is ever moved.
				#
				#The file carries four hundred pixels of mirrored canopy above the artist's picture.
				#The plan is drawn across the whole screen, and the picture is what the dragging stops
				#against, so it has to reach every corner of the screen from every position it can be
				#dragged to; the band the rooms are centred in is the lower two thirds of the screen,
				#and that strip above the house is what lets the house sit there and still reach.
				#The picture itself is the 1F layer of backdrop/mansion_backdrop.tscn.
				backdrop = {
					yard = [0.2018, 0.3969, 0.6055, 0.3629],
					over = [13, 53, 134, 54],
				},
				areas = [
					{state = 'floor', rect = [13, 53, 134, 54]},
				],
				slots = [
					{code = 'a1', rect = [18.88, 53.58, 18.14, 18.19], broken = true},
					{code = 'a2', rect = [52.13, 53, 18.02, 18.37]},
					{code = 'a4', rect = [90.2, 53.52, 18.02, 17.84]},
					{code = 'a5', rect = [122.87, 53.7, 18.14, 18.31], broken = true},
					{code = 'b1', rect = [12.43, 71.37, 19.12, 17.96]},
					{code = 'b3', rect = [68.52, 73.05, 23.19, 17.38]},
					{code = 'b5', rect = [128.68, 71.66, 18.89, 17.9]},
					{code = 'c1', rect = [18.82, 88.92, 18.19, 17.96], broken = true},
					{code = 'c2', rect = [52.24, 88.86, 18.02, 17.79], broken = true},
					{code = 'c4', rect = [89.97, 88.92, 18.08, 17.79], broken = true},
					{code = 'c5', rect = [122.98, 89.27, 18.14, 17.73], broken = true},
				],
				prebuilt = {a2 = 'master_bedroom', a4 = 'bedrooms', b1 = 'store_room', b3 = 'stairs'},
			},
			#Eight rooms, four to either side of the staircase. Two stand open beside it; the
			#rest is rubble.
			{
				code = '2F',
				storey = 1,
				#Its own picture, with holes where nothing is built - the wings are roofs up here - drawn
				#over the floor beneath, which shows through them dimmed and cooled so it reads as below.
				#It is the 2F layer of backdrop/mansion_backdrop.tscn, drawn over the 1F one; the two
				#share one canvas, so the floor beneath's yard places both.
				backdrop = {
					yard = [0.2018, 0.3969, 0.6055, 0.3629],
					over = [13, 53, 134, 54],
				},
				areas = [
					{state = 'floor', rect = [13, 53, 134, 54]},
				],
				slots = [
					{code = 'a1', rect = [30.27, 53.58, 18.08, 17.73], broken = true},
					{code = 'a2', rect = [50.73, 53, 18.08, 18.37]},
					{code = 'a4', rect = [91.25, 53.52, 18.08, 17.84]},
					{code = 'a5', rect = [111.71, 53.58, 18.08, 17.79], broken = true},
					{code = 'b3', rect = [68.52, 73.05, 23.19, 17.38]},
					{code = 'c1', rect = [30.27, 88.4, 18.08, 17.73], broken = true},
					{code = 'c2', rect = [50.73, 88.4, 18.08, 17.79], broken = true},
					{code = 'c4', rect = [91.25, 88.4, 18.08, 17.79], broken = true},
					{code = 'c5', rect = [111.71, 88.4, 18.08, 17.79], broken = true},
				],
				prebuilt = {b3 = 'stairs'},
			},
			#The estate grounds. Not a floor of the house at all - it is drawn by the local
			#tasks screen rather than by the floorplan, and has no staircase because it is not
			#somewhere you climb to. It is a floor of the layout only so that raising a barn
			#uses the same builders, the same costs and the same save as raising a bedroom.
			{
				code = 'GROUNDS',
				areas = [
					{state = 'floor', rect = [12, 30, 96, 60]},
				],
				slots = [
					{code = 'g1', rect = [15, 35, 18, 18]},
					{code = 'g2', rect = [39, 35, 18, 18]},
					{code = 'g3', rect = [63, 35, 18, 18]},
					{code = 'g4', rect = [87, 35, 18, 18]},
					{code = 'g5', rect = [27, 65, 18, 18]},
					{code = 'g6', rect = [51, 65, 18, 18]},
					{code = 'g7', rect = [75, 65, 18, 18]},
				],
				prebuilt = {},
			},
			#Three storeys over the second, each the second floor over again: the same eight rooms about
			#the same staircase, the two beside it open and the rest rubble, drawn on the second floor's
			#own picture ('layer') until they have one of their own.
			#
			#They start shut ('locked') - for now only the cheat menu opens them - and they come after the
			#grounds rather than before them: validate() appends the floors a plan has gained, but pairs
			#the floors a save already has with the plan's in order, so a storey put in ahead of the
			#grounds would be paired with the grounds in every older save and rebuilt over them.
			{
				code = '3F',
				storey = 2,
				locked = true,
				backdrop = {
					layer = '2F',
					yard = [0.2018, 0.3969, 0.6055, 0.3629],
					over = [13, 53, 134, 54],
				},
				areas = [
					{state = 'floor', rect = [13, 53, 134, 54]},
				],
				slots = [
					{code = 'a1', rect = [30.27, 53.58, 18.08, 17.73], broken = true},
					{code = 'a2', rect = [50.73, 53, 18.08, 18.37]},
					{code = 'a4', rect = [91.25, 53.52, 18.08, 17.84]},
					{code = 'a5', rect = [111.71, 53.58, 18.08, 17.79], broken = true},
					{code = 'b3', rect = [68.52, 73.05, 23.19, 17.38]},
					{code = 'c1', rect = [30.27, 88.4, 18.08, 17.73], broken = true},
					{code = 'c2', rect = [50.73, 88.4, 18.08, 17.79], broken = true},
					{code = 'c4', rect = [91.25, 88.4, 18.08, 17.79], broken = true},
					{code = 'c5', rect = [111.71, 88.4, 18.08, 17.79], broken = true},
				],
				prebuilt = {b3 = 'stairs'},
			},
			{
				code = '4F',
				storey = 3,
				locked = true,
				backdrop = {
					layer = '2F',
					yard = [0.2018, 0.3969, 0.6055, 0.3629],
					over = [13, 53, 134, 54],
				},
				areas = [
					{state = 'floor', rect = [13, 53, 134, 54]},
				],
				slots = [
					{code = 'a1', rect = [30.27, 53.58, 18.08, 17.73], broken = true},
					{code = 'a2', rect = [50.73, 53, 18.08, 18.37]},
					{code = 'a4', rect = [91.25, 53.52, 18.08, 17.84]},
					{code = 'a5', rect = [111.71, 53.58, 18.08, 17.79], broken = true},
					{code = 'b3', rect = [68.52, 73.05, 23.19, 17.38]},
					{code = 'c1', rect = [30.27, 88.4, 18.08, 17.73], broken = true},
					{code = 'c2', rect = [50.73, 88.4, 18.08, 17.79], broken = true},
					{code = 'c4', rect = [91.25, 88.4, 18.08, 17.79], broken = true},
					{code = 'c5', rect = [111.71, 88.4, 18.08, 17.79], broken = true},
				],
				prebuilt = {b3 = 'stairs'},
			},
			{
				code = '5F',
				storey = 4,
				locked = true,
				backdrop = {
					layer = '2F',
					yard = [0.2018, 0.3969, 0.6055, 0.3629],
					over = [13, 53, 134, 54],
				},
				areas = [
					{state = 'floor', rect = [13, 53, 134, 54]},
				],
				slots = [
					{code = 'a1', rect = [30.27, 53.58, 18.08, 17.73], broken = true},
					{code = 'a2', rect = [50.73, 53, 18.08, 18.37]},
					{code = 'a4', rect = [91.25, 53.52, 18.08, 17.84]},
					{code = 'a5', rect = [111.71, 53.58, 18.08, 17.79], broken = true},
					{code = 'b3', rect = [68.52, 73.05, 23.19, 17.38]},
					{code = 'c1', rect = [30.27, 88.4, 18.08, 17.73], broken = true},
					{code = 'c2', rect = [50.73, 88.4, 18.08, 17.79], broken = true},
					{code = 'c4', rect = [91.25, 88.4, 18.08, 17.79], broken = true},
					{code = 'c5', rect = [111.71, 88.4, 18.08, 17.79], broken = true},
				],
				prebuilt = {b3 = 'stairs'},
			},
			#The dungeon under the house: eight cells about the foot of the staircase, all clear from the
			#day the descent is dug. It has no picture of its own - it stands on the ground floor's, sunk
			#into darkness by the screen - and the cells, having no marks there, are drawn where their
			#tiles put them, on the upper floors' grid; the staircase keeps the ground floor's mark, so
			#it is right under the one above. Last in the list for the same reason as the storeys over
			#the second: every older save gains it at the end.
			{
				code = 'B1',
				storey = -1,
				underground = true,
				backdrop = {
					layer = '1F',
					yard = [0.2018, 0.3969, 0.6055, 0.3629],
					over = [13, 53, 134, 54],
				},
				areas = [
					{state = 'floor', rect = [13, 53, 134, 54]},
				],
				slots = [
					{code = 'p1', rect = [30.27, 53.58, 18.08, 17.73]},
					{code = 'p2', rect = [50.73, 53, 18.08, 18.37]},
					{code = 'p3', rect = [91.25, 53.52, 18.08, 17.84]},
					{code = 'p4', rect = [111.71, 53.58, 18.08, 17.79]},
					{code = 'b3', rect = [68.52, 73.05, 23.19, 17.38]},
					{code = 'p5', rect = [30.27, 88.4, 18.08, 17.73]},
					{code = 'p6', rect = [50.73, 88.4, 18.08, 17.79]},
					{code = 'p7', rect = [91.25, 88.4, 18.08, 17.79]},
					{code = 'p8', rect = [111.71, 88.4, 18.08, 17.79]},
				],
				prebuilt = {b3 = 'stairs'},
			},
		],
	},
}


#Which floor is the estate grounds, or -1. Named rather than numbered because it is the one
#floor that is not part of the house and is reached from a different screen.
static func grounds_index(plan_code):
	var plan = get_plan(plan_code)
	for index in range(plan.floors.size()):
		if plan.floors[index].code == 'GROUNDS':
			return index
	return -1


static func get_plan(plan_code):
	if plan_code != null and LIST.has(plan_code):
		return LIST[plan_code]
	return LIST.default_manor


static func get_floor_plan(plan_code, floor_index):
	var plan = get_plan(plan_code)
	floor_index = int(floor_index)
	if floor_index < 0 or floor_index >= plan.floors.size():
		return null
	return plan.floors[floor_index]


static func get_slot_plan(floor_plan, slot_code):
	if floor_plan == null:
		return null
	for slot in floor_plan.slots:
		if slot.code == slot_code:
			return slot
	return null


static func slot_starts_broken(slot_plan):
	return slot_plan.get('broken', false)


static func floor_starts_locked(floor_plan):
	return bool(floor_plan.get('locked', false))


#Where a floor stands in the house: 0 the ground floor, below zero under it. A floor that does
#not say stands where its place in the list puts it.
static func floor_storey(floor_plan, index):
	if floor_plan == null:
		return int(index)
	return int(floor_plan.get('storey', index))


static func floor_is_underground(floor_plan):
	return floor_plan != null and bool(floor_plan.get('underground', false))


#Stable text form of a floor's slots, so a layout loaded from a save can tell whether the
#designer reshaped the level since it was created. Built by hand rather than with to_json
#so it does not depend on dictionary key order.
static func shape_signature(floor_plan):
	var parts = []
	for slot in floor_plan.slots:
		parts.append("%s:%d,%d,%d,%d" % [slot.code, slot.rect[0], slot.rect[1], slot.rect[2], slot.rect[3]])
	return PoolStringArray(parts).join(";")


#The slots a floor is made of, as a sorted list of codes. This - not the signature above - is
#what says whether a saved floor still fits the plan: a slot IS its code, and the rect beside
#it only says where the room is drawn. Moving the house around its backdrop rewrites every
#rect and changes nothing about which rooms exist, so comparing the full signature condemned
#a floor for a change of picture. Read out of the stored shape rather than kept separately,
#so a save written before this distinction existed answers the same list.
static func shape_codes(shape):
	var codes = []
	for part in str(shape).split(";", false):
		codes.append(part.split(":")[0])
	codes.sort()
	return codes


static func slot_codes(floor_plan):
	var codes = []
	for slot in floor_plan.slots:
		codes.append(slot.code)
	codes.sort()
	return codes
