shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, blend_premul_alpha;
// The dial that opens on the floor. Round whoever has fallen it fills up the
// wrong way, and so do its hands; round whoever has won it goes the right way.
uniform float age = 0.0;
uniform float way = -1.0;
uniform float gone = 0.0;
uniform vec3 tint : source_color = vec3(1.,.87,.62);
varying vec2 at;
void vertex() { at = VERTEX.xz; }
float bar(vec2 p,float turn,float from,float to,float wide,float soft) {
	vec2 aim = vec2(sin(turn),-cos(turn));
	float along = dot(p,aim);
	float off = abs(dot(p,vec2(-aim.y,aim.x)));
	float k = clamp((along-from)/(to-from),0.,1.);
	float w = wide*min(k*4.,(1.-k)*1.34);
	return smoothstep(w+soft,max(0.,w-soft),off)*step(from,along)*step(along,to);
}
void fragment() {
	float r = length(at);
	float soft = max(fwidth(r)*1.1,.004);
	float a = atan(at.x,-at.y);
	float turned = fract(way*a/TAU+1.0);
	float shown = smoothstep(turned-.03,turned+.01,(age-.18)/.75);
	float slot = a*60./TAU;
	float nth = round(slot);
	float off = abs(slot-nth)*TAU/60.*r;
	float hour = 1.-step(.5,abs(mod(nth+60.,5.)));
	float notch = smoothstep((hour>.5?.026:.011)+soft,(hour>.5?.026:.011)-soft*.5,off)*smoothstep(1.98-.20*hour-soft,1.98-.20*hour+soft,r)*smoothstep(2.10+soft,2.10-soft,r);
	float rims = smoothstep(.014+soft,.0,abs(r-2.20))+.55*smoothstep(.008+soft,.0,abs(r-2.27));
	float back = min(.42*pow(max(0.,age-.5),2.),1.35*max(0.,age-.5));
	float in_ = smoothstep(.40,.95,age);
	float hands = max(bar(at,way*back*2.6+.5,.42,1.86,.040,soft),bar(at,way*back*.22-1.9,.42,1.30,.062,soft))*in_;
	float glow = exp(-pow((r-2.2)*3.2,2.))*.16*shown+.10*smoothstep(2.2,.2,r)*in_;
	float k = clamp((notch*(.62+.38*hour)+rims*.8)*shown+hands,0.,1.);
	float left = 1.-gone;
	ALBEDO = tint*(k*1.15+glow)*left;
	ALPHA = k*.92*left;
}
