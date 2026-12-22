shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// A shot's head and tail, turned about its path to face the camera. UV.y runs head to tail.

uniform vec4 color : source_color = vec4(1.0);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;

void vertex() {
	vec3 along = normalize((MODELVIEW_MATRIX * vec4(0.0, 0.0, 1.0, 0.0)).xyz);
	vec3 at = (MODELVIEW_MATRIX * vec4(0.0, 0.0, VERTEX.z, 1.0)).xyz;
	vec3 aside = normalize(cross(along, at) + vec3(0.0001));
	float size = length(MODEL_MATRIX[0].xyz);
	POSITION = PROJECTION_MATRIX * vec4(at + aside * VERTEX.x * size, 1.0);
}

void fragment() {
	float across = abs(UV.x * 2.0 - 1.0);
	float wide = UV.y < 0.14 ? sqrt(max(1.0 - pow((0.14 - UV.y) / 0.14, 2.0), 0.0)) : pow(1.0 - (UV.y - 0.14) / 0.86, 0.75);
	float depth = 1.0 - across / max(wide, 0.001);
	float streaks = texture(noise, vec2(UV.x * 0.7, UV.y * 0.3 - TIME * 1.6)).b;
	float body = smoothstep(0.0, 0.16, depth) * smoothstep(0.25, 0.55, streaks + depth * 0.5 + (0.5 - UV.y) * 0.7);
	ALBEDO = mix(color.rgb * 1.15, vec3(1.7), smoothstep(0.42, 0.72, depth) * smoothstep(0.6, 0.1, UV.y));
	ALPHA = clamp(body, 0.0, 1.0) * color.a * step(0.0, depth);
}
