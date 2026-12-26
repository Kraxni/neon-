shader_type spatial;
render_mode cull_back, specular_disabled;

// What the two walkers are made of. The shape of every fold and stitch comes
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
global uniform vec4 story_sky : source_color;
const int MADE[7] = { 2,2,1,4,2,2,3 };
const float SIZE[7] = { 7.0,8.0,2.4,1.0,6.5,8.0,3.2 };
const float GRAIN[7] = { .16,.08,.10,.0,.14,.0,.14 };
// The face: a dial with no numbers, and two hands that never agree on the
// hour. What they feel shows in how they lie.
uniform float opening = 1.;
uniform float arch = .0;
uniform float width = 1.;
uniform float focus = .0;
uniform float lean = .0;
uniform vec2 look = vec2(0.);
const vec2 DIAL = vec2(.0,1.448);
varying vec3 at;
void vertex() {
	// Where every point rests before anything moves.
	at = vec3(UV2.x,UV2.y,CUSTOM0.x);
}

// A blade that swells a third of the way along and ends in a point.
float hand(vec2 p,float turn,float reach,float thick) {
	p = mat2(vec2(cos(turn),-sin(turn)),vec2(sin(turn),cos(turn)))*p;
	float t = clamp(p.y/reach,0.,1.);
	float w = thick*mix(smoothstep(-.10,.34,t),1.-smoothstep(.30,1.02,t),step(.32,t))+.0010;
	return length(vec2(max(abs(p.x)-w,0.),p.y-clamp(p.y,.014,reach)))-.0014;
}

