shader_type spatial;
uniform sampler2D waves : repeat_enable;
void fragment() {
 vec2 p=UV*vec2(4.,2.);
 float a=texture(waves,p+vec2(.018,.03)*TIME).r;
 float b=texture(waves,p.yx*1.8-vec2(.035,.025)*TIME).r;
 float crest=clamp((a+b-1.54)*4.,0.,1.);
 ALBEDO=mix(vec3(.038,.112,.089),vec3(.11,.25,.23),crest);
 NORMAL=normalize(NORMAL+vec3((a-.8)*.72,(b-.8)*.83,0.));
 METALLIC=.22;
 ROUGHNESS=.19;
}
