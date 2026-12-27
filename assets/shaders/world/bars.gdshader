shader_type spatial;
render_mode specular_disabled;
// Iron bars. Between the lens and the fighter it follows only a few specks of them are left, because
// the camera goes through them and they would hide the fight.

#include "res://assets/shaders/toon.gdshaderinc"

uniform float shine = 0.0; // how much of its colour glows by itself
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;

const float FIGHTER = 4.5; // metres from the lens: nearer than the fighter usually is
const float BESIDE = 0.3; // how far to the side the way to the fighter reaches, per metre from the lens
const float LENS = 1.0; // whatever is this close goes, wherever it is
const float LEFT = 0.14;

varying vec3 place;
varying vec3 side;
varying vec3 seen_at;

void vertex() {
	place = VERTEX;
	side = NORMAL;
	seen_at = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float speckle(vec2 at) {
	return fract(52.9829189 * fract(dot(floor(at), vec2(0.06711056, 0.00583715))));
}

void fragment() {
	float away = -seen_at.z;
	float aside = length(seen_at.xy) / max(away, 0.01);
	float hiding = (1.0 - smoothstep(BESIDE, BESIDE * 1.5, aside)) * (1.0 - smoothstep(FIGHTER - 0.5, FIGHTER, away));
	hiding = max(hiding, 1.0 - smoothstep(LENS, LENS * 1.6, away));
	if (speckle(FRAGCOORD.xy) > mix(1.01, LEFT, hiding)) {
		discard;
	}
	vec2 at = abs(side.x) > abs(side.z) ? place.zy : place.xy;
	ALBEDO = painted(COLOR.rgb) * (0.8 + 0.4 * texture(noise, at * 0.33).a);
	EMISSION = painted(COLOR.rgb) * shine;
	ALBEDO *= 1.0 - min(shine, 1.0);
	SPECULAR = 0.0;
}

void light() {
	vec3 way = LIGHT_IS_DIRECTIONAL ? sunward(LIGHT, seen_at, VIEW_MATRIX) : LIGHT;
	float facing = dot(NORMAL, way) * 0.5 + 0.5;
	DIFFUSE_LIGHT += LIGHT_IS_DIRECTIONAL ? toon(facing, ATTENUATION, 0.52, 0.09, LIGHT_COLOR) : lamp(facing, ATTENUATION, LIGHT_COLOR);
}
