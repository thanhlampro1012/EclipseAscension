shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;

// Ornate Astral Parry Crest & Golden Shockwave Ring (Video 025 & Ảnh 2).
// Dark ink keyline survives sunlit stone while keeping the central blade crossing 100% open.
uniform float age;
uniform bool reduced;
varying vec2 point;

void vertex() {
	point = vec2(VERTEX.x, -VERTEX.z) * 2.0;
}

float stroke(float d, float width, float aa) {
	return 1.0 - smoothstep(max(0.0, width - aa), width + aa, abs(d));
}

void fragment() {
	vec2 p = point;
	float t = 1.0 - pow(1.0 - age, 3.0);
	float aa = max(0.002, 0.58 * length(fwidth(p)));
	float rad = length(p);
	// Leave the inner crossing open so hands, wrists and locked blade edges stay razor-clear.
	float clear_center = smoothstep(0.18, 0.27, rad);

	float diamond_r = abs(p.x) * 1.16 + abs(p.y);
	float diamond_edge = abs(diamond_r - (0.42 + 0.30 * t));
	float seal = stroke(diamond_edge, 0.024, aa) * clear_center;
	float ink = stroke(diamond_edge, 0.056, aa) * clear_center;

	// Cardinal & diagonal clash rays sliding off the blade lock.
	float cardinal = min(abs(p.x), abs(p.y));
	float diag = abs(p.x * 0.7071 - p.y * 0.7071);
	float tips = smoothstep(0.24, 0.38, diamond_r) * (1.0 - smoothstep(0.52, 0.96, diamond_r));
	float flare = (stroke(cardinal, 0.024 * (1.0 - t), aa) + 0.72 * stroke(diag, 0.018 * (1.0 - t), aa)) * tips;

	float orbit = 0.0;
	if (!reduced) {
		// Circular golden astrolabe parry ring with 12 compass notches (Video frame 025).
		float ring_r = 0.50 + 0.31 * t;
		float arc = rad - ring_r;
		float angle = atan(p.y, p.x + 0.00001);
		float seg = smoothstep(0.22, 0.56, abs(sin(2.0 * angle - 1.4 * t)));
		float compass = (1.0 - smoothstep(0.0, 0.09, abs(fract(angle * 12.0 / TAU + 0.5) - 0.5)))
			* (1.0 - smoothstep(0.02, 0.075, abs(arc)));
		orbit = stroke(arc, 0.018, aa) * seg + stroke(arc + 0.052, 0.008, aa) * seg * 0.75 + compass * 0.85;
		ink = max(ink, stroke(arc, 0.044, aa) * seg);
	}

	float gold = clamp(max(seal, orbit), 0.0, 1.0);
	float light = clamp(max(gold, flare), 0.0, 1.0);
	ALBEDO = mix(vec3(0.032, 0.008, 0.042), vec3(2.15, 0.78, 0.11), gold);
	ALBEDO = mix(ALBEDO, vec3(2.65, 2.25, 0.95), clamp(flare, 0.0, 1.0));
	ALPHA = max(0.86 * ink, light) * (1.0 - smoothstep(0.14, 0.92, age));
}
