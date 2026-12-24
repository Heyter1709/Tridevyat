shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Росчерк удара: полумесяц пробегает по дуге и тает
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform vec4 color : source_color = vec4(1.0); uniform float t = 0.0; uniform float power = 2.0;
void fragment() {
	float u = UV.x; float v = UV.y; float head = clamp(t * 1.9, 0.0, 1.25); float tail = clamp(t * 1.9 - 0.62, 0.0, 1.25);
	float a = smoothstep(tail, tail + 0.34, u) * smoothstep(head + 0.02, head - 0.03, u); float w = sin(clamp(u, 0.0, 1.0) * 3.14159);
	float n = texture(noise_tex, vec2(u * 1.7 - TIME * 0.6, v * 0.5)).r; float edge = smoothstep(1.0 - 0.8 * w, 1.0, v); float rim = smoothstep(0.86, 0.97, v) * smoothstep(1.0, 0.985, v);
	a *= edge * (0.35 + 0.9 * n) + rim * 1.6; a *= smoothstep(1.0, 0.7, t); ALBEDO = mix(color.rgb, vec3(1.0), rim * 0.65) * power; ALPHA = clamp(a, 0.0, 1.0) * color.a;
}
