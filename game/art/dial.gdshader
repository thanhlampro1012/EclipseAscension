shader_type spatial;

uniform vec3 keeper;
uniform vec3 knight;
uniform float arena_radius = 12.0;
uniform int map_theme = 0;
uniform float phase2_crack = 0.0;
uniform vec3 phase2_col = vec3(1.0, 0.30, 0.12);
// Wave-11B: Real CC0 1K PBR Floor Maps (strictly active when arena_radius > 13.5 && use_pbr_floor)
uniform sampler2D pbr_albedo : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D pbr_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D pbr_arm : filter_linear_mipmap, repeat_enable;
uniform bool use_pbr_floor = false;
uniform float pbr_uv_scale = 0.22;
uniform float pbr_normal_strength = 0.85;
uniform float pbr_albedo_mix = 0.58;
varying vec3 position;

// Thin engraved lines lose coverage gradually as the camera tilts away.
float stroke(float distance_to_line, float width, float pixel) {
	return (1.0 - smoothstep(max(0.0, width - pixel), width + pixel, abs(distance_to_line))) * min(1.0, 1.6 * width / pixel);
}

#include "res://game/art/mineral.gdshaderinc"

float shadow_at(vec2 p, vec3 actor, float size) {
	vec2 delta = (p - actor.xz) / size;
	return exp(-dot(delta, delta) * 2.1) / (1.0 + actor.y * 2.0);
}

// Analytical stone slab + per-biome masonry/snow/water/obsidian relief height for 3D normal mapping.
float slab_relief(vec2 p) {
	float r = length(p);
	float micro = glaze_noise(p * 3.2) * 0.35 + glaze_noise(p * 11.5) * 0.18;
	if (arena_radius > 13.5) {
		if (map_theme == 1 || map_theme == 4) {
			// Rectangular staggered Eastern temple flagstones (Sakura Shrine & Maple Courtyard)
			vec2 fp = p * (map_theme == 4 ? 0.58 : 0.52);
			float row_id = floor(fp.y);
			vec2 gv = fract(vec2(fp.x + mod(row_id, 2.0) * 0.5, fp.y));
			float m_seam = min(min(gv.x, 1.0 - gv.x), min(gv.y, 1.0 - gv.y));
			float blk = fract(row_id * 0.37 + floor(fp.x + mod(row_id, 2.0) * 0.5) * 0.61);
			return smoothstep(0.0, 0.065, m_seam) * (0.70 + 0.18 * blk) + 0.18 * micro;
		} else if (map_theme == 2) {
			// Mirror-Water concentric animated lunar ripples (Ref #5!)
			float rip = sin(r * 3.6 - TIME * 2.1 + glaze_noise(p * 0.8) * 2.4) * 0.5 + 0.5;
			float rip2 = sin(p.x * 2.4 + p.y * 1.9 + TIME * 1.4) * 0.5 + 0.5;
			return 0.55 + 0.24 * rip + 0.12 * rip2 + 0.04 * micro;
		} else if (map_theme == 3) {
			// Shattered wet-obsidian tectonic volcanic basalt plates (Ref #1 DMC5!)
			float n1 = glaze_noise(p * 0.72 + vec2(micro * 0.45, -micro * 0.35));
			float n2 = glaze_noise(p * 1.65 - vec2(n1 * 0.5));
			float cr = smoothstep(0.015, 0.085, abs(n1 - 0.5)) * smoothstep(0.012, 0.075, abs(n2 - 0.5));
			return cr * (0.68 + 0.22 * n1) + 0.22 * micro;
		} else if (map_theme == 5) {
			// Broken weathered megalith ruin slabs (Ref #4!)
			vec2 rp = p * 0.38;
			float rid = floor(rp.y);
			vec2 rg = fract(vec2(rp.x + mod(rid, 2.0) * 0.38, rp.y));
			float rs = min(min(rg.x, 1.0 - rg.x), min(rg.y, 1.0 - rg.y));
			float cr5 = smoothstep(0.01, 0.06, abs(glaze_noise(p * 0.95) - 0.5));
			return smoothstep(0.0, 0.075, rs) * (0.62 + 0.32 * cr5) + 0.24 * micro;
		} else if (map_theme == 6) {
			// Wind-sculpted alpine snowdrifts + exposed slate ridges (Ref #6!)
			float drift = sin(p.x * 0.75 + p.y * 0.42 + glaze_noise(p * 0.45) * 3.2) * 0.5 + 0.5;
			float wind_rip = sin(p.x * 3.8 - p.y * 2.1 + micro * 3.0) * 0.5 + 0.5;
			return 0.45 + 0.36 * drift + 0.14 * wind_rip + 0.14 * micro;
		}
	}
	float hour = atan(p.y, p.x + 0.00001) * (12.0 / TAU);
	float arc = r * (TAU / 12.0);
	float panel = hour * 2.0 + 0.5;
	float side = abs(fract(panel) - 0.5) * arc * 0.5;
	float ring = (r + 0.4) * 0.5;
	float seam = min(1.0 - abs(fract(ring) * 2.0 - 1.0), arc * 0.25 - side);
	float tile = fract(mod(floor(panel), 24.0) * 0.38197 + floor(ring) * 0.61803);
	float groove = smoothstep(0.0, 0.055, seam) * smoothstep(1.52, 1.66, r) + (1.0 - smoothstep(1.52, 1.66, r));
	float crack = smoothstep(0.008, 0.035, abs(glaze_noise(p * 2.4 + micro * 0.4) - 0.49));
	float outer_chip = 1.0 - 0.65 * smoothstep(arena_radius - 0.45, arena_radius + 0.18, r + 0.28 * (glaze_noise(p * 2.8) - 0.5));
	return (groove * (0.72 + 0.16 * tile) * (0.82 + 0.18 * crack) + 0.14 * micro) * outer_chip;
}

