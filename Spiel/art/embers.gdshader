shader_type spatial;
render_mode unshaded, shadows_disabled;

// One draw for the hot core, the orange mantle and the rising embers.
// All offsets are local to the wick, including in a mirrored hand.
uniform vec4 core : source_color = vec4(1.0, .995, .64, 1.);
uniform vec4 gold : source_color = vec4(1., .82, .19, 1.);
uniform vec4 amber : source_color = vec4(1., .38, .065, 1.);
varying vec3 heat;

void vertex() {
	float id = float(INSTANCE_ID);
	float seed = fract(id * .618034);
	float angle = id * 2.39996;
	bool spark = id >= 46.;
	bool inner = id < 15.;
	float speed = (spark ? 1.26 : 1.76) + .42 * fract(id * .372);
	float age = fract(TIME * speed + fract(id * .3487));
	float life = smoothstep(.0, .13, age) * (1. - smoothstep(.65, 1., age));
	float radius = inner ? .021 : mix(.036, .054, fract(id * .782));
	float width = mix(.030, .047, seed);
	float height = mix(.112, .225, fract(id * .451));
	if (spark) {
		width = mix(.005, .012, seed);
		radius = .047 + .057 * age;
		height = .32 + .05 * seed;
	} else {
		radius *= 1. - .84 * age;
		width *= 1. - .48 * age;
	}
	vec3 center = vec3(cos(angle) * radius, .008 + age * height, sin(angle) * radius);
	center.x += age * age * (.031 * sin(TIME * 6. + age * 3.) + .021);
	center.z += age * .012 * sin(TIME * 3. - angle);
	vec3 block = VERTEX * width * life;
	if (spark) {
		float spin = angle + TIME * 3.;
		block.xy = mat2(vec2(cos(spin),sin(spin)),vec2(-sin(spin),cos(spin))) * block.xy;
	} else {
		block.y *= 1.10;
	}
	VERTEX = center + block;
	float t = age + .13 * seed + .06 * NORMAL.x - .055 * NORMAL.y;
	heat = mix(core.rgb, gold.rgb, smoothstep(.13, .54, t));
	heat = mix(heat, amber.rgb, smoothstep(.42, .94, t));
	if (spark) {
		heat = mix(core.rgb, gold.rgb, age);
	}
}

void fragment() {
	ALBEDO = heat;
}
