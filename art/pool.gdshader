shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Water that has been standing for longer than the hour has lasted. Dark when
// looked into, the sky when looked along, and rings that never quite stop.
// Turned on its side it is the same water, on its way down.
uniform vec4 dye : source_color = vec4(.56,.85,.92,1.0);
uniform bool falling = false;
global uniform vec4 story_haze : source_color;
global uniform vec4 story_sky : source_color;
varying vec3 at;
varying vec3 world;
varying float wide;

float hash(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float noise(vec2 x) {
	vec2 i = floor(x); vec2 f = fract(x); f = f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}

void vertex() {
	at = VERTEX;
	wide = length(MODEL_MATRIX[0].xyz);
	world = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}

void fragment() {
	vec3 view = normalize((INV_VIEW_MATRIX*vec4(VIEW,0.0)).xyz);
	vec3 deep = dye.rgb*dye.rgb*.16;
	if (falling) {
		float a = atan(at.x,at.z)*2.6;
		float down = .5-at.y;
		float run = noise(vec2(a*3.0,world.y*.55+TIME*3.4))*.6+noise(vec2(a*7.0,world.y*1.3+TIME*5.2))*.4;
		float body = smoothstep(.30+.42*down,.72+.30*down,run);
		ALBEDO = mix(mix(deep*2.0,story_sky.rgb*dye.rgb,.55),vec3(.93,.97,1.0),body*.75);
		ALPHA = clamp((.34+.6*body)*smoothstep(1.0,.25,down)*smoothstep(0.0,.02,down+.01),0.0,1.0);
	} else {
		vec2 p = at.xz*wide;
		float r = length(at.xz)*2.0;
		vec2 c = vec2(.21,-.13)*wide*.5;
		float d = length(p-c);
		float ring = sin(d*13.0-TIME*2.1)*exp(-d*1.1)+.6*sin(length(p+c*1.7)*17.0-TIME*2.7)*exp(-d*.9);
		vec2 bend = (vec2(noise(p*2.2+TIME*.22),noise(p*2.2+7.0-TIME*.19))-.5)*.5+normalize(p-c+1e-3)*ring*.10;
		vec3 n = normalize(vec3(bend.x,1.0,bend.y));
		float look = clamp(dot(n,view),0.0,1.0);
		float mirror = .10+.90*pow(1.0-look,2.6);
		vec3 up = reflect(-view,n);
		vec3 sky = mix(story_haze.rgb,story_sky.rgb,smoothstep(.0,.8,up.y))*mix(vec3(1.0),dye.rgb,.45);
		vec3 col = mix(deep,sky,mirror);
		col += vec3(1.0,.98,.93)*pow(max(0.0,dot(up,normalize(vec3(-.42,.62,-.55)))),90.0)*.8;
		// Where it meets the stone it is thin, and pale.
		col = mix(col,dye.rgb*.72,smoothstep(.90,1.0,r+bend.x*.05)*.6);
		ALBEDO = col;
	}
}
