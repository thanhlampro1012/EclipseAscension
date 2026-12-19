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
	float tip = smoothstep(-0.08, 0.42, local_pt.y);

	vec3 deep = cold_ash ? vec3(0.015, 0.085, 0.125) : vec3(0.010, 0.045, 0.155);
	vec3 mid = cold_ash ? vec3(0.09, 0.46, 0.54) : vec3(0.08, 0.42, 0.86);
	vec3 rim = cold_ash ? vec3(0.95, 0.66, 0.34) : vec3(0.75, 0.94, 1.18);

	vec3 body = mix(deep, mid, 0.38 * grain + 0.62 * tip);
	ALBEDO = mix(body, vec3(0.88, 0.96, 1.0), fresnel * 0.55);
	EMISSION = (mid * (0.34 + 0.38 * tip) + rim * (fresnel * 0.72 + ridge * 0.28)) * fade;
	ROUGHNESS = 0.14 + 0.16 * (1.0 - tip);
	METALLIC = 0.28;
	SPECULAR = 0.68;
}
