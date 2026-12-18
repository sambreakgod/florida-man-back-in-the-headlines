shader_type spatial;
uniform vec4 flesh : source_color;
uniform vec4 cotton : source_color;
uniform bool sleeve;
uniform bool deputy;
uniform sampler2D fabric : repeat_enable;
void fragment(){
 float x=abs(UV.x);
 float y=UV.y;
 float wear=texture(fabric, UV*vec2(2.3,1.55)).r;
 vec3 base=flesh.rgb;
 if(sleeve){
  if(abs(y-1.27)<.016 || abs(y-1.24)<.004) base*=vec3(.19,.34,.39);
 }else if(y<.14){
  base=y<.045?vec3(.055):vec3(.48,.41,.29);
 }else if(y>.52 && y<.94){
  base=deputy?vec3(.067,.043,.023):vec3(.042,.079,.145);
  if(y<.559 || abs(x-.184)<.002 || abs(y-.871)<.002) base*=1.85;
  if(y>.897) base=vec3(.068,.034,.019);
 }else if(y>=.94 && y<1.501 && (y<1.404 || x>.077 || deputy)){
  base=cotton.rgb*mix(.73,1.07,smoothstep(.34,.56,wear));
  if(y<.962 || abs(y-1.404)<.005 && x<.086) base*=.78;
 }
 ALBEDO=base*(.82+wear*.32);
 ROUGHNESS=.84;
}
