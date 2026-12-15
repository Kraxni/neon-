"""Original Cinderhollow meshes and waterworks. Blender 5.3 object mode.
Set output_path to an absolute GLB file. This exports only the generated group.
"""
import bpy
from math import sin, cos, pi, tau, sqrt
from mathutils import Vector

def point(x,y,z):
    verts.append((x,-z,y))
    return len(verts)-1

def finish(name,smooth=False):
    mesh=bpy.data.meshes.new(name)
    meshes.append(mesh)
    mesh.from_pydata(verts,[],faces)
    if mesh.validate(): raise RuntimeError(name)
    for p in mesh.polygons: p.use_smooth=smooth and len(p.vertices)<=4
    mesh.update()
    obj=bpy.data.objects.new(name,mesh)
    objects.append(obj)
    bpy.context.scene.collection.objects.link(obj)
    obj.select_set(True)
    print(name,len(mesh.vertices),len(mesh.polygons))
    verts.clear()
    faces.clear()

def link(a,b,closed=True):
    n=len(a)
    for j in range(n if closed else n-1):
        k=(j+1)%n
        faces.append((a[j],b[j],b[k],a[k]))

def sweep(path,sides=8,twist=0,cap=True):
    # Each section is described by its center and its two ellipse radii.
    prior=None
    basis=Vector((1,0,0))
    for k,row in enumerate(path):
        mid=Vector(row[:3])
        axis=(Vector(path[min(k+1,len(path)-1)][:3])-Vector(path[max(k-1,0)][:3])).normalized()
        if abs(axis.dot(basis))>.99: basis=Vector((0,0,1))
        basis=(basis-basis.dot(axis)*axis).normalized()
        right=basis.cross(axis)
        ring=[]
        for i in range(sides):
            a=tau*i/sides+twist*k
            p=mid+basis*(cos(a)*row[3])+right*(sin(a)*row[4])
            ring.append(point(*p))
        if prior: link(prior,ring)
        elif cap: faces.append(tuple(ring))
        prior=ring
    if cap: faces.append(tuple(prior[::-1]))

def stonework():
    for spire in [False,True]:
        prior=None
        for i,(y,w) in enumerate([(0,.5),(.23,.478),(.72,.425),(.93,.385),(.99,.276)]):
            ring=[]
            for n in range(7):
                a=n*tau/7+.047*sin(i*.62)
                r=w*(1+.087*cos(a*3)+.058*sin(a*2.5))
                if spire: r*=1-.9*y**3
                h=y+.115*y*y*cos(a*1.4+.46)
                ring.append(point(r*cos(a)+.095*y*y,h,r*.91*sin(a)))
            if prior: link(prior,ring)
            else: faces.append(tuple(ring))
            prior=ring
        faces.append(tuple(prior[::-1]))
        finish('CoalSpire' if spire else 'CoalPillar')
    arch=[]
    for k in range(31):
        t=k*pi/30
        r=.18+.024*sin(t*7.1)+.011*cos(t*15.1)
        h=sin(t)**.86+.064*sin(4*t)
        arch.append((.094*sin(t*5),h,cos(t)*(.95+.065*sin(3*t)),r*1.41,r*.91))
    sweep(arch,9,.071)
    finish('WhaleArch')
    # Stop the arch above head height at the vault. Its other end still
    # buttresses the north bank. An arch at right angles frames the exit.
    sweep(arch[9:],9,.071)
    finish('VaultRib')
    sweep(arch[0:22],9,.071)
    finish('SpringRib')
    sweep(arch[9:22],9,.071)
    finish('CrossRib')
    # A cut opal suspended in the copper cradle. Rotated facets in the
    # crown catch narrow highlights at different viewing angles.
    prev=None
    for h,w,spin in [(-.51,.061,0),(-.28,.278,.21),(.0,.358,.31),(.082,.34,.32),(.31,.196,.09),(.46,.081,0)]:
        ring=[point(w*cos(i*tau/7+spin),h,w*sin(i*tau/7+spin)) for i in range(7)]
        if prev:
            for j in range(7):
                k=(j+1)%7
                faces.extend([(prev[j],ring[j],ring[k]),(prev[j],ring[k],prev[k])])
        else: faces.append(tuple(ring))
        prev=ring
    faces.append(tuple(prev[::-1]))
    finish('DuskOpal')
    stem=[]
    for k in range(13):
        t=k/12
        stem.append((.113*cos(10*t),t-.5,.117*sin(12*t),.279+.17*(1-t)**2,.313+.052*cos(t*13)))
    sweep(stem,8,.25)
    finish('BridgeStem',True)
    for k in range(3):
        prior=None
        for j in range(12):
            t=j/11
            a=t*6+k*tau/3
            c=Vector((.27*cos(a),t-.5,.27*sin(a)))
            ring=[]
            for i in range(6):
                spin=i*tau/6
                ring.append(point(c.x+.13*cos(spin),c.y,c.z+.13*sin(spin)))
            if prior: link(prior,ring)
            else: faces.append(tuple(ring))
            prior=ring
        faces.append(tuple(prior[::-1]))
    finish('BraidRoot',True)

