shader_type spatial;
render_mode specular_disabled, cull_back;

uniform vec4 dye : source_color = vec4(1.0);
// 0 enamel, 1 light, 2 meadow, 3 moving leaves, 4 waterfall, 5 petal, 6 occluder
uniform int finish = 0;
global uniform float view_arm;
global uniform vec4 story_haze : source_color;
// Set on an enemy standing between the lens and the hero.
instance uniform float veil = 0.0;
varying vec3 world;
varying float height;
varying vec2 paper;
varying vec3 paint;
varying float haze;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	height = VERTEX.y + 0.5;
	paper = VERTEX.xz;
	paint = dye.rgb * COLOR.rgb;
	haze = smoothstep(7.0, 87.0, distance(CAMERA_POSITION_WORLD,world));
	if (finish == 12) {
		VERTEX.x += .019*height*sin(TIME*1.46+world.z*.6+world.x*.39);
	}
	if (finish == 3) {
		VERTEX.x += 0.12*height*sin(TIME*2.1 + world.x*1.3+world.z*0.56);
	}
	if (finish == 5) {
		VERTEX.x += 0.28*sin(TIME*2.0+world.y);
	}
}

void fragment() {
	if (veil > 0.01) {
		float grain = fract(52.982*fract(dot(FRAGCOORD.xy,vec2(0.06711,0.00584))));
		if (grain < veil*.78) discard;
	}
	if (veil >= 0.0 && (finish == 6 || finish == 4 || finish == 12) && -VERTEX.z < view_arm-.42) {
		// Cut away near scenery in a cone around the view axis.
		float dist = -VERTEX.z;
		float coverage = max(dist/(view_arm-.42), length(VERTEX.xy+vec2(0.,1.))/1.73);
		float noise = fract(52.982*fract(dot(FRAGCOORD.xy,vec2(0.06711,0.00584))));
		if (coverage < 0.97 + noise * 0.03) discard;
	}
	vec3 col = paint;
	float glow = 0.0;
	if (finish == 2) {
		float m = sin(world.x*1.6+sin(world.z*2.3)) * cos(world.z*1.47+sin(world.x*2.7));
		m += sin(world.x*5.6+world.z*4.4)*0.18;
		col *= 0.95 + 0.037*floor(m*2.5);
	}
	if (finish == 24) {
		float light = 1. - smoothstep(.0,.52,abs(height-.5));
		float rib = smoothstep(.92,.99,cos(38.*height));
		float spoke = smoothstep(.978,.998,cos(10.*atan(paper.x,paper.y+.00001)));
		col = mix(col*.51, col*1.26+vec3(.15,.092,.028),light);
		col *= 1.-rib*.23-spoke*.2;
		glow=.87;
	}
	if (finish==12) {
		float dotting = sin(world.x*11.+world.z*7.)*cos(8.*world.y+world.x*4.);
		col *= mix(vec3(.47,.48,.64),vec3(1.15,1.04,.91),smoothstep(-.1,.92,height));
		col += vec3(.11,.065,.018)*smoothstep(.63,.84,dotting)*height;
	}
	if (finish == 3 || finish == 6) {
		col *= mix(vec3(.73,.76,.86),vec3(1.17,1.12,1.03),height);
	}
	if (finish == 7) {
		float ripples = sin(4.8*world.z+TIME*1.9+sin(world.x*5.)*.7)*cos(world.x*2.3+TIME);
		float reflection = smoothstep(.45,.96,ripples)*.35;
		float edge = abs(sin(world.x*8.2-world.z*2.1+TIME*1.3)+sin(world.z*5.+TIME*.78));
		col = mix(col,vec3(.78,.98,1.),reflection+.18*(1.-smoothstep(0.,.08,edge)));
		if (world.z > -13. && world.x < 300.) {
			float x = world.x-5.8-.8*sin(world.z*.61)-.49*sin(world.z*.29);
			float bank = abs(x)+.045*sin(5.*world.z+TIME*2.7);
			float thread = abs(sin(x*8.+sin(world.z*1.3-TIME*.74)*.89 - sin(world.z*2.2-TIME*1.6)*.45));
			float flow = (1.-smoothstep(.0,.08,thread))*smoothstep(.02,.6,sin(world.z*4.-TIME*2.8+x*6.));
			col = mix(vec3(.026,.39,.57),vec3(.10,.78,.70),smoothstep(.24,.99,bank));
			col += vec3(.16,.22,.19)*ripples*.25;
			col += vec3(.69,.81,.71)*(flow*.76+.6*smoothstep(.77,.88,bank));
			float ripple = abs(length(world.xz-vec2(6.13,-8.42))-.32-mod(TIME*.74,.78));
			col += vec3(.32)*(1.-smoothstep(.0,.06,ripple));
		}
		glow = .78;
	}
	if (finish == 4) {
		float s = sin(world.y*2.0 + TIME*6.0+sin(world.x*4.0+world.z*4.0)*3.0);
		col = mix(col,vec3(0.88,1.,1.),smoothstep(0.8,1.,s)*0.5+smoothstep(0.92,1.,height)*.5);
		glow = 0.65;
	}
	if (finish == 1 || finish == 5) glow = 1.0;
	float fog = min(1.0, haze*.93 + smoothstep(4.0,22.0,-world.y)*0.9);
	vec3 fog_color = mix(vec3(.38,.65,.84), vec3(.86,.84,.92),smoothstep(0.0,1.0,fog));
	if (world.x > 300.) {
		// The hours climb and sink a long way: only distance hides things there.
		fog = min(1.0,haze*.8);
		fog_color = story_haze.rgb;
	}
	vec3 ink = col*(1.0-fog);
	float rim = pow(1.0-max(0.0,dot(NORMAL,VIEW)),3.0);
	ALBEDO = ink*(1.0-glow);
	EMISSION = ink*glow + fog_color*fog + rim*vec3(.05,.04,.02);
}

void light(){
	float n = dot(NORMAL,LIGHT);
	float sun = smoothstep(-0.3,0.9,n) * ATTENUATION;
	DIFFUSE_LIGHT += ALBEDO * vec3(0.73,0.62,0.43) * sun;
}
