shader_type spatial;
varying vec3 code;
void vertex(){
	code=COLOR.rgb;
}

// Nearest segment gives both the channel outline and distance travelled.
// Distances in metres keep the width stable across the different plates.
void route(inout vec2 path, vec2 p, vec2 a, vec2 b, float start){
	vec2 v=b-a;
	float t=clamp(dot(p-a,v)/dot(v,v),0.,1.);
	vec2 delta=abs(p-a-t*v);
	float dist=max(delta.x,delta.y);
	if(dist<path.x)path=vec2(dist,start+t*length(v));
}
float cell(vec2 v){
	vec3 q=fract(v.xyx*vec3(.1031,.103,.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
void fragment(){
	float phase=code.y*6.283;
	float depth=code.z*.25;
	vec2 p=UV;
	// Broad irregular strata, broken mineral seams and short offset facets.
	float u=p.x+phase+depth*.32;
	float h=p.y+.011*sin(u*14.)+.003*clamp(sin(u*37.)*2.,-1.,1.);
	h+=.008*smoothstep(.0,.024,abs(p.x+.054* sin(phase)))+phase;
	h+=.006*clamp(sin(u*22.+h*33.)*3.,-1.,1.);
	float bed=h*(16.+4.*code.y)+.14*sin(h*43.);
	float ledge=fract(bed);
	float stripe=smoothstep(.06,.13,ledge)*(1.-smoothstep(.71,.99,ledge));
	float fault=(1.-smoothstep(.0,.054,min(ledge,1.-ledge)))*smoothstep(.02,.72,sin(u*23.+floor(bed)));
	vec2 tile=vec2(u*13.+floor(bed)*3.7,bed);
	float facet=(cell(floor(tile))-.5)*smoothstep(.01,.12,fract(tile.x))*(1.-smoothstep(.83,1.,fract(tile.x)))*stripe;
	float layers=.12*stripe+.16*facet-.21*fault+.038*sin(h*88.);
	vec3 slate=mix(vec3(.34,.375,.47),vec3(.49,.50,.575),code.y);
	float rim=1.-smoothstep(.001,.014,min(UV2.x-abs(p.x),UV2.y-abs(p.y)));
	slate*= (.97+.39*layers+rim*(.13+.075*sin(u*48.)))*(1.-.32*smoothstep(.01,.102,depth));
	ALBEDO=slate;
	ROUGHNESS=.68;
	EMISSION=slate*vec3(.083,.116,.17);
	int motif=int(round(code.x*3.));
	if(motif>0){
		if(code.y>.52)p.x=-p.x;
		float x=-.052+.009*sin(phase*3.);
		float y=motif==1?.056:-.034;
		vec2 path=vec2(abs(p.x-x),p.y-y+sign(p.y)*depth);
		if(motif==1){
			route(path,p,vec2(x,y),vec2(.061,y),0.);
			route(path,p,vec2(.061,y),vec2(.061,-.053),.061-x);
			route(path,p,vec2(.061,-.053),vec2(.001,-.053),.17-x);
			route(path,p,vec2(.001,-.053),vec2(.001,.002),.23-x);
		}else if(motif==2){
			route(path,p,vec2(x,y),vec2(.019,y),0.);
			route(path,p,vec2(.019,y),vec2(.019,.033),.019-x);
			route(path,p,vec2(.019,.033),vec2(.3,.033),.086-x+depth);
		}else{
			route(path,p,vec2(x,y),vec2(x+.082,y),0.);
			route(path,p,vec2(x+.082,y),vec2(x+.082,y+.082),.082);
			route(path,p,vec2(x+.082,y+.082),vec2(x,y+.082),.164);
		}
		float d=path.x-.016;
		float aa=max(.00065,fwidth(d)*.54);
		float mask=1.-smoothstep(-aa,aa,d);
		float t=TIME*(.85+code.y*.39)+phase;
		float s=path.y*22.-t*3.6+.37*sin(t*2.);
		float wave=.5+.5*cos(s);
		float surge=pow(wave,7.);
		float spark=pow(.5+.5*cos(2.24*s+phase),13.)*(1.-smoothstep(.002,.009,path.x));
		float edge=smoothstep(.009,.015,path.x);
		float flow=.28+.19*sin(s+path.x*240.)+.31*surge+.18*sin(t*1.9)+.31*spark;
		vec3 light=mix(vec3(.038,.63,.047),vec3(.68,1.,.095),clamp(flow,0.,1.));
		light=mix(light,vec3(.87,1.,.37),edge*.84);
		light+=vec3(.28,.22,.31)*spark;
		float halo=exp(-max(d,0.)*82.)*(.15+.21*surge);
		ALBEDO=mix(ALBEDO,light*.58,mask);
		EMISSION+=light*(mask*(.65+.27*wave)+halo);
	}
}
