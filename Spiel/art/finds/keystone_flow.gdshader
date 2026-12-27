shader_type spatial;
uniform int layer;
varying vec3 p;
varying vec3 n;
void vertex(){
	p=VERTEX;
	n=NORMAL;
}
void fragment(){
	float x=p.x+.68*p.z;
	float h=p.y+.011*sin(x*19.)+.004*clamp(sin(33.*x+p.y*23.)*3.,-1.,1.);
	h+=.22*p.z;
	float bed=h*16.+.14*sin(h*51.);
	float ledge=fract(bed);
	float stripe=smoothstep(.02,.22,ledge)*(1.-smoothstep(.77,1.,ledge));
	float split=(1.-smoothstep(.0,.063,min(ledge,1.-ledge)))*smoothstep(.0,.68,sin(x*29.+floor(bed)));
	float bevel=1.-max(abs(n.x),max(abs(n.y),abs(n.z)));
	float vein=p.y+.6*p.x+.78*p.z;
	float t=TIME*3.4+.35*sin(TIME*2.);
	float wave=.5+.5*cos(vein*28.-t);
	if(layer<2){
		vec3 slate=layer==1?vec3(.24,.28,.37):vec3(.38,.42,.51);
		slate*=.945+.078*stripe-.074*split+.015*sin(h*84.)+.61*bevel;
		ALBEDO=slate;
		ROUGHNESS=.65;
		EMISSION=slate*vec3(.087,.12,.17);
	}else{
		float spark=pow(.5+.5*sin(vein*63.-2.1*t),12.);
		float surge=pow(wave,6.);
		vec3 base=layer==2?vec3(.29,.82,.03):vec3(.012,.66,.06);
		vec3 tip=layer==2?vec3(.92,1.,.31):vec3(.25,1.,.26);
		float amount=.12+.23*wave+.28*surge+.26*spark+.09*stripe+.8*bevel;
		vec3 light=mix(base,tip,clamp(amount,0.,1.));
		if(layer==4)light+=vec3(.04,.12,.1);
		ALBEDO=light*.52;
		EMISSION=light*(.84+.19*wave);
		ROUGHNESS=.37;
	}
}
