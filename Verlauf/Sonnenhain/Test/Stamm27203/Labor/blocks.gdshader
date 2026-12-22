shader_type spatial;
render_mode cull_back, diffuse_burley;

uniform bool keep_stone = false;
uniform int kind;
uniform int climate = -1;
uniform sampler2D pigment : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D engraving : filter_linear, repeat_disable;
varying vec3 local_point;
varying vec3 local_normal;
varying vec3 world_point;

float hash(vec2 p) {
	return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);
}
float tone(vec2 p) {
	vec2 cell=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(hash(cell),hash(cell+vec2(1,0)),f.x),
		mix(hash(cell+vec2(0,1)),hash(cell+vec2(1,1)),f.x),f.y);
}
vec3 paint(int id, vec2 p) {
	vec2 tile=vec2(float(id % 4),float(id / 4));
	vec2 a=(tile*144.0+vec2(8.5)+fract(p)*127.0)/576.0;
	return texture(pigment,a).rgb;
}
vec3 projection(int id, vec3 position, vec3 weight) {
	return paint(id, position.zy)*weight.x + paint(id, position.xz)*weight.y + paint(id, position.xy)*weight.z;
}
float curl(vec2 uv) {
	return texture(engraving,uv).r;
}
void vertex() {
	local_point=VERTEX;
	local_normal=NORMAL;
	world_point=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}
