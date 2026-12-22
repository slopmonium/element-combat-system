shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Slivers thrown out from a blow. COLOR.rgb is a sliver's direction and COLOR.a its luck.

uniform vec4 color : source_color = vec4(1.0);
uniform float progress = 0.0;

varying float luck;

void vertex() {
	luck = COLOR.a;
	vec3 direction = normalize(COLOR.rgb * 2.0 - 1.0);
	float size = length(MODEL_MATRIX[0].xyz);
	float flown = (1.0 - pow(1.0 - progress, 3.0)) * (0.45 + 0.75 * luck);
	vec3 world = MODEL_MATRIX[3].xyz + direction * flown * size;
	world.y -= progress * progress * size * 0.35;
	vec3 at = (VIEW_MATRIX * vec4(world, 1.0)).xyz;
	vec2 along = normalize((VIEW_MATRIX * vec4(direction, 0.0)).xy + vec2(0.0001));
	vec2 aside = vec2(-along.y, along.x);
	float shrink = 1.0 - smoothstep(0.35, 1.0, progress);
	at.xy += (along * VERTEX.y * 0.20 * (0.5 + luck) + aside * VERTEX.x * 0.034) * size * shrink;
	POSITION = PROJECTION_MATRIX * vec4(at, 1.0);
}

void fragment() {
	vec2 p = abs(UV * 2.0 - 1.0);
	float inside = 1.0 - p.x - p.y;
	if (inside < 0.0) {
		discard;
	}
	ALBEDO = mix(color.rgb * 1.2, vec3(1.5), smoothstep(0.35, 0.8, inside + luck * 0.15));
	ALPHA = color.a;
}
