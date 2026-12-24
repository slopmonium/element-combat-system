class_name TeamPair
extends RefCounted
## Two of a team, and what their emblems do to each other.

var first: Emblem.Id
var second: Emblem.Id
var reaction: ReactionDefinition
## Whether it would only come with the one who is being tried out.
var is_new := false


## Every pair of [param plan], as it is shown right now.
static func all_of(plan: TeamPlan, table: ReactionTable) -> Array[TeamPair]:
	var result: Array[TeamPair] = []
	var shown := plan.shown()
	for a in shown.size():
		for b in range(a + 1, shown.size()):
			var pair := TeamPair.new()
			pair.first = shown[a].emblem
			pair.second = shown[b].emblem
			pair.reaction = table.find(pair.first, pair.second)
			pair.is_new = plan.tried != null and plan.place in [a, b]
			result.append(pair)
	return result
