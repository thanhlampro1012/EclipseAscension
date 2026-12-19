shader_type sky;

uniform bool observatory = true;
uniform bool caldera = false;
uniform float daylight = 0.0;
uniform int map_theme = 0;

const float SUN_R = 0.186;

float hash(vec2 p) {
	vec3 h = fract(p.xyx * vec3(0.1031, 0.11369, 0.13787));
	h += dot(h, h.yzx + 19.19);
	return fract((h.x + h.y) * h.z);
}

float mist(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float clouds(vec2 p) {
	return mist(p) * 0.52 + mist(p * 2.17) * 0.27 + mist(p * 4.63) * 0.14 + mist(p * 9.8) * 0.07;
}

void sky() {
	vec3 d = normalize(EYEDIR);
	vec3 sun = normalize(vec3(-0.365, 0.182, -1.0));
	// Explicit orthonormal basis around the celestial body for rings, fractures and cloud ribbons.
	vec3 right = normalize(vec3(-sun.z, 0.0, sun.x));
	vec3 up = cross(sun, right);
	vec2 disc_uv = vec2(dot(d, right), dot(d, up));
	float r = length(d - sun);
	float dawn = exp(-r * 2.25);
	float h = d.y;

	vec3 horizon = mix(vec3(0.125, 0.148, 0.255), vec3(1.68, 0.58, 0.17), dawn);
	vec3 dusk = mix(vec3(0.009, 0.036, 0.105), vec3(0.21, 0.052, 0.062), dawn);
	vec3 col = mix(horizon, dusk, smoothstep(-0.04, 0.24, h));
	col = mix(col, vec3(0.004, 0.008, 0.042), smoothstep(0.22, 0.68, h));

	// Crisp multi-magnitude starfield in the upper dome.
	if (h > 0.02) {
		vec2 stars = (d.xz / (1.28 + h)) * 440.0;
		float spark = smoothstep(0.994, 1.0, hash(floor(stars)));
		float fine = smoothstep(0.997, 1.0, hash(floor(stars * 1.9 + 13.7))) * 0.55;
		float mask = smoothstep(SUN_R + 0.04, SUN_R + 0.18, r) * smoothstep(0.02, 0.28, h);
		col += (spark * (1.0 - smoothstep(0.0, 0.45, length(fract(stars) - 0.5))) + fine) * mask;
	}

	// Sweeping anime cloud ribbons curving toward the celestial body.
	if (h > -0.28 && h < 0.62) {
		vec2 p = vec2(d.x - d.z * 0.62, h * 2.35 + d.z * 0.44) * 5.2;
		float curl = clouds(p * 1.82);
		float vapour = clouds(p + 0.52 * curl);
		float streak = smoothstep(0.41, 0.57, vapour) * (1.0 - smoothstep(0.26, 0.58, h));
		float light = 1.0 - smoothstep(0.49, 0.67, vapour);
		vec3 cloud = mix(vec3(0.022, 0.035, 0.078), vec3(0.22, 0.084, 0.076), dawn);
		cloud += light * (vec3(0.082, 0.122, 0.156) + dawn * vec3(1.58, 0.48, 0.07));
		if (observatory) {
			float veil = smoothstep(0.01, 0.19, h + 0.15 * (curl - 0.5));
			cloud *= mix(vec3(0.50, 0.56, 0.82), vec3(1.04, 0.96, 0.86), light);
			streak *= veil;
			// Arcing anime cloud streamers framing the eclipse from left and right.
			float sweep_a = abs(disc_uv.y + 0.22 - 0.58 * disc_uv.x * disc_uv.x + 0.08 * (curl - 0.5));
			float sweep_b = abs(disc_uv.y - 0.14 + 0.42 * disc_uv.x * disc_uv.x + 0.07 * (vapour - 0.5));
			float ribbon = (1.0 - smoothstep(0.015, 0.095, min(sweep_a, sweep_b))) * smoothstep(SUN_R + 0.03, SUN_R + 0.24, r);
			ribbon *= smoothstep(-0.04, 0.12, h) * (1.0 - smoothstep(0.38, 0.58, h));
			vec3 rim_ribbon = mix(vec3(0.16, 0.19, 0.36), vec3(1.35, 0.72, 0.34), dawn * (0.45 + 0.55 * light));
			col = mix(col, rim_ribbon, ribbon * 0.42);
		}
		col = mix(col, cloud, streak * 0.86);
	}

	// Layered cloud sea below the platform horizon.
	if (h < 0.28) {
		float cloud = clouds(d.xz * 1.85 / max(0.095, 0.15 - h));
		float bank = 1.0 - smoothstep(-0.13, 0.13, h + (0.5 - cloud) * 0.3);
		vec3 sea = mix(vec3(0.026, 0.040, 0.108), horizon + vec3(0.16, 0.08, 0.04), smoothstep(0.18, 0.85, cloud + h * 0.23));
		if (observatory) {
			float ridge = h + (0.54 - cloud) * 0.23;
			bank = 1.0 - smoothstep(-0.075, 0.045, ridge);
			float crest = smoothstep(-0.08, 0.024, ridge);
			sea = mix(vec3(0.019, 0.039, 0.102), vec3(0.19, 0.168, 0.275), cloud);
			sea += (0.19 + crest * crest) * (vec3(0.105, 0.098, 0.125) + horizon * 0.86);
		}
		col = mix(col, sea, bank);
	}

	// Two distant mountain ridgelines emerging from the cloud sea.
	if (h > -0.30 && h < 0.21) {
		vec2 land = normalize(d.xz);
		float crags = mist(land * 76.0) * 0.028 + mist(land * 187.0) * 0.012;
		float high = mist(land * 11.0 + 4.8) * 0.142 + crags - 0.072;
		float near = mist(land * 18.0) * 0.106 + crags * 0.75 - 0.126;
		float fog = smoothstep(-0.28, -0.05, h);
		float lit = exp(-abs(h - high) * 105.0);
		vec3 ridge = mix(vec3(0.036, 0.062, 0.142), vec3(0.40, 0.185, 0.21), dawn);
		ridge += vec3(0.74, 0.34, 0.16) * lit * dawn;
		col = mix(col, ridge, 0.74 * fog * (1.0 - smoothstep(high - 0.002, high, h)));
		col = mix(col, ridge * 0.41, 0.88 * fog * (1.0 - smoothstep(near - 0.002, near, h)));
	}

	// Colossal shattered celestial sphere, outer astrolabe halo and corona streamers.
	if (r < 1.05 && dot(d, sun) > 0.2) {
		vec2 radial = normalize(disc_uv + vec2(0.00001));
		float ang = atan(disc_uv.y, disc_uv.x);
		float halo = abs(r - SUN_R);
		float rays = mist(radial * 23.0) * 0.60 + mist(radial * 87.0) * 0.40;
		float flare = pow(mist(radial * 9.0 + vec2(r * 3.4)), 2.8);

		// Outer astronomical astrolabe ring & faint diagonal crepuscular rays.
		float outer_ring = exp(-abs(r - SUN_R * 1.66) * 115.0) * (0.35 + 0.65 * smoothstep(0.2, 0.8, sin(ang * 12.0) * 0.5 + 0.5));
		vec3 corona_tint = caldera ? vec3(1.92, 0.42, 0.09) : (observatory ? vec3(1.78, 0.62, 0.15) : vec3(0.32, 0.78, 1.15));
		if (map_theme == 1) corona_tint = vec3(2.05, 0.18, 0.34);
		else if (map_theme == 2) corona_tint = vec3(0.42, 0.88, 1.85);
		else if (map_theme == 3) corona_tint = vec3(1.15, 0.35, 2.05);
		else if (map_theme == 4) corona_tint = vec3(2.35, 1.55, 0.58);
		else if (map_theme == 5) corona_tint = vec3(0.22, 1.75, 1.95);
		else if (map_theme == 6) corona_tint = vec3(1.25, 1.48, 2.15);
		col += corona_tint * outer_ring * 0.24;
		col += corona_tint * exp(-halo * 5.8) * flare * (0.38 + rays * 0.95);

		float bead = pow(max(0.0, dot(radial, normalize(vec2(0.76, -0.65)))), 78.0);
		float rim_sharp = pow(max(0.0, dot(radial, normalize(vec2(-0.62, 0.78)))), 26.0) * 0.35;
		col += corona_tint * 0.92 * exp(-halo * (23.0 - 11.0 * rays)) * (0.28 + rays);
		vec3 bead_tint = observatory || caldera ? vec3(5.6, 2.85, 0.72) : vec3(2.4, 4.2, 5.4);
		col += bead_tint * (exp(-halo * 260.0) + (bead + rim_sharp) * exp(-halo * 42.0));

		// Interior of the colossal celestial body: sculpted dark relief + shattered rift.
		if (r < SUN_R + 0.005) {
			vec2 sphere_uv = disc_uv / SUN_R;
			float z_sphere = sqrt(max(0.0, 1.0 - dot(sphere_uv, sphere_uv)));
			float mare = clouds(sphere_uv * 3.4 + vec2(1.7, -0.9));
			float craters = mist(sphere_uv * 11.5) * 0.6 + mist(sphere_uv * 26.0) * 0.4;
			vec3 body = vec3(0.004, 0.005, 0.016);
			if (map_theme == 1) {
				// Crimson Blood-Moon above Sakura Shrine
				float b_shade = smoothstep(-0.3, 0.9, dot(normalize(vec3(sphere_uv, z_sphere)), normalize(vec3(-0.3, 0.45, 0.84))));
				body = mix(vec3(0.06, 0.006, 0.016), vec3(0.72, 0.09, 0.16), (0.55 * mare + 0.45 * craters) * b_shade);
				body += vec3(0.55, 0.06, 0.12) * pow(min(r / SUN_R, 1.0), 8.0);
			} else if (map_theme == 2) {
				// Galactic Singularity Core & Golden Astrolabe Meridian
				body = mix(vec3(0.006, 0.018, 0.055), vec3(0.08, 0.35, 0.72), mare * z_sphere);
				float meridian = 1.0 - smoothstep(0.006, 0.024, min(abs(sphere_uv.x), abs(length(sphere_uv) - 0.62)));
				body += vec3(0.85, 0.68, 0.32) * meridian * 0.7 + vec3(0.24, 0.68, 1.05) * pow(min(r / SUN_R, 1.0), 10.0);
			} else if (map_theme == 3) {
				// Abyssal Violet Storm Eclipse cracked with lightning veins
				body = mix(vec3(0.010, 0.005, 0.025), vec3(0.055, 0.022, 0.115), mare * z_sphere);
				float bolt = (1.0 - smoothstep(0.005, 0.028, abs(mare - 0.52))) * smoothstep(0.25, 0.96, length(sphere_uv));
				body += vec3(0.68, 0.28, 1.35) * bolt + vec3(0.36, 0.12, 0.72) * pow(min(r / SUN_R, 1.0), 11.0);
			} else if (map_theme == 4) {
				// Crisp Golden Daylight Sun over Scarlet-Maple Sanctuary (Balanced HDR — Reference Video)
				body = mix(vec3(1.55, 1.24, 0.78), vec3(1.18, 0.64, 0.24), smoothstep(0.0, 1.0, r / SUN_R));
			} else if (map_theme == 5) {
				// Colossal Turquoise Split-Planet Crust & Glowing Cyan Tectonic Rift (Ảnh 4)
				float p_shade = smoothstep(-0.35, 0.88, dot(normalize(vec3(sphere_uv, z_sphere)), normalize(vec3(-0.42, 0.38, 0.82))));
				body = mix(vec3(0.012, 0.058, 0.088), vec3(0.08, 0.46, 0.56), (0.52 * mare + 0.48 * craters) * p_shade);
				float rift = 1.0 - smoothstep(0.025, 0.095, abs(sphere_uv.x * 0.82 - sphere_uv.y * 0.56 + 0.08 * (mare - 0.5)));
				body = mix(body, vec3(0.38, 1.85, 2.25), rift);
			} else if (map_theme == 6) {
				// Pale Glacial Storm Sun behind Himalayan Blizzard Clouds (Ảnh 6)
				body = mix(vec3(0.88, 0.96, 1.18), vec3(0.28, 0.36, 0.56), smoothstep(0.0, 1.0, r / SUN_R) * (0.5 + 0.5 * mare));
			} else if (observatory) {
				// Shattered celestial sphere motif: dark indigo-obsidian crust with a glowing tectonic cleft.
				body = mix(vec3(0.005, 0.008, 0.024), vec3(0.024, 0.036, 0.072), mare * z_sphere);
				float cleft_axis = sphere_uv.x * 0.76 - sphere_uv.y * 0.65 - 0.24 + 0.14 * (mare - 0.5);
				float cleft = (1.0 - smoothstep(0.008, 0.055, abs(cleft_axis))) * smoothstep(-0.15, 0.65, sphere_uv.x + sphere_uv.y);
				float branch = (1.0 - smoothstep(0.004, 0.026, abs(cleft_axis + 0.12 * sin(sphere_uv.y * 9.0)))) * smoothstep(0.1, 0.85, craters);
				body += vec3(0.58, 0.19, 0.045) * (cleft * 0.75 + branch * 0.45) * smoothstep(0.25, 0.98, length(sphere_uv));
				body += vec3(0.16, 0.038, 0.012) * pow(min(r / SUN_R, 1.0), 14.0);
			} else if (caldera) {
				body = mix(vec3(0.008, 0.004, 0.010), vec3(0.036, 0.012, 0.016), mare * z_sphere);
				float magma_vein = (1.0 - smoothstep(0.006, 0.032, abs(mare - 0.54))) * smoothstep(0.3, 0.95, length(sphere_uv));
				body += vec3(0.65, 0.11, 0.018) * magma_vein + vec3(0.22, 0.032, 0.008) * pow(min(r / SUN_R, 1.0), 12.0);
			} else {
				// Mirror Hall: luminous silver-sapphire Astral Eclipse Moon (Ảnh 5 inspiration).
				float moon_shade = smoothstep(-0.35, 0.85, dot(normalize(vec3(sphere_uv, z_sphere)), normalize(vec3(-0.38, 0.42, 0.82))));
				vec3 dark_side = mix(vec3(0.012, 0.028, 0.074), vec3(0.045, 0.095, 0.185), mare);
				vec3 lit_side = mix(vec3(0.18, 0.32, 0.52), vec3(0.52, 0.72, 0.92), 0.55 * mare + 0.45 * craters);
				body = mix(dark_side, lit_side, moon_shade * 0.62);
				body += vec3(0.18, 0.48, 0.76) * pow(min(r / SUN_R, 1.0), 10.0);
			}
			col = mix(body, col, smoothstep(SUN_R - 0.0035, SUN_R + 0.0015, r));
		}
	}

	if (caldera) {
		// Boiling volcanic ash cumulonimbus underlit by magma rivers.
		vec2 drift = vec2(d.x + d.z * 0.68, h * 1.65 - d.x * 0.18);
		float soot = clouds(drift * 6.4 + vec2(0.0, 0.24));
		float billow = clouds(drift * 13.5 - vec2(0.3, 0.1));
		float haze = smoothstep(-0.26, 0.22, 0.38 * soot - h);
		float gap = smoothstep(SUN_R + 0.01, SUN_R + 0.19, r);
		col *= vec3(0.66, 0.46, 0.45);
		vec3 ash = mix(vec3(0.018, 0.020, 0.052), vec3(0.31, 0.072, 0.050), soot);
		ash += vec3(0.95, 0.24, 0.026) * smoothstep(0.50, 0.86, soot * 0.7 + billow * 0.3) * (0.35 + 0.85 * dawn);
		// Glowing furnace under-glow rising from the abyss below the rim.
		ash += vec3(0.75, 0.14, 0.02) * smoothstep(0.06, -0.22, h) * (0.5 + 0.5 * billow);
		col = mix(col, ash, gap * haze * 0.91);
	} else if (!observatory) {
		// Polar Cathedral sky: multi-curtain shimmering aurora + symmetrical moon cloud ribbons (Ảnh 5).
		float az = atan(d.z, d.x);
		float fold1 = sin(az * 5.0 + 0.42 * sin(az * 13.0));
		float fold2 = cos(az * 8.0 - 0.35 * cos(az * 19.0));
		float veil1 = h - 0.13 - 0.055 * fold1;
		float veil2 = h - 0.24 - 0.048 * fold2;
		float threads = mist(vec2(az * 24.0, h * 3.5)) * 0.65 + mist(d.xz * 58.0 + vec2(h * 2.0)) * 0.35;
		float band1 = exp(-abs(veil1) * 11.5) * smoothstep(-0.11, 0.025, veil1);
		float band2 = exp(-abs(veil2) * 14.0) * smoothstep(-0.09, 0.02, veil2) * 0.72;
		vec3 aurora1 = mix(vec3(0.04, 0.66, 0.54), vec3(0.16, 0.42, 0.92), 0.5 + 0.5 * fold1);
		vec3 aurora2 = mix(vec3(0.24, 0.12, 0.68), vec3(0.08, 0.58, 0.78), 0.5 + 0.5 * fold2);
		col = mix(vec3(0.004, 0.009, 0.038), col.bgr * vec3(0.25, 0.33, 0.52), 0.78);
		float clear_moon = smoothstep(SUN_R + 0.01, SUN_R + 0.22, r);
		col += (aurora1 * band1 + aurora2 * band2) * (0.18 + 0.64 * threads) * clear_moon;

		// Symmetrical sweeping silver-blue cloud ribbons cradling the Moon (Ảnh 5 silhouette framing).
		float wing = abs(disc_uv.y + 0.19 - 0.72 * abs(disc_uv.x) * abs(disc_uv.x) + 0.06 * (threads - 0.5));
		float wing2 = abs(disc_uv.y + 0.34 - 0.46 * abs(disc_uv.x) + 0.05 * fold1);
		float silk_cloud = (1.0 - smoothstep(0.012, 0.085, min(wing, wing2 * 1.15))) * clear_moon;
		silk_cloud *= smoothstep(-0.06, 0.10, h) * (1.0 - smoothstep(0.42, 0.64, h));
		col += vec3(0.24, 0.46, 0.78) * silk_cloud * (0.36 + 0.45 * exp(-r * 1.8));
		col += vec3(0.24, 0.72, 1.02) * exp(-abs(r - SUN_R) * 72.0);
	}

	if (daylight > 0.0) {
		// The occluding disc moves off the sun upon victory.
		vec3 axis = normalize(vec3(1.0, 0.22, -0.333));
		float covered = length(d - sun - axis * (SUN_R * 1.32) * daylight);
		float crescent = (1.0 - smoothstep(SUN_R - 0.003, SUN_R + 0.001, r)) * smoothstep(SUN_R - 0.002, SUN_R + 0.004, covered);
		vec3 rim = caldera ? vec3(1.0, 0.37, 0.14) : (observatory ? vec3(1.0, 0.68, 0.33) : vec3(0.43, 0.82, 1.0));
		float bank = exp(-abs(h - 0.04) * 6.4);
		col += rim * daylight * (0.115 * bank + 0.21 * dawn) * smoothstep(SUN_R, SUN_R + 0.08, r);
		vec3 disc = mix(vec3(1.85, 1.51, 1.13), rim * 1.42, smoothstep(0.04, SUN_R, r));
		col = mix(col, disc, crescent * smoothstep(0.0, 0.16, daylight));
	}
	if (map_theme == 1) {
		// Crimson dusk haze & sakura rose cloud glow
		col = mix(col, col * vec3(1.22, 0.68, 0.86) + vec3(0.08, 0.012, 0.032) * exp(-abs(h) * 4.0), 0.75);
	} else if (map_theme == 2) {
		// Deep cosmic nebula spiral band across the upper sky
		float neb = clouds(vec2(d.x * 2.8 + h * 1.4, d.z * 2.8 - h * 1.1) * 2.2);
		float band = exp(-abs(h - 0.26 - 0.18 * d.x) * 4.8) * smoothstep(-0.05, 0.55, h);
		col += mix(vec3(0.04, 0.26, 0.58), vec3(0.32, 0.12, 0.64), neb) * band * neb * 0.85;
	} else if (map_theme == 3) {
		// Abyssal violet storm clouds & distant fork lightning glow
		float storm = clouds(vec2(d.x - d.z * 0.5, h * 2.2) * 5.6);
		float flash = pow(smoothstep(0.62, 0.92, storm), 2.2) * smoothstep(-0.15, 0.38, h);
		col = mix(col * vec3(0.62, 0.52, 0.88), vec3(0.025, 0.015, 0.058), 0.45 * smoothstep(0.3, -0.2, h));
		col += vec3(0.62, 0.34, 1.25) * flash * 0.65;
	} else if (map_theme == 4) {
		// Rich Golden-Azure Daylight Misty Mountain Sky (Reference Video Scarlet-Maple Courtyard)
		vec3 day_top = vec3(0.11, 0.28, 0.62);
		vec3 day_hor = vec3(0.68, 0.58, 0.48);
		vec3 day_sky = mix(day_hor, day_top, smoothstep(-0.06, 0.48, h));
		float m_cloud = clouds(vec2(d.x * 2.6 - d.z * 1.4, h * 3.2) * 2.4);
		day_sky = mix(day_sky, vec3(0.84, 0.76, 0.66), smoothstep(0.46, 0.78, m_cloud) * smoothstep(-0.05, 0.36, h) * 0.55);
		col = mix(col, day_sky, 0.80) + vec3(0.58, 0.40, 0.16) * exp(-r * 2.8) * 0.35;
	} else if (map_theme == 5) {
		// Ref #4 Colossal Turquoise Shattered Planet dominating the northern sky + Forked Right-Horizon Lightning!
		vec3 void_sky = mix(vec3(0.05, 0.16, 0.28), vec3(0.008, 0.026, 0.068), smoothstep(-0.08, 0.55, h));
		col = mix(col, void_sky, 0.72);
		vec2 p_dir = vec2(d.x + 0.02, h - 0.08);
		float p_r = length(p_dir);
		if (p_r < 0.54 && d.z < -0.18) {
			vec2 suv = p_dir / 0.54;
			float zs = sqrt(max(0.0, 1.0 - dot(suv, suv)));
			float cr = clouds(suv * 3.8 + vec2(0.8, -0.5));
			float craters = mist(suv * 13.0) * 0.55 + mist(suv * 29.0) * 0.45;
			float chasm_axis = suv.x * 0.76 - suv.y * 0.58 - 0.14 + 0.12 * (cr - 0.5);
			float canyon = 1.0 - smoothstep(0.045, 0.155, abs(chasm_axis));
			float core_glint = 1.0 - smoothstep(0.015, 0.065, abs(chasm_axis + 0.02));
			// Floating dark shattered crust chunks silhouetted inside the glowing chasm (Ref #4!)
			float debris_n = mist(suv * 9.2 + vec2(2.3, -1.7));
			float debris_sil = smoothstep(0.66, 0.72, debris_n) * canyon * smoothstep(0.15, 0.75, p_r / 0.54);
			vec3 teal_crust = mix(vec3(0.015, 0.068, 0.110), vec3(0.09, 0.50, 0.64), (0.58 * cr + 0.42 * craters) * (0.28 + 0.72 * zs));
			teal_crust = mix(teal_crust, vec3(0.18, 0.92, 1.38), canyon * 0.85);
			teal_crust += vec3(0.58, 1.85, 2.35) * core_glint * (0.65 + 0.35 * cr);
			teal_crust = mix(teal_crust, vec3(0.014, 0.026, 0.055), debris_sil * 0.92);
			teal_crust += vec3(0.20, 0.92, 1.18) * pow(p_r / 0.54, 6.0);
			col = mix(teal_crust, col, smoothstep(0.522, 0.54, p_r));
		}
		// Right-horizon branching storm lightning bolts (Ref #4 right edge!)
		float bolt_main = exp(-abs(d.x - 0.62 - 0.085 * sin(h * 28.0) - 0.03 * cos(h * 64.0)) * 95.0);
		float bolt_fork = exp(-abs(d.x - 0.54 - 0.14 * h - 0.05 * sin(h * 38.0)) * 125.0) * smoothstep(0.05, 0.24, h);
		float bolt_gate = smoothstep(-0.04, 0.22, h) * (1.0 - smoothstep(0.28, 0.46, h));
		col += vec3(1.55, 2.25, 2.85) * (bolt_main + bolt_fork * 0.75) * bolt_gate;
		col += vec3(0.22, 0.52, 0.88) * exp(-abs(d.x - 0.60) * 6.5) * bolt_gate * 0.48;
	} else if (map_theme == 6) {
		// Ref #6 Black Myth: Wukong Swirling Himalayan Blizzard Cloud Funnel & Multi-Branch Thunder-Snow Sky!
		float bliz = clouds(vec2(d.x * 3.0 + d.z * 1.9, h * 2.5 - d.x * 0.65) * 3.6);
		float swirl_band = clouds(vec2(d.x * 5.2 - h * 2.4, h * 4.0 + d.z * 2.2) * 2.2);
		vec3 snow_sky = mix(vec3(0.46, 0.52, 0.64), vec3(0.09, 0.12, 0.20), smoothstep(-0.06, 0.46, h));
		snow_sky += vec3(0.32, 0.36, 0.48) * smoothstep(0.34, 0.82, bliz * 0.65 + swirl_band * 0.35);
		float fork1 = exp(-abs(d.x + 0.44 + 0.07 * sin(h * 32.0)) * 92.0) * smoothstep(-0.04, 0.34, h) * (1.0 - smoothstep(0.34, 0.50, h));
		float fork2 = exp(-abs(d.x - 0.36 - 0.06 * cos(h * 27.0)) * 105.0) * smoothstep(0.0, 0.28, h) * (1.0 - smoothstep(0.28, 0.44, h));
		col = mix(col, snow_sky, 0.86) + vec3(1.45, 1.62, 2.55) * (fork1 + fork2 * 0.72);
	}
	COLOR = col;
}
