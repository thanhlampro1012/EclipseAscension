shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;

// Cosmic eclipse halo & converging starlight threads during Q ticks 1-17 (centre & floor warning stay clear).
uniform float age;
varying vec2 point;

void vertex() {
	point = vec2(VERTEX.x, -VERTEX.z) * 2.0;
}

void fragment() {
	float radius = length(point);
	float pull = smoothstep(0.05, 1.0, age);
	float rim = mix(0.68, 0.43, smoothstep(0.36, 1.0, age));
	float dist = radius - rim;
	float mask = smoothstep(0.0, 0.22, age) * smoothstep(-0.56, -0.30, point.y);
	mask *= smoothstep(-0.095, 0.025, dist) * (1.0 - smoothstep(1.06, 1.26, radius));
	float angle = atan(point.y, point.x + 0.00001) / TAU;
	float phase = angle + 0.14 * radius - 0.032 * pull;
	float bands = 0.5 + 0.5 * cos(TAU * (phase * 6.0 + dist * 0.92));
	float shade = exp(-abs(dist - 0.08) * 5.0) * (0.42 + 0.42 * bands);

	float sector = phase * 43.0;
	float seed = fract(mod(floor(sector), 43.0) * 0.618034);
	float path = fract(seed * 3.7 + pull * 0.98);
	float head = mix(1.28, rim + 0.016, path);
	float delta = radius - head;
	float along = delta / mix(0.052, 0.24, path);
	float across = (fract(sector) - 0.26 - 0.48 * seed) * radius;
	float trail = (1.0 - smoothstep(0.0, 1.0, abs(along))) * smoothstep(-0.028, 0.0, delta);
	float dust = trail * (1.0 - smoothstep(0.020, 0.086, abs(across)));
	dust *= 1.0 - smoothstep(0.88, 1.0, path);

	vec3 light = mix(vec3(2.45, 1.48, 0.42), vec3(0.58, 1.92, 2.65), step(0.5, seed));
	ALBEDO = mix(vec3(0.018, 0.012, 0.068), light, min(1.0, dust * 2.65));
	ALPHA = mask * min(1.0, shade + 1.42 * dust);
}
