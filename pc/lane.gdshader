shader_type spatial;
uniform sampler2D base : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D relief : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D grass : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D grit : repeat_enable, filter_linear_mipmap;
uniform float wetness=0.;
uniform int kind=0;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 p=world.xz;
	float broad=texture(grit,p*.027).r;
	float grit_mask=smoothstep(.71,.90,texture(grit,p*.12).r);
	vec2 uv=p/(kind==1?3.6:2.65);
	vec3 detail=texture(base,uv).rgb;
	vec3 large=texture(base,uv.yx*.39).rgb;
	vec3 ground=mix(detail,large,.18+.30*grit_mask)*(.53+.58*broad);
	float pools=grit_mask;
	if(kind==0){
		float crossroad=(UV.y-.5)*6.;
		float rut=abs(abs(crossroad+.12*sin(p.x*.35))-.91);
		float wheel=1.-smoothstep(.055,.28,rut+grit_mask*.05);
		float rim=smoothstep(2.18,2.97,abs(crossroad)+grit_mask*.4);
		ground*=1.-wheel*(.18+.035*sin(p.x*77.));
		ground=mix(ground,texture(grass,p/2.65).rgb,rim);
		pools+=wheel*.42;
	} else if(kind==1) {
		ground*=.62+.24*smoothstep(.2,.55,abs(abs(p.x-27.)-2.1));
	} else {
		ground*=mix(vec3(.67,.77,.59),vec3(1.12,1.06,.89),grit_mask);
	}
	float water=wetness*smoothstep(.52,.93,pools);
	vec2 block=abs(vec2(mod(p.x+7.5,15.)-7.5,p.y-(p.y>7.?14.:(p.y< -6.?-12.:0.))));
	float yard=length(max(block-vec2(5.5,2.5),vec2(0.)));
	float occlusion=mix(.53,1.,smoothstep(.0,1.46,yard));
	ALBEDO=ground*(kind==0?.71:.87)*(1.-.48*water)*(p.x<21.&&p.x> -36.?occlusion:1.);
	NORMAL_MAP=texture(relief,uv).rgb;
	NORMAL_MAP_DEPTH=(1.-water)*.74;
	ROUGHNESS=mix(.92,.11,water);
	METALLIC=.15*water;
}
