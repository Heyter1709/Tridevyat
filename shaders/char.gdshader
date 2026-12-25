shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
#include "res://shaders/stylized.gdshaderinc"
#include "res://shaders/skins.gdshaderinc"
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform float detail_scale = 1.6;
instance uniform vec4 paint_a : source_color = vec4(0.62, 0.16, 0.13, 1.0);
instance uniform vec4 paint_b : source_color = vec4(0.85, 0.66, 0.3, 1.0);
instance uniform vec4 flash : source_color = vec4(1.0, 1.0, 1.0, 0.0);
instance uniform vec4 status : source_color = vec4(0.0);
instance uniform float dissolve = 0.0;
instance uniform float glow_mul = 1.0;
// скин: x узор (0 нет), y узоров на метр, z металл, w: 0 только ткань и отделка, 1 вся вещь
instance uniform vec4 skin_p = vec4(0.0);
instance uniform vec4 skin_a : source_color = vec4(1.0);
instance uniform vec4 skin_b : source_color = vec4(1.0);
instance uniform vec4 skin_c : source_color = vec4(1.0);
varying vec3 lp;
varying vec3 ln;
void vertex() { lp = VERTEX; ln = NORMAL; }
void fragment() {
	if (!IN_SHADOW_PASS) { // у самых глаз фигура тает сеткой: врага вплотную видно насквозь, а не изнутри
		float nd = -VERTEX.z; if (nd < 1.05 && smoothstep(0.35, 1.05, nd) < fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))) + 0.004) discard;
	}
	vec3 col = pow(COLOR.rgb, vec3(2.2));
	float ao = COLOR.a;
	float emit = UV.y * 10.0;
	float dc = floor(UV2.y * 40.0 + 0.5);
	float slot = floor(dc / 10.0 + 0.01); float d = dc - slot * 10.0;
	vec3 raw = col; if (slot > 1.5) col *= paint_b.rgb * 1.45; else if (slot > 0.5) col *= paint_a.rgb * 1.45;
	vec3 n = normalize(NORMAL);
	if (!FRONT_FACING) n = -n;
	float h = triplanar(lp, normalize(ln), d, detail_scale);
	col *= mix(1.0, 0.6 + 0.8 * h, d > 0.5 ? 0.6 : 0.0);
	if (d > 0.5) n = bump_normal(VERTEX, n, h, 0.0075 * bump);
	NORMAL = n;
	float srough = clamp(UV.x + (0.5 - h) * 0.25, 0.05, 1.0), smetal = UV2.x; vec3 semi = vec3(0.0);
	if (skin_p.x > 0.5 && emit < 0.05 && (skin_p.w > 0.5 || slot > 0.5)) {
		float L = clamp(sqrt(dot(raw, vec3(0.3, 0.55, 0.15))) * (slot > 0.5 ? 1.1 : 1.25), 0.0, 1.0); float f0 = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 3.0); smetal = max(skin_p.z, smetal * 0.5);
		if (slot > 1.5 && skin_p.w < 0.5) { col = skin_c.rgb * (0.35 + 0.8 * L); smetal = 0.7; srough = 0.35; }
		else sk_paint(skin_p.x, lp, normalize(ln), L, skin_p.y, skin_a.rgb, skin_b.rgb, skin_c.rgb, TIME, f0, SCREEN_UV, col, srough, smetal, semi);
	}
	float nz = texture(noise_tex, lp.xy * 0.7 + lp.zz * 0.31).r;
	if (dissolve > 0.0) {
		if (nz < dissolve) discard;
		float e = smoothstep(dissolve + 0.12, dissolve, nz);
		EMISSION += e * mix(vec3(1.0, 0.45, 0.1), status.rgb, status.a) * 6.0;
	}
	float fr = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 3.0);
	float pulse = 0.5 + 0.5 * sin(TIME * 7.0 + lp.y * 9.0);
	col = mix(col, status.rgb * 0.6, status.a * (0.16 + 0.28 * nz));
	ALBEDO = col;
	ROUGHNESS = skin_p.x > 0.5 ? clamp(srough, 0.05, 1.0) : clamp(UV.x + (0.5 - h) * 0.25, 0.05, 1.0);
	METALLIC = smetal;
	SPECULAR = 0.4;
	AO = ao; AO_LIGHT_AFFECT = 0.35;
	EMISSION += semi + col * emit * 0.32 * glow_mul + rim_color.rgb * fr * 0.22 * ao + status.rgb * status.a * (fr * 1.35 + 0.16 * pulse * nz);
	EMISSION = mix(EMISSION, flash.rgb * 1.3, flash.a * (0.35 + 0.65 * fr));
}
