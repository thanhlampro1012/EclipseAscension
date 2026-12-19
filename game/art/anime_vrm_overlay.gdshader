shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;

// Soft alpha-blended VRM Face Overlay Shader (Eyeline, Eyelash, Brow, EyeHighlight, EyeExtra)
// Preserves VRoid Studio's crisp hand-drawn lashes, brows & luminous anime eye catchlights cleanly!

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform bool has_albedo_tex = false;
uniform vec4 albedo_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float brightness_mul = 0.88;
uniform float flash_amount = 0.0;

void fragment() {
	vec4 tex = has_albedo_tex ? texture(albedo_tex, UV) : vec4(1.0);
	vec4 base_rgba = tex * albedo_color;
	if (base_rgba.a < 0.02) {
		discard;
	}
	vec3 col = base_rgba.rgb * brightness_mul;
	if (flash_amount > 0.001) {
		col = mix(col, vec3(1.15, 0.96, 1.04), clamp(flash_amount, 0.0, 0.80));
	}
	ALBEDO = col;
	ALPHA = clamp(base_rgba.a, 0.0, 1.0);
}
