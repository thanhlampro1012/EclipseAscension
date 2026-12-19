shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_inverted;

// Forward+ depth. Suppress shallow self-occlusion from the coat and pauldrons.
uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
void fragment() {
	float depth = textureLod(scene_depth, SCREEN_UV, 0.0).r;
	vec4 surface = INV_PROJECTION_MATRIX * vec4(SCREEN_UV*2.0-1.0, depth, 1.0);
	float behind = surface.z/surface.w - VERTEX.z;
	float visible = smoothstep(0.60, 1.0, behind);
	float rim = smoothstep(0.41, 0.89, 1.0-abs(dot(normalize(NORMAL),VIEW)));
	ALBEDO = mix(vec3(0.011,0.15,0.29), vec3(0.14,1.02,1.43), rim);
	ALPHA = visible * (0.43+0.39*rim);
}
