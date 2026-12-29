class_name RoomDevice
extends Node3D
## Something in a room of the Roots that does something. It rests while nobody is near.

## What it does that can be seen or heard. [RootsSounds] and [RootsVfx] know how.
enum Deed { CLANK, GRIND, FIRE, KINDLE, OUT, CRACK, CRASH, CHIME, WRONG, STARE, BLINK, FALL, DONE, RUSTLE }

@warning_ignore("unused_signal")
signal happened(deed: Deed, at: Vector3)

var battle: Battle
var team: Team


## Called once the fight is known, before anybody comes near.
func host(in_battle: Battle, for_team: Team) -> void:
	battle = in_battle
	team = for_team


func tell(deed: Deed) -> void:
	happened.emit(deed, global_position)


## Where the one who is on the field stands, measured from here. INF if nobody does.
func walker() -> Vector3:
	return to_local(team.active.global_position) if team and team.active else Vector3.INF


## Everybody of either side who stands within a box around here.
func those_within(half: Vector3) -> Array[Combatant]:
	return battle.registry.all().filter(func(who: Combatant) -> bool:
		var at := to_local(who.position)
		return who.on_field and who.is_alive() and absf(at.x) <= half.x and absf(at.z) <= half.z and at.y >= -0.6 and at.y <= half.y)


static func seen(mesh: Mesh, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	return instance
