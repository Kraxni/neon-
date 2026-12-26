// One handwriting for every mark that says a blow lands here: the floor goes
// dark and cracks, and the cracks light up behind a burning line.
const vec3 COAL = vec3(.050,.004,.014);
const vec3 BLOOD = vec3(.62,.022,.045);
const vec3 EMBER = vec3(1.,.27,.12);
const vec3 WHITE = vec3(1.,.90,.68);

float hash(vec2 p) { return fract(sin(dot(p,vec2(41.3,289.1)))*45758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
float grit(vec2 p) { return noise(p*3.1)*.6+noise(p*8.3)*.4; }

// How near the closest crack between two shards is.
float crack(vec2 p) {
	vec2 tile = floor(p);
	float near = 9.;
	float next = 9.;
	for (int y=-1; y<=1; y++) for (int x=-1; x<=1; x++) {
		vec2 c = vec2(float(x),float(y));
		float d = length(c+vec2(hash(tile+c),hash(tile+c+7.7))-fract(p));
		if (d<near) { next = near; near = d; } else next = min(next,d);
	}
	return next-near;
}

// Colour already multiplied by how much of the floor it covers. Filled is
// where the line has been, wake how lately, march the pattern that says which
// way it comes, edge the rim and glow the light the rim throws inwards.
vec4 burn(vec2 at, float grain, float filled, float wake, float front, float march, float edge, float glow, float hot) {
	float vein = 1.-smoothstep(.02,.085+.05*hot,crack(at*1.45));
	vec3 col = mix(COAL,BLOOD*(.42+.55*grain),filled*(.55+.45*wake)+.10);
	col = mix(col,BLOOD*1.1,march*(.30+.35*filled));
	col = mix(col,EMBER,clamp(vein*filled*(.45+.55*wake+.35*hot),0.,1.));
	col = mix(col,WHITE,clamp(vein*wake*.55*hot,0.,1.));
	float cover = max(clamp(.44+.22*filled+.14*march,0.,.86),vein*filled*.8);
	col = col*cover+EMBER*(glow*.62+front*.85)+WHITE*front*.45;
	col = mix(col,mix(EMBER,WHITE,.30+.4*hot),edge);
	return vec4(col,max(max(cover,edge),front*.75));
}
