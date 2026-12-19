shader_type spatial;
uniform sampler2D waves : repeat_enable,filter_linear_mipmap;
varying vec2 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
	vec2 p=world*vec2(.13,.38);
	vec2 slope=vec2(texture(waves,p+vec2(.018,.03)*TIME).r,
		texture(waves,p.yx*1.6-vec2(.028,.014)*TIME).r)-.82;
	float glancing=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	NORMAL=normalize(NORMAL+TANGENT*slope.x*.46+BINORMAL*slope.y*.76);
	ALBEDO=mix(vec3(.039,.091,.068),vec3(.16,.25,.31),glancing);
	METALLIC=.21;
	ROUGHNESS=.135;
}
