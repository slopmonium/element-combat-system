shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never, blend_add, fog_disabled;
// A speck that glints as it turns.

global uniform vec4 regime_color : source_color;
global uniform float regime_strength;

uniform vec4 color : source_color = vec4(1.0, 0.82, 0.50, 1.0);

varying float shine;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	float size = length(MODEL_MATRIX[0].xyz);
	float life = INSTANCE_CUSTOM.y;
	float seed = float(INSTANCE_ID) * 1.7;
	shine = smoothstep(0.0, 0.2, life) * smoothstep(1.0, 0.8, life) * (0.35 + 0.65 * pow(0.5 + 0.5 * sin(TIME * 2.4 + seed), 4.0));
	shine *= smoothstep(1.0, 3.0, distance(origin, CAMERA_POSITION_WORLD));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * size, INV_VIEW_MATRIX[1] * size, INV_VIEW_MATRIX[2] * size, MODEL_MATRIX[3]);
}

void fragment() {
	float away = length(UV * 2.0 - 1.0);
	float dot_shape = smoothstep(1.0, 0.0, away);
	ALBEDO = mix(color.rgb, regime_color.rgb, regime_strength * 0.8) * (0.6 + 2.2 * smoothstep(0.45, 0.0, away));
	ALPHA = dot_shape * dot_shape * shine;
}
