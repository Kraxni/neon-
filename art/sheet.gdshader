shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, blend_premul_alpha;
// Effects with a body. "what" is kind, age 0..1, seed and how much of a turn
// the shape covers.
instance uniform vec4 what = vec4(0.0);
instance uniform vec4 tint : source_color = vec4(1.0);
varying float tall;
varying flat float slim;

float hash(vec2 p) { p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
// Repeats every "turn" cells round the ring, so there is no seam.
float ring(vec2 p,float turn) {
	vec2 i = floor(p); vec2 f = fract(p); f = f*f*(3.0-2.0*f);
	float a = mod(i.x,turn); float b = mod(i.x+1.0,turn);
	return mix(mix(hash(vec2(a,i.y)),hash(vec2(b,i.y)),f.x),mix(hash(vec2(a,i.y+1.0)),hash(vec2(b,i.y+1.0)),f.x),f.y);
}
void vertex() {
	int kind = int(what.x+.5);
	float age = what.y;
	tall = UV.y;
	slim = kind==0 ? smoothstep(.7,1.5,length(MODEL_MATRIX[1].xyz)/max(.01,length(MODEL_MATRIX[0].xyz))) : 0.0;
	if (kind<4 || kind==6) NORMAL = normalize(vec3(VERTEX.x,0.0,VERTEX.z));
	if (kind==0) {
		// A wall of fire leans out. A single flame has a belly and comes to a point.
		VERTEX.xz *= mix(1.0+.16*UV.y*UV.y,(.80+.42*sin(min(1.0,UV.y*1.9)*3.1416*.62))*(1.0-.80*pow(UV.y,1.35)),slim);
		VERTEX.x += slim*.22*UV.y*sin(UV.y*4.6+what.z*17.0-age*9.0);
		VERTEX.z += slim*.18*UV.y*cos(UV.y*3.9+what.z*11.0-age*8.0);
	}
	if (kind==1) VERTEX.xz *= 1.0+.34*UV.y*UV.y;	// a wave opens as it rises
	if (kind==2) VERTEX.xz *= .34+.66*pow(UV.y,.8)+.05*sin(UV.y*9.0-age*20.0);	// a funnel
	if (kind==6) {	// a shot: a round head, and tongues where the air tears it
		float nose = 1.0-min(1.0,UV.y/.17);
		float b = UV.y<.17 ? sqrt(max(0.0,1.0-nose*nose)) : pow(max(0.0,1.0-(UV.y-.17)/.83),.80);
		VERTEX.xz *= b*(1.0+UV.y*(.22*sin(UV.x*18.8496+UV.y*8.0-TIME*21.0+what.z*20.0)+.12*sin(UV.x*31.416-TIME*34.0)));
		VERTEX.xz += UV.y*UV.y*.30*vec2(sin(UV.y*6.0-TIME*17.0+what.z*9.0),cos(UV.y*5.0-TIME*14.0));
		NORMAL = normalize(vec3(NORMAL.x,mix(-2.6,.30,smoothstep(0.0,.17,UV.y)),NORMAL.z));
	}
	if (kind==3) {	// a jet, or one tongue of fire on the run
		VERTEX.xz *= (.62+.52*sin(min(1.0,UV.y*2.1)*3.1416*.60))*(1.0-.78*pow(UV.y,1.2));
		VERTEX.x += .30*sin(UV.y*5.0+what.z*9.0-age*9.0)*UV.y;
	}
}
void fragment() {
	// Round things thin out at the sides instead of ending in a line.
	float round_ = smoothstep(.02,.45,abs(dot(normalize(NORMAL),VIEW)));
	int kind = int(what.x+.5);
	float age = what.y; float seed = what.z*17.0;
	float x = UV.x; float y = UV.y;
	float left = 1.0-age;
	vec3 col = tint.rgb;
	float glow = 0.0; float cover = 0.0;
	if (kind==0 || kind==3) {
		// Fire climbs, tears off and turns to smoke.
		float cells = kind==0 ? (slim>.5 ? 10.0 : 26.0) : 7.0;
		float rise = age*(kind==0 ? 3.2 : 4.6);
		float n = ring(vec2(x*cells,y*2.3-rise*1.4+seed),cells)*.58+ring(vec2(x*cells*2.0,y*5.2-rise*2.6+seed),cells*2.0)*.42;
		float up = smoothstep(0.0,.16,age);
		float roof = up*(1.0-age*.30)*(.42+.75*ring(vec2(x*cells*.5+3.0,rise*.7+seed),cells*.5));
		// Its sides are lower than its middle, so it never shows the cup it is painted on.
		float belly = smoothstep(.10,.92,abs(dot(normalize(NORMAL),VIEW)));
		roof *= kind==3 ? mix(.30,1.0,belly) : mix(mix(.62,.30,slim),1.0,mix(round_,belly,slim));
		float body = smoothstep(roof,roof-.38,y+(.5-n)*.55)*smoothstep(age*1.3-.42,age*1.3-.12,n+.12);
		float heat = clamp(1.0-y/max(.05,roof)*.92+(n-.5)*1.0-age*.72,0.0,1.0);
		col = mix(vec3(.055,.018,.03),vec3(.66,.07,.03),smoothstep(.04,.30,heat));
		col = mix(col,vec3(1.0,.40,.07),smoothstep(.26,.56,heat));
		col = mix(col,vec3(1.0,.90,.58),smoothstep(.62,.92,heat));
		body *= kind==3 ? belly : mix(mix(.30,1.0,round_),belly,slim);
		// Nor does it stand on a hard ring.
		if (kind==3 || slim>.5) body *= smoothstep(-.02,.13,y);
		cover = body*mix(.66,.42,heat);
		glow = body*mix(.66,1.0,heat);
	} else if (kind==1 || kind==5) {
		// Water: lines of light in dark glass, white where it breaks.
		float cells = kind==1 ? 24.0 : 9.0;
		float n = ring(vec2(x*cells,y*1.6+age*2.2+seed),cells);
		float m = ring(vec2(x*cells*2.0,y*3.4+age*3.6+seed),cells*2.0);
		float web = abs(n-.5)+abs(m-.5)*.6;
		float vein = smoothstep(.13,.02,web);
		float roof = smoothstep(0.0,.18,age)*(.80+.20*n)*(kind==1 ? smoothstep(1.0,.45,age) : 1.0);
		float body = smoothstep(roof,roof-.05,y);
		float foam = smoothstep(roof-.30-.18*m,roof-.03,y);
		float sides = kind==5 ? smoothstep(0.0,.16,x)*smoothstep(1.0,.84,x) : 1.0;
		col = mix(vec3(.01,.13,.30),tint.rgb*.85,y);
		col = mix(col,vec3(.84,.98,1.0),clamp(vein*.55+foam*foam*.9,0.0,1.0));
		if (kind==1) sides = mix(.5,1.0,round_);
		float torn = smoothstep(age*1.25-.30,age*1.25+.05,m*.6+n*.55);
		cover = body*sides*torn*mix(.46,.86,foam);
		glow = body*sides*torn*mix(.62,1.0,max(foam,vein*.6));
	} else if (kind==2) {
		// Wind, seen by what it carries.
		float lines = 0.0;
		for (int i=0;i<4;i++) {
			float turn = fract(x+y*(.55+.12*float(i))-age*(1.5+.25*float(i))+float(i)*.27+what.z);
			float w = .030-.004*float(i);
			lines += smoothstep(w,.0,abs(turn-.5))*smoothstep(.25,.55,ring(vec2(x*9.0-age*20.0+float(i)*5.0,y*2.0),9.0));
		}
		float ends = smoothstep(0.0,.12,y)*smoothstep(1.0,.78,y)*smoothstep(0.0,.14,age)*smoothstep(1.0,.66,age);
		col = mix(tint.rgb*.5,vec3(.97,.96,1.0),clamp(lines,0.0,1.0));
		ends *= round_;
		cover = .45*clamp(lines,0.0,1.0)*ends;
		glow = clamp(lines,0.0,1.0)*ends;
	} else if (kind==6) {
		// What a shot drags behind it. The school is in the tint's alpha.
		int el = int(tint.a*8.0+.5);
		// It streams: long along the flight, narrow across it.
		float n = ring(vec2(x*7.0,y*2.2-TIME*6.0+seed),7.0)*.58+ring(vec2(x*14.0,y*4.6-TIME*11.0+seed),14.0)*.42;
		float full = smoothstep(.04,.80,abs(dot(normalize(NORMAL),VIEW)));
		float body = smoothstep(y*1.05-.20,y*1.05+.12,n*.86+.16)*mix(.10,1.0,full);
		float heat = clamp((1.12-y*1.45)*mix(.62,1.0,full)+(n-.5)*.75,0.0,1.0);
		if (el==0) {
			col = mix(vec3(.05,.015,.025),vec3(.72,.07,.02),smoothstep(.04,.28,heat));
			col = mix(col,vec3(1.0,.42,.07),smoothstep(.26,.56,heat));
			col = mix(col,vec3(1.0,.95,.72),smoothstep(.66,.96,heat));
		} else if (el==4) {
			// A second somebody has thrown at you: ink outside, a hot wire inside.
			col = mix(vec3(.035,.0,.012),vec3(.66,.02,.07),smoothstep(.16,.46,heat*round_+.12));
			col = mix(col,vec3(1.0,.40,.26),smoothstep(.52,.82,heat*round_+.08));
			body = smoothstep(y-.16,y+.04,n*.55+.42)*mix(.55,1.0,round_);
		} else if (el==1) {
			// Water going too fast to be clear: dark glass, threads of light, foam in front.
			float thread = smoothstep(.055,.0,abs(n-.52))+.7*smoothstep(.045,.0,abs(ring(vec2(x*9.0,y*1.5-TIME*4.6+seed),9.0)-.5));
			float foam = smoothstep(.20,.02,y-(n-.5)*.22);
			col = mix(vec3(.01,.11,.26),tint.rgb*.92,heat);
			col = mix(col,vec3(.88,.99,1.0),clamp(thread*.75*(1.0-y*.6)+foam*.85,0.0,1.0));
			heat = max(heat,max(foam,thread*.8));
		} else {
			float vein = smoothstep(.09,.0,abs(n-.5));
			col = mix(tint.rgb*.28,tint.rgb,heat);
			col = mix(col,vec3(.90,1.0,.86),max(vein*.55,smoothstep(.80,1.0,heat)));
			body *= .62;
		}
		cover = body*mix(.66,.40,heat); glow = body*mix(.60,1.0,heat);
	} else if (kind==4) {
		// A cut that has left the blade. The school is in the tint's alpha.
		float taper = sin(3.1416*x);
		float h = 1.0-(1.0-y)/max(.02,taper*(1.0-age*.55));
		if (h<0.0) discard;
		float grain = noise(vec2(x*9.0+seed,h*13.0));
		float rim = smoothstep(.80,.92,h)*smoothstep(1.0,.975,h);
		int el = int(tint.a*8.0+.5);
		float body = smoothstep(.0,.5,h)*smoothstep(age-.2,age+.1,h*.6+grain*.6);
		vec3 deep = el==0 ? vec3(.62,.06,.03) : el==1 ? vec3(.02,.16,.30) : el==2 ? vec3(.03,.10,.04) : vec3(.16,.13,.28);
		float dens = el==3 ? .30 : .74;
		col = mix(deep,tint.rgb,smoothstep(.35,.95,h+grain*.25-.1));
		cover = body*dens; glow = body*dens;
		float hair = el==3 ? smoothstep(.05,.0,abs(fract(h*4.0)-.5))*smoothstep(.3,.6,grain) : 0.0;
		float edge = max(rim,hair*.7);
		col = mix(col,mix(tint.rgb,vec3(1.0,.995,.96),el==3 ? .72 : .82),edge);
		cover = max(cover,edge*.9); glow = max(glow,edge);
		float f = smoothstep(1.0,.55,age);
		cover *= f; glow *= f;
	}
	if (max(cover,glow)<.012) discard;
	// Light and cover travel separately: the colour is already multiplied.
	ALBEDO = pow(col*clamp(glow,0.0,1.0),vec3(1.9));
	ALPHA = clamp(cover,0.0,1.0);
}
