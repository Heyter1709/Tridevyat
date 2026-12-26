shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, blend_mix;
// Круг от капли: расходится и гаснет.
uniform float now = 0.0; varying float age;
void vertex() { age = (now - INSTANCE_CUSTOM.x) / 0.42; if (age > 1.0 || age < 0.0) VERTEX = vec3(0.0); else VERTEX.xz *= 0.35 + 0.9 * sqrt(age); }
void fragment() {
	float r = length(UV - 0.5) * 2.0; float ring = smoothstep(0.62, 0.8, r) * smoothstep(1.0, 0.86, r); float dot_ = smoothstep(0.3, 0.0, r) * smoothstep(0.35, 0.0, age);
	ALBEDO = vec3(0.78, 0.88, 1.0); ALPHA = (ring * 0.4 + dot_ * 0.8) * (1.0 - clamp(age, 0.0, 1.0)) * clamp(1.0 - length(VERTEX) / 16.0, 0.0, 1.0);
}
