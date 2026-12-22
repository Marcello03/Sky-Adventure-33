shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;

uniform vec4 cloth : source_color = vec4(.83,.43,.24,1.0);
varying vec2 weave;

void vertex() {
	weave = UV;
	VERTEX.z += UV.x*UV.x*(.16*sin(TIME*1.9+UV.x*4.0-UV.y*2.7)+.055*sin(TIME*3.5+UV.y*9.0));
}

void fragment() {
	vec3 dye=mix(cloth.rgb*.63,cloth.rgb,clamp(.53+cos(weave.x*5.0)*.18+weave.y*.30,0.,1.));
	float stripe=1.0-smoothstep(.021,.037,abs(weave.x-.125));
	float weave_band=1.0-smoothstep(.006,.015,abs(weave.y-.83));
	vec2 uv=abs(weave-.5)-vec2(.457,.425);
	float boundary=length(max(uv,vec2(0.0)))+min(max(uv.x,uv.y),0.0)-.043;
	ALBEDO=mix(dye,vec3(.97,.81,.50),stripe*.77+weave_band*.11);
	ALPHA=1.0-smoothstep(-.012,.014,boundary);
	ROUGHNESS=.9;
}
