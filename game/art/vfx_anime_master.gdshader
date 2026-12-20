shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

// Wave-12 Master Stylized Anime VFX Shader (UV-Scrolling + Flow Warp + Erosion + Soft Depth + Fresnel + 3-Band Cel-HDR Ramp).
// Modes: 0=Fire, 1=Frost, 2=Lightning, 3=Hydro, 4=Slash/Void

uniform sampler2D main_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D depth_tex : hint_depth_texture, filter_linear_mipmap;

uniform int mode = 0;
uniform float progress : hint_range(0.0, 1.0) = 0.25;
uniform vec2 uv_scale = vec2(1.0, 1.0);
uniform vec2 scroll_vel = vec2(0.0, -1.6);
uniform float flow_strength = 0.14;
uniform float erosion_power = 0.85;
uniform float soft_depth_fade = 0.65;
uniform float fresnel_power = 1.6;
uniform float rim_boost = 0.45;
uniform vec3 core_col = vec3(1.85, 1.62, 1.10);
uniform vec3 mid_col = vec3(1.25, 0.34, 0.08);
uniform vec3 dark_col = vec3(0.08, 0.03, 0.06);
uniform float opacity = 0.94;
uniform float sweep_head = 1.0;
uniform float radial_fade = 0.0;

void fragment() {
	float t_prog = clamp(progress, 0.0, 1.0);
	vec2 base_uv = UV * uv_scale;

	// 1. Living Flow Warp driven by tileable erosion noise pack (R=Voronoi, G=fBm, B=streaks)
	vec2 flow_uv = base_uv * 0.85 + scroll_vel * (TIME * 0.42);
	vec3 n_flow = texture(noise_tex, flow_uv).rgb;
	vec2 warp = (n_flow.gb - 0.5) * flow_strength;
	vec2 uv1 = base_uv + scroll_vel * TIME + warp;

	vec4 tex1 = texture(main_tex, uv1);
	float energy = 0.0;
	float core_mask = 0.0;
	float dark_mask = 0.0;
	float raw_a = tex1.a;
	float edge_mask = 1.0;

	if (mode == 0) {
		// FIRE: Counter-scrolling crisp flame tongues with clear negative space & dark soot depth (zero whiteout vase!)
		vec2 uv2 = base_uv * vec2(1.35, 1.15) + vec2(-scroll_vel.x * 0.6, scroll_vel.y * 1.42) * TIME - warp * 0.72;
		vec4 tex2 = texture(main_tex, uv2);
		float licks = max(tex1.g * 0.88, tex2.g * 0.66);
		core_mask = smoothstep(0.56, 0.92, max(tex1.r, tex2.r * 0.78)) * (0.45 + 0.55 * (1.0 - UV.y));
		dark_mask = smoothstep(0.18, 0.62, tex1.b * 0.85 + tex2.b * 0.45) * (1.0 - core_mask * 0.65);
		energy = clamp(licks * 0.98 + core_mask * 0.36, 0.0, 1.0);
		raw_a = smoothstep(0.28, 0.72, tex1.a * 0.66 + tex2.a * 0.48) * (1.0 - UV.y * 0.38);
		edge_mask = smoothstep(0.0, 0.14, UV.y) * (1.0 - smoothstep(0.58, 0.98, UV.y));
	} else if (mode == 1) {
		// FROST / CRYO MIST: Soft swirling cold fog & crisp icy rim facets
		vec2 uv2 = base_uv * 1.25 - scroll_vel * (TIME * 0.55) + warp * 0.8;
		vec4 tex2 = texture(main_tex, uv2);
		float swirl = mix(tex1.g, tex2.r, 0.42);
		core_mask = smoothstep(0.45, 0.86, max(tex1.r, tex2.r) * 0.85 + n_flow.b * 0.25);
		dark_mask = (1.0 - swirl) * 0.35;
		energy = clamp(swirl * 0.88 + core_mask * 0.40, 0.0, 1.0);
		raw_a = clamp(mix(tex1.a, tex2.a, 0.42) * (0.65 + 0.35 * n_flow.g), 0.0, 1.0);
		edge_mask = smoothstep(0.0, 0.18, UV.y) * (1.0 - smoothstep(0.62, 1.0, UV.y));
	} else if (mode == 2) {
		// LIGHTNING: Snappy frame-jittered multi-strand forked ribbon with crisp dark plasma border
		float snap = floor(TIME * 24.0) * 0.173;
		vec2 uv_l = vec2(UV.x * uv_scale.x + scroll_vel.x * TIME * 0.45 + snap, UV.y);
		uv_l.y += (n_flow.g - 0.5) * flow_strength * 0.45;
		vec4 tex_l = texture(main_tex, uv_l);
		float flick = 0.72 + 0.28 * sin(TIME * 52.0 + tex_l.b * 12.0);
		core_mask = smoothstep(0.28, 0.78, tex_l.r) * flick;
		energy = smoothstep(0.14, 0.68, tex_l.g) * flick;
		dark_mask = smoothstep(0.05, 0.32, tex_l.g) * (1.0 - core_mask);
		raw_a = tex_l.a * flick;
		edge_mask = smoothstep(0.02, 0.12, UV.y) * (1.0 - smoothstep(0.88, 0.98, UV.y));
	} else if (mode == 3) {
		// HYDRO / WIND: Crystal-clear glassy ocean sphere with vivid Fresnel rim & crisp seafoam crests (never milky!)
		vec2 uv2 = base_uv * vec2(1.4, 1.15) + vec2(-scroll_vel.x * 0.72, scroll_vel.y * 0.85) * TIME - warp * 0.85;
		vec4 tex2 = texture(main_tex, uv2);
		float foam = smoothstep(0.46, 0.86, max(tex1.r, tex2.r * 0.76));
		float currents = mix(tex1.g, tex2.g, 0.50);
		float caustic = max(tex1.b, tex2.b * 0.75);
		core_mask = smoothstep(0.42, 0.88, foam + caustic * 0.18);
		energy = clamp(currents * 0.72 + caustic * 0.34 + foam * 0.48, 0.0, 1.0);
		dark_mask = (1.0 - currents) * 0.55;
		raw_a = clamp(0.14 + currents * 0.24 + foam * 0.74, 0.0, 0.92);
		edge_mask = smoothstep(0.0, 0.14, UV.y) * (1.0 - smoothstep(0.76, 1.0, UV.y));
	} else {
		// SLASH / VOID / TRAVEL: Calligraphic swept blade stroke dissolving cleanly along U
		vec2 uv_s = vec2(clamp(UV.x * uv_scale.x, 0.0, 1.0), clamp(UV.y * uv_scale.y, 0.0, 1.0));
		uv_s.x += scroll_vel.x * t_prog * 0.12;
		vec4 tex_s = texture(main_tex, clamp(uv_s, vec2(0.002), vec2(0.998)));
		float lead_cut = 1.0 - smoothstep(max(0.08, sweep_head - 0.18), max(0.10, sweep_head + 0.04), UV.x);
		float tail_cut = smoothstep(max(0.0, t_prog * 0.82 - 0.20), max(0.04, t_prog * 0.82 + 0.08), UV.x);
		core_mask = smoothstep(0.24, 0.74, tex_s.r);
		energy = smoothstep(0.12, 0.68, tex_s.g + tex_s.r * 0.35);
		dark_mask = smoothstep(0.12, 0.56, tex_s.b);
		raw_a = tex_s.a * lead_cut * tail_cut;
		edge_mask = smoothstep(0.01, 0.06, UV.y) * (1.0 - smoothstep(0.95, 1.0, UV.y));
	}

	// 2. Organic Lifetime Alpha Erosion (jagged anime dissipation instead of flat fade)
	float erode_sample = mix(n_flow.r, n_flow.g, (mode == 1 || mode == 3) ? 0.65 : 0.35);
	float in_env = smoothstep(0.0, (mode == 2 || mode == 4) ? 0.06 : 0.14, t_prog);
	float out_thresh = smoothstep(0.30, 0.98, t_prog) * erosion_power;
	float erode_mask = smoothstep(out_thresh, out_thresh + 0.26, raw_a * 0.78 + erode_sample * 0.42);
	float fade_tail = 1.0 - smoothstep(0.76, 1.0, t_prog);

	// 3. Soft Depth Fade against real PBR floor stones & boss geometry
	float depth_fade = 1.0;
	if (soft_depth_fade > 0.01) {
		float raw_d = texture(depth_tex, SCREEN_UV).r;
		vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, raw_d);
		vec4 view_scene = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
		view_scene.xyz /= max(0.0001, view_scene.w);
		float scene_z = -view_scene.z;
		float frag_z = -VERTEX.z;
		depth_fade = smoothstep(0.0, soft_depth_fade, scene_z - frag_z);
	}

	// 4. Fresnel Rim for luminous translucent anime shells + optional radial disc feather (zero square corners!)
	if (radial_fade > 0.01) {
		float rad_d = length(UV - vec2(0.5)) * 2.0;
		float rad_m = 1.0 - smoothstep(0.42, 0.96, rad_d + (n_flow.g - 0.5) * 0.16);
		edge_mask = mix(edge_mask, rad_m, radial_fade);
	}
	float ndotv = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float fresnel = pow(clamp(1.0 - ndotv, 0.0, 1.0), max(0.4, fresnel_power));
	if (mode == 1 || mode == 3) {
		raw_a = clamp(raw_a + fresnel * rim_boost * 0.65, 0.0, 1.0);
	}

	float alpha = clamp(raw_a * edge_mask * erode_mask * in_env * fade_tail * opacity * depth_fade, 0.0, 0.94);
	if (alpha < 0.015) discard;

	// 5. Controlled 3-Band Stylized Anime Cel-HDR Ramp (rich dark depth, vivid mid, crisp non-whiteout core)
	vec3 col = mix(dark_col, mid_col, smoothstep(0.10, 0.60, energy));
	col = mix(col, core_col, smoothstep(0.32, 0.86, core_mask));
	if (mode == 1 || mode == 3) {
		col += core_col * fresnel * rim_boost * 0.36;
	} else if (mode == 0) {
		col = mix(col, dark_col, clamp(fresnel * 0.24 + dark_mask * 0.44, 0.0, 0.68));
	} else if (mode == 4) {
		col = mix(col, dark_col, clamp(dark_mask * 0.52 * (1.0 - core_mask), 0.0, 0.72));
	}

	// Cap peak HDR tightly so colors stay intensely saturated instead of bleaching to cream-white!
	ALBEDO = min(col, vec3(1.62));
	ALPHA = alpha;
}
