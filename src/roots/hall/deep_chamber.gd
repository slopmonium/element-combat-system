class_name DeepChamber
extends StaticBody3D
## The round chamber under the hall, where all roots meet. Whoever is to be fought here has yet to
## come. For now it is empty, and one can go back up.

signal left

const AT := Vector3(0, -20, 0)
const RADIUS := 13.0
const HIGH := 19.0
const SIDES := 12
const TONE := Color("5f5468")
const GROUND := Color("8d8390")
const ROOT := Color("6d5660")
const WORDS := "Six roots, and they all come from one.\nWhoever tends it is not here yet."

var _way_up := Usable.new()


func _ready() -> void:
	position = AT
	Stonework.fill(self, "roots_chamber", Stonework.once(_raise), WorldMaterial.stone(0.05))
	add_child(Inscription.new(WORDS, 4.0))
	_way_up.prompt = "Climb back up"
	_way_up.position = Vector3(0, 1.0, RADIUS - 1.4)
	_way_up.used.connect(left.emit)
	add_child(_way_up)
	var light := OmniLight3D.new()
	light.position.y = 7.0
	light.light_color = Color("c9a8ff")
	light.light_energy = 1.4
	light.omni_range = 24.0
	add_child(light)


func _raise(m: Masonry) -> void:
	m.body(PartMesh.new().cone(RADIUS + 0.6, RADIUS + 0.6, 1.0, GROUND, Vector3.DOWN * 0.5))
	var wide := 2.0 * RADIUS * tan(PI / SIDES) + 0.4
	for index in SIDES:
		m.at(Vector3.ZERO, 360.0 * index / SIDES, func() -> void:
			m.block(Vector3(wide, HIGH, 0.8), TONE.lightened(0.05 * (index % 2)), Vector3(0, HIGH / 2.0, -RADIUS - 0.4)))
	for emblem in Emblem.ALL: # a root of each comes down the wall and creeps to the middle
		var color := ROOT.lerp(EmblemCatalog.color_of(emblem), 0.25)
		m.at(Vector3.ZERO, -60.0 * emblem, func() -> void:
			var path: PackedVector3Array = [Vector3(0.4, HIGH, -RADIUS), Vector3(-0.3, 9, -RADIUS + 0.4), Vector3(0.5, 2.6, -RADIUS + 0.7), Vector3(0, 0.3, -RADIUS + 2.6), Vector3(0.5, 0.12, -8), Vector3(-0.2, 0.08, -4), Vector3(0, 0.05, -1.4)]
			m.shape(PartMesh.new().sweep(path, [1.2, 1.0, 0.85, 0.6, 0.4, 0.28, 0.15], color, Vector3.BACK, 0.8, 7)))
	m.trim(Vector3(1.6, 0.16, 1.6), GROUND.lightened(0.25), Vector3(0, 0.02, 0), Vector3(0, 45, 0))
	for step in 6: # a ladder, for whoever climbs back
		m.trim(Vector3(1.6, 0.12, 0.2), ROOT.lightened(0.2), Vector3(0, 0.6 + step * 0.7, RADIUS - 0.35))
