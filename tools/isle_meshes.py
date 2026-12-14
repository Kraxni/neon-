"""Original low-poly scenery for Bellwake, Blender 5.3.
Set output_path to the desired isle_meshes.glb path. Every origin is local to
an instancing pivot; all rig-independent assets share one export operation.
"""
import bpy
from math import sin, cos, pi, tau, sqrt

def point(p):
    x,y,z=p
    return x,-z,y

def add(p):
    verts.append(point(p))
    return len(verts)-1

def end(name,smooth=False):
    mesh=bpy.data.meshes.new(name)
    meshes.append(mesh)
    mesh.from_pydata(verts,[],faces)
    if mesh.validate(): raise RuntimeError('Invalid geometry in '+name)
    for poly in mesh.polygons:
        poly.use_smooth=smooth and len(poly.vertices)<=4
    mesh.update()
    node=bpy.data.objects.new(name,mesh)
    nodes.append(node)
    bpy.context.scene.collection.objects.link(node)
    node.select_set(True)
    print(name,len(mesh.vertices),len(mesh.polygons))
    verts.clear()
    faces.clear()

def connect(a,b):
    for j in range(len(a)):
        k=(j+1)%len(a)
        faces.append((a[j],b[j],b[k],a[k]))

def turned(rows,sides,noise,phase=0,lobes=0):
    prev=None
    for j,(h,w,d,x,z) in enumerate(rows):
        ids=[]
        for i in range(sides):
            a=tau*i/sides+phase
            r=1+noise*(sin(5*a+.71)*.66+cos(3*a)*.7+cos(13*a+.38*j)*.37)
            v=sin(5*a+.5*j)*lobes
            ids.append(add((x+w*r*cos(a),h+v,z+d*r*sin(a))))
        if prev: connect(prev,ids)
        else: faces.append(tuple(ids))
        prev=ids
    faces.append(tuple(prev[::-1]))

def stones():
    turned([(-.49,.32,.39,.04,0),(-.18,.48,.49,.02,0),
            (.29,.49,.48,0,-.04),(.47,.32,.37,-.08,0),(.54,.17,.18,-.12,-.01)],9,.19,.53,.042)
    end('HewnStone')
    turned([(-.48,.4,.39,0,0),(-.28,.50,.48,0,0),
            (.21,.50,.48,.015,0),(.45,.42,.437,.02,0),(.5,.22,.21,.08,0)],8,.09,pi/8,.032)
    end('PathStone')
    turned([(-.5,.46,.45,.02,0),(-.17,.51,.52,0,0),(.25,.43,.41,.03,0),
            (.36,.39,.40,.05,0),(.50,.09,.11,.23,.045)],7,.038,.25,.019)
    end('Prism')
    turned([(-.49,.23,.17,0,0),(-.28,.46,.4,0,0),(.005,.5,.51,.02,-.055),
            (.241,.39,.42,.03,0),(.395,.245,.298,0,0),(.48,.108,.086,-.016,.02)],15,.145,.1,.043)
    end('CrownCloud',True)
    turned([(-.49,.23,.14,0,0),(-.28,.46,.43,0,0),(-.12,.48,.46,.02,.02),
            (.29,.17,.15,.1,-.065),(.49,.02,.019,.09,-.078)],12,.125,.134,.028)
    end('CrownSpire')
    # Original organic root flare and curved ridges. Normalized to unit height.
    turned([(-.54,.74,.63,-.033,0),(-.412,.581,.502,-.03,.05),
            (-.28,.36,.374,.012,.015),(-.068,.298,.356,.113,-.052),
            (.18,.303,.289,.092,.034),(.32,.268,.236,.052,.016),
            (.52,.306,.221,-.013,.0)],13,.265,.01,.012)
    end('Sapwood',True)
    turned([(-.525,.45,.51,0,0),(-.396,.512,.41,.03,.03),
            (-.08,.381,.37,.116,.071),(.14,.266,.32,.11,-.043),
            (.52,.168,.204,0,0)],8,.19,.52,.01)
    end('Bough',True)
    turned([(-.50,.57,.58,0,0),(-.34,.48,.47,-.034,0),
            (.04,.273,.26,-.012,.053),(.28,.223,.16,.026,.017),
            (.509,.028,.04,.015,0)],7,.14,.08,.013)
    end('Root')

