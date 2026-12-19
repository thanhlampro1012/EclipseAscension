shader_type spatial;
#include "res://game/art/mineral.gdshaderinc"

uniform vec3 keeper;
uniform vec3 caster;
uniform vec3 pivot;
uniform vec3 target;
uniform float radius;
uniform float charge;
uniform bool tracing;
uniform bool reflected;
uniform bool firing;
uniform bool mist;
uniform bool footprint;
uniform vec3 mist_center;
uniform float arena_radius = 12.0;
varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float line_distance(vec2 p, vec2 a, vec2 b) {
	vec2 delta = b - a;
	float t = clamp(dot(p - a, delta) / max(0.00001, dot(delta, delta)), 0.0, 1.0);
	return length(p - a - t * delta);
}

float arrow(vec2 p, vec2 a, vec2 b) {
	vec2 v = (b - a) / max(0.0001, length(b - a));
	float x = dot(p - a, v);
	// Offset both sets to their own right so a near return cannot erase the outbound arrows.
	float y = abs(dot(p - a, vec2(-v.y, v.x)) - (reflected ? radius * 0.42 : 0.0));
	float chevron = abs(fract((x + y) / 2.1) - 0.5);
	return (1.0 - smoothstep(0.016, 0.035, chevron)) * step(y, 0.33) * step(0.0, x) * step(x, length(b - a));
}

float ice_vein(vec2 p, float scale) {
	float c = glaze_noise(p * scale);
	float f = abs(glaze_noise(p * (scale * 0.62) + vec2(c, c * 0.7) * 0.34) - 0.48);
	return (1.0 - smoothstep(0.005, 0.016 + 0.55 * fwidth(f), f)) * smoothstep(0.16, 0.86, c);
}

