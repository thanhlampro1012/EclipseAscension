shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

// Phase 6 Step 2 — Sleek Anime Crystal-Steel Edge Aura Shader (Ref #4 & Ref #5 Jingliu Sword!)
// Grazing Fresnel rim keeps the sculpted metallic blade crisp & readable while elemental runes flow hilt-to-tip!

uniform vec3 tint = vec3(0.32, 0.90, 1.0);
uniform vec3 secondary_tint = vec3(0.95, 0.98, 1.0);
uniform float intensity = 0.72;
uniform float prismatic = 0.0;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

void fragment() {
	float fres = pow(1.0 - clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0), 1.85);
	float y = UV.y;
	float flow1 = vnoise(vec2(UV.x * 6.0, y * 5.2 - TIME * 2.6));
	float flow2 = vnoise(vec2(UV.x * 13.0 + TIME * 0.9, y * 11.0 - TIME * 4.2));
	float energy = flow1 * 0.62 + flow2 * 0.38;
	float veins = smoothstep(0.56, 0.88, energy);
	float tip_glow = smoothstep(0.68, 1.0, y) * 0.55;
	float hilt_fade = smoothstep(0.0, 0.14, y) * (1.0 - smoothstep(0.96, 1.0, y));

	vec3 col = tint;
	if (prismatic > 0.5) {
		float ph = y * 4.8 - TIME * 2.8 + UV.x * 2.2;
		vec3 spec = vec3(0.56 + 0.44 * sin(ph), 0.52 + 0.48 * sin(ph + 2.094), 0.68 + 0.32 * sin(ph + 4.188));
		col = mix(tint, spec * 1.25, 0.58);
	}
	vec3 out_col = mix(col, secondary_tint, clamp(veins * 0.55 + tip_glow * 0.45, 0.0, 1.0));
	float mask = (fres * (0.55 + 0.65 * veins) + veins * 0.24 + tip_glow * 0.36) * hilt_fade;
	ALBEDO = out_col * (0.95 + 0.75 * intensity);
	ALPHA = clamp(mask * intensity * 0.68, 0.0, 0.68);
}
