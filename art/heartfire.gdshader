shader_type spatial;
render_mode unshaded, cull_back;

uniform vec4 dye : source_color = vec4(1.);
uniform int finish;
varying vec3 axis;

void vertex() {
	axis = VERTEX;
	float lobe = 1. + .081*sin(8.*VERTEX.x+7.*VERTEX.y+TIME*9.);
	VERTEX.xy *= lobe;
}

void fragment() {
	float edge = 1.-clamp(dot(NORMAL, VIEW),0.,1.);
	float band = axis.z + .12*sin(11.*axis.x+9.*axis.y+TIME*6.1);
	float curl = abs(sin(15.*band+TIME*4.+axis.y*4.));
	vec3 heat = finish == 13 ? vec3(1.,.77,.16) : vec3(.98,1.,.92);
	vec3 tint = mix(dye.rgb*vec3(.91,.74,.86),heat,smoothstep(-.29,.37,band)*.81);
	vec3 highlight = mix(heat,vec3(1.,1.,.95),.69);
	float center = (1.-smoothstep(.11,.48,edge))*smoothstep(-.19,.2,band);
	float fleck = (1.-smoothstep(.02,.18,curl))*(1.-smoothstep(.35,.75,edge));
	ALBEDO = mix(tint,highlight,clamp(center+.52*fleck+.55*smoothstep(.42,.89,edge),0.,1.));
}
