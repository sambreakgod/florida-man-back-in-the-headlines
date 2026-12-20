shader_type spatial;
render_mode cull_disabled;
#include "res://breeze.gdshaderinc"
varying vec4 shade;
void vertex(){
 vec3 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 float tip=clamp(VERTEX.y+.5,0.,1.);
 VERTEX.x+=tip*(.39+gust(world))*sin(world.x*1.9+world.z+wind.x*2.);
 shade=COLOR*(.52+.48*tip);
}
void fragment(){ALBEDO=shade.rgb;ROUGHNESS=.96;}
