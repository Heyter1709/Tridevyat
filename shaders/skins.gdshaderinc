// Узоры скинов. Одна функция на героя, оружие, ступу и спутника: место и нормаль в осях самой модели.
float sk_h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
vec2 sk_h2(vec2 p) { vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy); }
float sk_n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(sk_h1(i), sk_h1(i + vec2(1, 0)), f.x), mix(sk_h1(i + vec2(0, 1)), sk_h1(i + vec2(1, 1)), f.x), f.y); }
float sk_f(vec2 p) { return sk_n(p) * 0.55 + sk_n(p * 2.1 + 7.3) * 0.3 + sk_n(p * 4.3 + 1.7) * 0.15; }
// x: до середины ячейки, y: до края, z: случайное число ячейки
vec3 sk_v(vec2 p) {
	vec2 i = floor(p), f = fract(p); float a = 9.0, b = 9.0, id = 0.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 g = vec2(float(x), float(y)); vec2 r = g + sk_h2(i + g) * 0.86 + 0.07 - f; float d = dot(r, r);
		if (d < a) { b = a; a = d; id = sk_h1(i + g + 3.7); } else if (d < b) b = d;
	}
	return vec3(sqrt(a), sqrt(b) - sqrt(a), id);
}
vec3 sk_ramp(float l, vec3 a, vec3 b, vec3 c) { return l < 0.5 ? mix(a, b, l * 2.0) : mix(b, c, l * 2.0 - 1.0); }

