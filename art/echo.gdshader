shader_type spatial;
render_mode cull_disabled, unshaded, blend_mix, depth_draw_never;
// Everything the floor says about what is coming, in one handwriting.
// Red means be somewhere else. Blue means jump. Mint means stand here.
// The bright edge that travels across a mark arrives exactly with the blow.
// 0 a ring running outwards, 1 a wall with a gate, 2 something falling here,
// 3 nine squares, 4 half the floor, 5 a lane right across.
uniform int shape = 0;
uniform vec2 center;
uniform vec2 axis = vec2(0.,1.);
uniform float travel = 0.;
uniform float gap = 2.6;
uniform float opening = 1.76;
uniform float cell = 6.;
uniform int mask = 0;
varying vec2 local;

void vertex(){
	local = (MODEL_MATRIX*vec4(VERTEX,1.)).xz-center;
}

// A mark with a clear rim, a body that fills up, and an edge that keeps time.
vec4 mark(float inside, float rim, float filled, float beat, float weave){
	vec3 ink = mix(vec3(.52,.02,.20),vec3(1.,.13,.20),.35+.65*filled);
	ink = mix(ink,vec3(1.,.42,.28),weave*(.35+.4*filled));
	ink = mix(ink,vec3(1.,.93,.70),max(rim,beat));
	float a = inside*(.36+.24*filled+.14*weave);
	return vec4(ink,max(a,max(rim*.95,beat*.9*inside)));
}

vec4 safe(float inside, float rim, float weave){
	vec3 ink = mix(vec3(.10,.78,.62),vec3(.80,1.,.90),max(rim,weave*.7));
	return vec4(ink,max(inside*(.24+.22*weave),rim*.9));
}

void fragment(){
	vec4 paint = vec4(0.);
	if(shape==0){
		float dist = length(local)-travel;
		float body = 1.-smoothstep(.40,.50,abs(dist));
		float crest = 1.-smoothstep(.03,.11,abs(dist-.30));
		float heel = 1.-smoothstep(.02,.07,abs(dist+.42));
		float wake = smoothstep(-2.6,-.3,dist)*(1.-step(-.3,dist))*step(0.,travel);
		vec3 ink = mix(vec3(.05,.36,.86),vec3(.30,.92,1.),smoothstep(-.4,.4,dist));
		ink = mix(ink,vec3(.93,1.,1.),max(crest,heel*.7));
		paint = vec4(ink,max(body*(.70+.28*crest),wake*.20));
	}else if(shape==1){
		float across = dot(local,vec2(-axis.y,axis.x));
		float along = dot(local,axis);
		float from = abs(across-gap);
		float gate = 1.-smoothstep(opening-.08,opening,from);
		float border = 1.-smoothstep(.03,.107,abs(from-opening));
		float wake = 1.-smoothstep(.34,.72,abs(along-max(0.,travel)));
		float far = 1.-smoothstep(.0,1.,abs(along-clamp(along,0.,18.)));
		float arrow = abs(fract(along*.52+abs(across-gap)*.31+TIME*.5)-.5);
		vec3 ink = mix(vec3(.94,.07,.24),vec3(.19,.94,.74),gate);
		ink = mix(ink,vec3(1.,.95,.72),max(border,.76*gate*(1.-smoothstep(.026,.11,arrow))));
		paint = vec4(ink,max(wake*.66,(.06+.36*gate+.46*border)*far)*smoothstep(-2.0,0.,along-travel));
	}else if(shape==2){
		float dist = length(local)/1.78;
		float inside = 1.-smoothstep(.975,1.,dist);
		float rim = smoothstep(.90,.95,dist)*inside;
		float beat = (1.-smoothstep(.02,.07,abs(dist-travel)))*step(dist,1.);
		paint = mark(inside,rim,step(dist,travel),beat,0.);
	}else if(shape==3){
		vec2 id = clamp(floor(local/cell+1.5),vec2(0.),vec2(2.));
		vec2 f = abs(local/cell-(id-1.))*2.;
		f = min(f,vec2(1.));
		float d = max(f.x,f.y);
		bool bad = ((mask>>int(id.x+id.y*3.))&1)==1;
		float line = smoothstep(.955,.975,d);
		float weave = smoothstep(.36,.40,abs(fract((local.x+local.y)*.62)-.5));
		if (bad) {
			float cross_ = 1.-smoothstep(.035,.075,abs(f.x-f.y));
			paint = mark(1.,max(line*.55,cross_*(.35+.65*travel)),step(1.-travel,d),0.,weave);
		} else {
			float ring = 1.-smoothstep(.03,.07,abs(length(f)-.62-.06*sin(TIME*7.)));
			paint = safe(1.,line,ring);
		}
	}else if(shape==4){
		float side = dot(local,axis);
		float inside = step(.15,side);
		float rim = 1.-smoothstep(.05,.13,abs(side-.20));
		float reach = side/cell;
		float weave = smoothstep(.34,.40,abs(fract(side*.55)-.5));
		if (side>.02) paint = mark(inside,rim,step(1.-travel,reach),1.-smoothstep(.012,.03,abs(reach-1.+travel)),weave*.7);
		else {
			float glow = 1.-smoothstep(.0,.5,abs(side)/cell);
			paint = safe(.75*glow,0.,smoothstep(.40,.46,abs(fract(side*.55+TIME*.6)-.5))*glow);
		}
	}else{
		float across = dot(local,vec2(-axis.y,axis.x))-gap;
		float along = dot(local,axis);
		float w = abs(across)/opening;
		float inside = 1.-smoothstep(.97,1.,w);
		float rim = smoothstep(.86,.93,w)*inside;
		float chevron = smoothstep(.30,.36,abs(fract((along-abs(across)*.7)*.42-TIME*1.6)-.5));
		paint = mark(inside,max(rim,travel>=1. ? 1. : 0.),step(1.-travel,w),0.,chevron*(1.-smoothstep(.5,.8,w)));
	}
	ALBEDO = paint.rgb;
	ALPHA = clamp(paint.a,0.,1.);
}
