shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled, unshaded;
// Вихорь, пламя, врата, столпы: бегущий шум по развёртке цилиндра
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap; uniform vec4 color : source_color = vec4(1.0); uniform vec4 color2 : source_color = vec4(1.0); uniform float glow = 1.0; uniform float speed = 1.0; uniform float twist = 1.0; uniform float cut = 0.42; uniform float fade = 1.0; uniform vec2 tile = vec2(2.0, 1.0); uniform float wob = 0.0;
varying float vy;
void vertex() { vy = UV.y; float a = TIME * 2.2 * speed; VERTEX.x += sin(a + VERTEX.y * 0.9) * wob * (1.0 - UV.y); VERTEX.z += cos(a * 0.8 + VERTEX.y * 1.1) * wob * (1.0 - UV.y); }
uniform float near_fade = 0.0;
void fragment() {
	vec2 uv = vec2(UV.x * tile.x + UV.y * twist, UV.y * tile.y); float n = texture(noise_tex, uv + vec2(TIME * 0.35 * speed, TIME * 0.22 * speed)).b; float n2 = texture(noise_tex, uv * 1.7 + vec2(TIME * 0.6 * speed, -TIME * 0.1 * speed)).r;
	float k = n * 0.65 + n2 * 0.45; float ed = smoothstep(0.0, 0.18, UV.y) * smoothstep(1.0, 0.78, UV.y); float a = smoothstep(cut, cut + 0.1, k * (0.6 + 0.5 * ed)) * ed;
	vec3 c = mix(color2.rgb, color.rgb, smoothstep(cut, cut + 0.35, k)); ALBEDO = c * glow; ALPHA = a * fade * color.a;
 if (near_fade > 0.0) ALPHA *= 0.06 + 0.94 * smoothstep(near_fade * 0.25, near_fade, -VERTEX.z); }
