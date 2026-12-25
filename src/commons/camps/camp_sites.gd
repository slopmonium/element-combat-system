class_name CampSites
## Which scenery belongs to which look of a camp.


## [param title] names it for [ReadyMade].
static func of(title: String, emblem: Emblem.Id, definition: CampDefinition) -> CampSite:
	match definition.look:
		CampDefinition.Look.BARRICADE:
			return BarricadeCamp.new(title, emblem, definition)
		CampDefinition.Look.ASSEMBLY:
			return AssemblyCamp.new(title, emblem, definition)
		CampDefinition.Look.GATE:
			return GateCamp.new(title, emblem, definition)
		CampDefinition.Look.YARD:
			return DrillYard.new(title, emblem, definition)
		CampDefinition.Look.READING:
			return ReadingCamp.new(title, emblem, definition)
		CampDefinition.Look.COPYISTS:
			return CopyistCamp.new(title, emblem, definition)
		CampDefinition.Look.HUTS:
			return HutCircle.new(title, emblem, definition)
		CampDefinition.Look.FENCE:
			return FenceCamp.new(title, emblem, definition)
	return TentCamp.new(title, emblem, definition)
