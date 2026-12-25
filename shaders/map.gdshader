shader_type canvas_item;
// Карта земли: рисуется прямо по высотам, поэтому чёткая при любом увеличении.
uniform sampler2D hmap : filter_linear, repeat_disable;
uniform sampler2D mmap : filter_linear, repeat_disable;
uniform sampler2D things : filter_nearest, repeat_disable; // клетка 3 м: сдвиг, размер, вид
uniform vec2 center = vec2(0.0);
uniform float span = 170.0;    // половина окна в метрах
uniform float rot = 0.0;
uniform float grid = 257.0;    // вершин по стороне
uniform float half_w = 192.0;
uniform float land_r = 156.0;
uniform float cell = 3.0;
uniform float water_y = -100.0;
uniform float lava_y = -100.0;
uniform float disc = 0.0;      // 1: круг у края экрана
uniform float alpha = 1.0;
uniform vec4 c_low : source_color;
uniform vec4 c_high : source_color;
uniform vec4 c_sec : source_color;
uniform vec4 c_path : source_color;
uniform vec4 c_rock : source_color;
uniform vec4 c_tree : source_color;
uniform vec4 c_water : source_color;
uniform float h0 = 0.0;
uniform float h1 = 20.0;

// Сглаживание по шестнадцати точкам за четыре выборки: без ступенек от сетки.
vec4 smooth_tex(sampler2D t, vec2 uv) {
	vec2 p = uv * grid - 0.5; vec2 f = fract(p); p -= f;
	vec2 f2 = f * f; vec2 f3 = f2 * f;
	vec2 w0 = (1.0 - f) * (1.0 - f) * (1.0 - f) / 6.0; vec2 w1 = (4.0 - 6.0 * f2 + 3.0 * f3) / 6.0; vec2 w3 = f3 / 6.0; vec2 w2 = 1.0 - w0 - w1 - w3;
	vec2 g0 = w0 + w1; vec2 g1 = w2 + w3; vec2 a = (p - 0.5 + w1 / g0) / grid; vec2 b = (p + 1.5 + w3 / g1) / grid;
	return (textureLod(t, vec2(a.x, a.y), 0.0) * g0.x + textureLod(t, vec2(b.x, a.y), 0.0) * g1.x) * g0.y + (textureLod(t, vec2(a.x, b.y), 0.0) * g0.x + textureLod(t, vec2(b.x, b.y), 0.0) * g1.x) * g1.y;
}
vec2 uv_of(vec2 w) { return ((w + half_w) / (2.0 * half_w) * (grid - 1.0) + 0.5) / grid; }
float hgt(vec2 w) { return smooth_tex(hmap, uv_of(w)).r; }
float line(float d, float w, float px) { return 1.0 - smoothstep(w - 0.5, w + 0.5, abs(d) / px); }
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y); }

