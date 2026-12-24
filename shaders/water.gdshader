shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, specular_schlick_ggx;
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec3 shallow : source_color = vec3(0.12, 0.42, 0.42); uniform vec3 deep : source_color = vec3(0.02, 0.09, 0.12); uniform vec3 foam : source_color = vec3(0.45, 0.9, 0.8);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float d = texture(depth_tex, SCREEN_UV).r; vec4 up = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0); float dep = -up.z / up.w + VERTEX.z;
	float n1 = texture(noise_tex, wp.xz * 0.045 + vec2(TIME * 0.012, TIME * 0.008)).r; float n2 = texture(noise_tex, wp.xz * 0.07 - vec2(TIME * 0.015, -TIME * 0.006)).r;
	vec2 g = vec2(texture(noise_tex, wp.xz * 0.05 + vec2(TIME * 0.014, 0.0)).a - 0.5, texture(noise_tex, wp.zx * 0.05 + vec2(0.0, TIME * 0.012)).a - 0.5);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(g.x * 0.22, 0.0, g.y * 0.22, 0.0)).xyz);
	float t = clamp(dep * 0.9, 0.0, 1.0); vec3 c = mix(shallow, deep, t);
	float f = smoothstep(0.35, 0.0, dep - 0.12 * n1) + smoothstep(0.80, 0.86, n1 * n2 * 1.45) * 0.35;
	ALBEDO = mix(c, foam, clamp(f, 0.0, 1.0) * 0.6); ROUGHNESS = 0.08; METALLIC = 0.0; SPECULAR = 0.6; ALPHA = clamp(0.45 + dep * 0.9 + f * 0.4, 0.0, 0.96); EMISSION = foam * f * 0.12;
}
