shader_type spatial;
render_mode diffuse_burley;
void fragment(){
	float glow=1.0-COLOR.a;
	float rim=pow(1.0-max(0.,dot(NORMAL,VIEW)),3.);
	ALBEDO=COLOR.rgb*(.86+.14*rim);
	ROUGHNESS=.38;
	METALLIC=.18;
	EMISSION=COLOR.rgb*(.12+.25*COLOR.b+.12*rim+glow*(.55+.10*sin(TIME*2.4)));
}
