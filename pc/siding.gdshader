shader_type spatial;
uniform sampler2D grime : repeat_enable;
uniform vec4 tint : source_color;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 panel=vec2(world.x+world.z,world.y);
 float seams=fract(world.y*5.);
 float drip=texture(grime,panel*vec2(.78,.063)).r;
 float patina=texture(grime,panel*.15).r;
 float dirt=smoothstep(.79,.94,drip)*smoothstep(.76,.89,patina);
 float lip=smoothstep(.035,.105,seams);
 ALBEDO=mix(tint.rgb,vec3(.26,.113,.048),dirt*.62)*(.76+.24*lip)*(.6+.4*smoothstep(.0,1.,world.y));
 ROUGHNESS=.63+.34*dirt;
}
