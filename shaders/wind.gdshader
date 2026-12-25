shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Столб ветра: струи бегут вверх, края прозрачные.
uniform sampler2D tex : repeat_enable, filter_linear_mipmap;
uniform vec4 col : source_color = vec4(0.6, 0.95, 1.0, 1.0);
uniform float tall = 12.0;
void fragment() {
	float n = texture(tex, vec2(UV.x * 9.0 + sin(UV.y * 5.0) * 0.06, UV.y * tall * 0.05 + TIME * 0.55)).r;
	float m = texture(tex, vec2(UV.x * 5.0 - TIME * 0.05, UV.y * tall * 0.03 + TIME * 0.9)).r;
	float a = smoothstep(0.5, 0.78, n * 0.6 + m * 0.5) * smoothstep(0.0, 0.18, UV.y) * smoothstep(1.0, 0.75, UV.y);
	ALBEDO = col.rgb; ALPHA = a * 0.24 + 0.035 * smoothstep(1.0, 0.7, UV.y);
}
