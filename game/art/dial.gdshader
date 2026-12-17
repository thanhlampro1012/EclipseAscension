shader_type spatial;

uniform vec3 keeper;
uniform vec3 knight;
varying vec3 position;

// Thin engraved lines lose coverage gradually as the camera tilts away.
float stroke(float distance_to_line, float width, float pixel) {
	return (1.0 - smoothstep(max(0.0, width - pixel), width + pixel, abs(distance_to_line))) * min(1.0, 1.6 * width / pixel);
}

// Four neighbouring samples share the same hash across tile boundaries.
float glaze_noise(vec2 uv) {
	vec2 cell = floor(uv);
	vec2 t = smoothstep(vec2(0.0), vec2(1.0), fract(uv));
	vec4 h = fract(dot(cell, vec2(0.1031, 0.1733)) + vec4(0.0, 0.1031, 0.1733, 0.2764));
	h = fract(h * (h + 19.19) * (h + 7.31));
	return mix(mix(h.x, h.y, t.x), mix(h.z, h.w, t.x), t.y);
}

float shadow_at(vec2 p, vec3 actor, float size) {
	vec2 delta = (p - actor.xz) / size;
	return exp(-dot(delta, delta) * 2.1) / (1.0 + actor.y * 2.0);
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
	float grain = glaze_noise(p * 1.6) * 0.73 + glaze_noise(p * 7.2) * 0.27;
	vec3 glaze = mix(vec3(0.009, 0.016, 0.052), vec3(0.026, 0.075, 0.159), grain * 0.62 + tile * 0.38);
	float joint = stroke(seam, 0.016, pixel) * smoothstep(1.55, 1.64, r);
	glaze *= 1.0 - 0.58 * joint;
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
		brass = max(stroke(circles, 0.022, pixel), stroke(needle, 0.018, pixel) * mask) * 0.63;
	} else if (r < 9.3) {
		// Inlaid blue petals stay below the value of either attack warning.
		float petal = side + 0.17 * abs(r - 6.2) - 0.42;
		float fade = smoothstep(4.5, 5.6, r);
		glaze += vec3(0.003, 0.020, 0.028) * fade * (1.0 - smoothstep(-0.12, 0.0, petal));
		glaze += vec3(0.014, 0.048, 0.055) * stroke(petal, 0.024, pixel) * fade;
	} else {
		float rim = abs(r - 10.85);
		glaze *= 1.0 - 0.46 * smoothstep(10.08, 10.16, r);
		float ticks = abs(fract(hour * 12.0 + 0.5) - 0.5) * arc / 12.0;
		float dash = stroke(ticks, 0.025, pixel) * (1.0 - smoothstep(0.055, 0.085, abs(r - 9.8)));
		float diamond = rim * 0.66 + side;
		float setting = stroke(diamond - 0.38, 0.026, pixel) + 1.0 - smoothstep(0.105, 0.14, diamond);
		float scallop = abs(r - 10.55) + 0.27 * side * side - 0.53;
		glaze += vec3(0.018, 0.059, 0.063) * stroke(scallop, 0.049, pixel);
		brass = max(max(stroke(r - 9.6, 0.022, pixel), dash), max(setting, stroke(rim - 0.72, 0.035, pixel)));
		edge = stroke(r - 11.94, 0.038, pixel);
	}
	float occlusion = max(shadow_at(p, keeper, 0.58), shadow_at(p, knight, 0.92));
	vec3 metal = mix(vec3(0.095, 0.059, 0.035), vec3(0.26, 0.16, 0.065), grain);
	ALBEDO = mix(glaze, metal, brass) * (1.0 - 0.76 * occlusion);
	METALLIC = 0.10 + 0.34 * brass;
	ROUGHNESS = 0.58 + 0.18 * grain + 0.19 * joint - 0.09 * brass;
	SPECULAR = 0.19 + 0.06 * brass;
	EMISSION = vec3(0.70, 0.29, 0.068) * edge;
}
