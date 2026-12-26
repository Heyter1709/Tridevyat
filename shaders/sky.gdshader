shader_type sky;
uniform vec3 top : source_color; uniform vec3 mid : source_color; uniform vec3 hor : source_color; uniform vec3 ground : source_color;
uniform vec3 cloud_a : source_color; uniform vec3 cloud_b : source_color; uniform float clouds = 0.5; uniform float stars = 0.0; uniform float aurora = 0.0; uniform vec3 aur_a : source_color = vec3(0.1, 0.9, 0.6); uniform vec3 aur_b : source_color = vec3(0.5, 0.2, 0.9);
uniform vec3 moon_dir = vec3(0.3, 0.4, -0.8); uniform float moon = 0.05; uniform vec3 moon_col : source_color = vec3(1.0); uniform float gloom = 0.0; uniform float flash = 0.0; uniform float bow = 0.0; uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
void sky() {
	vec3 d = EYEDIR; float y = d.y; vec3 c = mix(hor, mid, smoothstep(0.0, 0.28, y)); c = mix(c, top, smoothstep(0.2, 0.8, y)); c = mix(c, ground, smoothstep(0.0, -0.15, y));
	if (y > 0.0) {
		vec2 uv = d.xz / (y + 0.18);
		if (stars > 0.0) { vec3 q = floor(d * 190.0); float r = fract(sin(dot(q, vec3(12.98, 78.23, 45.16))) * 43758.54); vec3 f = fract(d * 190.0) - 0.5; c += step(0.9965, r) * smoothstep(0.45, 0.0, length(f)) * (0.6 + 0.4 * sin(TIME * 2.0 + r * 900.0)) * stars * smoothstep(0.02, 0.3, y) * 1.6; }
		float mdp = dot(d, normalize(moon_dir)); float md = smoothstep(1.0 - moon * 0.022, 1.0 - moon * 0.019, mdp); float cr = texture(noise_tex, d.xy * 5.0).r;
		c += moon_col * (pow(max(mdp, 0.0), 220.0) * 0.55 + pow(max(mdp, 0.0), 18.0) * 0.13);
		if (moon > 0.0) c = mix(c, moon_col * (0.95 + 0.35 * cr), md);
		if (aurora > 0.0) { float acc = 0.0; vec3 ac = vec3(0.0); for (int i = 0; i < 5; i++) { float fi = float(i); vec2 p = d.xz / (y + 0.25 + fi * 0.05); float w = texture(noise_tex, vec2(p.x * 0.09 + TIME * 0.003, p.y * 0.035 + fi * 0.004)).a; float b = smoothstep(0.09, 0.0, abs(w - 0.5)) * (0.55 + 0.45 * texture(noise_tex, vec2(p.x * 0.5, TIME * 0.01)).b); ac += mix(aur_a, aur_b, fi / 4.0) * b; } c += ac * aurora * 0.34 * smoothstep(0.03, 0.35, y); }
		float n = texture(noise_tex, uv * 0.055 + TIME * 0.0012).r * 0.6 + texture(noise_tex, uv * 0.13 - TIME * 0.0016).r * 0.4; float n2 = texture(noise_tex, uv * 0.055 + normalize(moon_dir).xz * 0.02 + TIME * 0.0012).r;
		float cl = smoothstep(1.0 - clouds, 1.25 - clouds, n) * smoothstep(0.0, 0.18, y); vec3 cc = mix(cloud_a, cloud_b, clamp(0.5 + (n - n2) * 2.2 + 0.4 * pow(max(mdp, 0.0), 4.0), 0.0, 1.0)); c = mix(c, cc, cl * 0.85);
	}
	if (gloom > 0.0) { float l = dot(c, vec3(0.3, 0.59, 0.11)); c = mix(c, vec3(0.80, 0.88, 1.0) * l * mix(0.62, 0.42, gloom), gloom * 0.92); }
	if (bow > 0.0 && y > 0.0) { // радуга стоит напротив солнца
		vec3 anti = -normalize(vec3(moon_dir.x, max(moon_dir.y, 0.3), moon_dir.z)); float a = degrees(acos(clamp(dot(d, anti), -1.0, 1.0))); float t = (a - 46.0) / 7.0;
		if (t > 0.0 && t < 1.0) { vec3 rb = clamp(abs(mod((1.0 - t) * 4.7 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0); c += rb * sin(t * PI) * 0.34 * bow * smoothstep(0.0, 0.1, y); }
	}
	c += vec3(0.62, 0.68, 1.0) * flash * (0.25 + 0.5 * smoothstep(0.6, 0.05, y));
	COLOR = c;
}
