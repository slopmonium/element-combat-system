class_name EffectSamples
## One example of every effect a fight can show.

## Bursts fly this long before they are first drawn. Otherwise they would not fly at all
## while the game stands still, and their flight would stay unprepared.
const MOMENT := 0.1


static func all(detail: GraphicsQuality.Effects) -> Array[GeometryInstance3D]:
	var samples: Array[GeometryInstance3D] = []
	for material in EffectFactory.materials() + ProjectileLook.materials() + FieldLook.materials() + DangerMark.materials() + Fumes.materials() + GroundBurst.materials() + GroundShade.materials() + VerdictShow.materials() + RedactionShow.materials() + UprisingShow.materials() + HomecomingShow.materials() + ShadowWolf.materials() + NoFixedAddressShow.materials():
		samples.append(_patch(material))
	if detail != GraphicsQuality.Effects.SIMPLE:
		for burst: ParticleBurst in [ParticleBurst.sparks(Color.WHITE, 1, 1.0), ParticleBurst.embers(Color.WHITE, 1, 1.0), ParticleBurst.dust(1, 1.0)]:
			burst.preprocess = MOMENT
			burst.emitting = true
			samples.append(burst)
	return samples


## Those that are laid over the finished picture.
static func overlays() -> Array[Material]:
	return [InkWash.paint(), Nightfall.paint(), BloodDusk.paint()]


static func of_shaders(shaders: Array[Shader]) -> Array[Material]:
	var result: Array[Material] = []
	for shader in shaders:
		var material := ShaderMaterial.new()
		material.shader = shader
		result.append(material)
	return result


static func _patch(material: Material) -> MeshInstance3D:
	var patch := MeshInstance3D.new()
	patch.mesh = QuadMesh.new()
	patch.material_override = material
	patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return patch
