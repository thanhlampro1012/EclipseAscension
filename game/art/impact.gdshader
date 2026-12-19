shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;
#include "res://game/art/mineral.gdshaderinc"

// One local plane per impact. The centre stays clear for the character silhouette.
uniform int motif;
uniform float age;
uniform bool reduced;
uniform bool hostile;
uniform bool totality_break;
varying vec2 point;

const int SWEEP = 0;
const int RUSH = 1;
// PARRY (2) has its own alpha-blended shader for contrast against bright stone.
const int ECHO = 3;
const int MEND = 4;
const int SHATTER = 5;
const int ECLIPSE = 6;
const int GATHER = 7;
const int FINISH = 8;
const int BLOCK = 9;
const int ARMOR = 10;
const int CUT = 11;
const int COMET = 12;
const int CRESCENT = 13;
const int WAKE = 14;
const int SCISSORS = 15;

void vertex() {
	point = vec2(VERTEX.x, -VERTEX.z) * 2.0;
}

float line(float d, float width, float aa) {
	return 1.0 - smoothstep(max(0.0, width - aa), width + aa, abs(d));
}

// Taper the ends as well as the luminous core of a cut.
float cut(vec2 p, float width, float aa) {
	float end = max(0.0, 1.0 - p.x * p.x);
	return line(p.y, width * end, aa) * smoothstep(0.0, 0.32, end);
}

