shader_type spatial;
render_mode cull_disabled;
#include "res://game/art/mineral.gdshaderinc"

uniform float heat;
uniform bool second_phase;
uniform vec3 web_low = vec3(0.22,0.012,0.041);
uniform vec3 web_high = vec3(0.58,0.065,0.017);
uniform vec3 web_glow = vec3(1.0,0.108,0.015);

void fragment() {
	// Baked radial coordinates keep the veins attached while the wing folds.
	float t = COLOR.r;
	float u = COLOR.g;
	float arch = sin(u*PI);
	vec2 p = vec2(u,t*2.7);
	float fleck = glaze_noise(p*14.0);
	float fibre = glaze_noise(vec2(u*58.0,t*2.9));
	float fork = abs(fract(u*5.0 + 0.25*sin(t*4.0+u*6.0) + 0.09*fleck)-0.5);
	float vein = (1.0-smoothstep(0.0,0.039+fwidth(fork),fork))*smoothstep(0.18,0.92,t);
	float lit = arch*(0.47+0.31*fleck+0.17*fibre);
	float hem = smoothstep(0.79,0.992,t);
	vec3 dark = vec3(0.017,0.008,0.041);
	vec3 wine = mix(web_low,web_high,lit);
	ALBEDO = mix(dark,wine,smoothstep(0.0,0.73,lit)*(1.0-0.89*hem));
	float edge = 1.0-smoothstep(0.002,0.015,abs(t-0.899));
	float ember = (0.11+0.24*heat+(second_phase ? 0.24 : 0.0))*(1.0-0.85*hem);
	EMISSION = web_glow*(lit*ember+0.33*vein*lit+0.33*edge*arch);
	ROUGHNESS = 0.62+0.18*fleck;
	SPECULAR = 0.23;
}
