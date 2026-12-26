"""Sculpting helpers for the story.

Everything is described in game space: X right, Y up, Z towards the viewer.
Soft forms are ellipsoids and tapered limbs fused by a voxel remesh, so a
character reads as one modelled piece. Occlusion is ray cast across the whole
figure and stored in the vertex colours together with the paint. The alpha
channel stores how strongly a surface glows. Colours are kept as sRGB numbers;
art/clay.gdshader converts them.
"""
import bpy, bmesh, math, random
import numpy as np
from math import sin, cos, pi, tau
from mathutils import Vector, Matrix, Euler, noise
from mathutils.bvhtree import BVHTree

def V(p): return Vector((p[0], -p[2], p[1]))
TO = Matrix(((1,0,0,0),(0,0,-1,0),(0,1,0,0),(0,0,0,1)))

def rgb(h):
    if not isinstance(h, str): return tuple(h[:3])
    return tuple(int(h[i:i+2],16)/255 for i in (0,2,4))

def mix(a,b,t):
    a,b=rgb(a),rgb(b)
    return tuple(x+(y-x)*t for x,y in zip(a,b))

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)

def turn(rot): return Euler(rot,'YXZ').to_matrix().to_4x4()

KINDS=['matte','metal','cloth','skin','gloss','paper','stone','leaf']
GOLD={'ffc85e','ffd27a','f1c069','ffd766','ffcf6b','e58a45'}
def gilt(lo='b5722c',hi='ffe08a'):
    fn=lambda p,n: mix(lo,hi,.5+.5*n.y); fn.metal=True; return fn
def metallic(paint): return paint in GOLD if isinstance(paint,str) else getattr(paint,'metal',False)

from mathutils.geometry import tessellate_polygon
def eased(pts,most=5):
    """The same way with its corners taken off: more points where it bends most."""
    P=[Vector(p) if len(p)==4 else Vector((*p[:3],p[3])) for p in pts]; n=len(P)
    if n<3: return pts
    way=[(P[i+1]-P[i]).to_3d() for i in range(n-1)]; loop=(P[0]-P[-1]).to_3d().length<1e-5
    bend=[0]*n
    for i in range(1,n-1):
        if way[i-1].length>1e-6 and way[i].length>1e-6: bend[i]=way[i-1].angle(way[i])
    if loop and way[-1].length>1e-6 and way[0].length>1e-6: bend[0]=bend[-1]=way[-1].angle(way[0])
    out=[]
    for i in range(n-1):
        a=P[i-1] if i else (P[-2] if loop else P[0]*2-P[1]); b,c=P[i],P[i+1]; d=P[i+2] if i+2<n else (P[1] if loop else P[-1]*2-P[-2])
        k=max(1,min(most,math.ceil(max(bend[i],bend[i+1])/.24)))
        # Slopes are kept short of the step itself, or a long piece would overshoot a short one.
        u,v=(c-a)*.5,(d-b)*.5; l=(c-b).length; u*=min(1,1.1*l/max(1e-6,u.length)); v*=min(1,1.1*l/max(1e-6,v.length))
        for j in range(k):
            t=j/k; h=t*t*(3-2*t); q=b*(1-h)+c*h+u*(t*(1-t)**2)-v*(t*t*(1-t)); q[3]=max(min(b[3],c[3]),q[3]); out.append(tuple(q))
    out.append(tuple(P[-1])); return out
