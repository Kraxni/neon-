shader_type spatial;
render_mode cull_back, specular_disabled;

// What the two heroes are made of. The shape of every fold and stitch comes
// from one sheet per hero, painted by tools/blender/heroes.py: the bent normal
// in red and green, the shade in blue, worn edges and deep seams in alpha.
// The key light is their own, so that they read from every side at any hour;
// a restrained part of the real light and its shadows anchors them.
uniform vec4 dye : source_color = vec4(1.0);
// 0 wool, 1 felt, 2 brass, 3 the glass of the face, 4 the scarf, 5 thread, 6 leather
uniform int surface = 0;
uniform float magic = 0.;
uniform vec4 accent : source_color = vec4(1.0);
uniform sampler2D pattern : repeat_disable, filter_linear_mipmap_anisotropic, hint_default_white;
#include "relief.gdshaderinc"
const int MADE[7] = { 2,2,1,4,2,2,3 };
const float SIZE[7] = { 7.0,9.0,2.4,1.0,6.5,8.0,3.2 };
const float GRAIN[7] = { .26,.07,.10,.0,.28,.0,.20 };
// The face: two lights behind dark glass.
uniform float opening = 1.;
uniform float arch = .0;
uniform float width = 1.;
uniform float focus = .0;
uniform float lean = .0;
uniform vec2 look = vec2(0.);
const vec2 EYE = vec2(.128,1.142);
varying vec3 at;
// The hood: ears dipped in a second colour, and a strip of it let in over the
// crown, wide enough at the back to carry the seal. Drawn, so it is always sharp.
uniform vec4 panel : source_color = vec4(0.);
uniform vec4 trim : source_color = vec4(1.);
// The dipped part of an ear: which way it points, and from how far along.
uniform vec3 dip = vec3(0.,1.,9.);

void vertex() {
	// Where every point rests before anything moves.
	at = vec3(UV2.x,UV2.y,CUSTOM0.x);
}

// Distances: into the coloured cloth, and from the line of its piping.
vec2 pieced(vec3 p) {
	float q = atan(-p.z,p.y-1.15)/PI;
	float half_ = (.050+.092*exp(-pow((q-.455)/.150,2.)))*sqrt(clamp((q+.300)/.24,0.,1.));
	float strip = half_-abs(p.x);
	// The strip belongs to the hood and not to the ears.
	strip = min(strip,(.62-abs(p.x)*1.2-abs(p.y-1.15))*4.);
	float side = abs(p.x);
	float tip = dot(vec2(side,p.y),dip.xy)-dip.z+.0045*sin(dot(vec2(side,p.y),vec2(-dip.y,dip.x))*95.+p.z*70.);
	return vec2(max(strip,tip),abs(strip-.013));
}

float star(vec2 p) {
	vec2 cell = floor(p);
	vec3 h = fract(sin(vec3(dot(cell,vec2(127.1,311.7)),dot(cell,vec2(269.5,183.3)),dot(cell,vec2(419.2,371.9))))*43758.5453);
	float d = length(p-cell-.2-.6*h.xy);
	return step(.62,h.z)*smoothstep(.10*h.z,.0,d)*(.55+.45*sin(TIME*(1.+2.*h.x)+h.y*40.));
}

// How much of an eye there is here, and how much of its glow.
vec2 lamp(vec2 p,out vec2 q) {
	float side = p.x<0. ? -1. : 1.;
	q = p-vec2(side*EYE.x,EYE.y)-look;
	q.x *= side;
	q = mat2(vec2(cos(lean),-sin(lean)),vec2(sin(lean),cos(lean)))*q;
	q.x /= max(.3,width);
	q.y -= arch*(.030-19.*q.x*q.x);
	vec2 size = vec2(.072,.104*opening+.008);
	vec2 k = q/size;
	float d = (length(k)-1.)*min(size.x,size.y);
	float aa = max(fwidth(d),.0008);
	q = k;
	return vec2(smoothstep(aa,-aa,d),exp(-max(0.,d)*26.));
}

