shader_type spatial;
render_mode unshaded;

uniform vec2 extent;
uniform float half_length;
uniform float radius;
uniform float arena_radius;
uniform bool wave;
uniform float cone_sine;
uniform vec2 direction;
uniform vec2 origin;
uniform float padding;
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
	if (cone_sine>0.0) {
		vec2 p = floor_point-origin;
		float side = abs(dot(p,vec2(direction.y,-direction.x)));
		float fan = side*sqrt(1.0-cone_sine*cone_sine)-dot(p,direction)*cone_sine;
		edge = abs(max(length(p)-radius,fan-padding));
	}
	if (length(floor_point) > arena_radius || edge > 0.10) discard;
	vec3 color = wave ? vec3(2.2, 1.12, 0.07) : vec3(2.2, 0.25, 0.045);
	ALBEDO = mix(color, vec3(0.018, 0.005, 0.023), smoothstep(0.029, 0.053, edge));
}
