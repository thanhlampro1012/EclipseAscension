shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back;

#include "res://game/art/mineral.gdshaderinc"

uniform float radius = 5.1;
uniform float arena_radius = 12.0;
uniform float wave = 5.1;
uniform float fade = 1.0;
uniform bool reduced = false;
uniform bool volcanic = false;
varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// Returns vec3(gap_to_crack, crack_half_width, signed_slab_tilt_key)
vec3 fracture_field(vec2 p) {
	float r = length(p);
	float grain = glaze_noise(p * 5.4);
	float rock = glaze_noise(p * 1.85);
	float spoke = atan(p.y, p.x + 0.00001) * (16.0 / TAU) + 0.5;
	float key = fract(mod(floor(spoke), 16.0) * 0.618034);
	float tooth = abs(fract(r * (1.28 + 0.74 * key) + key) - 0.5) - 0.25;
	float split = 0.45 * (rock - 0.5) + 0.12 * (grain - 0.5) + 0.38 * tooth;
	float u = (fract(spoke) - 0.5) * (TAU / 16.0) * r;
	float path = u + split + (key - 0.5) * r * 0.18;
	float fork = r - (0.92 + 2.05 * key);
	float branch = abs(path - fork * (key > 0.5 ? -0.52 : 0.52) + 0.45 * split);
	float gap = min(abs(path), branch * 1.62 + max(0.0, -fork));
	// Concentric crater rings break the radial slabs into chunky 3D obsidian plates.
	float ring1 = abs(r - (0.78 + key * 0.92) + split * 0.85 + 0.34 * u);
	float ring2 = abs(r - (2.15 + key * 1.25) - split * 0.75 + 0.28 * u);
	gap = min(gap, min(ring1 * 1.24, ring2 * 1.32));
	float core_widen = 1.0 + 0.85 * (1.0 - smoothstep(0.25, 1.65, r));
	float width = (0.072 + 0.088 * rock) * core_widen * (1.0 - smoothstep(0.45, radius * (0.72 + 0.28 * key), r));
	return vec3(gap, width, path);
}

