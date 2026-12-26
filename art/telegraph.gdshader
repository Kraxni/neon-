shader_type spatial;
render_mode unshaded, cull_disabled, blend_premul_alpha, depth_draw_never;
// Where a blow is going to land, no more and no less. The floor goes dark and
// starts to crack; the cracks light up behind a burning line that reaches the
// end exactly when the blow does.
// 0 a thread for things that fly, 1 a path for bodies with the round end a
// body has, 2 a round, 3 a slice of one that is swept from side to side.
uniform float progress : hint_range(0.,1.) = 0.;
uniform int form = 1;
uniform float stretch = 4.;
uniform float girth = .9;
uniform float spent = 0.;
varying vec2 place;
#include "res://art/danger.gdshaderinc"

void vertex() { place = (MODEL_MATRIX*vec4(VERTEX,1.)).xz; }

void fragment() {
	float side = abs(UV.x*2.-1.);
	float t = UV.y;
	float hot = smoothstep(.55,1.,progress);
	float grain = grit(place);
	vec3 col;
	float cover;
	if (form==0) {
		// A hot thread with a dark band either side, as wide as the shot is.
		float core = side/.27;
		float filled = 1.-smoothstep(progress,progress+.02,t);
		float sweep = 1.-smoothstep(.004,.035,abs(t-progress));
		float thread = 1.-smoothstep(.26,.62,core+.3*(grain-.5));
		float band = 1.-smoothstep(.62,1.,side+.3*(grain-.5));
		float tail = 1.-.8*smoothstep(.75,1.,t);
		col = mix(COAL,mix(vec3(.86,.05,.07),EMBER,filled),thread);
		col = mix(col,WHITE,sweep*(1.-smoothstep(.5,1.,core)));
		cover = max(band*(.36+.16*filled),thread*(.78+.2*filled))*tail;
		col = col*cover+EMBER*band*(.10+.16*filled+.45*sweep)*tail;
	} else {
		float inside;
		float march = 0.;
		if (form==1) {
			// Metres past the middle of the last footprint, and how far out.
			vec2 end = vec2(side*girth,max(0.,t*stretch-stretch+girth));
			inside = min(girth-length(end),t*stretch);
			if (girth-length(end)<0.) discard;
			// Chevrons, worn into it, that say which way it is coming.
			float beat = abs(fract(t*stretch*.62+side*.42-TIME*1.1)-.5);
			march = (1.-smoothstep(.05,.16,beat+.22*(grain-.5)))*(1.-smoothstep(.40,.78,side));
		} else if (form==3) {
			if (UV.x<spent) discard;
			inside = min(min(UV.x-spent,1.-UV.x)*girth*t*stretch,(1.-t)*stretch);
			float beat = abs(fract(UV.x*4.5-TIME*.9+t*.35)-.5);
			march = (1.-smoothstep(.05,.17,beat+.22*(grain-.5)))*smoothstep(.15,.4,t);
		} else inside = (1.-t)*2.2;
		float wander = .030*(grain-.5);
		float filled = 1.-smoothstep(progress,progress+.02,t+wander);
		float front = 1.-smoothstep(.006,.045,abs(t+wander-progress));
		float wake = filled*(1.-smoothstep(.0,.42,progress-t));
		float edge = 1.-smoothstep(.030,.060,inside);
		float glow = exp(-inside*4.6)*(.65+.7*grain);
		vec4 paint = burn(place,grain,filled,wake,front,march,edge,glow,hot);
		col = paint.rgb;
		cover = paint.a;
	}
	ALBEDO = col;
	ALPHA = clamp(cover,0.,1.);
}
