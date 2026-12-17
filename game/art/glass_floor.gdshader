shader_type spatial;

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
uniform vec3 mist_center;
varying vec2 floor_point;

void vertex() {
	floor_point = (MODEL_MATRIX * vec4(VERTEX,1.0)).xz;
}

float line_distance(vec2 p, vec2 a, vec2 b) {
	vec2 delta = b-a;
	float t = clamp(dot(p-a,delta)/max(0.00001,dot(delta,delta)),0.0,1.0);
	return length(p-a-t*delta);
}

float arrow(vec2 p,vec2 a,vec2 b) {
	vec2 v = (b-a)/max(0.0001,length(b-a));
	float x = dot(p-a,v);
	// Offset both sets to their own right so a near return cannot erase the outbound arrows.
	float y = abs(dot(p-a,vec2(-v.y,v.x))-(reflected ? radius*0.42 : 0.0));
	float chevron = abs(fract((x+y)/2.1)-0.5);
	return (1.0-smoothstep(0.016,0.035,chevron))*step(y,0.33)*step(0.0,x)*step(x,length(b-a));
}

void fragment() {
	vec2 p = floor_point;
	float r = length(p);
	float phi = atan(p.x,p.y);
	float facet = abs(fract(phi*3.0/3.14159265+0.5)-0.5);
	float ring = min(abs(r-11.91),abs(r-4.62));
	float tile = abs(fract(r*0.42+0.45*facet)-0.5);
	float filigree = min(abs(r-8.0+3.8*facet),facet*r);
	float seams = 1.0-smoothstep(0.007,0.032,min(tile*1.7,filigree));
	float frost = 0.5+0.23*cos(p.x*3.2+p.y+sin(p.y*3.1))+0.12*cos(p.x-5.2*p.y);
	vec3 ice = mix(vec3(0.021,0.06,0.14),vec3(0.092,0.19,0.31),frost);
	vec3 light = vec3(0.06,0.21,0.31)*seams;
	light += vec3(0.14,0.48,0.65)*(1.0-smoothstep(0.012,0.04,ring));
	float shade = min(smoothstep(0.06,0.76,length(p-keeper.xz)),smoothstep(0.16,1.13,length(p-caster.xz)));
	if (mist) {
		vec2 q = p-mist_center.xz;
		float cloud = 0.48+0.23*sin(q.x*6.0+charge*14.0+cos(q.y*4.0))+0.2*sin(q.y*7.0-charge*20.0);
		light += vec3(0.22,0.78,1.15)*cloud*(1.0-smoothstep(radius*0.55,radius-0.14,length(q)));
	}
	if (tracing && r<=12.0) {
		float first = line_distance(p,caster.xz,pivot.xz);
		float second = reflected ? line_distance(p,pivot.xz,target.xz) : 50.0;
		float distance_to_ray = min(first,second);
		float border = abs(distance_to_ray-radius);
		float arrows = arrow(p,caster.xz,pivot.xz);
		float back = reflected ? arrow(p,pivot.xz,target.xz) : 0.0;
		vec3 tint = (first<=second) ? vec3(1.56,0.14,0.08) : vec3(1.67,0.42,0.055);
		float rail = 1.0-smoothstep(0.031,0.064,border);
		if (distance_to_ray<radius+0.12) {
			ice *= 0.1;
			light = tint*(rail+step(distance_to_ray,radius-0.11)*(0.093+0.13*charge));
			light += vec3(1.55,0.96,0.36)*arrows+vec3(1.4,1.43,1.5)*back;
			if (firing) light += vec3(1.1,1.6,1.87)*(1.0-smoothstep(0.045,0.29,distance_to_ray));
		}
		if (reflected && abs(length(p-pivot.xz)-0.56)<0.047) light = vec3(1.55,1.2,0.39);
	}
	ALBEDO = ice*(0.35+0.65*shade);
	EMISSION = light;
	ROUGHNESS = 0.73;
	METALLIC = 0.08;
	SPECULAR = 0.09;
}
