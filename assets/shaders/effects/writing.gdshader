shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Lines of writing that hang in the air. They are written from UV.x 0 on, by a glowing point.

uniform vec4 color : source_color = vec4(1.0);
uniform vec4 deep : source_color = vec4(0.1, 0.05, 0.2, 1.0);
uniform sampler2D script : repeat_enable, filter_linear_mipmap;
uniform float lines = 1.0;
uniform float repeats = 4.0;
uniform float drift = 0.02;
uniform float written = 1.0;
uniform float fading = 0.0;

void fragment() {
	float line = UV.y * lines;
	float row = floor(line);
	vec2 at = vec2(UV.x * repeats + row * 0.37 + TIME * drift * (mod(row, 2.0) * 2.0 - 1.0), fract(line));
	// Seen from behind it would be mirrored, which nobody would notice, but not upside down.
	float shape = texture(script, at).a;
	float around = textureLod(script, at, 3.0).a;
	float head = written * 1.08 - UV.x - row * 0.02; // below 0 it is not written yet
	float point = smoothstep(0.05, 0.0, abs(head - 0.02)) * step(0.0, head);
	ALBEDO = mix(deep.rgb, mix(color.rgb, vec3(1.5), point), smoothstep(0.35, 0.65, shape));
	ALPHA = clamp(smoothstep(0.25, 0.55, shape) + around * 0.55, 0.0, 1.0) * step(0.0, head) * (1.0 - fading) * color.a;
}
