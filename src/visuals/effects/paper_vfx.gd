class_name PaperVfx
extends Node
## Shows who is made of paper: they fly apart into loose pages, and lose one now and then.

const SCATTERED := 11
const FORCE := 3.4
## Seconds between two pages that one made of paper loses, and how near one has to be to see it.
const SHEDDING := Vector2(1.1, 2.4)
const NEAR := 30.0

@export var battle: Battle

## Seconds until the next page, for each of them.
var _until: Dictionary[Combatant, float] = {}


func _ready() -> void:
	battle.combatant_joined.connect(func(combatant: Combatant) -> void:
		var actor := combatant.body as Actor
		if actor:
			actor.scattered.connect(_fly_apart.bind(actor)))
	battle.combatant_left.connect(func(combatant: Combatant) -> void: _until.erase(combatant))


func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	for combatant in battle.registry.all():
		if not _is_paper(combatant) or not combatant.on_field or not combatant.is_alive():
			continue
		_until[combatant] = _until.get(combatant, randf() * SHEDDING.y) - delta
		if _until[combatant] > 0.0:
			continue
		_until[combatant] = randf_range(SHEDDING.x, SHEDDING.y)
		if camera and camera.global_position.distance_to(combatant.position) < NEAR:
			_let_fly(LoosePages.new(1, 1.5, 0.7), combatant.position)


static func _is_paper(combatant: Combatant) -> bool:
	var actor := combatant.body as Actor
	return actor != null and actor.definition is EnemyDefinition and (actor.definition as EnemyDefinition).of_paper


func _fly_apart(actor: Actor) -> void:
	_let_fly(LoosePages.new(SCATTERED, actor.definition.height, FORCE), actor.global_position)


func _let_fly(pages: LoosePages, at: Vector3) -> void:
	add_child(pages)
	pages.global_position = at
