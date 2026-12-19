shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

// Single-draw-call 64-particle GPU Elemental Burst (Embers / Snowflakes / Lightning / Petals / Black-Hole Debris).
// VERTEX = launch/seed vector, UV = quad corners, UV2 = (size_seed, phase_seed)
uniform float age = 0.0;
uniform int mode = 0; // 0:Radial Explosion, 1:Rising Vortex Spiral, 2:Swirling Frost/Petals, 3:Inward Black-Hole Pull
uniform vec3 primary_col = vec3(0.45, 0.96, 1.0);
uniform vec3 secondary_col = vec3(1.0, 0.82, 0.38);
varying float life_glow;
varying float seed_mix;

void vertex() {
	vec3 v = VERTEX;
	float sz = mix(0.055, 0.165, UV2.x);
	float ph = UV2.y;
	float t = clamp(age, 0.0, 1.0);
	vec3 p = vec3(0.0);
	vec3 vel = v;

	if (mode == 0) {
		// Explosive radial burst with slight upward lift & drag
		float ease = 1.0 - pow(1.0 - t, 2.4);
		p = v * (0.45 + 1.45 * ease) + vec3(0.0, 1.6 * ease - 2.2 * t * t, 0.0);
		vel = v + vec3(0.0, 1.6 - 4.4 * t, 0.0);
	} else if (mode == 1) {
		// Rising helical flame/plasma/light vortex embers
		float ang = atan(v.z, v.x) + t * (5.8 + 2.4 * ph);
		float rad = max(0.35, length(v.xz) * (0.35 + 0.45 * t));
		float h = (0.2 + abs(v.y) * 0.65) + t * (4.6 + 2.2 * ph);
		p = vec3(cos(ang) * rad, h, sin(ang) * rad);
		vel = vec3(-sin(ang) * 2.5, 4.5, cos(ang) * 2.5);
	} else if (mode == 2) {
		// Graceful swirling ice crystals / sakura-void petals
		float ang = atan(v.z, v.x) + t * (3.2 + ph * 2.0);
		float rad = length(v.xz) * (0.55 + 0.62 * smoothstep(0.0, 0.6, t));
		float h = 0.35 + abs(v.y) * 0.85 + sin(t * 6.0 + ph * 6.28) * 0.42 + t * 1.4;
		p = vec3(cos(ang) * rad, h, sin(ang) * rad);
		vel = vec3(-sin(ang), 0.35, cos(ang));
	} else {
		// Inward gravitational singularity pull -> implosion snap
		float ang = atan(v.z, v.x) + t * 7.5;
		float rad = length(v.xz) * (1.35 * (1.0 - smoothstep(0.0, 0.78, t)) + 0.12);
		float h = mix(v.y * 0.75 + 1.8, 1.9, smoothstep(0.0, 0.8, t));
		p = vec3(cos(ang) * rad, h, sin(ang) * rad);
		vel = normalize(-vec3(cos(ang), 0.0, sin(ang)) + vec3(-sin(ang) * 0.6, 0.0, cos(ang) * 0.6));
	}

	// Stretch along motion tangent for streaks (mode 0/1/3), keep crisp diamond for petals/frost (mode 2)
	vec2 vdir = (mat3(MODELVIEW_MATRIX) * vel).xy;
	float vlen = length(vdir);
	vec2 fwd = vlen > 0.001 ? vdir / vlen : vec2(0.0, 1.0);
	vec2 side = vec2(-fwd.y, fwd.x);
	float stretch = (mode == 2) ? 1.35 : mix(1.9, 3.8, UV2.x);
	float shrink = (1.0 - smoothstep(0.60, 1.0, t)) * smoothstep(0.0, 0.08, t);
	vec2 quad = (UV - 0.5) * 2.0;
	vec2 screen_off = side * (quad.x * sz * shrink) + fwd * (quad.y * sz * stretch * shrink);

	VERTEX = p + transpose(mat3(MODELVIEW_MATRIX)) * vec3(screen_off, 0.0);
	life_glow = shrink * (0.72 + 0.28 * sin(t * 14.0 + ph * 9.0));
	seed_mix = ph;
}

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float d = (mode == 2) ? (abs(q.x) + abs(q.y)) : length(q);
	// Crisp 4-point anime star-flare highlight on explosive sparks & celestial motes (Ref #3!)
	float star_cross = max(
		(1.0 - smoothstep(0.02, 0.24, abs(q.x))) * (1.0 - smoothstep(0.0, 0.95, abs(q.y))),
		(1.0 - smoothstep(0.02, 0.24, abs(q.y))) * (1.0 - smoothstep(0.0, 0.95, abs(q.x)))
	);
	float core = max(1.0 - smoothstep(0.04, 0.48, d), star_cross * 0.72);
	float edge = max(1.0 - smoothstep(0.42, 1.0, d), star_cross * 0.48);
	vec3 base = mix(primary_col * 1.55, secondary_col * 1.48, seed_mix);
	vec3 ink_rim = base * 0.16;
	vec3 col = mix(ink_rim, mix(base, vec3(1.85, 1.80, 1.95), core * 0.68), smoothstep(0.06, 0.44, edge));
	ALBEDO = col;
	ALPHA = clamp(edge * life_glow * 0.94, 0.0, 0.94);
}
