shader_type spatial;
render_mode cull_disabled, unshaded, blend_mix, depth_draw_never;

uniform int shape = 0;
uniform vec2 center;
uniform vec2 axis;
uniform float travel = 0.;
uniform float gap = 2.6;
uniform float opening = 1.76;
varying vec2 local;

void vertex(){
	local = (MODEL_MATRIX*vec4(VERTEX,1.)).xz-center;
}

void fragment(){
	vec3 edge = vec3(1.,.24,.15);
	vec3 danger = vec3(.94,.07,.24);
	vec3 bright = vec3(1.,.88,.51);
	float alpha = 0.;
	vec3 ink = vec3(0.);
	if(shape==0){
		float dist = abs(length(local)-travel);
		float crest = 1.-smoothstep(.024,.079,dist);
		float border = 1.-smoothstep(.012,.039,abs(dist-.42));
		ink = mix(danger,bright,crest+.76*border);
		alpha = (1.-smoothstep(.43,.5,dist))*(.64+.27*max(crest,border));
	}else if(shape==1){
		float across = dot(local,vec2(-axis.y,axis.x));
		float along = dot(local,axis);
		float distance_to_gap = abs(across-gap);
		float safe = 1.-smoothstep(opening-.08,opening,distance_to_gap);
		float border = 1.-smoothstep(.03,.107,abs(distance_to_gap-opening));
		float wake = 1.-smoothstep(.34,.72,abs(along-max(0.,travel)));
		float far = 1.-smoothstep(.0,1.,abs(along-clamp(along,0.,18.)));
		float arrow = abs(fract(along*.52+abs(across-gap)*.31+TIME*.5)-.5);
		ink = mix(danger,vec3(.19,.91,.74),safe);
		ink = mix(ink,bright,max(border,.76*safe*(1.-smoothstep(.026,.11,arrow))));
		alpha = max(wake*.61,(.047+.34*safe+.44*border)*far)*smoothstep(-2.0,0.,along-travel);
	}else{
		float dist = length(local);
		float outer = 1.-smoothstep(.03,.09,abs(dist-1.74));
		float fill = 1.-smoothstep(1.73,1.8,dist);
		float inner = 1.-smoothstep(.066,.127,abs(dist-travel*1.78));
		ink = mix(danger,edge,step(dist,travel*1.78));
		ink = mix(ink,bright,inner*.92+.34*outer);
		alpha = .96*max(max(outer,inner),fill*(.27+.16*travel));
	}
	ALBEDO = ink;
	ALPHA = clamp(alpha,0.,1.);
}
