shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
// A ball of steam, soft at the rim and torn by its own turning. A few of them
// together make one body.
uniform vec4 tint : source_color = vec4(.6,.7,.7,1.0);
uniform vec4 heart : source_color = vec4(.9,.45,.25,1.0);
uniform float seed = 0.0;
varying vec3 at;
varying vec3 out_;

float hash(vec3 p) { p = fract(p*.3183099+.1); p *= 17.0; return fract(p.x*p.y*p.z*(p.x+p.y+p.z)); }
float noise(vec3 x) {
	vec3 i = floor(x); vec3 f = fract(x); f = f*f*(3.0-2.0*f);
	return mix(mix(mix(hash(i),hash(i+vec3(1,0,0)),f.x),mix(hash(i+vec3(0,1,0)),hash(i+vec3(1,1,0)),f.x),f.y),
		mix(mix(hash(i+vec3(0,0,1)),hash(i+vec3(1,0,1)),f.x),mix(hash(i+vec3(0,1,1)),hash(i+vec3(1,1,1)),f.x),f.y),f.z);
}

void vertex() {
	at = VERTEX;
	out_ = normalize(mat3(MODEL_MATRIX)*NORMAL);
}

void fragment() {
	vec3 q = at*4.2+vec3(seed*7.0,-TIME*.7,seed*3.0);
	float torn = noise(q+noise(q*1.7)*1.4)*.62+noise(q*2.6)*.38;
	float face = clamp(dot(normalize(NORMAL),normalize(VIEW)),0.0,1.0);
	float body = smoothstep(.10,.95,face+(torn-.5)*.75);
	float light = clamp(.5+.5*out_.y+(torn-.5)*.9,0.0,1.0);
	vec3 col = tint.rgb*mix(.42,1.15,light);
	// Lit from below by whatever is boiling it.
	col = mix(col,heart.rgb,.55*smoothstep(.15,-.8,out_.y+(torn-.5)*.6));
	ALBEDO = col;
	ALPHA = body*(.35+.6*torn);
}
