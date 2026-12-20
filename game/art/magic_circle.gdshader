shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
#include "res://game/art/mineral.gdshaderinc"

// AAA 3D Anime Arcane Magic Circle & Elemental Ground/Sky Sigil.
uniform vec3 primary_col = vec3(0.32, 0.94, 1.0);
uniform vec3 secondary_col = vec3(1.0, 0.80, 0.34);
uniform float age = 0.0;
uniform int style = 0; // 0:Astral, 1:Frost, 2:Flame, 3:Lightning, 4:Void, 5:Hydro, 6:Chrono
uniform bool reduced = false;
uniform float aftermath_mode = 0.0;

varying vec2 pt;

void vertex() {
	pt = vec2(VERTEX.x, -VERTEX.z) * 2.0;
}

float ring_sdf(float r, float rad, float w, float aa) {
	return 1.0 - smoothstep(max(0.001, w - aa), w + aa, abs(r - rad));
}

float poly_star(vec2 p, int n, float r_outer, float r_inner, float rot) {
	float a = atan(p.y, p.x) + rot;
	float seg = TAU / float(n);
	float local = abs(mod(a + seg * 0.5, seg) - seg * 0.5);
	float t = clamp(local / (seg * 0.5), 0.0, 1.0);
	float rad = mix(r_outer, r_inner, t);
	return abs(length(p) - rad);
}

