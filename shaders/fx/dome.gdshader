shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap; uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest; uniform vec4 color : source_color = vec4(1.0, 0.8, 0.4, 1.0); uniform float fade = 1.0; uniform float hit = 0.0;
void fragment() {
	float d = texture(depth_tex, SCREEN_UV).r; vec4 up = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0); float dep = -up.z / up.w + VERTEX.z; vec3 n = FRONT_FACING ? NORMAL : -NORMAL;
	float fr = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 2.5); vec2 u = UV * vec2(14.0, 7.0); vec2 h = fract(u) - 0.5; float line = smoothstep(0.42, 0.5, max(abs(h.x), abs(h.y))); float nn = texture(noise_tex, UV * vec2(3.0, 2.0) + TIME * 0.05).r;
	float near = smoothstep(2.0, 11.0, -VERTEX.z); float a = fr * 0.42 * (0.25 + 0.75 * near) + line * 0.22 * nn + smoothstep(0.5, 0.0, dep) * 0.8 + hit * 0.4; if (!FRONT_FACING) a = smoothstep(0.35, 0.0, dep) * 0.35 + line * 0.035 * nn + hit * 0.12; ALBEDO = color.rgb * 1.4; ALPHA = clamp(a, 0.0, 1.0) * fade * color.a;
}
