shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, depth_draw_never;

// Extrude in output pixels, not in world units. Fade to the original
// silhouette before the extra pass is detached by StarPose.
void vertex() {
	vec4 clip = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX,1.));
	vec3 n = MODELVIEW_NORMAL_MATRIX * NORMAL;
	float dist = length(MODELVIEW_MATRIX[3].xyz);
	float taper = mix(0.84,1.12,clamp(1.-abs(n.y)*.55,0.,1.));
	float width = taper*mix(1.16,.78,smoothstep(2.,7.,dist))*(1.-smoothstep(7.,10.5,dist));
	clip.xy += n.xy * (2.*width*clip.w/VIEWPORT_SIZE) / max(.32,length(n.xy));
	POSITION = clip;
}

void fragment() {
	vec3 pigment = COLOR.rgb;
	ALBEDO = vec3(.010,.008,.032)+pigment*vec3(.15,.16,.25);
	// A transparent contour never contributes a second shadow or depth pass.
	ALPHA = .85;
}
