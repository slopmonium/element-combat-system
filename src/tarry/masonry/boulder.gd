class_name Boulder
## A rock with flat, broken sides.


## [param at] is its middle. Only what is [param firm] stops anyone.
static func raise(m: Masonry, at: Vector3, size: Vector3, seed: int, tone: Color, firm := false) -> void:
	var noise := FastNoiseLite.new()
	noise.seed = seed
	noise.frequency = 0.9
	var ball := SphereMesh.new()
	ball.radius = 0.5
	ball.height = 1.0
	ball.radial_segments = 7
	ball.rings = 3
	var rock := PartMesh.new().add(ball, tone, Vector3.ZERO)
	for index in rock.vertices.size():
		var way := rock.vertices[index]
		rock.vertices[index] = way * (1.0 + noise.get_noise_3dv(way * 2.0) * 0.8) * size
	var cut := rock.faceted()
	var placed := Transform3D(Basis.from_euler(Vector3(seed * 0.7, seed * 1.9, seed * 1.1)), at)
	m.shape(cut, placed)
	if firm:
		m.solid(cut, placed)
