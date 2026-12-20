shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;

// AAA 3D Anime Cel-Toon Shader (Honkai: Star Rail / Genshin Impact / Wuthering Waves grade)
// Automatically preserves real hand-painted Albedo, Normal, ORM, Alpha-Scissor & Emission
// from any imported VRoid (.vrm), Mixamo/Blender (.glb), or Sketchfab anime character!

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform bool has_albedo_tex = false;
uniform vec4 albedo_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform bool has_normal_tex = false;
uniform float normal_scale = 0.85;

uniform sampler2D detail_normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform bool has_detail_normal = false;
uniform float detail_normal_scale = 0.35;
uniform float detail_uv_scale = 6.0;

uniform sampler2D emission_tex : source_color, hint_default_black, filter_linear_mipmap, repeat_enable;
uniform bool has_emission_tex = false;
uniform vec3 emission_color : source_color = vec3(0.0);
uniform float emission_energy = 1.0;

uniform bool use_alpha_scissor = false;
uniform float alpha_scissor_threshold = 0.42;

// 0 = Cloth/Default, 1 = Anime Skin/Face, 2 = Anime Hair, 3 = Anime Eyes, 4 = Metal/Armor
uniform int surface_kind = 0;
// 0 = Honkai/Genshin Cel-Toon, 1 = Wuthering Cinematic, 2 = Dark Fantasy Rim
uniform int style_preset = 0;

uniform float roughness_val = 0.58;
uniform float metallic_val = 0.0;
uniform float rim_strength = 0.78;
uniform float angel_ring_strength = 0.68;
uniform vec3 shadow_tint = vec3(0.56, 0.50, 0.74);
uniform float aura_glow = 0.0;
uniform vec3 aura_color = vec3(0.32, 0.88, 1.0);
uniform float flash_amount = 0.0;
uniform vec3 tint_override = vec3(1.0, 1.0, 1.0);
// Wave-9A: Dark-Fantasy cloth grading for VRoid heroes (tames bright school-shirt whites into deep eclipse attire!)
uniform float dark_fantasy_cloth = 0.0;

varying vec3 v_bitangent;
varying vec3 v_local_pos;

void vertex() {
	v_local_pos = VERTEX;
	v_bitangent = normalize((MODELVIEW_MATRIX * vec4(BINORMAL, 0.0)).xyz);
}

