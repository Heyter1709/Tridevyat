shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D ga : repeat_enable, filter_linear_mipmap_anisotropic; // камешки, дёрн, трещины, скала
uniform sampler2D gb : repeat_enable, filter_linear_mipmap_anisotropic; // снег, брусчатка, доски, крупный шум
uniform vec3 base_a : source_color; uniform vec3 base_b : source_color;
uniform vec3 path_a : source_color; uniform vec3 path_b : source_color;
uniform vec3 rock_a : source_color; uniform vec3 rock_b : source_color;
uniform vec3 sec_a : source_color; uniform vec3 sec_b : source_color;
uniform int base_ch = 1; uniform int path_ch = 0; uniform int sec_ch = 2;
uniform vec3 crack_glow : source_color = vec3(0.0);
uniform float base_rough = 0.95; uniform float sec_rough = 0.6; uniform float wet = 0.0; uniform float sparkle = 0.0; uniform float caust = 0.0;
uniform float water_y = -100.0;
global uniform vec4 rim_color : source_color; global uniform vec4 weather;
varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = NORMAL; }
float ch(vec4 a, vec4 b, int c) {
	if (c == 0) return a.r; if (c == 1) return a.g; if (c == 2) return a.b; if (c == 3) return a.a;
	if (c == 4) return b.r; if (c == 5) return b.g; if (c == 6) return b.b; return b.a;
}
void fragment() {
	vec2 uv = wp.xz * 0.16;
	vec4 a = texture(ga, uv), b = texture(gb, uv);
	vec4 a2 = texture(ga, wp.xz * 0.041 + 0.37), b2 = texture(gb, wp.xz * 0.017);
	float big = b2.a;
	float hb = mix(ch(a, b, base_ch), ch(a2, b2, base_ch), 0.35);
	float hp = ch(a, b, path_ch); float hs = ch(a, b, sec_ch);
	vec3 w3 = abs(wn);
	float hr = mix(texture(ga, wp.zy * 0.11).a, texture(ga, wp.xy * 0.11).a, step(w3.x, w3.z));
	vec3 col = mix(base_a, base_b, clamp(hb * 0.75 + (big - 0.5) * 0.7 + 0.12, 0.0, 1.0));
	float rough = base_rough; float h = hb;
	float ms = smoothstep(0.35, 0.65, COLOR.g + (hs - 0.5) * 0.5 + (big - 0.5) * 0.35);
	col = mix(col, mix(sec_a, sec_b, hs), ms); h = mix(h, hs, ms); rough = mix(rough, sec_rough, ms);
	float mp = smoothstep(0.38, 0.62, COLOR.r + (hp - 0.5) * 0.45);
	col = mix(col, mix(path_a, path_b, hp), mp); h = mix(h, hp, mp); rough = mix(rough, 0.92, mp);
	float mr = smoothstep(0.80, 0.62, wn.y + (hr - 0.5) * 0.25);
	col = mix(col, mix(rock_a, rock_b, hr), mr); h = mix(h, hr, mr); rough = mix(rough, 0.85, mr);
	float shore = smoothstep(0.55, -0.1, wp.y - water_y) * step(-50.0, water_y);
	col *= mix(1.0, 0.45, shore); rough = mix(rough, 0.25, max(shore, wet * smoothstep(0.55, 0.25, h)));
	float up = clamp(wn.y, 0.0, 1.0); float wk = weather.x * smoothstep(0.45, 0.8, up); float pud = 0.0; vec2 rip = vec2(0.0); float spec = 0.3;
	if (weather.x > 0.01) { // мокрая земля темнеет и блестит, в низинках стоят лужи
		pud = smoothstep(0.52, 0.62, texture(gb, wp.xz * 0.031 + 0.21).a * 0.75 + (1.0 - h) * 0.32 + mp * 0.07) * smoothstep(0.965, 0.992, wn.y) * smoothstep(0.35, 0.95, weather.x) * (1.0 - ms * 0.5);
		col *= mix(1.0, 0.66, wk); rough = mix(rough, 0.42, wk * 0.75); col *= mix(1.0, 0.45, pud); rough = mix(rough, 0.04, pud); spec = mix(0.3, 0.62, pud);
		if (pud > 0.01 && weather.z > 0.01) for (int i = 0; i < 2; i++) { vec2 q = wp.xz * (1.7 + float(i) * 0.9) + float(i) * 7.3; vec2 id = floor(q); float r0 = fract(sin(dot(id, vec2(12.98, 78.23))) * 43758.5); float tt = fract(TIME * 0.9 + r0); vec2 f = fract(q) - 0.5 - (vec2(fract(r0 * 13.0), fract(r0 * 29.0)) - 0.5) * 0.4; float L = length(f); rip += f / max(L, 0.01) * sin((L - tt * 0.5) * 60.0) * smoothstep(0.07, 0.0, abs(L - tt * 0.5)) * (1.0 - tt) * weather.z; }
	}
	if (weather.y > 0.01) { // снег ложится сперва в выемки и на ровное
		float sn = smoothstep(1.0 - weather.y * 1.15, 1.25 - weather.y * 1.15, big * 0.45 + h * 0.25 + 0.3 * smoothstep(0.6, 0.95, up)) * smoothstep(0.5, 0.78, wn.y) * (1.0 - shore) * (1.0 - 0.45 * mp);
		col = mix(col, vec3(0.70, 0.79, 0.92) * (0.85 + 0.3 * b.r), sn); rough = mix(rough, 0.72, sn); h = mix(h, b.r, sn * 0.8);
	}
	vec3 n = normalize(NORMAL);
	vec3 dx = dFdx(VERTEX), dy = dFdy(VERTEX); vec3 r1 = cross(dy, n), r2 = cross(n, dx); float det = dot(dx, r1);
	vec3 g = sign(det) * (dFdx(h) * r1 + dFdy(h) * r2);
	float fadeb = clamp(1.0 - length(VERTEX) / 60.0, 0.0, 1.0);
	NORMAL = normalize(abs(det) * n - 0.13 * fadeb * (1.0 - pud * 0.95) * g); if (pud > 0.01) NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(rip.x, 0.0, rip.y, 0.0)).xyz * 0.22 * pud * fadeb);
	ALBEDO = col * (0.72 + 0.5 * mix(h, 0.5, pud)); ROUGHNESS = rough; SPECULAR = spec;
	float cr = smoothstep(0.22, 0.02, a.b) * ms;
	EMISSION = crack_glow * cr * (0.7 + 0.5 * sin(TIME * 1.3 + wp.x * 0.3 + wp.z * 0.2)) * 2.2;
	if (caust > 0.0) { // солнечная сеть сквозь толщу воды
		vec2 q = wp.xz * 0.09; float c1 = texture(ga, q + vec2(TIME * 0.011, TIME * 0.007)).b, c2 = texture(ga, q * 1.31 + vec2(-TIME * 0.009, TIME * 0.012) + 0.43).b;
		float k = smoothstep(0.42, 0.04, c1) + smoothstep(0.42, 0.04, c2); EMISSION += col * vec3(0.6, 1.0, 0.95) * k * k * caust * clamp(wn.y, 0.0, 1.0) * clamp(1.0 - length(VERTEX) / 90.0, 0.0, 1.0);
	}
	if (sparkle > 0.0) {
		vec3 cell = floor(wp * 9.0); float rnd = fract(sin(dot(cell, vec3(12.9, 78.2, 37.7))) * 43758.5);
		float tw = step(0.985, rnd) * pow(max(0.0, sin(TIME * 1.5 + rnd * 600.0 + dot(VIEW, vec3(9.0, 13.0, 7.0)))), 12.0);
		EMISSION += vec3(0.7, 0.85, 1.0) * tw * sparkle * fadeb;
	}
}
