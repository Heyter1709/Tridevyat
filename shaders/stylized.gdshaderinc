// Общая часть: цвет, шероховатость, металл и свечение хранятся в вершинах, детали кладутся трипланарно.
uniform sampler2D detail_tex : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float bump = 1.0;
global uniform vec4 rim_color : source_color;

float detail_channel(vec4 t, float d) {
	if (d < 0.5) return 0.5;
	if (d < 1.5) return t.r;
	if (d < 2.5) return t.g;
	if (d < 3.5) return t.b;
	if (d < 4.5) return mix(0.5, t.g, 0.55);
	return t.a;
}
float triplanar(vec3 p, vec3 n, float d, float s) {
	vec3 w = pow(abs(n), vec3(4.0)); w /= (w.x + w.y + w.z);
	float h = 0.0;
	if (w.x > 0.02) h += w.x * detail_channel(texture(detail_tex, p.zy * s), d);
	if (w.y > 0.02) h += w.y * detail_channel(texture(detail_tex, p.xz * s), d);
	if (w.z > 0.02) h += w.z * detail_channel(texture(detail_tex, p.xy * s), d);
	return h;
}
vec3 bump_normal(vec3 pos, vec3 n, float h, float k) {
	vec3 dx = dFdx(pos), dy = dFdy(pos);
	vec3 r1 = cross(dy, n), r2 = cross(n, dx);
	float det = dot(dx, r1);
	vec3 g = sign(det) * (dFdx(h) * r1 + dFdy(h) * r2);
	return normalize(abs(det) * n - k * g);
}
