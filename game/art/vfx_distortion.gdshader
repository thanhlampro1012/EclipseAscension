shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

// True Forward+ Screen-Space Refractive Shockwave & Heat-Haze Distortion Lens!
// Visibly warps the 3D arena, boss & lighting behind explosions, Conqueror's Haki & Parry clashes.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float strength = 0.032;
uniform float fade = 1.0;
uniform vec3 rim_tint = vec3(0.95, 0.22, 0.35);
// Wave-11C: 0 = Refractive shockwave ring, 1 = Rising turbulent heat-haze, 2 = Radial cryo/hydro ripple
uniform int mode = 0;

void fragment() {
	float nv = abs(dot(normalize(NORMAL), normalize(VIEW)));
	vec2 off = vec2(0.0);
	float alpha_shape = 0.0;
	float rim = pow(clamp(1.0 - nv, 0.0, 1.0), 3.2);
	if (mode == 1) {
		// Turbulent rising thermal haze for Fire Vortex / Inferno / Meteor
		float w1 = sin(UV.y * 26.0 - TIME * 18.0 + UV.x * 11.0);
		float w2 = cos(UV.y * 41.0 - TIME * 24.0 - UV.x * 17.0);
		float core_m = smoothstep(0.05, 0.45, nv) * (1.0 - smoothstep(0.0, 0.32, abs(UV.y - 0.5) * 2.0) * 0.45);
		off = vec2(w1 * 0.65 + w2 * 0.35, (w2 - 0.35) * 0.42) * strength * 0.92 * fade * core_m;
		alpha_shape = clamp(core_m * 0.62 + rim * 0.28, 0.0, 0.78);
	} else if (mode == 2) {
		// Concentric cryo / hydro refraction ripple
		float wave_r = sin((1.0 - nv) * 28.0 - TIME * 16.0);
		float env = smoothstep(0.04, 0.35, 1.0 - nv) * (1.0 - smoothstep(0.70, 0.99, 1.0 - nv));
		off = normalize(NORMAL.xy + vec2(0.0001)) * strength * (wave_r * 0.65 + 0.35) * env * fade;
		alpha_shape = clamp(env * (0.58 + 0.25 * abs(wave_r)) + rim * 0.38, 0.0, 0.76);
	} else {
		float edge_kill = 1.0 - smoothstep(0.58, 0.90, 1.0 - nv);
		float ring = smoothstep(0.10, 0.42, 1.0 - nv) * edge_kill;
		float pulse = 0.75 + 0.25 * sin(TIME * 26.0 + nv * 14.0);
		off = normalize(NORMAL.xy + vec2(0.0001)) * strength * ring * fade * pulse;
		alpha_shape = ring * 0.68;
	}
	vec2 uv_r = clamp(SCREEN_UV + off * 1.18, vec2(0.002), vec2(0.998));
	vec2 uv_g = clamp(SCREEN_UV + off, vec2(0.002), vec2(0.998));
	vec2 uv_b = clamp(SCREEN_UV + off * 0.82, vec2(0.002), vec2(0.998));
	// Chromatic aberration edge split on the refractive shockwave lens!
	vec3 refracted = vec3(
		texture(screen_tex, uv_r).r,
		texture(screen_tex, uv_g).g,
		texture(screen_tex, uv_b).b
	);
	ALBEDO = mix(refracted, rim_tint * 0.95, alpha_shape * 0.08 * fade);
	ALPHA = clamp(alpha_shape * fade, 0.0, 0.82);
	if (ALPHA < 0.015) discard;
}
