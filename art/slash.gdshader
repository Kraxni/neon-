shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, blend_premul_alpha;
// The cut itself: a dark crescent with one bright edge. UV.x is how long ago
// the blade was there, UV.y runs from the inside of the arc to the point.
// COLOR.a carries strength and UV2.x the school: fire, water, root, wind, and
// 4 for the ink of whoever is on the other side. 8 more is a blow on the dot.
varying float school;
varying float along;
float hash(vec2 p) { p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
void vertex() { school = UV2.x; along = UV2.y; }
void fragment() {
	float old = UV.x;
	float h = UV.y;
	float s = along*3.6;
	bool dot_ = school>7.5;
	float kind = dot_ ? school-8.0 : school;
	float grain = noise(vec2(s*1.1,h*8.0))*.62+noise(vec2(s*3.3+4.0,h*23.0))*.38;
	float left = 1.0-old;
	vec3 tint = COLOR.rgb;
	vec3 col = tint;
	float glow = 0.0;	// light added
	float cover = 0.0;	// what is behind it, hidden
	float limit = 1.0;
	float rim = 0.0;
	if (kind<.5) {
		// Fire: white where it was a moment ago, then orange, blood, smoke.
		float lick = noise(vec2(s*2.4-old*5.0,h*3.0))*.5+grain*.5;
		float body = smoothstep(old*1.25-.28,old*1.25+.10,h*.70+lick*.55);
		float heat = clamp(h*.95-old*1.15+lick*.62-.12,0.0,1.0);
		col = mix(vec3(.10,.018,.03),vec3(.78,.09,.03),smoothstep(.05,.34,heat));
		col = mix(col,vec3(1.0,.42,.08),smoothstep(.30,.58,heat));
		col = mix(col,vec3(1.0,.93,.66),smoothstep(.62,.88,heat));
		cover = body*mix(.62,.40,heat)*smoothstep(0.0,.22,h);
		glow = body*smoothstep(0.0,.22,h)*mix(.62,1.0,heat);
	} else if (kind<1.5) {
		// Water: glass with light running through it, breaking at the edge.
		float web = abs(noise(vec2(s*1.6-old*2.4,h*6.0))-.5)+abs(noise(vec2(s*2.9+9.0,h*11.0+old*2.0))-.5)*.6;
		float vein = smoothstep(.13,.02,web);
		float foam = smoothstep(.60+.26*noise(vec2(s*4.0,2.0)),.97,h+.10*old);
		// It breaks up behind the edge, and the bits catch the light.
		float spray = smoothstep(.70,.86,noise(vec2(s*9.0-old*3.0,h*20.0)))*smoothstep(.15,.6,h)*smoothstep(0.0,.3,old);
		float body = smoothstep(.0,.30,h)*smoothstep(old*1.2-.2,old*1.2+.15,h*.8+grain*.4);
		col = mix(vec3(.03,.30,.50),tint*1.02,smoothstep(.15,.85,h));
		col = mix(col,vec3(.90,1.0,1.0),clamp(vein*.8+foam+spray,0.0,1.0));
		cover = body*mix(.58,.90,foam);
		glow = body*mix(.80,1.0,max(max(foam,spray),vein*.8));
	} else if (kind<2.5) {
		// Root: a torn leaf, light through its skin, a rib and a thorned edge.
		float saw = fract(s*.62);
		limit = 1.0-.13*saw*saw;
		float fibre = noise(vec2(s*.30,h*15.0));
		float rib = smoothstep(.035,.004,abs(h-.62-.05*sin(s*.9)))+.55*smoothstep(.030,.004,abs(fract(s*.9+h*1.5)-.5)*.5)*smoothstep(.30,.60,h)*step(h,.64);
		float body = smoothstep(.0,.42,h)*smoothstep(old*1.3-.30,old*1.3+.02,h*.70+fibre*.45);
		col = mix(vec3(.02,.12,.07),vec3(.34,.62,.16),smoothstep(.25,1.0,h+fibre*.35-.2-old*.35));
		col = mix(col,vec3(.78,.95,.42),clamp(rib,0.0,1.0)*smoothstep(.9,.2,old));
		cover = body*.64;
		glow = body*.86;
	} else if (kind<3.5) {
		// Wind: hardly there. A few hairlines, and the air dimmed between them.
		float drift = noise(vec2(s*.55,1.0))*.10;
		float lines = 0.0;
		for (int i=0;i<5;i++) {
			float at = .20+.19*float(i)+drift*sin(float(i)*2.4);
			float gap = smoothstep(.26,.46,noise(vec2(s*.8+float(i)*7.0,float(i)*3.0))-old*.35+.12);
			lines += smoothstep(.026+.014*float(i==4),.004,abs(h-at))*gap*(.45+.55*float(i)/4.0);
		}
		float veil = smoothstep(.1,.9,h)*grain;
		col = mix(tint*.55,vec3(.97,.96,1.0),clamp(lines,0.0,1.0));
		cover = clamp(veil*.26+lines*.4,0.0,1.0)*left;
		glow = clamp(veil*.24+lines,0.0,1.0)*left;
	} else {
		// Ink, red at the edge: that one is meant for you.
		float body = smoothstep(.0,.25,h)*smoothstep(old*1.3-.25,old*1.3+.05,h*.72+grain*.5);
		col = mix(vec3(.035,.02,.05),tint*.85,smoothstep(.60,.97,h-old*.35+grain*.12));
		cover = body*.86;
		glow = cover;
	}
	// One hard edge, brightest at the blade itself.
	float at = h/limit;
	rim = smoothstep(.885,.955,at)*smoothstep(1.0,.985,at)*smoothstep(1.0,.25,old+.05);
	float lead = smoothstep(.10,.0,old)*smoothstep(.25,1.0,h);
	vec3 hot = dot_ ? vec3(1.0,.84,.38) : mix(tint,vec3(1.0,.995,.96),.80);
	if (kind>3.5) hot = mix(tint,vec3(1.0,.9,.84),.45);
	float edge = clamp(rim+lead*.45,0.0,1.0)*(kind>2.5 && kind<3.5 ? .85 : 1.0);
	col = mix(col,hot,edge);
	glow = max(glow,edge);
	cover = max(cover,edge*.9);
	float fade = smoothstep(1.0,.70,old)*COLOR.a*step(at,1.0);
	if (max(cover,glow)*fade<.01) discard;
	// Light and cover travel separately: the colour is already multiplied.
	ALBEDO = pow(col*clamp(glow*fade,0.0,1.0),vec3(1.9));
	ALPHA = clamp(cover*fade,0.0,1.0);
}
