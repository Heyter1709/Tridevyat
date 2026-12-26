shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled, shadows_disabled;
uniform vec3 col_low : source_color = vec3(0.05, 0.12, 0.08); uniform vec3 col_high : source_color = vec3(0.3, 0.55, 0.3); uniform vec3 col_alt : source_color = vec3(0.6, 0.6, 0.2);
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap; uniform float glow = 0.0; uniform float fade_end = 62.0;
global uniform vec4 wind; global uniform vec4 weather; global uniform vec4 player_pos;
varying float vh; varying vec3 vc; varying float fl;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; vh = UV.y; fl = UV.x;
	float d = distance(o, CAMERA_POSITION_WORLD); float s = 1.0 - smoothstep(fade_end * 0.65, fade_end, d); VERTEX *= vec3(s, s, s);
	float n = textureLod(noise_tex, o.xz * 0.012 + wind.xy * TIME * 0.05, 0.0).r;
	vec3 wv = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float b = vh * vh;
	wv.xz += wind.xy * (n - 0.35) * 0.9 * wind.z * b + vec2(sin(TIME * 2.3 + o.x * 3.0), cos(TIME * 1.9 + o.z * 3.0)) * 0.035 * b;
	vec2 pd = wv.xz - player_pos.xz; float pl = length(pd); wv.xz += normalize(pd + 0.001) * (1.0 - smoothstep(0.2, 1.3, pl)) * 0.55 * vh; wv.y -= (1.0 - smoothstep(0.1, 1.1, pl)) * 0.3 * vh;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(wv, 1.0)).xyz;
	float cn = textureLod(noise_tex, o.xz * 0.03, 0.0).a; vc = mix(col_high, col_alt, smoothstep(0.55, 0.85, cn + fract(o.x * 7.3) * 0.25)) * (0.8 + 0.4 * fract(o.z * 5.7));
	NORMAL = normalize(mix(NORMAL, vec3(0.0, 1.0, 0.0), 0.8));
}
void fragment() { vec3 c = mix(col_low, vc, smoothstep(0.0, 0.95, vh)); if (fl > 1.5) c = COLOR.rgb * 0.9; c *= 1.0 - 0.28 * weather.x; c = mix(c, vec3(0.66, 0.75, 0.88), smoothstep(0.35, 1.0, vh) * weather.y * (fl > 1.5 ? 0.35 : 0.72)); ALBEDO = c; ROUGHNESS = 0.9; if (!FRONT_FACING) NORMAL = -NORMAL; BACKLIGHT = c * 0.35; EMISSION = (fl > 1.5 ? COLOR.rgb * (0.12 + glow) : c * glow * vh * vh); }
