shader_type spatial;
render_mode cull_disabled, specular_disabled;
global uniform float view_arm;
uniform int finish;
uniform vec4 dye : source_color = vec4(1.);
varying vec3 world;
varying vec3 ink;
varying vec3 stone;

void vertex(){
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	ink = COLOR.rgb*dye.rgb;
	stone = VERTEX;
	if(finish==21){
		VERTEX.x += .055*sin(TIME*3.+VERTEX.y*5.);
		VERTEX.z += .045*cos(TIME*2.3+VERTEX.y*5.);
	}
}

void fragment(){
	if(!FRONT_FACING) NORMAL = -NORMAL;
	if(finish==17 && -VERTEX.z < view_arm-.51){
		float dist = length(VERTEX.xy+vec2(0.,1.));
		if(dist<1.65 || -VERTEX.z<1.16) discard;
	}
	float wave = sin(world.x*1.6+world.z*1.8+sin(world.y*4.1+world.z));
	float etch = cos(world.x*3.65+sin(world.z*4.3)+wave*1.7);
	float glow = .18;
	vec3 col = ink;
	if(finish==17){
		float dust = smoothstep(.63,.93,stone.y+.12*wave);
		col = mix(ink*.64,ink*1.33+vec3(.14,.05,.0),dust);
		col += vec3(.24,.049,.025)*(1.-smoothstep(-4.,.05,world.y));
		float seam = abs(fract(1.4*world.y+wave*.11)-.5);
		col += vec3(.088,.027,.01)*(1.-smoothstep(.0,.06,seam));
	}else if(finish==18){
		col *= .87+floor(etch*3.+wave)*.036;
		float lode = abs(wave*.7+etch);
		col += vec3(.26,.089,.017)*(1.-smoothstep(.02,.062,lode))*smoothstep(.05,.48,wave);
	}else if(finish==19){
		float flow = sin(.98*world.x+TIME*.67+1.37*world.z)+.68*cos(.79*world.z+world.x*.3-TIME*.81);
		float ripple = abs(sin(flow*3.6+wave*.39+TIME*.7));
		col = mix(vec3(.45,.039,.08),ink,smoothstep(-1.2,.97,flow));
		col = mix(col,vec3(1.,.74,.19),1.-smoothstep(.014,.19,ripple));
		glow = 1.;
	}else if(finish==20){
		float caustic = sin(4.4*world.x+TIME*2.38+sin(world.z*2.4))+sin(world.z*4.21+TIME*2.3);
		col += vec3(.54,.31,.23)*(1.-smoothstep(.0,.11,abs(caustic)));
		glow = .9;
	}else if(finish==21){
		col = mix(ink,vec3(1.,.95,.74),.36+.27*sin(9.*world.y-TIME*5.));
		glow = .93;
	}else if(finish==22){
		col = mix(ink*.61,ink+vec3(.26,.23,.22),smoothstep(.18,.93,stone.y));
		col += vec3(.126,.095,.061)*sin(TIME*1.9+world.z*2.1);
		glow = .83;
	}
	float fog = smoothstep(20.,65.,distance(CAMERA_POSITION_WORLD,world));
	ALBEDO = col*(1.-glow)*(1.-fog);
	EMISSION = mix(col*glow,vec3(.57,.46,.67),fog);
}

void light(){
	float sun = smoothstep(-.45,.89,dot(NORMAL,LIGHT));
	DIFFUSE_LIGHT += ALBEDO*vec3(.79,.56,.33)*sun*ATTENUATION;
}