void fragment() {
	vec4 cut = texture(pattern,UV);
	vec2 bend = cut.rg*2.-1.;
	vec3 smooth_n = normalize(NORMAL);
	if(surface != 3) NORMAL = normalize(TANGENT*bend.x+BINORMAL*bend.y+smooth_n*sqrt(max(.02,1.-dot(bend,bend))));
	float ao = cut.b;
	float worn = cut.a*2.-1.;
	vec3 px = dFdx(at);
	vec3 py = dFdy(at);
	vec3 bent = NORMAL;
	float near = (1.0-smoothstep(7.0,15.0,-VERTEX.z))*story_relief;
	vec4 made = vec4(.5);
	if (near>.01 && GRAIN[surface]>.0) {
		made = relief(MADE[surface],normalize(cross(px,py)+vec3(1e-9)),SIZE[surface],near*GRAIN[surface],at,px,py,dFdx(VERTEX),dFdy(VERTEX),bent);
		NORMAL = bent;
	}
	mat3 out_ = mat3(INV_VIEW_MATRIX);
	vec3 n = normalize(out_*NORMAL);
	vec3 view = normalize(out_*VIEW);
	vec3 r = reflect(-view,n);
	float v = clamp(dot(n,view),0.,1.);
	vec3 sun = normalize(vec3(-.46,.80,.42));
	float wrap = smoothstep(-.42,.86,dot(n,sun));
	float sky = smoothstep(-.9,.95,n.y);
	float rim = pow(1.-v,3.);
	// Light that comes round from behind, stronger towards the sky.
	float back = rim*smoothstep(-.25,.75,dot(n,normalize(vec3(.62,.55,-.55)))+.25*n.y);
	vec3 key = mix(vec3(.40,.38,.62),vec3(1.08,.99,.88),clamp(.30*sky+.72*wrap,0.,1.))*(surface==1 ? .93 : 1.);
	vec3 half_way = normalize(sun+view);
	vec3 ink = dye.rgb;
	if(surface == 1 && panel.a>.0) {
		vec2 cloth = pieced(at);
		float aa = max(fwidth(cloth.x),.0006);
		ink = mix(ink,panel.rgb,smoothstep(-aa,aa,cloth.x));
		ink = mix(ink,trim.rgb,smoothstep(.0052+aa,.0052-aa,cloth.y));
	}
	// Threadbare edges are lighter, the bottom of a seam is darker.
	ink *= 1.+worn*(surface==2 ? .35 : .62);
	vec3 color;
	float diffuse = .16;
	if(surface == 2) { // Brass
		float lie = r.y+.10*r.x;
		vec3 room = mix(vec3(.20,.10,.10),vec3(.62,.38,.24),smoothstep(-.8,-.05,lie));
		room = mix(room,vec3(1.45,1.22,.86),smoothstep(-.05,.34,lie));
		room = mix(room,vec3(.88,.78,.72),smoothstep(.42,.95,lie));
		color = ink*room*(.94+.3*wrap)+vec3(1.,.86,.55)*pow(max(0.,dot(n,half_way)),70.)*.9;
		color += accent.rgb*magic*.35;
		diffuse = .05;
	} else if(surface == 3) {
		// Deep behind the glass there is a night with a few stars in it.
		vec2 p = at.xy;
		vec2 drift = (view*mat3(vec3(1,0,0),vec3(0,1,0),vec3(0,0,1))).xy;
		float down = smoothstep(1.34,.86,p.y);
		vec3 deep = mix(ink*.42,ink*1.15+accent.rgb*.05,down);
		deep += vec3(.75,.85,1.)*(star((p-VIEW.xy*.05)*23.)*.55+star((p-VIEW.xy*.10+3.)*13.)*.35)*smoothstep(.98,1.2,p.y+.10*abs(p.x));
		vec2 q;
		vec2 e = lamp(p,q);
		vec3 warm = mix(vec3(1.10,1.04,.90),accent.rgb*1.05+.12,smoothstep(.1,-1.15,q.y)*.62);
		warm += .30*smoothstep(.55,.0,length((q-vec2(-.28,.36))/vec2(.55,.40)))+.10*focus;
		vec3 halo = mix(accent.rgb,vec3(1.,.93,.78),.35);
		deep += halo*(e.y*e.y*.55+.10*e.y)*(.35+.65*opening);
		color = mix(deep,warm,e.x);
		// Warmth in the cheeks.
		vec2 c = (vec2(abs(p.x)-look.x*sign(p.x),p.y)-vec2(.226,1.047))/vec2(.044,.024);
		color = mix(color,vec3(1.,.50,.47),.62*smoothstep(1.25,.35,length(c))*(1.-e.x));
		color *= mix(.55,1.,smoothstep(.05,.5,ao));
		// The window across the top of it, and the bright edge of the glass.
		float pane = smoothstep(.30,.60,r.y)*smoothstep(.98,.80,r.y);
		color += vec3(.50,.62,.95)*pane*(.16+.34*rim);
		color += vec3(1.,.97,.9)*pow(max(0.,dot(r,normalize(vec3(-.40,.70,.62)))),90.)*.55;
		color += mix(vec3(.30,.40,.85),accent.rgb,.4)*rim*.55+accent.rgb*magic*.10;
		diffuse = .0;
	} else {
		color = ink*key;
		// Light sinks into cloth and comes out warmer at the edge of the shade.
		float turn = smoothstep(.0,.35,wrap)*smoothstep(.85,.35,wrap);
		color += ink*ink*vec3(.30,.13,.12)*turn;
		if(surface == 6) { // Leather
			color += vec3(1.,.90,.78)*(pow(max(0.,dot(n,half_way)),26.)*.30*(.6+made.a)+.10*smoothstep(.2,.8,r.y)*(.3+rim));
			color += ink*back*.8;
			diffuse = .12;
		} else {
			// The nap of the cloth catches light along every outline.
			float nap = pow(1.-v,2.2);
			vec3 fuzz = mix(ink,vec3(1.,.95,.9),surface==1 ? .55 : .28);
			color += fuzz*nap*(.10+.26*sky)*(surface==1 ? .55 : 1.);
			color += (ink*.5+vec3(.20,.17,.16))*back*1.1;
		}
		if(surface == 1) {
			color += accent.rgb*(.5*rim+.12)*magic;
			diffuse = .07;
		}
		if(surface == 4) color += ink*magic*.34;
	}
	color *= 1.0+(made.b-.5)*.30*near*float(surface!=2 && surface!=3);
	// Whatever is sheltered falls into a violet shade, never into grey.
	if(surface != 3) color *= mix(vec3(.34,.27,.47),vec3(1.),smoothstep(.02,.86,ao));
	ALBEDO = diffuse*ink;
	EMISSION = color;
}

void light(){
	DIFFUSE_LIGHT += ALBEDO*smoothstep(-.4,.83,dot(NORMAL,LIGHT))*ATTENUATION;
}
