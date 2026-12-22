class_name HangingDrops
extends Node3D
## Rain that stopped on its way down, and embers around the star.

const DROP := preload("res://assets/shaders/tarry/drop.gdshader")
const BOX := Vector3(26, 16, 26)
const RAIN: PackedInt32Array = [420, 1000, 1800]
const EMBERS := 900
const SEED := 3
## Where there is a roof overhead: the inn, the house in the air, and the star.
const ROOFS: Array[Vector4] = [Vector4(-33.5, -19.5, -34, -23), Vector4(-27.0, -19.0, -34.4, -27.6), Vector4(-8, 8, -52, -36)]
const ROOF_HEIGHTS: Array[Vector2] = [Vector2(0, 9), Vector2(25, 28.5), Vector2(57.9, 68.5)]

var _rain := MultiMeshInstance3D.new()

## 1 once it goes on falling.
var falling := 0.0:
	set(value):
		falling = value
		(_rain.material_override as ShaderMaterial).set_shader_parameter(&"falling", value)


func _ready() -> void:
	_rain.multimesh = ReadyMade.take("tarry_rain", _scatter)
	_rain.material_override = _material(BOX, 0.017, 6.0, 0.55)
	_place(_rain)
	var embers := MultiMeshInstance3D.new()
	embers.multimesh = ReadyMade.take("tarry_embers", _smoulder)
	var glow := _material(Vector3.ZERO, 0.05, 1.0, 0.9)
	glow.set_shader_parameter(&"lit", Color("ffb964"))
	embers.material_override = glow
	_place(embers)


func show_effects(effects: GraphicsQuality.Effects) -> void:
	_rain.multimesh.visible_instance_count = RAIN[effects]


func _place(drops: MultiMeshInstance3D) -> void:
	drops.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	drops.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	drops.custom_aabb = AABB(Vector3(-150, -20, -150), Vector3(300, 140, 300))
	add_child(drops)


func _material(box: Vector3, size: float, stretch: float, strength: float) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = DROP
	material.set_shader_parameter(&"box", box)
	material.set_shader_parameter(&"size", size)
	material.set_shader_parameter(&"stretch", stretch)
	material.set_shader_parameter(&"strength", strength)
	material.set_shader_parameter(&"star", TownPlan.STAR)
	material.set_shader_parameter(&"dry", ROOFS)
	material.set_shader_parameter(&"dry_height", ROOF_HEIGHTS)
	return material


func _scatter() -> MultiMesh:
	var chance := RandomNumberGenerator.new()
	chance.seed = SEED
	var crowd := Crowd.new(_card())
	for index in RAIN[-1]:
		crowd.add(Transform3D(Basis.IDENTITY, Vector3(chance.randf(), chance.randf(), chance.randf()) * BOX), Color(chance.randf(), 0, 0))
	return crowd.gather()


## Thick around the star and what was torn up, thin over the roofs.
func _smoulder() -> MultiMesh:
	var chance := RandomNumberGenerator.new()
	chance.seed = SEED + 1
	var crowd := Crowd.new(_card())
	for index in EMBERS:
		var way := Vector3(chance.randfn(), chance.randfn() * 0.75 - 0.35, chance.randfn()).normalized()
		var at := TownPlan.STAR + way * (13.0 + 62.0 * pow(chance.randf(), 1.5))
		if at.y < 3.0:
			at.y = chance.randf_range(6.0, 40.0)
		crowd.add(Transform3D(Basis.IDENTITY, at), Color(chance.randf(), 0, 0))
	return crowd.gather()


static func _card() -> QuadMesh:
	var card := QuadMesh.new()
	card.size = Vector2.ONE * 2.0
	return card