void fragment() {
	vec4 tex = has_albedo_tex ? texture(albedo_tex, UV) : vec4(1.0);
	vec4 base_rgba = tex * albedo_color;
	if (use_alpha_scissor && base_rgba.a < alpha_scissor_threshold) {
		discard;
	}
	vec3 col = base_rgba.rgb * tint_override;
	// Reserve specular/bloom headroom on pale anime skin & silver hair so they NEVER blow out neon-white!
	if (surface_kind == 1) {
		col *= 0.64;
		// Wave-10D: Catch white/cool-grey sleeves baked onto VRM skin atlas below the neck while preserving warm peach skin!
		if (dark_fantasy_cloth > 0.01 && v_local_pos.y < 1.38) {
			float sat_c = max(col.r, max(col.g, col.b)) - min(col.r, min(col.g, col.b));
			float lum_c = dot(col, vec3(0.299, 0.587, 0.114));
			if (sat_c < 0.075 && (col.r - col.b) < 0.035 && lum_c > 0.44) {
				// Wave-11B: Rich charcoal-indigo cloth with preserved fold contrast (no crushed flat black or pale grey!)
				vec3 graded_sleeve = mix(vec3(0.042, 0.048, 0.078), vec3(0.095, 0.108, 0.155), smoothstep(0.46, 0.88, lum_c));
				col = mix(col, graded_sleeve, dark_fantasy_cloth * smoothstep(0.42, 0.60, lum_c));
			}
		}
	} else if (surface_kind == 2) {
		col *= 0.76;
	} else if (surface_kind == 0) {
		col *= 0.88;
		if (dark_fantasy_cloth > 0.01) {
			float lum = dot(col, vec3(0.299, 0.587, 0.114));
			vec3 charcoal_indigo = mix(col * 0.44, vec3(0.095, 0.112, 0.175), smoothstep(0.22, 0.68, lum));
			// Retain ~28% original hue/fold detail so cloth never collapses to a flat silhouette
			charcoal_indigo = mix(charcoal_indigo, col * 0.72, 0.28);
			col = mix(col, charcoal_indigo, dark_fantasy_cloth * 0.88);
		}
	}
	if (flash_amount > 0.001) {
		col = mix(col, vec3(1.15, 0.96, 1.04), clamp(flash_amount, 0.0, 0.82));
	}
	if (has_normal_tex && has_detail_normal && (surface_kind == 0 || surface_kind == 4)) {
		vec3 base_n = texture(normal_tex, UV).rgb * 2.0 - 1.0;
		vec3 det_n = texture(detail_normal_tex, UV * detail_uv_scale).rgb * 2.0 - 1.0;
		vec3 blended_n = normalize(vec3(base_n.xy * normal_scale + det_n.xy * detail_normal_scale, max(0.25, base_n.z)));
		NORMAL_MAP = blended_n * 0.5 + 0.5;
		NORMAL_MAP_DEPTH = 1.0;
	} else if (has_normal_tex) {
		NORMAL_MAP = texture(normal_tex, UV).rgb;
		NORMAL_MAP_DEPTH = (surface_kind == 1) ? normal_scale * 0.35 : normal_scale;
	} else if (has_detail_normal && (surface_kind == 0 || surface_kind == 4)) {
		NORMAL_MAP = texture(detail_normal_tex, UV * detail_uv_scale).rgb;
		NORMAL_MAP_DEPTH = detail_normal_scale;
	}
	ALBEDO = col;
	ROUGHNESS = (surface_kind == 1) ? 0.76 : ((surface_kind == 2) ? 0.38 : ((surface_kind == 4) ? min(roughness_val, 0.30) : roughness_val));
	METALLIC = (surface_kind == 4) ? max(metallic_val, 0.45) : metallic_val * 0.25;

	vec3 em = vec3(0.0);
	if (has_emission_tex) {
		em += texture(emission_tex, UV).rgb * emission_energy;
	} else if (emission_energy > 0.001 && length(emission_color) > 0.001) {
		em += emission_color * emission_energy;
	}
	if (surface_kind == 3) {
		// Keep luminous anime eyes crisp & vivid with gentle lower-iris bounce even under heavy eclipse backlight
		em += col * 0.24;
	}
	if (aura_glow > 0.001) {
		float fres = pow(clamp(1.0 - abs(dot(NORMAL, VIEW)), 0.0, 1.0), 2.8);
		em += aura_color * fres * aura_glow * 0.95;
	}
	EMISSION = em;
}

