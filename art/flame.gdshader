shader_type spatial;
render_mode ambient_light_disabled;
// Wick: one skin of fire with a face drawn on it. The sculptor painted the
// colour of each height into the vertices; this makes it burn, lean and speak.
instance uniform float veil = 0.0;
instance uniform vec4 wash : source_color = vec4(1.0);
instance uniform float flash = 0.0;
instance uniform float ember = 1.0;
// 1 on the piece that carries the face and the crown of flames.
instance uniform float face = 0.0;
// Height, spread, how far it leans back, and how far the fire has burned.
instance uniform vec4 flare = vec4(1.0,0.0,0.0,0.0);
// How open the eyes are, how much they smile, and where they look.
instance uniform vec4 look = vec4(1.0,0.0,0.0,0.0);
// Angle and lift of the brows, and how rosy the cheeks are.
instance uniform vec4 brow = vec4(0.0,0.0,1.0,0.0);
// Width, how far it is open, how much it smiles, how round it is.
instance uniform vec4 mouth = vec4(.055,0.0,.45,0.0);
global uniform vec4 story_sky : source_color;
varying vec3 local;

float hash(vec3 p) { p = fract(p*.3183+.1); p *= 17.0; return fract(p.x*p.y*p.z*(p.x+p.y+p.z)); }
float noise(vec3 x) {
	vec3 i = floor(x); vec3 f = fract(x); f = f*f*(3.0-2.0*f);
	return mix(mix(mix(hash(i),hash(i+vec3(1,0,0)),f.x),mix(hash(i+vec3(0,1,0)),hash(i+vec3(1,1,0)),f.x),f.y),
		mix(mix(hash(i+vec3(0,0,1)),hash(i+vec3(1,0,1)),f.x),mix(hash(i+vec3(0,1,1)),hash(i+vec3(1,1,1)),f.x),f.y),f.z);
}

void vertex() {
	local = CUSTOM0.w>1.5 ? CUSTOM0.xyz : VERTEX;
	if (face>.5) {
		// Nothing moves below the brim; the tips move most, and last.
		float h = max(0.0,local.y-.10);
		float t = h*h/(h+.22);
		float w = flare.w-local.y*4.6+local.z*2.0;
		VERTEX.y += (flare.x-1.0)*t+.035*t*sin(w*1.3+local.x*7.0);
		VERTEX.x += flare.y*t*clamp(local.x*1.9,-1.0,1.0)+.085*t*sin(w)+.03*t*sin(w*2.1+1.0);
		VERTEX.z += -flare.z*t*1.2+.05*t*cos(w*.8+local.x*3.0);
	}
}

float segment(vec2 p, vec2 a, vec2 b) { vec2 d = b-a; return length(p-a-d*clamp(dot(p-a,d)/dot(d,d),0.0,1.0)); }

// Blue where it is fed, cream at the heart, rose where it lets go.
vec3 burn(float y) {
	vec3 c = mix(vec3(.10,.30,1.0),vec3(.20,.62,1.0),smoothstep(.47,.535,y));
	c = mix(c,vec3(1.0,.93,.76),smoothstep(.525,.625,y));
	c = mix(c,vec3(1.0,.80,.30),smoothstep(.70,1.02,y));
	c = mix(c,vec3(1.0,.46,.12),smoothstep(1.00,1.36,y));
	c = mix(c,vec3(1.0,.17,.13),smoothstep(1.30,1.62,y));
	c = mix(c,vec3(1.0,.14,.34),smoothstep(1.56,1.84,y));
	return mix(c,vec3(1.0,.45,.72),smoothstep(1.80,2.02,y));
}

