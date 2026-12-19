shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;

uniform bool reflected_beam = false;
uniform bool reduced = false;

void fragment() {
	// UV.x across beam width [0..1], UV.y along beam length [0..1].
	float x = UV.x * 2.0 - 1.0;
	float ax = abs(x);
	float spine = 1.0 - smoothstep(0.04, 0.24, ax);
	float aura = 1.0 - smoothstep(0.18, 0.76, ax);
	float ink = (1.0 - smoothstep(0.24, 0.58, ax)) * (1.0 - spine);

	float helix = 0.0;
	if (!reduced) {
		float h1 = sin(UV.y * 46.0 - TIME * 18.0) * 0.64;
		float h2 = -sin(UV.y * 34.0 + TIME * 14.0) * 0.56;
		helix = (1.0 - smoothstep(0.03, 0.15, abs(x - h1))) + 0.75 * (1.0 - smoothstep(0.03, 0.14, abs(x - h2)));
		helix *= smoothstep(0.03, 0.14, UV.y) * (1.0 - smoothstep(0.86, 0.97, UV.y));
	}

	vec3 ink_col = reflected_beam ? vec3(0.008, 0.024, 0.078) : vec3(0.072, 0.010, 0.024);
	vec3 outer_col = reflected_beam ? vec3(0.12, 1.35, 2.25) : vec3(2.35, 0.52, 0.10);
	vec3 core_col = reflected_beam ? vec3(1.85, 2.85, 3.35) : vec3(3.35, 2.15, 0.95);

	float glow = clamp(spine + aura * 0.45 + helix * 0.72, 0.0, 1.0);
	vec3 lit = mix(outer_col, core_col, clamp(spine + helix * 0.38, 0.0, 1.0));
	ALBEDO = mix(ink_col, lit, glow);
	ALPHA = clamp(max(ink * 0.72, glow), 0.0, 1.0);
}
