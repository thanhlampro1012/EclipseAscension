shader_type spatial;
render_mode cull_disabled;
#include "res://game/art/mineral.gdshaderinc"

// Dedicated 3D Anime Cinematic Cel-Shader for Colossal Monster Bosses (Sky-Wyvern, Spider, Eldritch).
uniform vec3 base_col = vec3(0.14, 0.22, 0.44);
uniform vec3 shadow_col = vec3(0.08, 0.06, 0.22);
uniform vec3 rim_col = vec3(0.38, 0.94, 1.0);
uniform vec3 vein_col = vec3(0.32, 0.95, 1.0);
uniform float vein_strength = 0.72;
uniform float rim_power = 2.4;
uniform float hit_flash = 0.0;
uniform float enrage = 0.0;
uniform int special_mode = 0; // 0:Carapace/Scales, 1:Translucent Wing Membrane, 2:Hypnotic Cosmic Iris

varying vec3 local_p;

void vertex() {
	local_p = VERTEX;
}

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 v = normalize(VIEW);
	float nv = clamp(abs(dot(n, v)), 0.0, 1.0);
	float fres = pow(1.0 - nv, rim_power);

	if (special_mode == 2) {
		// Living multi-ring hypnotic cosmic anime iris projected cleanly on front hemisphere (-Z)!
		vec2 q = local_p.xy / 0.84;
		float front_face = smoothstep(0.05, -0.20, local_p.z);
		float r = length(q);
		float ang = atan(q.y, q.x);
		float rays = 0.5 + 0.5 * sin(ang * 18.0 + TIME * 2.4);
		float ring1 = 1.0 - smoothstep(0.02, 0.08, abs(r - 0.58));
		float ring2 = 1.0 - smoothstep(0.02, 0.07, abs(r - 0.34));
		float slit_w = mix(0.14, 0.075, 0.5 + 0.5 * sin(TIME * 3.2) + enrage * 0.35);
		float pupil = 1.0 - smoothstep(slit_w * 0.55, slit_w, abs(q.x)) * smoothstep(0.56, 0.14, abs(q.y));
		vec3 iris_c = mix(vec3(1.0, 0.14, 0.34), vec3(1.0, 0.84, 0.32), clamp(rays * 0.62 + ring1, 0.0, 1.0));
		iris_c = mix(vec3(0.98, 0.94, 0.86), iris_c, smoothstep(0.84, 0.62, r));
		iris_c = mix(vec3(0.02, 0.01, 0.05), iris_c, pupil);
		iris_c = mix(vec3(0.14, 0.06, 0.24), iris_c, front_face);
		ALBEDO = iris_c;
		EMISSION = iris_c * (1.25 + ring1 * 1.4 + ring2 * 1.2 + enrage * 0.65) * front_face + vec3(1.6) * hit_flash;
		ROUGHNESS = 0.18;
	} else if (special_mode == 1) {
		// Translucent backlit glowing dragon wing membrane with animated lightning veins!
		float w1 = glaze_noise(local_p.xz * 2.4 + vec2(0.0, -TIME * 0.9));
		float w2 = glaze_noise(local_p.xy * 4.8 + vec2(TIME * 0.6, 1.7));
		float vein = smoothstep(0.66, 0.90, 1.0 - abs(w1 * 2.0 - 1.0));
		float storm = smoothstep(0.76, 0.96, 1.0 - abs(w2 * 2.0 - 1.0)) * (0.45 + 0.55 * enrage);
		vec3 col = mix(base_col, rim_col * 0.85, fres * 0.68 + vein * 0.55);
		ALBEDO = mix(col, vec3(1.0, 0.96, 0.92), hit_flash * 0.72);
		EMISSION = vein_col * (vein * 1.35 + storm * 2.1 + fres * (0.95 + 0.65 * enrage)) + vec3(1.5, 1.4, 1.3) * hit_flash;
		ROUGHNESS = 0.32;
		METALLIC = 0.15;
	} else {
		// Mode 0: Cel-Shaded Sculpted Anime Scales / Chitin + Pulsing Elemental Energy Veins!
		float s1 = glaze_noise(local_p.xz * 3.8 + local_p.y * 2.6);
		float s2 = glaze_noise(local_p.xy * 7.2 - local_p.z * 3.4);
		float scale_pattern = smoothstep(0.28, 0.78, s1 * 0.65 + s2 * 0.35);
		float vein_ridge = 1.0 - abs(s1 * 2.0 - 1.0);
		float vein_pulse = 0.62 + 0.38 * sin(TIME * (2.6 + 2.4 * enrage) + local_p.y * 2.2 - local_p.z * 1.6);
		float veins = smoothstep(0.84 - 0.08 * enrage, 0.97, vein_ridge) * vein_strength * vein_pulse;

		vec3 col = base_col * (0.86 + 0.28 * scale_pattern);
		col = mix(col, vec3(1.0, 0.96, 0.90), hit_flash * 0.75);
		ALBEDO = col;
		EMISSION = vein_col * veins * (1.55 + 1.15 * enrage) + rim_col * fres * (0.52 + 0.58 * enrage) + vec3(1.55, 1.42, 1.30) * hit_flash;
		ROUGHNESS = mix(0.46, 0.22, scale_pattern);
		METALLIC = 0.28;
	}
}

void light() {
	if (special_mode == 2) {
		DIFFUSE_LIGHT += ALBEDO * 0.35;
	} else {
		// Crisp 3-tier modern 3D anime cel ramp with vivid colored shadow tint!
		vec3 flux = LIGHT_COLOR * (ATTENUATION / PI);
		float nl = dot(NORMAL, LIGHT);
		float nv = clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0);
		float mid_band = smoothstep(-0.34, -0.14, nl);
		float hi_band = smoothstep(0.18, 0.30, nl);
		float terminator = mid_band * (1.0 - hi_band);

		vec3 ramp = mix(shadow_col * 1.45, vec3(0.68, 0.64, 0.78), mid_band);
		ramp += rim_col * terminator * 0.24;
		ramp = mix(ramp, vec3(1.16, 1.12, 1.10), hi_band);

		float w = LIGHT_IS_DIRECTIONAL ? 0.84 : 0.66 * smoothstep(-0.35, 0.55, nl);
		DIFFUSE_LIGHT += min(flux * w, vec3(1.75)) * ramp;

		// Crisp anime glossy chitin/scale specular + dramatic rim backlight
		vec3 h = normalize(LIGHT + VIEW);
		float nh = max(0.0, dot(NORMAL, h));
		float spec_band = smoothstep(0.76, 0.92, nh) * hi_band * 0.65;
		float rim = smoothstep(0.42, 0.88, 1.0 - nv) * smoothstep(-0.25, 0.45, nl);
		vec3 spec = rim_col * (spec_band * 0.55 + rim * (LIGHT_IS_DIRECTIONAL ? 0.95 : 0.42));
		SPECULAR_LIGHT += flux * spec;
	}
}
