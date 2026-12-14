shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;

uniform float progress : hint_range(0.,1.) = 0.;
uniform bool lane = true;

void fragment() {
	float side = abs(UV.x*2.-1.);
	float t = UV.y;
	float edge = smoothstep(.81,.94,side);
	float rim = smoothstep(.92,.98,side);
	float sweep = 1.-smoothstep(.004,.033,abs(t-progress));
	float stripe = abs(fract(t*(lane ? 4. : 8.)+side*.37)-.5);
	float arrow = (1.-smoothstep(.057,.109,stripe))*(1.-smoothstep(.39,.71,side));
	float cap = smoothstep(.93,.96,t);
	float filled = 1.-smoothstep(progress,progress+.028,t);
	float hot = smoothstep(.63,1.,progress);
	vec3 ink = mix(vec3(.35,.025,.25),vec3(.99,.08,.26),.45*filled+.35*hot);
	ink = mix(ink,vec3(1.,.27,.23),edge);
	ink = mix(ink,vec3(1.,.86,.5),max(max(rim,cap),max(arrow,sweep))*(.59+.41*hot));
	ALBEDO = ink;
	ALPHA = clamp((lane ? .34 : .44)+.21*filled+.45*max(edge,cap)+.27*max(arrow,sweep),0.,.94);
}
