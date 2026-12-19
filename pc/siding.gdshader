shader_type spatial;
uniform sampler2D grime : repeat_enable;
uniform sampler2D oxide : source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D relief : hint_normal,repeat_enable,filter_linear_mipmap;
uniform vec4 tint : source_color;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 panel=vec2(world.x+world.z,-world.y);
	vec2 uv=panel/vec2(3.45,2.8);
	vec3 chipped=texture(oxide,uv).rgb;
	float seam=fract(world.y*6.);
	float lip=smoothstep(.0,.08,seam);
	float streak=smoothstep(.72,.90,texture(grime,panel*vec2(.53,.08)).r);
	float rust=clamp((chipped.r-chipped.b)*3.,0.,1.);
	float ao=.66+.34*smoothstep(.0,.9,world.y);
	vec3 paint=tint.rgb*(.81+.21*streak)*(.83+.17*lip)*(.88+.12*seam);
	ALBEDO=mix(paint*chipped*1.56,chipped*.75,rust)*ao;
	NORMAL_MAP=texture(relief,uv).rgb;
	NORMAL_MAP_DEPTH=.37;
	ROUGHNESS=.52+.39*rust;
	METALLIC=.14;
}
