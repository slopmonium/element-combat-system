class_name WindLine
## A stroke of pale paint that shows how the air moves, pointed at both ends.

const PALE := Color("fffaf0")


## Along [param path], which has at least three points.
static func draw(on: StripMesh, path: PackedVector3Array, wide: float) -> void:
	var last := path.size() - 1
	var edges: PackedVector3Array = []
	var colors: PackedColorArray = []
	edges.resize(last * 2 + 2)
	colors.resize(last * 2 + 2)
	colors.fill(PALE)
	for step in last + 1:
		var way := path[mini(step + 1, last)] - path[maxi(step - 1, 0)]
		# Upright, because people look at them from the side.
		var across := way.cross(way.cross(Vector3.UP)).normalized() * (wide * 0.5 * sin(PI * step / last))
		edges[step * 2] = path[step] - across
		edges[step * 2 + 1] = path[step] + across
	on.add_band(edges, colors)
