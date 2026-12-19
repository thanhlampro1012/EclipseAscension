// Four neighbouring samples share the same hash across tile boundaries.
float glaze_noise(vec2 uv) {
	vec2 cell = floor(uv);
	vec2 t = smoothstep(vec2(0.0), vec2(1.0), fract(uv));
	vec4 h = fract(dot(cell, vec2(0.1031, 0.1733)) + vec4(0.0, 0.1031, 0.1733, 0.2764));
	h = fract(h * (h + 19.19) * (h + 7.31));
	return mix(mix(h.x, h.y, t.x), mix(h.z, h.w, t.x), t.y);
}