def foliage():
    # Curved tapered leaves fold along a central vein. Grass is drawn both sides.
    for i in range(6):
        a=i*2.4+.31
        h=.6+.4*cos(i*3.77)*.55+.14
        d=.32+.14*sin(i*1.24)
        widths=[.072,.094,.056,.002]
        previous=None
        for j in range(4):
            u=j/3
            radius=.047+d*u*u
            ids=[]
            for side in [-1,1]:
                width=side*widths[j]
                ids.append(add((radius*cos(a)+width*sin(a),u*h-.034,radius*sin(a)-width*cos(a))))
            if previous: faces.append((previous[0],previous[1],ids[1],ids[0]))
            previous=ids
    end('GrassFan',True)
    for i in range(9):
        a=i*2.39996
        h=.46+.27*cos(i*3.12)
        length=.46+.19*sin(i*1.49)
        previous=None
        for j in range(6):
            u=j/5
            w=.011+.115*sin(pi*u)**.68
            radius=.04+u*length
            ids=[]
            for k in [-1,0,1]:
                x=radius*cos(a)-sin(a)*k*w
                z=radius*sin(a)+cos(a)*k*w
                y=h*(sin(u*1.87)*.87+.09*u)+abs(k)*w*.35-.03
                ids.append(add((x,y,z)))
            if previous:
                for n in range(2): faces.append((previous[n],previous[n+1],ids[n+1],ids[n]))
            previous=ids
    end('TeaBush',True)
    for i in range(5):
        a=i*tau/5
        last=None
        for u,w,y in [(.015,.042,.05),(.29,.19,.024),(.411,.167,.086),(.478,.043,.154)]:
            ids=[]
            for k in [-1,0,1]:
                ids.append(add((u*cos(a)-sin(a)*k*w,y+.18*w*abs(k),u*sin(a)+cos(a)*k*w)))
            if last:
                for j in range(2): faces.append((last[j],last[j+1],ids[j+1],ids[j]))
            last=ids
    end('StarBloom',True)
    for j in range(5):
        a=j*tau/5
        u=.24
        turned([(.0,.014,.014,u*cos(a),u*sin(a)),(.386,.027,.027,u*cos(a)*1.06,u*sin(a)*1.06),
                (.41,.061,.061,u*cos(a)*1.12,u*sin(a)*1.12),(.56,.026,.026,u*cos(a)*1.38,u*sin(a)*1.38)],5,0)
    end('Reeds')

def buildings():
    turned([(-.50,.47,.48,0,0),(-.43,.497,.48,0,0),(-.405,.402,.399,0,0),
            (-.35,.43,.43,0,0),(-.316,.361,.363,0,0),(.328,.318,.319,0,0),
            (.369,.37,.367,0,0),(.405,.374,.376,0,0),(.426,.456,.453,0,0),
            (.49,.484,.474,0,0)],12,.0,pi/12)
    end('Colonnade')
    turned([(-.49,.44,.44,0,0),(-.385,.524,.524,0,0),(-.328,.50,.50,0,0),
            (-.293,.421,.421,0,0),(-.221,.388,.388,0,0),(-.134,.331,.331,0,0),
            (.047,.245,.245,0,0),(.236,.166,.166,0,0),(.50,.043,.043,0,0)],16,.032,pi/8,.016)
    end('Pagoda')
    turned([(-.488,.241,.241,0,0),(-.42,.31,.31,0,0),(-.29,.435,.435,0,0),
            (-.128,.498,.498,0,0),(0,.516,.516,0,0),(.15,.488,.488,0,0),
            (.29,.435,.435,0,0),(.42,.31,.31,0,0),(.488,.241,.241,0,0)],12,.02,pi/12)
    end('LampSilk')
    # Bell mouth with a rolled lip and hollow underside.
    turned([(-.36,.349,.349,0,0),(-.498,.432,.432,0,0),(-.498,.48,.48,0,0),
            (-.478,.505,.505,0,0),(-.421,.511,.511,0,0),(-.31,.422,.422,0,0),
            (-.233,.412,.412,0,0),(.138,.37,.37,0,0),(.27,.337,.337,0,0),
            (.379,.276,.276,0,0),(.46,.164,.164,0,0),(.495,.098,.098,0,0)],20,0)
    end('ChaliceBell',True)
    # Concave pennant with turned ends, unit length along Y.
    prev=None
    for i in range(10):
        t=i/9
        ids=[]
        for n in range(5):
            x=n/4-.5
            ids.append(add((x*(.87+.13*t)+.058*sin(t*6),t-.5+.18*(1-abs(x)*2)*(1-t)**4,
                .14*sin(t*6.7+2*x)+.065*cos(11*x))))
        if prev:
            for j in range(4): faces.append((prev[j],prev[j+1],ids[j+1],ids[j]))
        prev=ids
    end('Pennant',True)

def fauna():
    # A folded insect wing, local root at zero, wing tip on +X.
    prior=None
    for x,w,h in [(0,.018,0),(.26,.20,.19),(.61,.29,.15),(.85,.255,.093),(1,.014,.15)]:
        ids=[add((x,h-.098*abs(k),k*w)) for k in [-1,0,1]]
        if prior:
            for i in range(2): faces.append((prior[i],prior[i+1],ids[i+1],ids[i]))
        prior=ids
    end('MothWing',True)
    turned([(-.50,.08,.08,0,.06),(-.22,.32,.34,-.07,.045),
            (.02,.505,.507,-.02,-.03),(.21,.475,.454,.041,.0),(.34,.32,.36,.064,.039),
            (.488,.115,.129,.113,.042)],12,.008,.13)
    end('PearlFruit',True)

context = bpy.context
if context.mode!='OBJECT': raise RuntimeError('Return to object mode before building.')
original=list(context.selected_objects)
active=context.view_layer.objects.active
nodes,meshes,verts,faces=[],[],[],[]
try:
    for obj in original: obj.select_set(False)
    stones()
    foliage()
    buildings()
    fauna()
    context.view_layer.objects.active=nodes[0]
    context.view_layer.update()
    print(bpy.ops.export_scene.gltf(filepath=output_path,use_selection=True,export_skins=False,export_animations=False,export_yup=True))
finally:
    for node in nodes: bpy.data.objects.remove(node,do_unlink=True)
    for mesh in meshes: bpy.data.meshes.remove(mesh)
    for obj in original: obj.select_set(True)
    context.view_layer.objects.active=active

