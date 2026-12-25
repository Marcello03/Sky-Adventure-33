shader_type canvas_item;
render_mode unshaded;

// A bevelled brass mount masks the edges of the live 3D bust.
// Pixel distances in the half-scale preview, independent of window size.
uniform float zoom : hint_range(0., 1.) = 0.;

void fragment() {
	if (zoom > 0.0) {
		vec2 half_size = 0.25 / TEXTURE_PIXEL_SIZE;
		vec2 offset = abs(UV * 2.0 - 1.0) * half_size;
		vec2 edge = half_size - vec2(5.0, 13.0) - offset;
		float d = min(min(edge.x, edge.y), (edge.x + edge.y - 60.0) * 0.7071);
		vec3 bronze = vec3(.36,.19,.12);
		vec3 gold = mix(vec3(1.,.95,.65),vec3(.86,.49,.15),UV.y);
		vec3 band = mix(bronze, gold, smoothstep(1.0,2.0,d));
		band = mix(band, vec3(.07,.29,.31),smoothstep(5.0,6.0,d));
		band = mix(band, vec3(1.,.84,.43),smoothstep(8.0,9.0,d));
		vec3 sky = mix(vec3(.18,.67,.75),vec3(.035,.18,.27),UV.y);
		sky += vec3(.17,.23,.15)*smoothstep(0.,170.,d);
		// Keep the original sky visible through the tinted glass.
		vec4 glass = vec4(sky, .68 + .19*UV.y);
		vec4 inside = mix(glass,vec4(COLOR.rgb,1.),COLOR.a);
		vec4 framed = mix(vec4(band,smoothstep(-.5,.5,d)),inside,smoothstep(10.,11.,d));
		COLOR = mix(COLOR,framed,zoom);
	}
}
