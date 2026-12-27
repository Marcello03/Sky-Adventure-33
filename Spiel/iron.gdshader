shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

// UV is centred on the platelet in metres, UV2 is its half size.
varying vec3 plate_normal;
varying float sweep;
varying float seed;
varying vec4 polish;

float noise_cell(vec2 p) {
	vec3 q=fract(p.xyx*vec3(.1031,.1030,.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
void vertex() {
	plate_normal=NORMAL;
	// Model origin is the block centre on every face. Only the viewing axes
	// rotate, so a single glint passes over the entire vein from left to right.
	vec3 pos=(MODELVIEW_MATRIX*vec4(VERTEX,0.)).xyz;
	vec3 cell=floor(MODEL_MATRIX[3].xyz+.5);
	float phase=noise_cell(cell.xz+cell.y*vec2(13.,-7.));
	float time=mod(TIME+phase*4.5,4.5);
	sweep=.7071*(pos.x-pos.y)-(time-.24)*4.55;
	seed=COLOR.r*67.+phase*31.;
}
// Two staggered scales of overlapping inclusions. Each has a dark shoulder
// and a narrow opposing lip, so the facets read as shallow hammered relief.
vec2 hammer(vec2 grid,float aa) {
	grid.x+=noise_cell(vec2(floor(grid.y),seed))*.87;
	vec2 id=floor(grid);
	float a=noise_cell(id);
	float b=noise_cell(id+vec2(23.,11.));
	vec2 p=fract(grid)-.5-.10*(vec2(b,a)-.5);
	vec2 q=abs(p)-vec2(.20+.18*a,.19+.19*b);
	float d=length(max(q,vec2(0.)))+min(max(q.x,q.y),0.)-.059;
	float mask=1.-smoothstep(-aa,aa,d);
	float bevel=1.-smoothstep(.0,.12+aa,abs(d+.073));
	float depth=noise_cell(id+vec2(5.,4.))-.5;
	float edge=bevel*(p.y-.6*p.x);
	return vec2(depth*.43+.16*p.y+edge*sign(depth)*.39,mask);
}

// A short, tapered split starting at the edge with a lit cut on one side.
float split_mark(vec2 uv,vec2 size,float key,float pixel) {
	vec2 p=uv;
	p.y*=key>.5?1.:-1.;
	p.x-=size.x*(fract(key*17.)-.5)*1.36;
	float t=(size.y-p.y)/min(.093,size.y*.88);
	float d=p.x+(key>.5?1.:-1.)*.034*(t-1.84*max(t-.47,0.)+1.65*max(t-.7,0.));
	float width=.0065*(1.-t);
	float dark=1.-smoothstep(width-pixel,width+pixel,abs(d));
	float lip=1.-smoothstep(width-pixel,width+pixel,abs(d-.007));
	return (lip*.53-dark*.82)*(1.-smoothstep(.54,1.,t));
}

void fragment() {
	vec2 size=UV2;
	vec2 uv=UV;
	vec3 n=normalize(plate_normal);
	float front=smoothstep(.05,.96,n.z);
	float pixel=max(.0004,length(fwidth(uv))*.53);
	float detail=1.-smoothstep(.004,.024,pixel);
	float margin=min(size.x-abs(uv.x),size.y-abs(uv.y));
	vec2 grid=uv/(.095+.030*COLOR.g)+seed;
	vec2 a=hammer(grid,.035+pixel*9.);
	vec2 b=hammer(grid*1.29+vec2(.43,.58),.04+pixel*13.);
	float layer=b.y*.84;
	float facet=mix(a.x*a.y,b.x,layer)+a.y*b.y*a.x*.38;
	float variation=1.+facet*detail*smoothstep(.014,.038,margin)+.07*uv.y/size.y;
	vec3 silver=mix(vec3(.38,.368,.439),vec3(.545,.526,.599),COLOR.g);
	vec3 steel=mix(vec3(.36,.41,.52),vec3(1.),front);
	float key=fract(COLOR.r*7.91);
	float crack=0.;
	if(COLOR.b>.5) {
		crack=split_mark(uv,size,key,pixel)*detail*front;
	}
	float facing=clamp(dot(NORMAL,VIEW),0.,1.);
	// Broken lengths of polished chamfer rather than a continuous outline.
	float ridge=1.-smoothstep(.017,.132+pixel*3.,abs(n.z-.876));
	float along=abs(n.x)>abs(n.y)?uv.y:uv.x;
	float streak=smoothstep(.13,.91,sin(20.*along+seed+sign(uv.y)*2.0+step(abs(n.y),abs(n.x))*3.2));
	float highlight=ridge*streak*(.45+.55*facing)*detail*(1.+crack);
	float sheen=.22*front*(1.-smoothstep(.006,.036,margin));
	ALBEDO=silver*steel*variation*(1.+sheen+crack);
	METALLIC=.46;
	ROUGHNESS=clamp(.405-.42*facet*detail+.05*(1.-front)-.08*highlight,.26,.60);
	SPECULAR=.49;
	float band=1.-smoothstep(.015,.17,abs(sweep));
	float haze=1.-smoothstep(.04,.32,abs(sweep));
	// Share the painted relief with the per-light pass. No light-independent
	// emission: even the moving glint must disappear in total darkness.
	float flash=(.68*band+.14*haze)*(.24+.76*front)*variation;
	polish=vec4(highlight,flash,variation,front);
	ALBEDO*=1.+.43*highlight+.38*flash;
}

void light() {
	float lit=max(dot(NORMAL,LIGHT),0.);
	vec3 incident=LIGHT_COLOR*(ATTENUATION/PI);
	DIFFUSE_LIGHT+=incident*lit*.91;
	// Broad reflection under a smaller, polished highlight. The hammered
	// cells have individual roughness, so they catch the light in sequence.
	vec3 h=LIGHT+VIEW;
	float nh=clamp(dot(NORMAL,h)*inversesqrt(max(dot(h,h),.0001)),0.,1.);
	float narrow=pow(nh,mix(240.,46.,ROUGHNESS));
	float broad=pow(nh,18.);
	float grazing=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	float lobe=(.095*broad+.80*narrow)*polish.z*mix(.23,1.,polish.w);
	float lip=polish.x*(.52+.48*broad)+.047*grazing;
	vec3 reflection=incident*lit*(lobe+lip);
	// Roll off the hottest part of nearby flames without clipping the reds.
	float peak=max(reflection.r,max(reflection.g,reflection.b));
	vec3 reflected=reflection/(1.+1.28*peak);
	float strength=dot(incident,vec3(.299,.587,.114));
	vec3 glint=mix(incident,vec3(strength),.74)*lit;
	SPECULAR_LIGHT+=SPECULAR_AMOUNT*(reflected+polish.y*glint*2.75/(1.+glint*1.95));
}