void fragment() {
	vec2 q = (UV - 0.5) * 2.0; float cs = cos(rot); float sn = sin(rot); vec2 v = q * span; vec2 w = center + vec2(v.x * cs - v.y * sn, v.x * sn + v.y * cs);
	float px = max(length(dFdx(w)), 1e-5); float R = length(w);
	float h = hgt(w); const float EP = 1.4; float hx = hgt(w + vec2(EP, 0.0)) - hgt(w - vec2(EP, 0.0)); float hz = hgt(w + vec2(0.0, EP)) - hgt(w - vec2(0.0, EP)); vec2 g = vec2(hx, hz) / (2.0 * EP); float slope = length(g);
	vec4 m = smooth_tex(mmap, uv_of(w)); vec3 ink = vec3(0.075, 0.06, 0.055);
	// цвет земли: ниже темнее, выше светлее, ступенями по восемь метров
	float lv = clamp((h - h0) / max(h1 - h0, 1.0), 0.0, 1.0); vec3 c = mix(c_low.rgb, c_high.rgb, 0.15 + 0.85 * lv);
	c = mix(c, c_sec.rgb, smoothstep(0.38, 0.62, m.g) * 0.85);
	c *= 0.96 + 0.04 * noise(w * 0.35) + 0.04 * noise(w.yx * 0.13 + 7.0);
	// свет с северо-запада
	float sh = dot(normalize(vec3(-g.x, 1.0, -g.y)), normalize(vec3(-0.62, 0.72, -0.62))); c *= mix(0.62, 1.34, smoothstep(0.15, 1.0, sh));
	// обрыв: сюда не взойти
	float cliff = smoothstep(0.86, 1.02, slope); float hatch = line(fract((w.x + w.y) / 3.4) * 3.4 - 1.7, 0.7, px * 1.0); c = mix(c, c_rock.rgb * mix(0.6, 1.25, smoothstep(0.1, 0.9, sh)), cliff * 0.85); c = mix(c, ink, cliff * hatch * 0.38);
	// горизонтали
	float gp = max(slope * px, 1e-4); float d4 = abs(fract(h / 4.0 - 0.5) - 0.5) * 4.0; float d20 = abs(fract(h / 20.0 - 0.5) - 0.5) * 20.0; float ct = max((1.0 - smoothstep(0.2, 1.1, d4 / gp)) * 0.2, (1.0 - smoothstep(0.6, 1.6, d20 / gp)) * 0.34); c = mix(c, ink, ct * (1.0 - cliff) * smoothstep(0.03, 0.1, slope) * smoothstep(1.1, 0.35, px));
	// тропы и поляны: светлая заливка с тёмным краем
	float r = m.r; float rg = max(length(vec2(dFdx(r), dFdy(r))), 1e-5); float road = smoothstep(-0.7, 0.7, (r - 0.42) / rg); c = mix(c, c_path.rgb * mix(0.85, 1.16, sh), road * 0.9); c = mix(c, ink, (1.0 - smoothstep(0.5, 1.5, abs(r - 0.42) / rg)) * 0.55);
	// вода и лава: берег линией, глубина кругами
	float dry = 1.0;
	for (int k = 0; k < 2; k++) {
		float ly = k == 0 ? water_y : lava_y; if (ly < -50.0) continue;
		float dp = ly - h; float wet = smoothstep(-0.7, 0.7, dp / max(gp, 1e-3)); vec3 wc = k == 0 ? mix(c_water.rgb * 1.35, c_water.rgb * 0.62, smoothstep(0.0, 3.2, dp)) : mix(vec3(1.0, 0.62, 0.14), vec3(0.86, 0.22, 0.05), smoothstep(0.0, 1.6, dp));
		wc += (k == 0 ? vec3(0.16, 0.22, 0.24) : vec3(0.2, 0.12, 0.0)) * (1.0 - smoothstep(0.4, 1.4, min(abs(dp - 0.35), abs(dp - 1.0)) / gp)) * 0.8;
		c = mix(c, wc, wet); c = mix(c, ink, (1.0 - smoothstep(0.6, 1.7, abs(dp) / gp)) * 0.75); dry *= 1.0 - wet;
	}
	// деревья и камни
	vec2 ci = floor((w + half_w) / cell); ivec2 ts = textureSize(things, 0);
	for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
		ivec2 cc = ivec2(ci) + ivec2(i, j); if (cc.x < 0 || cc.y < 0 || cc.x >= ts.x || cc.y >= ts.y) continue;
		vec4 t = texelFetch(things, cc, 0); if (t.a < 0.1) continue;
		vec2 o = (vec2(cc) + t.rg) * cell - half_w; float rr = 0.7 + t.b * 2.6; vec2 dd = w - o; vec2 e = vec2(dd.x * cs + dd.y * sn, -dd.x * sn + dd.y * cs); float d; vec3 tc;
		float shd = length(e - vec2(0.45, 0.55) * rr * 0.6) - rr; c = mix(c, ink, (1.0 - smoothstep(-0.5 * rr, 0.25 * rr, shd)) * 0.3);
		if (t.a < 0.4) { d = length(e) - rr; tc = c_tree.rgb * (1.0 - 0.45 * smoothstep(-0.6, 0.9, dot(e, vec2(0.7)) / rr)); }
		else if (t.a < 0.7) { vec2 a = abs(vec2(e.x, e.y * 0.9)); d = max(a.x * 0.866 - e.y * 0.5, e.y) - rr * 0.62; tc = c_tree.rgb * (e.x > 0.0 ? 0.68 : 1.12); }
		else { vec2 a = abs(e); d = max(max(a.x, a.y), (a.x + a.y) * 0.76) - rr * 0.82; tc = c_rock.rgb * (e.x + e.y > 0.0 ? 0.78 : 1.3); }
		float f = 1.0 - smoothstep(-0.6, 0.6, d / px); c = mix(c, tc, f); c = mix(c, ink, (1.0 - smoothstep(0.3, 1.2, abs(d) / px)) * 0.7);
	}
	// край земли
	vec3 paper = mix(vec3(0.13, 0.115, 0.10), vec3(0.2, 0.175, 0.145), noise(UV * 7.0) * 0.6 + noise(UV * 60.0) * 0.4); float out_r = smoothstep(-0.6, 0.6, (R - land_r) / px); vec3 far = mix(c * 0.45, paper, smoothstep(0.0, 9.0, R - land_r)); c = mix(c, disc > 0.5 ? mix(c * 0.4, vec3(0.035, 0.045, 0.07), smoothstep(0.0, 8.0, R - land_r)) : far, out_r);
	c = mix(c, vec3(0.66, 0.5, 0.28), line(R - land_r, 1.3, px) * 0.9);
	float al = alpha;
	if (disc > 0.5) { float dl = length(q); float fw = max(fwidth(dl), 1e-4); al *= 1.0 - smoothstep(1.0 - fw, 1.0 + fw, dl); }
	COLOR = vec4(c, al);
}
