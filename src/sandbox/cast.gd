class_name Cast
## Everyone who can appear, on either side.


static func everyone() -> Array[ActorDefinition]:
	var result: Array[ActorDefinition] = []
	result.append_array(Roster.all())
	result.append_array(EnemySpawner.archetypes())
	return result


## The looks of all who are built in code.
static func figures() -> Array[FigureDefinition]:
	var result: Array[FigureDefinition] = []
	for definition in everyone():
		if definition.figure and not definition.visual:
			result.append(definition.figure)
	return result
