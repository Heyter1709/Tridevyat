shader_type spatial;
render_mode unshaded, blend_add, cull_front, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
// Кольцо или круг предупреждения, проецируется на землю из глубины; t: ход, mode 0 — волна, 1 — предупреждение, 5 — предупреждение с безопасной серединой, 2 — зона, 3 — полоса-предупреждение
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap; uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec4 color : source_color = vec4(1.0); uniform float t = 0.0; uniform int mode = 0; uniform float power = 1.0; uniform float hole = 0.4;
varying flat mat4 inv_m;
void vertex() { inv_m = inverse(MODEL_MATRIX); }
void fragment() {
	float d = texture(depth_tex, SCREEN_UV).r; vec4 up = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0); vec3 lp = (inv_m * INV_VIEW_MATRIX * vec4(up.xyz / up.w, 1.0)).xyz;
	if (abs(lp.x) > 0.5 || abs(lp.y) > 0.5 || abs(lp.z) > 0.5) discard;
	vec3 vp = up.xyz / up.w; vec3 wn = normalize((INV_VIEW_MATRIX * vec4(cross(dFdx(vp), dFdy(vp)), 0.0)).xyz); float flt = smoothstep(0.2, 0.55, abs(wn.y));
	vec2 p = lp.xz * 2.0; float r = length(p); float an = atan(p.y, p.x); float n = texture(noise_tex, vec2(an * 0.95493, r * 0.6 - TIME * 0.25)).r; float a = 0.0; float vf = smoothstep(0.5, 0.3, abs(lp.y));
	if (mode == 3) { float q = 0.5 - lp.z; a = smoothstep(0.9, 0.98, abs(p.x)) * 0.9 + 0.12 + step(q, t) * 0.26 * (0.6 + 0.8 * n) + smoothstep(0.02, 0.0, abs(q - t)) * 0.7; ALBEDO = color.rgb * power; ALPHA = clamp(a, 0.0, 1.0) * color.a * vf * flt; }
	else {
	if (mode == 0) { float R = 1.0 - pow(1.0 - t, 3.0); float w = mix(0.28, 0.05, t); a = smoothstep(w, 0.0, abs(r - R * 0.92)) * (1.0 - t) * (0.5 + n); a += smoothstep(R, 0.0, r) * (1.0 - t) * 0.22; }
	else if (mode == 4) { a = smoothstep(0.055, 0.0, abs(r - t * 0.96)) * (0.8 + 0.6 * n) + smoothstep(0.22, 0.0, t * 0.96 - r) * step(r, t * 0.96) * 0.45 * n; a *= smoothstep(1.0, 0.9, t); }
	else if (mode == 5) { float q = hole + (0.96 - hole) * t; a = smoothstep(0.02, 0.0, abs(r - 0.96)) + smoothstep(0.02, 0.0, abs(r - hole)) + step(hole, r) * step(r, 0.96) * (0.14 + step(r, q) * 0.28 * (0.7 + 0.6 * n)) + step(hole, r) * smoothstep(0.02, 0.0, abs(r - q)) * 0.8; }
	else if (mode == 1) { a = smoothstep(0.035, 0.0, abs(r - 0.96)) + step(r, 0.96) * 0.14 + step(r, t * 0.96) * 0.28 * (0.7 + 0.6 * n) + smoothstep(0.03, 0.0, abs(r - t * 0.96)) * 0.8; }
	else { a = smoothstep(0.05, 0.0, abs(r - 0.94)) * (0.7 + n) + smoothstep(0.0, 0.95, r) * step(r, 0.94) * 0.25 * n + step(0.93, fract(an * 1.90986 + TIME * 0.12)) * smoothstep(0.12, 0.0, abs(r - 0.82)); a *= smoothstep(0.0, 0.08, t) * smoothstep(1.0, 0.92, t); }
	ALBEDO = color.rgb * power; ALPHA = clamp(a, 0.0, 1.0) * color.a * smoothstep(1.0, 0.985, r) * vf * flt; }
}
