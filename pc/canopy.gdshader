shader_type spatial;
uniform sampler2D grain : repeat_enable;
varying vec3 world;
void vertex(){
 vec3 seed=MODEL_MATRIX[3].xyz;
 float offset=fract(sin(dot(VERTEX+seed,vec3(15.77,21.37,65.13)))*1253.3);
 VERTEX*=.8+offset*.45;
 VERTEX.x+=sin(TIME*1.3+seed.x)*.018;
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec2 p=world.xy+world.z*vec2(.42,.28);
 float leaves=texture(grain,p*.18).r;
 float sprigs=texture(grain,p*.64).r;
 if(leaves+sprigs<1.45) discard;
 ALBEDO=mix(vec3(.032,.053,.021),vec3(.18,.218,.092),clamp((leaves+sprigs-1.5)*3.,0.,1.));
 ROUGHNESS=.94;
}