void fragment() {
	float grain = fract(52.982*fract(dot(FRAGCOORD.xy,vec2(0.06711,0.00584))));
	if (veil>0.01 && grain<veil*.78) discard;
	vec3 n = normalize(NORMAL);
	float f = clamp(dot(n,VIEW),0.0,1.0);
	vec3 up = (INV_VIEW_MATRIX*vec4(n,0.0)).xyz;
	vec3 col = face>.5 ? burn(local.y+.95+.05*sin(TIME*1.3+local.x*6.0)*smoothstep(.1,.5,local.y)) : pow(COLOR.rgb,vec3(1.75));
	// Light climbs through it in long slow folds, more of it near the tips.
	float high = smoothstep(.02,.75,local.y)*face;
	float fold = noise(vec3(local.x*4.2,local.y*1.7-TIME*1.25,local.z*4.2)+3.0);
	col *= 1.0+(smoothstep(.25,.80,fold)-.42)*(.10+.42*high);
	// Thick in the middle and hot; thin at the edge, where its colour shows.
	float core = smoothstep(.10,.95,f);
	col = mix(col*vec3(1.0,.66,.50),col+vec3(.16,.15,.12)*(1.0-.5*high),core);
	col += vec3(1.0,.70,.38)*pow(1.0-f,3.2)*.46;
	col *= .92+.13*smoothstep(-.7,.8,up.y);
	col = mix(vec3(dot(col,vec3(.38,.50,.12))*1.1),col,wash.a)*wash.rgb;
	float gloss = 0.0;
	if (face>.5) {
		vec2 q = local.xy;
		float front = smoothstep(.02,.10,local.z);
		float px = max(fwidth(q.x),fwidth(q.y))*1.1+.0004;
		float s = q.x<0.0 ? -1.0 : 1.0;
		vec2 m = vec2(abs(q.x),q.y);
		// Cheeks first, under everything.
		float rose = 1.0-length((m-vec2(.248,-.150))/vec2(.062,.038));
		col = mix(col,vec3(1.0,.20,.10)*wash.rgb,smoothstep(0.0,.55,rose)*.50*brow.z*front);
		// Eyes: ink with an ember at the bottom of it.
		vec2 e = q-vec2(.146*s,-.028);
		float open = max(look.x,.05);
		e.y -= look.y*(.022-9.5*e.x*e.x);
		vec2 size = vec2(.068,.104);
		vec2 r = e/vec2(size.x,size.y*open);
		float edge = (1.0-length(r))*size.x*min(1.0,open*1.5);
		float ink = smoothstep(-px,px,edge)*front;
		vec2 g = (e-look.zw*vec2(.016,.018))/size;
		vec3 iris = mix(vec3(.035,.006,.030),vec3(.46,.075,.030),smoothstep(.25,-.95,g.y));
		iris = mix(iris,vec3(1.0,.42,.10),smoothstep(.34,.0,length((g-vec2(0.0,-.62))/vec2(1.0,.55)))*.62);
		float spark = smoothstep(.10,-.02,length((g-vec2(-.26,.40))/vec2(1.0,.72))-.26);
		spark = max(spark,.75*smoothstep(.08,-.02,length((g-vec2(.32,-.22))/vec2(1.0,.72))-.10));
		iris = mix(iris,vec3(1.0,.97,.90),spark*smoothstep(.16,.42,open));
		// Brows are two strokes of a cooler red.
		float ba = s*brow.x;
		vec2 b = q-vec2(.150*s,.122+brow.y);
		vec2 along = vec2(cos(ba),sin(ba));
		vec2 bq = vec2(dot(b,along),dot(b,vec2(-along.y,along.x)));
		bq.y += 3.6*bq.x*bq.x-.006;
		float thick = .0125*(1.0-.45*smoothstep(-.02,.06,bq.x*s));
		float stroke = length(bq-vec2(clamp(bq.x,-.050,.050),0.0))-thick;
		col = mix(col,vec3(.50,.050,.045),smoothstep(px,-px,stroke)*front);
		col = mix(col,iris,ink);
		// The mouth: a line that opens.
		vec2 k = q-vec2(0.0,-.176);
		float w = mix(mouth.x,.032,mouth.w);
		float u = clamp(k.x/w,-1.0,1.0);
		float top = mouth.z*(u*u-.55)*.030+mouth.w*.026*sqrt(max(0.0,1.0-u*u));
		float drop = mouth.y*(.070+.012*mouth.w)*pow(max(0.0,1.0-u*u),.62);
		float line = length(vec2(max(0.0,abs(k.x)-w),k.y-top))-.0072;
		float low = length(vec2(max(0.0,abs(k.x)-w),k.y-top+drop))-.0045;
		float inside = min(min(w-abs(k.x),top-k.y),k.y-top+drop);
		float gap = smoothstep(-px,px,inside)*step(.004,drop+.004*step(.01,mouth.y));
		vec3 throat = mix(vec3(.22,.012,.030),vec3(1.0,.22,.16),smoothstep(.0,.35,1.0-length((k-vec2(0.0,top-drop+.004))/vec2(w*.72,.030))));
		col = mix(col,throat,gap*front);
		col = mix(col,vec3(.36,.030,.040),max(smoothstep(px,-px,line),smoothstep(px,-px,low)*step(.01,mouth.y))*front);
		gloss = ink;
	}
	ALBEDO = col*.16*(1.0-gloss*.5);
	EMISSION = col*(.86+.06*story_sky.rgb)*ember;
	EMISSION += flash*vec3(1.0,.60,.24)*(.16+1.5*pow(1.0-f,1.3));
	NORMAL = n;
	ROUGHNESS = .5;
}

void light() {
	float d = dot(NORMAL,LIGHT);
	DIFFUSE_LIGHT += smoothstep(-.6,1.0,d)*LIGHT_COLOR*.34;
	SPECULAR_LIGHT += pow(max(0.0,dot(NORMAL,normalize(LIGHT+VIEW))),30.0)*.035*LIGHT_COLOR;
}
