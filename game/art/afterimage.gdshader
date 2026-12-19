shader_type spatial;
render_mode blend_add, depth_draw_never, cull_back, unshaded;

// Wave-2 True VRM Skeletal Ghost Afterimage Fresnel Shader!
uniform vec3 tint_color = vec3(0.32, 0.92, 1.0);
uniform float fade = 0.85;

void fragment() {
	float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float rim = pow(1.0 - ndotv, 2.15);
	float body = 0.14 + 0.86 * rim;
	ALBEDO = tint_color * (0.75 + 1.45 * rim);
	ALPHA = clamp(body * fade, 0.0, 0.92);
}
