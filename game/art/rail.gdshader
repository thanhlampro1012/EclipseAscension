shader_type spatial;
render_mode unshaded;

// Local X spans the width of the unit box, independent of attack length.
varying float across;

void vertex() {
	across = VERTEX.x;
}

void fragment() {
	float edge = smoothstep(0.18, 0.28, abs(across));
	ALBEDO = mix(vec3(2.2, 0.25, 0.045), vec3(0.018, 0.005, 0.023), edge);
}
