shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Every short lived thing a fight throws off, drawn by formula so it stays
// crisp at any size. INSTANCE_CUSTOM is kind, age 0..1, seed, turn.
varying flat int kind;
varying flat float age;
varying flat float seed;
varying vec4 tint;

float hash(vec2 p) { p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
// The strokes of a dial: long and tapering at the quarters, slight between.
float strokes(float a,float r,float top,float long_) {
	float k = a/6.2832*12.0;
	float n = floor(k+.5);
	float big = 1.0-step(.5,abs(n-3.0*floor(n/3.0+.5)));
	float len = long_*mix(.52,1.0,big);
	float t = clamp((top-r)/len,0.0,1.0);
	float w = mix(.013,.030,big)*pow(1.0-t,.8)*smoothstep(0.0,.12,t);
	float d = abs(sin((k-n)*.5236))*r;
	float soft = fwidth(r)+.002;
	return smoothstep(w+soft,w-soft*.4,d)*step(r,top)*step(top-len,r)*step(.0005,w);
}
// A hand of it: a narrow leaf from the pin to its point.
float leaf(vec2 q,float reach,float wide) {
	float t = clamp(q.y/reach,0.0,1.0);
	float w = wide*(t<.25 ? sin(t*6.2832) : cos((t-.25)*2.0944))+.003;
	float soft = fwidth(q.y)+.002;
	return smoothstep(w+soft,w-soft*.4,abs(q.x))*step(0.0,q.y)*step(q.y,reach);
}
float fbm(vec2 p) { return noise(p)*.55+noise(p*2.1+7.3)*.3+noise(p*4.3+2.7)*.15; }

void vertex() {
	kind = int(INSTANCE_CUSTOM.x+.5);
	age = INSTANCE_CUSTOM.y;
	seed = INSTANCE_CUSTOM.z;
	tint = COLOR;
	vec3 at = MODEL_MATRIX[3].xyz;
	if (kind<20) {
		vec3 look = normalize(CAMERA_POSITION_WORLD-at);
		vec3 up; vec3 side;
		if ((kind>=10 && kind<13) || kind==5) {
			// Drawn out along the way they fly.
			up = MODEL_MATRIX[1].xyz;
			side = normalize(cross(up,look)+vec3(1e-5))*length(MODEL_MATRIX[0].xyz);
		} else {
			float a = INSTANCE_CUSTOM.w; float size = length(MODEL_MATRIX[0].xyz);
			vec3 r = normalize(cross(vec3(0,1,0),look)); vec3 u = cross(look,r);
			side = (r*cos(a)+u*sin(a))*size; up = (u*cos(a)-r*sin(a))*size;
		}
		vec3 world = at+side*VERTEX.x+up*VERTEX.y+look*(kind==2 || kind==12 ? .35 : (kind==13 || kind==14 ? .28 : .05));
		VERTEX = (inverse(MODEL_MATRIX)*vec4(world,1.0)).xyz;
	}
}

void fragment() {
	vec2 p = UV*2.0-1.0;
	float r = length(p);
	float a = atan(p.y,p.x);
	vec3 col = tint.rgb;
	float alpha = 0.0;
	float out_ = 1.0-age;
	if (kind==0) {
		// Dust: torn by its own turning, thick at the heart, gone at the rim.
		vec2 q = p*1.5+seed*19.0;
		float torn = fbm(q+vec2(fbm(q*1.3+age*1.1),fbm(q*1.3+4.7-age*.9))*1.4);
		float body = smoothstep(1.0,.12,r+(torn-.5)*.9);
		alpha = body*(.55+.75*torn)*smoothstep(0.0,.06,age+.02)*pow(out_,.85);
		float light = smoothstep(-.7,.7,(1.0-UV.y*2.0)+(torn-.5)*1.4);
		col = tint.rgb*mix(vec3(.62,.58,.68),vec3(1.08,1.05,1.0),light);
	} else if (kind==1) {
		// Soft light.
		alpha = pow(max(0.0,1.0-r),2.2)*out_;
	} else if (kind==2) {
		// A glint: two unequal crossed hairlines on a hot point.
		float lean = (seed-.5)*.5;
		vec2 q = vec2(cos(lean)*p.x-sin(lean)*p.y,sin(lean)*p.x+cos(lean)*p.y);
		float shut = 1.0-pow(age,1.6);
		float w = .055*shut;
		float a1 = smoothstep(w*pow(max(0.0,1.0-abs(q.x)),1.5)+.002,0.0,abs(q.y))*step(abs(q.x),1.0);
		float a2 = smoothstep(w*pow(max(0.0,1.0-abs(q.y)/.62),1.5)+.002,0.0,abs(q.x))*step(abs(q.y),.62);
		float core = smoothstep(.20*shut+.01,.05*shut,r);
		float halo = pow(max(0.0,1.0-r),3.2)*.40*shut;
		alpha = max(max(a1,a2),max(core,halo));
		col = mix(tint.rgb,vec3(1.0,.99,.93),max(core,max(a1,a2)*.8));
	} else if (kind==3) {
		// A ring that thins as it leaves.
		float w = .046*out_*out_+.006;
		float ring = smoothstep(w,w*.3,abs(r-(.92-w)));
		alpha = ring*smoothstep(0.0,.25,out_);
		col = mix(tint.rgb,vec3(1.0),smoothstep(.55,1.0,ring)*.6);
	} else if (kind==4) {
		// Flame lick: a hot heart, a red skin and a wisp of black.
		vec2 q = p; q.x += (noise(vec2(p.y*2.2+age*5.0,seed*31.0))-.5)*.75*(1.0-UV.y);
		float edge = sqrt(max(0.0,1.0-q.y*q.y))*(.22+.48*UV.y)-.22*noise(q*3.4+vec2(seed*9.0,age*7.0));
		float inside = edge-abs(q.x);
		alpha = smoothstep(0.0,.06,inside)*smoothstep(age*1.15-.15,age*1.15,fbm(p*2.2+seed*11.0)+.25*UV.y);
		float heat = clamp(inside*2.6+.30-age*.55,0.0,1.0);
		col = mix(vec3(.09,.02,.03),vec3(.80,.10,.03),smoothstep(.04,.24,heat));
		col = mix(col,tint.rgb,smoothstep(.20,.45,heat));
		col = mix(col,vec3(1.0,.93,.66),smoothstep(.48,.80,heat));
	} else if (kind==5) {
		// A drop, drawn out by its own speed.
		float w = .62*sqrt(max(0.0,1.0-p.y*p.y))*(.45+.55*(1.0-UV.y));
		alpha = smoothstep(w,w*.72,abs(p.x))*smoothstep(0.0,.2,out_);
		col = mix(tint.rgb*.55,tint.rgb,smoothstep(-.6,.6,p.x));
		col = mix(col,vec3(1.0),smoothstep(.30,.10,length((p-vec2(.14,-.35))*vec2(1.6,.8))));
	} else if (kind==6) {
		// A leaf turning over and over as it falls.
		float flip = cos(age*(9.0+seed*8.0)+seed*6.0);
		float w = .34*sin(3.1416*pow(clamp(UV.y,0.0,1.0),.8))*(.18+.82*abs(flip));
		alpha = smoothstep(w,w-.05,abs(p.x+.05*sin(UV.y*4.0)))*smoothstep(0.0,.25,out_);
		col = tint.rgb*(flip>0.0 ? 1.0 : .52)*(p.x>0.0 ? 1.0 : .72)+.18*smoothstep(.035,.0,abs(p.x))*tint.rgb;
	} else if (kind==7) {
		// A crescent of wind: thin at both ends, and a fainter one inside it.
		float turn = fract(a/6.2832+age*.55+seed);
		float along = turn/.40;
		float body = sin(3.1416*pow(clamp(along,0.0,1.0),.75));
		float w = .085*body*(1.0-.6*age);
		float one = smoothstep(w,w*.25,abs(r-.86+.20*along))*step(.03,body);
		float two = smoothstep(w*.6,w*.1,abs(r-.62+.20*along))*step(.03,body)*.5;
		alpha = max(one,two)*smoothstep(0.0,.35,out_);
		col = mix(tint.rgb,vec3(1.0),.55*one);
	} else if (kind==8) {
		// Clock face, for things that stop.
		float rim = smoothstep(.045,.012,abs(r-.90));
		float ticks = strokes(a,r,.82,.26);
		float hand = leaf(-p,.50,.055);
		vec2 q = vec2(cos(age*9.0)*p.x-sin(age*9.0)*p.y,sin(age*9.0)*p.x+cos(age*9.0)*p.y);
		hand = max(max(hand,leaf(-q,.70,.040)),smoothstep(.075,.055,r));
		alpha = max(max(rim,ticks),hand)*smoothstep(0.0,.4,out_);
	} else if (kind==9) {
		// Ink, spat: one thick drop still letting go of two smaller ones.
		float far_ = .34+.42*age;
		float turn = seed*6.2832;
		vec2 c1 = vec2(cos(turn),sin(turn))*far_;
		vec2 c2 = vec2(cos(turn+2.4+seed),sin(turn+2.4+seed))*far_*.92;
		float d0 = length(p*vec2(1.0,.92))-.40*(1.0-.35*age);
		float d1 = length(p-c1)-.17*(1.0-.4*age);
		float d2 = length(p-c2)-.11*(1.0-.4*age);
		// Thick stuff: near things pull together before they touch.
		float k = .20*(1.0-.7*age);
		float h1 = clamp(.5+.5*(d1-d0)/k,0.0,1.0);
		float d = mix(d1,d0,h1)-k*h1*(1.0-h1);
		float h2 = clamp(.5+.5*(d2-d)/k,0.0,1.0);
		d = mix(d2,d,h2)-k*h2*(1.0-h2);
		alpha = smoothstep(.03,-.02,d)*smoothstep(0.0,.3,out_);
		// Round, wet, lit from above: a bright bead and a violet underside.
		float round_ = clamp(-d/.34,0.0,1.0);
		col = mix(tint.rgb*1.5+vec3(.05,.03,.10),tint.rgb*.75,smoothstep(0.0,.55,round_));
		col += vec3(.75,.74,.95)*smoothstep(.13,.05,length((p-vec2(-.13,-.17))*vec2(1.0,1.5)));
		col += vec3(.16,.12,.30)*smoothstep(.30,.0,round_)*smoothstep(-.1,.6,p.y);
	} else if (kind==10) {
		// Spark, hottest at the head.
		float w = pow(UV.y,.0)*(1.0-UV.y)*.9+.04;
		w *= smoothstep(0.0,.12,UV.y);
		alpha = smoothstep(w,w*.35,abs(p.x))*smoothstep(1.0,.75,age);
		col = mix(tint.rgb,vec3(1.0,.98,.9),smoothstep(w*.7,0.0,abs(p.x))*(1.0-UV.y));
	} else if (kind==11) {
		// Speed line.
		alpha = smoothstep(1.0,.2,abs(p.x))*sin(3.1416*UV.y)*out_*.8;
	} else if (kind==12) {
		// The cut itself: a sliver of light that opens and is gone.
		float open_ = smoothstep(0.0,.22,age);
		float along = p.y/max(.05,open_);
		float w = .30*pow(max(0.0,1.0-along*along),1.4)*(1.0-smoothstep(.25,1.0,age)*.92);
		float bow = p.x-.16*along*along*(seed>.5 ? 1.0 : -1.0)+.08;
		float d = abs(bow);
		alpha = smoothstep(w,w*.80,d)*step(abs(along),1.0);
		// Black outside, the school next, white inside.
		col = mix(tint.rgb*.12,tint.rgb,smoothstep(w*.86,w*.60,d));
		col = mix(col,vec3(1.0,.995,.96),smoothstep(w*.46,w*.26,d));
	} else if (kind==13) {
		// One white instant, and thin lines leaving it at uneven lengths.
		float k = 11.0+floor(seed*3.99);
		float turn = (a+seed*6.0)/6.2832*k;
		float n = mod(floor(turn),k);
		float tall = .42+.56*pow(hash(vec2(n,seed*9.0)),1.4);
		float across = abs(fract(turn)-.5)/k*6.2832*r;
		float inner = 1.02*tall*smoothstep(.10,1.0,age);
		float width = .058*(1.0-r/tall)*(1.0-.5*age);
		float ray = smoothstep(width,width*.35,across)*step(r,tall)*smoothstep(inner-.10,inner+.02,r);
		float heart = pow(max(0.0,1.0-r/.40),1.6)*smoothstep(.42,.0,age)*1.5;
		alpha = clamp(ray+heart,0.0,1.0);
		col = mix(tint.rgb,vec3(1.0,.985,.93),clamp(heart*1.2+smoothstep(.62,.10,r),0.0,1.0));
	} else if (kind==14) {
		// The five-pointed kind, for whoever is seeing them.
		float t = mod(a+3.1416*.5,1.25664)-.62832;
		float star = r*cos(t)+r*abs(sin(t))*1.7-.80;
		alpha = smoothstep(.05,0.0,star);
		col = mix(vec3(1.0,.98,.82),tint.rgb,smoothstep(-.62,-.10,star));
		col *= mix(1.0,.5,smoothstep(-.17,-.09,star));
	} else if (kind==15) {
		// One mark off the edge of a dial.
		float d = abs(p.x)*3.4+abs(p.y)*1.05;
		alpha = max(smoothstep(1.0,.86,d),pow(max(0.0,1.0-r),2.0)*.35);
		col = mix(vec3(1.0,.98,.88),tint.rgb,smoothstep(.2,.8,d));
	} else if (kind==24) {
		// A clock face let into the floor, wound to a time that has gone.
		float open_ = smoothstep(0.0,.22,age);
		float R = r/max(.05,open_);
		float rim = smoothstep(.030,.006,abs(R-.93))+smoothstep(.014,.003,abs(R-.80))*.7;
		float ticks = strokes(a,R,.74,.24);
		float spin = age*7.0*(seed>.5 ? 1.0 : -1.0)+seed*6.0;
		vec2 q = vec2(cos(spin)*p.x-sin(spin)*p.y,sin(spin)*p.x+cos(spin)*p.y)/max(.05,open_);
		vec2 s = vec2(cos(spin*.2)*p.x-sin(spin*.2)*p.y,sin(spin*.2)*p.x+cos(spin*.2)*p.y)/max(.05,open_);
		float hand = max(max(leaf(q,.64,.032),leaf(s,.42,.048)),smoothstep(.06,.045,R));
		alpha = clamp(rim+ticks+hand,0.0,1.0)*smoothstep(1.0,.62,age)*.95+.14*smoothstep(.93,.90,R)*smoothstep(1.0,.3,age);
		col = mix(tint.rgb,vec3(1.0,.98,.9),clamp(hand+ticks,0.0,1.0)*.6);
	} else if (kind==20) {
		// Shockwave along the floor, torn at the back.
		float w = mix(.13,.016,age);
		float back = r-(.97-w);
		float torn = fbm(vec2(a*3.2+seed*9.0,r*5.0-age*3.0));
		float body = smoothstep(0.0,w,back)*step(r,.97);
		alpha = smoothstep(.28,.55,body*1.15-torn*.42)*smoothstep(0.0,.45,out_)*.8;
		col = mix(tint.rgb,vec3(1.0,.99,.94),smoothstep(.72,.98,body));
	} else if (kind==21) {
		// Cracks: they stay a moment, then heal.
		float n = 7.0;
		float sector = floor(a/6.2832*n+.5)/n*6.2832+(hash(vec2(floor(a/6.2832*n+.5),seed))-.5)*.5;
		float bend = (noise(vec2(r*7.0,sector*5.0+seed*9.0))-.5)*.30;
		float across = abs(sin(a-sector-bend))*r;
		float len = .55+.42*hash(vec2(sector,seed+3.0));
		float line = smoothstep(.055*(1.0-r/len),.0,across-.004)*step(r,len);
		float hub = smoothstep(.17,.10,r+.05*noise(p*9.0+seed));
		alpha = max(line,hub)*smoothstep(0.0,.45,out_)*.85;
		col = mix(tint.rgb*.28,tint.rgb*1.2,smoothstep(.5,0.0,age)*smoothstep(.02,.0,across));
	} else if (kind==22) {
		// A stain with a bright rim.
		float lobes = .70+.10*sin(a*4.0+seed*9.0)+.08*sin(a*7.0-seed*13.0)+.05*sin(a*11.0+seed*3.0);
		float body = smoothstep(lobes,lobes-.05,r);
		alpha = body*smoothstep(age-.06,age+.04,fbm(p*2.4+seed*5.0)+.2)*.8;
		col = mix(tint.rgb,tint.rgb*1.35+.1,smoothstep(lobes-.16,lobes-.06,r));
	} else if (kind==23) {
		// Vines or frost, curling out from the middle.
		float arms = 0.0;
		for (int i=0;i<3;i++) {
			float t = a+float(i)*2.0944+r*(2.4+seed)*(i==1 ? -1.0 : 1.0)+seed*6.0;
			arms = max(arms,smoothstep(.10,.03,abs(sin(t*1.5))*r)*step(r,smoothstep(0.0,.3,age)*.95));
		}
		alpha = arms*smoothstep(0.0,.4,out_)*smoothstep(.06,.14,r);
		col = mix(tint.rgb,vec3(1.0),.25*smoothstep(.4,1.0,r));
	}
	if (alpha<.01) discard;
	ALBEDO = pow(col,vec3(1.9));
	ALPHA = clamp(alpha*tint.a,0.0,1.0);
}
