// A face drawn on smooth skin: eyes, lids, brows, cheeks, freckles and mouth.
// All of it is measured on the front of the head, in the sculptor's units, and
// painted in sRGB before the light falls on it. game/saga_cast.gd has the
// proportions of everybody; the four instance values below move with the mood.
uniform float front = 0.0;
// Where the right eye is, then half its width and height.
uniform vec4 eye = vec4(.15,0.0,.08,.09);
// Share of the eye taken by iris and by pupil, how far each looks inwards, tilt.
uniform vec4 pupil = vec4(.78,.46,.06,0.0);
uniform vec4 white : source_color = vec4(1.0,.98,.94,1.0);
uniform vec4 iris : source_color = vec4(.6,.4,.1,1.0);
uniform vec4 ink : source_color = vec4(.13,.07,.17,1.0);
uniform vec4 lid : source_color = vec4(.6,.7,.3,1.0);
// How much the upper lid covers at rest, its slant, the lower lid, the lash line.
uniform vec4 cover = vec4(.12,0.0,.0,.008);
// Lashes at the outer corner: how long.
uniform float lashes = 0.0;
// No whites: a dark oval with the hour burning at the bottom of it.
uniform float lantern = 0.0;
// Where the right brow is, half its length, half its thickness. Alpha 0: none.
uniform vec4 stroke = vec4(.15,.15,.07,.012);
uniform float bow = 3.0;
// Which way it leans when nothing is the matter: below zero for a worrier.
uniform float lean_brow = 0.0;
uniform vec4 brow_ink : source_color = vec4(.2,.1,.2,0.0);
// How high the mouth is, how wide, how thick its line, and whether teeth show.
uniform vec4 bite = vec4(-.2,1.0,.007,0.0);
uniform vec4 lip : source_color = vec4(.16,.08,.17,1.0);
uniform vec4 throat : source_color = vec4(.35,.08,.18,1.0);
uniform vec4 tongue : source_color = vec4(.95,.45,.45,1.0);
// Cheeks: where the right one is, then its size.
uniform vec4 cheek = vec4(.22,-.12,.06,.035);
uniform vec4 blush : source_color = vec4(1.0,.4,.35,0.0);
// Dots on both sides: where and how large.
uniform vec3 dots[8];
uniform vec4 dot_ink : source_color = vec4(.3,.15,.1,1.0);
// How open the eyes are, how much they smile, and where they look.
instance uniform vec4 look = vec4(1.0,0.0,0.0,0.0);
// Angle and lift of the brows, and how rosy the cheeks are.
instance uniform vec4 brow = vec4(0.0,0.0,1.0,0.0);
// Width, how far it is open, how much it smiles, how round it is.
instance uniform vec4 mouth = vec4(.055,0.0,.45,0.0);

