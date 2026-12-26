// Sculpted story pieces. Vertex colour holds painted sRGB with baked occlusion
// and one minus glow in alpha. UV.x names the material the sculptor chose:
// matte, metal, cloth, skin, gloss, paper, stone, leaf.
uniform bool scenery = false;
// Figures with a painted texture instead of painted vertices.
uniform bool textured = false;
uniform sampler2D picture : filter_linear_mipmap_anisotropic, repeat_enable;
// Relief for each material, painted by tools/surfaces.py: slope, tone, polish.
#include "relief.gdshaderinc"
uniform float depth = 1.0;
uniform float swell = 0.0;
uniform float key_gain = 1.0;
// Ground that is fought on: how far it steps back, and the tone it settles to.
uniform float tread = 0.0;
uniform vec3 calm : source_color = vec3(.5);
instance uniform float veil = 0.0;
instance uniform vec4 wash : source_color = vec4(1.0);
instance uniform float flash = 0.0;
instance uniform float ember = 1.0;
global uniform float view_arm;
global uniform float story_floor;
global uniform vec3 spirit_pos;
global uniform vec4 story_haze : source_color;
global uniform vec4 story_sky : source_color;
global uniform vec4 story_ground : source_color;
varying vec3 world;
varying vec3 local;
varying float haze;
varying vec4 paint;
varying flat int kind;
varying float drawn;

float hash(vec3 p) { p = fract(p*.3183+.1); p *= 17.0; return fract(p.x*p.y*p.z*(p.x+p.y+p.z)); }
float noise(vec3 x) {
	vec3 i = floor(x); vec3 f = fract(x); f = f*f*(3.0-2.0*f);
	return mix(mix(mix(hash(i),hash(i+vec3(1,0,0)),f.x),mix(hash(i+vec3(0,1,0)),hash(i+vec3(1,1,0)),f.x),f.y),
		mix(mix(hash(i+vec3(0,0,1)),hash(i+vec3(1,0,1)),f.x),mix(hash(i+vec3(0,1,1)),hash(i+vec3(1,1,1)),f.x),f.y),f.z);
}

void vertex() {
	// A bending body keeps its pattern where the sculptor put it.
	local = CUSTOM0.w>1.5 ? CUSTOM0.xyz : VERTEX;
	// Scenery is stretched to size; its grain should not be.
	if (scenery) local *= vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
	kind = textured ? 0 : int(UV.x*8.0);
	drawn = step(.75,UV.y)*float(!textured);
	world = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	paint = COLOR;
	if (kind==7 && swell>0.0) VERTEX += vec3(sin(TIME*1.5+world.z*.7+world.x*.3),0.0,cos(TIME*1.2+world.x*.6))*swell*max(0.0,VERTEX.y);
	if (kind==7 && scenery && VERTEX.y>.02 && VERTEX.y<1.3) {
		// Grass between the lens and the hero lies down instead of being cut.
		vec3 foot = (VIEW_MATRIX*MODEL_MATRIX*vec4(VERTEX.x,0.0,VERTEX.z,1.0)).xyz;
		float reach = max(-foot.z/max(.1,view_arm-.2),length(foot.xy+vec2(0.0,1.0))/2.2);
		VERTEX.y *= mix(.06,1.0,smoothstep(.85,1.15,reach));
	}
	haze = smoothstep(17.0,104.0,distance(CAMERA_POSITION_WORLD,world));
	haze = pow(haze,.86);
}

