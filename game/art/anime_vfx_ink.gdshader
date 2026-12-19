shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;

uniform vec4 core_color : source_color = vec4(1.0, 0.96, 0.88, 1.0);
uniform vec4 mid_color : source_color = vec4(0.32, 0.88, 1.0, 1.0);
uniform vec4 ink_color : source_color = vec4(0.05, 0.02, 0.10, 1.0);
uniform float fade : hint_range(0.0, 1.0) = 1.0;
uniform float scroll_speed = 2.6;
uniform float rim_ink : hint_range(0.0, 1.0) = 0.54;
uniform float energy_boost : hint_range(0.8, 1.75) = 1.28;
uniform float alpha_val : hint_range(0.0, 1.0) = 0.92;

void fragment() {
	float ndotv = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float fresnel = pow(clamp(1.0 - ndotv, 0.0, 1.0), 1.45);

	// Crisp flowing cel-energy bands along UV (stylized anime strike lines, zero white-out)
	float band_a = sin((UV.y * 12.0 - TIME * scroll_speed) + sin(UV.x * 6.28318) * 0.9);
	float band_b = sin((UV.y * 24.0 - TIME * scroll_speed * 1.45) + UV.x * 3.14159);
	float energy_mask = smoothstep(0.18, 0.72, 0.52 + 0.34 * band_a + 0.14 * band_b);

	// Thin crisp center core highlight vs tinted elemental body vs dark ink outer silhouette
	float core_mask = smoothstep(0.68, 0.96, ndotv) * (0.48 + 0.52 * energy_mask);
	float ink_mask = smoothstep(0.42, 0.84, fresnel) * rim_ink;

	vec3 col = mix(mid_color.rgb * (0.82 + 0.38 * energy_mask), core_color.rgb * energy_boost, core_mask * 0.72);
	col = mix(col, ink_color.rgb, ink_mask);

	// Soft fade-out with sharper edge dissolution so slashes stay crisp until they vanish
	float out_alpha = alpha_val * fade * clamp(0.68 + 0.32 * energy_mask + 0.25 * ink_mask, 0.0, 1.0);
	ALBEDO = col;
	ALPHA = clamp(out_alpha, 0.0, 0.98);
}
