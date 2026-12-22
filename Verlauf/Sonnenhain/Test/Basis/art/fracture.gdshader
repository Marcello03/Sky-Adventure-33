shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform float pulse = 0.0;
uniform float stage = 1.0;
varying vec3 point;
varying vec3 local_normal;

void vertex() {
	point = VERTEX;
	local_normal = NORMAL;
}

float distance_to_segment(vec2 p, vec2 a, vec2 b) {
	vec2 edge = b - a;
	return length(p - a - edge * clamp(dot(p-a,edge)/dot(edge,edge),0.0,1.0));
}

void fragment() {
	vec3 axis = abs(local_normal);
	vec2 xy = point.xy + 0.5;
	if (axis.y > max(axis.x, axis.z)) {
		xy = point.xz + 0.5;
	} else if (axis.x >= axis.z) {
		xy = point.zy + 0.5;
	}
	float d = min(distance_to_segment(xy, vec2(.48,.41), vec2(.55,.57)),
		distance_to_segment(xy, vec2(.55,.57), vec2(.42,.68)));
	if (stage >= 2.0) {
		d = min(d, distance_to_segment(xy, vec2(.48,.41), vec2(.32,.36)));
		d = min(d, distance_to_segment(xy, vec2(.32,.36), vec2(.23,.20)));
		d = min(d, distance_to_segment(xy, vec2(.55,.57), vec2(.74,.62)));
	}
	if (stage >= 3.0) {
		d = min(d, distance_to_segment(xy, vec2(.42,.68), vec2(.36,.92)));
		d = min(d, distance_to_segment(xy, vec2(.74,.62), vec2(.87,.80)));
		d = min(d, distance_to_segment(xy, vec2(.32,.36), vec2(.17,.42)));
		d = min(d, distance_to_segment(xy, vec2(.48,.41), vec2(.62,.17)));
	}
	d /= 1.0 + pulse*.55;
	if (d > .027) {
		discard;
	}
	ALBEDO = mix(vec3(.045,.025,.02), vec3(.49,.39,.31), smoothstep(.008,.024,d));
	ALBEDO += vec3(.9,.52,.15)*pulse*pulse;
	ALPHA = 1.0 - smoothstep(.015,.027,d);
}
