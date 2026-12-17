shader_type spatial;

uniform vec2 pour;
uniform vec2 cooled;
uniform float spread;
uniform float hub;
uniform float lane;
uniform float padding;
uniform bool active;
uniform float progress;
uniform vec3 keeper;
uniform vec3 knight;
varying vec2 ground;

void vertex() {
	ground = (MODEL_MATRIX * vec4(VERTEX,1.0)).xz;
}

float across(vec2 p, vec2 axis) {
	return abs(dot(p, vec2(axis.y,-axis.x)));
}

void fragment() {
	vec2 p = ground;
	float r = length(p);
	float a = atan(p.x,p.y);
	float joint = r * abs(sin(3.0*a+1.5707963))/3.0;
	float rim = min(abs(r-11.95),abs(r-hub));
	float tile = abs(fract((r-0.15)/1.75)-0.5);
	float gold = 1.0-smoothstep(0.015,0.038,min(rim,joint));
	float crack = sin(p.x*5.0+sin(p.y*6.0))+sin(p.y*9.0+sin(p.x*8.0));
	vec3 rock = mix(vec3(0.042,0.034,0.059),vec3(0.138,0.076,0.072),0.45+0.19*crack);
	rock *= 0.42+0.58*smoothstep(0.004,0.022,tile);
	vec3 glow = vec3(1.05,0.31,0.048)*gold;
	if (spread>0.0) {
		// The two edge planes, central refuge and cooled lane mirror Furnace.hot().
		float fan = across(p,pour)*sqrt(1.0-spread*spread)-dot(p,pour)*spread;
		float edge = max(hub-r,fan)-padding;
		if (edge<=0.0) {
			float stripe = abs(fract(r*1.85+0.22*crack)-0.5);
			if (dot(p,cooled)>0.0 && across(p,cooled)<lane-padding) {
				glow = vec3(0.026,0.38,0.55)*(0.44+0.62*stripe);
				if (across(p,cooled)>lane-padding-0.06) glow = vec3(0.16,1.7,1.55);
			} else if (active) {
				glow = vec3(1.5,0.18,0.009)*(0.46+0.52*smoothstep(-0.3,0.7,crack)+0.35*stripe);
			} else {
				glow += vec3(0.76,0.12,0.014)*(0.15+progress*0.28+0.59*step(0.40,stripe));
			}
			if (edge> -0.044) glow = vec3(1.65,0.50,0.013);
		}
	}
	float shade = min(smoothstep(0.07,0.64,distance(p,keeper.xz)),smoothstep(0.24,1.15,distance(p,knight.xz)));
	ALBEDO = mix(rock,vec3(0.36,0.14,0.05),gold)*(0.32+0.68*shade);
	EMISSION = glow*(0.36+0.64*shade);
	ROUGHNESS = 0.76;
}
