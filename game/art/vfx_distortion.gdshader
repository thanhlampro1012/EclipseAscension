shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

// True Forward+ Screen-Space Refractive Shockwave & Heat-Haze Distortion Lens!
// Visibly warps the 3D arena, boss & lighting behind explosions, Conqueror's Haki & Parry clashes.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float strength = 0.032;
uniform float fade = 1.0;
uniform vec3 rim_tint = vec3(0.95, 0.22, 0.35);

void fragment() {
	float nv = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float ring = smoothstep(0.05, 0.42, 1.0 - nv) * (1.0 - smoothstep(0.68, 0.98, 1.0 - nv));
	float rim = pow(clamp(1.0 - nv, 0.0, 1.0), 3.2);
	float pulse = 0.75 + 0.25 * sin(TIME * 26.0 + nv * 14.0);
	vec2 off = normalize(NORMAL.xy + vec2(0.0001)) * strength * (ring * 0.85 + rim * 0.65) * fade * pulse;
	vec2 uv_r = clamp(SCREEN_UV + off * 1.18, vec2(0.002), vec2(0.998));
	vec2 uv_g = clamp(SCREEN_UV + off, vec2(0.002), vec2(0.998));
	vec2 uv_b = clamp(SCREEN_UV + off * 0.82, vec2(0.002), vec2(0.998));
	// Chromatic aberration edge split on the refractive shockwave lens!
	vec3 refracted = vec3(
		texture(screen_tex, uv_r).r,
		texture(screen_tex, uv_g).g,
		texture(screen_tex, uv_b).b
	);
	ALBEDO = mix(refracted, rim_tint * 1.05, rim * 0.11 * fade);
	ALPHA = clamp((ring * 0.72 + rim * 0.45) * fade, 0.0, 0.82);
	if (ALPHA < 0.015) discard;
}