void fragment() {
	float grain = fract(52.982*fract(dot(FRAGCOORD.xy,vec2(0.06711,0.00584))));
#ifdef SHEER
	ALPHA = 1.0-veil*.78;
#endif
	// Only what stands between the lens and the hero opens up, never the floor.
	if (scenery && veil>=0.0 && world.y>story_floor+.12 && -VERTEX.z<view_arm-.42) {
		float dist = -VERTEX.z;
		if (max(dist/(view_arm-.42),length(VERTEX.xy+vec2(0.,1.))/1.73)<.97+grain*.03) discard;
	}
	// The engine has already turned the normal of a face seen from behind.
	// Leaves want theirs back: they are lit like the ground they grow on.
	vec3 n = FRONT_FACING || kind!=7 ? NORMAL : -NORMAL;
	vec3 plain = n;
	// The occlusion is baked into sRGB paint, so a full decode would square it
	// into black creases. Decode gently and keep a little body in dark dyes.
	vec4 dye = textured ? vec4(texture(picture,UV).rgb,1.0) : paint;
	float wet = 0.0;
	// Scenery is decoded a little deeper than people: full colour in the ground,
	// room above it for the sun, and a pale hero stands out against it.
	vec3 col = pow(dye.rgb,vec3(scenery ? 1.95 : 1.62));
	col = max(vec3(0.0),mix(vec3(dot(col,vec3(.3,.55,.15))),col,scenery ? .74 : .92));
	float body = max(col.r,max(col.g,col.b));
	col *= 1.0+.75*(1.0-smoothstep(.04,.4,body));
	// A wash with no alpha dyes the whole piece; with alpha it only tints it.
	// An alpha of two is a glaze: only what shines like pottery takes it.
	bool glazed = wash.a>1.5;
	vec3 dip = glazed ? (kind==4 ? wash.rgb*1.7 : vec3(1.0)) : wash.rgb;
	col = mix(vec3(dot(col,vec3(.42,.48,.10))*1.2),col,glazed ? (kind==4 ? .12 : 1.0) : wash.a);
	col = (col*.93+vec3(.04,.035,.05))*dip;
	float glow = 1.0-dye.a;
	// Surface character, laid on from three sides and fading with distance.
	// People are smooth: only a trace of what they are made of.
	float flat_ = tread*smoothstep(.5,.85,(INV_VIEW_MATRIX*vec4(n,0.0)).y);
	float near = 1.0-smoothstep(scenery ? 14.0 : 9.0,scenery ? 30.0 : 20.0,-VERTEX.z);
	near *= 1.0-.62*flat_;
	near *= story_relief*(scenery ? 1.0 : (kind==1 || kind==4 ? .07 : (kind==3 ? .12 : .22)))*(1.0-wet);
	vec3 px = dFdx(local);
	vec3 py = dFdy(local);
	float polish = .4;
	// Plain painted scenery is large and flat: thumb marks there read as dirt.
	if (scenery && kind==0) near *= .35;
	// Brushed metal mirrors its horizon: a deep grain would tear that line.
	if (scenery && kind==1) near *= .28;
	if (near>.01) {
		// The true face, not its shading: rounded corners would smear the pattern.
		vec3 way = normalize(cross(px,py)+vec3(1e-9));
		vec4 made = relief(kind,way,TILES[kind]*(scenery ? .5 : 1.0),depth*near,local,px,py,dFdx(VERTEX),dFdy(VERTEX),n);
		col *= 1.0+(made.b-.5)*(kind==7 ? .42 : (kind==6 ? .62 : (kind==3 ? .3 : (kind==2 ? .7 : 1.0))))*near*depth;
		polish = mix(.4,made.a,near);
	}
	float broad = noise(local*4.5)-.5;
	col *= 1.0+broad*(scenery ? (kind==3 ? .05 : (kind==6 ? .08 : .13)) : .03);
	if (kind==7) {
		// Broad brush: sunny patches and cool ones, the way a meadow is painted.
		float patch_ = noise(world*.42+3.0);
		col *= mix(vec3(.80,.94,1.12),vec3(1.16,1.12,.92),smoothstep(.28,.72,patch_));
	}
	// The floor of a fight is a stage: whoever stands on it has the colour.
	if (flat_>.0) {
		vec3 tone = pow(calm,vec3(1.95));
		vec3 grey = vec3(dot(col,vec3(.3,.55,.15)));
		col = mix(col,mix(mix(grey,col,.62),tone,.46)*.90,flat_);
	}
	vec3 up = (INV_VIEW_MATRIX*vec4(n,0.0)).xyz;
	// Outlines follow the shape, not the grain, or rough ground would sparkle.
	float facing = clamp(dot(kind==1 ? n : plain,VIEW),0.0,1.0);
	float rim = pow(1.0-facing,kind==2 ? 2.2 : 3.4);
	vec3 sky = mix(story_ground.rgb,story_sky.rgb,smoothstep(-.75,.85,up.y));
	vec3 extra = vec3(0.0);
	if (kind==1) {
		// Brushed metal reflects a painted studio: ground, horizon line, sky.
		vec3 r = reflect(-VIEW,n);
		vec3 rw = (INV_VIEW_MATRIX*vec4(r,0.0)).xyz;
		float line = smoothstep(-.12,.02,rw.y)*(1.0-smoothstep(.05,.42,rw.y));
		vec3 room = mix(story_ground.rgb*.8,story_sky.rgb*1.05,smoothstep(-.3,.8,rw.y))+vec3(1.0,.93,.8)*line*.28;
		if (!scenery) {
			// What people wear is polished: a dark floor, a bright horizon, a pale sky.
			float lie = rw.y+.10*rw.x;
			room = mix(vec3(.26,.13,.13),vec3(.70,.42,.27),smoothstep(-.8,-.05,lie));
			room = mix(room,vec3(1.50,1.28,.92),smoothstep(-.05,.36,lie));
			room = mix(room,vec3(.98,.86,.76),smoothstep(.44,.95,lie));
			// Steel and silver stand in a cooler room than gold does.
			float most = max(col.r,max(col.g,col.b));
			float rich = (most-min(col.r,min(col.g,col.b)))/max(most,.001);
			room = mix(mix(vec3(dot(room,vec3(.4,.4,.2))),vec3(.72,.80,1.0),.35)*1.25,room,smoothstep(.25,.60,rich));
			col = max(vec3(0.0),mix(vec3(dot(col,vec3(.3,.55,.15))),col,1.45));
			extra = col*room*(.78+.12*story_sky.rgb);
			col *= .22;
		} else {
			extra = col*room*.5;
			col *= .85;
		}
	} else if (kind==2) {   extra = col*rim*sky*1.3; }
	else if (kind==3) {   extra = col*vec3(1.0,.42,.3)*pow(1.0-facing,1.6)*.22*(1.0-wet); }
	else if (kind==4) {   extra = sky*rim*.5; }
	else if (kind==5) {   extra = col*.12; }
	else if (kind==6) {   }
	else if (kind==7) {   extra = col*vec3(.75,1.0,.4)*max(0.0,up.y)*.1; }
	// The clouds below throw their light up at whatever hangs over them.
	if (scenery) extra += (col+.035)*story_haze.rgb*smoothstep(.05,-.85,up.y)*.95;
	float fog = min(1.0,haze*.82+(scenery ? smoothstep(5.0,40.0,min(spirit_pos.y,0.0)-world.y)*.55 : 0.0));
	// Shade is the colour of the sky it can see. The sun does the rest.
	vec3 lit = col*(sky*.58+.07)+extra+rim*story_sky.rgb*(.10+.26*max(0.0,up.y))*(1.0-glow);
	ALBEDO = col*(1.0-glow)*(1.0-fog);
	EMISSION = (col*glow*1.25*ember+lit*(1.0-glow))*(1.0-fog)+story_haze.rgb*fog;
	// A blow lights the outline and leaves the body solid.
	EMISSION += flash*vec3(1.0,.52,.24)*(.05+min(.70,1.9*pow(1.0-facing,2.1)));
	NORMAL = n;
	ROUGHNESS = 1.0-polish;
}

void light() {
	float d = dot(NORMAL,LIGHT);
	bool soft = kind==3 || kind==0 || kind==5;
	float key = smoothstep(soft ? -.55 : -.38,1.0,d)*mix(kind==3 && !scenery ? .58 : .10,1.0,ATTENUATION);
	// Skin and wax bleed warm light through the terminator.
	vec3 bleed = soft ? vec3(.24,.06,.03)*smoothstep(-.4,.1,d)*(1.0-smoothstep(.1,.55,d))*ATTENUATION : vec3(0.0);
	DIFFUSE_LIGHT += (vec3(key)+bleed)*LIGHT_COLOR*(scenery ? .315 : .33)*key_gain;
	float spec = pow(max(0.0,dot(NORMAL,normalize(LIGHT+VIEW))),kind==1 ? 26.0 : (kind==4 ? 90.0 : 14.0));
	float amount = kind==1 ? .3 : (kind==4 ? .5 : (kind==3 ? .07 : (kind==0 ? .045 : 0.0)));
	SPECULAR_LIGHT += spec*amount*(.35+1.6*(1.0-ROUGHNESS))*step(0.0,d)*ATTENUATION*LIGHT_COLOR*.32;
}
