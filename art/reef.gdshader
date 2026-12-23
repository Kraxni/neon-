shader_type spatial;
render_mode cull_disabled, specular_disabled;

uniform vec4 dye : source_color = vec4(1.);
uniform int finish = 25;
global uniform vec3 spirit_pos;
varying vec3 world;
varying vec3 albedo;
varying vec3 local;
varying float phase;

// 25 stone, 26 sloped terrace, 27 gilt, 28 pearl, 29 ribbons,
// 30 fish, 31 current, 32 waterfall, 33 silt, 34 tide indication.
void vertex(){
	local = VERTEX;
	albedo = dye.rgb*COLOR.rgb;
	phase = .37*MODEL_MATRIX[3].x+.51*MODEL_MATRIX[3].z;
	if(finish==29){
		VERTEX.x += (.146*sin(1.57*TIME+phase)+.051*sin(4.*TIME+VERTEX.y*5.))*max(0.,VERTEX.y);
	}
	if(finish==30){
		float wave = sin(10.*TIME+phase-4.*VERTEX.x);
		VERTEX.z+=.17*wave*(1.-smoothstep(-.92,.22,VERTEX.x));
		VERTEX.y+=.08*sin(3.*TIME+phase);
	}
	if(finish==33){
		VERTEX.y+=3.*sin(.84*TIME+phase);
		VERTEX.x+=2.*sin(1.15*TIME+phase);
	}
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	if(!FRONT_FACING) NORMAL=-NORMAL;
	if(finish==26 && distance(world.xz,vec2(192.,-35.))>14.997) discard;
	vec3 hero = (VIEW_MATRIX*vec4(spirit_pos+vec3(.0,1.,.0),1.)).xyz;
	float depth = max(.1,-hero.z);
	float line = clamp(-VERTEX.z/depth,.0,1.);
	if((finish==25 || finish==29 || finish==32 || finish==27 || finish==28)
			&& world.y>spirit_pos.y+.25 && -VERTEX.z<depth-.77
			&& length(VERTEX.xy-hero.xy*line)<.57+.64*line) discard;
	float dist = distance(CAMERA_POSITION_WORLD,world);
	float haze=smoothstep(12.,53.,dist);
	vec3 c = albedo;
	float glow = .44;
	vec2 light_uv = world.xz+world.y*vec2(.17,.38);
	float swell = .37*sin(light_uv.x*2.6+TIME*1.2)+.55*cos(light_uv.y*2.16-TIME*.74);
	float caustic = sin(light_uv.x*4.07+swell*2.+TIME*.65)+.66*cos(light_uv.y*3.41+swell*2.3-TIME*.61);
	float thread=1.-smoothstep(.0,.146,abs(caustic));
	float rim=pow(1.-max(.0,dot(NORMAL,VIEW)),2.);
	vec3 normal_world=mat3(INV_VIEW_MATRIX)*NORMAL;
	if(dot(NORMAL,VIEW)<.0) normal_world=-normal_world;
	float shine=max(.0,dot(normal_world,normalize(vec3(-.51,.88,.42))));
	float crown=smoothstep(.0,.86,normal_world.y);
	if(finish==25 || finish==26){
		c *= .95+.055*floor(swell*2.);
		c *= .78+.82*shine;
		c += vec3(.043,.163,.173)*thread*(.15+.85*crown);
		c += vec3(.029,.089,.104)*rim;
		if(finish==26) {
			float d=distance(world.xz,vec2(192.,-35.));
			c*=1.02-.31*smoothstep(3.,13.,d);
		}
	}
	if(finish==27){
		c *= .71+.52*shine+.11*thread;
		c += vec3(.29,.21,.085)*pow(shine,14.);
		glow=.93;
	}
	if(finish==28){
		c = mix(c*(.85+.32*shine),vec3(.83,.99,.92),.345*rim+.11*thread+.44*pow(shine,21.));
		glow=.97;
	}
	if(finish==29){
		c*=.41+smoothstep(-.25,1.27,local.y);
		glow=.48;
	}
	if(finish==30) {
		c = mix(c,vec3(.99,.64,.31),smoothstep(.55,.62,-local.x));
		float stripe = abs(local.y-.02*sin(local.x*8.));
		c=mix(c,vec3(.63,.97,1.),1.-smoothstep(.018,.045,stripe));
		c=mix(c,vec3(.018,.011,.069),1.-smoothstep(.038,.043,length(local.xy-vec2(.34,.054))));
		glow=.91;
	}
	if(finish==31){
		float run = fract(3.*local.y-1.84*TIME);
		c=mix(c,vec3(1.,.99,.92),.34+.66*smoothstep(.61,1.,run));
		glow=1.;
	}
	if(finish==32){
		float jet = .5+.5*sin(world.x*5.+swell*1.7+world.y*1.73+TIME*1.59);
		float edge=fract(world.x*2.+swell*.32+world.y*.11);
		if(edge<.19 && jet<.46) discard;
		float veil = .4+.25*cos(local.y*9.2+.62*sin(world.x*2.+TIME*2.)+TIME*2.5);
		c = mix(c,vec3(.64,.91,1.),jet*.58+.21*edge)*(.44+veil);
		c+=vec3(.22,.36,.33)*smoothstep(.79,1.,abs(local.y)*2.);
		glow=.77;
	}
	if(finish>=33) glow=1.;
	vec3 fog = mix(vec3(.013,.091,.198),vec3(.016,.307,.459),smoothstep(-7.,13.,world.y));
	ALBEDO=c*(1.-glow)*(1.-haze);
	EMISSION=c*glow*(1.-haze)+fog*haze;
}
void light(){
	float sun = smoothstep(-.21,.76,dot(NORMAL,LIGHT));
	DIFFUSE_LIGHT+=ALBEDO*vec3(.41,.77,.82)*sun*ATTENUATION;
}
