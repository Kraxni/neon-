"""What is left of somebody when their time runs out.

Every husk and every keeper of an hour also comes in pieces: the dial goes
first, in splinters from the hole outwards, then the cloth falls with nobody in
it, then whatever the hands were holding. The light that was in them shows in
every break for a moment. game/wreck.gd throws the pieces and the engine's own
physics lets them fall. Written by husks.py and bosses.py after each figure:
art/story/broken/<figure>.glb, one empty for each joint, its pieces under it.
"""
import bpy, bmesh, math, os, random
from math import tau, cos, sin
from mathutils import Vector
from forge import V, TO, rgb, KINDS, export

def isles(bm):
    """Lists of faces that hang together."""
    left=set(bm.faces); out=[]
    while left:
        todo=[left.pop()]; one=[]
        while todo:
            f=todo.pop(); one.append(f)
            for v in f.verts:
                for o in v.link_faces:
                    if o in left: left.discard(o); todo.append(o)
        out.append(one)
    return out
def part_of(bm,faces):
    """A copy of bm with only these faces in it."""
    keep={f.index for f in faces}; new=bm.copy(); new.faces.ensure_lookup_table(); bmesh.ops.delete(new,geom=[f for f in new.faces if f.index not in keep],context='FACES'); return new
def splinter(bm,seeds,k,light):
    """The part of bm that is nearer to seed k than to any other, its breaks closed and alight."""
    new=bm.copy(); lit=[]; col=new.verts.layers.float_color['Color']; uv=new.loops.layers.uv.active; mark=new.faces.layers.int.new('break')
    for j,s in enumerate(seeds):
        if j==k or not new.faces: continue
        way=(s-seeds[k]).normalized(); geo=new.verts[:]+new.edges[:]+new.faces[:]
        cut=bmesh.ops.bisect_plane(new,geom=geo,plane_co=(s+seeds[k])/2,plane_no=way,clear_outer=True)['geom_cut']
        rim=[e for e in cut if isinstance(e,bmesh.types.BMEdge) and e.is_boundary]
        if rim:
            for f in bmesh.ops.holes_fill(new,edges=rim,sides=0)['faces']: f[mark]=1; f.normal_update(); f.normal.dot(way)<0 and f.normal_flip()
    lit=[f for f in new.faces if f[mark]]
    if lit:
        bmesh.ops.triangulate(new,faces=lit); lit=[f for f in new.faces if f[mark]]
        lit=[f for f in bmesh.ops.split(new,geom=lit)['geom'] if isinstance(f,bmesh.types.BMFace)]; c=[.50*a+.06 for a in rgb(light)]
        for f in lit:
            for l in f.loops: l.vert[col]=(*c,.50); l[uv].uv=((KINDS.index('stone')+.5)/8,.5)
    return new
def shard(bm,seeds,k,light,thick=.026):
    """The same for something hollow: a curved flake as thick as a jar is, dark inside, its edge alight."""
    new=bm.copy(); col=new.verts.layers.float_color['Color']; uv=new.loops.layers.uv.active; c=[.62*a+.06 for a in rgb(light)]
    for j,s in enumerate(seeds):
        if j==k or not new.faces: continue
        bmesh.ops.bisect_plane(new,geom=new.verts[:]+new.edges[:]+new.faces[:],plane_co=(s+seeds[k])/2,plane_no=(s-seeds[k]).normalized(),clear_outer=True)
    if not new.faces: return new
    new.normal_update(); skin=list(new.faces); rim=[e for e in new.edges if e.is_boundary]; under={}
    for v in {v for f in skin for v in f.verts}: q=new.verts.new(v.co-v.normal*thick); q[col]=[a*.42 for a in v[col][:3]]+[1]; under[v]=q
    for f in skin:
        g=new.faces.new([under[v] for v in reversed(f.verts)]); g.smooth=True; u=f.loops[0][uv].uv.copy()
        for l in g.loops: l[uv].uv=u
    for e in rim:
        l=e.link_loops[0]; a,b_=l.vert,l.link_loop_next.vert; q=[new.verts.new(p) for p in(b_.co,a.co,under[a].co,under[b_].co)]
        for v in q: v[col]=(*c,.50)
        f=new.faces.new(q); f.smooth=False
        for l in f.loops: l[uv].uv=((KINDS.index('metal')+.5)/8,.5)
    new.normal_update(); return new
