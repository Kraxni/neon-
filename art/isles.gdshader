shader_type spatial;
render_mode specular_disabled, cull_back;

uniform vec4 dye : source_color = vec4(1.0);
// 0 enamel, 1 light, 2 meadow, 3 moving leaves, 4 waterfall, 5 petal, 6 occluder
uniform int finish = 0;
global uniform float view_arm;
varying vec3 world;
varying float height;
varying vec3 paint;
varying float haze;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	height = VERTEX.y + 0.5;
	paint = dye.rgb * COLOR.rgb;
	haze = smoothstep(7.0, 87.0, distance(CAMERA_POSITION_WORLD,world));
	if (finish == 3) {
		VERTEX.x += 0.12*height*sin(TIME*2.1 + world.x*1.3+world.z*0.56);
	}
	if (finish == 5) {
		VERTEX.x += 0.28*sin(TIME*2.0+world.y);
	}
}

void fragment() {
	if ((finish == 6 || finish == 4) && -VERTEX.z < view_arm-.42) {
		// Cut away near scenery in a cone around the view axis.
		float dist = -VERTEX.z;
		float coverage = max(dist/(view_arm-.42), length(VERTEX.xy+vec2(0.,1.))/1.73);
		float noise = fract(52.982*fract(dot(FRAGCOORD.xy,vec2(0.06711,0.00584))));
		if (coverage < 0.97 + noise * 0.03) discard;
	}
	vec3 col = paint;
	float glow = 0.0;
	if (finish == 2) {
		float m = sin(world.x*1.6+sin(world.z*2.3)) * cos(world.z*1.47+sin(world.x*2.7));
		m += sin(world.x*5.6+world.z*4.4)*0.18;
		col *= 0.95 + 0.037*floor(m*2.5);
	}
	if (finish == 3 || finish == 6) {
		col *= mix(vec3(.73,.76,.86),vec3(1.17,1.12,1.03),height);
	}
	if (finish == 7) {
		float ripples = sin(3.8*world.z+TIME*1.9+sin(world.x*5.0))*cos(world.x*2.3+TIME);
		col += smoothstep(.65,.96,ripples)*vec3(.45,.29,.11);
		glow = .62;
	}
	if (finish == 4) {
		float s = sin(world.y*2.0 + TIME*6.0+sin(world.x*4.0+world.z*4.0)*3.0);
		col = mix(col,vec3(0.88,1.,1.),smoothstep(0.8,1.,s)*0.5+smoothstep(0.92,1.,height)*.5);
		glow = 0.65;
	}
	if (finish == 1 || finish == 5) glow = 1.0;
	float fog = min(1.0, haze*.93 + smoothstep(4.0,22.0,-world.y)*0.9);
	vec3 fog_color = mix(vec3(.38,.65,.84), vec3(.86,.84,.92),smoothstep(0.0,1.0,fog));
	vec3 ink = col*(1.0-fog);
	float rim = pow(1.0-max(0.0,dot(NORMAL,VIEW)),3.0);
	ALBEDO = ink*(1.0-glow);
	EMISSION = ink*glow + fog_color*fog + rim*vec3(.05,.04,.02);
}

void light(){
	float n = dot(NORMAL,LIGHT);
	float sun = smoothstep(-0.3,0.9,n) * ATTENUATION;
	DIFFUSE_LIGHT += ALBEDO * vec3(0.73,0.62,0.43) * sun;
}
