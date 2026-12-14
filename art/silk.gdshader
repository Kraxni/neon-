shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;

// A narrow hot seam and a cooler translucent edge. The shape and color
// are interpolated along the world-space spine, even on a bending gust.
void fragment() {
	float edge = abs(UV.x*2.0-1.);
	float seam = 1.-smoothstep(.04,.19,abs(UV.x-.305));
	float haze = 1.-smoothstep(.73,1.,edge);
	vec3 base = COLOR.rgb*mix(.69,1.08,UV.x);
	vec3 glow = mix(base,vec3(1.,.98,.83),seam*.79);
	ALBEDO = glow;
	ALPHA = clamp(COLOR.a*(.38+.59*haze+.25*seam),0.,1.);
}
