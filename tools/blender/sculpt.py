"""Solid shapes for the protagonists of The Missing Tuesday.

A shape is a function: it takes points in game space (X right, Y up, Z towards
the viewer) and tells how far each one is from the surface, negative inside.
Shapes flow into one another, so an ear grows out of a hood instead of being
stuck onto it. carve() turns a shape into a mesh, finish() makes a light copy
of it, unfolds that, and keeps every fold and stitch of the original in one
picture: the bent normal in red and green, the shade in blue, and in alpha
where edges are worn and seams are deep.
"""
import bpy, math, os, time
import numpy as np
from math import pi, tau
from skimage import measure
from scipy.spatial import cKDTree

F='float32'
def V3(p): return np.asarray(p,F)
def sat(x): return np.clip(x,0,1)
def ramp(a,b,x): t=sat((x-a)/(b-a)); return t*t*(3-2*t)
def smin(a,b,k):
    k=np.maximum(k,1e-5); h=sat(.5+.5*(b-a)/k); return b+(a-b)*h-k*h*(1-h)
def smax(a,b,k): return -smin(-a,-b,k)
def crease(t,sharp=3.0): # 0 on a round ridge, 1 in a tight valley; one fold each half turn
    return (1-np.abs(np.sin(t)))**sharp

# --- Shapes ------------------------------------------------------------------
def egg(p,c,r):
    a=[(q-w)/s for q,w,s in zip(p,c,r)]; k0=np.sqrt(a[0]**2+a[1]**2+a[2]**2); k1=np.sqrt(sum((q/s)**2 for q,s in zip(a,r)))+1e-6
    return k0*(k0-1)/k1
def pill(p,c,r,n=2.5): # an egg with fuller cheeks
    a=[np.abs((q-w)/s) for q,w,s in zip(p,c,r)]; k=(a[0]**n+a[1]**n+a[2]**n)**(1/n); return (k-1)*min(r)*(.9 if n>2 else 1)
def cone(p,a,b,ra,rb):
    a,b=V3(a),V3(b); d=b-a; l=float(d@d); q=[p[i]-a[i] for i in range(3)]
    t=sat((q[0]*d[0]+q[1]*d[1]+q[2]*d[2])/l); return np.sqrt(sum((q[i]-d[i]*t)**2 for i in range(3)))-(ra+(rb-ra)*t)
def chain(p,pts,k=.02):
    out=None
    for a,b in zip(pts,pts[1:]):
        d=cone(p,a[:3],b[:3],a[3],b[3]); out=d if out is None else smin(out,d,k)
    return out
def curve(pts,n,closed=False):
    """Catmull-Rom through rows of any width, n steps in all."""
    P=np.asarray(pts,'float64'); m=len(P); out=[]
    for t in np.linspace(0,m if closed else m-1,n,endpoint=not closed):
        i=min(int(t),m-1 if closed else m-2); f=t-i; g=(lambda j:P[j%m]) if closed else (lambda j:P[max(0,min(m-1,j))])
        a,b,c,d=g(i-1),g(i),g(i+1),g(i+2); out.append(.5*(2*b+(c-a)*f+(2*a-5*b+4*c-d)*f*f+(3*b-a-3*c+d)*f**3))
    return np.array(out)
def wire(p,pts,r,closed=False):
    """A thread of even or varying thickness along a line; only looks near it."""
    P=np.asarray(pts,F); R=np.full(len(P),r,F) if np.isscalar(r) else np.asarray(r,F); x=np.stack([np.broadcast_to(q,p[0].shape) for q in p],-1)
    if closed: P=np.vstack([P[-1:],P,P[:2]]); R=np.r_[R[-1:],R,R[:2]] # past its own start, so the join is like any other place
    d,i=cKDTree(P).query(x,workers=4); best=np.full(d.shape,9.,F)
    for j in (i-1,i):
        j=np.clip(j,0,len(P)-2); a=P[j]; e=P[j+1]-a; q=x-a; t=sat((q*e).sum(-1)/np.maximum(1e-12,(e*e).sum(-1)))
        best=np.minimum(best,np.sqrt(((q-e*t[...,None])**2).sum(-1))-(R[j]+(R[j+1]-R[j])*t))
    return best
