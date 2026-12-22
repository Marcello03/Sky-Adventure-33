shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

void fragment() {
	// Flat sill and rounded crown follow the masonry. All motion is inside the rim.
	vec2 p=UV*2.0-1.0;
	float arch=length(vec2(p.x,min(p.y,0.0)*1.18));
	float d=max(max(arch,abs(p.x)),p.y);
	float mask=1.0-smoothstep(.972,.997,d);
	float turn=atan(p.y,p.x+.0001);
	float wave=sin(7.*turn+TIME*1.6+d*8.)*.013+sin(29.*turn-TIME*2.)*.008;
	float rim=1.-smoothstep(.014,.065,abs(d-.885+wave));
	float halo=smoothstep(.49,.95,d);
	float swirl=sin(3.*turn+length(p)*10.-TIME*1.8);
	float ribbon=smoothstep(.65,1.,swirl)*smoothstep(.05,.5,length(p));
	vec3 pool=mix(vec3(.025,.10,.29),vec3(.025,.68,.71),halo+.25*ribbon);
	pool+=vec3(.02,.15,.26)*exp(-6.*dot(p,p));
	ALBEDO=mix(pool,vec3(.68,1.,.89),rim);
	ALPHA=mask*.99;
}
