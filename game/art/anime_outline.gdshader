shader_type spatial;
render_mode cull_front, unshaded, depth_draw_opaque;

// Distance-Adaptive Albedo-Tinted Anime Ink Outline (Honkai / Genshin / Guilty Gear style)
// Automatically tints ink lines to a dark saturated hue of the underlying albedo texture!

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform bool has_albedo_tex = false;
uniform vec4 albedo_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform bool use_alpha_scissor = false;
uniform float alpha_scissor_threshold = 0.42;

uniform float outline_width = 1.0;
uniform vec3 outline_tint : source_color = vec3(0.18, 0.14, 0.24);
uniform bool is_face = false;

void vertex() {
	vec3 world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float cam_dist = length(CAMERA_POSITION_WORLD - world_pos);
	float base_px = is_face ? 0.00125 : 0.00215;
	float push = clamp(cam_dist * base_px, 0.0009, 0.0075) * outline_width;
	VERTEX += normalize(NORMAL) * push;
}

void fragment() {
	vec4 tex = has_albedo_tex ? texture(albedo_tex, UV) : vec4(1.0);
	vec4 base = tex * albedo_color;
	if (use_alpha_scissor && base.a < alpha_scissor_threshold) {
		discard;
	}
	// Rich colored ink line instead of muddy harsh black
	vec3 ink = base.rgb * 0.26 * (vec3(0.55) + outline_tint * 1.45);
	ALBEDO = clamp(ink, vec3(0.012, 0.010, 0.022), vec3(0.32, 0.28, 0.36));
}
