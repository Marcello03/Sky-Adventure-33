shader_type spatial;
render_mode cull_disabled, diffuse_burley;
varying float blade_height;

void vertex() {
	blade_height = clamp(VERTEX.y * 2.7, 0.0, 1.0);
	vec3 offset = MODEL_MATRIX[3].xyz;
	VERTEX.x += sin(TIME * 1.7 + offset.x * 0.29 + offset.z * 0.15) * blade_height * blade_height * 0.055;
}

void fragment() {
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
	ALBEDO = COLOR.rgb * mix(.58,1.08,blade_height);
	ROUGHNESS = 0.9;
}
