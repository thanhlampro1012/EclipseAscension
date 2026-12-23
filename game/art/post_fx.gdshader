shader_type canvas_item;

// Wave-4A (Direction M) Lightweight Anime Post-Process Overlay (rendered strictly beneath HUD!)
// - Chromatic Aberration radial pulse on Parry / Ult / Elemental Reaction / Finisher
// - Kinetic Anime Radial Speedlines along screen edges on Dash / Quick-Swap / Air Plunge
// - Smooth Photo-Mode & Ult Close-Up Depth-of-Field peripheral blur keeping center hero crisp

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float chromatic = 0.0;
uniform float speedlines = 0.0;
uniform vec3 speed_tint = vec3(0.42, 0.92, 1.0);
uniform float dof_strength = 0.0;
uniform float flash_tint = 0.0;
uniform vec3 flash_col = vec3(1.0, 0.85, 0.55);
uniform float matrix_mode = 0.0;
uniform float impact_frame = 0.0;
uniform vec3 impact_tint = vec3(1.0, 0.94, 0.82);

float hash11(float p) {
	p = fract(p * 0.1031);
	p *= p + 33.33;
	p *= p + p;
	return fract(p);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 centered = uv - vec2(0.5);
	float dist = length(centered);
	vec2 dir = dist > 0.0001 ? centered / dist : vec2(0.0);

	// 1. Peripheral Depth-of-Field Blur (Photo Mode 360° & Ult Close-Up)
	vec3 col = texture(screen_tex, uv).rgb;
	if (dof_strength > 0.01) {
		float blur_mask = smoothstep(0.24, 0.62, dist) * dof_strength;
		if (blur_mask > 0.005) {
			vec2 step_px = SCREEN_PIXEL_SIZE * (3.8 * blur_mask);
			vec3 acc = col * 0.24;
			acc += texture(screen_tex, uv + vec2(step_px.x, 0.0)).rgb * 0.12;
			acc += texture(screen_tex, uv - vec2(step_px.x, 0.0)).rgb * 0.12;
			acc += texture(screen_tex, uv + vec2(0.0, step_px.y)).rgb * 0.12;
			acc += texture(screen_tex, uv - vec2(0.0, step_px.y)).rgb * 0.12;
			acc += texture(screen_tex, uv + vec2(step_px.x, step_px.y) * 0.85).rgb * 0.07;
			acc += texture(screen_tex, uv + vec2(-step_px.x, step_px.y) * 0.85).rgb * 0.07;
			acc += texture(screen_tex, uv + vec2(step_px.x, -step_px.y) * 0.85).rgb * 0.07;
			acc += texture(screen_tex, uv + vec2(-step_px.x, -step_px.y) * 0.85).rgb * 0.07;
			col = mix(col, acc, clamp(blur_mask * 0.92, 0.0, 0.92));
			// Soft cinema lens vignette around DoF edges
			col *= 1.0 - smoothstep(0.42, 0.82, dist) * 0.22 * dof_strength;
		}
	}

	// 2. Radial Chromatic Aberration Split on Heavy Impact / Parry / Ult
	if (chromatic > 0.005) {
		float ca_amt = chromatic * 0.007 * smoothstep(0.08, 0.72, dist);
		float r_ch = texture(screen_tex, uv + dir * ca_amt).r;
		float b_ch = texture(screen_tex, uv - dir * ca_amt).b;
		col.r = mix(col.r, r_ch, clamp(chromatic * 1.1, 0.0, 1.0));
		col.b = mix(col.b, b_ch, clamp(chromatic * 1.1, 0.0, 1.0));
	}

	// 3. Kinetic Manga / Anime Radial Speedlines on Dash / Quick-Swap / Plunge
	if (speedlines > 0.01) {
		float ang = atan(centered.y, centered.x);
		float sector = floor((ang + 3.14159265) * 28.0);
		float jitter = hash11(sector + floor(TIME * 22.0) * 19.3);
		float ray_pos = fract((ang + 3.14159265) * 28.0);
		float sharp_line = 1.0 - smoothstep(0.06, 0.26, abs(ray_pos - 0.5));
		float radial_gate = smoothstep(0.30 + 0.14 * jitter, 0.68, dist);
		float streak = sharp_line * radial_gate * step(0.46, jitter) * speedlines;
		vec3 line_rgb = mix(vec3(0.96, 0.98, 1.0), speed_tint, 0.55);
		col = mix(col, line_rgb, clamp(streak * 0.40, 0.0, 0.46));
	}

	// 4. Subtle Rim Flash Tint & Matrix Witch-Time Peripheral Violet-Cyan Wash
	if (flash_tint > 0.005) {
		float rim_f = smoothstep(0.28, 0.75, dist) * flash_tint;
		col += flash_col * rim_f * 0.32;
	}
	if (matrix_mode > 0.01) {
		float edge_m = smoothstep(0.22, 0.76, dist) * matrix_mode;
		float lum = dot(col, vec3(0.299, 0.587, 0.114));
		vec3 cool_m = mix(col, vec3(lum * 0.58, lum * 0.82, lum * 1.25), 0.52 * edge_m);
		cool_m += vec3(0.18, 0.08, 0.38) * edge_m * 0.55;
		col = cool_m;
	}

	// 5. Wave-12D: Crisp 1-2 Frame Graphic-Anime Impact Contrast Beat (zero full whiteout!)
	if (impact_frame > 0.01) {
		float lum_i = dot(col, vec3(0.299, 0.587, 0.114));
		float center_keep = smoothstep(0.16, 0.62, dist);
		// Deepen shadows toward ink-indigo and punch mid-tone contrast for peak kinetic snap
		vec3 inked = mix(vec3(0.03, 0.02, 0.08), impact_tint * 1.18, smoothstep(0.18, 0.68, lum_i));
		float blend_i = impact_frame * mix(0.10, 0.48, center_keep);
		col = mix(col, inked, clamp(blend_i, 0.0, 0.68));
		float rim_i = smoothstep(0.36, 0.84, dist) * impact_frame * 0.24;
		col += impact_tint * rim_i;
	}

	// Wave-11D: Soft cinematic edge vignette active only when post_fx overlay itself is active
	float vig = 1.0 - smoothstep(0.45, 0.88, dist) * 0.16;
	COLOR = vec4(col * vig, 1.0);
}
