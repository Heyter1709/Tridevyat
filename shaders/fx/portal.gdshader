shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap; uniform vec4 color : source_color = vec4(0.2, 0.9, 0.85, 1.0); uniform vec4 color2 : source_color = vec4(0.25, 0.2, 0.9, 1.0); uniform float open = 1.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float r = length(p); float an = atan(p.y, p.x); float n = texture(noise_tex, vec2(an * 0.31831 + r * 0.9 - TIME * 0.08, r * 0.7 - TIME * 0.16)).r; float n2 = texture(noise_tex, vec2(an * 0.31831 * 2.0 - r * 1.3 + TIME * 0.05, r - TIME * 0.3)).b;
	float a = smoothstep(open, open * 0.72, r + n * 0.18) * (0.25 + 0.9 * n * n2 * 2.0) + smoothstep(0.12, 0.0, abs(r - open * 0.84 + n * 0.1)) * 0.9; ALBEDO = mix(color2.rgb, color.rgb, clamp(n * 1.3, 0.0, 1.0)) * 1.8; ALPHA = clamp(a, 0.0, 1.0) * step(0.01, open);
}