void fragment() {
	vec2 p = point;
	vec2 pixel = fwidth(p);
	float aa = max(0.002, 0.52 * max(pixel.x, pixel.y));
	float t = 1.0 - pow(1.0 - age, 3.0);
	float core = 0.0;
	float accent = 0.0;
	float halo = 0.0;
	float ink = 0.0;

	vec3 ice = vec3(0.05, 1.42, 1.98);
	vec3 amber = vec3(2.35, 0.88, 0.11);
	vec3 color = ice;
	vec3 edge = vec3(1.65, 2.55, 2.85);
	vec3 ink_col = vec3(0.010, 0.016, 0.066);

	float shred = glaze_noise(p * vec2(5.5, 9.0) + vec2(age * 3.2, -age * 1.8)) * 0.65
		+ glaze_noise(p * 17.0) * 0.35;

	if (motif == SWEEP) {
		if (hostile) {
			color = vec3(2.35, 0.14, 0.22);
			edge = vec3(2.85, 1.25, 0.28);
			ink_col = vec3(0.075, 0.004, 0.026);
		}
		float bow = p.y + 0.51 - 0.99 * p.x * p.x - 0.32 * t;
		vec2 arc = vec2(p.x, bow);
		float span_end = max(0.0, 1.0 - p.x * p.x);
		// Outer blazing neon rim + broad velvet Ink-Core crescent + crisp inner neon sub-rim (Video 025/133/150).
		core = cut(arc, 0.125, aa) + (reduced ? 0.0 : 0.78 * cut(vec2(p.x * 1.03, bow + 0.22 * span_end), 0.024, aa));
		accent = cut(arc, 0.032, aa) + 0.74 * cut(vec2(1.20 * p.x + 0.10, bow - 0.18), 0.032, aa);
		float body_band = smoothstep(-0.02 * span_end, 0.04 * span_end, bow) * (1.0 - smoothstep(0.18 * span_end, 0.27 * span_end, bow));
		ink = reduced ? 0.0 : body_band * smoothstep(0.14, 0.58, shred + 0.30 * span_end) * smoothstep(0.0, 0.24, span_end);
		halo = cut(vec2(p.x, bow - 0.08), 0.28, aa);
	} else if (motif == COMET) {
		float x = abs(p.x);
		float feather = abs(p.y) - 0.035 - x * x * (0.36 + 0.25 * t);
		float span = smoothstep(0.04, 0.34, x) * (1.0 - smoothstep(0.66, 1.0, x));
		color = vec3(0.05, 0.72, 1.92);
		ink_col = vec3(0.008, 0.018, 0.072);
		core = span * line(feather, 0.058 * (1.0 - t), aa);
		accent = span * line(feather + 0.04, 0.014, aa) + 0.70 * cut(p, 0.014, aa);
		ink = reduced ? 0.0 : span * line(feather - 0.045, 0.085 * (1.0 - 0.6 * t), aa) * smoothstep(0.22, 0.72, shred);
		halo = span * exp(-abs(feather) * 12.0);
	} else if (motif == WAKE) {
		float curve = p.y + 0.29 - 0.44 * p.x * p.x - 0.28 * t;
		float split = 0.13 + 0.22 * t + 0.12 * p.x;
		color = mix(vec3(0.14, 0.68, 1.85), vec3(0.95, 0.24, 1.65), smoothstep(-0.3, 0.4, p.x));
		edge = vec3(2.2, 1.8, 2.9);
		ink_col = vec3(0.028, 0.006, 0.068);
		core = cut(vec2(p.x, curve), 0.072, aa) + 0.72 * cut(vec2(p.x - 0.16, curve - split), 0.040, aa);
		accent = cut(vec2(p.x, curve + 0.028), 0.015, aa);
		ink = reduced ? 0.0 : cut(vec2(p.x, curve - 0.065), 0.135, aa) * smoothstep(0.20, 0.68, shred);
		halo = cut(vec2(p.x, curve - split * 0.5), 0.19, aa);
	} else if (motif == CRESCENT) {
		float ring = length(p * vec2(1.0, 0.82)) - 0.52 - 0.25 * t;
		float arc = smoothstep(-0.48, 0.0, p.x + 0.46 * p.y);
		color = mix(vec3(0.88, 0.095, 0.08), amber, arc);
		edge = vec3(2.7, 1.85, 0.75);
		ink_col = vec3(0.056, 0.008, 0.026);
		core = arc * (line(ring, 0.088 * arc, aa) + 0.54 * line(ring + 0.16, 0.020, aa));
		accent = arc * line(ring + 0.05, 0.014, aa) + 0.68 * cut(p.yx, 0.014, aa);
		ink = reduced ? 0.0 : arc * line(ring - 0.075, 0.13 * arc, aa) * smoothstep(0.18, 0.68, shred);
		halo = arc * exp(-abs(ring) * 11.0);
	} else if (motif == SCISSORS) {
		float blade = abs(p.y) - abs(p.x) * (0.65 + 0.23 * t);
		float wing = smoothstep(0.04, 0.36, abs(p.x)) * (1.0 - smoothstep(0.61, 0.94, abs(p.x)));
		color = mix(vec3(0.14, 0.52, 2.05), amber, smoothstep(-0.025, 0.025, p.x * p.y));
		ink_col = vec3(0.026, 0.008, 0.064);
		core = wing * (line(blade, 0.068, aa) + 0.58 * line(blade - 0.15, 0.017, aa));
		accent = wing * line(blade + 0.038, 0.014, aa);
		ink = reduced ? 0.0 : wing * line(blade - 0.06, 0.11, aa) * smoothstep(0.20, 0.70, shred);
		halo = wing * exp(-abs(blade) * 10.0);
	} else if (motif == RUSH) {
		color = vec3(2.25, 0.15, 0.06);
		edge = amber;
		ink_col = vec3(0.068, 0.005, 0.022);
		float x = abs(p.x);
		float thread = x - (0.57 + 0.33 * t) * (1.0 - pow(abs(p.y), 4.0));
		core = line(thread, 0.052, aa) + line(x, 0.052, aa);
		accent = line(x, 0.018, aa) + line(thread, 0.014, aa);
		ink = reduced ? 0.0 : line(thread - 0.05, 0.09, aa) * smoothstep(0.22, 0.74, shred);
		halo = 0.62 * line(thread, 0.13, aa);
	} else if (motif == BLOCK) {
		float r = length(p) - (0.56 + 0.18 * t);
		float arc = smoothstep(0.1, 0.49, abs(p.x));
		core = arc * line(r, 0.042, aa);
		accent = arc * line(r - 0.093, 0.015, aa);
		ink = arc * line(r, 0.072, aa) * 0.75;
		halo = arc * line(r, 0.094, aa);
	} else if (motif == GATHER) {
		// Two open crescents contract onto the impact rim. Keep the helm & floor warning clear.
		float pull = smoothstep(0.38, 1.0, age);
		float rim = length(p) - mix(0.66, 0.43, pull);
		float arc = smoothstep(0.05, 0.23, abs(p.y)) * smoothstep(0.0, 0.38, age);
		color = mix(amber, ice, step(0.0, p.y));
		core = arc * (line(rim, 0.016, aa) + 0.50 * line(rim - 0.055, 0.008, aa));
		vec2 bead = vec2(abs(p.x) - mix(0.81, 0.45, pull), p.y);
		accent = pull * line(abs(bead.x) + abs(bead.y) - 0.055, 0.015, aa);
		accent += pull * cut(p, 0.010, aa) * smoothstep(0.28, 0.48, abs(p.x));
		halo = arc * exp(-abs(rim) * 24.0);
	} else if (motif == FINISH) {
		float split = smoothstep(0.10, 0.87, age);
		vec2 q = vec2(p.x, abs(p.y) - split * 0.17);
		float rim = length(q) - mix(0.37, 0.56, t);
		float arc = smoothstep(0.0, 0.06, q.y);
		float angle = atan(q.y, q.x + 0.00001) / TAU;
		float sector = abs(fract(angle * 12.0 + 0.5) - 0.5);
		float gap = smoothstep(0.0, 0.045, 0.50 - sector - 0.19 * split);
		color = mix(amber, vec3(1.65, 1.28, 0.62), step(0.0, p.y));
		edge = vec3(1.9, 2.2, 1.65);
		ink_col = vec3(0.032, 0.012, 0.042);
		core = arc * gap * (line(rim, 0.031, aa) + 0.68 * line(rim - 0.076, 0.010, aa));
		ink = arc * gap * line(rim, 0.056, aa) * 0.72;
		float facet = abs(rim - 0.105) * 0.65 + sector * 0.26;
		accent = arc * (1.0 - smoothstep(0.043, 0.055, facet));
		accent += (1.0 - smoothstep(0.06, 0.44, age)) * cut(p, 0.026, aa);
		halo = arc * gap * exp(-abs(rim) * 17.0);
	} else if (motif == ECLIPSE) {
		float r = length(p);
		float rim = r - (0.43 + 0.20 * t);
		float theta = atan(p.y, p.x + 0.00001) / TAU;
		float tooth = abs(fract(theta * 12.0 + 0.5) - 0.5);
		float ticks = 1.0 - smoothstep(0.0, 0.12, tooth + abs(rim - 0.095) * 0.86);
		// Taper the lowest ornamental rays before they touch the far warning edge.
		ticks *= smoothstep(-0.68, -0.51, p.y);
		color = mix(amber, ice, smoothstep(-0.09, 0.09, p.y));
		core = line(rim, 0.025, aa) + 0.78 * line(rim - 0.07, 0.009, aa) + ticks;
		// Keep keyline strictly above the floor lunge warning (p.y > -0.44).
		ink = line(rim, 0.048, aa) * smoothstep(-0.44, -0.22, p.y) * 0.68;
		halo = 1.35 * exp(-abs(rim) * 17.0);
		if (!reduced) {
			float spiral = sin(theta * TAU * 3.0 + sign(p.y) * age * 5.0);
			float strand = rim - 0.17 - 0.064 * spiral;
			float sweep = smoothstep(-0.24, 0.94, spiral) * smoothstep(0.07, 0.33, abs(p.y));
			core += sweep * (line(strand, 0.015, aa) + 0.54 * line(strand - 0.049, 0.006, aa));
			halo += sweep * 0.68 * exp(-abs(strand) * 21.0);
		}
	} else if (motif == CUT) {
		// Reality-cleaving spatial rift slash on Q tick 18: deep void core + twin chromatic edges (no white washout).
		float x = abs(p.x);
		float open = smoothstep(0.0, 0.57, age);
		float flanks = smoothstep(0.02, 0.46, x);
		float stroke = mix(0.75 - 0.68 * open, 1.0, flanks);
		float impact_snap = reduced ? 0.0 : (1.0 - smoothstep(0.0, 0.22, age));
		color = mix(amber, ice, smoothstep(-0.09, 0.09, p.y));
		ink_col = vec3(0.008, 0.005, 0.032);
		float rift_rim = cut(vec2(p.x, abs(p.y) - (0.012 + 0.010 * impact_snap)), 0.009, aa);
		core = stroke * rift_rim * (0.85 + 0.65 * impact_snap);
		accent = stroke * cut(p, 0.013, aa) * (1.0 - 0.65 * impact_snap);
		accent += 0.72 * flanks * cut(vec2(p.x * 1.22, p.y + 0.038 + 0.042 * open), 0.007, aa);
		ink = stroke * cut(p, 0.026 + 0.014 * impact_snap, aa) * mix(0.55, 1.0, flanks);
		halo = 0.80 * stroke * max(0.0, 1.0 - x * x) * exp(-abs(p.y) * 44.0);
	} else {
		// Returned seals & Armor Break: split diamond + circular shockwave ring + electric arcs.
		float r = abs(p.x) + abs(p.y);
		float rim = r - (0.59 + 0.23 * t);
		float shock = length(p) - (0.48 + 0.34 * t);
		float shock_ring = reduced ? 0.0 : line(shock, 0.018 * (1.0 - 0.5 * t), aa) * smoothstep(0.12, 0.38, abs(p.x));
		core = line(rim, 0.037, aa) * smoothstep(0.045, 0.095, abs(p.y)) + shock_ring * 0.85;
		core += 0.68 * line(rim + 0.108, 0.015, aa) * smoothstep(0.18, 0.44, abs(p.x));
		ink = line(rim, 0.068, aa) * smoothstep(0.045, 0.095, abs(p.y)) * 0.76;
		if (motif == MEND) {
			accent = cut(vec2(p.y * 1.4, abs(p.x) - 0.16), 0.025, aa) + cut(p.yx, 0.044, aa);
		} else if (motif == SHATTER || motif == ARMOR) {
			bool split_armor = motif == ARMOR && totality_break;
			if (motif == ARMOR) {
				color = amber;
				edge = vec3(2.8, 2.2, 1.1);
				ink_col = vec3(0.048, 0.016, 0.024);
			}
			accent = cut(vec2(p.x, abs(p.y) - 0.17 * abs(p.x)), split_armor ? 0.022 : 0.039, aa);
			if (split_armor) {
				accent *= smoothstep(0.10, 0.46, abs(p.x));
				ink *= smoothstep(0.12, 0.42, abs(p.x));
			}
			if (motif == ARMOR && !reduced && age < 0.62) {
				// Sharper dual branching electric lightning filaments (Ảnh 6 style).
				float x = abs(p.x);
				float side = sign(p.x);
				float travel = age * 2.25;
				float reach = smoothstep(0.08, 0.26, x) * (1.0 - smoothstep(0.86, 0.99, x));
				float k = x * 7.5 + side * 0.37;
				float zig = abs(fract(k) - 0.5) - 0.25;
				float arc = p.y - 0.15 - side * 0.24 * x + 0.32 * zig + 0.052 * sin(36.0 * x + side);
				float fork = arc + (x - 0.44) * 0.78 - 0.11 * zig;
				float fork2 = arc - (x - 0.32) * 0.62 + 0.09 * sin(48.0 * x);
				float branch = smoothstep(0.44, 0.50, x) * (1.0 - smoothstep(0.64, 0.86, x));
				float branch2 = smoothstep(0.30, 0.36, x) * (1.0 - smoothstep(0.52, 0.72, x));
				float wave = 1.0 - smoothstep(0.08, 0.42, abs(x - travel - 0.15));
				float spark = reach * wave * (1.0 - smoothstep(0.42, 0.62, age));
				float bolt = line(arc, 0.016, aa) + branch * line(fork, 0.011, aa) + branch2 * line(fork2, 0.009, aa);
				accent += spark * bolt * 1.25;
				ink = max(ink, spark * line(arc, 0.036, aa) * 0.65);
				core += spark * 0.66 * exp(-abs(arc) * 18.0);
			}
		} else {
			accent = cut(p, 0.038, aa) + 0.74 * cut(vec2(p.x * 1.18 + 0.11, p.y + 0.09), 0.014, aa);
		}
		halo = exp(-abs(rim) * 19.0) + 0.7 * accent;
	}

	float fade = motif == GATHER ? 0.82 : 1.0 - smoothstep(0.16, 1.0, age);
	float bounds = 1.0 - smoothstep(0.90, 1.0, max(abs(p.x), abs(p.y)));
	float halo_w = reduced ? 0.0 : 0.30 * halo;
	vec3 glow_rgb = color * (core + halo_w) + edge * accent;
	float glow_mask = clamp(core + accent + halo_w * 0.85, 0.0, 1.0);
	float alpha_raw = clamp(max(ink * 0.86, glow_mask), 0.0, 1.0);
	ALBEDO = mix(ink_col, glow_rgb / max(0.06, glow_mask), clamp(glow_mask * 1.12, 0.0, 1.0));
	ALPHA = fade * bounds * alpha_raw * (reduced ? 0.74 : 1.0);
}
