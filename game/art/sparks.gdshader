shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

// Long anime motion-streak sparks (Ảnh 2 style). VERTEX stores launch velocity.
uniform float age;
uniform bool echo;
uniform bool eclipse;
varying float heat;

void vertex() {
	vec3 v = VERTEX;
	if (eclipse || echo) {
		v.y *= 0.42;
		v = vec3(v.x * 0.932 - v.y * 0.362, v.x * 0.362 + v.y * 0.932, v.z);
		v *= eclipse ? 1.62 : 1.18;
	} else {
		v *= 1.68;
	}
	float t = 0.058 + age * 0.39;
	float trail = mix(0.028, 0.096, UV2.x) * (1.0 - 0.76 * age);
	float fly = t - trail * (1.0 - UV.x);
	float gravity = echo ? -1.4 : 6.4;
	vec3 p = v * fly - vec3(0.0, gravity * fly * fly, 0.0);
	vec3 tangent = v - vec3(0.0, 2.0 * gravity * t, 0.0);
	vec2 dir = (mat3(MODELVIEW_MATRIX) * tangent).xy;
	vec2 side = normalize(vec2(-dir.y, dir.x) + vec2(0.0001));
	float width = mix(0.014, 0.042, UV2.x) * (1.0 - 0.54 * age);
	VERTEX = p + transpose(mat3(MODELVIEW_MATRIX)) * vec3(side * width * (2.0 * UV.y - 1.0), 0.0);
	heat = 1.0 - smoothstep(0.08, 0.58 + UV2.y * 0.42, age);
}

void fragment() {
	float across = abs(2.0 * UV.y - 1.0);
	float along = pow(abs(UV.x - 0.72) * 1.38, 2.0);
	float edge = across + along;
	float core = 1.0 - smoothstep(0.04, 0.56, edge);
	vec3 tail_rim = echo ? vec3(0.02, 0.34, 1.25) : vec3(1.45, 0.09, 0.012);
	vec3 head_white = echo ? vec3(1.15, 3.8, 5.1) : vec3(4.9, 2.85, 0.78);
	ALBEDO = mix(tail_rim, head_white, core * heat);
	ALPHA = heat * (1.0 - smoothstep(0.48, 1.0, edge));
}
