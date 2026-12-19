shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
#include "res://game/art/mineral.gdshaderinc"

// Multi-layered Volumetric Anime Skill Vortex / Beam / Water-Dome / Plasma-Nova Shader.
uniform vec3 core_col = vec3(1.8, 2.4, 2.8);
uniform vec3 mid_col = vec3(0.24, 0.88, 1.85);
uniform vec3 ink_col = vec3(0.02, 0.02, 0.09);
uniform float twist = 4.5;
uniform float speed = 4.2;
uniform float intensity = 1.0;
uniform float fade = 1.0;
uniform float rim_power = 2.2;
uniform int mode = 0; // 0:Spiral Vortex/Tornado, 1:Heaven Beam, 2:Water/Energy Dome, 3:Accretion/Nova Disk, 4:Electric Cage

void fragment() {
	vec2 uv = UV;
	float nv = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float fres = pow(clamp(1.0 - nv, 0.0, 1.0), rim_power);

	float pattern = 0.0;
	float ink_mask = 0.0;
	float edge_fade = 1.0;

	if (mode == 0) {
		// Swirling helical fire/wind/void tornado shell (crisp ribbons, transparent gaps!)
		vec2 suv = vec2(uv.x * 6.0 + uv.y * twist - TIME * speed * 0.65, uv.y * 4.5 - TIME * speed);
		float n1 = glaze_noise(suv);
		float n2 = glaze_noise(suv * 2.35 + vec2(3.1, -TIME * speed * 0.7));
		float ribbon = smoothstep(0.42, 0.86, n1 * 0.62 + n2 * 0.38 + fres * 0.25);
		float streak = pow(max(0.0, sin((uv.x * 5.0 + uv.y * twist - TIME * speed * 0.8) * TAU)), 8.0);
		edge_fade = smoothstep(0.0, 0.14, uv.y) * (1.0 - smoothstep(0.76, 1.0, uv.y));
		pattern = (ribbon * 0.68 + streak * 0.72 + fres * 0.48) * edge_fade;
		ink_mask = smoothstep(0.24, 0.48, n1) * (1.0 - ribbon * 0.80) * edge_fade * 0.56;
	} else if (mode == 1) {
		// Towering heaven judgment plasma beam with clear vertical core & outer spiral helices
		float n1 = glaze_noise(vec2(uv.x * 8.0 + sin(TIME * 3.0) * 0.4, uv.y * 5.0 - TIME * speed * 1.4));
		float h1 = 1.0 - smoothstep(0.04, 0.16, abs(fract(uv.x * 2.0 + uv.y * 2.5 - TIME * 1.6) - 0.5));
		float core_beam = pow(nv, 2.2) * 0.88;
		edge_fade = smoothstep(0.0, 0.08, uv.y) * (1.0 - smoothstep(0.86, 1.0, uv.y));
		pattern = (core_beam + h1 * 0.78 + n1 * 0.32 + fres * 0.34) * edge_fade;
		ink_mask = (1.0 - core_beam) * fres * 0.52 * edge_fade;
	} else if (mode == 2) {
		// Translucent glassy water/energy dome (transparent center so Boss shows right through!)
		vec2 wuv = vec2(uv.x * 8.0 + TIME * speed * 0.35, uv.y * 6.0 - TIME * speed * 0.45);
		float caustic1 = glaze_noise(wuv);
		float caustic2 = glaze_noise(wuv * 2.1 - vec2(TIME * 1.4, -TIME * 1.1));
		float ridge = 1.0 - abs(caustic1 * 2.0 - 1.0);
		float bands = smoothstep(0.62, 0.94, sin((uv.y * 7.0 + uv.x * 2.0 - TIME * speed * 0.5) * PI) * 0.5 + 0.5);
		float rim_only = pow(clamp(1.0 - nv, 0.0, 1.0), max(2.2, rim_power));
		pattern = rim_only * 1.05 + pow(ridge, 4.5) * (0.28 + 0.55 * rim_only) + caustic2 * bands * 0.36;
		ink_mask = rim_only * (1.0 - ridge) * 0.42;
	} else if (mode == 3) {
		// Radial nuclear solar nova / black-hole accretion disk (vivid saturated fire & ink streaks)
		vec2 p = uv * 2.0 - 1.0;
		float r = length(p);
		if (r > 1.0) discard;
		float ang = atan(p.y, p.x);
		float spiral = glaze_noise(vec2(ang * 3.0 / PI + r * twist - TIME * speed * 0.5, r * 6.0 - TIME * speed * 0.8));
		float rays = pow(max(0.0, cos(ang * 8.0 + TIME * 2.2)), 5.0) * (1.0 - smoothstep(0.32, 0.98, r));
		float ring = smoothstep(0.24, 0.46, r) * (1.0 - smoothstep(0.68, 0.98, r));
		pattern = (ring * (0.48 + spiral * 0.72) + rays * 0.82) * (1.0 - r * 0.32);
		ink_mask = ring * (1.0 - spiral) * 0.58;
	} else {
		// Mode 4: Crackling electric plasma cage (transparent interior, razor bolts!)
		float j1 = glaze_noise(vec2(uv.x * 14.0, uv.y * 10.0 + floor(TIME * 18.0) * 1.37));
		float bolt = smoothstep(0.78, 0.96, 1.0 - abs(j1 * 2.0 - 1.0));
		float lattice = 1.0 - smoothstep(0.03, 0.12, abs(fract(uv.y * 5.0 - TIME * 2.4) - 0.5));
		pattern = fres * 0.75 + bolt * 1.25 + lattice * 0.38;
		ink_mask = fres * 0.45;
	}

	// Anti-whiteout Anime Color Ramp: keep rich saturated elemental hues & crisp ink edges,
	// with a translucent center so Hero & Boss ALWAYS remain clearly readable during combat!
	float center_cut = mix(0.28, 1.0, smoothstep(0.14, 0.68, 1.0 - nv));
	float shaped = pattern * mix(1.0, center_cut, (mode == 2 || mode == 4) ? 0.85 : 0.45);
	float hot = smoothstep(0.86, 1.55, shaped);
	vec3 clamped_mid = clamp(mid_col, vec3(0.0), vec3(1.18));
	vec3 clamped_core = clamp(core_col, vec3(0.0), vec3(1.38));
	vec3 lit = mix(clamped_mid, clamped_core, hot * 0.72);
	vec3 col = mix(ink_col, lit, clamp(shaped * 0.92, 0.0, 1.0));
	float alpha = clamp(max(ink_mask * 0.85, shaped * 0.56) * intensity * fade, 0.0, 0.72);
	if (alpha < 0.018) discard;
	ALBEDO = col;
	ALPHA = alpha;
}
