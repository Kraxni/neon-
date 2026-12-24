shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// A pool of ink on the floor: a wandering edge, a wet highlight, and a rim
// that brightens as it is about to bite. Lit, it burns from the edge in.
uniform float grown = 1.0;
uniform float bite = 0.0;
uniform float burning = 0.0;
uniform float seed = 0.0;
uniform vec4 rim : source_color = vec4(.25,.45,1.0,1.0);

float hash(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float noise(vec2 x) {
	vec2 i = floor(x); vec2 f = fract(x); f = f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}

void fragment() {
	vec2 p = UV*2.0-1.0;
	float a = atan(p.y,p.x);
	float edge = .86+.07*sin(a*3.0+seed)+.05*sin(a*5.0-seed*2.0+TIME*.6)+.03*sin(a*9.0+seed);
	float d = length(p)/(edge*max(.001,grown));
	if (d>1.0) discard;
	float ripple = noise(p*4.0+vec2(TIME*.35,seed)+noise(p*3.0-TIME*.2));
	vec3 ink = mix(vec3(.012,.014,.05),vec3(.05,.08,.26),ripple*ripple);
	ink += vec3(.45,.55,.8)*smoothstep(.72,.80,ripple)*(1.0-smoothstep(.80,.9,ripple))*.5;
	float lip = smoothstep(.84,.95,d);
	vec3 col = mix(ink,rim.rgb,lip*.8);
	float beat = .5+.5*sin(TIME*22.0);
	col = mix(col,vec3(1.0,.16,.22),bite*(.25+.5*lip+.25*beat));
	float flame = noise(p*5.0+vec2(0.0,TIME*4.0));
	col = mix(col,mix(vec3(1.0,.22,.04),vec3(1.0,.85,.35),flame),burning*(.55+.45*flame));
	ALBEDO = col;
	ALPHA = mix(.93,.8,burning)*smoothstep(1.0,.97,d);
}
