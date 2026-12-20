shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;

// Project each particle's velocity axis into the camera plane. This keeps
// the hot tip and taper readable as the rocket plume spreads in 3D.
void vertex() {
	vec2 v = MODELVIEW_MATRIX[1].xy;
	float speed = length(v);
	vec2 up = speed > 0.0001 ? v / speed : vec2(0., 1.);
	MODELVIEW_MATRIX[0].xyz = vec3(up.y, -up.x, 0.);
	MODELVIEW_MATRIX[1].xyz = vec3(up * (0.28 + 0.72 * speed), 0.);
}
void fragment() {
	vec2 p = UV - vec2(0.5, 0.2);
	float tip = exp(-dot(p, p) * 66.0);
	float trail = exp(-abs(p.x) * 13.0) * (1.0 - smoothstep(0., 0.79, p.y));
	ALBEDO = mix(COLOR.rgb, vec3(1.0, 0.95, 0.8), tip);
	ALPHA = COLOR.a * clamp(tip + trail * smoothstep(0., 0.2, UV.y), 0., 1.);
}
