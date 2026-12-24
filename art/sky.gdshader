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
// Round heads packed side by side, the way a cauliflower grows.
float puffs(vec2 p) {
	vec2 i = floor(p), f = fract(p); float best = 0.0;
	for (int y=-1;y<=1;y++) for (int x=-1;x<=1;x++) {
		vec2 c = vec2(float(x),float(y)); float h = hash(i+c);
		vec2 q = c+vec2(h,fract(h*17.3))-f;
		best = max(best,1.0-dot(q,q)*(1.05+.7*fract(h*5.1)));
	}
	return max(best,0.0);
}
float heap(vec2 p) {
	return noise(p*.62)*.42+puffs(p*1.5)*.30+puffs(p*3.7+4.0)*.15+puffs(p*8.3+9.0)*.07;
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
	vec3 light = mix(horizon,lamp,.55)*1.05+.10;
	vec3 shade = mix(horizon,zenith,.58);
	vec2 to_sun = normalize(sun.xz)*.16;
	if (y>.015) {
		vec2 uv = d.xz/(y+.30)*2.3+vec2(.010,.004)*TIME;
		float n = heap(uv);
		float edge = 1.0-cover*.62;
		float body = smoothstep(edge-.30,edge-.21,n);
		float lit = smoothstep(-.07,.09,n-heap(uv+to_sun*.6));
		vec3 cloud = mix(shade,light,lit*.8+.2*smoothstep(.0,.25,n-edge+.3));
		cloud += lamp*pow(near,8.0)*.35*(1.0-body*.5);
		col = mix(col,cloud,body*smoothstep(.015,.16,y)*(1.0-smoothstep(.55,1.0,y)*.6));
	} else {
		float down = max(.0,-y);
		vec2 uv = d.xz/(down+.24)*1.75+vec2(.016,.006)*TIME;
		float n = heap(uv);
		float lit = smoothstep(-.09,.10,n-heap(uv+to_sun*.6));
		vec3 sea = mix(shade*.92,light,lit);
		// Between the heaps one can see all the way down.
		sea = mix(mix(zenith,shade,.45),sea,smoothstep(.34,.46,n));
		col = mix(col,sea,smoothstep(.0,.13,down));
		col = mix(col,mix(shade,zenith,.35),smoothstep(.35,1.0,down)*.45);
	}
	return mix(horizon*1.02,col,smoothstep(.0,.045,abs(y)));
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
