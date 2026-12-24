shader_type spatial;
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 w = vec2(texture(noise_tex, wp.xz * 0.03 + TIME * 0.006).a, texture(noise_tex, wp.zx * 0.03 - TIME * 0.005).a);
	float v = texture(noise_tex, wp.xz * 0.06 + w * 0.25 + vec2(TIME * 0.008, 0.0)).g; float n = texture(noise_tex, wp.xz * 0.11 - w * 0.2).r;
	float k = smoothstep(0.75, 0.25, v * 0.8 + n * 0.35);
	vec3 hot = mix(vec3(1.0, 0.16, 0.01), vec3(1.0, 0.62, 0.12), smoothstep(0.35, 1.0, k));
	ALBEDO = vec3(0.05, 0.03, 0.03); ROUGHNESS = 0.8; EMISSION = hot * (0.12 + 2.6 * k * k);
}
