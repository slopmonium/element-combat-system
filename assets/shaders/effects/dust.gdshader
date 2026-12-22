shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// A puff of dust that frays as it spreads. COLOR.a runs from 1 to 0 over its life.

uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec4 lit : source_color = vec4(0.98, 0.86, 0.76, 1.0);
uniform vec4 shade : source_color = vec4(0.66, 0.54, 0.62, 1.0);

varying float seed;
varying float ground; // height over the floor

void vertex() {
	seed = float(INSTANCE_ID) * 0.37;
	float turn = seed * 9.0;
	mat2 spin = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn)));
	float size = length(MODEL_MATRIX[0].xyz);
	VERTEX.xy = spin * VERTEX.xy;
	ground = MODEL_MATRIX[3].y + (INV_VIEW_MATRIX[0].y * VERTEX.x + INV_VIEW_MATRIX[1].y * VERTEX.y) * size;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * size, INV_VIEW_MATRIX[1] * size, INV_VIEW_MATRIX[2] * size, MODEL_MATRIX[3]);
}

void fragment() {
	float away = length(UV * 2.0 - 1.0);
	float wisps = texture(noise, UV * 0.35 + seed).r;
	float body = smoothstep(1.0, 0.25, away + (wisps - 0.5) * 0.9) * smoothstep(1.0, 0.65, away);
	ALBEDO = mix(shade.rgb, lit.rgb, smoothstep(0.35, 0.65, wisps + (0.5 - UV.y) * 0.4));
	ALPHA = smoothstep(1.0 - COLOR.a, 1.25 - COLOR.a, body) * 0.38 * COLOR.a * smoothstep(0.0, 0.3, ground);
}
