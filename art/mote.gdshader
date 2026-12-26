shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled, fog_disabled, blend_premul_alpha;
// A small light: a hot middle and no edge.
void fragment() {
	float face = clamp(dot(NORMAL,VIEW),0.0,1.0);
	float body = smoothstep(.10,.95,face);
	vec3 col = mix(COLOR.rgb,vec3(1.0),pow(face,7.0)*.65);
	ALBEDO = pow(col*body,vec3(1.9));
	ALPHA = body*.55;
}
