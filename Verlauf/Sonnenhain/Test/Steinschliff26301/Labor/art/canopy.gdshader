shader_type spatial;
render_mode diffuse_burley;

uniform vec4 shade : source_color;
uniform vec4 sunlit : source_color;
uniform float sway = 0.055;
varying float lightness;

void vertex() {
	vec3 p = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	float wave = dot(MODEL_MATRIX[3].xz,vec2(.43,.22)) - TIME * 1.54;
	float breeze = sin(wave);
	VERTEX += (vec3(breeze, .24*breeze, .4*breeze) * mat3(MODEL_MATRIX)) * UV.y * sway;
	lightness = UV.x + .14*sin(dot(p,vec3(2.5,.71,1.82))) + .10 * VERTEX.y;
}

void fragment() {
	float hue = clamp(lightness,0.,1.);
	vec3 leaf = mix(shade.rgb,sunlit.rgb,hue);
	ALBEDO = leaf;
	EMISSION = leaf * (.105+.115*hue);
	SPECULAR = .14;
	ROUGHNESS = .87;
}
