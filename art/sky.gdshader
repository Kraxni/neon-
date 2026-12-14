shader_type sky;
uniform float dusk = 0.0;

float hash(vec2 p) {
	vec3 p3 = fract(p.xyx*.1031);
	p3 += dot(p3,p3.yzx+33.33);
	return fract((p3.x+p3.y)*p3.z);
}
float noise(vec2 p){
	vec2 i = floor(p), f = fract(p);
	f = f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
void sky() {
	vec3 d = EYEDIR;
	float y = d.y;
	vec3 col = mix(vec3(.99,.85,.77),vec3(.30,.74,.96),smoothstep(-.11,.15,y));
	col = mix(col,vec3(.11,.32,.75),smoothstep(.11,.73,y));
	vec3 sun = normalize(vec3(0.19,.16,-1.));
	float radius = length(d-sun);
	col += vec3(.6,.24,.06)*exp(-radius*6.);
	col = mix(col,vec3(1.,.992,.84),1.-smoothstep(.074,.076,radius));
	col += vec3(.45,.43,.36)*(1.-smoothstep(.0008,.0018,abs(radius-.092)));
	float h = abs(y+.055);
	vec2 uv = d.xz/(.07+h)*1.85;
	float n = noise(uv)+.45*noise(uv*2.2)+.18*noise(uv*5.1);
	vec3 cloud = mix(vec3(.77,.75,.91), vec3(1.,.968,.888), smoothstep(.71,1.,n));
	col = mix(col, cloud, smoothstep(.88,.98,n)*smoothstep(0.,.13,h));
	COLOR = mix(col,vec3(.72,.75,.92),smoothstep(.05,.64,-y)*.56);
	COLOR = mix(COLOR,vec3(.24,.13,.45)+vec3(.58,.19,.21)*n,dusk*.88);
}
