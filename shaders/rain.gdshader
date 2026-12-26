shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, blend_mix;
// Струя дождя: вдали не тоньше точки экрана, у самых глаз прозрачна.
varying float dist; varying vec4 tint;
void vertex() { dist = distance(MODEL_MATRIX[3].xyz, CAMERA_POSITION_WORLD); VERTEX.x *= max(1.0, dist * 0.16); tint = COLOR; }
void fragment() { float x = 1.0 - abs(UV.x - 0.5) * 2.0; float y = smoothstep(0.0, 0.5, UV.y) * smoothstep(1.0, 0.8, UV.y); ALBEDO = tint.rgb; ALPHA = tint.a * x * y * smoothstep(0.7, 2.6, dist) * smoothstep(26.0, 13.0, dist); }
