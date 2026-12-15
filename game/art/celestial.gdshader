shader_type sky;

float hash(vec2 p){
	return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);
}
float mist(vec2 p){
	vec2 i=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
void sky() {
	vec3 d=normalize(EYEDIR);
	float h=max(0.0,d.y);
	vec2 p=vec2(d.x+0.67*d.z,h*3.2)*5.0;
	float n=mist(p)*0.56+mist(p*2.13)*0.25+mist(p*5.3)*0.125+mist(p*12.1)*0.065;
	float t=smoothstep(0.0,0.64,h+n*0.25-0.11);
	vec3 col=mix(vec3(0.94,0.365,0.226),vec3(0.086,0.095,0.218),smoothstep(0.0,0.53,t));
	col=mix(col,vec3(0.006,0.012,0.051),t);
	col+=smoothstep(0.998,1.0,hash(floor(d.xz*410.0)))*t*0.76;
	float r=length(d-normalize(vec3(-0.49,0.118,-1.0)));
	float halo=abs(r-0.134);
	col+=vec3(1.15,0.24,0.068)*exp(-halo*10.0)*(0.52+n);
	col+=vec3(3.2,1.72,0.57)*exp(-halo*147.0);
	col=mix(vec3(0.017,0.007,0.035),col,smoothstep(0.129,0.134,r));
	col+=vec3(0.68,0.35,0.127)*(1.0-smoothstep(0.0002,0.0011,abs(r-0.192)));
	COLOR=col;
}
