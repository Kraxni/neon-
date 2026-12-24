shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// The cut itself. UV.x runs from the blade back to where it has been, UV.y
// from the hilt to the tip. COLOR.a carries strength and UV2.x the school.
varying float school;
varying float along;
float hash(vec2 p) { p = fract(p*vec2(123.34,456.21)); p += dot(p,p+45.32); return fract(p.x*p.y); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
void vertex() { school = UV2.x; along = UV2.y; }
void fragment() {
	float old = UV.x;
	float h = UV.y;
	float streak = noise(vec2(along*3.0,h*22.0))*.65+noise(vec2(along*9.0,h*46.0))*.35;
	// The tail burns away from the hilt outward and leaves the rim for last.
	float keep = smoothstep(old*1.35-.30,old*1.35+.02,h*.72+streak*.42);
	float body = smoothstep(.0,.38,h)*keep;
	float rim = smoothstep(.80,.93,h)*smoothstep(1.0,.965,h);
	float lead = smoothstep(.16,.0,old);
	vec3 tint = COLOR.rgb;
	vec3 col = mix(tint*.80,tint*1.18+.05,streak);
	if (school<.5) col = mix(col,vec3(1.0,.80,.25),smoothstep(.45,.95,h+streak*.3-old*.6)*.85);
	else if (school<1.5) col = mix(col,vec3(.86,1.0,1.0),smoothstep(.62,.72,noise(vec2(along*5.0-old*3.0,h*8.0)))*.8);
	else if (school<2.5) col = mix(col,vec3(.98,1.0,.55),smoothstep(.6,.8,streak)*.7);
	else if (school<3.5) col = mix(col,vec3(1.0),smoothstep(.5,.8,streak)*.7);
	col = mix(col,vec3(1.0,.995,.95),clamp(rim*(1.0-old*.7)+lead*.55*h,0.0,1.0));
	float alpha = max(body*(.90-.35*old),rim*(1.0-old))*COLOR.a*smoothstep(1.0,.82,old);
	if (alpha<.01) discard;
	ALBEDO = pow(col,vec3(1.9));
	ALPHA = clamp(alpha,0.0,1.0);
}
