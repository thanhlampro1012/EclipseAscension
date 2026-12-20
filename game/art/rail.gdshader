shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

uniform vec2 extent;
uniform float half_length;
uniform float radius;
uniform float arena_radius;
uniform bool wave;
uniform float cone_sine;
uniform vec2 direction;
uniform vec2 origin;
uniform float padding;
uniform float progress = 0.0;
uniform bool parry_ready = false;
uniform bool reduced = false;
varying vec2 floor_point;
varying vec2 local_point;

void vertex() {
	local_point = VERTEX.xz * extent;
	floor_point = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	if (length(floor_point) > arena_radius) discard;
	// Signed distance to the locked segment; a zero-length segment is a disc.
	vec2 nearest = vec2(0.0, clamp(local_point.y, -half_length, half_length));
	float sdf = length(local_point - nearest) - radius;
	if (cone_sine > 0.0) {
		vec2 p = floor_point - origin;
		float side = abs(dot(p, vec2(direction.y, -direction.x)));
		float fan = side * sqrt(1.0 - cone_sine * cone_sine) - dot(p, direction) * cone_sine;
		sdf = max(length(p) - radius, fan - padding);
	}
	float edge = abs(sdf);
	float border_w = parry_ready ? 0.135 : 0.10;
	vec3 base_col = wave ? vec3(2.2, 1.12, 0.07) : vec3(2.2, 0.25, 0.045);
	vec3 rim_col = parry_ready ? vec3(2.95, 2.38, 0.62) : base_col;
	if (edge <= border_w) {
		ALBEDO = mix(rim_col, parry_ready ? vec3(0.45, 0.26, 0.04) : vec3(0.018, 0.005, 0.023), smoothstep(0.029, 0.056, edge));
		ALPHA = 1.0;
	} else if (!reduced && sdf < 0.0 && progress > 0.015) {
		float norm_r = clamp((sdf + radius) / max(radius, 0.15), 0.0, 1.0);
		float fill_mask = 1.0 - smoothstep(progress - 0.03, progress + 0.015, norm_r);
		float wave_ring = 1.0 - smoothstep(0.0, 0.065, abs(norm_r - progress));
		float pulse = parry_ready ? 0.26 : 0.13;
		float alpha = (fill_mask * pulse) + (wave_ring * (parry_ready ? 0.40 : 0.32));
		if (alpha < 0.012) discard;
		vec3 fill_col = parry_ready ? vec3(1.65, 1.28, 0.28) : (wave ? vec3(1.35, 0.72, 0.08) : vec3(1.42, 0.18, 0.06));
		ALBEDO = mix(fill_col, rim_col, wave_ring * 0.75);
		ALPHA = clamp(alpha, 0.0, 0.54);
	} else {
		discard;
	}
}
