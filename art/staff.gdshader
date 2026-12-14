shader_type spatial;
render_mode cull_disabled, unshaded, blend_mix, depth_draw_never;

uniform float height = 0.0;
uniform float warning = 0.0;

void vertex(){
	VERTEX.y += UV.y*height;
}
void fragment(){
	float phase = sin(1.9*UV.x+TIME*3.6);
	float band = UV.y+.048*phase;
	float wave = 1.-smoothstep(.032,.104,abs(fract(band*5.15)-.5));
	float top = 1.-smoothstep(.01,.061,1.-UV.y);
	float bottom = 1.-smoothstep(.0,.084,UV.y);
	float scroll = 1.-smoothstep(.046,.13,abs(fract(UV.x*.53+UV.y*.32-TIME*.72)-.5));
	vec3 dye = mix(vec3(.76,.046,.234),vec3(1.,.39,.18),.51*UV.y+.27*phase);
	ALBEDO = mix(dye,vec3(1.,.84,.46),max(scroll*.56,max(top,bottom)));
	ALPHA = (.145+wave*.55+top*.52+bottom*.5+scroll*.11)*mix(1.,.67,warning);
}
