shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Fire along a Trail3D. UV.x is metres along the way, fixed in space, and UV.y runs across.
// The opacity of the vertices is how fresh the fire is.

uniform vec4 tint : source_color = vec4(1.0);
uniform float hot = 0.0; // up to 1, where nearly all of it is white
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;

const float RISE = 0.34; // metres that fire has risen when it dies

void vertex() {
	// Turns the strip to the camera. CUSTOM0 holds which way the trail goes, and half its width.
	if (dot(CUSTOM0.xyz, CUSTOM0.xyz) > 0.0) {
		vec3 eye = (inverse(MODELVIEW_MATRIX) * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
		vec3 aside = cross(VERTEX - eye, CUSTOM0.xyz);
		VERTEX += CUSTOM0.w * aside / max(length(aside), 0.0001);
	}
	float old = 1.0 - COLOR.a;
	VERTEX += (inverse(MODEL_MATRIX) * vec4(0.0, RISE * old * old, 0.0, 0.0)).xyz;
}

void fragment() {
	float fresh = COLOR.a;
	float depth = 1.0 - abs(UV.y * 2.0 - 1.0);
	float streaks = texture(noise, vec2(UV.y * 0.55 + TIME * 0.35, UV.x * 0.22 + TIME * 0.5)).b;
	float licks = texture(noise, vec2(UV.y * 1.3 - TIME * 0.6, UV.x * 0.6)).b;
	float body = depth * 1.15 + (streaks * 0.65 + licks * 0.35 - 0.5) * mix(1.5, 0.7, fresh) - (1.0 - fresh) * 0.42;
	vec3 fire = mix(tint.rgb * vec3(0.85, 0.42, 0.35), tint.rgb * 1.15, smoothstep(0.12, 0.34, body));
	ALBEDO = mix(fire, vec3(1.7, 1.6, 1.35), smoothstep(0.62 - hot * 0.22, 0.90 - hot * 0.2, body) * smoothstep(0.5 - hot * 0.4, 0.95 - hot * 0.3, fresh));
	ALPHA = smoothstep(0.08, 0.16, body) * tint.a * smoothstep(0.0, 0.12, fresh);
}
