shader_type spatial;
#include "res://game/art/mineral.gdshaderinc"

// Multi-faceted astronomical crystal mirror with distinct open, targeted and ice-sealed states.
uniform bool selected;
uniform bool sealed;
varying vec2 pane;

void vertex() {
	pane = VERTEX.xy;
}

void fragment() {
	vec3 ray = reflect(-VIEW, NORMAL);
	float tilt = ray.y - ray.x * 0.45 + 0.34 * pane.y;
	float facet_grid = abs(fract((pane.x * 1.6 + pane.y * 0.85) * 2.2) - 0.5);
	float facet_bevel = 1.0 - smoothstep(0.01, 0.09, facet_grid);
	float crest = abs(fract(tilt * 1.42) - 0.5);
	float shine = 1.0 - smoothstep(0.01, 0.16, crest);
	float rim = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.2);
	float facet = smoothstep(-0.7, 0.91, tilt);

	if (sealed) {
		// Frozen dark indigo crystal locked by rime veins.
		float rime = glaze_noise(pane * 6.5) * 0.6 + glaze_noise(pane * 18.0) * 0.4;
		float frost_crack = 1.0 - smoothstep(0.01, 0.05, abs(glaze_noise(pane * 3.8) - 0.49));
		vec3 frozen = mix(vec3(0.018, 0.022, 0.072), vec3(0.085, 0.155, 0.285), rime * 0.7 + facet_bevel * 0.3);
		ALBEDO = frozen;
		EMISSION = vec3(0.02, 0.08, 0.18) * (frost_crack * 0.65 + rim * 0.45);
		ROUGHNESS = 0.62;
		METALLIC = 0.24;
	} else {
		vec3 dusk = selected ? vec3(0.22, 0.032, 0.045) : vec3(0.008, 0.028, 0.095);
		vec3 sky = selected ? vec3(0.95, 0.34, 0.08) : vec3(0.09, 0.58, 0.82);
		vec3 core_spark = selected ? vec3(1.55, 0.78, 0.22) : vec3(0.45, 0.92, 1.25);
		vec3 tint = mix(dusk, sky, 0.50 * facet + 0.34 * shine + 0.16 * facet_bevel);
		ALBEDO = tint;
		EMISSION = tint * 0.48 + sky * rim * 0.72 + core_spark * facet_bevel * shine * 0.35;
		ROUGHNESS = 0.15;
		METALLIC = 0.56;
	}
}
