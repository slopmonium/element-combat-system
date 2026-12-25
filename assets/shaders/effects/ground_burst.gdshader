shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Dust and stones that a blow shakes out of the ground. VERTEX is a piece's place in a circle of radius 1,
// COLOR.r what it is (0 a plume, 0.5 a cloud, 1 a stone) and COLOR.gba its luck.

uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec4 lit : source_color = vec4(0.97, 0.84, 0.70, 1.0);
uniform vec4 shade : source_color = vec4(0.60, 0.44, 0.42, 1.0);
uniform vec4 stone : source_color = vec4(0.36, 0.27, 0.29, 1.0);
uniform float reach = 5.0; // metres
uniform float seconds = 1.5; // how long all of it takes
uniform float bulk = 1.0; // how large each piece is
uniform float progress = 0.0;

const float RUN = 0.16; // seconds from the middle to the edge

varying vec3 luck;
varying float kind;
varying float life; // from 0 to 1
varying float ground; // height over the floor
varying float near; // 0 close to the lens, where dust would hide everything

void vertex() {
	kind = COLOR.r;
	luck = COLOR.gba;
	float out_there = length(VERTEX.xz);
	vec3 outward = vec3(VERTEX.x, 0.0, VERTEX.z) / max(out_there, 0.001);
	float age = progress * seconds - out_there * RUN - luck.x * 0.05;
	float lasting = mix(0.85, 1.25, luck.y);
	if (kind > 0.75) {
		lasting = 0.55 + luck.y * 0.35;
	}
	life = clamp(age / lasting, 0.0, 1.0);
	float shot = 1.0 - pow(1.0 - life, 5.0); // fast at first
	vec3 place = MODEL_MATRIX[3].xyz + VERTEX * reach;
	vec2 corner = vec2(UV.x - 0.5, 1.0 - UV.y);
	vec2 size;
	if (kind < 0.25) { // stands on the ground and leans outward
		size = vec2(mix(1.1, 1.9, luck.z) * (0.45 + 0.55 * shot), mix(1.7, 3.4, luck.x) * shot * (1.0 - 0.25 * life));
		place += outward * (corner.y * 0.55 + life * 0.3);
		place.y -= 0.12;
	} else if (kind < 0.75) { // rolls outward and swells
		size = vec2(mix(1.7, 2.9, luck.z) * (0.35 + 0.65 * shot));
		place += outward * shot * 0.7;
		place.y += 0.25 + life * 0.55 - size.y * 0.5;
	} else { // is thrown and falls
		size = vec2(mix(0.07, 0.20, luck.z)) * (1.0 - smoothstep(0.85, 1.0, life));
		float flying = life * lasting;
		place += outward * flying * mix(0.6, 2.4, luck.z);
		place.y += flying * (lasting * 5.5) - 5.5 * flying * flying;
		float turn = flying * mix(-14.0, 14.0, luck.x);
		vec2 middle = corner - vec2(0.0, 0.5);
		corner = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * middle;
	}
	if (life <= 0.0 || life >= 1.0) {
		size = vec2(0.0);
	}
	size *= bulk;
	vec3 aside = INV_VIEW_MATRIX[0].xyz;
	vec3 up = kind < 0.25 ? vec3(0.0, 1.0, 0.0) : INV_VIEW_MATRIX[1].xyz; // plumes stay upright
	vec3 world = place + aside * corner.x * size.x + up * corner.y * size.y;
	ground = world.y - MODEL_MATRIX[3].y;
	vec4 seen = VIEW_MATRIX * vec4(world, 1.0);
	near = smoothstep(1.5, 4.0, -seen.z);
	POSITION = PROJECTION_MATRIX * seen;
}

void fragment() {
	if (kind > 0.75) {
		vec2 p = abs(UV * 2.0 - 1.0);
		if (p.x + p.y * 0.8 > 0.95) {
			discard;
		}
		ALBEDO = mix(stone.rgb, shade.rgb, step(UV.x + UV.y, 0.9) * 0.8);
		ALPHA = 1.0;
	} else {
		float wisps = texture(noise, UV * vec2(0.42, 0.34) + luck.xy * 7.0 + vec2(0.0, life * 0.12)).r;
		float tufts = texture(noise, UV * 1.15 + luck.yz * 5.0).r; // finer, so that no edge is ever smooth
		vec2 p = UV * 2.0 - 1.0;
		float edge = length(p);
		if (kind < 0.25) { // narrow at its foot, round at its head
			float width = mix(0.95, 0.5, smoothstep(0.35, 1.0, UV.y));
			edge = max(abs(p.x) / width, length(vec2(p.x / width, min(p.y + 0.35, 0.0) / 0.65)));
		}
		float body = smoothstep(1.0, 0.35, edge * 1.1 + (wisps - 0.42) * 1.1 + (tufts - 0.42) * 1.2) * smoothstep(1.0, 0.7, edge);
		float worn = life * life; // it frays instead of only turning clear
		ALBEDO = mix(shade.rgb, lit.rgb, smoothstep(0.38, 0.60, wisps + (0.5 - UV.y) * 0.45));
		ALPHA = smoothstep(worn, worn + 0.22, body) * 0.8 * (1.0 - worn) * near;
		ALPHA *= smoothstep(0.0, kind < 0.25 ? 0.55 : 0.25, ground);
	}
}
