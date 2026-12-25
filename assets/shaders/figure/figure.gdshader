shader_type spatial;
render_mode specular_disabled;
// Cel-shaded characters. The vertex colour's alpha is the kind of surface, as FigurePaint
// writes it: 0 glow, 1 tinted cloth, 2 metal, 3 hair, 4 skin, 5 cloth. What is above that, up to
// 0.08, says how much the surface shines in its own colour, like the tips of burning hair.

#include "res://assets/shaders/figure/paint.gdshaderinc"

// What is left on skin in the shade. A place with a coloured light has its own.
global uniform vec4 skin_shade;
const vec3 INK = vec3(0.022, 0.010, 0.020);

uniform vec4 tint : source_color = vec4(1.0);
uniform sampler2D faces : filter_linear_mipmap, repeat_disable;
uniform float gaze = 0.0;
uniform float closed = 0.0;
uniform float dimmed = 0.0; // how far what glows by itself has gone out
uniform vec4 eyes : source_color = vec4(0.4, 0.3, 0.2, 1.0);
uniform vec4 flash : source_color = vec4(0.0);
// Whether the sun reaches the figure at all. Only skin asks, see light().
uniform float sunlit = 1.0;
// How strongly what burns in its own colour shines.
uniform float heat = 1.0;
// How strongly all that has the emblem's colour shines of itself, from 0 to 1.
uniform float shine = 0.0;

varying flat float kind;
varying vec3 paint;
varying float burning;

void vertex() {
	kind = floor(COLOR.a * 5.0 + 0.5);
	burning = clamp((COLOR.a - kind * 0.2) / 0.08, 0.0, 1.0);
	burning *= step(0.05, burning);
	paint = painted(COLOR.rgb) * (kind < 1.5 ? mix(chosen(tint.rgb), vec3(1.0), burning) : vec3(1.0));
}

vec3 with_face(vec3 skin, vec2 at) {
	float blush = smoothstep(0.17, 0.0, distance(vec2(abs(at.x - 0.5), at.y * 1.3), vec2(0.27, 0.82)));
	skin = mix(skin, skin * vec3(1.0, 0.62, 0.58), blush * 0.25);
	vec3 face = texture(faces, vec2((clamp(at.x, 0.01, 0.99) + gaze) / 5.0, (at.y + closed) * 0.5)).rgb;
	vec3 iris = chosen(eyes.rgb) * mix(0.45, 1.7, smoothstep(0.40, 0.60, at.y));
	// The eyelid shades the white below it.
	vec3 white = vec3(0.97, 0.95, 0.96) * mix(vec3(0.62, 0.60, 0.74), vec3(1.0), smoothstep(0.44, 0.52, at.y));
	return skin * (1.0 - min(face.r + face.g + face.b, 1.0)) + iris * face.r + white * face.g + INK * face.b;
}

void fragment() {
	vec3 color = paint;
	float light_up = NORMAL.y;
	if (kind > 3.5 && kind < 4.5) {
		if (UV.x > 0.0 && UV.x < 1.0 && UV.y > 0.0 && UV.y < 1.0) {
			color = with_face(color, UV);
		}
	} else if (kind > 2.5 && kind < 3.5) {
		// The halo of light on glossy hair.
		float band = abs(light_up - 0.50 + NORMAL.x * NORMAL.x * 0.35) + 0.05 * abs(sin(NORMAL.x * 14.0));
		color += (color * 1.1 + 0.05) * smoothstep(0.11, 0.07, band) * smoothstep(0.25, 0.45, NORMAL.z);
	} else if (kind > 1.5 && kind < 2.5) {
		// Polished metal reflects a bright sky, a dark horizon and the warm floor.
		float bounce = NORMAL.y * 0.8 + NORMAL.x * 0.35;
		color *= 0.50 + 0.62 * smoothstep(0.02, 0.16, bounce) + 0.25 * smoothstep(-0.25, -0.7, bounce);
		color += vec3(0.55, 0.52, 0.46) * smoothstep(0.62, 0.70, bounce) * smoothstep(0.94, 0.86, bounce);
	}
	color *= kind < 0.5 ? 1.0 - 0.9 * dimmed : 1.0;
	ALBEDO = deepened(color);
	SPECULAR = 0.0;
	// A flash lights the figure up without hiding its drawing.
	float glow = (kind < 0.5 ? 1.5 * (1.0 - dimmed) : 0.0) + (kind < 1.5 ? shine * 1.8 : 0.0);
	EMISSION = deepened(color * mix(glow, heat, burning) + (color * 0.8 + 0.25) * chosen(flash.rgb) * flash.a);
}

vec3 level(vec3 way, vec3 above) {
	return normalize(way - above * dot(way, above) * 0.85);
}

void light() {
	float facing = dot(NORMAL, LIGHT) * 0.5 + 0.5;
	if (LIGHT_IS_DIRECTIONAL) {
		bool is_skin = kind > 3.5 && kind < 4.5;
		float reached = smoothstep(0.15, 0.65, ATTENUATION);
		if (is_skin) {
			// Skin is lit in one clean shape: from the side rather than from above, and without
			// the shadows of hair and shoulders.
			vec3 above = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
			facing = dot(level(NORMAL, above), level(LIGHT, above)) * 0.5 + 0.5;
			reached = sunlit;
		}
		float lit = smoothstep(0.46, 0.54, facing) * reached;
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix((is_skin ? skin_shade.rgb : SHADE) * mix(shade_fill, 1.0, 0.5), vec3(1.0), lit) * 1.08;
		// A rim of sunlight along the edge.
		float rim = smoothstep(0.60, 0.72, 1.0 - max(dot(NORMAL, VIEW), 0.0)) * smoothstep(0.40, 0.75, facing);
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * rim * (is_skin ? 0.45 : 0.85);
	} else {
		DIFFUSE_LIGHT += lamp(facing, ATTENUATION, LIGHT_COLOR);
	}
}
