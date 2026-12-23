shader_type spatial;
render_mode cull_disabled, ambient_light_disabled;
// Sculpted story pieces. Vertex colour holds painted sRGB with baked occlusion
// and one minus glow in alpha. UV.x names the material the sculptor chose:
// matte, metal, cloth, skin, gloss, paper, stone, leaf.
uniform bool scenery = false;
uniform float swell = 0.0;
uniform float key_gain = 1.0;
instance uniform float veil = 0.0;
instance uniform vec4 wash : source_color = vec4(1.0);
instance uniform float flash = 0.0;
global uniform float view_arm;
global uniform vec4 story_haze : source_color;
global uniform vec4 story_sky : source_color;
global uniform vec4 story_ground : source_color;
varying vec3 world;
varying vec3 local;
varying float haze;
varying vec4 paint;
varying flat int kind;

float hash(vec3 p) { p = fract(p*.3183+.1); p *= 17.0; return fract(p.x*p.y*p.z*(p.x+p.y+p.z)); }
float noise(vec3 x) {
	vec3 i = floor(x); vec3 f = fract(x); f = f*f*(3.0-2.0*f);
	return mix(mix(mix(hash(i),hash(i+vec3(1,0,0)),f.x),mix(hash(i+vec3(0,1,0)),hash(i+vec3(1,1,0)),f.x),f.y),
		mix(mix(hash(i+vec3(0,0,1)),hash(i+vec3(1,0,1)),f.x),mix(hash(i+vec3(0,1,1)),hash(i+vec3(1,1,1)),f.x),f.y),f.z);
}

void vertex() {
	local = VERTEX;
	kind = int(UV.x*8.0);
	world = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	paint = COLOR;
	if (kind==7 && swell>0.0) VERTEX += vec3(sin(TIME*1.5+world.z*.7+world.x*.3),0.0,cos(TIME*1.2+world.x*.6))*swell*max(0.0,VERTEX.y);
	haze = smoothstep(20.0,125.0,distance(CAMERA_POSITION_WORLD,world));
}

void fragment() {
	float grain = fract(52.982*fract(dot(FRAGCOORD.xy,vec2(0.06711,0.00584))));
	if (veil>0.01 && grain<veil*.78) discard;
	if (scenery && -VERTEX.z<view_arm-.42) {
		float dist = -VERTEX.z;
		if (max(dist/(view_arm-.42),length(VERTEX.xy+vec2(0.,1.))/1.73)<.97+grain*.03) discard;
	}
	vec3 n = FRONT_FACING ? NORMAL : -NORMAL;
	vec3 col = pow(paint.rgb,vec3(2.2))*wash.rgb;
	float glow = 1.0-paint.a;
	// Fine surface character, fading out with distance.
	float near = 1.0-smoothstep(5.0,13.0,-VERTEX.z);
	float fine = noise(local*(kind==2 ? 95.0 : (kind==6 ? 9.0 : 34.0)))-.5;
	float broad = noise(local*4.5)-.5;
	float amount = kind==2 ? .22 : (kind==6 ? .34 : (kind==5 ? .07 : (kind==4 || kind==1 ? .03 : .08)));
	col *= 1.0+fine*amount*(kind==6 ? 1.0 : near)+broad*.13;
	if (kind==2 && near>0.0) col *= 1.0+.09*near*sin(local.y*210.0)*sin((local.x+local.z)*210.0);
	vec3 up = (INV_VIEW_MATRIX*vec4(n,0.0)).xyz;
	float facing = clamp(dot(n,VIEW),0.0,1.0);
	float rim = pow(1.0-facing,kind==2 ? 2.2 : 3.4);
	vec3 sky = mix(story_ground.rgb,story_sky.rgb,smoothstep(-.75,.85,up.y));
	vec3 extra = vec3(0.0);
	METALLIC = 0.0;
	SPECULAR = .4;
	ROUGHNESS = .62;
	if (kind==1) {
		// Brushed metal reflects a painted studio: ground, horizon line, sky.
		vec3 r = reflect(-VIEW,n);
		vec3 rw = (INV_VIEW_MATRIX*vec4(r,0.0)).xyz;
		float line = smoothstep(-.12,.02,rw.y)*(1.0-smoothstep(.05,.42,rw.y));
		vec3 room = mix(story_ground.rgb*.55,story_sky.rgb*1.25,smoothstep(-.05,.75,rw.y))+vec3(1.0,.93,.8)*line*.75;
		extra = col*room*1.05;
		col *= .55;
		ROUGHNESS = .3; SPECULAR = .9;
	} else if (kind==2) { ROUGHNESS = .95; SPECULAR = .1; extra = col*rim*sky*1.3; }
	else if (kind==3) { ROUGHNESS = .5; SPECULAR = .35; extra = col*vec3(1.0,.42,.3)*pow(1.0-facing,1.6)*.22; }
	else if (kind==4) { ROUGHNESS = .13; SPECULAR = .8; extra = sky*rim*.5; }
	else if (kind==5) { ROUGHNESS = .9; SPECULAR = .1; extra = col*.12; }
	else if (kind==6) { ROUGHNESS = .95; SPECULAR = .1; }
	else if (kind==7) { ROUGHNESS = .8; SPECULAR = .15; extra = col*vec3(.75,1.0,.4)*max(0.0,up.y)*.1; }
	float fog = min(1.0,haze*.9+(scenery ? smoothstep(5.0,40.0,-world.y)*.55 : 0.0));
	vec3 lit = col*sky*.62+extra+rim*story_sky.rgb*(.07+.2*max(0.0,up.y))*(1.0-glow);
	ALBEDO = mix(col*(1.0-glow)*(1.0-fog),vec3(0.0),flash);
	EMISSION = mix((col*glow*1.25+lit*(1.0-glow))*(1.0-fog)+story_haze.rgb*fog,vec3(1.0,.93,.82),flash);
	NORMAL = n;
}

void light() {
	float d = dot(NORMAL,LIGHT);
	bool soft = kind==3 || kind==0 || kind==5;
	float key = smoothstep(soft ? -.34 : -.08,.95,d)*mix(.0,1.0,ATTENUATION);
	// Skin and wax bleed warm light through the terminator.
	vec3 bleed = soft ? vec3(.24,.06,.03)*smoothstep(-.4,.1,d)*(1.0-smoothstep(.1,.55,d))*ATTENUATION : vec3(0.0);
	DIFFUSE_LIGHT += (vec3(key)+bleed)*LIGHT_COLOR*.42*key_gain;
	vec3 h = normalize(LIGHT+VIEW);
	float gloss = mix(260.0,10.0,ROUGHNESS);
	SPECULAR_LIGHT += pow(max(0.0,dot(NORMAL,h)),gloss)*SPECULAR_AMOUNT*step(0.0,d)*ATTENUATION*LIGHT_COLOR*(kind==1 ? .5 : .35);
}
