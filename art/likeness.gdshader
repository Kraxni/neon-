shader_type spatial;
render_mode cull_disabled, unshaded, shadows_disabled;

// An earlier you, or a later one: the same body with the time gone out of it.
// Nothing here is see-through. It is woven with holes, more of them where the
// hour it comes from is further off, so it always sorts and never flickers.
uniform vec4 tint : source_color = vec4(1.);
// 0 cloth, 1 the glass of the face, 2 something in the hand
uniform int part = 0;
uniform sampler2D pattern : repeat_disable, filter_linear_mipmap, hint_default_white;
instance uniform float gone = 0.0;
instance uniform float dim = 1.0;
const vec2 DIAL = vec2(.0,1.448);
varying vec3 at;
varying vec3 world;

void vertex() {
	at = part==2 ? VERTEX : vec3(UV2.x,UV2.y,CUSTOM0.x);
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}

float speck(vec3 p) { return fract(sin(dot(floor(p),vec3(12.9898,78.233,37.719)))*43758.5453); }
float cloud(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f*f*(3.-2.*f);
	vec2 e = vec2(0.,1.);
	return mix(mix(mix(speck(i),speck(i+e.yxx),f.x),mix(speck(i+e.xyx),speck(i+e.yyx),f.x),f.y),
		mix(mix(speck(i+e.xxy),speck(i+e.yxy),f.x),mix(speck(i+e.xyy),speck(i+e.yyy),f.x),f.y),f.z);
}
float hand(vec2 p,float turn,float reach,float thick) {
	p = mat2(vec2(cos(turn),-sin(turn)),vec2(sin(turn),cos(turn)))*p;
	float t = clamp(p.y/reach,0.,1.);
	float w = thick*mix(smoothstep(-.10,.34,t),1.-smoothstep(.30,1.02,t),step(.32,t))+.0010;
	return length(vec2(max(abs(p.x)-w,0.),p.y-clamp(p.y,.014,reach)))-.0014;
}

void fragment() {
	// Threads of it rise like smoke; whatever is left of the feet goes first.
	float n = cloud(at*vec3(17.,9.,17.)-vec3(0.,TIME*.55,0.))*.72+cloud(at*41.+vec3(TIME*.2))*.28;
	float low = part==2 ? 0. : smoothstep(.46,.02,at.y)*.78;
	float cut = max(gone*1.12,low);
	if (n<cut) discard;
	float edge = 1.-smoothstep(.0,.11,n-cut);
	mat3 out_ = mat3(INV_VIEW_MATRIX);
	vec3 nn = normalize(out_*(FRONT_FACING ? NORMAL : -NORMAL));
	vec3 view = normalize(out_*VIEW);
	float rim = pow(1.-abs(dot(nn,view)),1.7);
	float lit = smoothstep(-.6,.9,dot(nn,normalize(vec3(-.46,.80,.42))));
	vec4 sheet = part==0 ? texture(pattern,UV) : vec4(.5,.5,1.,.5);
	vec3 pale = mix(vec3(.80,.80,.86),tint.rgb,.42);
	vec3 color = pale*(.20+.46*lit)*mix(.55,1.,sheet.b)+pale*rim*.85;
	if (part==1) {
		vec2 c = at.xy-DIAL+vec2(0.,.030);
		float left = hand(vec2(-c.x,c.y),1.45,.092,.0105);
		float right = hand(c,1.30,.080,.0145);
		float d = min(min(left,right),length(c)-.0088);
		color = vec3(.035,.035,.06)+tint.rgb*(exp(-max(0.,d)*46.)*.6+rim*.3);
		color = mix(color,mix(vec3(1.),tint.rgb,.25)*1.15,smoothstep(.002,-.002,d));
	}
	color += tint.rgb*edge*(.25+.75*smoothstep(.0,.2,gone));
	ALBEDO = color*dim;
}
