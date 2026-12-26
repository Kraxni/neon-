shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, blend_premul_alpha;
// Lightning: ribbons that always turn their face to the lens. NORMAL is the way
// the ribbon runs, UV.x the side of it, UV2.x how wide it is there.
uniform float age = 0.0;
uniform vec4 tint : source_color = vec4(.62,.72,1.0,1.0);
varying float close;
void vertex() {
	vec3 p = (MODELVIEW_MATRIX*vec4(VERTEX,1.0)).xyz;
	vec3 along = mat3(MODELVIEW_MATRIX)*NORMAL;
	p += normalize(cross(along,p)+vec3(1e-6))*UV.x*UV2.x;
	// Never a plank across the lens.
	close = smoothstep(2.6,7.0,-p.z);
	POSITION = PROJECTION_MATRIX*vec4(p,1.0);
}
void fragment() {
	float x = abs(UV.x);
	float beat = (1.0-age*age)*(.72+.28*step(.5,fract(age*4.3+.2)));
	float core = (1.0-smoothstep(.05,.15,x))*beat*close;
	float halo = pow(max(0.0,1.0-x),2.8)*.62*beat*close;
	ALBEDO = pow(tint.rgb*halo+vec3(1.0,.985,.90)*core,vec3(1.7));
	ALPHA = clamp(core+halo*.18,0.0,1.0);
}
