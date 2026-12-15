"""Hand-authored architectural profiles for the four Bellwake crossings.
Export to output_path in Blender 5.3. Geometry is authored X right, Y up,
Z toward the arriving player. Restore the scene and selection on exit.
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


def profile(rows,segments=16,ridges=0):
    last=None
    for y,w,d in rows:
        ring=[]
        for j in range(segments):
            t=tau*j/segments
            cut=1+ridges*(-1)**j
            ring.append(point(w*cos(t)*cut,y,d*sin(t)*cut))
        if last: link(last,ring)
        else: faces.append(tuple(ring))
        last=ring
    faces.append(tuple(last[::-1]))

def tower():
    profile([(0,.46,.46),(.07,.47,.47),(.18,.325,.325),(.26,.39,.39),
        (.29,.365,.365),(.32,.287,.286),(.47,.305,.305),(.79,.278,.278),
        (.84,.32,.32),(.87,.366,.366),(.93,.388,.388),(.966,.46,.46),
        (1.,.47,.47)],20,.073)
    finish('CarvenPier')
    profile([(0,.17,.17),(.08,.211,.211),(.14,.365,.365),(.27,.296,.296),(.39,.24,.24),
        (.46,.36,.36),(.6,.297,.297),(.78,.114,.114),(.9,.132,.132),(1,.042,.042)],12,.128)
    finish('CrestFinial')
    profile([(-.5,.261,.261),(-.435,.332,.332),(-.295,.396,.396),(-.25,.46,.46),
        (0,.54,.54),(.28,.453,.453),(.4,.311,.311),(.46,.226,.226),(.5,.203,.203)],24,.046)
    finish('PearLantern',True)
    profile([(-.5,.221,.221),(-.34,.371,.371),(-.31,.37,.37),(-.28,.294,.294),
        (-.25,.374,.374),(-.18,.342,.342),(-.1,.355,.355),(.1,.368,.368),
        (.25,.47,.47),(.34,.501,.501),(.39,.481,.481),(.43,.425,.425),(.5,.41,.41)],24,.034)
    finish('FloodBasin')
    # A curled hipped roof. The ridge has timber ribs and a turned-up edge.
    last=None
    for j in range(29):
        u=j/14-1
        ring=[]
        for depth,y in [(-.49,.05),(-.33,.19),(-.097,.60),(-.045,.67),(.045,.67),
                        (.097,.60),(.33,.19),(.49,.05),(.5,-.03),(.34,.02),(.06,.45),
                        (-.06,.45),(-.34,.02),(-.5,-.03)]:
            short=.93+.07*abs(depth)*2
            ring.append(point(.5*u*short,y+.27*u**4+.038*cos(18*u),depth*(1-.12*u**4)))
        if last: link(last,ring)
        else: faces.append(tuple(ring))
        last=ring
    faces.append(tuple(last[::-1]))
    finish('RedEaves')
    for side in [-1,1]:
        sweep([(u/28,.267*(u/14)**4+.038*cos(18*u/14),side*.496*(1-.12*(u/14)**4),.043,.033) for u in range(-14,15)],6)
    finish('RoofRim',True)
    # An open fan-shaped door leaf. The hinge lies at X = 0, Y = 0.
    for j in range(6):
        x=(j+.5)/6
        h=.92+.061*cos((x-1)*pi)+.017*cos(2*pi*x*3)
        path=[(x,y*h,z,w,d) for y,z,w,d in [(0,.0,.095,.111),(.06,.0,.103,.135),(.75,.011,.096,.104),
             (.89,.08,.093,.134),(.97,.135,.071,.114),(1.,.173,.029,.03)]]
        sweep(path,8,.013)
    finish('LacquerDoor')
    # Carved, painted arch blocks with a central keystone.
    for i in range(15):
        u0=i/15+.0029
        u1=(i+1)/15-.0029
        thick=1.23 if i==7 else 1.
        last=None
        for u in [u0,(u0+u1)/2,u1]:
            a=pi*u
            ring=[]
            for r,d in [(.89,-.31),(.932,-.48),(1.085*thick,-.48),(1.114*thick,-.31),
                        (1.114*thick,.31),(1.085*thick,.48),(.932,.48),(.89,.31)]:
                ring.append(point(r*cos(a),r*sin(a),d))
            if last: link(last,ring)
            else: faces.append(tuple(ring))
            last=ring
        faces.append(tuple(last[::-1]))
    finish('TideVault')

def garden():
    # Directional organic ribs and paired offshoots. Mirror about the
    # centreline for the opposite side of the crossing.
    path=[(0,-.03,0,.146,.134),(-.103,.128,-.014,.103,.105),(.015,.23,.019,.113,.105),
          (-.012,.357,.013,.091,.084),(.119,.553,-.113,.108,.092),(.246,.73,-.07,.067,.071),
          (.53,.895,.023,.083,.075),(.771,.921,.08,.045,.051),(1.09,1.02,-.012,.021,.024)]
    path=[(x*3,y*5.32,z*2,r*3,d*3) for x,y,z,r,d in path]
    sweep(path,10,.124)
    for y,z,s in [(1.55,0,1),(2.76,-.11,-1)]:
        sweep([(.03,y,z,.24,.24),(-.43,y+.59,z+.22,.186,.166),(-.62,y+1.13,z+.41*s,.132,.121),
               (-1.06,y+1.36,z+.31,.107,.106),(-1.39,y+1.95,z+.16*s,.045,.034)],9,.26)
    for j in range(5):
        a=j*tau/5
        sweep([(0,.69,.0,.25,.22),(.39*cos(a),.21,.39*sin(a),.22,.21),
               (1.14*cos(a),.014,1.14*sin(a),.062,.068)],8)
    finish('LaurelArch',True)
    for index in range(4):
        prev=None
        for k in range(13):
            t=k/12
            x=[.09*sin(4*t),.063*sin(4*t),.22*t*t,.18*t][index]
            w=[.366*sin(pi*t*.97)**.6,.251*sin(pi*t)**.64,.228*sin(pi*t)**.57,.221*sin(pi*t*.86)**.49][index]+.012
            if index==3 and k in [10,11]: w*=.8
            if index==2 and k in [5,8]: w*=.61
            ring=[]
            for j in range(14):
                q=j*tau/14
                curl=[-.12*sin(4*t)+.19*t*t,.23*t*t,.25*t*t,.23*sin(t*3)][index]
                ring.append(point(x+w*cos(q),t,curl+.17*w*sin(q)-.23*w*cos(q)**2))
            if prev: link(prev,ring)
            else: faces.append(tuple(ring))
            prev=ring
        faces.append(tuple(prev[::-1]))
        finish(['LotusCup','LaurelLeaf','FlightPlume','VeilVane'][index],True)
    for strand in range(3):
        path=[]
        for j in range(20):
            t=j/19
            a=t*tau*1.43+strand*tau/3
            path.append((.088*cos(a),t,.089*sin(a),.061,.054))
        sweep(path,7,.09)
    finish('VineCable',True)

def wind():
    for mode in range(2):
        last=None
        for j in range(11):
            t=j/10
            x=.109*sin(pi*t)
            depth=.09*sin(pi*t)
            w=.056+.111*sin(t*2.32)+.096*t
            ring=[]
            for u in [-1,-.91,-.43,0,.56,.94,1]:
                z=depth+.122*(1-u*u)*sin(t*pi)+.14*t*u
                ring.append(point(x+u*w,t-.04*t*abs(u),z))
            if last and mode==0:
                for k in range(6):
                    faces.append((last[k],last[k+1],ring[k+1],ring[k]))
            last=ring
        if mode==0: finish('SkySail',True)
        else:
            verts.clear()
            for side in [-1,1]:
                path=[]
                for j in range(11):
                    t=j/10
                    w=.056+.111*sin(t*2.32)+.096*t
                    path.append((.109*sin(pi*t)+side*w,.96*t,.09*sin(pi*t)+.14*t*side,.017,.019))
                sweep(path,7)
            finish('SailWire',True)
    for j in range(8):
        a=j*tau/8.
        w=.114 if j%2==0 else .082
        h=.97 if j%2==0 else .74
        path=[(x*cos(a),x*sin(a),z,r,r) for x,z,r in [(.0,0,.106),(.34,.0,w),(.47,.024,w*1.51),(.65*h,.016,w), (h,0,.013)]]
        sweep(path,5,.1)
    finish('Windrose')
context=bpy.context
if context.mode!='OBJECT': raise RuntimeError('Object mode required')
old=list(context.selected_objects)
active=context.view_layer.objects.active
objects,meshes,verts,faces=[],[],[],[]
try:
    for item in old: item.select_set(False)
    tower()
    garden()
    wind()
    context.view_layer.objects.active=objects[0]
    context.view_layer.update()
    print(bpy.ops.export_scene.gltf(filepath=output_path,use_selection=True,export_skins=False,
        export_animations=False,export_yup=True))
finally:
    for item in objects: bpy.data.objects.remove(item,do_unlink=True)
    for mesh in meshes: bpy.data.meshes.remove(mesh)
    for item in old: item.select_set(True)
    context.view_layer.objects.active=active
