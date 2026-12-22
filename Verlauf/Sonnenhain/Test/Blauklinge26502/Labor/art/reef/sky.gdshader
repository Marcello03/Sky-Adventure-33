shader_type sky;

uniform bool linear_sky = false;
uniform vec3 sun_direction = vec3(0.,1.,0.);

float hash(vec2 p) {
	return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);
}
float field(vec2 p) {
	vec2 i=floor(p), f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1.0,0.0)),f.x),
		mix(hash(i+vec2(0.0,1.0)),hash(i+1.0),f.x),f.y);
}

void sky() {
	vec3 ray=EYEDIR;
	float height=smoothstep(-0.13,0.64,ray.y);
	vec3 paint=mix(vec3(.63,.88,.99),vec3(.11,.38,.79),height);
	float fade=smoothstep(-0.15,0.087,ray.y);
	vec2 p=ray.xz/max(ray.y+0.32,0.12)*3.6 + vec2(0.47,0.39) + vec2(TIME*.002,0.0);
	float fluff=0.56*field(p)+0.27*field(p*2.18)+0.13*field(p*4.33)+0.04*field(p*8.85);
	float cloud=smoothstep(0.565,0.604,fluff)*fade;
	paint=mix(paint,mix(vec3(.72,.82,.96),vec3(1.0,.983,.93),smoothstep(.56,.68,fluff+ray.y*.085)),cloud*0.9);
	float halo=pow(max(dot(ray,sun_direction),0.0),19.0);
	paint+=vec3(.19,.095,.025)*halo;
	COLOR=linear_sky ? pow(paint,vec3(2.2)) : paint;
}
