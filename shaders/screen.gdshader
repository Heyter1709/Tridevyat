shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Последний слой картинки: резкость, тонировка теней и света, виньетка, рывок, удар.
uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
uniform vec3 shade = vec3(0.02, 0.03, 0.08);
uniform vec3 light = vec3(1.0);
uniform vec3 edge = vec3(0.0);
uniform float vig = 0.42;
uniform float dash = 0.0;
uniform float hurt = 0.0;
uniform float low = 0.0;
uniform float ghost = 0.0;
uniform float sharp = 0.35;
float h1(float x) { return fract(sin(x * 91.17) * 43758.5); }
void fragment() {
	vec2 uv = SCREEN_UV, d = uv - 0.5, px = SCREEN_PIXEL_SIZE;
	float r = length(d * vec2(1.0, 0.8)) * 1.45;
	float amt = hurt * 0.011 + dash * 0.004;
	vec3 c;
	if (dash > 0.01) {
		vec2 s = d * dash * 0.045 * r; c = vec3(0.0);
		for (int i = 0; i < 6; i++) c += texture(screen, uv - s * float(i) / 5.0).rgb;
		c /= 6.0;
	} else c = texture(screen, uv).rgb;
	if (amt > 0.0004) { c.r = mix(c.r, texture(screen, uv - d * amt * 2.0 * r).r, 0.9); c.b = mix(c.b, texture(screen, uv + d * amt * 2.0 * r).b, 0.9); }
	if (sharp > 0.0 && dash < 0.05) {
		vec3 b = texture(screen, uv + vec2(px.x, 0.0)).rgb + texture(screen, uv - vec2(px.x, 0.0)).rgb + texture(screen, uv + vec2(0.0, px.y)).rgb + texture(screen, uv - vec2(0.0, px.y)).rgb;
		c = max(c + clamp((c * 4.0 - b) * sharp * 0.25, -0.05, 0.05), 0.0);
	}
	float l = dot(c, vec3(0.3, 0.59, 0.11));
	c += shade * (1.0 - smoothstep(0.0, 0.45, l));
	c *= mix(vec3(1.0), light, smoothstep(0.25, 0.9, l));
	c = mix(c, c * c * (3.0 - 2.0 * c), 0.18);
	if (dash > 0.01) { // росчерки ветра
		float a = atan(d.y, d.x) * 26.0, k = h1(floor(a)); float ln = smoothstep(0.5, 0.0, abs(fract(a) - 0.5) * 2.0) * step(0.62, k) * smoothstep(0.55 + 0.3 * h1(floor(a) + 3.0), 1.15, r + 0.12 * sin(TIME * 40.0 + k * 9.0));
		c += vec3(0.75, 0.9, 1.0) * ln * dash * 0.35;
	}
	float v = smoothstep(0.55, 1.35, r);
	c = mix(c, edge, v * vig);
	float beat = 0.6 + 0.4 * sin(TIME * 6.0);
	c = mix(c, vec3(0.62, 0.03, 0.02), smoothstep(0.62, 1.3, r) * clamp(hurt * 0.2 + low * beat * 0.25, 0.0, 0.5));
	c = mix(c, vec3(l) * vec3(0.7, 0.85, 1.1), ghost * 0.75);
	COLOR = vec4(c, 1.0);
}
