shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// A tear in the hour. It always faces whoever looks, because it has no side of
// its own, and what shows through is the same tear again, a slice further on.
uniform vec4 light : source_color = vec4(1.0,.97,.88,1.0);
uniform vec4 deep : source_color = vec4(.10,.09,.20,1.0);
uniform vec4 far : source_color = vec4(.85,.55,.35,1.0);
uniform float seed = 0.0;

varying float turn;

float hash(vec2 p) { p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float noise(vec2 x) {
	vec2 i = floor(x); vec2 f = fract(x); f = f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
// Hard corners, like torn paper.
float torn(float y,float k) {
	float t = y*k; float i = floor(t);
	return mix(hash(vec2(i,seed*7.0+k)),hash(vec2(i+1.0,seed*7.0+k)),fract(t))-.5;
}

void vertex() {
	vec3 at = MODEL_MATRIX[3].xyz;
	vec3 look = CAMERA_POSITION_WORLD-at; look.y = 0.0; look = normalize(look+vec3(1e-4,0,0));
	turn = atan(look.x,look.z);
	vec3 side = normalize(cross(vec3(0,1,0),look));
	VERTEX = (inverse(MODEL_MATRIX)*vec4(at+side*VERTEX.x+vec3(0,1,0)*VERTEX.y,1.0)).xyz;
}

void fragment() {
	vec2 p = (UV*2.0-1.0)*vec2(1.0,-1.0);
	float y = p.y;
	float mid = torn(y,2.6)*.34+torn(y+9.0,7.0)*.10;
	float taper = pow(max(0.0,1.0-pow(abs(y)/.93,1.7)),.8);
	float breath = 1.0+.10*sin(TIME*1.3+seed)+.05*sin(TIME*3.7+y*5.0);
	float wide = (.27+torn(y+3.0,4.3)*.13)*taper*breath;
	float d = abs(p.x-mid)-wide;
	float ends = smoothstep(1.0,.80,abs(y));
	// The edge burns; the light it throws is soft and thin.
	float edge = exp(-abs(d)*62.0)*ends;
	float glow = exp(-max(d,0.0)*7.0)*.30*ends*smoothstep(1.0,.5,abs(p.x));
	float inside = smoothstep(.008,-.010,d);
	float deep_in = clamp(-d/max(wide,.02),0.0,1.0);
	// Through it: a long way off, somebody else's evening. It slides as you
	// walk past, the way a room does behind a door that is nearly shut.
	vec2 q = vec2(p.x-mid,y);
	vec2 off = vec2(p.x+turn*1.6,y);
	float mist = noise(off*vec2(3.0,2.2)+vec2(seed,-TIME*.05))*.62+noise(off*vec2(7.0,5.0)+vec2(TIME*.06,seed))*.38;
	float low = 1.0-smoothstep(-.75,.35,y+mist*.35);
	vec3 col = mix(deep.rgb*.55,deep.rgb*1.5,mist);
	col = mix(col,far.rgb,low*low*.9);
	col += far.rgb*exp(-abs(y+.42+mist*.12)*9.0)*.55;
	// Its stars are not ours.
	for (int k = 0; k<2; k++) {
		vec2 g = (off+vec2(turn*float(k)*.9,0.0))*vec2(9.0,9.0)*(1.0+.7*float(k));
		vec2 c = floor(g);
		float pick = hash(c+seed*3.0);
		vec2 at = fract(g)-.5-(vec2(hash(c+3.1),hash(c+7.7))-.5)*.6;
		col += light.rgb*step(.62,pick)*exp(-dot(at,at)*190.0)*(.55+.45*sin(TIME*(1.0+2.0*pick)+pick*40.0))*smoothstep(-.5,.1,y);
	}
	// The same tear, further on, and again: each one darker and slower.
	for (int i = 0; i<3; i++) {
		float k = fract(float(i)/3.0-TIME*.045);
		float w = wide*(1.0-k*.95);
		float line = exp(-abs(abs(q.x)-w)*170.0)*smoothstep(1.0,.35,k)*smoothstep(0.0,.2,k);
		col += light.rgb*line*.42*(1.0-k);
	}
	// Light from this side falls a little way in.
	col += light.rgb*exp(-deep_in*6.5)*.30;
	ALBEDO = mix(light.rgb,col,inside*(1.0-edge*.9));
	ALPHA = clamp(max(inside,edge+glow),0.0,1.0);
}
