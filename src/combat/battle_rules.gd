class_name BattleRules
extends RefCounted
## The rule data a battle is played with, loaded from the data folder.

const REACTIONS := "res://data/reactions"
const LAWS := "res://data/laws"
const TUNING := "res://data/tuning/compass.tres"

var reactions: ReactionTable
var laws: LawBook
var tuning: CompassTuning


static func from_data() -> BattleRules:
	var rules := BattleRules.new()
	var definitions: Array[ReactionDefinition] = []
	definitions.assign(ResourceFolder.load_all(REACTIONS))
	var law_list: Array[LawDefinition] = []
	law_list.assign(ResourceFolder.load_all(LAWS))
	rules.reactions = ReactionTable.new(definitions)
	rules.laws = LawBook.new(law_list)
	rules.tuning = load(TUNING)
	return rules