void sk_paint(float kind, vec3 p, vec3 n, float L, float s, vec3 A, vec3 B, vec3 C, float t, float fr, vec2 scr, inout vec3 col, inout float rough, inout float metal, inout vec3 emi) {
	vec3 w = abs(n); vec2 uv = (w.x > w.y && w.x > w.z) ? p.zy : (w.y > w.z ? p.xz : p.xy); vec2 q = uv * s; float sh = 0.42 + 0.95 * L; int k = int(kind + 0.5); vec3 c = A;
	if (k == 1) { c = sk_ramp(clamp(L * 1.15 + (sk_f(q * 2.0) - 0.5) * 0.35, 0.0, 1.0), A, B, C); sh = 0.8 + 0.3 * L; }
	else if (k == 2) { float g = sk_f(vec2(q.x * 0.6, q.y * 9.0)); c = sk_ramp(clamp(L * 0.9 + g * 0.25, 0.0, 1.0), A, B, C); sh = 0.9; metal = 0.92; rough = 0.2 + 0.16 * g; float sp = step(0.988, sk_h1(floor(q * 22.0))); emi += C * sp * pow(0.5 + 0.5 * sin(t * 3.0 + sk_h1(floor(q * 22.0) + 5.0) * 40.0), 12.0) * 1.6; }
	else if (k == 3) { // травный узор: цветы, завитки, ягоды
		vec2 i = floor(q), f = fract(q) - 0.5; vec2 o = (sk_h2(i) - 0.5) * 0.24; float r = length(f - o), a = atan(f.y - o.y, f.x - o.x) + sk_h1(i) * 6.28; float pet = 0.27 + 0.085 * cos(a * (sk_h1(i + 2.0) > 0.5 ? 6.0 : 5.0)); float big = step(0.34, sk_h1(i + 9.0));
		float vine = abs(f.y - 0.17 * sin(q.x * 6.2832) - 0.33 * (step(0.5, sk_h1(vec2(i.y, 4.0))) * 2.0 - 1.0)); float leaf = length(vec2(fract(q.x * 2.0) - 0.5, (f.y - 0.17 * sin(q.x * 6.2832)) * 2.4 + 0.8 * (sk_h1(i) - 0.5)));
		c = A; c = mix(c, B, smoothstep(0.045, 0.02, vine)); c = mix(c, B, smoothstep(0.2, 0.16, leaf) * 0.85); c = mix(c, A, smoothstep(pet + 0.07, pet + 0.04, r) * big); c = mix(c, B, smoothstep(pet + 0.012, pet - 0.012, r) * big); c = mix(c, A, smoothstep(0.02, 0.006, abs(r - pet * 0.62)) * big); c = mix(c, C, smoothstep(0.1, 0.085, r) * big);
		for (int m = 0; m < 3; m++) { vec2 b = (sk_h2(i + float(m) * 7.1) - 0.5) * 0.8; c = mix(c, C, smoothstep(0.06, 0.045, length(f - b)) * (1.0 - big)); }
		rough = min(rough, 0.34); }
	else if (k == 4) { // трещины с жаром внутри
		vec3 v = sk_v(q + 0.12 * vec2(sk_n(q * 2.0), sk_n(q * 2.0 + 9.0))); float e = smoothstep(0.13, 0.015, v.y); float u = 0.55 + 0.45 * sin(t * 1.4 + v.z * 9.0 + p.y * 3.0); c = mix(A, B, v.z * 0.6 + 0.4 * sk_f(q * 3.0)); c = mix(c, C, e); emi += C * e * (0.9 + 1.5 * u) + C * smoothstep(0.34, 0.0, v.y) * 0.16 * u; rough = mix(0.85, 0.4, e); }
	else if (k == 5) { // ночное небо внутри вещи
		vec2 z = scr * 3.2 + p.xy * 0.35; float m = sk_f(z * 1.3 + vec2(t * 0.02, -t * 0.015)), m2 = sk_f(z * 2.1 - vec2(t * 0.03, 3.0)); c = mix(A, B, smoothstep(0.35, 0.75, m)); c = mix(c, C, smoothstep(0.52, 0.85, m2) * 0.7); emi += c * (0.45 + 0.75 * m) + C * fr * 0.7;
		for (int m3 = 0; m3 < 2; m3++) { vec2 g = scr * (22.0 + 16.0 * float(m3)); vec2 gi = floor(g); float st = sk_h1(gi + 31.0 * float(m3)); vec2 of = fract(g) - 0.5 - (sk_h2(gi) - 0.5) * 0.7; emi += vec3(1.0, 0.95, 0.85) * step(0.8, st) * smoothstep(0.12, 0.0, length(of)) * (0.6 + 0.9 * sin(t * 2.0 + st * 90.0)) * 1.8; }
		sh = 0.7 + 0.3 * L; rough = 0.3; }
	else if (k == 6) { float v = q.y + 0.42 * (sk_f(vec2(q.x * 0.8, q.y * 0.5)) - 0.5) * C.r * 6.0; float b = abs(fract(v) - 0.5) * 2.0; float cut = mix(0.0, sk_n(vec2(q.x * 1.6, floor(v) * 7.0)), C.g); c = mix(A, B, smoothstep(0.52 + 0.5 * cut, 0.44 + 0.5 * cut, b)); }
	else if (k == 7) { // чешуя
		vec2 z = q; float row = floor(z.y); z.x += 0.5 * mod(row, 2.0); vec2 f = vec2(fract(z.x) - 0.5, fract(z.y)); float r1 = length(vec2(f.x, f.y - 1.0) * vec2(1.0, 0.82)); float up = step(0.62, r1); float id = sk_h1(vec2(floor(z.x) + up * sign(f.x) * 0.5, row + up)); float ed = up > 0.5 ? 0.0 : smoothstep(0.62, 0.5, r1);
		c = mix(B, A, clamp(ed * 0.8 + 0.35 * id, 0.0, 1.0)); c = mix(c, C, (1.0 - ed) * 0.55 * (1.0 - up)); metal = max(metal, 0.35); rough = 0.3 + 0.2 * id; emi += C * fr * 0.25; }
	else if (k == 8) { // вышивка крестом
		vec2 g = floor(q * 11.0); vec2 f = fract(q * 11.0) - 0.5; vec2 m = abs(mod(g, 22.0) - 11.0); float d = m.x + m.y; float on = max(step(abs(d - 8.0), 0.6), step(d, 3.2) * step(0.5, mod(m.x + m.y * 2.0, 3.0))); on = max(on, step(abs(m.x - m.y), 0.4) * step(d, 6.5) * step(3.5, d)); on = max(on, step(m.y, 0.5) * step(9.5, m.x)); float x = smoothstep(0.3, 0.14, min(abs(f.x - f.y), abs(f.x + f.y))); float alt = step(0.5, sk_h1(floor(q * 0.5) + 4.0));
		c = A * (0.93 + 0.07 * step(0.5, fract((g.x + g.y) * 0.5))); c = mix(c, mix(B, C, step(d, 3.2) * alt), on * x); rough = 0.95; }
	else if (k == 9) { // живое пламя
		vec2 z = vec2(q.x, q.y - t * 0.55); float f = sk_f(z * 1.6 + vec2(0.0, sk_n(z * 2.0) * 0.8)); float h = smoothstep(0.28, 0.72, f + 0.12 * sin(q.x * 5.0 + t)); c = sk_ramp(h, A, B, C); emi += c * (0.35 + 1.5 * h * h) + C * fr * 0.5; rough = 0.5; }
	else if (k == 10) { // лоскуты со швами
		vec2 i = floor(q), f = fract(q); float id = sk_h1(i); c = id < 0.36 ? A : (id < 0.7 ? B : C); float pt = sk_h1(i + 5.0); if (pt > 0.72) c = mix(c, vec3(0.92, 0.88, 0.78), step(length(fract(f * 4.0) - 0.5), 0.2)); else if (pt > 0.45) c *= 0.75 + 0.35 * step(0.5, fract((f.x + f.y) * 4.0));
		vec2 e = min(f, 1.0 - f); float m = min(e.x, e.y); c = mix(c, vec3(0.93, 0.9, 0.82), step(abs(m - 0.07), 0.018) * step(0.4, fract((e.x < e.y ? f.y : f.x) * 9.0))); c *= 0.7 + 0.3 * smoothstep(0.0, 0.03, m); rough = 0.95; }
	else if (k == 11) { // письмена, что загораются по очереди
		vec2 i = floor(q), f = fract(q) - 0.5; float r = sk_h1(i), r2 = sk_h1(i + 8.0), r3 = sk_h1(i + 17.0); float ln = min(max(abs(f.x + 0.12), abs(f.y) - 0.32), 9.0); vec2 u = f - vec2(0.02, 0.18 * (r > 0.5 ? 1.0 : -1.0)); ln = min(ln, max(abs(u.x * 0.75 + u.y * (r2 > 0.5 ? 0.75 : -0.75)), abs(u.x) - 0.15)); if (r3 > 0.4) { u = f - vec2(0.02, -0.02); ln = min(ln, max(abs(u.x * 0.75 - u.y * (r > 0.3 ? 0.75 : -0.75)), abs(u.x) - 0.15)); }
		float on = step(0.3, r2) * smoothstep(0.05, 0.025, ln); float pu = pow(0.5 + 0.5 * sin(t * 1.1 + r * 6.28 + i.y * 0.7), 3.0); c = mix(A, B, sk_f(q * 1.5) * 0.8); c = mix(c, C, on * 0.8); emi += C * on * (0.35 + 2.2 * pu) + C * step(0.3, r2) * smoothstep(0.22, 0.0, ln) * 0.14 * pu; rough = 0.6; }
	else if (k == 12) { float f = sk_f(q * 0.9) * 7.0 + sk_n(q * 0.5) * 2.0; float b = 0.5 + 0.5 * sin(f * 6.2832); c = mix(mix(A, B, b), C, smoothstep(0.86, 1.0, b) * 0.6); rough = 0.16; metal = max(metal, 0.08); }
	else if (k == 13) { // гранёный самоцвет
		vec3 v = sk_v(q); float tw = pow(max(sin(v.z * 40.0 + scr.x * 9.0 + scr.y * 7.0 + t * 0.6), 0.0), 10.0); c = mix(A, B, v.z); c = mix(c, C, smoothstep(0.07, 0.0, v.y) * 0.75 + tw * 0.5); emi += B * (0.1 + 0.3 * v.z) * 0.7 + C * (tw * 0.75 + fr * 0.55); rough = 0.1 + 0.15 * v.z; metal = max(metal, 0.2); }
	else if (k == 14) { // тень из Нави: тело тёмное, светится край
		float m = sk_f(q * 1.4 + vec2(0.0, -t * 0.35)); c = mix(A, B, m * 0.6); emi += C * (fr * 2.6 + smoothstep(0.62, 0.8, m) * 0.85) + B * 0.12; sh = 0.7; rough = 0.8; }
	else if (k == 15) { // сполохи
		float h = q.x * 0.35 + q.y * 0.55 + sk_f(q * 0.7 + t * 0.12) * 1.6 + fr * 0.6 + t * 0.09; float u = fract(h * 0.8) * 3.0; vec3 m1 = u < 1.0 ? mix(A, B, smoothstep(0.0, 1.0, u)) : (u < 2.0 ? mix(B, C, smoothstep(0.0, 1.0, u - 1.0)) : mix(C, A, smoothstep(0.0, 1.0, u - 2.0))); c = m1 * 0.85; emi += m1 * (0.1 + 0.22 * sk_n(q * 1.3 - t * 0.2)) + m1 * fr * 0.5; rough = 0.25; metal = max(metal, 0.3); }
	col = c * sh;
}
