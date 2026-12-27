shader_type spatial;
uniform bool leaves=false;
uniform bool ground=false;
varying float tint;
varying vec3 local;
void vertex(){
	local=VERTEX;
	vec3 pos=MODEL_MATRIX[3].xyz;
	tint=fract(sin(dot(pos,vec3(11.3,17.7,5.4)))*413.4);
	if(leaves && !ground){
		float w=sin(TIME*1.65+dot(pos.xz,vec2(.55,.33)));
		VERTEX.y+=w*.042*(VERTEX.x+.55);
		VERTEX.x+=.022*w;
	}
}
void fragment(){
	vec3 base=COLOR.rgb;
	if(OUTPUT_IS_SRGB){
		base=1.055*pow(base,vec3(1.0/2.4))-.055;
	}
	vec3 p=floor(local*(leaves?vec3(6.,8.,6.):vec3(14.,4.,14.)));
	float patch=fract(sin(dot(p,vec3(16.3,52.1,7.2)))*635.1);
	if(!leaves) base*=.93+.14*patch;
	if(leaves && !ground){
		vec3 q=local*vec3(3.8,5.2,3.8)+tint*4.;
		vec3 f=fract(q);
		vec3 fade=smoothstep(vec3(0.),vec3(.09),min(f,1.-f));
		float facet=fract(sin(dot(floor(q),vec3(17.3,41.7,8.5)))*513.7);
		base*=1.+(facet-.5)*vec3(.29,.16,.21)*fade.x*fade.y*fade.z;
		base+=vec3(.046,.036,.005)*smoothstep(.69,.88,patch);
	}
	if(leaves){
		base*=mix(vec3(.76,.93,1.09),vec3(1.19,1.06,.78),tint);
		base*=mix(vec3(.73,.85,1.),vec3(1.10,1.05,.89),smoothstep(-.39,.36,local.y));
		EMISSION=base*vec3(.22,.21,.105);
	}else{
		base*=mix(.94,1.08,tint);
		EMISSION=base*vec3(.17,.123,.075);
	}
	ALBEDO=base;
	ROUGHNESS=.87;
}