def waterworks():
    for radius,tube in [(.48,.062),(.406,.032),(.114,.044)]:
        path=[]
        for k in range(41):
            t=tau*k/40
            path.append((radius*cos(t),0,radius*sin(t),tube,tube))
        sweep(path,7)
    for j in range(8):
        a=j*tau/8
        sweep([(r*cos(a),0,r*sin(a),w,.048) for r,w in [(.13,.038),(.22,.053),(.34,.025),(.449,.032)]],6)
    finish('CopperWheel')
    # Open-topped aqueduct oriented along +Y. Its inner surface faces +Z.
    prior=None
    for h in [-.5,.5]:
        row=[]
        for i in range(13):
            t=pi*i/12
            row.append(point(.49*cos(t),h,-.47*sin(t)))
        for i in range(13):
            t=pi*(1-i/12)
            row.append(point(.357*cos(t),h,.014-.317*sin(t)))
        if prior:
            link(row,prior)
            for j in range(12):
                faces.append((prior[j],prior[25-j],prior[24-j],prior[j+1]))
                faces.append((row[j],row[j+1],row[24-j],row[25-j]))
        prior=row
    finish('CopperTrough')
    sweep([(0,0,0,.38,.38),(0,.15,0,.47,.47),(0,.21,0,.401,.402),
        (0,.37,0,.332,.332),(0,.71,0,.287,.287),(0,.78,0,.415,.415),
        (0,.93,0,.48,.48),(0,.98,0,.409,.409)],14,.038)
    finish('HollowUrn')
    sweep([(0,0,0,.22,.22),(0,.17,.014,.31,.31),(0,.41,.027,.271,.284),
        (0,.63,.118,.23,.18),(0,.76,.29,.174,.12),(0,.73,.49,.155,.142),
        (0,.66,.596,.196,.183),(0,.56,.704,.211,.212)],12,.0)
    finish('OtterSpout',True)

def life():
    sweep([(0,0,0,.135,.133),(.038,.24,0,.073,.075),(.057,.57,.072,.079,.08),
        (-.021,.77,.047,.125,.131)],9)
    finish('CandleStem',True)
    sweep([(0,-.072,0,.255,.25),(0,-.016,0,.44,.44),(0,.03,0,.5,.5),
        (.035,.164,-.02,.433,.425),(.07,.34,-.056,.27,.283),
        (.13,.43,-.103,.066,.068)],15,.041)
    finish('CandleCap',True)
    for j in range(5):
        prior=None
        a=j*tau/5
        for k in range(6):
            t=k/5
            row=[]
            for u in [-1,0,1]:
                d=t*(.51+.12*sin(j*3.3))
                w=(sin(t*2.8)*.102+.012)*u
                h=t*(1.03-.084*j)-.41*t*t+.064*(1-abs(u))
                row.append(point(d*cos(a)-w*sin(a),h,d*sin(a)+w*cos(a)))
            if prior: link(prior,row,False)
            prior=row
    finish('FurnaceFern',True)
    # A rounded snout and scalloped ears for Brin.
    sweep([(0,-.34,.023,.141,.128),(0,-.31,.038,.29,.244),
        (0,-.174,.028,.461,.389),(0,.04,0,.492,.41),
        (0,.24,-.033,.399,.343),(0,.33,-.083,.212,.213),
        (0,.346,-.096,.143,.135)],22,.0)
    finish('BrinHead',True)
    sweep([(.0,-.03,0,.084,.083),(.017,.061,0,.144,.098),(.061,.249,.07,.202,.101),
        (.117,.38,.079,.162,.097),(.212,.506,.047,.083,.035),
        (.317,.536,.03,.021,.021)],12,.08)
    finish('BrinEar',True)
    wing=[(0,.12,0),(.19,.26,-.05),(.46,.31,-.13),(.67,.275,-.17),(.94,.101,-.22),
        (.741,.05,-.16),(.65,-.146,-.15),(.53,-.096,-.12),(.439,-.11,-.11),
        (.326,-.198,-.021),(.197,-.169,.012),(.0,-.208,.054)]
    origin=point(.406,.04,.022)
    ids=[point(*p) for p in wing]
    for i in range(len(ids)):
        faces.append((origin,ids[(i+1)%len(ids)],ids[i]))
    finish('BrinWing',True)

context=bpy.context
if context.mode!='OBJECT': raise RuntimeError('Object mode required')
old=list(context.selected_objects)
active=context.view_layer.objects.active
objects,meshes,verts,faces=[],[],[],[]
try:
    for item in old: item.select_set(False)
    stonework()
    waterworks()
    life()
    context.view_layer.objects.active=objects[0]
    context.view_layer.update()
    print(bpy.ops.export_scene.gltf(filepath=output_path,use_selection=True,export_skins=False,
        export_animations=False,export_yup=True))
finally:
    for item in objects: bpy.data.objects.remove(item,do_unlink=True)
    for mesh in meshes: bpy.data.meshes.remove(mesh)
    for item in old: item.select_set(True)
    context.view_layer.objects.active=active
