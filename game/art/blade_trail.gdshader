shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;
#include "res://game/art/mineral.gdshaderinc"

uniform vec3 tint;
uniform float intensity = 1.0;
uniform int weapon_style = 0;
uniform vec3 secondary_tint = vec3(1.0, 0.92, 0.78);
uniform float prismatic = 0.0;

float thread(float distance_to_edge, float width, float aa) {
	return (1.0 - smoothstep(max(0.0, width - aa), width + aa, abs(distance_to_edge))) * min(1.0, width / aa);
}

void fragment() {
	float blade = COLOR.r;
	float strength = COLOR.g;
	float u = UV.x;
	float aa = max(0.003, 0.50 * fwidth(blade));

	// Dynamic TIME-animated anime flame/ink plasma shredding along the sweeping crescent!
	float freq_u = weapon_style == 3 ? 16.0 : (weapon_style == 5 ? 11.5 : (weapon_style == 6 ? 14.0 : 8.2));
	float freq_b = weapon_style == 1 ? 11.0 : (weapon_style == 4 ? 7.8 : 5.6);
	float n1 = glaze_noise(vec2(u * freq_u - TIME * 4.8 - strength * 1.9, blade * freq_b));
	float n2 = glaze_noise(vec2(u * 19.5 + TIME * 3.4, blade * 14.5));
	float n3 = glaze_noise(vec2(u * 12.0 - TIME * 7.2, blade * 9.0 + u * 2.4));
	float erosion = n1 * 0.52 + n2 * 0.28 + n3 * 0.20;
	if (weapon_style == 5) {
		// Blazing Wukong Fire Staff: rolling dense ember licks
		erosion = clamp(erosion + 0.18 * sin(u * 18.0 - TIME * 12.0 + blade * 8.0), 0.0, 1.0);
	} else if (weapon_style == 3) {
		// Lightning Spear: razor jagged bolt filaments
		erosion = clamp(erosion + 0.24 * smoothstep(0.68, 0.96, abs(sin(u * 34.0 - blade * 15.0 + TIME * 14.0))), 0.0, 1.0);
	}
	float tail_cut = smoothstep(0.03 + 0.44 * (1.0 - strength), 0.26 + 0.46 * (1.0 - strength), erosion + 0.36 * strength);

	// Razor-sharp incandescent outer edge + twin energetic plasma wake ribs
	float tip = blade - (0.962 - 0.048 * strength);
	float rim_w = (weapon_style == 2 ? 0.072 : (weapon_style == 4 ? 0.062 : 0.048)) * strength * intensity;
	float rim = thread(tip, rim_w, aa);
	float sub_rim = thread(tip + (weapon_style == 1 ? 0.24 : 0.14) * strength, 0.022 * strength, aa);
	float wake = thread(tip + 0.31 * strength, 0.015 * strength, aa);
	wake += 0.78 * thread(tip + 0.52 * strength * strength, 0.012 * strength, aa);
	if (weapon_style == 6) {
		// Astral Chakram: twinkling stardust spiral
		wake += 0.65 * smoothstep(0.76, 0.96, n2) * smoothstep(0.25, 0.92, blade);
	}
	float lead_flash = smoothstep(0.80, 1.0, strength) * smoothstep(0.18, 0.96, blade);

	// High-contrast dark velvet anime ink-core body behind the blazing outer razor edge
	float ink_band = smoothstep(0.16 + 0.24 * (1.0 - strength), 0.38, blade) * (1.0 - smoothstep(0.88, 0.98, blade));
	ink_band *= tail_cut * smoothstep(0.04, 0.22, strength);

	// Glowing elemental energy body streak inside the ribbon
	float plasma_body = smoothstep(0.42, 0.92, blade) * tail_cut * (0.48 + 0.52 * n3) * smoothstep(0.08, 0.42, strength);

	// Tangential flying spark flecks sheared off the fast swing
	vec2 spark_uv = vec2(u * 16.0 - TIME * 6.5, blade * 22.0);
	float spark_fleck = smoothstep(0.84, 0.97, glaze_noise(spark_uv)) * smoothstep(0.38, 0.96, blade) * (1.0 - smoothstep(0.72, 1.0, u));

	vec3 eff_tint = tint;
	if (prismatic > 0.5) {
		float ph = u * 4.5 + TIME * 3.2 + blade * 2.1;
		vec3 prism_c = vec3(0.58 + 0.42 * sin(ph), 0.52 + 0.48 * sin(ph + 2.094), 0.65 + 0.35 * sin(ph + 4.188));
		eff_tint = mix(tint, prism_c * 1.35, 0.62);
	}
	bool warm = eff_tint.r > eff_tint.b * 1.25;
	vec3 ink_col = warm ? vec3(0.068, 0.005, 0.022) : vec3(0.010, 0.014, 0.072);
	vec3 mid_col = warm ? mix(vec3(0.88, 0.06, 0.18), eff_tint * 1.65, 0.60) : mix(vec3(0.08, 0.32, 0.95), eff_tint * 1.65, 0.60);
	vec3 neon_col = eff_tint * (1.72 * intensity) + secondary_tint * (rim * 0.85 + lead_flash * 0.52 + sub_rim * 0.36);

	float glow_mask = clamp(rim + sub_rim * 0.85 + wake * 0.88 + lead_flash * 0.70 + spark_fleck * 0.95 + plasma_body * 0.52, 0.0, 1.0);
	float veil = ink_band * (0.38 + 0.52 * erosion);
	vec3 body_rgb = mix(ink_col, mid_col, clamp(veil * 0.65 + plasma_body * 0.45, 0.0, 1.0));
	ALBEDO = mix(body_rgb, neon_col, glow_mask);
	float cap_fade = smoothstep(0.0, 0.09, strength) * smoothstep(0.0, 0.06, u);
	ALPHA = clamp(max(ink_band * 0.88, glow_mask * smoothstep(0.0, 0.14, strength)) * cap_fade, 0.0, 1.0);
}
