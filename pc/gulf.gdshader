shader_type sky;
uniform sampler2D clouds : source_color, repeat_enable, filter_linear_mipmap;
uniform float overcast = 0.0;
void sky() {
	float elevation = clamp(EYEDIR.y, 0., 1.);
	vec2 uv=vec2(SKY_COORDS.x*2., .99 - .98*pow(elevation,.83));
	vec3 col=texture(clouds,uv).rgb;
	col=mix(col,vec3(.09,.26,.54),smoothstep(.68,.98,elevation));
	float haze=pow(1.-elevation,6.);
	col=mix(col,vec3(.91,.82,.70),.36*haze);
	col=mix(col,vec3(dot(col,vec3(.23,.61,.16)))*vec3(.59,.70,.77),overcast);
	if (LIGHT0_ENABLED) {
		float d=max(0.,dot(EYEDIR,LIGHT0_DIRECTION));
		col+=LIGHT0_COLOR*(1.-overcast)*(.52*pow(d,14.)+1.5*pow(d,420.)+5.*smoothstep(.9998,.99996,d));
	}
	COLOR=mix(vec3(.14,.14,.1),col,smoothstep(-.18,.01,EYEDIR.y));
}
