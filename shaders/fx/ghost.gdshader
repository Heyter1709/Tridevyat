shader_type spatial;
render_mode blend_mix, cull_back, depth_draw_opaque, shadows_disabled, unshaded;
// Дух: светится по краям, внутри полупрозрачен, снизу истаивает
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap; uniform vec4 color : source_color = vec4(0.5, 1.0, 0.8, 1.0); uniform float fade = 1.0; uniform float body = 0.35; uniform float glow = 1.6;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.7); float n = texture(noise_tex, wp.xy * 0.35 + vec2(0.0, -TIME * 0.35)).r * 0.6 + texture(noise_tex, wp.zy * 0.6 + vec2(TIME * 0.1, -TIME * 0.5)).b * 0.5;
	vec3 tint = mix(color.rgb, COLOR.rgb * color.rgb * 1.5 + color.rgb * 0.15, 0.55);
	ALBEDO = tint * (body + n * 0.5) + color.rgb * f * glow; ALPHA = clamp((body + f * 0.9 + n * 0.25) * fade, 0.0, 1.0);
}
