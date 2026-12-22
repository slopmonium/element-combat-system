shader_type sky;
// The night over Tarry. While the star is awake it drowns most of the others.

uniform vec4 zenith : source_color = vec4(0.055, 0.065, 0.19, 1.0);
uniform vec4 middle : source_color = vec4(0.13, 0.13, 0.33, 1.0);
uniform vec4 low : source_color = vec4(0.30, 0.22, 0.46, 1.0);
uniform vec4 horizon : source_color = vec4(0.44, 0.30, 0.50, 1.0);
uniform vec4 starlight : source_color = vec4(1.0, 0.76, 0.42, 1.0);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 star_way = vec3(0.0, 0.4, -0.9); // from the viewer
uniform float awake = 1.0;

float hash(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

// One layer of stars, by the cell the direction falls into.
float stars(vec3 way, float cells, float rarity) {
	vec3 at = way * cells;
	vec3 cell = floor(at);
	float luck = hash(cell);
	float bright = smoothstep(rarity, 1.0, luck);
	vec3 middle_of = cell + 0.5 + (vec3(hash(cell + 7.1), hash(cell + 3.7), hash(cell + 9.4)) - 0.5) * 0.5;
	float away = distance(at, middle_of);
	return bright * smoothstep(0.17, 0.02, away);
}

void sky() {
	vec3 way = EYEDIR;
	float height = way.y;
	vec3 color = mix(horizon.rgb, low.rgb, smoothstep(-0.02, 0.09, height));
	color = mix(color, middle.rgb, smoothstep(0.05, 0.32, height));
	color = mix(color, zenith.rgb, smoothstep(0.24, 0.8, height));

	float toward = max(dot(way, normalize(star_way)), 0.0);
	vec2 plane = way.xz / max(height + 0.14, 0.14);
	float bands = texture(noise, plane * vec2(0.045, 0.11)).r * 0.6 + texture(noise, plane * vec2(0.12, 0.30)).a * 0.4;
	float veil = smoothstep(0.46, 0.80, bands) * smoothstep(0.03, 0.24, height);
	color = mix(color, mix(vec3(0.22, 0.20, 0.44), starlight.rgb * 0.75, pow(toward, 5.0) * awake), veil * 0.45);

	float drowned = awake * smoothstep(0.35, 0.98, toward);
	float shining = smoothstep(0.02, 0.22, height) * (1.0 - veil * 0.7) * (1.0 - drowned) * mix(1.0, 0.75, awake);
	float many = stars(way, 90.0, 0.90) + stars(way, 48.0, 0.945) * 1.8 + stars(way, 150.0, 0.86) * 0.6 * (1.0 - awake * 0.7);
	// The band of the galaxy, which only a sleeping star lets through.
	float band = exp(-pow(dot(way, normalize(vec3(0.62, 0.34, 0.55))) * 3.4, 2.0)) * (0.5 + 0.8 * texture(noise, plane * 0.21).r);
	color += vec3(0.88, 0.92, 1.0) * many * shining;
	color += vec3(0.20, 0.18, 0.34) * band * (1.0 - awake * 0.9) * smoothstep(0.05, 0.4, height);

	color += starlight.rgb * (pow(toward, 5.0) * 0.22 + pow(toward, 26.0) * 0.30) * awake;
	COLOR = color;
}
