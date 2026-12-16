shader_type spatial;

uniform vec3 keeper;
uniform vec3 knight;
varying vec3 position;

// Thin engraved lines lose coverage gradually as the camera tilts away.
float stroke(float distance_to_line, float width, float pixel) {
	return (1.0 - smoothstep(max(0.0, width - pixel), width + pixel, abs(distance_to_line))) * min(1.0, 1.6 * width / pixel);
}

float stone(vec2 uv) {
	vec2 cell = floor(uv);
	vec2 t = smoothstep(vec2(0.0), vec2(1.0), fract(uv));
	vec4 h = fract(sin(dot(cell, vec2(41.3, 73.7)) + vec4(0.0, 41.3, 73.7, 115.0)) * 4201.7);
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
	float theta = atan(p.y, p.x + 0.00001) / TAU;
	float pixel = max(0.002, 0.55 * length(fwidth(p)));
	float sector = mod(floor(theta * 24.0 + 0.5), 24.0);
	float angle = fract(theta * 24.0 + 0.5) - 0.5;
	float side = abs(angle) * r * TAU / 24.0;
	float band = floor((r + 0.4) / 2.0);
	float joint = abs(fract((r + 0.4) / 2.0) - 0.5) * 2.0;
	float seam = min(1.0 - joint, (0.5 - abs(angle)) * r * TAU / 24.0);
	float tile = fract(sin(sector * 17.0 + band * 52.7) * 211.3);
	float grain = stone(p * 1.7) * 0.6 + stone(p * 6.4) * 0.27 + stone(p * 18.0) * 0.13;
	vec3 glaze = mix(vec3(0.012, 0.019, 0.045), vec3(0.037, 0.069, 0.120), grain * 0.68 + tile * 0.32);
	glaze *= 1.0 - 0.55 * stroke(seam, 0.014, pixel) * smoothstep(1.55, 1.64, r);
	glaze *= 1.0 - 0.36 * step(10.16, r);
	// A twelve-point compass. Alternating short and long needles share one border.
	float spoke = abs(fract(theta * 12.0 + 0.5) - 0.5) * r * TAU / 12.0;
	float tip = 3.25 + 0.85 * cos(floor(theta * 12.0 + 0.5) * PI);
	float needle = spoke - 0.24 * min(r, (tip - r) * 0.63);
	float rose = stroke(needle, 0.017, pixel) * smoothstep(0.44, 0.62, r);
	glaze *= 1.0 + 0.23 * (1.0 - smoothstep(-pixel, pixel, needle));
	float circles = min(abs(r - 1.6), min(abs(r - 3.6), abs(r - 9.6)));
	float etching = max(rose, stroke(circles, 0.022, pixel));
	etching = max(etching, stroke(abs(r - 0.54) - 0.07, 0.02, pixel));
	float ticks = abs(fract(theta * 144.0 + 0.5) - 0.5) * r * TAU / 144.0;
	float dash = stroke(ticks, 0.024, pixel) * (1.0 - smoothstep(0.055, 0.085, abs(r - 9.8)));
	float diamond = abs(r - 10.85) * 0.66 + side;
	float compass = stroke(diamond - 0.38, 0.024, pixel) + 1.0 - smoothstep(0.105, 0.14, diamond);
	float brass = max(max(etching, dash), max(compass, stroke(abs(r - 10.85) - 0.72, 0.035, pixel)));
	float edge = stroke(r - 11.94, 0.038, pixel);
	float occlusion = max(shadow_at(p, keeper, 0.58), shadow_at(p, knight, 0.92));
	vec3 metal = mix(vec3(0.095, 0.059, 0.035), vec3(0.26, 0.16, 0.065), grain);
	brass *= mix(0.58, 1.0, smoothstep(4.0, 9.6, r));
	ALBEDO = mix(glaze, metal, brass) * (1.0 - 0.76 * occlusion);
	METALLIC = 0.10 + 0.34 * brass;
	ROUGHNESS = 0.69 + 0.14 * grain - 0.14 * brass;
	SPECULAR = 0.25;
	EMISSION = vec3(0.70, 0.29, 0.068) * edge;
}
