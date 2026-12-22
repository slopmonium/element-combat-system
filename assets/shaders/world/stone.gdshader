shader_type spatial;
render_mode specular_disabled;
// Cut stone, rock and bark: painted grain, worn light edges, moss where it faces up.

#include "res://assets/shaders/toon.gdshaderinc"
#include "res://assets/shaders/wind.gdshaderinc"

uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec4 moss : source_color = vec4(0.52, 0.56, 0.27, 1.0);
uniform float mossiness = 0.55;
uniform float grain = 0.22;
uniform float give = 0.0; // how far it leans in the wind, for each metre of height squared

varying vec3 world;
varying vec3 facing;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (give > 0.0) {
		vec3 lean = wind_lean(world, TIME) * give * VERTEX.y * VERTEX.y;
		VERTEX += transpose(mat3(MODEL_MATRIX)) * lean / length(MODEL_MATRIX[1].xyz);
	}
	NORMAL = normalize(NORMAL);
	facing = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec2 side = abs(facing.x) > abs(facing.z) ? world.zy : world.xy;
	vec2 at = abs(facing.y) > 0.7 ? world.xz : side;
	vec4 patches = texture(noise, at * 0.09);
	vec4 detail = texture(noise, at * 0.33);
	vec3 color = painted(COLOR.rgb) * (1.0 - grain + grain * 2.0 * (patches.r * 0.6 + detail.a * 0.4));
	color *= 0.94 + 0.12 * detail.b;
	float growth = smoothstep(0.35, 0.85, facing.y + (patches.r - 0.5) * 1.3) * mossiness;
	ALBEDO = mix(color, moss.rgb * (0.7 + 0.6 * detail.a), growth * COLOR.a);
	SPECULAR = 0.0;
}

void light() {
	DIFFUSE_LIGHT += LIGHT_IS_DIRECTIONAL ? toon(dot(NORMAL, LIGHT) * 0.5 + 0.5, ATTENUATION, 0.52, 0.09, LIGHT_COLOR) : lamp(dot(NORMAL, LIGHT) * 0.5 + 0.5, ATTENUATION, LIGHT_COLOR);
}
