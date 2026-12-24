shader_type canvas_item;
// Drawn lines rushing in on a big blow, and a darkening at the edges.
uniform float power = 0.0;
uniform float hush = 0.0;
uniform vec4 tint : source_color = vec4(1.0,.98,.9,1.0);
uniform vec2 middle = vec2(.5,.55);
float hash(float n) { return fract(sin(n*91.345)*47453.5); }
void fragment() {
	vec2 p = (UV-middle)*vec2(1.78,1.0);
	float r = length(p);
	float a = atan(p.y,p.x)/6.2832+.5;
	float cell = floor(a*110.0);
	float step_ = floor(TIME*24.0);
	float len = .36+.42*hash(cell+step_*7.0);
	float thin = abs(fract(a*110.0)-.5)*2.0;
	float line = step(.62,hash(cell*1.7+step_*3.0))*smoothstep(len,len+.35,r)*smoothstep(.75,.2,thin);
	float dark = smoothstep(.45,1.15,r)*hush;
	float alpha = max(line*power*.85,dark*.55);
	COLOR = vec4(mix(vec3(.10,.05,.20),tint.rgb,line*power/max(.001,alpha)*.85),alpha);
}
