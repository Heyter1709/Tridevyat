shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
#include "res://shaders/stylized.gdshaderinc"
uniform float detail_scale = 0.55;
uniform vec4 top_tint : source_color = vec4(0.5, 0.6, 0.4, 0.0);
uniform vec4 tint : source_color = vec4(1.0);
uniform float glow_mul = 1.0;
uniform float sway = 0.0;
global uniform vec4 wind; global uniform vec4 weather;
varying vec3 lp;
varying vec3 ln;
varying vec3 wn;
void vertex() {
	lp = VERTEX * length(MODEL_MATRIX[1].xyz) + MODEL_MATRIX[3].xyz * 0.13; ln = NORMAL;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	if (sway > 0.0) {
		vec3 o = MODEL_MATRIX[3].xyz;
		float k = VERTEX.y * VERTEX.y * 0.0016 * sway;
		float t = TIME * 0.9 + o.x * 0.21 + o.z * 0.17;
		VERTEX.x += (sin(t) + 0.4 * sin(t * 2.3)) * k * wind.z;
		VERTEX.z += (cos(t * 0.8)) * k * wind.z;
	}
}
void fragment() {
	vec3 col = pow(COLOR.rgb, vec3(2.2)) * tint.rgb;
	float ao = COLOR.a, emit = UV.y * 10.0, d = floor(UV2.y * 40.0 + 0.5);
	d = mod(d, 10.0);
	float h = triplanar(lp, normalize(ln), d, detail_scale);
	float h2 = triplanar(lp, normalize(ln), max(d, 2.0), detail_scale * 0.23);
	col *= mix(1.0, 0.55 + 0.9 * h, d > 0.5 ? 0.8 : 0.0) * (0.72 + 0.56 * h2);
	vec3 n = normalize(NORMAL);
	if (d > 0.5) n = bump_normal(VERTEX, n, h, 0.035 * bump);
	NORMAL = n;
	float top = smoothstep(0.35, 0.8, wn.y + (h - 0.5) * 0.7) * top_tint.a * (1.0 - step(0.01, emit));
	col = mix(col, top_tint.rgb * (0.7 + 0.6 * h2), top);
	float rg = clamp(mix(UV.x, 0.85, top) + (0.5 - h) * 0.3, 0.05, 1.0); float lit = 1.0 - step(0.01, emit);
	if (weather.x > 0.01) { float wk = weather.x * smoothstep(-0.2, 0.7, wn.y) * lit; col *= mix(1.0, 0.7, wk); rg = mix(rg, 0.28, wk * 0.7); }
	if (weather.y > 0.01) { float sn = smoothstep(0.45, 0.75, wn.y + (h - 0.5) * 0.5) * lit * smoothstep(0.1, 0.8, weather.y); col = mix(col, vec3(0.72, 0.81, 0.93) * (0.8 + 0.4 * h2), sn); rg = mix(rg, 0.75, sn); }
	float fr = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 4.0);
	ALBEDO = col; ROUGHNESS = rg; METALLIC = UV2.x * (1.0 - top); SPECULAR = 0.35;
	AO = ao; AO_LIGHT_AFFECT = 0.3;
	EMISSION = col * emit * 0.32 * glow_mul + rim_color.rgb * fr * 0.10 * ao;
}
