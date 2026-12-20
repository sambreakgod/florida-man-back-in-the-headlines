shader_type spatial;
render_mode cull_disabled;
#include "res://breeze.gdshaderinc"
void vertex() {
	vec3 base = MODEL_MATRIX[3].xyz;
	float strength = gust(base);
	float t = UV.x;
	float phase = t * 9. - wind.x * 5.3 + base.x * .36 + UV.y * .92;
	float fold = sin(phase) + .24 * sin(2.4 * phase + UV.y * 3.);
	float amplitude = .06 + strength * .099;
	VERTEX.z += amplitude * t * fold;
	VERTEX.y += t * (.04 * sin(phase * .84) - .19 / (1. + 4. * strength));
	VERTEX.x -= .065 * t * t * (1. + abs(fold));
	float slope = fold + t * 9. * (cos(phase) + .576 * cos(2.4 * phase + UV.y * 3.));
	NORMAL = normalize(vec3(-amplitude * slope / 1.32, -.12 * fold, 1.));
}
void fragment() {
	vec3 ivory = vec3(.81, .76, .62);
	vec3 cloth = mix(vec3(.39, .035, .026), ivory, mod(floor(UV.y * 13.), 2.));
	vec2 canton = UV / vec2(.4, 7./13.);
	if (max(canton.x, canton.y) < 1.) {
		vec2 grid = canton * vec2(12., 10.);
		float row = floor(grid.y + .5);
		float column = floor((grid.x + mod(row, 2.)) * .5) * 2. - mod(row, 2.);
		vec2 delta = grid - vec2(column, row);
		float star = .29 + .10 * cos(5. * atan(delta.x, -delta.y + .0001));
		float mask = 1. - smoothstep(star - .08, star + .08, length(delta));
		if (row < 1. || row > 9. || column < 1. || column > 11.) mask = 0.;
		cloth = mix(vec3(.025, .044, .107), ivory, mask);
	}
	ALBEDO = cloth * (.91 + .09 * sin(UV.x * 30. + UV.y * 4.));
	ROUGHNESS = .86;
	BACKLIGHT = ALBEDO * .48;
}
