shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
#include "res://game/art/mineral.gdshaderinc"

uniform vec3 mouth;
uniform float reach;
uniform float spread;
uniform float age;
uniform bool reduced;
uniform bool parried;
uniform vec3 guard;
uniform bool storm_mode = false;
varying vec2 fan;
varying float layer;

void vertex() {
	fan = vec2(COLOR.r * 2.0 - 1.0, COLOR.g);
	layer = COLOR.b;
	float u = fan.x;
	float t = fan.y;
	float a = u * spread * (0.62 + 0.46 * layer);
	vec3 rim = vec3(sin(a) * reach, 0.08, -cos(a) * reach);
	vec3 p = mix(mouth, rim, t);
	float arc = sin(PI * t);
	// Arch the cross-section into a 3D volumetric fire tunnel instead of a flat sheet.
	float dome = cos(clamp(u, -1.0, 1.0) * PI * 0.5);
	p.y -= (mouth.y - 0.08) * t * (1.0 - t);
	p.y += dome * arc * (0.16 + 0.38 * layer);
	if (!reduced) {
		float roll = sin(11.0 * u + layer * 17.0 + 9.0 * t - age * 10.5);
		float tongue = glaze_noise(vec2(u * 8.0 + layer * 6.0, t * 3.8 - age * 4.6));
		p.y += arc * (0.05 + layer * (0.28 + 0.28 * roll + 0.82 * tongue));
		p.x += sin(7.0 * t - age * 8.0 + layer * 5.0) * arc * layer * 0.16;
	}
	VERTEX = p;
}

void fragment() {
	if (reduced && layer > 0.1) discard;
	float t = fan.y;
	float phase = reduced ? 0.0 : age;
	vec2 q = vec2(fan.x * (4.8 + 3.4 * t), 4.5 * t - 5.4 * phase) + layer * 8.0;
	float curl = glaze_noise(q * 0.82);
	float noise = glaze_noise(q + vec2(curl * 1.52, 0.0)) * 0.62 + glaze_noise(q * 2.8) * 0.38;
	float energy = noise - 0.22 * abs(fan.x) - 0.14 * t - 0.16 * layer + 0.20 * (1.0 - t);
	float front = 1.0 - smoothstep(0.52 + 0.42 * curl, 1.0, t);
	float flicker = smoothstep(0.14, 0.44, energy) * front * (1.0 - smoothstep(0.80, 1.0, abs(fan.x)));

	// Open a clear channel along the actual sightline when parried so Warden stays crisp.
	if (parried) {
		vec3 center = (VIEW_MATRIX * vec4(guard, 1.0)).xyz;
		vec2 offset = VERTEX.xy * (center.z / min(VERTEX.z, -0.01)) - center.xy;
		float gap = abs(offset.x) - 0.16 * curl;
		flicker *= smoothstep(0.36, 0.94, gap);
		energy += 0.15 * (1.0 - smoothstep(0.56, 1.06, gap));
	}

	vec3 col_out;
	float alpha_out;
	if (layer > 0.85) {
		// Layer 3: High-speed flying ember streaks / electric lightning sparks.
		vec2 ember_uv = vec2(fan.x * 18.0, t * 22.0 - phase * 19.0);
		float spark = smoothstep(0.84, 0.97, glaze_noise(ember_uv)) * front * (1.0 - smoothstep(0.85, 1.0, abs(fan.x)));
		if (parried) spark *= flicker;
		vec3 s_a = storm_mode ? vec3(1.1, 0.35, 3.2) : vec3(2.4, 0.45, 0.04);
		vec3 s_b = storm_mode ? vec3(2.8, 3.8, 5.2) : vec3(4.6, 2.6, 0.85);
		col_out = mix(s_a, s_b, spark);
		alpha_out = spark * 0.92;
	} else if (layer > 0.50) {
		// Layer 2: Dark volcanic soot-smoke / storm-thunder mantle.
		float smoke_mask = smoothstep(0.18, 0.58, noise) * front * smoothstep(0.15, 0.72, abs(fan.x) + t * 0.35);
		if (parried) smoke_mask *= smoothstep(0.05, 0.5, flicker);
		vec3 soot = storm_mode ? vec3(0.016, 0.012, 0.038) : vec3(0.025, 0.012, 0.022);
		vec3 ember_rim = (storm_mode ? vec3(0.85, 0.28, 2.25) : vec3(1.85, 0.24, 0.02)) * smoothstep(0.38, 0.74, energy);
		col_out = soot + ember_rim;
		alpha_out = smoke_mask * 0.56;
	} else {
		// Layers 0 & 1: Incandescent plasma core + scrolling dragonfire / thunder-bolt tongues.
		vec3 f_low = storm_mode ? vec3(0.36, 0.06, 1.25) : vec3(1.05, 0.025, 0.004);
		vec3 f_mid = storm_mode ? vec3(0.95, 0.52, 3.15) : vec3(2.95, 0.44, 0.018);
		vec3 f_hi  = storm_mode ? vec3(2.85, 3.85, 4.80) : vec3(4.1, 1.95, 0.42);
		vec3 fire = mix(f_low, f_mid, smoothstep(0.24, 0.58, energy));
		col_out = mix(fire, f_hi, smoothstep(0.50, 0.84, energy + (0.16 * (1.0 - layer * 2.0))));
		alpha_out = flicker * (reduced ? 0.46 : 0.86);
	}
	ALBEDO = col_out;
	ALPHA = alpha_out * (1.0 - smoothstep(0.04, 0.94, age));
}
