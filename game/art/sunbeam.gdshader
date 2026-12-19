shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

// Atmospheric slanted light shafts. Fade smoothly above the floor and near the
// camera so combat telegraphs and close swordplay never lose contrast.
uniform vec3 beam_color = vec3(1.0, 0.64, 0.28);
uniform float intensity = 0.22;

float ray_hash(vec2 p) {
	vec3 h = fract(p.xyx * vec3(0.1031, 0.11369, 0.13787));
	h += dot(h, h.yzx + 19.19);
	return fract((h.x + h.y) * h.z);
}

float ray_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(ray_hash(i), ray_hash(i + vec2(1.0, 0.0)), f.x),
		mix(ray_hash(i + vec2(0.0, 1.0)), ray_hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	float across = sin(clamp(UV.x, 0.0, 1.0) * PI);
	across = pow(max(0.0, across), 1.65);
	// UV.y = 0 at the high sky end, 1 near the arena floor.
	float span = smoothstep(0.0, 0.22, UV.y) * (1.0 - smoothstep(0.54, 0.96, UV.y));
	float grazing = pow(max(0.0, abs(dot(normalize(NORMAL), VIEW))), 1.35);
	float cam_fade = smoothstep(6.0, 13.5, length(VERTEX));
	float drift = TIME * 0.11;
	float streaks = 0.58 * ray_noise(vec2(UV.x * 7.5 + drift, UV.y * 2.2 - drift * 0.4))
		+ 0.42 * ray_noise(vec2(UV.x * 16.0 - drift * 0.7, UV.y * 4.0));
	float veil = across * span * grazing * cam_fade * (0.45 + 0.85 * smoothstep(0.28, 0.86, streaks));
	ALBEDO = beam_color * (intensity * veil);
}
