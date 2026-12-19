shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

// Sweeping 3D anime silk-cloud ribbons & astral starlight converging toward Warden (Ảnh 5 Poster Frame).
uniform float charge;
uniform float release;
uniform bool ultimate;
uniform bool twin;
varying float glow;
varying vec3 dye;

void vertex() {
	float band = floor(VERTEX.y / 0.6 + 0.5);
	float layer = floor(band * 0.5);
	float u = UV.x;
	float sweep_mult = ultimate ? 1.28 : 1.0;
	float arc = u * (3.35 + 0.36 * layer) * sweep_mult + charge * 4.1 + release * 2.2;
	float angle = band * PI + layer * 0.92 + (twin ? -arc : arc);
	// Wide graceful outer sweep during Q charge that spirals inward toward the raised sword at tick 17.
	float outer_span = ultimate ? mix(2.35, 0.78, pow(charge, 0.85)) : mix(1.67, 0.83, charge);
	float radius = outer_span + (ultimate ? 0.82 : 0.49) * (1.0 - u) + release * 1.12 + layer * 0.24;
	float height = (ultimate ? 0.16 : 0.20) + u * ((ultimate ? 1.32 : 0.86) + 0.38 * layer) * charge + layer * 0.22 + release * 0.42;
	float width = sin(PI * u) * ((ultimate ? 0.22 : 0.13) - 0.032 * layer) * (1.0 + 0.35 * charge);
	VERTEX = vec3(cos(angle) * radius, height + (UV.y - 0.5) * width, sin(angle) * radius - release * 0.48);
	float active_band = float(ultimate || layer < (twin ? 2.0 : 1.0));
	glow = active_band * smoothstep(0.0, 0.32, charge) * (1.0 - smoothstep(0.0, 1.0, release));
	vec3 ice = twin ? vec3(0.66, 0.34, 1.15) : vec3(0.18, 0.76, 1.25);
	vec3 gold = ultimate ? vec3(1.25, 0.72, 0.22) : vec3(1.05, 0.52, 0.14);
	dye = mod(band, 2.0) < 0.5 ? ice : gold;
}

void fragment() {
	float v = abs(UV.y * 2.0 - 1.0);
	float spine = 1.0 - smoothstep(0.0, 0.28, v);
	float silk_edge = 1.0 - smoothstep(0.58, 0.86, abs(v - 0.52));
	// Sparkling astral star beads drifting along the leading silk ribbons.
	float star_cell = fract(UV.x * 9.0 - charge * 3.0);
	float star_bead = (1.0 - smoothstep(0.0, 0.11, abs(star_cell - 0.5))) * (1.0 - smoothstep(0.0, 0.42, v));
	ALBEDO = dye * (1.35 + 0.35 * silk_edge) + vec3(0.95, 0.98, 1.05) * (spine + star_bead * 1.4);
	ALPHA = glow * sin(PI * UV.x) * (1.0 - smoothstep(0.22, 1.0, v));
}