void fragment() {
	vec2 p = (UV - 0.5) * (2.0 * radius);
	float r = length(p);
	float pixel = max(0.005, 0.52 * length(fwidth(p)));
	if (length(world_pos.xz) > arena_radius || r > wave) discard;

	vec3 f0 = fracture_field(p);
	float gap = f0.x;
	float width = f0.y;
	float path = f0.z;
	float grain = glaze_noise(p * 6.2) * 0.62 + glaze_noise(p * 19.5) * 0.38;
	float rock = glaze_noise(p * 2.1);

	// View-ray parallax into the 3D chasm walls & glowing molten sub-core.
	vec3 cam_w = INV_VIEW_MATRIX[3].xyz;
	vec3 ray_w = normalize(world_pos - cam_w);
	vec2 parallax = (reduced ? vec2(0.0) : ray_w.xz / max(0.30, abs(ray_w.y)));
	vec3 f_mid = fracture_field(p + parallax * 0.14);
	vec3 f_deep = fracture_field(p + parallax * 0.30);

	float surface_cut = 1.0 - smoothstep(width - pixel, width + pixel, gap);
	float wall_mid = 1.0 - smoothstep(f_mid.y * 0.92 - pixel, f_mid.y * 0.92 + pixel, f_mid.x);
	float core_deep = 1.0 - smoothstep(f_deep.y * 0.78 - pixel, f_deep.y * 0.78 + pixel, f_deep.x);
	// Surrounding raised bevel slab zone around every fissure & concentric crater ring.
	float slab_zone = 1.0 - smoothstep(width * 1.05, width * 3.6 + 0.18, gap);
	float inner_crater = 1.0 - smoothstep(0.35, min(2.35, radius * 0.58), r);
	float plate_mask = max(slab_zone, inner_crater * 0.88);

	// 3D tilted slab normal: plates heave upward toward the centre and bevel sharply into fissures.
	vec2 radial_dir = p / max(0.08, r);
	float heave = (0.34 * inner_crater + 0.28 * slab_zone) * (1.0 - surface_cut);
	float bevel_slope = (1.0 - smoothstep(width, width * 2.1, gap)) * (path >= 0.0 ? 1.0 : -1.0);
	vec2 lateral_dir = vec2(-radial_dir.y, radial_dir.x);
	vec3 world_n = normalize(vec3(
		radial_dir.x * heave * 0.85 + lateral_dir.x * bevel_slope * 0.52,
		1.0,
		radial_dir.y * heave * 0.85 + lateral_dir.y * bevel_slope * 0.52
	));
	if (surface_cut > 0.5) {
		// Vertical stepped rock wall inside the chasm.
		world_n = normalize(vec3(-radial_dir.x * 0.75 + lateral_dir.x * 0.35, 0.42, -radial_dir.y * 0.75 + lateral_dir.y * 0.35));
	}
	NORMAL = normalize((VIEW_MATRIX * vec4(world_n, 0.0)).xyz);

	// Glossy wet-obsidian / dark porcelain slab coloration + incandescent chasm core.
	vec3 dark_slab = volcanic
		? mix(vec3(0.010, 0.009, 0.016), vec3(0.052, 0.046, 0.062), grain)
		: mix(vec3(0.008, 0.016, 0.036), vec3(0.048, 0.078, 0.122), grain);
	vec3 bevel_highlight = volcanic
		? mix(vec3(0.08, 0.05, 0.05), vec3(0.34, 0.22, 0.18), grain)
		: mix(vec3(0.05, 0.08, 0.14), vec3(0.36, 0.28, 0.19), grain);
	vec3 slab_col = mix(dark_slab, bevel_highlight, smoothstep(width * 1.9, width * 1.02, gap) * 0.68);

	// Subsurface chasm wall & glowing ember/bronze bottom.
	float heat_pulse = fade * (0.65 + 0.35 * (1.0 - smoothstep(0.0, radius * 0.85, r)));
	vec3 wall_col = volcanic ? vec3(0.09, 0.022, 0.014) : vec3(0.012, 0.022, 0.048);
	vec3 core_glow = volcanic
		? mix(vec3(1.65, 0.28, 0.04), vec3(3.4, 1.35, 0.48), core_deep * (0.55 + 0.45 * inner_crater))
		: mix(vec3(0.45, 0.18, 0.04), vec3(1.55, 0.78, 0.22), core_deep * rock);

	// Upward magma/amber bounce licking the beveled lips of the dark stone slabs.
	float lip_glow = (1.0 - smoothstep(width * 0.95, width * 2.25, gap)) * (1.0 - surface_cut);
	vec3 chasm_albedo = mix(wall_col, vec3(0.18, 0.04, 0.02), wall_mid * 0.5);
	vec3 emission = vec3(0.0);
	if (surface_cut > 0.01) {
		float glow_mask = mix(wall_mid * 0.42, 1.0, core_deep);
		emission += core_glow * surface_cut * glow_mask * heat_pulse;
	}
	emission += (volcanic ? vec3(1.15, 0.26, 0.05) : vec3(0.52, 0.24, 0.06)) * lip_glow * heat_pulse * (0.45 + 0.55 * inner_crater);

	// Low ground-hugging dust ring trailing behind the shockwave front (never obscures jump height).
	float pressure = reduced ? 0.0 : smoothstep(wave - 1.75, wave, r) * (1.0 - smoothstep(0.84, 1.0, wave / max(0.1, radius)));
	float dust = pressure * smoothstep(0.30, 0.90, rock * 0.66 + grain * 0.34);
	vec3 dust_col = volcanic ? vec3(0.44, 0.30, 0.25) : vec3(0.52, 0.45, 0.40);

	ALBEDO = mix(mix(slab_col, chasm_albedo, surface_cut), dust_col, dust * 0.55);
	EMISSION = emission;
	// Wet, glossy fractured obsidian sheen on tilted slabs (Ảnh 1), matte on shockwave dust.
	ROUGHNESS = mix(mix(0.21 + 0.16 * grain, 0.72, surface_cut), 0.92, dust);
	METALLIC = mix(0.28, 0.04, max(surface_cut, dust));
	SPECULAR = 0.66 * (1.0 - dust);

	float alpha_body = max(surface_cut, plate_mask * (volcanic ? 0.86 : 0.76));
	ALPHA = fade * max(dust * 0.30, alpha_body * min(1.0, (width * 1.8) / pixel)) * smoothstep(0.0, 0.28, wave - r);
}
