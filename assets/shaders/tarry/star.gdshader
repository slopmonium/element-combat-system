shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
// The star: a ball of light, white where one looks into it and golden toward its edge.

uniform float awake = 1.0;
uniform vec4 heart : source_color = vec4(1.0, 0.985, 0.92, 1.0);
uniform vec4 body : source_color = vec4(1.0, 0.90, 0.56, 1.0);
uniform vec4 edge : source_color = vec4(1.0, 0.70, 0.26, 1.0);
uniform vec4 dream_heart : source_color = vec4(0.62, 0.72, 1.0, 1.0);
uniform vec4 dream_edge : source_color = vec4(0.23, 0.27, 0.58, 1.0);

uniform float door = 0.0; // 1 once one can go in

varying vec3 place;

void vertex() {
	place = VERTEX;
}

void fragment() {
	if (door > 0.5 && place.z > 0.0 && abs(place.x) < 0.62 && place.y > -2.05 && place.y < 0.32) {
		discard;
	}
	float inward = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 burning = mix(edge.rgb, body.rgb, smoothstep(0.0, 0.45, inward));
	burning = mix(burning, heart.rgb, smoothstep(0.30, 0.90, inward));
	// A soft swell of light on the lower side, over the town.
	burning *= 1.12 + 0.18 * smoothstep(0.2, 1.0, inward);
	vec3 sleeping = mix(dream_edge.rgb, dream_heart.rgb, smoothstep(0.1, 1.0, inward));
	ALBEDO = mix(sleeping, burning, awake);
}
