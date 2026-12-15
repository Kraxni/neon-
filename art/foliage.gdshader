shader_type spatial;
render_mode cull_disabled, specular_disabled;

uniform vec4 dye : source_color = vec4(1.0);
uniform int finish = 8;
global uniform vec3 spirit_pos;
varying vec3 paint;
varying vec3 world;
varying float tip;
varying vec2 span;

void vertex(){
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	span = VERTEX.xz;
	paint = COLOR.rgb*dye.rgb;
	bool flag = finish==10;
	tip = finish==23 ? VERTEX.y : flag ? clamp(.5-VERTEX.y,0.,1.) : clamp(VERTEX.y*1.42,0.,1.);
	float wind = .11*sin(TIME*1.9+world.x*.53+world.z*.82) + .07*sin(TIME*3.45-world.x*.82+world.z*.19);
	if(flag){
		VERTEX.z += tip*(wind+.12*sin(TIME*3.+VERTEX.y*5.));
		VERTEX.x += tip*.12;
	}else if(finish==8){
		vec3 delta = world-spirit_pos;
		float bent = 1.-smoothstep(.31,1.18,length(delta));
		vec3 drift = vec3(.44*wind,0.,.12*wind)+delta*bent*.37;
		mat3 axes = mat3(normalize(MODEL_MATRIX[0].xyz), normalize(MODEL_MATRIX[1].xyz), normalize(MODEL_MATRIX[2].xyz));
		VERTEX += (drift * axes)*tip;
		VERTEX.y *= 1.-bent*.57;
	}else if(finish==9){
		VERTEX.x += .2*wind;
	}
}

void fragment(){
	if(!FRONT_FACING) NORMAL = -NORMAL;
	vec3 c = paint;
	if(finish==8){
		c *= mix(vec3(.64,.69,.67),vec3(1.16,1.14,1.07),tip);
		c += vec3(.08,.073,.014)*smoothstep(.81,1.,tip);
	}else if(finish==10){
		float band = step(.965,fract(tip*3.1));
		c=mix(c,vec3(.94,.67,.25),band);
	}
	if(finish==23){
		float band = smoothstep(.003,.011,.046-abs(tip-.80));
		float rim = 1.-smoothstep(.021,.031,abs(tip-.925));
		c=mix(c,vec3(.97,.82,.54),max(rim,band));
	}
	if(finish==11){
		float eye = length(span-vec2(.63,0.));
		c = mix(c,vec3(.37,.06,.23),.87*smoothstep(.76,.85,span.x));
		c = mix(c,vec3(.8,.26,.18),1.-smoothstep(.09,.126,eye));
		c = mix(c,vec3(1.,.97,.8),1.-smoothstep(.068,.08,eye));
	}
	float haze = smoothstep(7.,65.,distance(CAMERA_POSITION_WORLD,world));
	ALBEDO = c*(1.-haze);
	EMISSION = c*(finish==11 ? .77 : .29)*(1.-haze)+haze*vec3(.48,.68,.82);
}
void light(){
	float sun = smoothstep(-.48,.9,dot(NORMAL,LIGHT));
	DIFFUSE_LIGHT += ALBEDO*vec3(.55,.48,.31)*sun*ATTENUATION;
}