void fragment() {
	vec2 p = world_pos.xz;
	float r = length(p);
	float phi = atan(p.x, p.y);
	float facet = abs(fract(phi * 3.0 / 3.14159265 + 0.5) - 0.5);
	float ring = min(abs(r - (arena_radius - 0.09)), min(abs(r - arena_radius * 0.68), abs(r - 4.62)));
	float tile = abs(fract(r * 0.42 + 0.45 * facet) - 0.5);
	float filigree = min(abs(r - 8.0 + 3.8 * facet), facet * r);
	float seams = 1.0 - smoothstep(0.006, 0.030, min(tile * 1.7, filigree));

	float frost = 0.5 + 0.23 * cos(p.x * 3.2 + p.y + sin(p.y * 3.1)) + 0.12 * cos(p.x - 5.2 * p.y);
	float crystal = glaze_noise(p * 2.2);
	float flakes = glaze_noise(p * 23.0);
	float grain = 0.46 * frost + 0.36 * crystal + 0.18 * flakes;

	// 3D parallax internal ice fractures & trapped starlight motes deep below the mirror pane.
	vec3 cam_w = INV_VIEW_MATRIX[3].xyz;
	vec3 view_dir = normalize(world_pos - cam_w);
	vec2 parallax = view_dir.xz / max(0.30, abs(view_dir.y));
	float vein_top = ice_vein(p, 1.95);
	float vein_mid = ice_vein(p + parallax * 0.22, 1.45);
	float vein_deep = ice_vein(p + parallax * 0.48, 1.05);

	// Trapped sub-surface astral star motes at depth.
	vec2 star_cell = (p + parallax * 0.36) * 5.2;
	float star_spark = smoothstep(0.92, 0.995, glaze_noise(star_cell)) * (1.0 - smoothstep(0.0, 0.36, length(fract(star_cell) - 0.5)));

	// Planar mirror reflection of the polar aurora, eclipse moon and actor astral rings (Ảnh 5).
	vec3 refl = normalize(vec3(view_dir.x, abs(view_dir.y), view_dir.z));
	vec3 moon_dir = normalize(vec3(-0.365, 0.182, -1.0));
	float moon_dist = length(refl - moon_dir);
	float moon_refl = (1.0 - smoothstep(0.175, 0.195, moon_dist)) * 0.22 + exp(-abs(moon_dist - 0.186) * 28.0) * 0.34;
	float az = atan(refl.z, refl.x);
	float fold = sin(az * 5.0 + 0.42 * sin(az * 13.0));
	float aurora_band = exp(-abs(refl.y - 0.14 - 0.055 * fold) * 10.5) * smoothstep(0.02, 0.25, refl.y);
	vec3 aurora_col = mix(vec3(0.03, 0.44, 0.40), vec3(0.15, 0.26, 0.66), 0.5 + 0.5 * fold);
	float fresnel = 0.22 + 0.78 * pow(1.0 - clamp(abs(view_dir.y), 0.0, 1.0), 2.6);

	// Concentric luminous astral water ripples & lunar mirror circles under Hero and Boss (Ref #5 Jingliu!)
	float d_hero = length(p - keeper.xz);
	float d_boss = length(p - caster.xz);
	float ripple_h = (0.5 + 0.5 * sin(d_hero * 9.5 - TIME * 3.4)) * exp(-d_hero * 0.52) * smoothstep(0.25, 0.85, d_hero);
	float ripple_b = (0.5 + 0.5 * sin(d_boss * 8.0 - TIME * 2.8)) * exp(-d_boss * 0.40) * smoothstep(0.35, 1.10, d_boss);
	float hero_rings = (1.0 - smoothstep(0.012, 0.042, abs(d_hero - 0.92))) * 0.85
		+ (1.0 - smoothstep(0.010, 0.034, abs(d_hero - 1.56))) * 0.52 + ripple_h * 0.34;
	float boss_rings = (1.0 - smoothstep(0.015, 0.048, abs(d_boss - 1.32))) * 0.78
		+ (1.0 - smoothstep(0.012, 0.038, abs(d_boss - 2.08))) * 0.44 + ripple_b * 0.28;
	float actor_aura = exp(-d_hero * 1.35) * 0.16 + exp(-d_boss * 0.95) * 0.20;

	// Deep obsidian-sapphire mirror ice base.
	vec3 ice = mix(vec3(0.003, 0.010, 0.044), vec3(0.058, 0.142, 0.255), grain * grain);
	ice += vec3(0.065, 0.125, 0.165) * vein_top + vec3(0.032, 0.078, 0.135) * vein_mid + vec3(0.016, 0.042, 0.095) * vein_deep;

	vec3 mirror_sky = aurora_col * aurora_band * 0.45 + vec3(0.20, 0.42, 0.72) * moon_refl;
	vec3 light = mirror_sky * fresnel * (1.0 - 0.45 * vein_top);
	light += vec3(0.032, 0.078, 0.145) * seams;
	light += vec3(0.085, 0.28, 0.48) * (1.0 - smoothstep(0.012, 0.042, ring));
	light += vec3(0.08, 0.36, 0.58) * (hero_rings + boss_rings) + vec3(0.06, 0.22, 0.40) * actor_aura;
	light += vec3(0.22, 0.52, 0.78) * star_spark * 0.45;

	float shade = min(smoothstep(0.06, 0.76, d_hero), smoothstep(0.16, 1.13, d_boss));

	if (footprint) {
		vec2 q = p - mist_center.xz;
		float u = length(q) / radius;
		// Six branches grow out of the print. Keep the pads and warning rail clear.
		float sector = abs(fract(atan(q.y, q.x + 0.00001) * 3.0 / PI + 0.5) - 0.5) * PI / 3.0;
		vec2 arm = vec2(cos(sector), sin(sector)) * u;
		float fork = abs(fract((arm.x - arm.y * 0.9) * 6.0) - 0.5);
		float ridge = min(arm.y, 0.14 * fork + max(0.0, arm.y - 0.11));
		float lace = (1.0 - smoothstep(0.005, 0.016 + fwidth(ridge), ridge)) * smoothstep(0.18, 0.36, u);
		float grow = 1.0 - smoothstep(0.23 + 0.60 * charge, 0.38 + 0.56 * charge, u);
		float mask = 1.0 - smoothstep(0.82, 0.94, u);
		light *= 1.0 - mask;
		ice *= 1.0 - mask * 0.85;
		light += vec3(0.18, 0.56, 0.90) * grow * (0.68 * lace + 0.12 * grain);
		if (mist) {
			float cloud = glaze_noise(q * 3.5 + vec2(charge * 4.1, charge * 1.6));
			light += vec3(0.22, 0.55, 0.66) * mask * smoothstep(0.47, 0.80, u) * cloud;
		}
	}

	if (tracing && r <= 12.0) {
		float first = line_distance(p, caster.xz, pivot.xz);
		float second = reflected ? line_distance(p, pivot.xz, target.xz) : 50.0;
		float distance_to_ray = min(first, second);
		float border = abs(distance_to_ray - radius);
		float arrows = arrow(p, caster.xz, pivot.xz);
		float back = reflected ? arrow(p, pivot.xz, target.xz) : 0.0;
		vec3 tint = (first <= second) ? vec3(1.56, 0.14, 0.08) : vec3(1.67, 0.42, 0.055);
		float rail = 1.0 - smoothstep(0.031, 0.064, border);
		if (distance_to_ray < radius + 0.12) {
			ice *= 0.08;
			light = tint * (rail + step(distance_to_ray, radius - 0.11) * (0.045 + 0.065 * charge));
			light += vec3(1.95, 0.66, 0.10) * arrows + vec3(1.4, 1.7, 2.1) * back;
			if (firing) light += vec3(1.1, 1.6, 1.87) * (1.0 - smoothstep(0.045, 0.29, distance_to_ray));
		}
		if (reflected && abs(length(p - pivot.xz) - 0.56) < 0.047) light = vec3(1.55, 1.2, 0.39);
	}

	// Subtle 3D normal detail along frosted veins and astrolabe seams while keeping mirror panes sleek.
	float eps = 0.018;
	float h0 = vein_top * 0.35 + seams * 0.25;
	float hx = ice_vein(p + vec2(eps, 0.0), 1.95) * 0.35;
	float hz = ice_vein(p + vec2(0.0, eps), 1.95) * 0.35;
	float fade_n = 1.0 - smoothstep(14.0, 26.0, length(VERTEX));
	vec3 world_n = normalize(vec3((h0 - hx) * 0.22 * fade_n, 1.0, (h0 - hz) * 0.22 * fade_n));
	NORMAL = normalize((VIEW_MATRIX * vec4(world_n, 0.0)).xyz);

	ALBEDO = ice * (0.20 + 0.44 * shade);
	EMISSION = light;
	// Polished dark mirror glass on panes, frostier on crystalline veins and active warnings.
	ROUGHNESS = tracing || footprint ? 0.58 : clamp(0.16 + 0.24 * grain * grain + 0.34 * vein_top, 0.14, 0.72);
	METALLIC = tracing || footprint ? 0.12 : 0.34;
	SPECULAR = tracing || footprint ? 0.04 : 0.46;
}
