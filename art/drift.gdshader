shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled, fog_disabled, cull_disabled, blend_premul_alpha, skip_vertex_transform;
// What hangs in the air of an hour. Every speck finds its own place from its number, in a box that
// goes with whoever is looking, so there is nothing to keep and nothing to work out each frame.
global uniform vec3 spirit_pos;
uniform float clock = 0.0;
uniform vec3 middle = vec3(0.0);
uniform vec3 box = vec3(30.0,14.0,30.0);
uniform vec3 wind = vec3(0.0,-.3,0.0);
uniform float sway = .5;
uniform vec2 size = vec2(.03,.07);
uniform float stretch = 1.0;
uniform float turning = 1.0;
uniform float twinkle = 0.0;
uniform float part = 0.0;
// 0 a flake, 1 a streak that stands, 2 a light, 3 a bubble
uniform int form = 0;
uniform vec4 first : source_color = vec4(1.0);
uniform vec4 second : source_color = vec4(1.0);
uniform vec2 glow = vec2(0.0);
varying flat vec4 tint;
varying flat float hot;

float roll(float n) { return fract(sin(n*78.233)*43758.5453); }

void vertex() {
	float n = float(INSTANCE_ID);
	vec4 luck = vec4(roll(n+.17),roll(n+37.3),roll(n+91.7),roll(n+153.1));
	vec3 at = luck.xyz*box+wind*clock*(.6+.8*luck.w);
	at += sway*vec3(sin(clock*.71+luck.x*40.0),.35*sin(clock*.53+luck.y*40.0),cos(clock*.62+luck.z*40.0));
	at = mod(at-middle,box)-box*.5;
	float edge = 1.0-smoothstep(.72,1.0,max(max(abs(at.x)/box.x,abs(at.y)/box.y),abs(at.z)/box.z)*2.0);
	at += middle;
	// It makes way for whoever walks through it.
	vec3 off = at-spirit_pos-vec3(0.0,1.0,0.0);
	off.y *= .5;
	float far = length(off);
	at += off/max(far,.05)*part*(1.0-smoothstep(0.0,2.6,far));
	vec3 seen = (VIEW_MATRIX*vec4(at,1.0)).xyz;
	// Right in front of the lens a speck would cover a whole face.
	float near = smoothstep(2.0,5.5,-seen.z);
	float r = mix(size.x,size.y,luck.w*luck.w)*edge*step(.001,near);
	vec2 q = VERTEX.xy*2.0;
	if (form==1) {
		vec3 up = normalize((VIEW_MATRIX*vec4(.05,1.0,.02,0.0)).xyz);
		vec3 side = normalize(cross(up,seen));
		seen += side*q.x*r+up*q.y*r*stretch;
	} else {
		float a = luck.x*6.283+turning*clock*(luck.y-.5)*3.0;
		float thin = form==0 ? .30+.70*abs(sin(clock*turning*(.8+luck.z)+luck.y*9.0)) : 1.0;
		q *= vec2(thin,stretch)*r;
		seen.xy += vec2(q.x*cos(a)-q.y*sin(a),q.x*sin(a)+q.y*cos(a));
	}
	VERTEX = seen;
	NORMAL = vec3(0.0,0.0,1.0);
	float which = step(.5,luck.z);
	tint = mix(first,second,which);
	tint.a *= near*edge*mix(1.0,.15+.85*pow(.5+.5*sin(clock*(1.2+luck.x*2.0)+luck.w*20.0),2.0),twinkle);
	hot = mix(glow.x,glow.y,which);
}

void fragment() {
	vec2 q = UV*2.0-1.0;
	float d = length(q);
	float body;
	if (form==1) body = (1.0-smoothstep(.2,1.0,abs(q.x)))*(1.0-smoothstep(.35,1.0,abs(q.y)))*(.55+.45*smoothstep(.6,-.9,q.y));
	else if (form==2) body = pow(max(0.0,1.0-d),2.2)*1.5;
	else if (form==3) body = smoothstep(.62,.86,d)*(1.0-smoothstep(.88,1.0,d))*.8+.10*(1.0-smoothstep(.8,.9,d))+.9*(1.0-smoothstep(.10,.24,length(q-vec2(-.34,.38))));
	else body = 1.0-smoothstep(.72,1.0,d);
	body = clamp(body,0.0,1.0)*tint.a;
	ALBEDO = tint.rgb*body;
	ALPHA = body*(1.0-hot);
}
