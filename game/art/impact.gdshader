shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

// One local plane per impact. The centre stays clear for the character silhouette.
uniform int motif;
uniform float age;
uniform bool reduced;
uniform bool hostile;
varying vec2 point;

const int SWEEP = 0;
const int RUSH = 1;
const int PARRY = 2;
const int ECHO = 3;
const int MEND = 4;
const int SHATTER = 5;
const int ECLIPSE = 6;
const int GATHER = 7;
const int FINISH = 8;

void vertex() {
	point = vec2(VERTEX.x, -VERTEX.z) * 2.0;
}

float line(float d, float width, float aa) {
	return 1.0 - smoothstep(max(0.0, width - aa), width + aa, abs(d));
}

// Taper the ends as well as the luminous core of a cut.
float cut(vec2 p, float width, float aa) {
	float end = max(0.0, 1.0 - p.x * p.x);
	return line(p.y, width * end, aa) * smoothstep(0.0, 0.32, end);
}

void fragment() {
	vec2 p = point;
	vec2 pixel = fwidth(p);
	float aa = max(0.002, 0.52 * max(pixel.x, pixel.y));
	float t = 1.0 - pow(1.0 - age, 3.0);
	float core = 0.0;
	float accent = 0.0;
	float halo = 0.0;
	vec3 ice = vec3(0.04, 1.28, 1.75);
	vec3 amber = vec3(2.15, 0.81, 0.095);
	vec3 color = ice;
	vec3 edge = vec3(1.45, 2.4, 2.6);
	if (motif == SWEEP) {
		if (hostile) {
			color = vec3(2.0, 0.105, 0.025);
			edge = amber;
		}
		float bow = p.y + 0.51 - 0.99 * p.x * p.x - 0.32 * t;
		vec2 arc = vec2(p.x, bow);
		core = cut(arc, 0.115, aa);
		accent = cut(arc, 0.025, aa) + 0.6 * cut(vec2(1.25*p.x+0.12, bow-0.20), 0.029, aa);
		halo = cut(vec2(p.x, bow-0.11), 0.30, aa);
	} else if (motif == RUSH) {
		color = vec3(2.0, 0.135, 0.026);
		edge = amber;
		float x = abs(p.x);
		float thread = x - (0.57 + 0.33*t) * (1.0 - pow(abs(p.y), 4.0));
		core = line(thread, 0.048, aa) + line(x, 0.05, aa);
		accent = line(x, 0.016, aa) + line(thread, 0.012, aa);
		halo = 0.62 * line(thread, 0.13, aa);
	} else if (motif == PARRY) {
		color = amber;
		edge = vec3(2.5, 2.15, 1.0);
		float r = abs(p.x)*1.18 + abs(p.y);
		float rim = r - (0.46 + 0.33*t);
		core = line(rim, 0.041, aa) + 0.55 * line(rim + 0.105, 0.015, aa);
		accent = cut(p, 0.031, aa) + cut(vec2(p.y*1.08, p.x), 0.025, aa);
		halo = exp(-r*5.0) * 2.0 + line(rim, 0.11, aa);
	} else if (motif == GATHER) {
		// Two open crescents contract onto the impact rim. Keep the helm clear.
		float pull = smoothstep(0.38, 1.0, age);
		float rim = length(p) - mix(0.66, 0.43, pull);
		float arc = smoothstep(0.05, 0.23, abs(p.y)) * smoothstep(0.0, 0.38, age);
		color = mix(amber, ice, step(0.0, p.y));
		core = arc * (line(rim, 0.014, aa) + 0.45*line(rim-0.055, 0.007, aa));
		vec2 bead = vec2(abs(p.x)-mix(0.81,0.45,pull), p.y);
		accent = pull * line(abs(bead.x)+abs(bead.y)-0.055, 0.014, aa);
		accent += pull * cut(p, 0.009, aa) * smoothstep(0.28, 0.48, abs(p.x));
		halo = arc * exp(-abs(rim)*24.0);
	} else if (motif == FINISH) {
		// The two halves break along the cut, leaving the centre and feet open.
		float split = smoothstep(0.10, 0.87, age);
		vec2 q = vec2(p.x, abs(p.y)-split*0.17);
		float rim = length(q) - mix(0.37, 0.56, t);
		float arc = smoothstep(0.0,0.06,q.y);
		float angle = atan(q.y, q.x+0.00001) / TAU;
		float sector = abs(fract(angle*12.0+0.5)-0.5);
		float gap = smoothstep(0.0, 0.045, 0.50-sector-0.19*split);
		color = mix(amber, vec3(1.52,1.19,0.56), step(0.0,p.y));
		edge = vec3(1.7,2.0,1.5);
		core = arc * gap * (line(rim,0.029,aa) + 0.65*line(rim-0.076,0.009,aa));
		float facet = abs(rim-0.105)*0.65 + sector*0.26;
		accent = arc * (1.0-smoothstep(0.043,0.055,facet));
		accent += (1.0-smoothstep(0.06,0.44,age)) * cut(p,0.024,aa);
		halo = arc * gap * exp(-abs(rim)*17.0);
	} else if (motif == ECLIPSE) {
		float r = length(p);
		float rim = r - (0.43 + 0.20*t);
		float theta = atan(p.y, p.x+0.00001) / TAU;
		float tooth = abs(fract(theta * 12.0 + 0.5) - 0.5);
		float ticks = 1.0 - smoothstep(0.0, 0.12, tooth + abs(rim-0.095)*0.86);
		color = mix(amber, ice, smoothstep(-0.09, 0.09, p.y));
		core = line(rim, 0.023, aa) + 0.76*line(rim-0.07, 0.008, aa) + ticks;
		accent = cut(p, 0.022, aa) + cut(vec2(p.x*1.32, p.y+0.045), 0.006, aa);
		halo = 1.35*exp(-abs(rim)*17.0) + 2.0*exp(-abs(p.y)*29.0);
	} else {
		// Returned seals share a split diamond. The stroke inside recalls the stolen move.
		float r = abs(p.x) + abs(p.y);
		float rim = r - (0.59 + 0.23*t);
		core = line(rim, 0.035, aa) * smoothstep(0.045, 0.095, abs(p.y));
		core += 0.65 * line(rim+0.108, 0.014, aa) * smoothstep(0.18, 0.44, abs(p.x));
		if (motif == MEND) {
			accent = cut(vec2(p.y*1.4, abs(p.x)-0.16), 0.024, aa) + cut(p.yx, 0.043, aa);
		} else if (motif == SHATTER) {
			accent = cut(vec2(p.x, abs(p.y)-0.17*abs(p.x)), 0.038, aa);
		} else {
			accent = cut(p, 0.036, aa) + 0.7*cut(vec2(p.x*1.18+0.11,p.y+0.09), 0.012, aa);
		}
		halo = exp(-abs(rim)*19.0) + 0.7 * accent;
	}
	float fade = motif == GATHER ? 0.82 : 1.0 - smoothstep(0.16, 1.0, age);
	float bounds = 1.0 - smoothstep(0.90, 1.0, max(abs(p.x), abs(p.y)));
	ALBEDO = color * (core + (reduced ? 0.0 : 0.31*halo)) + edge * accent;
	ALPHA = fade * bounds * (reduced ? 0.71 : 1.0);
}
