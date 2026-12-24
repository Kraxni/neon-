shader_type spatial;
render_mode unshaded, cull_back;
// Thin luminous lids deform in the plane tangent to the curved mask.
uniform float opening = 1.;
uniform float arch = .0;
uniform float width = 1.;
uniform float focus = .0;
uniform vec4 glow : source_color = vec4(1.);

void fragment(){
	vec2 q = (UV-.5)*2.;
	q.x /= max(.22,width);
	q.y += arch*(.224-2.14*q.x*q.x);
	vec2 size = vec2(.60,.72*opening+.075);
	float dist = length(q/size);
	float glimmer = length((q-vec2(-.20,-.30*opening))/vec2(.15,.17));
	float edge = smoothstep(.74,1.,dist);
	float aa = clamp(fwidth(dist),.01,.36);
	if(dist>1.+aa) discard;
	vec3 base = mix(vec3(1.,.96,.77),glow.rgb,smoothstep(-.24,.83,q.y)*.65);
	base += .52*(1.-smoothstep(.55,1.,glimmer))+.086*focus;
	vec3 ink = mix(base,mix(glow.rgb,vec3(1.),.25),.30*edge);
	ALBEDO = mix(ink,vec3(.03,.045,.16),smoothstep(1.-aa,1.+aa,dist));
}
