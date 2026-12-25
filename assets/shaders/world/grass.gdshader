shader_type spatial;
render_mode cull_disabled, specular_disabled, depth_draw_always, world_vertex_coords;
// Tufts swaying in gusts that roll across the island. COLOR.r is the height along a blade,
// and COLOR.g is 1 on petals. INSTANCE_CUSTOM.r is a random number and .g makes it a flower.
//
// Tufts stay where they stand, unless the field roams: then it goes along with the camera,
// every tuft it leaves on one side comes back on the other, and pictures seen from above say
// how high the land lies and what grows on it. INSTANCE_CUSTOM.b decides who grows where
// little does.

#include "res://assets/shaders/toon.gdshaderinc"
#include "res://assets/shaders/wind.gdshaderinc"

uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec4 root : source_color = vec4(0.33, 0.40, 0.19, 1.0);
uniform vec4 tip : source_color = vec4(0.83, 0.74, 0.36, 1.0);
uniform vec4 petal : source_color = vec4(1.0, 0.95, 0.86, 1.0);
uniform vec4 other_petal : source_color = vec4(1.0, 0.95, 0.86, 1.0); // for some of the flowers
uniform vec4 grain : source_color = vec4(0.80, 0.66, 0.50, 1.0);

uniform float roam = 0.0; // how wide the roaming field is, in metres
uniform sampler2D lie : filter_nearest, repeat_disable; // the height at each corner of the land
uniform vec3 lie_from; // the first corner in x and z, and how far apart they are
uniform sampler2D growth : filter_linear, repeat_disable, hint_default_black; // red grass, green flowers, blue grain
uniform sampler2D tints : filter_linear, repeat_disable, hint_default_white; // what the colours are multiplied by there
uniform vec4 growth_from; // its first corner in x and z, and how wide and long it is

const float TIPS_IN_LIGHT = 0.75;

varying float along;
varying float petals;
varying float patches;
varying vec3 kind; // random, flower, grain
varying float facing;
varying vec3 tint;

// The land under a place, on the same triangles as its mesh, and the way it faces.
vec4 land(vec2 at) {
	vec2 cell = (at - lie_from.xy) / lie_from.z;
	ivec2 first = ivec2(floor(cell));
	vec2 share = fract(cell);
	bool far = share.x + share.y > 1.0;
	float corner = texelFetch(lie, far ? first + ivec2(1) : first, 0).r;
	float beside_x = texelFetch(lie, first + (far ? ivec2(0, 1) : ivec2(1, 0)), 0).r;
	float beside_z = texelFetch(lie, first + (far ? ivec2(1, 0) : ivec2(0, 1)), 0).r;
	vec2 rise = vec2(beside_x - corner, beside_z - corner);
	vec2 away = far ? vec2(1.0) - share : share;
	vec2 slope = (far ? -rise : rise) / lie_from.z;
	return vec4(normalize(vec3(-slope.x, 1.0, -slope.y)), corner + dot(rise, away));
}

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	along = COLOR.r;
	petals = COLOR.g;
	kind = vec3(INSTANCE_CUSTOM.rg, 0.0);
	facing = 0.8;
	tint = vec3(1.0);
	float tall = 1.0;
	vec3 at = VERTEX - origin;
	if (roam > 0.0) {
		vec3 ahead = -INV_VIEW_MATRIX[2].xyz;
		vec2 middle = CAMERA_POSITION_WORLD.xz + ahead.xz * roam * 0.40;
		vec2 within = fract((origin.xz - middle) / roam + 0.5) - 0.5;
		origin.xz = middle + within * roam;
		vec4 ground = land(origin.xz);
		origin.y = ground.w;
		vec2 seen = (origin.xz - growth_from.xy) / growth_from.zw;
		vec3 grown = textureLod(growth, seen, 0.0).rgb;
		tint = textureLod(tints, seen, 0.0).rgb;
		kind.z = smoothstep(0.35, 0.65, grown.b) * (1.0 - kind.y);
		// Shorter toward the field's edge, and nothing at all where it is bare.
		tall = smoothstep(0.5, 0.40, max(abs(within.x), abs(within.y))) * step(INSTANCE_CUSTOM.b + 0.02, kind.y > 0.5 ? grown.g : max(grown.r, grown.b));
		at *= tall * mix(vec3(0.75 + 0.35 * grown.r), vec3(1.5, 2.1, 1.5), kind.z);
		vec3 way = near_sun.w > 0.5 ? normalize(near_sun.xyz - origin) : vec3(0.0, 1.0, 0.0);
		facing = mix(0.8, dot(ground.xyz, way) * 0.5 + 0.5, near_sun.w);
	}
	patches = textureLod(noise, origin.xz * 0.05, 0.0).r;
	float give = (0.24 + 0.08 * kind.x) * along * along * (1.0 + kind.z) * tall;
	vec3 lean = wind_lean(origin + kind.x, TIME) * give;
	lean.y = -length(lean) * 0.25;
	VERTEX = origin + at + lean;
	NORMAL = vec3(0.0, 1.0, 0.0);
}

void fragment() {
	vec3 blade = mix(root.rgb, tip.rgb, along * (0.45 + 0.75 * patches)) * (0.9 + 0.2 * kind.x);
	blade = mix(blade, mix(tip.rgb * 0.7, grain.rgb, along) * (0.85 + 0.3 * kind.x), kind.z) * tinting(tint);
	ALBEDO = mix(blade, kind.x < 0.6 ? petal.rgb : other_petal.rgb, max(kind.y * step(0.8, along), petals));
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	SPECULAR = 0.0;
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	ALPHA = 1.0; // what counts as see-through gets no ambient occlusion, which would make it look dirty
#endif
}

void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		// The roots are in shadow where the ground is, but the tips still catch the light.
		vec3 shadowed = toon(facing, ATTENUATION, 0.5, 0.2, LIGHT_COLOR);
		DIFFUSE_LIGHT += mix(shadowed, toon(facing, 1.0, 0.5, 0.2, LIGHT_COLOR), along * TIPS_IN_LIGHT);
	} else {
		DIFFUSE_LIGHT += lamp(0.8, ATTENUATION, LIGHT_COLOR);
	}
}
