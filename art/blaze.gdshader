shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// A standing blast of fire, on a sheet that turns to face whoever looks.
uniform vec4 hot : source_color = vec4(1.0,.93,.70,1.0);
uniform vec4 body : source_color = vec4(1.0,.48,.16,1.0);
uniform vec4 tip : source_color = vec4(.62,.12,.10,1.0);
uniform float seed = 0.0;

float hash(vec2 p) { p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float noise(vec2 x) {
	vec2 i = floor(x); vec2 f = fract(x); f = f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}

void vertex() {
	vec3 at = MODEL_MATRIX[3].xyz;
	vec3 look = CAMERA_POSITION_WORLD-at; look.y = 0.0; look = normalize(look+vec3(1e-4,0,0));
	vec3 side = normalize(cross(vec3(0,1,0),look))*length(MODEL_MATRIX[0].xyz);
	VERTEX = (inverse(MODEL_MATRIX)*vec4(at+side*VERTEX.x+vec3(0,length(MODEL_MATRIX[1].xyz),0)*VERTEX.y,1.0)).xyz;
}

void fragment() {
	float x = UV.x*2.0-1.0;
	float y = 1.0-UV.y;
	float t = TIME*2.6+seed*5.0;
	// It leaves the grate straight and only then begins to wander.
	x += (noise(vec2(y*2.6-t,seed*3.0))-.5)*.75*y;
	vec2 q = vec2(x*3.1+seed,y*2.5-t);
	q += vec2(noise(q*1.6+3.0),noise(q*1.6+8.0))*.75-.37;
	float torn = noise(q)*.55+noise(q*2.3+vec2(0,-t*.6))*.30+noise(q*5.1+vec2(0,-t))*.15;
	float wide = mix(.46,.70,smoothstep(0.0,.30,y))*(1.0-pow(y,2.0)*.80);
	float heat = (1.0-abs(x)/wide)*.95+(torn-.47)*3.0*(.30+.85*y)-y*.42;
	float a = smoothstep(.04,.26,heat);
	vec3 col = mix(tip.rgb,body.rgb,smoothstep(.08,.55,heat));
	col = mix(col,hot.rgb,smoothstep(.62,1.25,heat+.22*(1.0-y)));
	// Soot between the tongues.
	col *= mix(.62,1.0,smoothstep(.30,.52,torn));
	ALBEDO = col;
	ALPHA = a*smoothstep(0.0,.05,y)*smoothstep(1.0,.80,y);
}
