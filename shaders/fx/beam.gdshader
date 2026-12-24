shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec4 color : source_color = vec4(1.0); uniform float power = 2.0; uniform float fade = 1.0; uniform sampler2D noise_tex : repeat_enable; uniform float jag = 0.0; uniform float len = 10.0; uniform float seed = 0.0;
void fragment() { float n = texture(noise_tex, vec2(UV.y * len * 0.06 + seed, seed + TIME * 0.7 * step(0.001, jag))).r - 0.5; float x = abs(UV.x - 0.5 - n * jag) * 2.0; float a = pow(clamp(1.0 - x, 0.0, 1.0), 2.0) * 0.5 + smoothstep(0.22, 0.0, x); ALBEDO = mix(color.rgb, vec3(1.0), smoothstep(0.2, 0.0, x) * 0.6) * power; ALPHA = clamp(a, 0.0, 1.0) * fade * color.a * smoothstep(0.0, 0.03, UV.y) * smoothstep(1.0, 0.97, UV.y); }
