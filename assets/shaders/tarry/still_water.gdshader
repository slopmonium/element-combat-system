shader_type spatial;
render_mode specular_disabled, cull_disabled, shadows_disabled;
// Water that stopped in mid-air. Inside the lamp's circle it falls again. COLOR.r is how far
// along its way a drop has come, COLOR.g how thick the water is there, and COLOR.b is 1 where it
// lies in a basin.

global uniform vec4 lamp_circle; // a place, and how far things go on around it

uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec4 deep : source_color = vec4(0.36, 0.44, 0.78, 1.0);
uniform vec4 bright : source_color = vec4(0.80, 0.84, 1.0, 1.0);
uniform float flowing = 0.0;

varying float along;
varying float thick;
varying float lying;
varying vec3 at;

void vertex() {
	along = COLOR.r;
	thick = COLOR.g;
	lying = COLOR.b;
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float moving = max(flowing, smoothstep(lamp_circle.w + 1.5, lamp_circle.w, distance(at, lamp_circle.xyz)) * step(0.1, lamp_circle.w));
	VERTEX += NORMAL * sin(along * 26.0 - TIME * 11.0 * moving) * 0.035 * thick;
}

void fragment() {
	float moving = max(flowing, smoothstep(lamp_circle.w + 1.5, lamp_circle.w, distance(at, lamp_circle.xyz)) * step(0.1, lamp_circle.w));
	float run = along * 1.3 - TIME * 0.9 * moving;
	float streaks = texture(noise, vec2(UV.x * 1.4, run)).r;
	float edge = pow(1.0 - abs(dot(normalize(NORMAL), VIEW)), 1.6) * (1.0 - 0.75 * lying);
	float foam = smoothstep(0.56 + 0.06 * lying, 0.68, streaks + edge * 0.18);
	ALBEDO = mix(deep.rgb, bright.rgb, clamp(foam + edge * 0.6, 0.0, 1.0));
	ALPHA = clamp(0.42 + edge * 0.35 + foam * 0.4, 0.0, 0.94);
	EMISSION = bright.rgb * foam * 0.10;
}

void light() {
	float facing = dot(NORMAL, LIGHT) * 0.5 + 0.5;
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(0.5, 1.0, smoothstep(0.4, 0.6, facing)) * mix(0.55, 1.0, ATTENUATION);
	if (LIGHT_IS_DIRECTIONAL) {
		float shine = pow(clamp(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0, 1.0), 90.0);
		SPECULAR_LIGHT += smoothstep(0.35, 0.6, shine) * LIGHT_COLOR / PI;
	}
}
