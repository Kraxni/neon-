shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled, fog_disabled, cull_disabled;
// The dark that comes up a stair: it has a surface, and it has no edge.
uniform float clock = 0.0;
uniform float level = 0.0;
uniform vec4 deep : source_color = vec4(.02,.018,.04,1.0);
uniform vec4 crest : source_color = vec4(.30,.25,.52,1.0);
varying vec2 spot;

float roll(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float soft(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f*f*(3.0-2.0*f);
	return mix(mix(roll(i),roll(i+vec2(1,0)),f.x),mix(roll(i+vec2(0,1)),roll(i+vec2(1,1)),f.x),f.y);
}

void vertex() { spot = (MODEL_MATRIX*vec4(VERTEX,1.0)).xz; }

void fragment() {
	float d = length(UV*2.0-1.0);
	float a = atan(UV.y-.5,UV.x-.5);
	vec2 q = spot*.17;
	float slow = clock*.16+level*3.1;
	float w = soft(q+vec2(slow,-slow*.7));
	float s = soft(q*2.3+w*2.4-vec2(slow*.8,slow*.5));
	float t = soft(q*5.1-w*1.6+vec2(slow*1.4,-slow));
	float swell = s*.62+t*.38;
	// Fingers of it reach out further than the rest.
	float rim = 1.0-smoothstep(.34,.98,d+(s-.5)*.34+.05*sin(a*7.0+slow*4.0));
	float vein = smoothstep(.52,.60,swell)*(1.0-smoothstep(.60,.74,swell));
	ALBEDO = mix(deep.rgb,crest.rgb,vein*(.85-level*.6)+.10*w);
	ALPHA = clamp(rim*mix(.60,1.0,smoothstep(.30,.62,swell+level*.35)),0.0,1.0);
}