// The back of the hood is what the player looks at all day: one seam from the
// brow to the nape, laced by hand, and under the crown a dial with a piece
// missing, sewn in the colour of whatever is awake.
// Returns seam, thread, dial.
vec3 sewn(vec3 p) {
	float behind = smoothstep(.02,-.05,p.z)*smoothstep(1.20,1.24,p.y);
	float over = smoothstep(1.56,1.62,p.y);
	float along = atan(p.y-1.40,-p.z)*.20;
	float aa = max(fwidth(p.x),.0004);
	vec2 q = vec2(p.x,p.y-1.462);
	float r = length(q);
	float turn = atan(q.x,q.y);
	float clear = smoothstep(.088,.096,r);
	float seam = smoothstep(.0030+aa,.0030-aa*.5,abs(p.x))*max(behind,over)*clear;
	float each = abs(fract(along/.026)-.5)*.026;
	float lace = smoothstep(.0032,.0014,abs(each+(abs(p.x)-.007)*.25))*smoothstep(.0150,.0125,abs(p.x))*max(behind,over)*clear;
	float ar = max(fwidth(r),.0004);
	float ring = smoothstep(.0052+ar,.0052-ar,abs(r-.066))*step(.55,abs(turn-.75));
	float ticks = smoothstep(.0036,.0016,abs(fract(turn*12./TAU+.5)-.5)*TAU/12.*r)*step(.077,r)*step(r,.0870);
	float d = hand(q,.75,.074,.0100);
	d = min(d,min(hand(q,-2.35,.036,.0080),r-.0105));
	float dial = max(max(ring,ticks*.8),smoothstep(ar,-ar,d))*behind;
	return vec3(seam,lace,dial);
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
	vec3 key = mix(vec3(.34,.35,.50),vec3(1.04,.98,.90),clamp(.30*sky+.72*wrap,0.,1.))*(surface==1 ? .93 : 1.);
	vec3 half_way = normalize(sun+view);
	vec3 ink = dye.rgb;
	vec3 sewing = surface==1 ? sewn(at) : vec3(0.);
	ink = mix(ink,ink*.42,sewing.x*.8);
	ink = mix(ink,vec3(.20,.17,.20),sewing.y*.85);
	ink = mix(ink,pow(accent.rgb,vec3(1.7))*.62,sewing.z*.95);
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
		vec2 p = at.xy-DIAL-look*.6;
		vec3 deep = ink*mix(.55,1.5,smoothstep(1.62,1.30,at.y));
		// Behind the glass, wheels that are not turning.
		vec2 q = at.xy-DIAL+VIEW.xy*vec2(-.050,-.050);
		float r1 = length(q-vec2(.030,-.050)); float a1 = atan(q.y+.050,q.x-.030);
		float r2 = length(q-vec2(-.062,.034)); float a2 = atan(q.y-.034,q.x+.062);
		float teeth = smoothstep(.0022,.0,abs(r1-.066-.0032*sign(sin(a1*18.)))-.0016)+smoothstep(.0022,.0,abs(r2-.044-.0030*sign(sin(a2*13.)))-.0014)+.7*smoothstep(.0018,.0,abs(r1-.040)-.0010);
		deep += accent.rgb*teeth*.060;
		// Twelve strokes round the edge, thin as scratches.
		float r = length(p*vec2(1.,.86));
		float turn = atan(p.x,p.y);
		float k = turn*12./TAU;
		float each = abs(fract(k+.5)-.5)*TAU/12.*r;
		float tick = smoothstep(.0022,.0008,each)*smoothstep(.0020,.0,abs(r-.122)-.008-.004*step(.5,1.-abs(sin(k*PI/3.))));
		vec3 pale = mix(vec3(.86,.82,.74),accent.rgb,.35);
		deep += pale*tick*.42;
		// The hands. Wide and level at rest, steep when they mean it, fallen when hurt.
		float open_ = clamp(opening,0.,1.);
		float spread = mix(1.60,.98,open_)-.34*focus+lean*.9;
		vec2 c = p+vec2(.0,.030-arch*.012);
		float left = hand(vec2(-c.x,c.y),spread,.098*width,.0125);
		float right = hand(c,spread-.10*open_,.082*width,.0165);
		float d = min(min(left,right),length(c)-.0088);
		float aa = max(fwidth(d),.0006);
		float lit = smoothstep(aa,-aa,d);
		vec3 halo = mix(accent.rgb,vec3(1.,.95,.86),.30);
		float dim = .30+.70*open_;
		deep += halo*(exp(-max(0.,d)*55.)*.50+exp(-max(0.,d)*17.)*.16)*dim;
		color = mix(deep,mix(vec3(1.12,1.07,.96),halo*1.25,.30+.25*focus),lit);
		color *= mix(.45,1.,smoothstep(.05,.5,ao));
		vec3 mirror = reflect(-view,n);
		float pane = smoothstep(.34,.62,mirror.y)*smoothstep(.98,.80,mirror.y);
		color += vec3(.46,.52,.66)*pane*(.07+.22*rim)*(1.-lit);
		color += vec3(1.,.97,.9)*pow(max(0.,dot(mirror,normalize(vec3(-.40,.70,.62)))),110.)*.32;
		color += mix(vec3(.32,.36,.52),accent.rgb,.4)*rim*.40+accent.rgb*magic*.10;
		diffuse = .0;
	} else {
		color = ink*key;
		// Light sinks into cloth and comes out warmer at the edge of the shade.
		float turn = smoothstep(.0,.35,wrap)*smoothstep(.85,.35,wrap);
		color += ink*ink*(surface==1 ? vec3(.07,.07,.09) : vec3(.30,.13,.12))*turn;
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
			color += accent.rgb*sewing.z*(.10+1.5*magic);
			diffuse = .07;
		}
		if(surface == 4) color += ink*magic*.34;
	}
	color *= 1.0+(made.b-.5)*.30*near*float(surface!=2 && surface!=3);
	// Whatever is sheltered falls into a violet shade, never into grey.
	if(surface != 3) color *= mix(surface==1 ? vec3(.40,.41,.55) : vec3(.34,.27,.47),vec3(1.),smoothstep(.02,.86,ao));
	// They stand in the same air as everything else.
	vec3 air = story_sky.rgb/max(.05,dot(story_sky.rgb,vec3(.333)));
	if(surface != 3) color *= mix(vec3(1.),air,surface==2 ? .25 : .55);
	ALBEDO = diffuse*ink;
	EMISSION = color;
}

void light(){
	DIFFUSE_LIGHT += ALBEDO*smoothstep(-.4,.83,dot(NORMAL,LIGHT))*ATTENUATION;
}
