shader_type spatial;
render_mode cull_back;
#include "res://game/art/mineral.gdshaderinc"

uniform bool cold_ash = false;
uniform float fade = 1.0;
varying vec3 local_pt;

void vertex() {
	local_pt = VERTEX;
}

void fragment() {
	float fresnel = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 2.1);
	float ridge = smoothstep(0.35, 0.92, abs(NORMAL.x) * abs(NORMAL.z) * 4.0 + fresnel);
	float grain = glaze_noise(local_pt.xy * 9.5 + local_pt.z * 5.0);
	float fracture = 1.0 - smoothstep(0.01, 0.09, abs(glaze_noise(local_pt.xy * 6.2 - local_pt.z * 3.8 + grain * 0.35) - 0.5));
	float tip = smoothstep(-0.08, 0.42, local_pt.y);
	// Wave-11B: Opaque hoarfrost snow collar at the base + crystalline internal fracture veins!
	float base_frost = (1.0 - smoothstep(-0.08, 0.24, local_pt.y + (grain - 0.5) * 0.14));

	vec3 deep = cold_ash ? vec3(0.015, 0.085, 0.125) : vec3(0.012, 0.052, 0.175);
	vec3 mid = cold_ash ? vec3(0.09, 0.46, 0.54) : vec3(0.10, 0.48, 0.92);
	vec3 rim = cold_ash ? vec3(0.95, 0.66, 0.34) : vec3(0.78, 0.95, 1.18);

	vec3 body = mix(deep, mid, 0.36 * grain + 0.64 * tip);
	body = mix(body, vec3(0.84, 0.95, 1.0), fracture * 0.48 + base_frost * 0.62);
	ALBEDO = mix(body, vec3(0.90, 0.97, 1.0), fresnel * 0.58);
	EMISSION = (mid * (0.28 + 0.34 * tip) + vec3(0.62, 0.88, 1.0) * (fracture * 0.42 + base_frost * 0.22) + rim * (fresnel * 0.68 + ridge * 0.26)) * fade;
	ROUGHNESS = clamp(0.11 + 0.14 * (1.0 - tip) + 0.48 * base_frost, 0.08, 0.78);
	METALLIC = 0.28 * (1.0 - base_frost * 0.8);
	SPECULAR = 0.76;
}
