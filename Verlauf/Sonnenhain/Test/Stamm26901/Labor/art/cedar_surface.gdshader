shader_type spatial;
render_mode diffuse_burley;

uniform vec4 tint : source_color = vec4(0.3, 0.55, 0.24, 1.0);
uniform bool foliage = true;
uniform sampler2D varnish : source_color, filter_linear_mipmap, repeat_disable;
varying vec3 world;
varying vec3 normal_local;

vec3 color_tile(vec2 p, vec2 page) {
	return texture(varnish,(page*144.0+vec2(8.5)+fract(p)*127.0)/576.0).rgb;
}
void vertex() {
	world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	normal_local=NORMAL;
}
void fragment() {
	vec3 albedo=tint.rgb;
	if (foliage) {
		vec3 paint=color_tile(world.xz*.62+world.y*.17,vec2(1.0,1.0));
		if (tint.r > tint.g) {
			paint=tint.rgb * (.77 + paint.g*.46);
		}
		float upper=smoothstep(-.48,.88,normal_local.y);
		albedo=mix(paint,tint.rgb,.43)*mix(.78,1.10,upper);
		ROUGHNESS=.79;
	} else {
		// Cylinder UV follows each branch instead of radiating from the voxel centre.
		vec2 uv=UV*vec2(1.0,.72)+vec2(.022*sin(UV.y*8.),.0);
		vec3 bark=color_tile(uv,vec2(0.,1.));
		float grain=smoothstep(.14,.25,abs(fract(uv.x*9.0+.22*sin(uv.y*5.0))-.5));
		albedo=mix(tint.rgb,bark,.38)*mix(.966,1.015,grain);
		ROUGHNESS=.83;
	}
	ALBEDO=albedo;
	SPECULAR=.25;
}
