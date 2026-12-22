extends TestCase

const EFFECT_SHADERS := "res://assets/shaders/effects"


func test_steps_run_in_order_while_the_bar_only_grows() -> void:
	var order: Array[int] = []
	var shares: PackedFloat32Array = []
	var steps: Array[LoadingStep] = []
	for index in 6:
		steps.append(LoadingStep.new("step", func() -> void: order.append(index), 1.0 + index, index % 2 == 0))
	var sequence := LoadingSequence.new(tree)
	sequence.progressed.connect(func(share: float, _caption: String) -> void: shares.append(share))
	await sequence.run(steps, 0.4, 0.9)
	check_equal(order, [0, 1, 2, 3, 4, 5] as Array[int], "order")
	check_near(shares[0], 0.4, "begins where it was told to")
	check_near(shares[-1], 0.9, "ends where it was told to")
	for index in range(1, shares.size()):
		check(shares[index] >= shares[index - 1], "never goes back")


func test_what_needs_a_picture_gets_one_to_itself() -> void:
	var frames: Array[int] = []
	var steps: Array[LoadingStep] = []
	for index in 3:
		steps.append(LoadingStep.new("step", func() -> void: frames.append(Engine.get_process_frames()), 1.0, true))
	await LoadingSequence.new(tree).run(steps, 0.0, 1.0)
	check(frames[0] < frames[1] and frames[1] < frames[2], "one per picture")


func test_every_effect_shader_is_rehearsed() -> void:
	var rehearsed: Array[Shader] = []
	var samples := EffectSamples.all(GraphicsQuality.Effects.SPARKS)
	for sample in samples:
		var material := sample.material_override
		if sample is GPUParticles3D:
			material = (sample as GPUParticles3D).draw_pass_1.surface_get_material(0)
		rehearsed.append((material as ShaderMaterial).shader)
	for path in ResourceLoader.list_directory(EFFECT_SHADERS):
		if path.ends_with(".gdshader"):
			check(load(EFFECT_SHADERS.path_join(path)) in rehearsed, "%s has no sample in EffectSamples" % path)
	for sample in samples:
		sample.free()


func test_a_burst_leaves_its_shader_behind() -> void:
	ParticleBurst.sparks(Color.WHITE, 1, 1.0).free()
	ParticleBurst.embers(Color.WHITE, 1, 1.0).free()
	ParticleBurst.dust(1, 1.0).free()
	check_equal(ParticleBurst._kept.size(), 3, "one flight of each kind is kept, and its shader with it")


func test_the_world_is_whole_again_after_its_unveiling() -> void:
	var world := Node3D.new()
	tree.root.add_child(world)
	for index in 3:
		var shape := MeshInstance3D.new()
		shape.mesh = BoxMesh.new()
		shape.visible = index != 2
		world.add_child(shape)
	var steps := Unveiling.steps(world)
	check_equal(steps.size(), 2, "one kind of surface, and then everything")
	await LoadingSequence.new(tree).run(steps, 0.0, 1.0)
	check(not (world.get_child(2) as MeshInstance3D).visible, "what was hidden stays hidden")
	world.free()
