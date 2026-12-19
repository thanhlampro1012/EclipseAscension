shader_type spatial;
varying vec3 p;
uniform mat3 head_basis = mat3(1.);
varying vec3 right_axis;
varying vec3 up_axis;
varying vec3 forward_axis;
varying float eyes;
varying float glare;
uniform float blink = 0.;
uniform float focus = 0.;
uniform bool male_face = false;
uniform vec3 iris_tint = vec3(.04,.84,.98);
float fill(float sd){
	float w = clamp(fwidth(sd)*.63,.011,.29);
	return 1.-smoothstep(-w,w,sd);
}
float oval(vec2 uv,vec2 rad){return fill(length(uv/rad)-1.);}
uniform bool skinned = false;
void vertex(){
	p=skinned ? vec3((UV2-.5)*100.,-1.) : VERTEX*100.;
	mat3 head = mat3(VIEW_MATRIX)*head_basis;
	right_axis=head[0];
	up_axis=head[1];
	forward_axis=-head[2];
}
void fragment(){
	float x=abs(p.x);
	float y=p.y;
	vec3 skin=vec3(.99,.78,.685);
	eyes=0.;
	glare=0.;
	vec3 outline=vec3(.028,.015,.046);
	if(p.z<-.6){
		// Soft anime airbrush peach-coral cheek blush (subtle on male swordsmen)
		float blush=exp(-.12*pow(abs(x-5.25),2.)-.28*pow(abs(y+2.95),2.));
		skin=mix(skin,vec3(.99,.52,.54),(male_face ? .10 : .46)*blush);
		skin+=vec3(.055,.032,.025)*exp(-.65*pow(x,2.)-.45*pow(y+2.5,2.));
		float u=(x-4.58)/3.18;
		float m_cut=male_face ? .38 : 0.;
		float upper=1.62-m_cut+.52*u-.74*u*u-.26*focus;
		float lower=-1.26+m_cut*.45+.30*u+.68*u*u;
		upper=mix(upper,lower+.055,blink);
		float brow=(male_face ? 2.68 : 3.02)+.68*u-.40*u*u+focus*(.32*u-.27);
		vec2 gaze=vec2(dot(VIEW,right_axis)*sign(p.x),dot(VIEW,up_axis));
		vec2 uv=vec2(x-4.28+.18*focus,y-.06-.19*focus)+gaze*.33;
		float mask=fill(max(max(y-upper,lower-y),abs(u)-1.+.072*abs(y)));
		skin=mix(skin,vec3(.46,.21,.22),.28*fill(max(abs(y-upper-.46)-.46,abs(u)-1.03)));
		// Sclera with upper orbital lid shadow
		vec3 eye=mix(vec3(.98,.99,1.),vec3(.44,.52,.76),smoothstep(.08,1.15,y));
		float r=length(uv*vec2(.80,.64));
		// Multi-layer jewel anime iris: deep cobalt top -> radiant custom jewel caustic crescent
		vec3 iris=mix(iris_tint,iris_tint*vec3(.18,.12,.26)+vec3(.01,.02,.12),smoothstep(-.88,.62,y));
		float caustic=fill(abs(r-.78)-.16)*(1.-smoothstep(-.92,-.12,y));
		iris+=vec3(.46,.92,.92)*caustic;
		// Golden-aqua inner starlight ring around vertical diamond pupil
		float inner_ring=fill(abs(r-.52)-.05);
		iris=mix(iris,vec3(.82,.99,1.),inner_ring*.72);
		float slit=fill(max(abs(uv.x*1.45)-.20,r-.46));
		iris=mix(iris,outline,max(fill(r-.35),slit));
		iris=mix(iris,outline,smoothstep(.99,1.14,r));
		eye=mix(eye,iris,fill(r-1.18));
		// Three anime corneal catchlights (primary dome, lower aqua bounce, micro starlight)
		vec2 lens=uv-.54*gaze;
		float glint=oval(lens-vec2(.52*sign(p.x),.56),vec2(.32,.29));
		float sparkle=oval(uv-.15*gaze+vec2(.54,.48),vec2(.19));
		float pinpoint=oval(lens+vec2(.40*sign(p.x),-.44),vec2(.10));
		eye=mix(eye,vec3(.65,1.,1.),sparkle);
		eye=mix(eye,vec3(1.,.96,.88),pinpoint*.92);
		eye=mix(eye,vec3(1.),glint);
		eyes=mask;
		glare=mask*(glint+.68*sparkle+.48*pinpoint);
		skin=mix(skin,eye,mask);
		float lash=fill(max(abs(y-upper-.06)-(.21+.085*u),abs(u)-1.04));
		lash=max(lash,fill(max(abs(y-1.18-(u-1.)*1.82)-(.31-(u-1.)*.8),max(.948-u,u-1.36))));
		skin=mix(skin,outline,lash);
		skin=mix(skin,outline,fill(max(abs(y-lower)-.055,abs(u-.34)-.645))*.82);
		skin=mix(skin,vec3(.12,.08,.16),fill(max(abs(y-brow)-(.19-.058*u),abs(u)-1.06)));
		float nose=fill(max(abs(p.x+.24+.36*(y+3.7))-.085,abs(y+3.63)-.36));
		skin=mix(skin,vec3(.52,.22,.22),nose*.56);
		float mouth=-6.05+.075*sin(x*2.2)+.042*p.x+.08*x*x;
		skin=mix(skin,vec3(.42,.11,.16),fill(max(abs(y-mouth)-(.115-.02*x),x-1.85)));
		skin=mix(skin,vec3(.98,.52,.56),.58*oval(vec2(x,y+6.45),vec2(1.42,.36)));
		eyes*=1.-lash;
		glare*=1.-lash;
	}
	float jaw=smoothstep(5.8,8.9,-y+.26*x);
	ALBEDO=skin*mix(vec3(1.),vec3(.95,.76,.83),jaw);
	ROUGHNESS=.78;
}

