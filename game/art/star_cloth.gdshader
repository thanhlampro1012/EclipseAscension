shader_type spatial;
// R/G contain tangent-space detail, B contains the baked occlusion.
// All flash, sunlight and bounce contributions use the Forward+ light loop.
uniform sampler2D detail : filter_linear_mipmap, repeat_disable;
uniform bool silk = false;
uniform bool hair = false;
uniform bool skin = false;
uniform bool enemy = false;
uniform vec3 tint_mul = vec3(1.);
// Nhuộm hai sắc: vùng tối ngả dye_low, vùng sáng ngả dye_high. dye = 0 giữ màu gốc.
uniform float dye = 0.0;
uniform vec3 dye_low = vec3(0.2);
uniform vec3 dye_high = vec3(1.0);
uniform float aura_glow = 0.0;
uniform vec3 aura_color = vec3(0.35, 0.92, 1.0);
varying vec3 strand;
varying vec3 finish; // ring offset, screen filter, metal mask

void fragment() {
	vec3 packed = texture(detail,UV).rgb;
	vec2 slope = (packed.rg-.5)*1.46;
	vec3 n = normalize(NORMAL+TANGENT*slope.x+BINORMAL*slope.y);
	NORMAL = n;
	vec3 base = COLOR.rgb;
	if (dye > 0.001) {
		float tone = max(base.r,max(base.g,base.b));
		base = mix(base,mix(dye_low,dye_high,smoothstep(.12,.66,tone))*(.16+.92*tone),dye);
	}
	base *= tint_mul;
	vec2 local = UV2-.5;
	float ring = local.y+.57*local.x*local.x+.004*sin(local.x*107.);
	float gloss = smoothstep(.055,.54,max(base.r,max(base.g,base.b)));
	float metal = hair || silk || skin ? 0. : gloss;
	float aa = clamp(length(fwidth(n))*.30,.008,.14);
	if (hair) {
		float detail_weight = 1.-smoothstep(.003,.009,fwidth(local.x));
		float strands = smoothstep(-.82,.72,sin(364.*local.x+ring*8.5));
		base *= 1.-.18*detail_weight*strands;
		base *= mix(vec3(1.03,1.01,1.),vec3(.50,.76,1.12),smoothstep(.05,.44,abs(local.y))*.76);
		aa = clamp(fwidth(ring)*.60,.003,.036);
	}
	strand = BINORMAL;
	finish = vec3(ring,aa,metal);
	ROUGHNESS = skin ? .84 : (silk ? .78 : (hair ? .42 : mix(.60,.22,metal)));
	METALLIC = metal*.48;
	AO = mix(skin ? .94 : .58,1.,packed.b);
	// Reserve highlight headroom on silver hair, embroidery and enamel.
	float pale = smoothstep(.32,.94,max(base.r,max(base.g,base.b)));
	ALBEDO = skin ? (base*mix(.95,1.,packed.b)) : (base*mix(.78,1.,packed.b)*mix(1.,hair ? .76 : .84,pale));
	if (aura_glow > 0.001) {
		float fres_a = pow(clamp(1.0 - dot(n, VIEW), 0.0, 1.0), 2.6);
		EMISSION = aura_color * fres_a * aura_glow;
	}
}

void light() {
	vec3 flux = LIGHT_COLOR*(ATTENUATION/PI);
	float nl = dot(NORMAL,LIGHT);
	float nv = clamp(dot(NORMAL,VIEW),0.,1.);
	float middle = smoothstep(-.46,-.28,nl);
	float bright = smoothstep(.13,.22,nl);
	float terminator = middle*(1.-bright);
	vec3 cold = skin ? vec3(.97,.71,.67) : (enemy ? vec3(.34,.18,.54) : vec3(.22,.34,.76));
	vec3 sss_edge = skin ? vec3(.52,.19,.16) : (enemy ? vec3(.26,.08,.16) : (silk ? vec3(.10,.22,.38) : vec3(.16,.20,.36)));
	vec3 ramp = mix(skin ? cold*.90 : cold*.38,skin ? vec3(1.0,.88,.84) : vec3(.54,.48,.58),middle)+sss_edge*terminator*(skin ? .42 : .58);
	ramp = mix(ramp,vec3(1.08,1.03,1.01),bright);
	// Preserve the three painted planes under the key and fill.
	float strength = LIGHT_IS_DIRECTIONAL ? .74 : .63*smoothstep(-.3,.55,nl);
	DIFFUSE_LIGHT += min(flux*strength,vec3(1.68))*ramp;
	vec3 h = normalize(LIGHT+VIEW);
	float nh = max(0.,dot(NORMAL,h));
	float along = dot(strand,h);
	vec3 spec = vec3(0.);
	if (skin) {
		float fres_s = smoothstep(.42,.92,1.-nv);
		spec = vec3(.14,.09,.09)*fres_s*middle;
	} else if (hair) {
		// Dual-band anime "Angel-Ring" comb halo + strand micro-sheen.
		float band = finish.x-.095+along*.068;
		float streak = 1.-smoothstep(.004,.015+finish.y,abs(band));
		float secondary = 1.-smoothstep(.010,.034+finish.y,abs(band+.155));
		float sheen = 1.-smoothstep(.10,.64,abs(along));
		spec = vec3(.76,.88,1.08)*streak*(.26+sheen*.46)*middle;
		spec += vec3(.44,.78,1.06)*secondary*(.16+sheen*.18)*middle;
	} else if (silk) {
		// Dual-Fresnel embroidered anime velvet sheen.
		float fres = smoothstep(.24,.88,1.-nv);
		spec = (enemy ? vec3(.22,.042,.072) : vec3(.038,.115,.21))*fres*middle;
		spec += (enemy ? vec3(.048,.012,.032) : vec3(.018,.045,.092))*abs(along)*(1.-bright*.6);
	} else {
		float width = finish.y;
		float cut = 1.-smoothstep(.022,.066+width,abs(along));
		float glint = cut*smoothstep(.56,.91,nh)+smoothstep(.945-width*.3,.99,nh)*.56;
		vec3 tint = mix(vec3(.56,.84,1.),vec3(1.,.68,.26),smoothstep(.02,.28,ALBEDO.r-ALBEDO.b));
		spec = tint*(.068*pow(nh,16.)+finish.z*glint*1.12)*bright;
	}
	if (LIGHT_IS_DIRECTIONAL) {
		// Crisp modern anime Fresnel rim highlight (Wuthering Waves / Honkai style).
		float behind = 1.-smoothstep(-.85,.12,dot(VIEW,LIGHT));
		float rim_w = hair ? smoothstep(.42,.84,1.-nv) : (skin ? smoothstep(.58,.90,1.-nv) : smoothstep(.48,.88,1.-nv));
		float rim = rim_w*smoothstep(-.30,.38,nl);
		vec3 rim_tint = hair ? vec3(.84,.96,1.18) : (skin ? vec3(1.0,.86,.82) : mix(vec3(1.05),ALBEDO,.24));
		spec += rim*mix(.14,1.16,behind)*rim_tint;
	}
	vec3 highlight = flux*spec;
	SPECULAR_LIGHT += highlight/(1.+highlight*.88);
}