class Sketch:
    """Collects raw triangles in game space before they are finished."""
    soft=False # turned shapes are rounded along their height too
    def __init__(self): self.bm=bmesh.new()
    def _put(self,make,m):
        verts=make(self.bm)
        bmesh.ops.transform(self.bm,matrix=m,verts=verts)
        return self
    def ball(self,p,size,rot=(0,0,0),seg=0):
        # size is the full extent on each axis; small things need fewer sides
        s=(size,)*3 if isinstance(size,(int,float)) else size
        seg=seg or max(12,min(40,round(12+max(s)*44)))
        m=TO@Matrix.Translation(p)@turn(rot)@Matrix.Diagonal((s[0]/2,s[1]/2,s[2]/2,1))
        return self._put(lambda b: bmesh.ops.create_uvsphere(b,u_segments=seg,v_segments=max(8,seg*2//3),radius=1)['verts'],m@Matrix.Rotation(pi/2,4,'X'))
    def sheet(self,rows):
        # Rows of points joined into a skin; a row of one closes to a tip.
        grid=[[self.bm.verts.new(V(p)) for p in row] for row in rows]
        for a,b in zip(grid,grid[1:]):
            for j in range(max(len(a),len(b))-1):
                q=[a[min(j,len(a)-1)],a[min(j+1,len(a)-1)],b[min(j+1,len(b)-1)],b[min(j,len(b)-1)]]
                q=[v for i,v in enumerate(q) if v not in q[:i]]
                if len(q)>2: self.bm.faces.new(q)
        return self
    def thick(self,t):
        # A skin has to know which way it faces before it can be given a depth,
        # or both its sides end up in the same place.
        bmesh.ops.recalc_face_normals(self.bm,faces=self.bm.faces[:]); self.bm.normal_update(); bmesh.ops.solidify(self.bm,geom=self.bm.faces[:],thickness=t); return self
    def cut(self,p,n):
        # Slices off whatever lies beyond the plane through p, on the side n points to.
        bmesh.ops.bisect_plane(self.bm,geom=self.bm.verts[:]+self.bm.edges[:]+self.bm.faces[:],plane_co=V(p),plane_no=V(n),clear_outer=True)
        return self
    def limb(self,pts,seg=16):
        # pts: (x,y,z,radius), swept as a chain of round cones
        for k,(a,b) in enumerate(zip(pts,pts[1:])):
            A,B=Vector(a[:3]),Vector(b[:3]); n=max(2,int((B-A).length/max(.02,min(a[3],b[3])*.55)))
            for i in range(1 if k else 0,n+1): # a joint is one ball, not two in the same place
                t=i/n; self.ball(A.lerp(B,t),2*(a[3]+(b[3]-a[3])*t),seg=seg)
        return self
    def box(self,p,size,rot=(0,0,0)):
        m=TO@Matrix.Translation(p)@turn(rot)@Matrix.Diagonal((*size,1))
        return self._put(lambda b: bmesh.ops.create_cube(b,size=1)['verts'],m)
    def cone(self,p,h,r0,r1,rot=(0,0,0),seg=32):
        # axis is local Y, centred on p
        m=TO@Matrix.Translation(p)@turn(rot)@Matrix.Rotation(-pi/2,4,'X')
        return self._put(lambda b: bmesh.ops.create_cone(b,cap_ends=True,segments=seg,radius1=r0,radius2=r1,depth=h)['verts'],m)
    def lathe(self,rows,p=(0,0,0),rot=(0,0,0),seg=40,squash=1.0,wave=None):
        # rows: (radius,height); a closed profile turned round local Y. Eight
        # sides or fewer are meant to be seen; anything else has to look round.
        if seg>8: seg=max(seg,min(64,round(16+34*max(r for r,_ in rows))))
        if self.soft and seg>8 and len(rows)>3: rows=[(max(0,q[0]),q[1]) for q in eased([(r,y,0,0) for r,y in rows],3)]
        m=TO@Matrix.Translation(p)@turn(rot)
        rings=[]
        for r,y in rows:
            ring=[]
            for j in range(seg):
                a=tau*j/seg; k=wave(a,y) if wave else 1
                ring.append(self.bm.verts.new(m@Vector((r*k*cos(a),y,r*k*sin(a)*squash))))
            rings.append(ring)
        for a,b in zip(rings,rings[1:]):
            for j in range(seg): self.bm.faces.new((a[j],b[j],b[(j+1)%seg],a[(j+1)%seg]))
        for ring,flip in ((rings[0],False),(rings[-1],True)):
            if sum((ring[0].co-v.co).length for v in ring)>1e-5: self.bm.faces.new(ring[::-1] if flip else ring)
        return self
    def torus(self,p,R,r,rot=(0,0,0),seg=0,sides=0,squash=(1,1)):
        seg=max(seg,20,min(96,round(20+R*52))) if R>.12 or not seg else seg; sides=max(sides or round(7+r*110),8 if r>.012 else 5); sides=min(sides,14)
        m=TO@Matrix.Translation(p)@turn(rot); rings=[]
        for i in range(seg):
            a=tau*i/seg; c=Vector((cos(a)*R*squash[0],0,sin(a)*R*squash[1])); d=Vector((cos(a),0,sin(a)))
            rings.append([self.bm.verts.new(m@(c+d*r*cos(tau*k/sides)+Vector((0,r*sin(tau*k/sides),0)))) for k in range(sides)])
        for i in range(seg):
            a,b=rings[i],rings[(i+1)%seg]
            for k in range(sides): self.bm.faces.new((a[k],b[k],b[(k+1)%sides],a[(k+1)%sides]))
        return self
    def plate(self,outline,depth,p=(0,0,0),rot=(0,0,0),bow=0.0,cut=False):
        # An outline in local XY given thickness on Z; bow curves it forward.
        # A deep hollow in the outline has to be cut into triangles first.
        m=TO@Matrix.Translation(p)@turn(rot); sides=[]
        for z in (depth/2,-depth/2): sides.append([self.bm.verts.new(m@Vector((x,y,z+bow*(x*x+y*y)))) for x,y in outline])
        n=len(outline)
        if cut:
            for a,b,c in tessellate_polygon([[Vector((x,y,0)) for x,y in outline]]): self.bm.faces.new((sides[0][a],sides[0][b],sides[0][c])); self.bm.faces.new((sides[1][c],sides[1][b],sides[1][a]))
        else: self.bm.faces.new(sides[0]); self.bm.faces.new(sides[1][::-1])
        for i in range(n): self.bm.faces.new((sides[0][i],sides[1][i],sides[1][(i+1)%n],sides[0][(i+1)%n]))
        return self
    def tube(self,pts,sides=10,cap=True):
        # pts: (x,y,z,radius) one continuous swept tube, eased round every bend
        if sides>4: pts=eased(pts); sides=max(sides,8 if max(p[3] for p in pts)>.03 else 6)
        P=[Vector(p[:3]) for p in pts]; prev=None; basis=Vector((1,0,.01)); rings=[]
        for i,p in enumerate(P):
            ax=(P[min(i+1,len(P)-1)]-P[max(0,i-1)]).normalized()
            if abs(ax.dot(basis))>.98: basis=Vector((0,.01,1))
            basis=(basis-ax*basis.dot(ax)).normalized(); side=ax.cross(basis)
            rings.append([self.bm.verts.new(TO@(p+(basis*cos(tau*k/sides)+side*sin(tau*k/sides))*pts[i][3])) for k in range(sides)])
        for a,b in zip(rings,rings[1:]):
            for k in range(sides): self.bm.faces.new((a[k],a[(k+1)%sides],b[(k+1)%sides],b[k]))
        if cap: self.bm.faces.new(rings[0][::-1]); self.bm.faces.new(rings[-1])
        return self

class Clay:
    """The same strokes as a Sketch, but they flow into one another: a shape for
    Model.form, k wide at every join. ops may cut or press the whole of it."""
    def __init__(self,k=.03,*ops): self.k=k; self.parts=[]; self.ops=list(ops)
    def put(self,f,lo,hi,k=None): self.parts.append((f,np.array(lo,'float32'),np.array(hi,'float32'),k)); return self
    def ball(self,p,size,rot=(0,0,0),seg=0,k=None):
        from sculpt import egg
        s=np.array((size,)*3 if isinstance(size,(int,float)) else size,'float64')/2; R=np.array(turn(rot).to_3x3()); c=np.array(p,'float64'); e=np.abs(R)@s
        return self.put(lambda q:egg([sum(R[i,j]*(q[i]-c[i]) for i in range(3)) for j in range(3)],(0,0,0),s),c-e,c+e,k)
    def limb(self,pts,seg=0,k=None):
        from sculpt import chain
        P=np.array(pts,'float64'); return self.put(lambda q:chain(q,pts,.01),(P[:,:3]-P[:,3:]).min(0),(P[:,:3]+P[:,3:]).max(0),k)
    def tube(self,pts,sides=0,cap=True,k=None,n=0):
        from sculpt import curve,wire
        P=curve(pts,n or max(24,len(pts)*4)); R=np.maximum(.0008,P[:,3]); return self.put(lambda q:wire(q,P[:,:3],R),(P[:,:3]-R[:,None]).min(0),(P[:,:3]+R[:,None]).max(0),k)
    def box(self,p,size,rot=(0,0,0),r=.02,k=None):
        s=np.array(size,'float64')/2-r; R=np.array(turn(rot).to_3x3()); c=np.array(p,'float64'); e=np.abs(R)@(s+r)
        def f(q):
            a=[np.abs(sum(R[i,j]*(q[i]-c[i]) for i in range(3)))-s[j] for j in range(3)]; return np.sqrt(sum(np.maximum(x,0)**2 for x in a))+np.minimum(0,np.maximum(np.maximum(a[0],a[1]),a[2]))-r
        return self.put(f,c-e,c+e,k)
    def op(self,f): self.ops.append(f); return self
    def reach(self,pad=.03): return np.min([a for _,a,_,_ in self.parts],0)-pad,np.max([b for _,_,b,_ in self.parts],0)+pad
    def __call__(self,p):
        from sculpt import smin
        shape=np.shape(p[0]); p=tuple(np.asarray(q,'float32').ravel() for q in p); out=None
        for f,lo,hi,k in self.parts:
            # Far from a stroke only the way to its box is measured.
            k=self.k if k is None else k; away=np.sqrt(sum(np.maximum(0,np.maximum(lo[i]-p[i],p[i]-hi[i]))**2 for i in range(3))); near=away<max(.02,k*1.2); d=away+1e-4
            if near.any(): d[near]=f(tuple(q[near] for q in p))
            out=d.astype('float32') if out is None else smin(out,d,k)
        for f in self.ops: out=f(p,out)
        return out.reshape(shape)

# How much more of a shape is kept than its description asks for.
FINE=1.7
def slopes(full,thin):
    """Which way the full mesh faces at every point of the thinned one."""
    from mathutils.kdtree import KDTree
    tree=KDTree(len(full.vertices)); [tree.insert(v.co,v.index) for v in full.vertices]; tree.balance(); ns=[v.normal.copy() for v in full.vertices]; out=[]
    for v in thin.vertices:
        s=Vector((0,0,0))
        for co,i,d in tree.find_n(v.co,5):
            # The far side of something thin is near too, but it faces away.
            if ns[i].dot(v.normal)>.2: s+=ns[i]/(d+1e-4)**2
        out.append((s if s.length>1e-9 else v.normal).normalized())
    return out
def tidy(bm):
    """No side without a length, and every closed shape facing outwards."""
    bmesh.ops.dissolve_degenerate(bm,dist=2e-6,edges=bm.edges[:]); bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
    left=set(bm.faces)
    while left:
        # A shape with a turned-in collar can come back inside out, one by one.
        todo=[left.pop()]; isle=[]
        while todo:
            q=todo.pop(); isle.append(q)
            for e in q.edges:
                for o in e.link_faces:
                    if o in left: left.discard(o); todo.append(o)
        if any(not e.is_manifold for q in isle for e in q.edges): continue
        o=isle[0].verts[0].co.copy(); vol=0
        for q in isle:
            v=[l.vert.co-o for l in q.loops]
            for i in range(1,len(v)-1): vol+=v[0].dot(v[i].cross(v[i+1]))
        if vol<0: bmesh.ops.reverse_faces(bm,faces=isle)
class Model:
    """A named tree of pivots, each holding finished and painted meshes."""
    def __init__(self,name):
        self.name=name; self.pivots={}; self.parts=[]
        self.root=self.pivot('root',None,(0,0,0))
    def pivot(self,name,parent,p):
        o=bpy.data.objects.new(self.name if name=='root' else name,None)
        bpy.context.scene.collection.objects.link(o)
        world=Vector(p)
        self.pivots[name]=(o,world)
        if parent is not None:
            po,pw=self.pivots[parent]; o.parent=po; o.location=V(world-pw)
        return o
    def add(self,pivot,sketch,paint,fuse=0,smooth=0,bevel=0,sub=0,tris=0,glow=0,flat=False,name=None,ao=1.0,shade=None,kind=None,face=None,mold=None,step=0,even=12,turned=False):
        if kind is None: kind='metal' if metallic(paint) else getattr(self,'kind','matte')
        if isinstance(sketch,Clay): return self.form(pivot,sketch,None,step or .010,tris or 3000,paint,glow,kind,ao,name,shade,even,mold)
        me=bpy.data.meshes.new(name or 'piece')
        # turned: an open piece whose maker has already said which way it looks.
        if not turned: tidy(sketch.bm)
        sketch.bm.to_mesh(me); sketch.bm.free()
        o=bpy.data.objects.new(name or 'piece',me); bpy.context.scene.collection.objects.link(o)
        def mod(t,**k):
            m=o.modifiers.new(t,t)
            for a,b in k.items(): setattr(m,a,b)
        if bevel: mod('BEVEL',width=bevel*(2.0 if kind=='stone' else 1.4),segments=3,limit_method='ANGLE',angle_limit=.6); 
        if fuse: mod('REMESH',mode='VOXEL',voxel_size=fuse,use_smooth_shade=True)
        if smooth: mod('SMOOTH',iterations=smooth,factor=.5)
        if sub: mod('SUBSURF',levels=sub,render_levels=sub)
        dg=bpy.context.evaluated_depsgraph_get(); dg.update()
        ev=bpy.data.meshes.new_from_object(o.evaluated_get(dg))
        if mold:
            # Thumb marks: the finished clay is pushed about before it is thinned.
            for v in ev.vertices: v.co=V(mold(Vector((v.co.x,v.co.z,-v.co.y))))
        lean_=None
        if tris:
            n=sum(len(p.vertices)-2 for p in ev.polygons); tris=int(tris*FINE)
            if n>tris:
                # The light copy keeps the slopes of the full one, so no facet shows.
                full=ev; o.modifiers.clear(); o.data=ev; mod('DECIMATE',ratio=tris/n); dg.update()
                ev=bpy.data.meshes.new_from_object(o.evaluated_get(dg)); lean_=slopes(full,ev)
        o.modifiers.clear(); o.data=ev
        pv,w=self.pivots[pivot]
        ev.transform(Matrix.Translation(-V(w)))
        o.parent=pv
        for p in ev.polygons: p.use_smooth=not flat
        if lean_ and not flat and not face: ev.normals_split_custom_set_from_vertices(lean_)
        if face:
            # Thin leaves are lit like the ground or crown they grow on.
            out=[]
            for v in ev.vertices:
                q=v.co+V(w); out.append(V(face(Vector((q.x,q.z,-q.y)))).normalized())
            ev.normals_split_custom_set_from_vertices(out)
        if bevel and not flat:
            # Broad faces decide how a corner is lit: they stay calm, only the edge is round.
            ev.set_sharp_from_angle(angle=.9); sums=[Vector((0,0,0)) for _ in ev.vertices]
            for p in ev.polygons:
                for i in p.vertices: sums[i]+=p.normal*p.area
            ev.normals_split_custom_set_from_vertices([v.normalized() if v.length>1e-12 else Vector((0,0,1)) for v in sums])
        self.parts.append(dict(o=o,w=w,paint=paint,glow=glow,ao=ao,shade=shade,pivot=pivot,name=name))
        uv=ev.uv_layers.get('UVMap') or ev.uv_layers.new(name='UVMap'); k=(KINDS.index(kind)+.5)/8
        for l in list(ev.uv_layers):
            if l.name!='UVMap': ev.uv_layers.remove(l)
        uv.data.foreach_set('uv',[k,.5]*len(ev.loops))
        return o
    def form(self,pivot,shape,box,step,tris,paint,glow=0,kind='matte',ao=1.0,name=None,shade=None,even=10,mold=None,drawn=False):
        # One unbroken skin from a shape in sculpt.py. The full mesh is ironed
        # first, and the light copy borrows its slopes, so no facet or dent shows.
        from sculpt import carve,settle,solid,data,apply,TO as flip,cKDTree
        tris=int(tris*FINE); lo,hi=box or shape.reach(step*3); v,t=carve(shape,lo,hi,step); v=settle(shape,v,1)
        if mold: v=np.array([mold(Vector(q)) for q in v.tolist()],'float32')
        o=solid(name or 'form',v,t)
        if even: apply(o,'SMOOTH',factor=.5,iterations=even)
        full,_=data(o); k=len(o.data.vertices); n=np.empty(k*3,'float32'); o.data.vertices.foreach_get('normal',n); n=n.reshape(-1,3)
        if len(t)>tris: apply(o,'DECIMATE',ratio=tris/len(t))
        v,_=data(o); me=o.data; pv,w=self.pivots[pivot]; k=V(w)
        far,near=cKDTree(full).query(v,k=6); far=1/(far+1e-4)**2; m=(n[near]*far[...,None]).sum(1); m/=np.linalg.norm(m,axis=1)[:,None]
        me.vertices.foreach_set('co',(flip(v)-np.array(k,'float32')).astype('float32').ravel()); me.update(); me.normals_split_custom_set_from_vertices(m.tolist())
        o.parent=pv; self.parts.append(dict(o=o,w=w,paint=paint,glow=glow,ao=ao,shade=shade,pivot=pivot,name=name))
        me.uv_layers.new(name='UVMap').data.foreach_set('uv',[(KINDS.index(kind)+.5)/8,0.0 if drawn else .5]*len(me.loops)); return o
    def bake(self,rays=40,reach=.7,ground=False,skip=()):
        # Occlusion is shared by every part except those that move or swap.
        verts,polys=[],[]
        for q in self.parts:
            if (not callable(q['glow']) and q['glow']>=.9) or q['name'] in skip: continue
            k=len(verts); off=V(q['w'])
            verts+=[v.co+off for v in q['o'].data.vertices]; polys+=[[i+k for i in p.vertices] for p in q['o'].data.polygons]
        if ground:
            k=len(verts); verts+=[Vector((x,y,0)) for x,y in ((-30,-30),(30,-30),(30,30),(-30,30))]; polys.append([k,k+1,k+2,k+3])
        tree=BVHTree.FromPolygons(verts,polys)
        random.seed(5); dirs=[]
        for i in range(rays):
            z=(i+.5)/rays; a=i*2.399963; r=math.sqrt(1-z*z); dirs.append(Vector((r*cos(a),r*sin(a),z)))
        for q in self.parts:
            me=q['o'].data; off=V(q['w']); paint=q['paint']
            attr=me.color_attributes.new('Color','FLOAT_COLOR','POINT')
            data=np.ones(len(me.vertices)*4,dtype=np.float32); shade=np.ones(len(me.vertices)); dark=(callable(q['glow']) or q['glow']<.9) and q['ao']>0
            if dark:
                for i,v in enumerate(me.vertices):
                    p=v.co+off; n=v.normal; rot=n.to_track_quat('Z','X'); hit=0
                    for d in dirs:
                        h=tree.ray_cast(p+n*.012,rot@d,reach)
                        if h[0]: hit+=1-h[3]/reach
                    shade[i]=1-min(1,hit/rays*1.35)*q['ao']
                shade=even_out(me,shade)
            for i,v in enumerate(me.vertices):
                p=v.co+off; n=v.normal
                g=Vector((p.x,p.z,-p.y)); gn=Vector((n.x,n.z,-n.y))
                c=rgb(paint(g,gn) if callable(paint) else paint)
                if dark:
                    a=shade[i]
                    # Shadowed paint leans violet rather than grey.
                    c=(c[0]*(.38+.62*a),c[1]*(.36+.64*a),c[2]*(.44+.56*a))
                gl=q['glow'](g,gn) if callable(q['glow']) else q['glow']
                data[i*4:i*4+4]=(*c,1-gl)
            attr.data.foreach_set('color',data)
            me.color_attributes.active_color=attr
    def join(self,keep=()):
        # One mesh per pivot; replaceable pieces keep their own.
        groups={}
        for q in self.parts: groups.setdefault((q['pivot'],q['name'] if q['name'] in keep else None),[]).append(q['o'])
        for (pv,nm),obs in groups.items():
            if len(obs)>1:
                with bpy.context.temp_override(active_object=obs[0],selected_editable_objects=obs,selected_objects=obs): bpy.ops.object.join()
            obs[0].name=nm or pv+'_mesh'; obs[0].data.name=self.name+'_'+obs[0].name

def even_out(me,a,times=3):
    """A few rays a point leave blotches; neighbours along the skin settle them."""
    e=np.empty(len(me.edges)*2,dtype=np.int64); me.edges.foreach_get('vertices',e); e=e.reshape(-1,2); n=len(me.vertices)
    many=np.bincount(e.ravel(),minlength=n)
    for _ in range(times):
        s=np.bincount(e[:,0],a[e[:,1]],n)+np.bincount(e[:,1],a[e[:,0]],n); a=np.where(many>0,.4*a+.6*s/np.maximum(many,1),a)
    return a
def fade(lo,hi,y0,y1): # vertical paint
    return lambda p,n: mix(lo,hi,max(0,min(1,(p.y-y0)/(y1-y0))))

def export(path,roots):
    for o in bpy.data.objects: o.select_set(False)
    def grab(o):
        o.select_set(True)
        for c in o.children: grab(c)
    for r in roots: grab(r)
    bpy.ops.export_scene.gltf(filepath=path,export_format='GLB',use_selection=True,export_yup=True,export_materials='NONE',
        export_vertex_color='ACTIVE',export_all_vertex_colors=False,export_texcoords=True,export_animations=False)

def clay(rough=.62,sss=.12):
    m=bpy.data.materials.get('clay')
    if m: return m
    m=bpy.data.materials.new('clay'); m.use_nodes=True; t=m.node_tree; b=t.nodes['Principled BSDF']
    a=t.nodes.new('ShaderNodeAttribute'); a.attribute_name='Color'
    g=t.nodes.new('ShaderNodeGamma'); g.inputs[1].default_value=2.2
    t.links.new(a.outputs['Color'],g.inputs[0]); t.links.new(g.outputs[0],b.inputs['Base Color'])
    inv=t.nodes.new('ShaderNodeMath'); inv.operation='SUBTRACT'; inv.inputs[0].default_value=1; t.links.new(a.outputs['Alpha'],inv.inputs[1])
    mul=t.nodes.new('ShaderNodeMath'); mul.operation='MULTIPLY'; mul.inputs[1].default_value=1.6; t.links.new(inv.outputs[0],mul.inputs[0])
    t.links.new(g.outputs[0],b.inputs['Emission Color']); t.links.new(mul.outputs[0],b.inputs['Emission Strength'])
    uv=t.nodes.new('ShaderNodeUVMap'); sx=t.nodes.new('ShaderNodeSeparateXYZ'); t.links.new(uv.outputs[0],sx.inputs[0])
    def table(vals,sock):
        rp=t.nodes.new('ShaderNodeValToRGB'); rp.color_ramp.interpolation='CONSTANT'; e=rp.color_ramp.elements
        while len(e)<len(vals): e.new(1)
        for i,v in enumerate(vals): e[i].position=i/8; e[i].color=(v,v,v,1)
        t.links.new(sx.outputs[0],rp.inputs[0]); t.links.new(rp.outputs[0],b.inputs[sock])
    table([.55,.28,.85,.45,.12,.8,.9,.6],'Roughness'); table([0,.85,0,0,0,0,0,0],'Metallic'); table([0,0,.6,.08,0,0,0,0],'Sheen Weight')
    b.inputs['Coat Weight'].default_value=.12
    b.inputs['Subsurface Weight'].default_value=sss; b.inputs['Subsurface Scale'].default_value=.08
    return m

def lamp(kind,p,energy,color,size=1,at=(0,1,0)):
    l=bpy.data.lights.new(kind,kind); l.energy=energy; l.color=rgb(color)
    if kind=='AREA': l.size=size
    elif kind=='SUN': l.angle=size
    else: l.shadow_soft_size=size
    o=bpy.data.objects.new(kind,l); bpy.context.scene.collection.objects.link(o)
    o.location=V(p); o.rotation_euler=(V(at)-V(p)).to_track_quat('-Z','Y').to_euler(); return o

def shoot(path,eye,at,lens=50,size=(960,540),samples=24,sky=('2a2350','ff9c7a'),fstop=0,transparent=False,view='AgX'):
    s=bpy.context.scene; s.render.engine='CYCLES'; s.cycles.device='CPU'; s.cycles.samples=samples; s.cycles.use_denoising=True
    s.render.resolution_x,s.render.resolution_y=size; s.render.filepath=path; s.render.film_transparent=transparent
    s.view_settings.view_transform=view; s.view_settings.look='AgX - Medium High Contrast' if view=='AgX' else 'None'
    c=bpy.data.cameras.new('c'); c.lens=lens; o=bpy.data.objects.new('c',c); s.collection.objects.link(o)
    o.location=V(eye); o.rotation_euler=(V(at)-V(eye)).to_track_quat('-Z','Y').to_euler(); s.camera=o
    if fstop: c.dof.use_dof=True; c.dof.focus_distance=(V(at)-V(eye)).length; c.dof.aperture_fstop=fstop
    if sky and not s.world:
        w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; t=w.node_tree; bg=t.nodes['Background']
        co=t.nodes.new('ShaderNodeTexCoord'); se=t.nodes.new('ShaderNodeSeparateXYZ'); ra=t.nodes.new('ShaderNodeValToRGB')
        t.links.new(co.outputs['Generated'],se.inputs[0]); t.links.new(se.outputs['Z'],ra.inputs[0]); t.links.new(ra.outputs[0],bg.inputs[0])
        lin=lambda h:(*[x**2.2 for x in rgb(h)],1)
        ra.color_ramp.elements[0].position=.0; ra.color_ramp.elements[0].color=lin(sky[1]); ra.color_ramp.elements[1].position=.55; ra.color_ramp.elements[1].color=lin(sky[0])
    for ob in s.objects:
        if ob.type=='MESH' and not ob.data.materials: ob.data.materials.append(clay())
    bpy.ops.render.render(write_still=True)
