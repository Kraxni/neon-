"""Fit a finished textured figure for the game: split it into joints.

    python adopt.py source.glb target.glb 'json rules' [--shot file.png]

The rules list [joint, pivot, box minimum, box maximum] in game space; loose
pieces (or, with "cut", single faces) whose centre is inside a box follow that
joint. Everything else belongs to the body.
"""
import sys, json, os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from forge import *
src,dst,rules=sys.argv[1],sys.argv[2],json.loads(sys.argv[3])
reset(); bpy.ops.import_scene.gltf(filepath=src)
o=[x for x in bpy.data.objects if x.type=='MESH'][0]; o.data.transform(o.matrix_world); o.matrix_world=Matrix(); o.parent=None
bm=bmesh.new(); bm.from_mesh(o.data)
if 'limit' in rules and len(bm.faces)>rules['limit']: raise SystemExit('too heavy: decimate first')
game=lambda c: (c.x,c.z,-c.y)
# Loose pieces, welded only for the search so texture seams survive.
key=lambda v: tuple(round(x,4) for x in v.co)
near={}
for v in bm.verts: near.setdefault(key(v),[]).append(v)
piece={}; pieces=[]
for v in bm.verts:
    if v in piece: continue
    k=len(pieces); st=[v]; piece[v]=k; mem=[]
    while st:
        q=st.pop(); mem.append(q)
        for w in near[key(q)]+[e.other_vert(q) for e in q.link_edges]:
            if w not in piece: piece[w]=k; st.append(w)
    pieces.append(sum((m.co for m in mem),Vector())/len(mem))
inside=lambda p,r: all(r[2][i]<=p[i]<=r[3][i] for i in range(3))
def joint(f):
    for r in rules['cut']:
        if inside(game(f.calc_center_median()),r): return r[0]
    c=game(pieces[piece[f.verts[0]]])
    for r in rules['joints']:
        if inside(c,r): return r[0]
    return 'body'
home={r[0]:Vector(r[1]) for r in rules['joints']+rules['cut']}; home['body']=Vector(rules.get('body',(0,0,0)))
own={f.index:joint(f) for f in bm.faces}; bm.faces.ensure_lookup_table()
root=bpy.data.objects.new(rules['name'],None); bpy.context.scene.collection.objects.link(root)
for name in ['body']+[r[0] for r in rules['joints']+rules['cut']]:
    c=bm.copy(); bmesh.ops.delete(c,geom=[f for f in c.faces if own[f.index]!=name],context='FACES')
    me=bpy.data.meshes.new(rules['name']+'_'+name); c.to_mesh(me); me.materials.append(o.data.materials[0])
    me.transform(Matrix.Translation(-V(home[name]))); n=bpy.data.objects.new(name,me); bpy.context.scene.collection.objects.link(n)
    n.location=V(home[name]); n.parent=root; print(name,len(me.polygons))
bpy.data.objects.remove(o)
for im in bpy.data.images:
    if im.size[0]>rules.get('pixels',4096): im.scale(rules['pixels'],rules['pixels'])
for x in bpy.data.objects: x.select_set(True)
bpy.ops.export_scene.gltf(filepath=dst,export_format='GLB',use_selection=True,export_yup=True,export_image_format='JPEG',export_jpeg_quality=88,export_animations=False)
if '--shot' in sys.argv:
    lamp('SUN',(-6,9,7),3.4,'fff0d8',.12,(0,0,0)); lamp('AREA',(5,3,5),120,'ffb8d0',4)
    shoot(sys.argv[sys.argv.index('--shot')+1],(2.6,1.9,5.2),(0,.95,0),62,(760,640),20)
