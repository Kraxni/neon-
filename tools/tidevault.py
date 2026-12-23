"""The Drowned Archive. All local coordinates use X right, Y up, Z toward
the player. In Blender object mode, set output_path to the destination GLB.
Only this script's geometry is selected for export.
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


def sheet(rows):
    for j in range(1,len(rows)):
        link(rows[j-1],rows[j],False)

def masonry():
    # A dodecagonal pavement with a slightly lifted, worn bevel.
    profile([(-.21,.95,.95),(-.14,1,1),(-.043,1,1),(0,.981,.981)],64)
    finish('TideFloor')
    # A single wedge to tile in concentric rings. Edges are inset along
    # the top surface. The slab fits into the sector +/- pi/24.
    for radius in [0.33,.625,.807,.905]:
        last=None
        for h,f in [(-.09,.009),(-.021,.009),(0,.031)]:
            ring=[]
            for r,seq in [(1-f*.23,range(5)),(radius+f*.23,range(4,-1,-1))]:
                for j in seq:
                    t=(j/2-1)*pi/24*(1-f)
                    ring.append(point(r*sin(t),h,r*cos(t)))
            if last: link(ring,last)
            else: faces.append(tuple(ring[::-1]))
            last=ring
        faces.append(tuple(last))
        finish(['TideInner','TidePaver','TideOuter','TideTrim'][[.33,.625,.807,.905].index(radius)])
    # Fluted shafts with lips shaped like the corolla of a sea anemone.
    profile([(0,.52,.52),(.027,.57,.57),(.073,.46,.46),(.118,.4,.4),
        (.16,.439,.439),(.184,.34,.34),(.76,.297,.297),(.81,.388,.388),
        (.84,.351,.351),(.953,.54,.54),(.98,.59,.59),(1,.573,.573)],24,.066)
    finish('NacrePier')
    last=None
    for j in range(25):
        t=pi*j/24
        ring=[]
        for r,z in [(1.16,.36),(1.03,.44),(.98,.28),(.93,.12),(.94,-.32),(1.18,-.32)]:
            ring.append(point(r*cos(t),r*sin(t),z))
        if last: link(last,ring)
        else: faces.append(tuple(ring))
        last=ring
    faces.append(tuple(last[::-1]))
    finish('AbyssArch')
    # Rounded foot, faceted stem and three-pronged support for an optic.
    profile([(0,.49,.49),(.09,.49,.49),(.16,.419,.419),(.29,.31,.31),
        (.52,.231,.231),(.63,.297,.297),(.82,.45,.45),(.94,.48,.48),
        (1,.42,.42)],16)
    finish('TidePlinth')
    path=[]
    for j in range(49):
        t=tau*j/48
        r=.932+.06*sin(6*t)
        path.append((r*cos(t),r*sin(t),.14*sin(3*t),.058,.062))
    sweep(path,7)
    finish('WaveRing',True)

def shells():
    # Scallop ribs spread from one hinge. Each sheet has an undulating
    # outline and convex bowl. The separate ribs catch the light.
    def scallop(v,t,over=0):
        a=v*1.198
        r=(.144+.94*t)*(1+.034*cos(10*pi*v)*t)
        x=r*sin(a)
        y=r*cos(a)+t*abs(v)*.173
        z=.383*sin(pi*t*.96)*(1-.71*v*v)+.047*cos(10*pi*v)*t+over
        return (x,y,z)
    sheet([[point(*scallop(j/30-1,t/12)) for j in range(61)] for t in range(13)])
    finish('EchoShell',True)
    for i in range(-5,6):
        sweep([(*scallop(i/5,t/12,.009),.017,.019) for t in range(13)],6)
    sweep([(*scallop(j/30-1,1),.022,.027) for j in range(61)],6)
    finish('ShellGilt',True)
    # Ammonite curls on Nemi's ear shields.
    coil=[]
    for i in range(73):
        t=i/72
        a=4.71*pi*t+.06
        r=.04+.678*t*t
        w=.011+.208*t*t
        coil.append((r*cos(a),r*sin(a),-.155*t,w,w*1.48))
    sweep(coil,11)
    finish('PearlCoil',True)
    # Hood of a small cuttlefish, flared brow and two independent side fins.
    profile([(-.38,.079,.14),(-.344,.308,.3),(-.19,.476,.406),
        (.014,.539,.47),(.192,.48,.442),(.367,.361,.338),
        (.545,.242,.264),(.681,.134,.132),(.762,.01,.01)],22)
    finish('InklingHood',True)
    path=[]
    for j in range(11):
        t=j/10
        w=.084*(1-t*.87)
        path.append((.147*sin(t*5+1),-t,.08*cos(t*4),w,w))
    sweep(path)
    finish('RibbonArm',True)
    sheet([[point(.26+.37*sin(pi*t/12)*i/5,.5-t/13,.12*sin(t/2.1)*i/5)
        for i in range(6)] for t in range(13)])
    finish('InklingFrill',True)

def animals():
    # A manta in bas-relief. Raised brow, swept wings, curled horns and tail.
    for s in [-1,1]:
        rows=[]
        for j in range(17):
            t=j/16
            line=[]
            for k in range(9):
                u=k/8.
                x=s*t*1.69
                y=.24*t*t+(.58-1.287*u)*pow(1-t*.98,1.21)+.111*cos(t*pi)*u
                z=.267*sin(pi*u)*(1-.9*t)+.13*sin(t*6)
                line.append(point(x,y,z))
            rows.append(line)
        sheet(rows)
        sweep([(s*x,y,z,r,r) for x,y,z,r in [(.276,.34,.096,.11),(.297,.59,.08,.095),
           (.321,.739,.123,.068),(.392,.812,.18,.02)]],9)
    sweep([(.273*sin(t/4)*t/19,-.51-t*.079,-.032*t/19,.076-.0036*t,.054-.0024*t)
        for t in range(19)])
    finish('FirstRay',True)
    # One sculpted schooling fish. The shader supplies traveling tail bends.
    sweep([(-.78,0,0,.022,.022),(-.55,.0,.0,.037,.073),(-.36,.015,0,.082,.151),
        (-.143,0,0,.136,.231),(.11,.014,.0,.148,.262),(.36,0,0,.079,.164),
        (.51,-.03,0,.031,.062),(.54,-.03,0,.012,.013)],11)
    for s in [-1,1]:
        sweep([(-.52,0,0,.041,.051),(-.73,.1*s,0,.055,.082),(-.932,.257*s,0,.012,.011)],7)
        sweep([(.01,.0,s*.051,.08,.08),(-.16,-.082,s*.181,.05,.064),(-.3,-.177,s*.26,.009,.009)],6)
    sweep([(.11,.188,0,.044,.028),(-.14,.27,0,.046,.06),(-.371,.31,0,.008,.011)])
    finish('ReefDart',True)

def reef():
    # Staghorn fans and ribbons of broad kelp.
    def branch(x,y,z,length,angle,depth):
        dx=sin(angle)*length
        dy=cos(angle)*length
        radius=.023+.016*depth
        sweep([(x+dx*t+.035*sin(t*3.15),y+dy*t,z+.067*sin(t*2.73),radius*(1-t*.42),radius*(1-t*.43))
            for t in [0,.32,.62,.82,1]],7)
        if depth:
            branch(x+dx,y+dy,z+.022,length*.697,angle*.49+.502,depth-1)
            branch(x+dx*.7,y+dy*.7,z+.071,length*.72,angle*.45-.69,depth-1)
    for s in [-1,0,1]: branch(0,0,0,.48-abs(s)*.11,s*.76,3)
    finish('Staghorn',True)
    for i in range(6):
        a=tau*i/6
        rows=[]
        for j in range(11):
            t=j/10
            r=t*.329+.066*sin(t*6.28)
            width=.106*(.029+sin(t*pi))
            rows.append([point(r*cos(a)+u*width*sin(a)+.061*sin(9*t),t*(1+sin(i*3.7)*.32),
                r*sin(a)-u*width*cos(a)+.062*sin(6*t+i)*u*u) for u in [-1,0,1]])
        sheet(rows)
    finish('Tidegrass',True)

context=bpy.context
if context.mode!='OBJECT': raise RuntimeError('Object mode required')
old=list(context.selected_objects)
active=context.view_layer.objects.active
objects,meshes,verts,faces=[],[],[],[]
try:
    for item in old: item.select_set(False)
    masonry()
    shells()
    animals()
    reef()
    context.view_layer.objects.active=objects[0]
    context.view_layer.update()
    print(bpy.ops.export_scene.gltf(filepath=output_path,use_selection=True,export_skins=False,
        export_animations=False,export_yup=True))
finally:
    for item in objects: bpy.data.objects.remove(item,do_unlink=True)
    for mesh in meshes: bpy.data.meshes.remove(mesh)
    for item in old: item.select_set(True)
    context.view_layer.objects.active=active
