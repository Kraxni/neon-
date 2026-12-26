shader_type sky;
uniform float dusk = 0.0;
// The story paints its own weather: heaped clouds lit from the side, a sea of
// them below, and a sun or moon with a crown of light.
uniform float story = 0.0;
uniform float cover = .5;
uniform vec3 lamp : source_color = vec3(1.0,.93,.76);
uniform vec3 lamp_dir = vec3(.30,.34,-1.0);
uniform float lamp_size = .085;
uniform float night = 0.0;
uniform vec3 horizon : source_color = vec3(.99,.85,.77);
// Four rings going out from where the bell is, one for each corner.
uniform float toll = -1.0;
uniform vec3 toll_dir = vec3(0.0,.3,-1.0);
uniform vec3 zenith : source_color = vec3(.11,.32,.75);

float hash(vec2 p) {
	vec3 p3 = fract(p.xyx*.1031);
	p3 += dot(p3,p3.yzx+33.33);
	return fract((p3.x+p3.y)*p3.z);
}
float noise(vec2 p){
	vec2 i = floor(p), f = fract(p);
	f = f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
// Mist lies in long torn layers; nothing in it is round.
float drift(vec2 p) {
	vec2 bend = vec2(noise(p*.7+7.0),noise(p*.7+19.0))-.5;
	p += bend*1.3;
	return noise(p*.55)*.50+noise(p*1.35+4.0)*.28+noise(p*3.1+9.0)*.14+noise(p*7.0)*.08;
}
vec3 weather(vec3 d) {
	float y = d.y;
	vec3 sun = normalize(lamp_dir);
	vec3 col = mix(horizon,mix(horizon,zenith,.62),smoothstep(-.02,.26,y));
	col = mix(col,zenith,smoothstep(.16,.85,y));
	float near = max(0.0,dot(d,sun));
	float radius = length(d-sun);
	float turn = atan(d.x-sun.x,d.y-sun.y);
	float ray = .5+.5*sin(turn*9.0+sin(turn*4.0+TIME*.05)*1.6);
	col += lamp*(pow(near,5.0)*.20+pow(near,40.0)*(.22+.14*ray));
	if (night>0.0 && y>.0) {
		vec2 g = vec2(atan(d.x,d.z)*34.0,y*46.0);
		vec2 cell = floor(g); float h = hash(cell);
		float star = (1.0-smoothstep(.02,.16+.16*hash(cell+3.0),distance(fract(g),vec2(.3+.4*h,.3+.4*fract(h*7.0)))))*step(.80,h);
		col += vec3(1.0,.95,.82)*star*night*smoothstep(.02,.3,y)*(.55+.45*sin(TIME*(1.0+h*2.0)+h*40.0));
	}
	col = mix(col,min(lamp*1.12+.06,vec3(1.0)),1.0-smoothstep(lamp_size-.004,lamp_size+.001,radius));
	// Lit side takes the lamp, shaded side the sky: never plain grey.
	vec3 light = min(vec3(1.0),mix(horizon,lamp,.62)*1.06+.07);
	vec3 shade = mix(horizon,zenith,.50);
	vec3 deep = mix(horizon,zenith,.86);
	vec2 to_sun = normalize(sun.xz)*.30;
	if (y>.0) {
		// High veils, drawn out sideways and lit along one edge.
		vec2 uv = d.xz/(y+.22)*vec2(1.1,2.3)+vec2(.012,.003)*TIME;
		float n = drift(uv);
		float body = smoothstep(.62-cover*.30,.86-cover*.22,n);
		float lit = smoothstep(-.08,.12,n-drift(uv+to_sun));
		vec3 cloud = mix(shade,light,lit*.62+.10)+lamp*pow(near,10.0)*.34;
		col = mix(col,cloud,body*smoothstep(.0,.10,y)*(1.0-smoothstep(.42,.95,y))*.80);
		// Banks of it stand along the edge of the world.
		float far = atan(d.x,d.z);
		float bank = noise(vec2(far*3.2+TIME*.004,1.0))*.6+noise(vec2(far*8.0-TIME*.006,5.0))*.3;
		col = mix(col,mix(horizon,light,.22),(1.0-smoothstep(.0,.05+.13*bank,y))*.86);
	} else {
		// Below there is no ground, only more of it, going down into the dark.
		float down = -y;
		vec2 uv = d.xz/(down+.20)*1.5;
		float low = drift(uv*.7+vec2(.006,.002)*TIME+31.0);
		float n = drift(uv*1.4+vec2(.014,.005)*TIME);
		float lit = smoothstep(-.10,.14,n-drift(uv*1.4+vec2(.014,.005)*TIME+to_sun));
		vec3 bed = mix(deep,shade,smoothstep(.30,.68,low));
		vec3 top = mix(mix(shade,horizon,.35),light,lit*.55);
		vec3 sea = mix(bed,top,smoothstep(.42,.72,n)*.80);
		col = mix(mix(horizon,light,.22),sea,smoothstep(.0,.30,down));
		col = mix(col,mix(deep,zenith,.6),smoothstep(.35,1.0,down)*.62);
	}
	if (toll>.0 && toll<9.0) {
		float a = acos(clamp(dot(d,toll_dir),-1.0,1.0));
		vec3 tint[4] = vec3[](vec3(1.0,.42,.16),vec3(.30,.78,1.0),vec3(.52,.86,.24),vec3(.74,.68,1.0));
		for (int k=0;k<4;k++) {
			float t = toll-.42*float(k);
			if (t<=.0) { continue; }
			float r = t*.80; float e = a-r; float w = .012+.030*r;
			float ring = exp(-e*e/(w*w))+.40*exp((a-r)*5.5)*step(a,r);
			col = mix(col,tint[k]*1.15,clamp(ring*.72*(1.0-smoothstep(1.6,3.6,t)),0.0,1.0));
		}
		col += vec3(1.0,.95,.85)*.8*exp(-a*7.0)*exp(-toll*1.3);
	}
	return col;
}
void sky() {
	if (story>.5) { COLOR = weather(EYEDIR); } else {
	vec3 d = EYEDIR;
	float y = d.y;
	vec3 col = mix(horizon,vec3(.30,.74,.96)*.74+zenith*.26,smoothstep(-.06,.18,y));
	col = mix(col,zenith,smoothstep(.11,.73,y));
	vec3 sun = normalize(vec3(0.19,.16,-1.));
	float radius = length(d-sun);
	col += vec3(.6,.24,.06)*exp(-radius*6.);
	col = mix(col,vec3(1.,.992,.84),1.-smoothstep(.074,.076,radius));
	col += vec3(.45,.43,.36)*(1.-smoothstep(.0008,.0018,abs(radius-.092)));
	float h = abs(y+.055);
	vec2 uv = d.xz/(.07+h)*1.85 + vec2(.018,.005)*TIME;
	float n = noise(uv)+.45*noise(uv*2.2)+.18*noise(uv*5.1);
	vec3 cloud = mix(vec3(.77,.75,.91), vec3(1.,.968,.888), smoothstep(.71,1.,n));
	col = mix(col, cloud, smoothstep(.88,.98,n)*smoothstep(0.,.13,h));
	COLOR = mix(col,vec3(.72,.75,.92),smoothstep(.05,.64,-y)*.56);
	float stars = hash(floor(uv*42.));
	COLOR = mix(COLOR, vec3(.12,.072,.29)+vec3(.58,.19,.26)*n, dusk*.93);
	float glint = smoothstep(.992,1.,stars)*(1.-smoothstep(.0,.31,distance(fract(uv*42.),vec2(.5))));
	COLOR += vec3(1.,.92,.58)*glint*smoothstep(.03,.4,y)*dusk;
	}
}
