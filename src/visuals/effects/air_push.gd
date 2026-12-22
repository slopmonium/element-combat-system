class_name AirPush
extends Node
## Lets heavy blows and reactions push the air, so that capes, hair and banners feel them.

const HEAVY := 0.35
const REACTION := 0.6
const SCHISM := 1.0

@export var battle: Battle


func _ready() -> void:
	battle.dealer.dealt.connect(func(report: HitReport) -> void:
		if report.kind == HitReport.Kind.HIT and report.heavy:
			Wind.blast(report.position, HEAVY))
	battle.reactions.reacted.connect(func(report: ReactionReport) -> void:
		Wind.blast(report.victim.position, SCHISM if report.definition.family() == ReactionDefinition.Family.SCHISM else REACTION))
