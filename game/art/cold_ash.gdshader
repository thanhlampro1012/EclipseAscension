shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;
#include "res://game/art/mineral.gdshaderinc"

uniform float charge;
varying vec3 point;

void vertex() {
	point = VERTEX;
}

void fragment() {
	// Only the curved surface emits vapour. Keep both caps fully clear.
	if (abs(point.y)>=0.4999) discard;
	float h = point.y+0.5;
	vec2 drift = point.xz*4.7 + vec2(1.7,-1.9)*h - vec2(3.2,2.2)*charge;
	float cloud = glaze_noise(drift+glaze_noise(drift*2.3-vec2(h-charge)*4.0));
	float wisp = smoothstep(0.24,0.71,cloud-h*0.35)*(1.0-smoothstep(0.09,0.95,h));
	ALBEDO = mix(vec3(1.0,0.48,0.21),vec3(0.62,0.91,1.0),smoothstep(0.0,0.18,h));
	ALPHA = wisp*0.64*smoothstep(0.0,0.12,h);
}
