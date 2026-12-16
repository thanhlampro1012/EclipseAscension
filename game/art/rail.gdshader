shader_type spatial;
render_mode unshaded;

uniform vec2 extent;
uniform float half_length;
uniform float radius;
uniform float arena_radius;
uniform bool wave;
varying vec2 floor_point;
varying vec2 local_point;

void vertex() {
	local_point = VERTEX.xz * extent;
	floor_point = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	// Distance to the locked segment; a zero-length segment is a disc.
	vec2 nearest = vec2(0.0, clamp(local_point.y, -half_length, half_length));
	float edge = abs(length(local_point - nearest) - radius);
	if (length(floor_point) > arena_radius || edge > 0.10) discard;
	vec3 color = wave ? vec3(2.2, 1.12, 0.07) : vec3(2.2, 0.25, 0.045);
	ALBEDO = mix(color, vec3(0.018, 0.005, 0.023), smoothstep(0.029, 0.053, edge));
}
