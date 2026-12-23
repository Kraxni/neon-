shader_type sky;

// The shallow sun breaks into shifting columns above the roofs.
void sky() {
	vec3 dir = normalize(EYEDIR);
	float elev = smoothstep(-.61,.92,dir.y);
	float wave = sin(dir.x*12.+dir.z*8.+.46*TIME)+.63*sin(dir.z*7.-.28*TIME);
	float shafts = .5+.5*sin(dir.x*42.+dir.z*21.+wave*1.3-.18*TIME);
	float corona = max(0.,dot(dir,normalize(vec3(-.36,.88,-.52))));
	vec3 col = mix(vec3(.008,.024,.124),vec3(.015,.58,.7),elev*elev);
	col += vec3(.023,.068,.092)*elev*shafts*(.7+wave*.19);
	col += vec3(.4,.47,.36)*pow(corona,11.);
	if(dir.y>0.15) {
		vec2 uv = dir.xz/max(.17,dir.y);
		float crest = abs(sin(uv.y*41.+TIME+wave)+.62*sin(uv.x*33.-TIME*.79));
		col += vec3(.21,.25,.17)*smoothstep(.15,.84,dir.y)*(1.-smoothstep(.0,.14,crest));
	}
	COLOR = col;
}
