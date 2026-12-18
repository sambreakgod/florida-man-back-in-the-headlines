shader_type spatial;
uniform float wetness=0.;
uniform sampler2D grit : repeat_enable,filter_linear_mipmap;
void fragment(){
 vec2 p=UV-vec2(.5);
 vec2 metres=p*vec2(71.,6.);
 float sand=(texture(grit,metres*.085).r-.64)*2.8;
 float fine=(texture(grit,metres*1.4).r-.64)*2.8;
 float pebbles=(texture(grit,metres*3.4).r-.64)*2.8;
 float rim=abs(metres.y)+sand*.8;
 float rut=abs(abs(metres.y+.14*sin(metres.x*.35))-.92);
 float groove=1.-smoothstep(.08,.29,rut+fine*.14);
 vec3 earth=mix(vec3(.145,.087,.045),vec3(.49,.325,.171),smoothstep(.15,.8,sand));
 earth*=.63+fine*.57+pebbles*.20;
 earth*=1.-groove*(.18+.04*sin(metres.x*90.));
 ALBEDO=mix(earth,vec3(.106,.114,.044),smoothstep(2.84,3.56,rim));
 float puddle=wetness*smoothstep(.43,.81,sand+groove*.24);
 ALBEDO*=1.-puddle*.39;
 METALLIC=.23*puddle;
 ROUGHNESS=.94-.84*puddle;
}
