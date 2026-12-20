shader_type spatial;
render_mode cull_disabled;
#include "res://breeze.gdshaderinc"
uniform sampler2D leaves : source_color, filter_linear_mipmap;
uniform bool palm;
void vertex() {
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	float tip = palm ? UV.x * UV.x : (1. - UV.y);
	float wave = sin(wind.x * 4. - world.x * 1.5 + world.z);
	float bend = tip * gust(world) * (.76 + wave * .24);
	// Transform world wind into each randomly rotated plant's local frame.
	vec3 drift = vec3(1., 0., .32) * mat3(MODEL_MATRIX);
	VERTEX += normalize(drift) * bend * (palm ? .43 : .22);
	if (palm) VERTEX.y += bend * (.24 * wave - .08);
}
void fragment() {
	vec4 texel = texture(leaves, UV);
	if (texel.a < .39) discard;
	ALBEDO = texel.rgb;
	ROUGHNESS = .95;
	BACKLIGHT = vec3(.31, .34, .19);
}
