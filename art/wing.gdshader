shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque, shadows_disabled;

// Fire, water, leaf or feather, growing from between a hero's shoulders.
// UV.x runs across a blade and UV.y from its root to its tip; UV2.x tells the
// blades of one wing apart.
uniform int kind = 0;
// 4 is Wick: clear, with gold in the veins, and beaten by the code instead.
uniform vec4 root : source_color = vec4(1.);
uniform vec4 tip : source_color = vec4(1.);

float hash(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}

void vertex() {
	// The further from the shoulder, the later and wider it sways.
	float t = UV.y*float(kind<4);
	float w = TIME*(kind==0 ? 6.5 : (kind==1 ? 2.6 : (kind==2 ? 1.9 : 3.2)))-t*3.2+UV2.x*7.;
	VERTEX.z += .055*t*t*sin(w);
	VERTEX.y += .022*t*t*cos(w*.8);
	if(kind==0) VERTEX.x += .020*t*sin(w*1.7+UV.x*2.);
}

void fragment() {
	float t = UV.y;
	float u = UV.x*2.-1.;
	float e = 1.-abs(u);
	float aa = fwidth(e)*1.4+.001;
	float which = UV2.x*4.;
	float v = abs(dot(normalize(NORMAL),VIEW));
	vec3 color = mix(root.rgb,tip.rgb,smoothstep(.08,.95,t));
	float a = 1.;
	if(kind==0) {
		float n = noise(vec2(u*1.8+which*5.,t*3.4-TIME*1.9))*.65+noise(vec2(u*4.+which*9.,t*8.-TIME*3.1))*.35;
		float body = e-(n*.85-.12)*smoothstep(.05,1.,t);
		a = smoothstep(.0,.10+aa,body);
		float heat = clamp(body*1.5-t*.42,0.,1.);
		color = mix(tip.rgb,mix(vec3(1.,.56,.14),root.rgb,smoothstep(.25,.72,heat)),smoothstep(.0,.34,heat));
		color += vec3(.35,.28,.14)*smoothstep(.62,1.,heat);
	} else if(kind==1) {
		float ray = .5+.5*cos(u*19.);
		float wave = .5+.5*sin(t*17.-u*u*4.-TIME*3.1+which*2.);
		color = mix(color,vec3(.80,.97,1.),.24*pow(wave,4.)+.16*ray*t);
		float lip = smoothstep(.13+aa,.02,e)+smoothstep(.93,1.,t);
		color = mix(color,vec3(.92,1.,1.),.75*clamp(lip,0.,1.));
		a = smoothstep(.0,aa*1.5,e)*mix(.94,.74,smoothstep(.2,.9,e)*t);
	} else if(kind==2) {
		float rib = smoothstep(.10,.03,abs(u)+.05*t);
		float vein = abs(fract(t*7.5-abs(u)*1.7)-.5);
		color = mix(color*.92,color*1.18,smoothstep(-.2,.9,-u*.6+.4));
		color = mix(color,root.rgb,.75*rib+.38*smoothstep(.10,.02,vein)*smoothstep(.05,.3,e));
		a = smoothstep(.0,aa*1.5,e);
	} else if(kind==4) {
		float rib = smoothstep(.075,.02,abs(u+.18)+.03*t);
		float fan = abs(fract(t*5.2+abs(u+.18)*1.15)-.5);
		float vein = max(rib,.75*smoothstep(.07,.015,fan)*smoothstep(.04,.2,e));
		float lip = smoothstep(.15+aa,.03,e);
		float sheen = .5+.5*sin(t*6.+u*3.+v*9.);
		color = mix(mix(root.rgb,tip.rgb,t),mix(vec3(1.,.74,.86),vec3(.74,.94,1.),sheen),.42);
		color = mix(color,vec3(1.,.62,.20),max(vein,lip)*.85);
		a = smoothstep(.0,aa*1.5,e)*mix(.36+.20*(1.-v),.95,max(vein,lip));
	} else {
		float barb = .5+.5*sin((t*46.-abs(u)*17.));
		float cut = smoothstep(.93,1.,sin(t*13.+which*3.))*smoothstep(.75,.2,e);
		color = mix(color*.90,color*1.12,barb*.6+.2);
		color = mix(color,vec3(1.),.8*smoothstep(.10,.02,abs(u)));
		a = smoothstep(.0,aa*1.5,e-cut*.9);
	}
	color *= .90+.22*v;
	ALBEDO = color;
	ALPHA = a*smoothstep(.0,.05,t);
}