void light() {
	vec3 flux = LIGHT_COLOR * (ATTENUATION / PI);
	// Spherical View-Blended Anime Face Normal Smoothing (Genshin/Honkai technique: silky face shading, zero harsh nose creases!)
	vec3 eff_n = (surface_kind == 1) ? normalize(mix(NORMAL, normalize(NORMAL + VIEW * 0.55), 0.42)) : NORMAL;
	float nl = dot(eff_n, LIGHT);
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 h = normalize(LIGHT + VIEW);
	float nh = max(0.0, dot(NORMAL, h));

	float ramp_center = (style_preset == 0) ? 0.06 : ((style_preset == 1) ? 0.02 : -0.04);
	float ramp_soft = (style_preset == 0) ? 0.055 : ((style_preset == 1) ? 0.14 : 0.19);
	if (surface_kind == 1) {
		// Soft anime face/skin shading — eliminates ugly harsh nose/cheek shadows
		ramp_center = -0.14;
		ramp_soft = (style_preset == 0) ? 0.16 : 0.22;
	} else if (surface_kind == 3) {
		ramp_center = -0.35;
		ramp_soft = 0.26;
	}

	float cel = smoothstep(ramp_center - ramp_soft, ramp_center + ramp_soft, nl);
	float mid_band = smoothstep(ramp_center - 0.36, ramp_center - 0.08, nl);
	float sss_band = mid_band * (1.0 - cel);

	vec3 shade_col = shadow_tint;
	vec3 sss_col = vec3(0.18, 0.09, 0.16);
	if (surface_kind == 1) {
		// Warm peach-coral skin shadow (Honkai / Genshin face standard)
		shade_col = vec3(0.82, 0.62, 0.64);
		sss_col = vec3(0.32, 0.12, 0.11);
	} else if (surface_kind == 2) {
		shade_col = mix(shadow_tint, vec3(0.58, 0.54, 0.78), 0.45);
		sss_col = vec3(0.16, 0.11, 0.24);
	} else if (surface_kind == 3) {
		shade_col = vec3(0.84, 0.86, 0.94);
		sss_col = vec3(0.06, 0.06, 0.10);
	} else if (style_preset == 2) {
		shade_col = vec3(0.36, 0.34, 0.50);
	}

	vec3 lit_ramp = mix(shade_col, vec3(1.02, 1.00, 0.99), cel) + sss_col * sss_band * 0.48;
	float dir_w = LIGHT_IS_DIRECTIONAL ? 0.66 : 0.44 * smoothstep(-0.35, 0.55, nl);
	DIFFUSE_LIGHT += min(flux * dir_w, vec3(0.96)) * ALBEDO * lit_ramp;

	// Specular: Anime Hair Angel-Ring, Satin Cloth Sheen, or Crisp Metal Cut
	vec3 spec = vec3(0.0);
	if (surface_kind == 2 && angel_ring_strength > 0.01) {
		float b_dot = dot(normalize(v_bitangent), h);
		float ring1 = 1.0 - smoothstep(0.04, 0.15, abs(b_dot - 0.14));
		float ring2 = 1.0 - smoothstep(0.08, 0.24, abs(b_dot + 0.12));
		float mask_h = smoothstep(-0.15, 0.45, nl) * smoothstep(0.12, 0.85, nv);
		spec += mix(ALBEDO, vec3(1.0, 0.98, 1.0), 0.62) * (ring1 * 0.52 + ring2 * 0.22) * angel_ring_strength * mask_h;
	} else if (surface_kind == 4) {
		float step_spec = smoothstep(0.80, 0.92, nh) * 0.75 + pow(nh, 28.0) * 0.45;
		spec += mix(vec3(0.85, 0.92, 1.0), ALBEDO * 1.25, 0.35) * step_spec * cel;
	} else if (surface_kind == 3) {
		// Wave-16C: Dual-catchlight anime eye sparkle (tight primary glint + subtle secondary gleam)
		float eye_glint = smoothstep(0.92, 0.985, nh) * 0.78 + smoothstep(0.76, 0.88, nh) * 0.16;
		spec += vec3(1.0, 0.99, 1.0) * eye_glint;
	} else if (surface_kind == 0) {
		spec += mix(vec3(0.76, 0.84, 1.0), ALBEDO * 1.45, 0.42) * pow(nh, 16.0) * 0.28 * cel;
	}

	// Crisp Anime Backlit Rim Light (separates silhouette from dark arenas cleanly)
	if (LIGHT_IS_DIRECTIONAL && rim_strength > 0.01) {
		float rim_pow = (surface_kind == 1) ? 0.65 : ((surface_kind == 4) ? 0.40 : 0.43);
		float rim_mask = smoothstep(rim_pow, 0.86, 1.0 - nv) * smoothstep(-0.34, 0.40, nl);
		float back_bias = mix(0.45, 1.28, 1.0 - smoothstep(-0.8, 0.25, dot(VIEW, LIGHT)));
		vec3 warm_rim = (style_preset == 2) ? vec3(1.0, 0.92, 0.84) : vec3(0.88, 0.95, 1.0);
		vec3 rim_col = (surface_kind == 1) ? vec3(1.0, 0.86, 0.79) : mix(warm_rim, ALBEDO * 1.45, 0.30);
		float kind_boost = (surface_kind == 4) ? 1.32 : ((surface_kind == 0) ? 1.18 : 1.04);
		spec += rim_col * rim_mask * back_bias * rim_strength * kind_boost * ((style_preset == 2) ? 1.24 : 0.88);
	}

	vec3 hi = flux * spec;
	SPECULAR_LIGHT += hi / (1.0 + hi * 0.95);
}
