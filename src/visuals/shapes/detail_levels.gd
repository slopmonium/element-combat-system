class_name DetailLevels
## Gives a mesh simpler versions of itself, between which the engine chooses by how large it is
## in the picture. Models get theirs when they are imported, but what is built in code has none.

## Edges sharper than these stay sharp, in degrees: where simpler versions merge corners, and
## where they are split again.
const MERGED_BELOW := 60.0
const SPLIT_ABOVE := 25.0


## The mesh as it is, with simpler versions for further away. Too few triangles get none.
static func added_to(mesh: ArrayMesh) -> ArrayMesh:
	var levels := ImporterMesh.from_mesh(mesh)
	levels.generate_lods(MERGED_BELOW, SPLIT_ABOVE, [])
	return levels.get_mesh()
