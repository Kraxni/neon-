shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled, fog_disabled, cull_back;
// Where the hero was a moment ago.
uniform vec4 tint : source_color = vec4(1.0);
uniform float strength = 0.0;
void fragment() {
	float rim = pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),1.4);
	ALBEDO = mix(tint.rgb,vec3(1.0),rim*.5);
	ALPHA = strength*(.22+.78*rim);
}
