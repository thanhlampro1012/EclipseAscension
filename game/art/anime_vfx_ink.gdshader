shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;

uniform vec4 core_color : source_color = vec4(1.0, 0.96, 0.88, 1.0);
uniform vec4 mid_color : source_color = vec4(0.32, 0.88, 1.0, 1.0);
uniform vec4 ink_color : source_color = vec4(0.05, 0.02, 0.10, 1.0);
uniform float fade : hint_range(0.0, 1.0) = 1.0;
uniform float scroll_speed = 2.6;
uniform float rim_ink : hint_range(0.0, 1.0) = 0.54;
uniform float energy_boost : hint_range(0.8, 1.75) = 1.24;
uniform float alpha_val : hint_range(0.0, 1.0) = 0.92;
// Wave-9B: Jagged painterly energy edge tear so rings & ribbons never read as plain plastic shapes!
uniform float jag_amount : hint_range(0.0, 1.0) = 0.38;
uniform float edge_noise = 14.0;

float _hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float _noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = _hash(i);
	float b = _hash(i + vec2(1.0, 0.0));
	float c = _hash(i + vec2(0.0, 1.0));
	float d = _hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	float ndotv = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float fresnel = pow(clamp(1.0 - ndotv, 0.0, 1.0), 1.45);

	// Dual-octave flowing painterly noise (tears crisp jagged anime streaks along blade arcs & shock rings)
	float n1 = _noise(vec2(UV.x * edge_noise, UV.y * 4.5 - TIME * scroll_speed));
	float n2 = _noise(vec2(UV.x * edge_noise * 2.1 - TIME * 1.4, UV.y * 9.0 - TIME * scroll_speed * 1.6));
	float streak = n1 * 0.65 + n2 * 0.35;

	float band_a = sin((UV.y * 12.0 - TIME * scroll_speed) + (n1 - 0.5) * 2.8);
	float energy_mask = smoothstep(0.16, 0.72, 0.52 + 0.30 * band_a + 0.24 * (streak - 0.5));

	// Tapered edge tear: erodes outer UV edges with noise so ribbons feel hand-brushed
	float edge_v = min(UV.y, 1.0 - UV.y) * 2.0;
	float edge_tear = smoothstep(jag_amount * 0.34, jag_amount * 0.34 + 0.22, edge_v + (streak - 0.45) * jag_amount * 0.9);
	float dissolve = smoothstep(0.0, 0.55, fade + (streak - 0.5) * 0.32 * (1.0 - fade));

	float core_mask = smoothstep(0.64, 0.94, ndotv) * (0.45 + 0.55 * energy_mask);
	float ink_mask = smoothstep(0.38, 0.80, fresnel) * rim_ink;

	vec3 col = mix(mid_color.rgb * (0.78 + 0.42 * energy_mask), core_color.rgb * energy_boost, core_mask * 0.68);
	col = mix(col, ink_color.rgb, clamp(ink_mask + (1.0 - edge_v) * 0.22 * rim_ink, 0.0, 0.92));

	float out_alpha = alpha_val * fade * dissolve * mix(1.0, edge_tear, jag_amount) * clamp(0.66 + 0.34 * energy_mask + 0.22 * ink_mask, 0.0, 1.0);
	ALBEDO = col;
	ALPHA = clamp(out_alpha, 0.0, 0.98);
}