void fragment() {
	vec2 p = pt;
	float r = length(p);
	if (r > 1.05) discard;
	float aa = max(0.004, fwidth(r) * 1.15);
	// Wave-12D: Organic Voronoi/fBm-eroded ground scar blending smoothly onto Wave-11 1K PBR stones!
	if (aftermath_mode > 0.5) {
		float scar_fade = 1.0 - smoothstep(0.18, 1.0, age);
		float n_a = glaze_noise(p * 4.8 + vec2(float(style) * 3.1, 1.7));
		float n_b = glaze_noise(p * 11.5 - vec2(2.3, float(style) * 1.9));
		float n_c = glaze_noise(p * 21.0 + n_a * 1.8);
		float radial_fall = 1.0 - smoothstep(0.18, 0.94, r + (n_a - 0.5) * 0.34);
		float crack = 1.0 - smoothstep(0.015, 0.085, abs(n_b - 0.5) + (n_c - 0.5) * 0.10);
		float vein_mask = crack * radial_fall * smoothstep(0.05, 0.45, n_a + 0.18);
		float rim_scorch = smoothstep(0.42, 0.72, r + (n_a - 0.5) * 0.28) * radial_fall;
		float ring_ripple = (0.5 + 0.5 * sin(r * 24.0 - age * 8.0 + n_a * 4.0)) * radial_fall;
		vec3 scar_dark = (style == 1) ? vec3(0.10, 0.22, 0.36) : ((style == 5) ? vec3(0.04, 0.18, 0.28) : vec3(0.03, 0.02, 0.04));
		vec3 vein_rgb = (style == 2) ? mix(secondary_col * 1.35, primary_col * 1.65, n_c)
			: ((style == 1 || style == 5) ? mix(primary_col * 1.15, vec3(0.86, 0.97, 1.0), vein_mask)
			: ((style == 3) ? mix(primary_col * 1.3, vec3(0.92, 0.96, 1.0), vein_mask)
			: mix(primary_col * 1.25, secondary_col * 1.10, n_b)));
		float em_fac = (style == 5) ? (ring_ripple * 0.58 + vein_mask * 0.52) : (vein_mask * 1.18 + (1.0 - smoothstep(0.0, 0.55, r)) * 0.22);
		vec3 col_s = mix(scar_dark, vein_rgb, clamp(em_fac * scar_fade, 0.0, 1.0));
		float alpha_s = clamp((rim_scorch * 0.56 + radial_fall * 0.32 + vein_mask * 0.62) * scar_fade * (reduced ? 0.45 : 0.92), 0.0, 0.88);
		if (alpha_s < 0.015) discard;
		ALBEDO = col_s;
		ALPHA = alpha_s;
	} else {
		float expand = 0.25 + 0.75 * smoothstep(0.0, 0.22, age);
	float fade = smoothstep(0.0, 0.10, age) * (1.0 - smoothstep(0.72, 1.0, age));
	vec2 sp = p / max(0.15, expand);
	float sr = length(sp);
	float ang = atan(sp.y, sp.x);

	float spin_a = TIME * (style == 6 ? 1.1 : 2.1);
	float spin_b = -TIME * (style == 4 ? 2.6 : 1.5);

	// Outer double arcane frame + inscribed rotating rune ticks
	float outer = ring_sdf(sr, 0.90, 0.022, aa) + 0.82 * ring_sdf(sr, 0.81, 0.011, aa);
	float inner = ring_sdf(sr, 0.54, 0.015, aa) + 0.65 * ring_sdf(sr, 0.28, 0.012, aa);

	float tick_n = (style == 6) ? 12.0 : ((style == 1) ? 6.0 : ((style == 2) ? 8.0 : 16.0));
	float tick_wave = abs(fract((ang + spin_a * 0.45) / TAU * tick_n + 0.5) - 0.5);
	float runes = (1.0 - smoothstep(0.06, 0.18, tick_wave)) * smoothstep(0.79, 0.82, sr) * (1.0 - smoothstep(0.89, 0.91, sr));

	// Elemental geometric core motif
	float motif = 0.0;
	if (style == 1) {
		// 6-point crystalline frost snowflake star
		float s1 = poly_star(sp, 6, 0.80, 0.26, spin_a * 0.35);
		float s2 = poly_star(sp, 6, 0.54, 0.38, spin_b * 0.5);
		motif = (1.0 - smoothstep(0.008, 0.024 + aa, s1)) + 0.85 * (1.0 - smoothstep(0.008, 0.020 + aa, s2));
		float rays = pow(max(0.0, cos((ang + spin_a * 0.35) * 6.0)), 18.0) * smoothstep(0.10, 0.82, sr) * (1.0 - smoothstep(0.78, 0.92, sr));
		motif += rays * 0.95;
	} else if (style == 2) {
		// 8-point blazing solar star & turbulent flame corona
		float s1 = poly_star(sp, 8, 0.84, 0.36, spin_a * 0.55);
		float s2 = poly_star(sp, 4, 0.78, 0.22, spin_b * 0.75);
		float n_f = glaze_noise(vec2(ang * 4.0 + TIME * 2.5, sr * 7.0 - TIME * 4.5));
		motif = (1.0 - smoothstep(0.010, 0.028 + aa, s1)) + 0.9 * (1.0 - smoothstep(0.008, 0.024 + aa, s2));
		motif += n_f * smoothstep(0.88, 0.20, sr) * 0.55;
	} else if (style == 3) {
		// Jagged lightning storm hex-circuit
		float jag = sin(ang * 12.0 + TIME * 18.0) * 0.045 * sin(sr * 14.0 - TIME * 9.0);
		float arc1 = ring_sdf(sr + jag, 0.68, 0.024, aa);
		float s1 = poly_star(sp, 6, 0.82, 0.44, spin_a);
		motif = arc1 * 1.2 + (1.0 - smoothstep(0.008, 0.024 + aa, s1));
	} else if (style == 4) {
		// Void eclipse rift & dual offset pentagram
		float s1 = poly_star(sp, 5, 0.80, 0.32, spin_a * 0.6);
		float s2 = poly_star(sp, 5, 0.80, 0.32, spin_b * 0.6 + 0.628);
		float cut_line = (1.0 - smoothstep(0.010, 0.032 + aa, abs(sp.y - 0.16 * sin(sp.x * 5.0 + TIME * 5.0)))) * smoothstep(0.92, 0.15, sr);
		motif = 0.85 * (1.0 - smoothstep(0.008, 0.022 + aa, min(s1, s2))) + cut_line * 0.95;
	} else if (style == 5) {
		// Swirling hydro tidal spirals
		float sw1 = sin(ang * 3.0 - sr * 11.0 + TIME * 6.5);
		float sw2 = sin(ang * 5.0 + sr * 8.0 - TIME * 4.8);
		float spirals = (smoothstep(0.45, 0.92, sw1) + 0.65 * smoothstep(0.55, 0.95, sw2)) * smoothstep(0.12, 0.35, sr) * (1.0 - smoothstep(0.76, 0.92, sr));
		motif = spirals * 1.15 + ring_sdf(sr, 0.64 + 0.03 * sw1, 0.018, aa);
	} else if (style == 6) {
		// Chrono astrolabe clockwork hands + roman dial
		float s1 = poly_star(sp, 12, 0.78, 0.62, spin_a * 0.25);
		float hand_a = (1.0 - smoothstep(0.012, 0.026, abs(sp.x * cos(spin_a) - sp.y * sin(spin_a)))) * step(0.0, sp.x * sin(spin_a) + sp.y * cos(spin_a)) * (1.0 - smoothstep(0.68, 0.76, sr));
		float hand_b = (1.0 - smoothstep(0.014, 0.030, abs(sp.x * cos(spin_b * 0.3) - sp.y * sin(spin_b * 0.3)))) * step(0.0, sp.x * sin(spin_b * 0.3) + sp.y * cos(spin_b * 0.3)) * (1.0 - smoothstep(0.46, 0.52, sr));
		motif = (1.0 - smoothstep(0.008, 0.022 + aa, s1)) + (hand_a + hand_b) * 1.1;
	} else {
		// 0: Astral double hexagram + radial starlight rays
		float s1 = poly_star(sp, 6, 0.80, 0.42, spin_a * 0.45);
		float s2 = poly_star(sp, 6, 0.80, 0.42, spin_b * 0.45 + 0.5236);
		motif = (1.0 - smoothstep(0.008, 0.022 + aa, s1)) + 0.85 * (1.0 - smoothstep(0.008, 0.022 + aa, s2));
	}

	// Expanding shock pulse ring
	float shock_r = mix(0.18, 1.02, smoothstep(0.0, 0.65, age));
	float shock = ring_sdf(sr, shock_r, 0.045 * (1.0 - age * 0.6), aa) * (1.0 - smoothstep(0.35, 0.72, age));

	float energy = clamp(outer + inner * 0.85 + runes * 0.92 + motif * 0.95 + shock * 1.25, 0.0, 1.8);
	float radial_glow = exp(-sr * 2.8) * 0.42 + exp(-abs(sr - 0.86) * 10.0) * 0.48;
	if (reduced) {
		energy *= 0.48;
		radial_glow *= 0.35;
	}

	float hot_core = smoothstep(0.65, 1.45, energy);
	vec3 col = mix(secondary_col * 1.45, primary_col * 1.95, clamp(motif * 0.6 + outer * 0.4, 0.0, 1.0));
	col = mix(col, vec3(2.4, 2.35, 2.55), hot_core * 0.65);

	float alpha = clamp((energy * 0.78 + radial_glow * 0.55) * fade, 0.0, 0.95);
	if (alpha < 0.01) discard;
	ALBEDO = col;
	ALPHA = alpha;
	}
}
