extends Reference

const category = 'fucking'
var code = 'triplepen'
var order = 10.01
var givers
var takers
const canlast = true
const giverpart = 'penis'
const takerpart = 'vagina'
var taker_parts_by_giver = ['vagina', 'anus', 'mouth']
const virginloss = true
const givertags = ['penis', 'group', 'dom']
const takertags = ['vagina', 'anal', 'mouth', 'penetration', 'group', 'sub']
const giver_skill = ['penetration']
var taker_skill = ['pussy', 'anal', 'oral']
var consent_level = 40
const consent_giver = 4
var consent_taker = 5
var taker_sensitivity = 350

func requirements():
	if takers.size() != 1 || givers.size() != taker_parts_by_giver.size():
		return false
	var taker = takers[0]
	if taker in givers || !taker.person.get_stat('has_pussy'):
		return false
	for giver in givers:
		if givers.count(giver) != 1 || (giver.person.get_stat('penis_size') == '' && !giver.strapon):
			return false
	return true

func getname(_state = null):
	return tr('SEXACTION_' + code.to_upper())

func initiate():
	return tr('SEXACTION_' + code.to_upper() + '_INITIATE_1')

func getongoingname(_givers, _takers):
	return tr('SEXACTION_' + code.to_upper() + '_ONGOING_1')

func getongoingdescription(_givers, _takers):
	return tr('SEXACTION_' + code.to_upper() + '_ONGOING_DESC_1')

func givereffect(member):
	return {sens = 175 if member.person.get_stat('penis_size') == '' else 210}

func takereffect(_member):
	return {sens = taker_sensitivity}
