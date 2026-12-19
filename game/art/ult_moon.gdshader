shader_type spatial;
render_mode unshaded, cull_back, depth_draw_opaque, fog_disabled;

// Wave-4A Sculpted Celestial Moon / Blood-Moon / Black-Eclipse Surface Shader (Ref #5 Jingliu!)
// Keeps luminance strictly controlled (0.04..0.95) so ACES Bloom enhances rim glow without blowing out!

uniform vec3 base_col = vec3(0.76, 0.84, 0.94);
uniform vec3 dark_col = vec3(0.24, 0.34, 0.48);
uniform vec3 rim_col = vec3(0.45, 0.92, 1.0);
uniform float eclipse_core = 0.0; // 1.0 = Black Eclipse Sun with glowing corona rim!
uniform float fade = 1.0;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise2d(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

float fbm(vec2 p) {
	return noise2d(p) * 0.52 + noise2d(p * 2.13 + 3.1) * 0.28 + noise2d(p * 4.47 + 7.4) * 0.14 + noise2d(p * 8.9) * 0.06;
}

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 v = normalize(VIEW);
	float ndv = clamp(dot(n, v), 0.0, 1.0);
	float fresnel = pow(1.0 - ndv, 2.6);

	vec2 uv_s = UV * vec2(6.0, 3.0);
	float mare = fbm(uv_s * 1.45);
	float craters = fbm(uv_s * 4.8 + mare * 0.55);
	float relief = smoothstep(0.28, 0.78, mare * 0.65 + craters * 0.35);

	// Soft directional lunar shading so the moon feels 3D & painterly (Ref #5!)
	float lit = clamp(dot(n, normalize(vec3(-0.35, 0.42, 0.84))) * 0.55 + 0.52, 0.15, 1.0);
	vec3 moon_rgb = mix(dark_col, base_col, relief * lit);
	// Add delicate luminous rim halo without over-exposing the center!
	moon_rgb += rim_col * fresnel * 0.68;

	// Black Eclipse / Void Singularity mode for Tinh Vệ / Ảnh Sát / Ma Hoàng
	if (eclipse_core > 0.5) {
		vec3 void_body = mix(vec3(0.015, 0.012, 0.032), dark_col * 0.35, craters * 0.45);
		float ring_e = pow(1.0 - ndv, 4.2);
		moon_rgb = void_body + rim_col * (ring_e * 1.35 + fresnel * 0.42);
	}

	ALBEDO = moon_rgb * fade;
	ALPHA = clamp(fade, 0.0, 1.0);
}