def leaf(p,rows,front,lift=0.0,wide=1.0,deep=1.0,n=60,full=False):
    """An oval swept along a line. rows: x,y,z,half width,half depth. front is
    the way its flat side looks. lift moves it that way, in half depths."""
    C=curve(rows,n); pos=C[:,:3]; T=np.gradient(pos,axis=0); T/=np.linalg.norm(T,axis=1)[:,None]; N=V3(front)-T*(T@V3(front))[:,None]; N/=np.linalg.norm(N,axis=1)[:,None]; S=np.cross(T,N)
    W=np.maximum(.002,C[:,3])*wide; D=np.maximum(.002,C[:,4]); pos=pos+N*(D*lift)[:,None]; D=D*deep
    x=np.stack([np.broadcast_to(q,p[0].shape) for q in p],-1).astype(F); _,i=cKDTree(pos).query(x,workers=4); i=np.clip(i,0,n-1)
    # slide to the exact place between two rows
    q=x-pos[i]; h=(q*T[i]).sum(-1)/np.linalg.norm(np.gradient(pos,axis=0),axis=1)[i]; u=np.clip(i+h,0,n-1); j=np.minimum(u.astype(int),n-2); f=(u-j)[...,None]
    g=lambda A:(A[j]*(1-f)+A[j+1]*f) if A.ndim>1 else A[j]*(1-f[...,0])+A[j+1]*f[...,0]
    c,t,m,s,w,d=g(pos),g(T),g(N),g(S),g(W),g(D); q=x-c; a,b,e=(q*s).sum(-1),(q*m).sum(-1),(q*t).sum(-1); r=np.minimum(w,d)
    k0=np.sqrt((a/w)**2+(b/d)**2+(e/r)**2); k1=np.sqrt((a/w/w)**2+(b/d/d)**2+(e/r/r)**2)+1e-6; out=(k0*(k0-1)/k1).astype(F)
    return (out,(u/(n-1)).astype(F),(a/w).astype(F),(b/d).astype(F)) if full else out

