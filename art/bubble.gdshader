shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled, fog_disabled, cull_back;
// Thin glass: clear in the middle, soap colours at the edge.
void fragment() {
	float rim = pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),2.2);
	vec3 soap = .72+.28*cos(6.28*(rim*1.4+NORMAL.y*.35+TIME*.12)+vec3(0.0,2.1,4.2));
	float glint = smoothstep(.93,.98,dot(NORMAL,normalize(vec3(-.45,.62,.64))));
	ALBEDO = mix(soap,vec3(1.0),glint);
	ALPHA = clamp(.05+.75*rim+glint*.85,0.0,1.0);
}
