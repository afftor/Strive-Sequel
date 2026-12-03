extends Reference

#anchors measured on test_combat.gd heroes, six to a party: green caps with t3-t4 gear, yellow with t5-t6, red with enchanted legendaries
const TIERS = {
	easy = {name = 'EXPEDITION_TIER_EASY', days_min = 1.0, days_max = 4.0, power_min = 280, power_cap = 780, gather_hours = 12},
	medium = {name = 'EXPEDITION_TIER_MEDIUM', days_min = 1.5, days_max = 5.0, power_min = 540, power_cap = 1260, gather_hours = 18},
	hard = {name = 'EXPEDITION_TIER_HARD', days_min = 2.0, days_max = 7.0, power_min = 780, power_cap = 1680, gather_hours = 24},
}

#mod: sqrt of the place's threat over its colour's mean, 0.8-1.25; stock: average of 12 generated copies, for the preview only
const MAPS = {
	map_goblin_cave = {tier = 'easy', mod = 0.86, mob_loot = ['stone', 'clothsilk', 'leather'], stock = {stone = 126, bone = 41, leather = 21}},
	map_bandit_den = {tier = 'easy', mod = 1.02, mob_loot = ['cloth', 'clothsilk', 'leather'], stock = {wood = 110, stone = 50, iron = 13}},
	map_grove = {tier = 'easy', mod = 1.10, mob_loot = ['clothsilk', 'leather', 'bone', 'troll_blood'], stock = {wood = 118, meat = 77, woodmagic = 14}},
	map_spider_lair = {tier = 'medium', mod = 0.85, mob_loot = ['clothsilk', 'insect_chitin'], stock = {wood = 140, meat = 42, woodmagic = 15, woodiron = 9}},
	map_bandit_fort = {tier = 'medium', mod = 0.89, mob_loot = ['cloth', 'stone', 'woodiron', 'wood'], stock = {wood = 114, stone = 67, woodiron = 7, iron = 5}},
	map_undead_crypt = {tier = 'medium', mod = 0.90, mob_loot = ['bone', 'cloth', 'boneancient'], stock = {stone = 123, bone = 61, boneancient = 11}},
	map_rebel_redoubt = {tier = 'medium', mod = 1.06, mob_loot = ['cloth', 'clothsilk'], stock = {wood = 106, stone = 54, woodiron = 10, iron = 10}},
	map_goblin_stronghold = {tier = 'medium', mod = 1.25, mob_loot = ['cloth', 'troll_blood'], stock = {woodiron = 79, leatherthick = 39, lizard_skin = 28}},
	map_ancient_jungle = {tier = 'hard', mod = 0.86, mob_loot = ['insect_chitin', 'leatherthick', 'lizard_skin', 'leathermythic', 'ogre_teeth', 'blue_moss'], stock = {woodiron = 66, woodmagic = 44, leatherthick = 28, leathermythic = 3}},
	map_fire_depths = {tier = 'hard', mod = 1.12, mob_loot = ['stone', 'obsidian', 'lizard_skin', 'crystalized_ether', 'fire_ruby', 'earth_shard'], stock = {iron = 111, mithril = 65, adamantine = 10}},
}

const FIGHTERS = 6
const GATHERERS = 3
const TABLE_UPGRADE = 'map_table'
const MAX_PARTIES = 3
const LOOT_SHARE = 0.8
const XP_SHARE = 0.8
const GATHERER_XP = 0.5
const STOCK_CAP = 2.0
#middle of the 2.0-2.5 gather_mods a dungeon rolls per material
const GATHER_MOD = 2.25
const REST_HOURS = 4
const FAME_EVENT = 'expedition_lead'
#leader's authority_factor -> the whole party's strength and gathering; neutral at 4, the usual best of a 6-10 household
const AUTHORITY_MOD = {1: 0.7, 2: 0.8, 3: 0.9, 4: 1.0, 5: 1.1, 6: 1.2}
