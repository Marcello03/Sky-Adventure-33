shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform bool falling = false;
uniform sampler2D shore : filter_nearest, repeat_disable;
uniform vec2 center;
varying vec3 at_world;

float bank(vec2 cell) {
	return texture(shore,(cell+5.5)/11.0).r;
}

void vertex() {
	at_world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	if (!falling) {
		VERTEX.y+=.035*sin(at_world.x*2.2+TIME*1.3)+.021*cos(at_world.z*3.2-TIME*1.8);
	}
}

void fragment() {
	vec2 q=at_world.xz;
	if (falling) {
		q=vec2(at_world.x*2.9,at_world.y*.55-TIME*2.2);
	}
	float swell=sin(q.x*2.8+q.y*4.8+TIME*1.1+sin(q.y*5.4))*0.55+
		cos(q.y*4.2-q.x*2.1-TIME*2.2)*.45;
	float foam=smoothstep(.69,.94,swell)*.73;
	float line=smoothstep(.46,.58,swell)*.11;
	vec3 deep=mix(vec3(.027,.38,.63),vec3(.093,.70,.71),.48+swell*.33);
	if (!falling) {
		vec2 p=q-center;
		vec2 cell=floor(p+.5);
		vec2 f=p-cell;
		vec2 delta=.5-abs(f);
		vec2 dir=sign(f);
		float d=min(mix(1.,delta.x,bank(cell+vec2(dir.x,0.))),
					mix(1.,delta.y,bank(cell+vec2(0.,dir.y))));
		d=min(d,mix(1.,length(delta),bank(cell+dir)));
		float ripple=sin(24.*d+TIME*2.+swell*2.);
		float edge=1.-smoothstep(.0,.49,d);
		float shallow=smoothstep(.85,3.45,length(p)+swell*.15);
		deep=mix(vec3(.04,.38,.57),vec3(.13,.78,.73),shallow);
		deep+=vec3(.11,.16,.12)*edge;
		float crest=1.-smoothstep(.045,.10,d+swell*.035);
		foam=max(crest*.94,foam*.45+edge*smoothstep(.76,.96,ripple)*.36);
		EMISSION=vec3(.16,.50,.42)*foam;
	}
	ALBEDO=mix(deep,vec3(.67,.98,1.0),foam+line);
	ROUGHNESS=.42;
	SPECULAR=.12;
}
