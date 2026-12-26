shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
// Metal and dark stone let into a floor, drawn as lines and never as blocks:
// every edge is worked out per pixel, so it stays clean at any distance.
// UV: how far across the stroke and half its width, in metres. UV2: how far
// along it and how long it is. Alpha of the paint: one for metal, half for stone.
#include "res://art/hour.gdshaderinc"
varying vec3 world;
varying float haze;

float hash(vec2 p) { return fract(sin(dot(p,vec2(41.3,289.1)))*43758.5); }
float noise(vec2 x) {
	vec2 i = floor(x);
	vec2 f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}

void vertex() {
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	haze = far_haze(distance(CAMERA_POSITION_WORLD,world));
}

void fragment() {
	float round_ = UV.y*.92;
	vec2 q = vec2(abs(UV.x)-UV.y+round_,round_-min(UV2.x,UV2.y-UV2.x));
	float d = length(max(q,0.))+min(max(q.x,q.y),0.)-round_;
	float aa = max(fwidth(d),.0008)*.75;
	float inside = smoothstep(aa,-aa,d);
	// A little of it has gone where the most feet have been.
	float worn = noise(world.xz*1.3)*.62+noise(world.xz*4.7+9.)*.38;
	float left = smoothstep(.16,.44,worn+clamp(-d*2.4,0.,.16));
	float groove = smoothstep(.05,-.005,d)*(1.-inside);
	bool metal = COLOR.a>.75;
	// The edge of it catches light the way a sunken line does.
	vec3 r1 = cross(dFdy(VERTEX),NORMAL);
	vec3 r2 = cross(NORMAL,dFdx(VERTEX));
	float det = dot(dFdx(VERTEX),r1);
	vec3 way = sign(det)*(dFdx(d)*r1+dFdy(d)*r2)/max(1e-9,abs(det));
	vec3 n = normalize(NORMAL+way*.55*smoothstep(-.034,-.004,d)*inside*float(metal));
	vec3 col = pow(COLOR.rgb,vec3(1.95));
	col *= .82+.36*noise(world.xz*2.9+31.);
	vec3 up = (INV_VIEW_MATRIX*vec4(n,0.)).xyz;
	if (metal) col *= .74;
	vec3 lit = col*(mix(story_ground.rgb,story_sky.rgb,smoothstep(-.75,.85,up.y))*.58+.07);
	if (metal) {
		vec3 rw = (INV_VIEW_MATRIX*vec4(reflect(-VIEW,n),0.)).xyz;
		lit += col*(story_sky.rgb*.26+vec3(1.,.93,.8)*.42*smoothstep(.0,.3,rw.y)*(1.-smoothstep(.35,.8,rw.y)));
	}
	float cover = max(inside*mix(.30,metal ? .96 : .74,left),groove*.34);
	vec3 tone = mix(vec3(0.),vec3(1.),inside);
	ALBEDO = col*tone*(1.-haze);
	EMISSION = lit*tone*(1.-haze)+story_haze.rgb*haze;
	NORMAL = n;
	ROUGHNESS = .5;
	ALPHA = cover;
}

void light() {
	DIFFUSE_LIGHT += smoothstep(-.38,1.,dot(NORMAL,LIGHT))*mix(.10,1.,ATTENUATION)*LIGHT_COLOR*.315;
}
