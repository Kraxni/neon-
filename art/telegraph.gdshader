shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
// Where a blow is going to land, no more and no less. The bright edge runs
// along the mark and reaches the end exactly when the blow does.
// 0 thin lines for things that fly, 1 a path for bodies with the round end a
// body has, 2 a round, 3 a slice of one that is swept from side to side.
uniform float progress : hint_range(0.,1.) = 0.;
uniform int form = 1;
uniform float stretch = 4.;
uniform float girth = .9;
uniform float spent = 0.;

void fragment() {
	float side = abs(UV.x*2.-1.);
	float t = UV.y;
	float hot = smoothstep(.55,1.,progress);
	if (form==0) {
		// A bright thread down the middle of a faint band, as wide as the shot is.
		float core = side/.27;
		float edge = smoothstep(.70,.94,core);
		float sweep = 1.-smoothstep(.004,.03,abs(t-progress));
		float filled = 1.-smoothstep(progress,progress+.02,t);
		vec3 ink = mix(vec3(.62,.03,.22),vec3(1.,.14,.22),filled);
		ALBEDO = mix(ink,vec3(1.,.90,.66),max(sweep,edge*.35*filled));
		float inner = 1.-smoothstep(.96,1.04,core);
		float haze = .13+.10*filled+.12*smoothstep(.86,.95,side);
		ALPHA = clamp(mix(haze,.42+.36*filled+.5*sweep,inner),0.,.95)*(1.-.7*smoothstep(.8,1.,t));
	} else {
		float rim;
		float weave = 0.;
		if (form==1) {
			// Metres past the middle of the last footprint, and how far out.
			vec2 end = vec2(side*girth,max(0.,t*stretch-stretch+girth));
			float out_ = girth-length(end);
			if (out_<0.) discard;
			rim = 1.-smoothstep(.05,.085,out_);
			// Arrow heads that say which way it is coming.
			float beat = abs(fract(t*stretch*.72+side*.30-TIME*1.1)-.5);
			weave = (1.-smoothstep(.07,.11,beat))*(1.-smoothstep(.45,.75,side));
		} else if (form==3) {
			if (UV.x<spent) discard;
			float edge = min(min(UV.x-spent,1.-UV.x)*girth*t*stretch,(1.-t)*stretch);
			rim = 1.-smoothstep(.05,.085,edge);
			// Stripes that lean the way it is going to turn.
			float beat = abs(fract(UV.x*4.5-TIME*.9+t*.35)-.5);
			weave = (1.-smoothstep(.07,.12,beat))*smoothstep(.15,.4,t);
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
