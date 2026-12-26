// The eight materials painted by tools/surfaces.py: matte, metal, cloth, skin,
// gloss, paper, stone, leaf. Laid on from three sides, so nothing needs a UV.
uniform sampler2DArray surfaces : filter_linear_mipmap_anisotropic, repeat_enable;
// Zero with Light quality, which then never reads the sheets at all.
global uniform float story_relief;
const float TILES[8] = { 1.1,1.4,2.2,1.5,1.0,1.4,.9,1.7 };
const float TILT[8] = { .5,.6,.45,.22,.5,.5,.5,.55 };

// at: the point where the sculptor put it, px and py its derivatives; vx and vy
// those of the point on screen. Tilts n and returns slope, tone and polish.
vec4 relief(int kind,vec3 way,float tile,float depth,vec3 at,vec3 px,vec3 py,vec3 vx,vec3 vy,inout vec3 n) {
	way = pow(abs(way),vec3(4.0));
	way /= way.x+way.y+way.z;
	float sheet = float(kind);
	vec3 p = at*tile;
	vec3 ax = px*tile;
	vec3 ay = py*tile;
	vec4 sx = way.x>.04 ? textureGrad(surfaces,vec3(p.zy,sheet),ax.zy,ay.zy) : vec4(.5);
	vec4 sy = way.y>.04 ? textureGrad(surfaces,vec3(p.xz,sheet),ax.xz,ay.xz) : vec4(.5);
	vec4 sz = way.z>.04 ? textureGrad(surfaces,vec3(p.xy,sheet),ax.xy,ay.xy) : vec4(.5);
	vec3 slope = vec3(0.0,sx.yx-.5)*way.x+vec3(sy.x-.5,0.0,sy.y-.5)*way.y+vec3(sz.xy-.5,0.0)*way.z;
	slope *= 4.0*TILT[kind]*depth;
	vec3 r1 = cross(vy,n);
	vec3 r2 = cross(n,vx);
	float det = dot(vx,r1);
	vec3 grad = sign(det)*(dot(slope,px)*r1+dot(slope,py)*r2);
	n = normalize(abs(det)*n-grad+n*1e-12);
	return sx*way.x+sy*way.y+sz*way.z;
}