void vertex() {
	position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = position.xz;
	float r = length(p);
	float pixel = max(0.002, 0.55 * length(fwidth(p)));
	float hour = atan(p.y, p.x + 0.00001) * (12.0 / TAU);
	float arc = r * (TAU / 12.0);
	float panel = hour * 2.0 + 0.5;
	float side = abs(fract(panel) - 0.5) * arc * 0.5;
	float ring = (r + 0.4) * 0.5;
	float seam = min(1.0 - abs(fract(ring) * 2.0 - 1.0), arc * 0.25 - side);
	float tile = fract(mod(floor(panel), 24.0) * 0.38197 + floor(ring) * 0.61803);
	float stone = glaze_noise(p * 1.6);
	float grain = stone * 0.46 + glaze_noise(p * 7.2) * 0.34 + glaze_noise(p * 28.0) * 0.20;
	float mineral = abs(glaze_noise(p * 2.4 + vec2(stone, grain)) - 0.49);
	float vein = stroke(mineral, 0.014, max(0.012, fwidth(mineral))) * smoothstep(0.25, 0.60, stone);

	// Rich stone slabs with per-map theme palette (0=Observatory Slate, 1=Sakura Obsidian-Crimson, 2=Astral Star-Marble, 3=Abyssal Thunder Basalt).
	vec3 dark_s = vec3(0.006, 0.013, 0.030);
	vec3 lit_s = vec3(0.048, 0.084, 0.128);
	if (map_theme == 1) {
		dark_s = vec3(0.018, 0.008, 0.018);
		lit_s = vec3(0.082, 0.036, 0.058);
	} else if (map_theme == 2) {
		dark_s = vec3(0.005, 0.012, 0.038);
		lit_s = vec3(0.038, 0.096, 0.175);
	} else if (map_theme == 3) {
		dark_s = vec3(0.010, 0.008, 0.024);
		lit_s = vec3(0.056, 0.045, 0.098);
	} else if (map_theme == 4) {
		// Sunlit Temple Courtyard Warm Slate Flagstones (Zero Glare Washout — Reference Video)
		dark_s = vec3(0.020, 0.025, 0.040);
		lit_s = vec3(0.072, 0.080, 0.106);
	} else if (map_theme == 5) {
		// Weathered Monolith Ruin Stone & Turquoise Planetary Glow (Ảnh 4 & Ảnh 1)
		dark_s = vec3(0.010, 0.019, 0.032);
		lit_s = vec3(0.064, 0.098, 0.128);
	} else if (map_theme == 6) {
		// Dramatic Frosted Slate & Packed Twilight Alpine Snow (high contrast in linear space like Ảnh 6!)
		dark_s = vec3(0.018, 0.028, 0.052);
		lit_s = vec3(0.105, 0.132, 0.185);
	}
	vec3 glaze = mix(dark_s, lit_s, grain * 0.58 + tile * 0.42);
	vec3 theme_floor_emit = vec3(0.0);
	float custom_joint = 0.0;
	float theme_wet_boost = 0.0;
	if (map_theme == 1) {
		// Wave-11D: Map 1 Sakura Shrine — rich dark wet temple slate (no glaring pink washout so hero/boss pop!)
		vec2 fp1 = p * 0.52;
		float row1 = floor(fp1.y);
		vec2 gv1 = fract(vec2(fp1.x + mod(row1, 2.0) * 0.5, fp1.y));
		float sm1 = min(min(gv1.x, 1.0 - gv1.x), min(gv1.y, 1.0 - gv1.y));
		float bvar1 = fract(row1 * 0.37 + floor(fp1.x + mod(row1, 2.0) * 0.5) * 0.61);
		custom_joint = 1.0 - smoothstep(0.015, 0.055, sm1);
		glaze = mix(vec3(0.014, 0.012, 0.020), vec3(0.056, 0.038, 0.052), bvar1 * 0.55 + grain * 0.45);
		float moss1 = smoothstep(0.64, 0.86, glaze_noise(p * 0.95)) * (0.35 + 0.65 * custom_joint);
		glaze = mix(glaze, vec3(0.028, 0.068, 0.038), moss1 * 0.58);
		float pet_n = smoothstep(0.76, 0.88, glaze_noise(p * 2.6 + vec2(-1.8, 3.4)));
		glaze = mix(glaze, vec3(0.36, 0.10, 0.20), pet_n * 0.55);
		theme_floor_emit += vec3(0.24, 0.05, 0.12) * pet_n * 0.10;
		theme_wet_boost = 0.22;
	} else if (map_theme == 2) {
		// Map 2 Astral Mirror Sanctuary (Ref #5): Mirror-water ripples + crisp restrained starlight constellations!
		float rip2 = sin(r * 3.6 - TIME * 2.1 + stone * 2.4) * 0.5 + 0.5;
		float star_g = pow(smoothstep(0.80, 0.97, glaze_noise(p * 4.8)), 2.0);
		float lunar_ring = 1.0 - smoothstep(0.02, 0.12, abs(fract(r * 0.22 - TIME * 0.06) - 0.5));
		glaze = mix(vec3(0.007, 0.018, 0.052), vec3(0.048, 0.122, 0.225), rip2 * 0.55 + grain * 0.45);
		theme_floor_emit += vec3(0.22, 0.68, 0.96) * (lunar_ring * 0.20 + star_g * 0.45);
		theme_wet_boost = 0.72;
	} else if (map_theme == 3) {
		// Map 3 DMC5 Wet-Obsidian Volcanic Crater (Ref #1): Deep basalt + taut magenta-lava seams!
		float f3 = 1.0 - smoothstep(0.004, 0.028, abs(glaze_noise(p * 0.72 + stone * 0.52) - 0.5));
		float f3b = 1.0 - smoothstep(0.003, 0.016, abs(glaze_noise(p * 1.65 - grain * 0.4) - 0.5));
		float center_glow = (1.0 - smoothstep(1.2, 4.4, r)) * (0.65 + 0.35 * sin(TIME * 2.6 + r * 2.0));
		glaze = mix(vec3(0.008, 0.008, 0.014), vec3(0.042, 0.038, 0.058), grain * 0.75 + stone * 0.25);
		custom_joint = max(f3, f3b * 0.65);
		theme_floor_emit += vec3(0.86, 0.18, 0.42) * (f3 * 0.56 + f3b * 0.26) * smoothstep(2.2, arena_radius * 0.92, r);
		theme_floor_emit += vec3(0.95, 0.30, 0.52) * center_glow * 0.28;
		theme_wet_boost = 0.52;
	} else if (map_theme == 4) {
		// Map 4 Daytime Maple Courtyard (Video Ref): Crisp Eastern square garden pavers + dappled scarlet/gold maple leaves!
		vec2 fp4 = p * 0.58;
		float row4 = floor(fp4.y);
		vec2 gv4 = fract(vec2(fp4.x + mod(row4, 2.0) * 0.5, fp4.y));
		float sm4 = min(min(gv4.x, 1.0 - gv4.x), min(gv4.y, 1.0 - gv4.y));
		float bvar4 = fract(row4 * 0.43 + floor(fp4.x + mod(row4, 2.0) * 0.5) * 0.71);
		custom_joint = 1.0 - smoothstep(0.018, 0.062, sm4);
		glaze = mix(vec3(0.028, 0.032, 0.044), vec3(0.096, 0.102, 0.124), bvar4 * 0.52 + grain * 0.48);
		float leaf_r = smoothstep(0.74, 0.86, glaze_noise(p * 2.15 + vec2(4.2, -2.7))) * smoothstep(2.0, 8.5, r);
		float leaf_g = smoothstep(0.79, 0.89, glaze_noise(p * 2.75 - vec2(2.6, 4.1))) * smoothstep(2.8, 10.5, r);
		glaze = mix(glaze, vec3(0.42, 0.055, 0.038), leaf_r * 0.75);
		glaze = mix(glaze, vec3(0.46, 0.28, 0.052), leaf_g * 0.65);
	} else if (map_theme == 5) {
		// Map 5 Ref #4 Split-Planet Ruin Megaliths: Massive fractured stone blocks + glowing turquoise rift crevices!
		vec2 fp5 = p * 0.38;
		float row5 = floor(fp5.y);
		vec2 gv5 = fract(vec2(fp5.x + mod(row5, 2.0) * 0.38, fp5.y));
		float sm5 = min(min(gv5.x, 1.0 - gv5.x), min(gv5.y, 1.0 - gv5.y));
		float bvar5 = fract(row5 * 0.29 + floor(fp5.x) * 0.53);
		custom_joint = 1.0 - smoothstep(0.018, 0.068, sm5);
		glaze = mix(vec3(0.012, 0.022, 0.036), vec3(0.088, 0.124, 0.156), bvar5 * 0.48 + grain * 0.52);
		float f5 = 1.0 - smoothstep(0.004, 0.026, abs(glaze_noise(p * 0.82 - grain * 0.42) - 0.5));
		theme_floor_emit += vec3(0.14, 0.84, 1.0) * f5 * smoothstep(2.2, arena_radius * 0.92, r) * 0.68;
	} else if (map_theme == 6) {
		// Map 6 Ref #6 Snowstorm Thunder Summit: Deep wind-rippled snowdrifts + exposed dark slate + crackling frost-bolt seams!
		float drift6 = smoothstep(0.28, 0.72, glaze_noise(p * 0.34 + vec2(0.0, p.x * 0.08)));
		float snow_glint = pow(smoothstep(0.80, 0.97, glaze_noise(p * 14.0)), 3.0);
		glaze = mix(vec3(0.024, 0.036, 0.064), vec3(0.24, 0.28, 0.35), drift6 * 0.82 + grain * 0.18);
		glaze += vec3(0.18, 0.22, 0.30) * snow_glint * drift6;
		float bolt6 = 1.0 - smoothstep(0.003, 0.018, abs(glaze_noise(p * 1.1 + stone * 0.5) - 0.5));
		theme_floor_emit += vec3(0.38, 0.82, 1.0) * bolt6 * (1.0 - drift6) * smoothstep(4.0, arena_radius * 0.9, r) * 0.55;
	}
	glaze += vec3(0.028, 0.040, 0.046) * vein;
	float joint = (arena_radius > 13.5 && map_theme != 0) ? custom_joint : (stroke(seam, 0.020, pixel) * smoothstep(1.55, 1.64, r));
	float bevel_lip = stroke(seam - 0.038, 0.011, pixel) * smoothstep(1.6, 1.8, r) * (map_theme == 0 || arena_radius <= 13.5 ? 1.0 : 0.25);
	glaze *= 1.0 - 0.68 * joint;
	glaze += vec3(0.030, 0.042, 0.062) * bevel_lip;

	float brass = 0.0;
	float edge = 0.0;
	// Only shade the ornament belonging to the current annulus.
	if (r < 4.5) {
		float spoke = fract(hour + 0.5) - 0.5;
		float tip = 4.1 - 1.7 * mod(floor(hour + 0.5), 2.0);
		float needle = abs(spoke) * arc - 0.24 * min(r, (tip - r) * 0.63);
		float mask = smoothstep(0.46, 0.64, r);
		float face = (1.0 - smoothstep(-pixel, pixel, needle)) * mask;
		glaze *= 1.0 + face * mix(-0.32, 0.55, step(0.0, spoke));
		float circles = min(abs(abs(r - 0.54) - 0.07), min(abs(r - 1.6), abs(r - 3.6)));
		brass = max(stroke(circles, 0.023, pixel), stroke(needle, 0.019, pixel) * mask) * 0.66;
	} else if (r < 9.3) {
		// Inlaid blue petals stay below the value of either attack warning.
		float petal = side + 0.17 * abs(r - 6.2) - 0.42;
		float fade = smoothstep(4.5, 5.6, r);
		glaze += vec3(0.004, 0.022, 0.032) * fade * (1.0 - smoothstep(-0.12, 0.0, petal));
		glaze += vec3(0.016, 0.052, 0.060) * stroke(petal, 0.024, pixel) * fade;
		float inset = abs(r - 7.55) + 0.14 * side;
		float teeth = abs(fract(hour * 10.0 + 0.5) - 0.5) * arc / 10.0;
		brass = 0.60 * max(stroke(inset - 0.27, 0.017, pixel), stroke(teeth, 0.018, pixel) * (1.0 - smoothstep(0.02, 0.11, inset)));
	} else if (r < arena_radius - 2.7) {
		// Expanded Grand Colosseum outer zodiac rings (active automatically when arena_radius > 12.0).
		float band_r = mod(r - 9.3, 4.2);
		float zodiac = abs(band_r - 2.1) + 0.15 * side;
		float rad_ticks = abs(fract(hour * 16.0 + 0.5) - 0.5) * arc / 16.0;
		glaze += (map_theme == 1 ? vec3(0.038, 0.010, 0.022) : vec3(0.008, 0.028, 0.042)) * (1.0 - smoothstep(0.0, 0.35, zodiac));
		brass = 0.58 * max(stroke(abs(band_r - 0.35), 0.020, pixel),
			max(stroke(zodiac - 0.32, 0.018, pixel), stroke(rad_ticks, 0.020, pixel) * (1.0 - smoothstep(0.08, 0.22, abs(band_r - 2.1)))));
	} else {
		float ro = arena_radius - 12.0;
		float rim = abs(r - (10.85 + ro));
		glaze *= 1.0 - 0.48 * smoothstep(10.08 + ro, 10.16 + ro, r);
		// Weathered fractured stone blocks along the outer rim.
		float wear = smoothstep(11.15 + ro, 12.15 + ro, r) * glaze_noise(p * 4.6);
		glaze = mix(glaze, vec3(0.022, 0.030, 0.052), wear * 0.55);
		float ticks = abs(fract(hour * 12.0 + 0.5) - 0.5) * arc / 12.0;
		float dash = stroke(ticks, 0.025, pixel) * (1.0 - smoothstep(0.055, 0.085, abs(r - (9.8 + ro))));
		float diamond = rim * 0.66 + side;
		float setting = stroke(diamond - 0.38, 0.026, pixel) + 1.0 - smoothstep(0.105, 0.14, diamond);
		float scallop = abs(r - (10.55 + ro)) + 0.27 * side * side - 0.53;
		glaze += vec3(0.018, 0.059, 0.063) * stroke(scallop, 0.049, pixel);
		brass = max(max(stroke(r - (9.6 + ro), 0.022, pixel), dash), max(setting, stroke(rim - 0.72, 0.036, pixel)));
		edge = stroke(r - (arena_radius - 0.06), 0.040, pixel);
	}

	float brass_vis = (arena_radius <= 13.5 || map_theme == 0) ? 1.0 : ((map_theme == 2 || map_theme == 5) ? 0.55 : ((map_theme == 6 || map_theme == 3) ? 0.14 : 0.34));
	brass *= brass_vis;
	// 3D normal perturbation from stone slab bevels, cracks and raised bronze astrolabe inlay.
	float eps = clamp(pixel * 1.35, 0.008, 0.045);
	float h0 = slab_relief(p) + brass * 0.22;
	float hx = slab_relief(p + vec2(eps, 0.0)) + brass * 0.22;
	float hz = slab_relief(p + vec2(0.0, eps)) + brass * 0.22;
	float fade_n = 1.0 - smoothstep(18.0, 46.0, length(VERTEX));
	float n_gain = (map_theme == 2) ? 0.42 : ((map_theme == 3 || map_theme == 6) ? 0.52 : 0.36);
	vec3 world_n = normalize(vec3((h0 - hx) * n_gain * fade_n, 1.0, (h0 - hz) * n_gain * fade_n));

	// Wave-11B: Real 1K CC0 PBR Albedo / Normal / AO / Roughness blending on wide arenas (classic 12m untouched!)
	float pbr_ao = 1.0;
	float pbr_rough = -1.0;
	if (arena_radius > 13.5 && use_pbr_floor) {
		vec2 macro_warp = vec2(glaze_noise(p * 0.065) - 0.5, glaze_noise(p * 0.065 + vec2(11.3, -7.1)) - 0.5) * 0.16;
		vec2 pbr_uv = p * pbr_uv_scale + macro_warp;
		vec3 pbr_col = texture(pbr_albedo, pbr_uv).rgb;
		vec3 pbr_arm_v = texture(pbr_arm, pbr_uv).rgb;
		vec3 pbr_n_ts = texture(pbr_normal, pbr_uv).xyz * 2.0 - 1.0;
		// Blend large-scale detail slightly rotated to eliminate visible tiling on 28-36m arenas
		vec2 pbr_uv2 = vec2(p.x * 0.866 - p.y * 0.5, p.x * 0.5 + p.y * 0.866) * (pbr_uv_scale * 0.46) - macro_warp;
		vec3 pbr_col2 = texture(pbr_albedo, pbr_uv2).rgb;
		pbr_col = mix(pbr_col, pbr_col2, 0.34);
		pbr_ao = mix(1.0, pbr_arm_v.r, 0.72);
		pbr_rough = pbr_arm_v.g;
		// Re-tint PBR stone to match each biome's dark-fantasy lighting key without washing out
		float pbr_lum = dot(pbr_col, vec3(0.299, 0.587, 0.114));
		vec3 graded_pbr = mix(glaze * 0.58, glaze * (0.42 + 1.18 * pbr_lum) + pbr_col * 0.055, pbr_albedo_mix);
		if (map_theme == 6) {
			graded_pbr = mix(glaze, pbr_col * vec3(0.26, 0.32, 0.44), 0.62);
		}
		glaze = graded_pbr * mix(0.62, 1.08, pbr_ao);
		vec3 pn_w = vec3(pbr_n_ts.x * pbr_normal_strength * fade_n, 0.0, -pbr_n_ts.y * pbr_normal_strength * fade_n);
		world_n = normalize(world_n + pn_w);
	}
	NORMAL = normalize((VIEW_MATRIX * vec4(world_n, 0.0)).xyz);

	float occlusion = max(shadow_at(p, keeper, 0.58), shadow_at(p, knight, 0.92));
	vec3 metal = mix(vec3(0.105, 0.064, 0.036), vec3(0.29, 0.178, 0.072), grain);
	if (map_theme == 4) metal = mix(vec3(0.22, 0.14, 0.045), vec3(0.46, 0.32, 0.105), grain);
	else if (map_theme == 5) metal = mix(vec3(0.05, 0.20, 0.24), vec3(0.16, 0.52, 0.60), grain);
	float wet_scale = map_theme == 4 ? 0.14 : (map_theme == 6 ? 0.12 : 0.48);
	float wet = clamp(smoothstep(0.56, 0.86, glaze_noise(p * 0.42 + vec2(3.1, 1.7))) * (1.0 - joint) * wet_scale + theme_wet_boost * 0.38, 0.0, 1.0);
	// Wave-10B: Thin reflective stone puddles on wide arenas outside the center hotspot zone (r > 4.6m)
	float puddle = 0.0;
	vec3 puddle_refl = vec3(0.0);
	if (arena_radius > 13.5 && map_theme != 4 && map_theme != 6) {
		float pn = glaze_noise(p * 0.24 + vec2(5.2, -3.4)) * 0.65 + glaze_noise(p * 0.62 - vec2(1.8, 2.7)) * 0.35;
		puddle = smoothstep(0.55, 0.72, pn) * smoothstep(4.2, 7.6, r) * (1.0 - 0.85 * joint);
		if (puddle > 0.01 && (map_theme == 1 || map_theme == 2 || map_theme == 3 || map_theme == 5)) {
			float rain_rip = sin(length(fract(p * 0.65) - 0.5) * 32.0 - TIME * 5.2 + pn * 12.0) * 0.5 + 0.5;
			puddle *= 0.86 + 0.14 * rain_rip;
		}
		float pf = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.35);
		vec3 sky_c = (map_theme == 1) ? vec3(0.54, 0.18, 0.30) : ((map_theme == 2) ? vec3(0.26, 0.62, 0.96) : ((map_theme == 3) ? vec3(0.56, 0.20, 0.52) : ((map_theme == 5) ? vec3(0.18, 0.72, 0.82) : vec3(0.32, 0.42, 0.66))));
		float p_gain = (map_theme == 2) ? 0.82 : ((map_theme == 1 || map_theme == 3) ? 0.72 : 0.56);
		puddle_refl = sky_c * pf * puddle * p_gain;
	}
	// Subtle DMC5 wet-obsidian iridescent rainbow oil sheen at grazing view angles (Ref #1)
	float fres_w = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.2) * wet;
	float oil_ph = glaze_noise(p * 1.15) * 6.283 + r * 0.45;
	vec3 oil_irid = (0.5 + 0.5 * cos(oil_ph + vec3(0.0, 2.09, 4.18))) * fres_w * (map_theme == 4 ? 0.03 : (map_theme == 3 ? 0.20 : 0.12));
	// Wave-11D: Subtle outer arena framing vignette draws the player's eye to center combat!
	float outer_vig = (arena_radius > 13.5) ? (1.0 - 0.28 * smoothstep(arena_radius * 0.74, arena_radius * 1.02, r)) : 1.0;
	ALBEDO = (mix(glaze, metal, brass) * (1.0 - 0.76 * occlusion) * (1.0 - 0.16 * wet) * (1.0 - 0.22 * puddle) + oil_irid + puddle_refl) * outer_vig;
	// High dry-stone vs wet-puddle roughness separation (true PBR roughness when enabled!)
	float center_glare_damp = (arena_radius > 13.5 && map_theme != 2) ? (1.0 - smoothstep(2.0, 8.8, r)) : 0.0;
	METALLIC = (map_theme == 2 ? 0.30 : (map_theme == 4 ? 0.04 : 0.06)) + (map_theme == 4 ? 0.34 : 0.46) * brass + 0.10 * wet * (1.0 - 0.70 * center_glare_damp) + 0.26 * puddle;
	float base_rgh = (map_theme == 2) ? 0.18 : ((map_theme == 3) ? 0.42 : ((map_theme == 4) ? 0.68 : 0.62));
	if (pbr_rough >= 0.0) {
		base_rgh = mix(base_rgh, clamp(pbr_rough * 1.05, 0.36, 0.94), 0.72);
	}
	ROUGHNESS = clamp(base_rgh + 0.16 * grain + 0.16 * joint - 0.14 * brass - 0.18 * wet + 0.24 * center_glare_damp - 0.46 * puddle, (puddle > 0.35) ? 0.10 : ((map_theme == 2) ? 0.14 : (center_glare_damp > 0.25 ? 0.66 : (map_theme == 4 ? 0.56 : 0.30))), 0.96);
	SPECULAR = (map_theme == 4 ? 0.12 : (map_theme == 2 ? 0.22 : 0.16)) + 0.10 * brass * (1.0 - 0.6 * center_glare_damp) + 0.10 * wet * (1.0 - 0.78 * center_glare_damp) + 0.20 * puddle;
	vec3 rim_emit = map_theme == 1 ? vec3(0.95, 0.22, 0.34) : (map_theme == 2 ? vec3(0.28, 0.78, 1.05) : (map_theme == 3 ? vec3(0.68, 0.32, 1.15) : (map_theme == 4 ? vec3(0.92, 0.62, 0.18) : (map_theme == 5 ? vec3(0.22, 0.96, 1.15) : (map_theme == 6 ? vec3(0.75, 0.88, 1.25) : vec3(0.74, 0.31, 0.074))))));
	vec3 p2_emit = vec3(0.0);
	if (phase2_crack > 0.005) {
		// Ref #1 DMC5 Glowing Sunken Energy Caldera + Branching Wet-Obsidian Tectonic Faults!
		float crater_wobble = (glaze_noise(p * 1.15) - 0.5) * 0.72 + (glaze_noise(p * 3.1) - 0.5) * 0.24;
		float cr = r + crater_wobble;
		float caldera_core = (1.0 - smoothstep(1.35, 3.05, cr));
		float caldera_ring = (1.0 - smoothstep(0.06, 0.42, abs(cr - 2.65))) * 0.95;
		float swirl = 0.55 + 0.45 * sin(atan(p.y, p.x) * 7.0 - TIME * 2.4 + cr * 3.2);
		float fault_p2 = abs(glaze_noise(p * 0.62 + vec2(stone * 0.58, grain * 0.38)) - 0.5);
		float fault_sub = abs(glaze_noise(p * 1.48 - vec2(grain * 0.42, stone * 0.35)) - 0.5);
		float crack_line = max(
			(1.0 - smoothstep(0.003, 0.028, fault_p2)),
			(1.0 - smoothstep(0.002, 0.016, fault_sub)) * 0.65
		) * smoothstep(1.6, arena_radius * 0.88, r);
		float crack_halo = (1.0 - smoothstep(0.018, 0.095, fault_p2)) * smoothstep(1.6, arena_radius * 0.92, r);
		float radial_pulse = 0.78 + 0.22 * sin(TIME * 3.8 - r * 0.48);
		float char_mask = clamp(crack_line + crack_halo * 0.55 + caldera_ring * 0.7, 0.0, 1.0);
		ALBEDO *= 1.0 - 0.48 * phase2_crack * char_mask;
		vec3 core_hot = mix(phase2_col, vec3(1.0, 0.92, 0.98), 0.58 * caldera_core * swirl);
		p2_emit = phase2_col * (crack_line * 2.45 + crack_halo * 0.62) * phase2_crack * radial_pulse;
		p2_emit += core_hot * (caldera_core * (1.25 + 0.75 * swirl) + caldera_ring * 1.65) * phase2_crack * (1.0 - 0.45 * occlusion);
	}
	EMISSION = rim_emit * edge + p2_emit + theme_floor_emit;
}
