shader_type spatial;
uniform vec4 flesh : source_color;
uniform vec4 cotton : source_color;
uniform bool sleeve;
uniform bool deputy;
uniform bool stubble;
uniform sampler2D fabric : repeat_enable;
void fragment(){
 float x=abs(UV.x);
 float y=UV.y;
 float wear=texture(fabric, UV*vec2(.56,.34)+vec2(.241,.087)).r;
 float wrinkles=sin(y*67.+wear*18.+x*7.);
 float cloth_noise=texture(fabric,UV*vec2(1.2,3.2)).r;
 vec3 base=flesh.rgb;
 if(sleeve){
  float tattoo=abs(length(vec2((x-.221)*1.8,y-1.33))-.029);
  if(tattoo<.005 || (abs(x-.221)<.003 && abs(y-1.33)<.044)) base*=vec3(.17,.24,.26);
  if(abs(y-1.27)<.016 || abs(y-1.24)<.004) base*=vec3(.19,.34,.39);
 }else if(y>1.51){
  float grain=texture(fabric,UV*7.).r;
  float socket=length((vec2(x,y)-vec2(.034,1.658))*vec2(1.,1.5));
  base*=.62+.38*smoothstep(.011,.042,socket);
  float mouth=length((vec2(x,y)-vec2(0.,1.584-.004*cos(x*105.)))*vec2(1.,3.4));
  base*=mix(vec3(.66,.33,.28),vec3(1.),smoothstep(.012,.029,mouth));
  float beard=1.-smoothstep(1.57,1.617,y+.021*sin(x*48.));
  if(stubble) base*=mix(vec3(1.),vec3(.33,.4,.42)*grain,beard*.72);
  base*=.75+.30*grain;
 }else if(y<.14){
  base=y<.045?vec3(.055):vec3(.48,.41,.29);
 }else if(y>.52 && y<.94){
  base=deputy?vec3(.067,.043,.023):vec3(.042,.079,.145);
  if(y<.559 || abs(x-.184)<.002 || abs(y-.871)<.002) base*=1.85;
  base*=.88+.13*wrinkles+.26*(cloth_noise-.78);
  if(abs(y-.72+x*.28)<.003 && x>.056) base*=1.6;
  if(y>.897) base=vec3(.068,.034,.019);
 }else if(y>=.94 && y<1.501 && (y<1.404 || x>.077 || deputy)){
  base=cotton.rgb*(.87+.074*wrinkles+.19*(cloth_noise-.78));
  float stain=smoothstep(.81,.93,wear)*smoothstep(.67,.83,cloth_noise);
  base*=mix(vec3(1.),vec3(.80,.71,.54),stain);
  if(abs(x-.15)<.003 || abs(y-.982)<.003) base*=.68;
  if(abs(x-.12)<.002 || abs(y-1.12)<.052 && abs(x-.07)<.044 && wear<.74) base*=.71;
  if(y<.962 || abs(y-1.404)<.005 && x<.086) base*=.78;
 }
 ALBEDO=base*(.82+wear*.32);
 ROUGHNESS=.84;
}
