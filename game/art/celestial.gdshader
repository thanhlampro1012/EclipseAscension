shader_type sky;

float hash(vec2 p) {
	vec3 h = fract(p.xyx * vec3(0.1031, 0.11369, 0.13787));
	h += dot(h, h.yzx + 19.19);
	return fract((h.x + h.y) * h.z);
}
float mist(vec2 p) {
	vec2 i=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}

float clouds(vec2 p) {
	return mist(p) * 0.54 + mist(p * 2.14) * 0.26 + mist(p * 4.52) * 0.13 + mist(p * 9.6) * 0.07;
}

void sky() {
	vec3 d = normalize(EYEDIR);
	vec3 sun = normalize(vec3(-0.365, 0.145, -1.0));
	float r = length(d - sun);
	float dawn = exp(-r * 2.7);
	float h = d.y;
	vec3 horizon = mix(vec3(0.24, 0.15, 0.28), vec3(1.38, 0.50, 0.17), dawn);
	vec3 dusk = mix(vec3(0.026, 0.049, 0.145), vec3(0.24, 0.054, 0.14), dawn);
	vec3 col = mix(horizon, dusk, smoothstep(-0.035, 0.21, h));
	col = mix(col, vec3(0.004, 0.009, 0.044), smoothstep(0.21, 0.63, h));
	if (h > 0.04) {
		vec2 stars = (d.xz / (1.3 + h)) * 430.0;
		float spark = smoothstep(0.995, 1.0, hash(floor(stars)));
		col += spark * (1.0 - smoothstep(0.0, 0.46, length(fract(stars) - 0.5))) * smoothstep(0.04, 0.3, h);
	}
	// The bank transition spans +/-0.13 with at most 0.15 of noise displacement.
	if (h > -0.28 && h < 0.5) {
		vec2 p = vec2(d.x - d.z * 0.62, h * 3.8 + d.z * 0.46);
		float vapour = clouds(p * 4.6);
		float streak = smoothstep(0.53, 0.71, vapour) * (1.0 - smoothstep(0.18, 0.5, h));
		col = mix(col, vec3(0.22, 0.135, 0.24) + dawn * vec3(1.0, 0.32, 0.12), streak * 0.72);
	}
	if (h < 0.28) {
		float cloud = clouds(d.xz * 1.8 / max(0.10, 0.145 - h));
		float bank = 1.0 - smoothstep(-0.13, 0.13, h + (0.5 - cloud) * 0.3);
		vec3 sea = mix(vec3(0.028, 0.042, 0.111), horizon + vec3(0.16, 0.08, 0.04), smoothstep(0.18, 0.85, cloud + h * 0.23));
		col = mix(col, sea, bank);
	}
	// Broken radial corona and a single bright bead on the eclipsed limb.
	if (r < 0.85) {
		vec2 radial = normalize(vec2(dot(d, normalize(vec3(1.0, 0.0, -0.365))), h - sun.y) + vec2(0.00001));
		float halo = abs(r - 0.123);
		float rays = mist(radial * 21.0) * 0.62 + mist(radial * 83.0) * 0.38;
		float bead = pow(max(0.0, dot(radial, vec2(0.8, -0.6))), 90.0);
		col += vec3(1.52, 0.39, 0.09) * exp(-halo * (30.0 - 14.0 * rays)) * (0.27 + rays);
		col += vec3(5.5, 2.75, 0.64) * (exp(-halo * 312.0) + bead * exp(-halo * 52.0));
		col = mix(vec3(0.008, 0.006, 0.030) + vec3(0.075, 0.02, 0.008) * pow(min(r / 0.123, 1.0), 12.0), col, smoothstep(0.12, 0.123, r));
	}
	COLOR = col;
}
