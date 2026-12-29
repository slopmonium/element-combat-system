// Simple trees that stand far away for others, which come into view nearby. See DistantTrees.

uniform float steps_aside = 0.0; // nearer than this, in metres, they are not drawn. 0 for all that is always there

bool has_stepped_aside(vec3 mark, vec3 eye) {
	return steps_aside > 0.0 && distance(mark, eye) < steps_aside;
}
