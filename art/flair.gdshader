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
		if (kind>=10 && kind<13) {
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
		// Impact star.
		// Needles of light of unequal length around a hot core.
		float k = 7.0+floor(seed*3.99);
		float turn = (a+seed*6.0)/6.2832*k;
		float cell = floor(turn);
		float off = abs(fract(turn)-.5)*6.2832/k*r;
		float len = (.42+.56*hash(vec2(mod(cell,k),seed*7.0)))*(1.0-pow(age,2.0)*.35);
		float w = .115*pow(max(0.0,1.0-r/len),1.25)*(1.0-age*.7);
		float ray = smoothstep(w,w*.35,off)*step(r,len);
		float core = smoothstep(.26,.10,r)*(1.0-age*.6);
		float halo = pow(max(0.0,1.0-r),3.0)*.35;
		alpha = max(max(ray,core),halo)*smoothstep(1.0,.65,age);
		col = mix(tint.rgb,vec3(1.0,.99,.93),max(core,ray*.7));
	} else if (kind==3) {
		// A ring that thins as it leaves.
		float w = .24*out_*out_+.012;
		float ring = smoothstep(w,w*.3,abs(r-(.92-w)));
		alpha = ring*smoothstep(0.0,.25,out_);
		col = mix(tint.rgb,vec3(1.0),smoothstep(.55,1.0,ring)*.6);
	} else if (kind==4) {
		// Flame lick.
		vec2 q = p; q.x += (noise(vec2(p.y*2.2+age*5.0,seed*31.0))-.5)*.55*(1.0-UV.y);
		float edge = sqrt(max(0.0,1.0-q.y*q.y))*(.30+.55*UV.y)-.15*noise(q*3.0+vec2(seed*9.0,age*7.0));
		float body = smoothstep(0.0,.08,edge-abs(q.x));
		alpha = body*smoothstep(age*1.15-.15,age*1.15,fbm(p*2.2+seed*11.0)+.25*UV.y);
		float core = smoothstep(.12,.42,edge-abs(q.x));
		col = mix(tint.rgb,vec3(1.0,.86,.32),core);
		col = mix(col,vec3(1.0,.98,.82),smoothstep(.35,.6,edge-abs(q.x)));
	} else if (kind==5) {
		// Water bead.
		float body = smoothstep(.86,.78,r);
		alpha = body*(.45+.55*smoothstep(.45,.85,r))*smoothstep(0.0,.2,out_);
		col = mix(tint.rgb,vec3(1.0),smoothstep(.26,.16,length(p-vec2(-.3,-.34)))+.35*smoothstep(.6,.86,r));
	} else if (kind==6) {
		// Leaf.
		float w = .42*sin(3.1416*clamp(UV.y,0.0,1.0));
		alpha = smoothstep(w,w-.06,abs(p.x))*smoothstep(0.0,.2,out_);
		col = tint.rgb*(p.x>0.0 ? 1.08 : .82)+.25*smoothstep(.05,.0,abs(p.x));
	} else if (kind==7) {
		// A curl of wind.
		float turn = fract(a/6.2832+r*1.35-age*.9+seed);
		float band = smoothstep(.0,.35,turn)*smoothstep(.62,.40,turn);
		alpha = band*smoothstep(1.0,.72,r)*smoothstep(.16,.34,r)*out_;
		col = mix(tint.rgb,vec3(1.0),.45*band);
	} else if (kind==8) {
		// Clock face, for things that stop.
		float rim = smoothstep(.10,.05,abs(r-.88));
		float ticks = step(.92,cos(a*12.0))*step(.66,r)*step(r,.84);
		float hand = step(abs(p.x),.045)*step(-.62,p.y)*step(p.y,.02);
		vec2 q = vec2(cos(age*9.0)*p.x-sin(age*9.0)*p.y,sin(age*9.0)*p.x+cos(age*9.0)*p.y);
		hand = max(hand,step(abs(q.x),.035)*step(-.78,q.y)*step(q.y,.02));
		alpha = max(max(rim,ticks),hand)*smoothstep(0.0,.4,out_);
	} else if (kind==9) {
		// Ink spat.
		float lobes = .52+.26*pow(abs(sin(a*2.5+seed*20.0)),3.0)+.12*sin(a*7.0+seed*8.0);
		alpha = smoothstep(lobes,lobes-.06,r)*smoothstep(0.0,.3,out_);
		col = tint.rgb+.55*smoothstep(.2,.1,length(p-vec2(-.18,-.22)));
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
		alpha = smoothstep(w,w*.45,abs(bow))*step(abs(along),1.0);
		col = mix(tint.rgb,vec3(1.0,.995,.96),smoothstep(w*.62,w*.22,abs(bow)));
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
		float rim = smoothstep(.045,.015,abs(R-.92))+smoothstep(.02,.006,abs(R-.78))*.7;
		float ticks = smoothstep(.10,.05,abs(fract(a/6.2832*12.0+.5)-.5)*R*.52)*step(.60,R)*step(R,.74);
		float spin = age*7.0*(seed>.5 ? 1.0 : -1.0)+seed*6.0;
		vec2 q = vec2(cos(spin)*p.x-sin(spin)*p.y,sin(spin)*p.x+cos(spin)*p.y)/max(.05,open_);
		vec2 s = vec2(cos(spin*.2)*p.x-sin(spin*.2)*p.y,sin(spin*.2)*p.x+cos(spin*.2)*p.y)/max(.05,open_);
		float hand = max(step(abs(q.x),.022)*step(0.0,q.y)*step(q.y,.62),step(abs(s.x),.036)*step(0.0,s.y)*step(s.y,.42));
		alpha = clamp(rim+ticks+hand,0.0,1.0)*smoothstep(1.0,.62,age)*.95+.20*step(R,.92)*smoothstep(1.0,.3,age);
		col = mix(tint.rgb,vec3(1.0,.98,.9),clamp(hand+ticks,0.0,1.0)*.6);
	} else if (kind==20) {
		// Shockwave along the floor, torn at the back.
		float w = mix(.24,.022,age);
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
