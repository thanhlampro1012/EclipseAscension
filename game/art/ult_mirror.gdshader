shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

// Phase 6 Step 3 — Ref #5 Honkai: Star Rail Jingliu Reflective Lunar Mirror-Water Magic Floor!
// Renders glowing concentric lunar rune circles, delicate hexagonal astral geometry, water ripples & moon reflection!

uniform vec3 primary_col = vec3(0.45, 0.92, 1.0);
uniform vec3 secondary_col = vec3(0.92, 0.97, 1.0);
uniform float intensity = 1.0;

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	float ang = atan(p.y, p.x);

	// Smooth circular mirror-water pool mask fading softly into the arena floor
	float pool = 1.0 - smoothstep(0.62, 1.0, r);
	float water_tint = 1.0 - smoothstep(0.0, 0.95, r);

	// Concentric luminous lunar rings & animated water ripples (Ref #5!)
	float ring1 = 1.0 - smoothstep(0.008, 0.026, abs(r - 0.34));
	float ring2 = 1.0 - smoothstep(0.006, 0.020, abs(r - 0.52));
	float ring3 = 1.0 - smoothstep(0.005, 0.018, abs(r - 0.68));
	float ripple = (0.5 + 0.5 * sin(r * 28.0 - TIME * 4.2)) * exp(-r * 2.4) * smoothstep(0.08, 0.28, r);

	// Rotating 6-point hexagonal crystal star & delicate radial rune ticks
	float a1 = ang + TIME * 0.45;
	float hex_d = abs(cos(mod(a1, 1.0471975) - 0.5235987) * r - 0.36);
	float hex_line = (1.0 - smoothstep(0.005, 0.018, hex_d)) * step(r, 0.52);
	float a2 = -ang + TIME * 0.32;
	float ticks = smoothstep(0.76, 0.96, sin(a2 * 24.0)) * (1.0 - smoothstep(0.012, 0.045, abs(r - 0.43)));

	// Soft moonlight specular reflection sheen across the mirror water
	float sheen = exp(-pow(p.x * 2.2, 2.0)) * smoothstep(-0.85, 0.65, -p.y) * 0.34 * pool;

	float glyph = clamp(ring1 * 1.15 + ring2 * 0.85 + ring3 * 0.52 + hex_line * 0.72 + ticks * 0.68 + ripple * 0.42, 0.0, 1.6);
	vec3 dark_mirror = mix(vec3(0.015, 0.035, 0.095), primary_col * 0.24, sheen + water_tint * 0.22);
	vec3 glow_col = mix(primary_col * 1.35, secondary_col * 1.75, clamp(ring1 + hex_line * 0.5, 0.0, 1.0));
	ALBEDO = dark_mirror + glow_col * glyph * intensity;
	ALPHA = clamp((pool * 0.46 + glyph * 0.78) * intensity * pool, 0.0, 0.92);
}