def shatter(m,path,small=False,big=False,into=0,hollow=False,light=None,room=0):
    random.seed(11); jobs=[]; light=light or m.dials[0]['ac'] if getattr(m,'dials',None) else light or ('ffcf7a' if into else 'ffe2a0')
    for pv,(o,w) in m.pivots.items():
        bm=bmesh.new()
        for q in [c for c in o.children if c.type=='MESH']: bm.from_mesh(q.data)
        if not bm.faces: bm.free(); continue
        bm.faces.ensure_lookup_table(); bm.faces.index_update()
        for d in [d for d in getattr(m,'dials',[]) if d['pv']==pv]:
            # The dial, with everything that is written on it.
            back=d['M'].inverted(); c=d['c']-w; face=[]
            for one in isles(bm):
                ok=True
                for f in one:
                    for v in f.verts:
                        q=back@(TO.inverted()@v.co-c)
                        if (q.x/d['w'])**2+(q.y/d['h'])**2>1.35 or not -.13<q.z<d['dome']+.07: ok=False; break
                    if not ok: break
                if ok: face+=one
            if not face: continue
            n=3 if small else (7 if big else 5); turn_=random.uniform(0,tau); seeds=[TO@(c+d['M']@Vector((d['w']*.55*cos(turn_+tau*(i+random.uniform(-.22,.22))/n),d['h']*.55*sin(turn_+tau*(i+random.uniform(-.22,.22))/n),0))) for i in range(n)]
            jobs.append((pv,part_of(bm,face),seeds)); bmesh.ops.delete(bm,geom=face,context='FACES'); bm.faces.ensure_lookup_table(); bm.faces.index_update()
        if not bm.faces: bm.free(); continue
        P=[v.co for v in bm.verts if v.link_faces]; lo=Vector([min(p[i] for p in P) for i in range(3)]); hi=Vector([max(p[i] for p in P) for i in range(3)]); mid=(lo+hi)/2; size=hi-lo; kin=pv.split('_')[0]
        if into:
            seeds=[]
            while len(seeds)<into:
                q=mid+Vector([size[i]*random.uniform(-.46,.46) for i in range(3)])
                if all((q-o_).length>size.length*.17*(.97**len(seeds)) for o_ in seeds) or random.random()<.01: seeds.append(q)
        elif kin in('body','hem','canopy','head','tail'):
            # Upright breaks: a robe opens in panels, never in rounds.
            n={'body':3,'hem':4,'canopy':5,'head':2,'tail':1}[kin]+(1 if big else 0); n=1 if small else n; a=random.uniform(0,tau); r=max(size.x,size.y)*.35
            if size.length<.55: n=1
            seeds=[mid+Vector((r*cos(a+tau*(i+random.uniform(-.15,.15))/n),r*sin(a+tau*(i+random.uniform(-.15,.15))/n),size.z*random.uniform(-.12,.12))) for i in range(n)] if n>1 else [mid]
        else:
            n=2 if max(size)>(1.5 if big else .95) and not small else 1; way=Vector((0,0,0)); k=max(range(3),key=lambda i:size[i]); way[k]=size[k]*.27; seeds=[mid-way,mid+way] if n>1 else [mid]
        jobs.append((pv,bm,seeds))
        if hollow:
            # The wall of the jar is one thing; what is tied round it breaks as solids do.
            uv=bm.loops.layers.uv.active; bm.faces.ensure_lookup_table(); bm.faces.index_update(); gloss=(KINDS.index('gloss')+.5)/8; wall=[]; lamp=[]; col=bm.verts.layers.float_color['Color']
            for one in isles(bm):
                P=[v.co for f in one for v in f.verts]; large=max(max(p[i] for p in P)-min(p[i] for p in P) for i in range(3))
                if abs(one[0].loops[0][uv].uv.x-gloss)<.02 and large>.4: wall+=one
                elif sum(v[col][3] for v in one[0].verts)/len(one[0].verts)<.35 and large<.6 and abs(one[0].loops[0][uv].uv.x-gloss)>.02 and abs(one[0].loops[0][uv].uv.x-(KINDS.index('metal')+.5)/8)>.02: lamp+=one
            shell=part_of(bm,wall); bmesh.ops.delete(bm,geom=list(set(wall+lamp)),context='FACES'); jobs[-1]=(pv,bm,seeds,shell)
    top=bpy.data.objects.new('broken',None); bpy.context.scene.collection.objects.link(top); homes={}; made=[]
    for pv,bm,seeds,*wall in jobs:
        for k in range(len(seeds)):
            new=splinter(bm,seeds,k,light)
            if wall:
                flake=shard(wall[0],seeds,k,light); me=bpy.data.meshes.new('flake'); flake.to_mesh(me); flake.free(); new.from_mesh(me)
            if len(new.faces)<4: new.free(); continue
            P=[v.co for v in new.verts if v.link_faces]; mid=sum((Vector([f(p[i] for p in P) for i in range(3)]) for f in(min,max)),Vector())/2
            bmesh.ops.delete(new,geom=[v for v in new.verts if not v.link_faces],context='VERTS'); bmesh.ops.translate(new,verts=new.verts,vec=-mid); bmesh.ops.triangulate(new,faces=new.faces)
            me=bpy.data.meshes.new('piece'); new.to_mesh(me); new.free(); me.color_attributes.active_color=me.color_attributes['Color']; made.append((pv,k,me,mid))
        bm.free()
    total=sum(len(me.polygons) for _,_,me,_ in made); room=room or 1800 if into else (2600 if small else (13000 if big else 6500)); share=min(1,room/total); count={}
    for pv,k,me,mid in made:
        if pv not in homes: homes[pv]=bpy.data.objects.new(pv+'_',None); bpy.context.scene.collection.objects.link(homes[pv]); homes[pv].parent=top
        o=bpy.data.objects.new('%s__%d'%(pv,count.get(pv,0)),me); count[pv]=count.get(pv,0)+1; bpy.context.scene.collection.objects.link(o); o.parent=homes[pv]; o.location=mid
        if len(me.polygons)*share>60:
            q=o.modifiers.new('d','DECIMATE'); q.ratio=max(share,60/len(me.polygons)); dg=bpy.context.evaluated_depsgraph_get(); dg.update(); ev=bpy.data.meshes.new_from_object(o.evaluated_get(dg)); o.modifiers.clear(); o.data=ev
        for p in o.data.polygons: p.use_smooth=True
        o.data.set_sharp_from_angle(angle=.85); a=o.data.color_attributes; a.active_color=a['Color']; a.render_color_index=a.active_color_index
    os.makedirs(os.path.dirname(path),exist_ok=True); export(path,[top]); print('   broken',len(made),'pieces',sum(len(o.data.polygons) for h in homes.values() for o in h.children),'triangles')
