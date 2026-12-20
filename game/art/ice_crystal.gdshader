shader_type spatial;
render_mode cull_back, blend_mix, depth_draw_opaque;
#include "res://game/art/mineral.gdshaderinc"

// Wave-12 Translucent Deep-Cobalt Glacial Ice Crystal Shader (eliminates opaque white paper-cone look!)
uniform bool cold_ash = false;
uniform float fade = 1.0;
varying vec3 local_pt;

void vertex() {
	local_pt = VERTEX;
}

void fragment() {
	float ndotv = clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0);
	float fresnel = pow(1.0 - ndotv, 2.25);
	float ridge = smoothstep(0.32, 0.88, abs(NORMAL.x) * abs(NORMAL.z) * 4.5 + fresnel * 0.85);
	float grain = glaze_noise(local_pt.xy * 11.0 + local_pt.z * 6.0);
	float crack_a = 1.0 - smoothstep(0.012, 0.068, abs(glaze_noise(local_pt.xy * 7.4 - local_pt.z * 4.2 + grain * 0.38) - 0.5));
	float crack_b = 1.0 - smoothstep(0.008, 0.046, abs(glaze_noise(local_pt.xz * 9.8 + local_pt.y * 3.5) - 0.5));
	float fracture = clamp(crack_a * 0.85 + crack_b * 0.65, 0.0, 1.0);
	float tip = smoothstep(-0.05, 0.72, local_pt.y);
	float base_frost = (1.0 - smoothstep(-0.08, 0.22, local_pt.y + (grain - 0.5) * 0.14));

	// Deep translucent sapphire interior -> crisp glacial cyan mid -> subtle luminous ice bevel
	vec3 deep = cold_ash ? vec3(0.012, 0.065, 0.115) : vec3(0.010, 0.045, 0.195);
	vec3 mid = cold_ash ? vec3(0.08, 0.48, 0.60) : vec3(0.06, 0.52, 0.96);
	vec3 rim = cold_ash ? vec3(0.84, 0.66, 0.40) : vec3(0.46, 0.84, 1.12);

	vec3 body = mix(deep, mid, 0.28 * grain + 0.72 * tip);
	body = mix(body, vec3(0.76, 0.95, 1.0), fracture * 0.58 + base_frost * 0.42);
	ALBEDO = mix(body, vec3(0.68, 0.90, 1.0), fresnel * 0.42 + ridge * 0.18);
	// Wave-14C: Soft-knee emission compression prevents peak HDR bloom whiteout
	vec3 raw_em = mid * (0.18 + 0.30 * tip) + vec3(0.34, 0.76, 1.04) * (fracture * 0.46 + base_frost * 0.14) + rim * (fresnel * 0.58 + ridge * 0.20);
	EMISSION = (raw_em / (vec3(1.0) + raw_em * 0.52)) * 1.16 * fade;
	ROUGHNESS = clamp(0.06 + 0.12 * (1.0 - tip) + 0.42 * base_frost, 0.05, 0.68);
	METALLIC = 0.22 * (1.0 - base_frost * 0.85);
	SPECULAR = 0.88;
	ALPHA = clamp((0.50 + fresnel * 0.38 + fracture * 0.28 + base_frost * 0.34) * fade, 0.0, 0.96);
}