# --- From shape to mesh ------------------------------------------------------
def carve(f,lo,hi,step,block=12,slack=1.9):
    """Marching cubes that only looks where the surface can be."""
    n=[int(math.ceil((hi[i]-lo[i])/step/block))*block+1 for i in range(3)]; b=[(m-1)//block for m in n]
    ax=[lo[i]+np.arange(n[i])*step for i in range(3)]; grid=np.empty(n,F)
    mids=np.meshgrid(*[lo[i]+(np.arange(b[i])+.5)*block*step for i in range(3)],indexing='ij'); d=f(tuple(q.ravel().astype(F) for q in mids)).reshape(b)
    near=np.abs(d)<block*step*.5*math.sqrt(3)*slack; far=np.where(d>0,1.,-1.).astype(F)
    grid[:]=np.pad(far.repeat(block,0).repeat(block,1).repeat(block,2),[(0,1)]*3,mode='edge')
    spots=np.argwhere(near); r=np.arange(block+1)
    for part in np.array_split(spots,max(1,len(spots)//500)):
        I=[(part[:,i,None]*block+r) for i in range(3)]; s=(len(part),block+1,block+1,block+1)
        P=[np.broadcast_to(ax[0][I[0]][:,:,None,None],s),np.broadcast_to(ax[1][I[1]][:,None,:,None],s),np.broadcast_to(ax[2][I[2]][:,None,None,:],s)]
        val=f(tuple(q.ravel().astype(F) for q in P)).reshape(s)
        for k,(i,j,l) in enumerate(part*block): grid[i:i+block+1,j:j+block+1,l:l+block+1]=val[k]
    v,t,_,_=measure.marching_cubes(grid,0.0,spacing=(step,)*3); v=v+np.asarray(lo); return v.astype(F),t.astype('int32')
def slope(f,v,e=.0015):
    x=[v[:,i].astype(F) for i in range(3)]; g=[]
    for i in range(3):
        a,b=list(x),list(x); a[i]=a[i]+e; b[i]=b[i]-e; g.append(f(tuple(a))-f(tuple(b)))
    g=np.stack(g,-1); return g/np.maximum(1e-9,np.linalg.norm(g,axis=1))[:,None]
def settle(f,v,times=3,reach=.02):
    for _ in range(times): v=v-slope(f,v)*np.clip(f(tuple(v[:,i].astype(F) for i in range(3))),-reach,reach)[:,None]
    return v.astype(F)

def TO(v): return np.stack([v[:,0],-v[:,2],v[:,1]],-1)
def BACK(v): return np.stack([v[:,0],v[:,2],-v[:,1]],-1)
def solid(name,v,t):
    me=bpy.data.meshes.new(name); me.vertices.add(len(v)); me.vertices.foreach_set('co',TO(v).astype(F).ravel()); me.loops.add(len(t)*3); me.loops.foreach_set('vertex_index',t.astype('int32').ravel())
    me.polygons.add(len(t)); me.polygons.foreach_set('loop_start',np.arange(0,len(t)*3,3,dtype='int32')); me.update(calc_edges=True); me.shade_smooth()
    o=bpy.data.objects.new(name,me); bpy.context.scene.collection.objects.link(o); return o
def data(o):
    me=o.data; v=np.empty(len(me.vertices)*3,F); me.vertices.foreach_get('co',v); me.calc_loop_triangles(); t=np.empty(len(me.loop_triangles)*3,'int32'); me.loop_triangles.foreach_get('vertices',t); return BACK(v.reshape(-1,3)),t.reshape(-1,3)
def apply(o,kind,**k):
    m=o.modifiers.new(kind,kind)
    for a,b in k.items(): setattr(m,a,b)
    dg=bpy.context.evaluated_depsgraph_get(); dg.update(); me=bpy.data.meshes.new_from_object(o.evaluated_get(dg)); old=o.data; o.modifiers.clear(); o.data=me; bpy.data.meshes.remove(old); me.shade_smooth()

def cord(pts,r,sides=8,closed=True):
    """A thread with even sides all the way round."""
    P=np.asarray(pts,'float64'); n=len(P); T=(np.roll(P,-1,0)-np.roll(P,1,0)) if closed else np.gradient(P,axis=0); T/=np.linalg.norm(T,axis=1)[:,None]; a=np.zeros(3); a[np.abs(T[0]).argmin()]=1; N=[]
    for t in T: a=a-t*(a@t); a=a/np.linalg.norm(a); N.append(a)
    N=np.array(N); B=np.cross(T,N)
    if closed: # spread the twist left over at the join
        w=N[-1]-T[0]*(N[-1]@T[0]); off=math.atan2(w@B[0],w@N[0]); k=np.linspace(0,-off,n)[:,None]; N,B=N*np.cos(k)+B*np.sin(k),B*np.cos(k)-N*np.sin(k)
    q=np.arange(sides)*tau/sides; R=np.full(n,r) if np.isscalar(r) else np.asarray(r); v=(P[:,None]+(N[:,None]*np.cos(q)[None,:,None]+B[:,None]*np.sin(q)[None,:,None])*R[:,None,None]).reshape(-1,3); t=[]
    for i in range(n if closed else n-1):
        for j in range(sides): c,d,e,f=i*sides+j,i*sides+(j+1)%sides,(i+1)%n*sides+j,(i+1)%n*sides+(j+1)%sides; t+=[(c,d,f),(c,f,e)]
    return v.astype(F),np.array(t,'int32')
class Piece:
    """One material's worth of a character: its shape, its small detail and how
    it bends. Something as simple as a cord can be made point by point instead."""
    def __init__(self,name,label,shape,box,step=.005,tris=4000,weigh=None,detail=None,hide=None,made=None):
        self.__dict__.update(locals()); del self.self
    def high(self,fine=1.0):
        if self.made: self.big=solid(self.name+'_high',*self.made()); return self.big
        lo,hi=self.box; v,t=carve(self.shape,lo,hi,self.step*fine); v=settle(self.shape,v,1)
        if self.detail: n=slope(self.shape,v); v=(v+n*self.detail(tuple(v[:,i] for i in range(3)),n)[:,None]).astype(F)
        o=solid(self.name+'_high',v,t); self.big=o; return o
    def low(self):
        if self.made: self.small=solid(self.name,*self.made()); return self.small
        lo,hi=self.box; v,t=carve(self.shape,lo,hi,self.step*1.5); o=solid(self.name,v,t)
        if self.hide:
            # What nobody can see is not worth drawing.
            gone=self.hide(tuple(v[:,i] for i in range(3)))[t].all(1)
            if gone.any(): bpy.data.objects.remove(o,do_unlink=True); keep=t[~gone]; used,back=np.unique(keep,return_inverse=True); v,t=v[used],back.reshape(-1,3); o=solid(self.name,v,t)
        if len(t)>self.tris: apply(o,'DECIMATE',ratio=self.tris/len(t))
        v,_=data(o); v=settle(self.shape,v,2,.004); o.data.vertices.foreach_set('co',TO(v).ravel()); o.data.update(); self.small=o; return o

# --- Pictures ----------------------------------------------------------------
def rgb(h): return tuple((int(h[i:i+2],16)/255)**2.2 for i in (0,2,4))
def stuff(label,color,rough=.6,metal=0,sheen=0,coat=0,glow=0):
    m=bpy.data.materials.get(label)
    if m: return m
    m=bpy.data.materials.new(label); m.use_nodes=True; b=m.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value=(*rgb(color),1); b.inputs['Roughness'].default_value=rough; b.inputs['Metallic'].default_value=metal
    b.inputs['Sheen Weight'].default_value=sheen; b.inputs['Coat Weight'].default_value=coat
    if glow: b.inputs['Emission Color'].default_value=(*rgb(color),1); b.inputs['Emission Strength'].default_value=glow
    return m
def studio():
    s=bpy.context.scene
    if s.world and s.get('lit'): return
    s['lit']=1; w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.34,.33,.42,1); w.node_tree.nodes['Background'].inputs[1].default_value=.9
    for p,e,c,z in (((-2.2,3.2,2.6),190,'fff0d8',1.6),((2.8,1.6,1.4),50,'bcd0ff',2.2),((.6,2.6,-2.8),170,'ffd2b0',1.2)):
        l=bpy.data.lights.new('l','AREA'); l.energy=e; l.color=rgb(c); l.size=z; o=bpy.data.objects.new('l',l); s.collection.objects.link(o); q=V3((p[0],-p[2],p[1])); o.location=q
        from mathutils import Vector
        o.rotation_euler=(Vector((0,0,1))-Vector(q)).to_track_quat('-Z','Y').to_euler()
def shoot(path,views,size=(460,560),samples=20,tall=.98,span=1.72):
    """The same thing from several sides, next to each other."""
    from mathutils import Vector
    from PIL import Image
    s=bpy.context.scene; studio(); s.render.engine='CYCLES'; s.cycles.device='CPU'; s.cycles.samples=samples; s.cycles.use_denoising=True; s.render.resolution_x,s.render.resolution_y=size; s.view_settings.view_transform='AgX'; s.view_settings.look='AgX - Medium High Contrast'
    c=bpy.data.cameras.new('c'); o=bpy.data.objects.new('c',c); s.collection.objects.link(o); s.camera=o; sheet=Image.new('RGB',(size[0]*len(views),size[1]))
    for i,q in enumerate(views):
        yaw,pitch=q[0],q[1]; h,w=(q[2],q[3]) if len(q)>3 else (tall,span); c.lens=70; dist=w*70/36*max(1,size[1]/size[0])*.98
        at=Vector((q[4] if len(q)>4 else 0,0,h)); o.location=at+Vector((math.sin(yaw)*math.cos(pitch),-math.cos(yaw)*math.cos(pitch),math.sin(pitch)))*dist; o.rotation_euler=(at-o.location).to_track_quat('-Z','Y').to_euler()
        s.render.filepath=path+'.tmp.png'; bpy.ops.render.render(write_still=True); sheet.paste(Image.open(path+'.tmp.png').convert('RGB'),(size[0]*i,0))
    import os; os.remove(path+'.tmp.png'); sheet.save(path,quality=90)

# --- The game's own copy -------------------------------------------------------
def pick(obs,active=None):
    bpy.context.view_layer.update()
    for o in list(bpy.context.view_layer.objects):
        if o: o.select_set(False)
    for o in obs: o.select_set(True)
    bpy.context.view_layer.objects.active=active or obs[0]
def join(obs,name):
    pick(obs); bpy.ops.object.join(); o=bpy.context.view_layer.objects.active; o.name=name; return o
def unfold(obs,size,gap=5):
    """Every piece flat on one sheet, all at the same scale."""
    for o in obs:
        for l in list(o.data.uv_layers): o.data.uv_layers.remove(l)
        o.data.uv_layers.new(name='Sheet')
    pick(obs); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=math.radians(78),margin_method='FRACTION',island_margin=gap/size,area_weight=.9,correct_aspect=False,scale_to_bounds=False)
    bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale(); bpy.ops.object.mode_set(mode='OBJECT')
    from bpy_extras.mesh_utils import mesh_linked_uv_islands
    for o in obs: # slivers do not need a picture of their own
        me=o.data; uv=np.empty(len(me.loops)*2,F); lay=me.uv_layers['Sheet'].data; lay.foreach_get('uv',uv); uv=uv.reshape(-1,2); polys=me.polygons
        for isle in mesh_linked_uv_islands(me):
            if len(isle)<9: k=[l for i in isle for l in polys[i].loop_indices]; c=uv[k].mean(0); uv[k]=c+(uv[k]-c)*.3
        lay.foreach_set('uv',uv.ravel())
    pick(obs); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(rotate=True,margin_method='FRACTION',margin=gap/size,shape_method='CONCAVE'); bpy.ops.object.mode_set(mode='OBJECT')
def bake(low,high,size,kind,samples,reach=.010,**k):
    s=bpy.context.scene; s.render.engine='CYCLES'; s.cycles.device='CPU'; s.cycles.samples=samples; s.cycles.use_denoising=False; im=bpy.data.images.new('bake_'+kind,size,size,alpha=False,float_buffer=True); im.colorspace_settings.name='Non-Color'
    for m in low.data.materials:
        t=m.node_tree; n=t.nodes.get('sheet') or t.nodes.new('ShaderNodeTexImage'); n.name='sheet'; n.image=im; t.nodes.active=n
    pick([high,low],low); b=s.render.bake; b.use_selected_to_active=True; b.cage_extrusion=reach; b.max_ray_distance=reach*2.2; b.margin=8; b.margin_type='EXTEND'; bpy.ops.object.bake(type=kind,use_selected_to_active=True,cage_extrusion=reach,max_ray_distance=reach*2.2,margin=8,margin_type='EXTEND',use_clear=True,**k)
    a=np.empty(size*size*4,F); im.pixels.foreach_get(a); return a.reshape(size,size,4)
def finish(items,bones,path,colors,looks,fine=1.0,size=2048):
    from PIL import Image
    from scipy.ndimage import gaussian_filter
    s=bpy.context.scene; t0=time.time(); say=lambda *a: print(*a,round(time.time()-t0,1),flush=True); lows=[]; highs=[]
    for q in items:
        q.high(fine); q.low(); lows.append(q.small); highs.append(q.big); m=stuff(q.label,colors[q.label],*looks[q.label][:4]); q.small.data.materials.append(m); say(q.name,len(q.big.data.polygons),len(q.small.data.polygons))
    unfold(lows,size); say('unfolded')
    if os.environ.get('COUNT'):
        from bpy_extras.mesh_utils import mesh_linked_uv_islands
        for q in items: q.small.data.uv_layers.active=q.small.data.uv_layers['Sheet']; k=mesh_linked_uv_islands(q.small.data); print(q.name,len(k),'islands',sum(len(i)<6 for i in k),'tiny')
    for q in items: # how each piece hangs on the joints, and where it rests
        o=q.small; v,_=data(o); w=q.weigh(tuple(v[:,i] for i in range(3))); names=list(w); W=np.stack([np.broadcast_to(np.maximum(0,w[n]),len(v)) for n in names],1).astype('float64')
        if W.shape[1]>4: W[W<np.sort(W,1)[:,-4][:,None]]=0
        W/=W.sum(1)[:,None]
        for i,n in enumerate(names):
            if n not in bones: raise ValueError(n)
            g=o.vertex_groups.new(name=n)
            for k in np.flatnonzero(W[:,i]>.002): g.add([int(k)],float(W[k,i]),'REPLACE')
        me=o.data; c=np.empty(len(me.loops),'int32'); me.loops.foreach_get('vertex_index',c); me.uv_layers.new(name='Rest').data.foreach_set('uv',np.stack([v[c,0],1-v[c,1]],-1).astype(F).ravel()); me.uv_layers.new(name='Depth').data.foreach_set('uv',np.stack([v[c,2],np.ones(len(c))],-1).astype(F).ravel()); me.uv_layers.active=me.uv_layers['Sheet']
    low=join(lows,'SpiritSkin'); high=join(highs,'High'); w=high.data; w.materials.clear(); p=bpy.data.materials.new('worn'); p.use_nodes=True; t=p.node_tree; g=t.nodes.new('ShaderNodeNewGeometry'); e=t.nodes.new('ShaderNodeEmission'); o=t.nodes.new('ShaderNodeAmbientOcclusion'); o.only_local=True; o.samples=6; o.inputs['Distance'].default_value=.40; k=t.nodes.new('ShaderNodeCombineColor'); t.links.new(o.outputs['AO'],k.inputs[0]); t.links.new(g.outputs['Pointiness'],k.inputs[1]); t.links.new(k.outputs[0],e.inputs[0]); t.links.new(e.outputs[0],t.nodes['Material Output'].inputs[0]); w.materials.append(p); say('joined',len(low.data.polygons))
    n=bake(low,high,size,'NORMAL',4); say('normals')
    c=bake(low,high,size,'EMIT',6); a,c=c[...,0],c[...,1]; say('shade and wear')
    a=gaussian_filter(a,1.6); c=np.where(c>.02,c,.5); c=sat(.5+(gaussian_filter(c,.7)-.5)*3.2); n[...,2]=a; n[...,3]=np.maximum(c,.02); sheet=os.path.splitext(path)[0]+'_sheet.webp'
    Image.fromarray((sat(n)*255+.5).astype('uint8')[::-1],'RGBA').save(sheet,lossless=True,quality=60,method=3,exact=True); bpy.data.objects.remove(high,do_unlink=True)
    arm=bpy.data.armatures.new('BellwakeControls'); rig=bpy.data.objects.new('SpiritRig',arm); s.collection.objects.link(rig); pick([rig]); bpy.ops.object.mode_set(mode='EDIT')
    for name,(parent,at,l) in bones.items():
        b=arm.edit_bones.new(name); b.head=(at[0],-at[2],at[1]); b.tail=(at[0],-at[2],at[1]+l)
        if parent: b.parent=arm.edit_bones[parent]
    bpy.ops.object.mode_set(mode='OBJECT')
    for m in low.data.materials:
        q=m.node_tree.nodes.get('sheet')
        if q: m.node_tree.nodes.remove(q)
    low.modifiers.new('Spirit joints','ARMATURE').object=rig; low.parent=rig; pick([low,rig],rig)
    bpy.ops.export_scene.gltf(filepath=os.path.abspath(path),use_selection=True,export_skins=True,export_animations=False,export_yup=True,export_tangents=True,export_materials='EXPORT',export_image_format='NONE'); say('done',os.path.getsize(path))