vec4 visage(vec3 at,vec4 dye,inout float wet) {
	vec2 q = at.xy;
	float px = clamp(max(fwidth(q.x),fwidth(q.y))*.8,.0004,.02);
	float s = q.x<0.0 ? -1.0 : 1.0;
	vec2 m = vec2(abs(q.x),q.y);
	vec3 skin = dye.rgb;
	vec3 c = skin;
	float glow = 1.0-dye.a;
	// The skin keeps the shade that was baked into it; the drawing takes a share.
	for (int i=0; i<8; i++) if (dots[i].z>0.0) c = mix(c,dot_ink.rgb,dot_ink.a*smoothstep(px,-px,length(m-dots[i].xy)-dots[i].z));
	float rose = 1.0-length((m-cheek.xy)/cheek.zw);
	c = mix(c,blush.rgb,blush.a*smoothstep(0.0,.75,rose)*brow.z);
	// Eyes. Wide open they grow; a lid follows the ball it slides on.
	float wide = 1.0+max(0.0,look.x-1.0)*.7;
	vec2 size = eye.zw*wide;
	vec2 e = m-eye.xy;
	float lean = pupil.w;
	e = vec2(e.x*cos(lean)+e.y*sin(lean),e.y*cos(lean)-e.x*sin(lean));
	vec2 r = e/size;
	float ball = (1.0-length(r))*min(size.x,size.y);
	float half_ = sqrt(max(0.0,1.0-r.x*r.x));
	float shut = 1.0-(1.0-cover.x)*clamp(look.x,0.0,1.0);
	float top = half_*(1.0-2.0*shut)+cover.y*r.x*(1.0-abs(2.0*shut-1.0));
	float low = -half_*(1.0-2.0*(cover.z+.34*look.y*(1.0-shut)));
	float socket = smoothstep(-px,px,ball);
	// The hollow round the eye.
	c *= 1.0-.20*smoothstep(-.030,0.0,ball)*(1.0-socket);
	if (ball>-px*2.0) {
		vec2 g = vec2(r.x*s,r.y)-vec2(-s*pupil.z,0.0)-look.zw*vec2(.26,.20);
		g.y *= size.y/size.x;
		float d = length(g);
		float ex = px/size.x;
		vec3 a = white.rgb*mix(vec3(1.0),vec3(.70,.66,.82),smoothstep(-.10,.62,r.y-top+.62)*.75);
		a *= 1.0-.22*smoothstep(.55,1.0,length(r));
		vec3 i = mix(iris.rgb*.52,min(vec3(1.0),iris.rgb*1.35+.10),smoothstep(.55,-.75,g.y/pupil.x));
		i = mix(i,iris.rgb*.30,smoothstep(pupil.x*.80,pupil.x,d));
		i = mix(i,ink.rgb,smoothstep(ex,-ex,d-pupil.y));
		a = mix(a,i,smoothstep(ex,-ex,d-pupil.x));
		if (lantern>.5) {
			float deep = clamp((.10-r.y)/1.1,0.0,1.0);
			a = mix(ink.rgb,iris.rgb,deep*.92);
			a += vec3(.35,.25,.45)*smoothstep(.62,.0,length((r-vec2(0.0,-.72))/vec2(.8,.42)));
			glow = mix(glow,.55*deep,socket);
		}
		float spark = smoothstep(ex,-ex,length((g-vec2(-.24,.34*size.y/size.x))/vec2(1.0,1.12))-.215);
		spark = max(spark,.85*smoothstep(ex,-ex,length(g-vec2(.28,-.30*size.y/size.x))-.095));
		a = mix(a,vec3(1.0),spark*step(.0,1.0-shut-.12));
		// Lids: skin of their own, darker in the fold.
		float ey = px/size.y;
		float up = smoothstep(-ey,ey,r.y-top);
		float down = smoothstep(ey,-ey,r.y-low);
		vec3 flap = lid.rgb*(.82+.30*smoothstep(1.0,.0,r.y-top)*half_);
		a = mix(a,lid.rgb*.92,down);
		a = mix(a,flap,up);
		wet = socket*(1.0-max(up,down));
		glow = mix(glow,0.0,socket*max(up,down));
		c = mix(c,a,socket);
	}
	// The lash line lies on the edge of the lid, thicker outside.
	float edge = abs(r.y-top)*size.y-cover.w*(.55+.45*smoothstep(-.8,.9,r.x));
	edge = max(edge,(abs(r.x)-1.02)*size.x);
	if (lashes>0.0) {
		for (int j=0; j<3; j++) {
			float ax = .50+.22*float(j);
			vec2 from = vec2(ax,sqrt(max(0.0,1.0-ax*ax))*(1.0-2.0*shut)+cover.y*ax*(1.0-abs(2.0*shut-1.0)))*size;
			vec2 way = normalize(vec2(.55+.35*float(j),1.0-.30*float(j)))*vec2(1.0,mix(1.0,-.6,shut))*lashes;
			float t = clamp(dot(e-from,way)/dot(way,way),0.0,1.0);
			edge = min(edge,length(e-from-way*t-vec2(0.0,-.15*lashes*t*(1.0-t)))-cover.w*(.62-.50*t));
		}
	}
	c = mix(c,ink.rgb,smoothstep(px,-px,edge)*step(.0001,cover.w));
	// Brows.
	float turn = s*(brow.x+lean_brow);
	vec2 b = q-vec2(stroke.x*s,stroke.y+brow.y);
	b = vec2(dot(b,vec2(cos(turn),sin(turn))),dot(b,vec2(-sin(turn),cos(turn))));
	b.y += bow*b.x*b.x-bow*stroke.z*stroke.z*.35;
	float thick = stroke.w*(1.0-.55*smoothstep(-.3*stroke.z,stroke.z,b.x*s));
	float hair = length(vec2(max(0.0,abs(b.x)-stroke.z),b.y))-thick;
	c = mix(c,brow_ink.rgb,brow_ink.a*smoothstep(px,-px,hair));
	// The mouth: a line that opens.
	vec2 k = (q-vec2(0.0,bite.x))/bite.y;
	float py = px/bite.y;
	float w = mix(mouth.x,.032,mouth.w);
	float u = clamp(k.x/w,-1.0,1.0);
	float upper = mouth.z*(u*u-.55)*.030+mouth.w*.026*sqrt(max(0.0,1.0-u*u));
	float drop = mouth.y*(.070+.012*mouth.w)*pow(max(0.0,1.0-u*u),.62);
	float line = length(vec2(max(0.0,abs(k.x)-w),k.y-upper))-bite.z;
	float under = length(vec2(max(0.0,abs(k.x)-w),k.y-upper+drop))-bite.z*.62;
	float inside = min(min(w-abs(k.x),upper-k.y),k.y-upper+drop);
	float gap = smoothstep(-py,py,inside)*step(.004,drop);
	vec3 hole = mix(throat.rgb,tongue.rgb,smoothstep(py*4.0,-py*4.0,length((k-vec2(0.0,upper-drop+.004))/vec2(w*.72,.030)*.030)-.024));
	hole = mix(hole,vec3(1.0,.98,.93),bite.w*smoothstep(py,-py,upper-k.y-.016-.010*(1.0-u*u)));
	c = mix(c,hole,gap*lip.a);
	c = mix(c,lip.rgb,lip.a*max(smoothstep(py,-py,line),smoothstep(py,-py,under)*step(.01,mouth.y)));
	return vec4(c,1.0-glow);
}
