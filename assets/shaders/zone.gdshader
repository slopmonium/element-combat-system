shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// The ground marking of a lingering area.

uniform vec4 color : source_color = vec4(1.0);
uniform float pulse = 0.0;
uniform float opacity = 1.0;

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float out_from_centre = length(p);
	float angle = atan(p.y, p.x) / TAU;
	float dashes = step(0.35, fract((angle + TIME * 0.02) * 24.0));
	float rim = smoothstep(0.93, 0.95, out_from_centre) * smoothstep(1.0, 0.98, out_from_centre);
	float inner = smoothstep(0.85, 0.86, out_from_centre) * smoothstep(0.88, 0.87, out_from_centre) * dashes;
	float wave_edge = 1.0 - pulse;
	float wave = smoothstep(wave_edge - 0.25, wave_edge, out_from_centre) * step(out_from_centre, wave_edge) * pulse;
	ALBEDO = color.rgb;
	ALPHA = clamp(rim * 0.9 + inner * 0.7 + wave * 0.55 + 0.1 * step(out_from_centre, 1.0), 0.0, 1.0) * color.a * opacity;
}