void fragment() {
	vec3 n=abs(normalize(local_normal));
	vec3 weights=pow(n,vec3(5.0));
	weights/=max(dot(weights,vec3(1.0)),.001);
	vec3 at=world_point*.58;
	vec3 color=projection(kind,at,weights);
	vec2 plane=world_point.xz;
	if (n.x>n.y && n.x>n.z) {
		plane=world_point.zy;
	} else if (n.z>n.y) {
		plane=world_point.xy;
	}
	if (kind==0 || kind==1) {
		vec2 patch_uv=floor(world_point.xz*6.0)/6.0;
		float lands=tone(patch_uv*.42);
		float brush=tone(patch_uv*2.1);
		vec3 turf=mix(vec3(.31,.61,.19),vec3(.77,.85,.24),lands);
		turf=mix(turf,paint(1,world_point.xz*.45),.22);
		turf*=.91+.16*brush+.05*step(.69,brush);
		vec3 soil=mix(projection(0,at,weights),vec3(.69,.333,.185),.55);
		soil*=.86+.22*tone(floor(plane*5.0)*.51);
		// Staggered chips, with a light cut above a darker clay pocket.
		if (abs(world_point.x)<35. && abs(world_point.z)<30. && n.y<.65) {
			vec2 clay_uv=plane*vec2(2.6,3.6);
			clay_uv.x+=floor(clay_uv.y)*.37;
			float seed=hash(floor(clay_uv));
			vec2 q=fract(clay_uv)-.5;
			q.y+=q.x*(seed-.48)*1.25;
			vec2 chip=abs(q)-vec2(.10+.17*seed,.085);
			float d=max(max(chip.x,chip.y),(chip.x+chip.y+.05)*.71);
			float weight=step(.54,seed)*(1.-smoothstep(-.012,.02,d));
			soil*=1.+weight*mix(-.26,.24,smoothstep(-.04,.04,q.y));
		}
		// Quantized tufts are continuous around a block corner.
		vec2 tufts=floor(world_point.xz*6.0+.5);
		float lip=.21-.28*hash(tufts)-.08*hash(floor(tufts*.5));
		float edge=local_point.y-lip;
		if (kind==1) { soil*=.72+.28*smoothstep(.0,.14,-edge); }
		turf*=.74+.26*smoothstep(.04,.44,edge);
		color=kind==1 ? mix(soil,turf,smoothstep(-.012,.012,edge)) : soil;
		if (UV.y<-.4) {
			float fresh=smoothstep(.0,.49,local_point.y);
			color=mix(vec3(.22,.43,.105),vec3(.70,.81,.195),fresh)*(-UV.y);
			color*=.84+.2*lands;
			color*=.96+.08*brush;
		} else if (UV.y>.5 && local_normal.y<.6) {
			float cut=tone(floor(plane*vec2(6.,9.))*.73);
			vec3 clay=mix(soil,vec3(.71,.365,.207),.16)*(.89+cut*.22);
			float grain=hash(floor(plane*vec2(8.,13.)));
			clay*=.97+.07*grain;
			color=mix(clay*(1.-.32*smoothstep(-.08,.23,local_point.y)),turf,smoothstep(.32,.425,local_point.y));
		}
		if (UV.x>.5 && local_normal.y>0.) {
			vec4 distances=.5+vec4(local_point.x,-local_point.x,local_point.z,-local_point.z);
			vec4 walls=mod(floor((UV.x+.01)/vec4(1.,2.,4.,8.)),2.);
			vec4 shade=walls*(1.-smoothstep(vec4(0.),vec4(.43),distances));
			float contact=max(max(shade.x,shade.y),max(shade.z,shade.w));
			if(UV.x>15.5)contact=max(contact,1.-smoothstep(.16,.7,length(local_point.xz)));
			color*=mix(vec3(1.),vec3(.44,.52,.6),contact*local_normal.y);
		}
	}
	// The original Sonnenriff causeway stays a mineable masonry surface.
	if (kind==6 && n.y>.9 && abs(world_point.y-.5)<.02 &&
			abs(world_point.x)<1.5 && abs(world_point.z)<10.5) {
		vec2 uv=world_point.xz;
		float fleck=tone(floor(uv*5.0)*.55);
		float border=smoothstep(.94,1.47,abs(uv.x)+.36*(tone(uv*1.9)-.5));
		vec3 ochre=mix(vec3(.63,.33,.19),vec3(.89,.62,.34),fleck);
		color=mix(mix(ochre,color,.18),vec3(.58,.66,.21),border);
	}
	if ((kind==2 || kind==6 || kind>=10) && n.y<.78) {
		vec2 row=plane*vec2(.98,2.05);
		float shift=mod(floor(row.y),2.0)*.5;
		row.x+=shift;
		vec2 grid=floor(row);
		vec2 tile_uv=fract(row);
		vec2 q=abs(tile_uv-.5)-vec2(.437,.392);
		float edge=length(max(q,vec2(0.0)))+min(max(q.x,q.y),0.0)-.048;
		if (kind==6 || kind>=10) {
			float face=1.0-smoothstep(-.016,.021,edge);
			float rim=smoothstep(-.105,-.015,edge)*face;
			color=color*(.85+hash(grid)*.24);
			color=mix(color*.72,color,face);
			color+=color*(.15+.12*(1.0-tile_uv.y))*rim;
		}
		if (hash(grid+vec2(17.0,2.0))>.78) {
			vec2 point=(tile_uv-.5)*vec2(2.25,1.40)+.5;
			float incised=curl(point);
			float inset_light=max(curl(point+vec2(.025,.028))-incised,0.0);
			color=color*(1.0-.20*incised)+color*.25*inset_light;
		}
	}
	// Wet limestone below the grass shelf. Keep the waterline readable in shade.
	if (kind==2 && world_point.y < -.48 && world_point.y > -1.52 &&
			length(world_point.xz-vec2(-6.,1.))<4.95) {
		float grain=tone(floor(plane*7.)*.34);
		float wet=smoothstep(-.9,-.6,world_point.y+.08*(grain-.5));
		vec3 limestone=mix(vec3(.27,.52,.52),vec3(.84,.75,.52),wet);
		color=limestone*(.82+.24*grain);
	}
	if (kind==4 && n.y>.82) {
		float rings=.5+.5*sin(length(local_point.xz)*46.0+tone(local_point.xz*7.0)*.65);
		color=mix(color,paint(7,at.xz),.42)*(.79+.25*smoothstep(.21,.58,rings));
	}
	if (kind==7) {
		// Three aligned courses. Keep grain parallel to the planed edges.
		float course=(plane.y+.5)*3.;
		float row=floor(course);
		float v=fract(course);
		float seed=hash(vec2(row,3.));
		vec2 fibre=vec2(plane.x*1.8+seed*15.,v*8.);
		float streak=tone(fibre+vec2(0.,tone(fibre*.32)*1.5));
		color=mix(vec3(.50,.22,.074),vec3(.94,.56,.21),.32+.34*seed+.23*streak);
		color*=1.-.20*smoothstep(.61,.69,streak);
		float aa=clamp(fwidth(course),.008,.14);
		color*=.51+.49*smoothstep(.012,.04+aa,min(v,1.-v));
		color+=vec3(.14,.083,.03)*(1.-smoothstep(.008,.028+aa,abs(v-.064)));
	}
	if (kind==3 && climate<0) color=mix(vec3(.29,.55,.68),vec3(.48,.77,.88),tone(plane*2.2))*(.93+.07*tone(plane*vec2(4.,28.)));
	if (kind==8) {
		color=mix(vec3(.055,.07,.08),vec3(.19,.26,.14),tone(plane*3.));
		EMISSION=color*.04;
	}
	if (climate>0) {
		float brush=.79+.18*tone(floor(plane*6.)*.6)+.15*tone(plane*.41);
		if (climate==1 && (kind==0 || kind==2)) {
			float seam=fract(world_point.y*.96+tone(plane*.52)*.16);
			color=(kind==0?vec3(1.,.74,.39):vec3(.79,.405,.205))*brush*(.84+.16*smoothstep(.0,.18,seam));
		}
		if (climate==2 && (kind==0 || kind==2 || kind==1)) {
			color=(kind==2?vec3(.36,.66,.87):vec3(.84,.945,1.))*brush;
		}
		if (climate==2 && kind==10) color=mix(color,vec3(.43,.79,1.)*brush,.65);
		if (climate==3) color*=vec3(.63,1.,.88);
	}
	if (keep_stone && abs(world_point.x)<10.6 && world_point.z < -5.49 && world_point.y > -.51) {
		vec3 stone = mix(vec3(.19,.37,.48),vec3(.32,.57,.59),max(local_normal.y,0.));
		color=mix(color,stone*(.94+.12*hash(floor(world_point.xy+.5))),.78);
	}
	ALBEDO=color;
	ROUGHNESS=.86;
	SPECULAR=.23;
}