void light(){
	// Head-local anime cel ramp + warm coral Subsurface Scattering (SSS) terminator band.
	float side=dot(LIGHT,right_axis);
	float top=dot(LIGHT,up_axis);
	float front=dot(LIGHT,forward_axis);
	float plane=front+.42*top+side*clamp(p.x*.095,-.72,.72)+.13*dot(NORMAL,LIGHT);
	float raw_c=plane-.13*smoothstep(3.,8.,abs(p.x));
	float cheek=smoothstep(.12,.92,raw_c);
	float sss=smoothstep(-.04,.24,raw_c)*(1.-smoothstep(.24,.64,raw_c))*(1.-eyes);
	vec3 tint=mix(vec3(.39,.26,.39),vec3(.92,.86,.85),cheek);
	tint+=vec3(.20,.055,.065)*sss;
	// Project three soft fringe tips onto the forehead, even without shadow maps.
	float x=p.x+side*1.48;
	float fringe=min(1.24+1.8*abs(x+1.26),2.42+1.66*abs(abs(x)-4.74));
	float line=min(4.98,fringe)-.98*top;
	float shade=smoothstep(line-.46,line+.8,p.y)*(1.-eyes);
	tint*=mix(vec3(1.),vec3(.72,.52,.63),shade);
	vec3 flux=LIGHT_COLOR*(ATTENUATION/PI);
	float grey=dot(flux,vec3(.2126,.7152,.0722));
	vec3 skin_light=mix(flux,vec3(grey),.28*(1.-eyes));
	float weight=LIGHT_IS_DIRECTIONAL ? .68 : .32*smoothstep(-.32,.55,plane);
	float nv=clamp(dot(NORMAL,VIEW),0.,1.);
	float rim=LIGHT_IS_DIRECTIONAL ? smoothstep(.66,.93,1.-nv)*smoothstep(-.22,.42,plane)*.22 : 0.;
	DIFFUSE_LIGHT+=min(vec3(1.18),skin_light*weight)*mix(tint+vec3(rim*.85,rim*.8,rim*.95),vec3(.78),eyes);
	SPECULAR_LIGHT+=min(vec3(.96),flux*glare*.95);
}
