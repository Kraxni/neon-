shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
// Where a blow is going to land, no more and no less. The bright edge runs
// along the mark and reaches the end exactly when the blow does.
// 0 thin lines for things that fly, 1 a path for bodies, 2 a round.
uniform float progress : hint_range(0.,1.) = 0.;
uniform int form = 1;
uniform float stretch = 4.;

void fragment() {
	float side = abs(UV.x*2.-1.);
	float t = UV.y;
	float hot = smoothstep(.55,1.,progress);
	if (form==0) {
		float edge = smoothstep(.70,.94,side);
		float sweep = 1.-smoothstep(.004,.03,abs(t-progress));
		float filled = 1.-smoothstep(progress,progress+.02,t);
		vec3 ink = mix(vec3(.62,.03,.22),vec3(1.,.14,.22),filled);
		ALBEDO = mix(ink,vec3(1.,.90,.66),max(sweep,edge*.35*filled));
		ALPHA = clamp(.42+.36*filled+.5*sweep,0.,.95)*(1.-.7*smoothstep(.8,1.,t));
	} else {
		float rim;
		float weave = 0.;
		if (form==1) {
			float ends = smoothstep(1.-.10/stretch,1.-.06/stretch,t);
			rim = max(smoothstep(.90,.94,side),ends);
			// Arrow heads that say which way it is coming.
			float beat = abs(fract(t*stretch*.72+side*.30-TIME*1.1)-.5);
			weave = (1.-smoothstep(.07,.11,beat))*(1.-smoothstep(.45,.75,side));
		} else rim = smoothstep(.91,.94,t);
		float filled = 1.-smoothstep(progress,progress+.012,t);
		float beat = 1.-smoothstep(.012,.05,abs(t-progress));
		vec3 ink = mix(vec3(.52,.02,.20),vec3(1.,.13,.20),.30+.55*filled+.15*hot);
		ink = mix(ink,vec3(1.,.42,.28),weave*(.35+.4*filled));
		ink = mix(ink,vec3(1.,.93,.70),max(rim,beat));
		ALBEDO = ink;
		ALPHA = clamp(max(.30+.28*filled+.12*weave+.10*hot,max(rim*.92,beat*.85)),0.,.95);
	}
}
