shader_type spatial;
#include "res://game/art/mineral.gdshaderinc"

uniform vec2 pour;
uniform vec2 cooled;
uniform float spread;
uniform float hub;
uniform float lane;
uniform float padding;
uniform bool active;
uniform float progress;
uniform float heat;
uniform bool reduced;
uniform vec3 keeper;
uniform vec3 knight;
uniform float arena_radius = 12.0;
uniform bool storm_mode = false;
uniform bool snow_mode = false;
varying vec2 ground;

void vertex() {
	ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

float across(vec2 p, vec2 axis) {
	return abs(dot(p, vec2(axis.y, -axis.x)));
}

float basalt_height(vec2 p) {
	float r = length(p);
	if (snow_mode) {
		// Ref #6 Black Myth: Wukong wind-sculpted sastrugi snowdrifts & exposed rock ridges
		vec2 wind_p = vec2(p.x * 0.55 + p.y * 0.22, p.y * 1.85 - p.x * 0.35);
		float drift = glaze_noise(wind_p * 0.85) * 0.62 + glaze_noise(wind_p * 2.6) * 0.26;
		float ripple = sin(wind_p.y * 3.4 + drift * 5.0) * 0.14;
		float crag = smoothstep(0.18, 0.52, glaze_noise(p * 1.45));
		return clamp(drift + ripple, 0.0, 1.2) * (0.45 + 0.55 * crag);
	}
	float tile = smoothstep(0.004, 0.028, abs(fract((r - 0.15) / 1.75) - 0.5));
	float stone = glaze_noise(p * 1.9);
	float grit = glaze_noise(p * 12.0) * 0.57 + glaze_noise(p * 44.0) * 0.43;
	float fault = abs(glaze_noise(p * 1.27 + stone * 0.41 + grit * 0.08) - 0.5);
	float fissure = smoothstep(0.005, 0.026, fault);
	return (0.55 * stone + 0.25 * grit) * tile * fissure;
}

void fragment() {
	vec2 p = ground;
	float r = length(p);
	float pixel = max(0.003, 0.55 * length(fwidth(p)));
	float a = atan(p.x, p.y + 0.00001);
	float joint = r * abs(sin(3.0 * a + 1.5707963)) / 3.0;
	float rim = min(abs(r - (arena_radius - 0.05)), abs(r - hub));
	float tile = abs(fract((r - 0.15) / 1.75) - 0.5);
	float gold = 1.0 - smoothstep(0.015, 0.038, min(rim, joint));
	float crack = sin(p.x * 5.0 + sin(p.y * 6.0)) + sin(p.y * 9.0 + sin(p.x * 8.0));
	float stone = glaze_noise(p * 1.9);
	float grit = glaze_noise(p * 12.0) * 0.57 + glaze_noise(p * 44.0) * 0.43;
	float fault = abs(glaze_noise(p * 1.27 + stone * 0.41 + grit * 0.08) - 0.5);
	float fissure = 1.0 - smoothstep(0.005, 0.022 + 0.45 * fwidth(fault), fault);
	float fissure_lip = (1.0 - smoothstep(0.020, 0.048, fault)) * (1.0 - fissure);

	// Sculpted dark volcanic basalt slabs OR Ref #6 Himalayan Wind-Swept Blizzard Snowpack & Lightning Cracks!
	vec3 rock;
	float snow_glint = 0.0;
	if (snow_mode) {
		float drift_h = basalt_height(p);
		float snow_cov = smoothstep(0.38, 0.72, drift_h + 0.14 * stone);
		vec3 slate_rock = mix(vec3(0.014, 0.022, 0.044), vec3(0.052, 0.072, 0.115), grit);
		vec3 snow_pack = mix(vec3(0.16, 0.22, 0.36), vec3(0.54, 0.64, 0.80), clamp(drift_h * 0.82 + 0.18 * grit, 0.0, 1.0));
		rock = mix(slate_rock, snow_pack, snow_cov);
		// Fine crystalline diamond snow sparkles & wind-swept frost trails
		snow_glint = pow(clamp(glaze_noise(p * 34.0 + vec2(stone * 2.0)), 0.0, 1.0), 10.0) * snow_cov;
		rock += vec3(0.38, 0.52, 0.78) * snow_glint;
		rock *= 1.0 - 0.66 * fissure * (1.0 - 0.35 * snow_cov);
		float storm_pulse = 0.65 + 0.35 * sin(TIME * 4.2 + p.x * 0.5 - p.y * 0.4);
		rock += vec3(0.36, 0.72, 1.55) * fissure * smoothstep(0.40, 0.82, stone) * storm_pulse;
	} else {
		rock = mix(vec3(0.008, 0.007, 0.018), vec3(0.135, 0.072, 0.064), 0.52 * stone + 0.38 * grit + 0.055 * crack);
		rock += vec3(0.055, 0.028, 0.022) * fissure_lip;
		rock *= 1.0 - 0.76 * fissure;
		vec3 vein_hot = storm_mode ? vec3(0.38, 0.14, 0.92) : vec3(0.42, 0.078, 0.012);
		rock += vein_hot * fissure * smoothstep(0.46, 0.84, stone);
		rock *= 0.40 + 0.60 * smoothstep(0.004, 0.024, tile);
	}

	// Quiet brass spokes (or lightning-etched frost runes in snow_mode) leave the warning rail crisp.
	vec3 glow = snow_mode
		? (vec3(0.26, 0.58, 1.18) * gold * 0.55 + vec3(0.42, 0.76, 1.65) * fissure * smoothstep(0.55, 0.88, stone) * (0.6 + 0.4 * sin(TIME * 5.0 + r)) + vec3(0.45, 0.65, 0.95) * snow_glint * 0.85)
		: ((storm_mode ? vec3(0.22, 0.14, 0.48) : vec3(0.30, 0.080, 0.020)) * gold + (storm_mode ? vec3(0.24, 0.08, 0.56) : vec3(0.22, 0.036, 0.006)) * fissure * smoothstep(0.58, 0.90, stone));
	float charred = 0.0;
	float extra_rough = 0.0;
	float extra_metal = 0.0;

	if (spread > 0.0) {
		// The two edge planes, central refuge and cooled lane mirror Furnace.hot().
		float fan = across(p, pour) * sqrt(1.0 - spread * spread) - dot(p, pour) * spread;
		float edge = max(hub - r, fan) - padding;
		if (edge <= 0.0) {
			float lane_edge = lane - padding - across(p, cooled);
			bool safe = dot(p, cooled) > 0.0 && lane_edge > 0.0;
			if (safe) {
				// Crystalline quenched frost-obsidian corridor (strictly inside exact 2.10 m safe lane).
				float lip = 1.0 - smoothstep(0.036, 0.088, lane_edge);
				float crystal_vein = 1.0 - smoothstep(0.006, 0.024, abs(glaze_noise(p * 3.8 + stone * 0.5) - 0.49));
				float glass = smoothstep(0.28, 0.78, stone + 0.20 * fissure + 0.067 * crack);
				rock = mix(vec3(0.008, 0.042, 0.082), vec3(0.028, 0.125, 0.215), glass);
				glow = vec3(0.006, 0.21, 0.34) * (0.58 + 0.56 * glass + 0.34 * fissure + 0.36 * crystal_vein);
				glow += vec3(0.035, 1.08, 1.62) * lip;
				charred = 0.72;
				extra_rough = -0.22;
				extra_metal = 0.16;
			} else if (active) {
				// Flow follows the 66 active lava ticks. Pausing and hit stop freeze the crust.
				float drift = reduced ? 0.0 : 1.0 - heat;
				vec2 q = p * (1.0 - drift * 0.14) + 0.103 * vec2(crack, stone);
				float pools = glaze_noise(q * 1.71) + 0.41 * glaze_noise(q * 4.15) + 0.09 * grit;
				float crust = smoothstep(0.098, 0.34, abs(pools - 0.76) + 0.13 * (1.0 - heat));
				float river = 1.0 - smoothstep(0.013, 0.096, abs(pools - 0.76));
				float white_core = 1.0 - smoothstep(0.003, 0.032, abs(pools - 0.76));
				charred = 0.90 * crust * smoothstep(0.0, 0.24, heat);
				vec3 lava_a = storm_mode ? vec3(0.36, 0.08, 0.88) : vec3(0.64, 0.044, 0.005);
				vec3 lava_r = storm_mode ? vec3(0.55, 0.42, 1.35) : vec3(1.12, 0.29, 0.011);
				glow = mix(lava_a, vec3(0.085, 0.006, 0.012), crust);
				glow += lava_r * river + (storm_mode ? vec3(0.55, 0.82, 1.25) : vec3(0.75, 0.38, 0.06)) * white_core * heat + lava_a * 0.6 * fissure;
				glow *= 0.52 + 0.48 * smoothstep(0.0, 0.28, heat);
			} else {
				// Parallel hatching warns of a future pour without filling the sector.
				float stripe = abs(fract(dot(p, vec2(0.94, 1.16))) - 0.5);
				vec3 warn_c = storm_mode ? vec3(0.44, 0.18, 0.95) : vec3(0.62, 0.116, 0.014);
				glow += warn_c * (0.094 + progress * 0.084 + 0.62 * (1.0 - smoothstep(0.024, 0.064, stripe)));
			}
			if (edge > -0.15 && !safe) {
				glow *= smoothstep(0.065, 0.15, -edge);
				glow += vec3(1.72, 0.56, 0.026) * (1.0 - smoothstep(0.036, 0.06, -edge));
			}
		}
	}

	// 3D normal mapping across basalt slabs, deep fissures and gold sector spokes.
	float eps = clamp(pixel * 1.4, 0.009, 0.048);
	float h0 = basalt_height(p) + gold * 0.18;
	float hx = basalt_height(p + vec2(eps, 0.0)) + gold * 0.18;
	float hz = basalt_height(p + vec2(0.0, eps)) + gold * 0.18;
	float fade_n = 1.0 - smoothstep(14.0, 28.0, length(VERTEX));
	vec3 world_n = normalize(vec3((h0 - hx) * 0.24 * fade_n, 1.0, (h0 - hz) * 0.24 * fade_n));
	NORMAL = normalize((VIEW_MATRIX * vec4(world_n, 0.0)).xyz);

	float shade = min(smoothstep(0.07, 0.64, distance(p, keeper.xz)), smoothstep(0.24, 1.15, distance(p, knight.xz)));
	ALBEDO = mix(rock, vec3(0.26, 0.115, 0.048), gold) * (0.32 + 0.68 * shade) * (1.0 - 0.74 * charred);
	EMISSION = glow * (0.36 + 0.64 * shade);
	ROUGHNESS = clamp(0.54 + 0.30 * grit - 0.14 * gold + extra_rough, 0.18, 0.92);
	METALLIC = clamp(0.12 + 0.28 * gold + extra_metal, 0.0, 0.75);
	SPECULAR = 0.22 - extra_rough * 0.5;
}
