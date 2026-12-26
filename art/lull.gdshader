shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, blend_premul_alpha;
// A minute let out of its glass, lying on the floor: a dial without a clock.
// The hand goes round once, and then the minute is over.
uniform float spent = 0.0;
uniform float open = 1.0;
uniform vec4 tint : source_color = vec4(1.0,.85,.55,1.0);

float line(float d, float w) { float a = fwidth(d)*1.2; return 1.0-smoothstep(w-a,w+a,d); }

void fragment() {
	vec2 p = (UV*2.0-1.0)/max(.001,open);
	float r = length(p);
	float turn = fract(atan(p.x,-p.y)/TAU+1.0);
	float left = step(spent,turn);
	// The rim, dimmer where the hand has been.
	float rim = line(abs(r-.955),.012)*mix(.28,1.0,left);
	float inner = line(abs(r-.70),.004)*.4*mix(.4,1.0,left);
	float slot = fract(turn*12.0+.5)-.5;
	float big = step(abs(fract(turn*4.0+.125)-.125),.13);
	float marks = line(abs(slot)*r*TAU/12.0,mix(.008,.016,big))*step(mix(.86,.80,big),r)*step(r,.93)*mix(.3,1.0,left);
	vec2 dir = vec2(sin(spent*TAU),-cos(spent*TAU));
	float along = dot(p,dir);
	float hand = line(length(p-dir*along),mix(.016,.004,clamp(along/.86,0.0,1.0)))*step(-.10,along)*step(along,.88);
	float hub = line(abs(r-.05),.012);
	// What is left of it glows, from the rim inwards.
	float pool = smoothstep(.15,1.0,r)*step(r,.955)*(.05+.20*left*(.8+.2*sin(r*26.0-TIME*2.0)));
	float ink = clamp(rim+inner+marks+hand+hub,0.0,1.0);
	float cover = clamp(ink*.85+pool*.55,0.0,1.0)*step(r,1.0);
	ALBEDO = tint.rgb*(ink*1.1+pool);
	ALPHA = cover*.75;
}
