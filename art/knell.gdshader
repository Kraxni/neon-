shader_type spatial;
render_mode unshaded, cull_back, depth_draw_always, shadows_disabled, fog_disabled;
// The bell. It stands the same way off wherever anybody walks to, because the
// way it is off is not one of the three. Mist comes up it and goes across it.
uniform vec4 deep : source_color = vec4(.2,.15,.2,1.0);
uniform vec4 lamp : source_color = vec4(1.0,.9,.7,1.0);
uniform vec3 lamp_dir = vec3(.30,.15,-1.0);
uniform float body = .55;
// Where it is not: the shape of it, cut out, and the night that is behind.
uniform float missing = 0.0;
uniform float foot = 0.0;
uniform float seen = 1.0;
global uniform vec4 story_haze : source_color;
varying vec3 way;
varying vec3 n;
varying float up;

float hash(vec2 p) { p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float noise(vec2 x) {
	vec2 i = floor(x); vec2 f = fract(x); f = f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}

void vertex() {
	// Its place is counted from the lens, not from the world.
	way = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	n = normalize(mat3(MODEL_MATRIX)*NORMAL);
	up = VERTEX.y;
	VERTEX = (inverse(MODEL_MATRIX)*vec4(way+CAMERA_POSITION_WORLD,1.0)).xyz;
}

void fragment() {
	vec3 d = normalize(way);
	vec3 sun = normalize(lamp_dir);
	vec3 look = -d;
	vec3 m = normalize(n);
	float grey = dot(pow(COLOR.rgb,vec3(1.6)),vec3(.3,.55,.15));
	float glow = 1.0-COLOR.a;
	// Mist: thick at the foot, torn into slow bands higher up.
	vec2 q = vec2(atan(d.x,-d.z)*7.0,d.y*26.0);
	float torn = noise(q*vec2(.55,.8)+vec2(TIME*.012,0.0))*.62+noise(q*vec2(1.4,2.1)-vec2(TIME*.02,3.0))*.38;
	float rise = smoothstep(foot,foot+.95,up+(torn-.5)*.9);
	float thick = body*rise*mix(1.0,smoothstep(.22,.62,torn),.45);
	// Lit from behind and to one side, so it is the edge of it that is bright.
	float side = max(0.0,dot(m,normalize(sun+vec3(.55,.55,.35))));
	float edge = pow(1.0-abs(dot(m,look)),2.6);
	vec3 stuff = mix(deep.rgb*.62,mix(deep.rgb,lamp.rgb,.42),clamp(grey*1.5,0.0,1.0)*.55+side*.55);
	stuff += lamp.rgb*edge*(.10+.55*max(0.0,dot(m,sun*vec3(1,1,0)+vec3(.25,.35,0.0))));
	stuff = mix(stuff,mix(lamp.rgb,vec3(1.0),.35)*1.25,smoothstep(.4,.9,glow));
	if (missing>.5) {
		vec2 g = vec2(atan(d.x,-d.z),d.y)*vec2(74.0,74.0);
		vec2 c = floor(g); float pick = hash(c);
		vec2 at = fract(g)-.5-(vec2(hash(c+3.1),hash(c+7.7))-.5)*.6;
		stuff = mix(vec3(.030,.026,.085),vec3(.10,.09,.24),noise(q*.9+9.0)+.25*edge);
		stuff += vec3(1.0,.95,.86)*step(.66,pick)*exp(-dot(at,at)*150.0)*(.6+.4*sin(TIME*(.8+2.0*pick)+pick*40.0));
		stuff += vec3(.55,.6,.9)*edge*.45;
		thick = min(1.0,rise*1.25)*.94;
	}
	ALBEDO = mix(story_haze.rgb,stuff,.86);
	ALPHA = clamp(thick+glow*.35*rise,0.0,1.0)*seen;
}
