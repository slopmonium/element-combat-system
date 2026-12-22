shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
// The clouds below the island, melting into the horizon.

global uniform vec4 regime_color : source_color;
global uniform float regime_strength;

uniform sampler2D sea : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec2 sunward = vec2(-0.86, -0.5);
uniform vec4 shade : source_color = vec4(0.60, 0.52, 0.75, 1.0);
uniform vec4 body : source_color = vec4(0.96, 0.74, 0.66, 1.0);
uniform vec4 lit : source_color = vec4(1.0, 0.93, 0.80, 1.0);
uniform vec4 air : source_color = vec4(1.0, 0.88, 0.70, 1.0);

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 at = vec2(dot(world.xz, vec2(-sunward.y, sunward.x)), -dot(world.xz, sunward));
	vec2 near = texture(sea, at / 95.0 + vec2(TIME * 0.0016, 0.0)).rg;
	vec2 far = texture(sea, at / 260.0 + vec2(TIME * 0.0008, 0.3)).rg;
	float light = near.r * 0.6 + far.r * 0.5;
	vec3 color = mix(shade.rgb, body.rgb, smoothstep(0.12, 0.5, light));
	color = mix(color, lit.rgb, smoothstep(0.5, 0.95, light));
	color = mix(color, color * (0.55 + regime_color.rgb * 0.75), regime_strength * 0.5);
	float away = length(world.xz);
	ALBEDO = mix(color, mix(air.rgb, regime_color.rgb, regime_strength * 0.42), smoothstep(60.0, 430.0, away));
}
