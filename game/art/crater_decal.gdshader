shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, unshaded;

// DMC5-Style Deep Parallax Glowing Pit Crater & Shattered Obsidian Fracture Decal (Reference #1):
// Creates an unmistakable illusion of a deep sunken energy chasm beneath tilted obsidian rock slabs!

uniform vec3 glow_col = vec3(1.0, 0.42, 0.18);
uniform vec3 scorch_col = vec3(0.018, 0.022, 0.036);
uniform float heat = 1.0;
uniform float fade = 1.0;
uniform float seed_v = 1.0;

varying vec3 v_world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float ang = atan(p.y, p.x) + seed_v;

	// True parallax offset into the deep glowing chasm below the shattered stone floor
	vec3 cam_to_p = normalize(CAMERA_POSITION_WORLD - v_world_pos);
	vec2 para = cam_to_p.xz / max(0.32, abs(cam_to_p.y)) * 0.14;

	float warp = (vnoise(p * 4.5 + seed_v) - 0.5) * 0.24 + (vnoise(p * 11.0 - seed_v) - 0.5) * 0.09;
	float rw = r + warp;

	// Deep inner glowing portal/magma abyss (with parallax-shifted concentric arcane ripples!)
	float pit_mask = 1.0 - smoothstep(0.28, 0.46, rw);
	vec2 dp = p - para * (1.0 - clamp(rw * 1.4, 0.0, 1.0));
	float dr = length(dp);
	float ripple = 0.5 + 0.5 * sin(dr * 28.0 - TIME * 4.2 + vnoise(dp * 8.0) * 3.5);
	float deep_core = (1.0 - smoothstep(0.0, 0.36, dr)) * (0.68 + 0.32 * ripple);
	float pit_wall = smoothstep(0.24, 0.42, rw) * (1.0 - smoothstep(0.42, 0.56, rw));

	// Glossy fractured outer scorch & 11 jagged tectonic radial fissures
	float scorch = 1.0 - smoothstep(0.36, 0.96, rw);
	float spokes = abs(sin((ang + warp * 1.45) * 5.5));
	float crack_r = (1.0 - smoothstep(0.0, 0.075, spokes)) * smoothstep(0.26, 0.38, r) * (1.0 - smoothstep(0.58, 0.98, rw));
	float ring_c = (1.0 - smoothstep(0.0, 0.042, abs(fract(rw * 3.6 + 0.15) - 0.5))) * smoothstep(0.30, 0.42, r) * (1.0 - smoothstep(0.68, 0.95, rw));
	float cracks = clamp(crack_r + ring_c * 0.75, 0.0, 1.0);

	float ember = clamp(0.06 + 0.86 * heat, 0.0, 0.92);
	float vein_glow = cracks * (0.65 + 0.35 * sin(TIME * 2.4 + rw * 8.0)) * ember;

	vec3 stone_dark = mix(scorch_col, vec3(0.004, 0.006, 0.012), pit_wall);
	float inner_ring_cut = smoothstep(0.18, 0.36, rw) * (1.0 - smoothstep(0.36, 0.54, rw));
	vec3 pit_radiance = mix(glow_col * 0.88, glow_col * 1.05, smoothstep(0.55, 0.98, deep_core));
	vec3 col = mix(stone_dark * (1.0 - 0.35 * inner_ring_cut) + glow_col * vein_glow * 1.18, pit_radiance * ember * 0.88, pit_mask);
	float alpha = clamp(max(scorch * 0.86, max(cracks * 0.90, pit_mask * 0.94)), 0.0, 0.96);
	alpha *= 1.0 - smoothstep(0.76, 1.0, r);

	ALBEDO = col;
	ALPHA = alpha * fade;
}
