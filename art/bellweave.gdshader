shader_type spatial;
render_mode cull_back, specular_disabled;

// Wrapped key and pale sky bounce keep the mask readable from all directions.
// A restrained live shadow term anchors the costume in the environment.
uniform vec4 dye : source_color = vec4(1.0);
uniform int surface = 0;
uniform float magic = 0.;
uniform vec4 accent : source_color = vec4(1.0);
#include "relief.gdshaderinc"
// Which painted material each of the surfaces above is made of, and how large.
const int MADE[6] = { 2,4,1,4,2,0 };
const float SIZE[6] = { 4.2,1.6,2.4,1.0,5.0,2.0 };
varying float height;
varying vec3 model_pos;
varying float shelter;

void vertex() {
	// tools/spirit_rig.py keeps the resting place of every point in the UVs, and
	// how sheltered it is in the last of them.
	model_pos = vec3(UV.x,UV.y,UV2.x);
	height = model_pos.y;
	shelter = UV2.y;
}

void fragment() {
	vec3 px = dFdx(model_pos);
	vec3 py = dFdy(model_pos);
	vec3 bent = normalize(NORMAL);
	float near = (1.0-smoothstep(9.0,18.0,-VERTEX.z))*story_relief;
	vec4 made = vec4(.5);
	if (near>.01 && surface!=3 && surface!=5) {
		made = relief(MADE[surface],normalize(cross(px,py)+vec3(1e-9)),SIZE[surface],near*(surface==1 ? .5 : .8),model_pos,px,py,dFdx(VERTEX),dFdy(VERTEX),bent);
		NORMAL = bent;
	}
	vec3 n = normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	float v = clamp(dot(NORMAL,VIEW),0.,1.);
	float rim = pow(1.-v,3.1);
	float wrap = smoothstep(-.56,.72,dot(n,normalize(vec3(-.46,.84,.32))));
	float sky = smoothstep(-.88,.97,n.y);
	float band = smoothstep(.76,.93,dot(n,normalize(vec3(.77,.49,-.34))));
	vec3 key = mix(vec3(.51,.51,.74),vec3(.99,.88,.73),.34*sky+.66*wrap);
	vec3 ink = dye.rgb;
	vec3 color = ink*key;
	float diffuse = .17;
	if(surface == 1) { // Porcelain
		float cheek = smoothstep(.68,1.52,height);
		vec3 porcelain = mix(vec3(.62,.63,.835),vec3(1.04,1.025,1.015),.4*sky+.6*wrap);
		color = ink*porcelain*mix(.83,1.,cheek) + vec3(.038,.019,.028)*(1.-sky);
		color += (.026*band+.05*rim)*vec3(.93,.82,.72);
		color += accent.rgb*(.5*rim+.152)*magic;
		diffuse = .068;
	} else if(surface == 2) { // Hammered brass
		float glint = pow(max(0.,dot(reflect(-VIEW,NORMAL),normalize(vec3(-.3,.84,.46)))),17.);
		float line = smoothstep(.45,.64,sin(n.y*7.+1.3*n.z));
		color = ink*mix(vec3(.75,.58,.37),vec3(1.07,1.01,.79),sky*.67+line*.33);
		color += vec3(1.,.78,.38)*(glint*.49+rim*.24+magic*.41);
	} else if(surface == 3) { // Recessed night glass
		float well = smoothstep(.354,.481,model_pos.z);
		color = mix(ink*.54,ink+vec3(.001,.003,.012),well);
		color += (.034+.04*magic)*accent.rgb*(1.-well);
		color += vec3(.009,.012,.042)*smoothstep(.04,.29,model_pos.y-1.2);
		diffuse = .0;
	} else if(surface == 4) {
		float fold = smoothstep(-.9,.94,n.y+.09*sin(29.*height));
		color = ink*mix(vec3(.59,.51,.69),vec3(1.,.98,.87),.47*wrap+.53*fold);
		color += rim*(ink+vec3(.08))*.3+ink*magic*.31;
	} else if(surface == 5) {
		color = ink*vec3(.98,.91,.72);
		diffuse = .0;
	} else {
		float velvet = smoothstep(-.67,.67,dot(n,normalize(vec3(.63,.19,-.78))));
		color = ink*(key*.99+vec3(.049,.063,.162)*velvet);
		color += vec3(.038,.059,.085)*rim+.052*band*ink;
		color *= mix(.85,1.,smoothstep(.0,.38,height));
	}
	color *= 1.0+(made.b-.5)*(surface==1 ? .6 : 1.5)*near;
	// Glaze and brass catch the window; everything sheltered falls into shade.
	float shine = pow(max(0.,dot(reflect(-VIEW,NORMAL),normalize(vec3(-.42,.76,.5)))),surface==1 ? 34. : 60.);
	if(surface==1 || surface==2) color += shine*made.a*(surface==1 ? .20 : .55)*vec3(1.,.95,.84);
	color *= mix(vec3(.40,.36,.58),vec3(1.),smoothstep(.1,.95,shelter));
	ALBEDO = diffuse*ink;
	EMISSION = color;
}

void light(){
	DIFFUSE_LIGHT += ALBEDO*smoothstep(-.4,.83,dot(NORMAL,LIGHT))*ATTENUATION;
}
