"""Build the Bellwake spirit in Blender 5.3. Set output_path to a GLB path.
Only temporary objects created by this script are exported and removed.
Set person to "dally" for the second player, whose ears hang.
Lengths and named pivots match game/spirit.gd. Author in X right, Y up, Z front.
"""
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from math import sin, cos, pi, tau

person = globals().get('person','spirit')
palette = {
    'BellIvory': 'ffe9c9', 'BellShadow': 'b66047', 'BellGold': 'ffc451',
    'BellMask': '24306b', 'BellBoot': '20234b', 'BellCoat': '263f81',
    'BellScarf': 'ff7848', 'BellStitch': 'fff1aa', 'BellSleeve': '34548f',
    'BellPlum': '603154', 'BellLining': '172b59'
}
verts, faces, colors, influences = [], [], [], []
# Faces of thread, cord and rivets: fine enough already, so never rounded again.
trim = set()
bones = {}
# The head is modelled at full size, then drawn in towards the collar.
HEAD, NECK = .84, 1.0

def drawn(p):
    return (p[0]*HEAD,NECK+(p[1]-NECK)*HEAD,p[2]*HEAD)

def xyz(p):
    return (p[0], -p[2], p[1])

def v(p, weights):
    if (weights if isinstance(weights,str) else next(iter(weights))).startswith(('Head','Ear')): p = drawn(p)
    verts.append(xyz(p))
    influences.append({weights:1.0} if isinstance(weights,str) else weights)
    return len(verts)-1

def face(ids, material):
    faces.append(tuple(ids))
    colors.append(material)

def band(a,b,material,reverse=False):
    for i in range(len(a)):
        n = (i+1)%len(a)
        ids = (a[i],a[n],b[n],b[i])
        face(ids[::-1] if reverse else ids,material)

def sewn(make):
    def wrapped(*a,**k):
        first=len(faces); make(*a,**k); trim.update(range(first,len(faces)))
    return wrapped

def loft(rows,weight,segments=24,phase=0):
    # y, half width, half depth, x and z offsets, upper band's material, optional hem amplitude
    prev = None
    for j,row in enumerate(rows):
        y,rx,rz,x,z,mat = row[:6]
        hem = row[6] if len(row)>6 else 0
        loop = []
        for i in range(segments):
            a = tau*i/segments+phase
            fluting = 1 + hem*.42*cos(8*a)
            point = (x+rx*fluting*cos(a),y-hem*(.74*cos(8*a)-.55*sin(a)),z+rz*fluting*sin(a))
            weights = weight[j] if isinstance(weight,list) else weight
            if weights=='Hem': weights = hem_weight(j,a)
            loop.append(v(point,weights))
        if prev is None:
            face(loop,mat)
        else:
            band(prev,loop,mat,True)
        prev = loop
    face(prev[::-1],mat)

@sewn
def bead(at, size, mat, joint, segments=12):
    x,y,z = at
    rx,ry,rz = size
    rows = []
    steps = 5 if max(size)<.02 else 9
    for j in range(steps):
        t = (j/(steps-1.0)-.5)*3.04
        rows.append((y+ry*sin(t),rx*cos(t),rz*cos(t),x,z,mat))
    loft(rows,joint,segments)

@sewn
def jewel(x,y,z,w,h,mat,joint):
    ids = [v(q,joint) for q in [(x+w,y,z),(x,y+h,z),(x-w,y,z),(x,y-h,z)]]
    tip = v((x,y,z+(.036 if z>0 else -.036)),joint)
    for k in range(4):
        tri = (ids[k],ids[(k+1)%4],tip)
        face(tri if z>0 else tri[::-1],mat)

def hood():
    # One smooth shell, a slim brass line, and a visor that swells out of it
    # like the glass of a lamp. Nothing is sewn or riveted on.
    rings = [
        (-.508,.030,.032,.016,'BellIvory'),(-.488,.150,.150,.014,'BellIvory'),
        (-.425,.300,.284,.010,'BellIvory'),(-.30,.436,.404,.010,'BellIvory'),
        (-.13,.517,.470,.008,'BellIvory'),(.05,.531,.478,.002,'BellIvory'),
        (.19,.505,.450,-.004,'BellIvory'),(.295,.452,.396,-.014,'BellIvory'),
        (.352,.394,.335,-.026,'BellIvory'),(.366,.374,.314,-.030,'BellGold'),
        (.372,.360,.300,-.031,'BellGold'),(.366,.350,.290,-.032,'BellMask'),
        (.398,.330,.271,-.032,'BellMask'),(.440,.276,.224,-.032,'BellMask'),
        (.470,.200,.160,-.032,'BellMask'),(.487,.105,.082,-.032,'BellMask'),
        (.492,.020,.016,-.032,'BellMask')]
    prev = None
    for j,(z,rx,ry,dy,mat) in enumerate(rings):
        loop=[]
        soft=max(0,min(1,(j-7)/3)) # the visor is squarer than the shell around it
        for i in range(48):
            a=i*tau/48; c,s=cos(a),sin(a); n=2.0+.75*soft
            k=(abs(c)**n+abs(s)**n)**(-1/n)
            loop.append(v((rx*k*c*(1.0-.07*s),1.2+dy+ry*k*s,z),'Head'))
        if prev is None: face(loop[::-1],mat)
        else: band(prev,loop,mat)
        prev=loop
    face(prev,'BellMask')
    seal()

@sewn
def seal():
    # One mark on the back of the hood, laid flat on the shell.
    def on(x,y):
        r2=x*x+(y+.03)**2; return v((x,1.246+y,-.522+.80*r2),'Head')
    def strip(outer,inner,way=1):
        for p,q,r,s in zip(outer,outer[1:],inner[1:],inner): face([on(*k) for k in (p,s,r,q)][::way],'BellGold')
    turn=lambda cx,cy,r,a,b,n:[(cx+r*cos(a+(b-a)*i/n),cy+r*sin(a+(b-a)*i/n)) for i in range(n+1)]
    if person=='dally':
        # A moon that is not quite up yet.
        strip(turn(0,0,.115,pi*.62,pi*1.98,24),turn(.045,.028,.088,pi*.66,pi*1.94,24))
    else:
        # A dial with one hand.
        strip(turn(0,0,.128,0,tau,48),turn(0,0,.106,0,tau,48))
        strip([(-.012,-.012),(-.010,.03),(-.009,.078)],[(.012,-.012),(.010,.03),(.009,.078)],-1)

def hem_weight(j,angle):
    return hem_share((.93,.93,.92,.82,.47,.12,.0,.0,.0)[j],angle)

def hem_share(amount,angle):
    x,z = cos(angle),sin(angle)
    side = amount * x*x
    return {'Body':1-amount, 'HemRight' if x>0 else 'HemLeft':side,
            'HemFront' if z>0 else 'HemBack':amount-side}

@sewn
def piping(knots,radius,mat,joint):
    """Embroidery and raised wire on the coat and compass."""
    old=None
    for i,p in enumerate(knots):
        left=knots[max(0,i-1)]
        right=knots[min(i+1,len(knots)-1)]
        x,y=right[1]-left[1], left[0]-right[0]
        mag=max(.0001,(x*x+y*y)**.5)
        ring=[]
        for k in range(6):
            a=k*tau/6
            w=cos(a)*radius/mag
            ring.append(v((p[0]+x*w,p[1]+y*w,p[2]+radius*sin(a)),joint))
        if old: band(old,ring,mat,True)
        old=ring

def dress():
    # A bell of plain cloth with one bright line round the hem.
    loft([(.205,.400,.372,0,-.05,'BellLining',.040),
          (.214,.430,.400,0,-.05,'BellGold',.040),
          (.236,.434,.404,0,-.05,'BellGold',.039),
          (.256,.428,.398,0,-.048,'BellCoat',.037),
          (.37,.388,.362,0,-.03,'BellCoat',.022),
          (.546,.326,.318,0,-.006,'BellCoat',.004),
          (.662,.306,.290,0,0,'BellCoat'),
          (.729,.300,.280,0,0,'BellCoat'),
          (.786,.280,.262,0,0,'BellCoat')], 'Hem',64)
    # A thick soft scarf, wound once.
    prev=None
    for height,rx,rz,material in [(.700,.270,.262,'BellPlum'),(.712,.352,.334,'BellScarf'),
            (.752,.420,.392,'BellScarf'),(.806,.448,.418,'BellScarf'),
            (.862,.436,.406,'BellScarf'),(.908,.392,.368,'BellScarf'),
            (.934,.320,.310,'BellScarf')]:
        ring=[]
        for j in range(36):
            a=tau*j/36
            ring.append(v((rx*cos(a),height+.026*cos(a+.6)-.014*sin(2*a),rz*sin(a)),'Body'))
        if prev: band(prev,ring,material,True)
        prev=ring
    # The one brooch.
    bead((0,.612,.306),(.062,.062,.030),'BellGold','Body',24)
    bead((0,.612,.330),(.034,.034,.018),'BellStitch','Body',20)

def shell(rows,across,joint,inlay,flip=False):
    """A soft tube through the rows, and a clean-edged inlay laid on its front."""
    def at(j,a):
        # Smooth between rows, so that the inlay can be cut anywhere.
        i=min(len(rows)-2,int(j)); f=j-i
        near=[across(max(0,min(len(rows)-1,i+k)),a) for k in (-1,0,1,2)]
        p=tuple(.5*(2*n+(o-m)*f+(2*m-5*n+4*o-q)*f*f+(3*n-m-3*o+q)*f**3) for m,n,o,q in zip(*near))
        return p,rows[i][-1]+(rows[i+1][-1]-rows[i][-1])*f
    prev=None
    for j in range(2*len(rows)-1):
        ids=[]
        for k in range(24):
            p,tip=at(j/2,k*tau/24); ids.append(v(p,{joint:1-tip,joint+'Tip':tip}))
        if prev is None: face(ids if flip else ids[::-1],'BellIvory')
        else: band(prev,ids,'BellIvory',not flip)
        prev=ids
    face(prev[::-1] if flip else prev,'BellIvory')
    lay(at,joint,*inlay)

@sewn
def lay(at,joint,low,high,wide):
    prev=None
    for i in range(33):
        t=i/32; j=low+(high-low)*t; half=wide*max(.004,sin(pi*t**.8))**.62
        ids=[]
        for k in range(9):
            a=pi/2+half*(1-k/4); p,tip=at(j,a); c,_=at(j,-pi/2)
            n=[x-y for x,y in zip(p,c)]; l=sum(x*x for x in n)**.5; lift=.012 if 0<k<8 and 0<i<32 else -.004
            ids.append(v(tuple(x+y/l*lift for x,y in zip(p,n)),{joint:1-tip,joint+'Tip':tip}))
        if prev:
            for k in range(8): face((prev[k],prev[k+1],ids[k+1],ids[k]),'BellScarf')
        prev=ids

def ear(side,joint):
    # A smooth leaf with a soft hollow down the front and a round tip.
    # height, half width, half depth, z, hollow, how much of it is the tip's
    rows=[(-.06,.100,.086,.01,0,0),(.03,.128,.104,.006,.01,0),(.12,.146,.112,.0,.034,0),
          (.22,.150,.110,-.012,.052,.02),(.33,.140,.098,-.036,.056,.12),(.44,.116,.080,-.074,.044,.52),
          (.54,.082,.058,-.120,.022,.92),(.615,.046,.036,-.162,0,1),(.648,.010,.010,-.182,0,1)]
    def across(j,a):
        y,w,d,z,dent,_=rows[j]
        return side*(.25+.13*y*y)+w*.9*cos(a),1.45+y,z+d*sin(a)-dent*max(0,sin(a))**2
    shell(rows,across,joint,(2.1,6.7,.98))

def limb(side,arm,leg):
    hand, elbow = arm+'Wrist', arm+'Elbow'
    shin, boot = leg+'Knee',leg+'Ankle'
    sleeve = [{hand:.38,elbow:.62}]+[elbow]*4+[{elbow:.86,arm:.14},{elbow:.44,arm:.56},
              {elbow:.085,arm:.915},arm,arm,{arm:.78,'Body':.22}]
    loft([(.409,.065,.067,.363*side,.056,'BellBoot'),
          (.437,.097,.093,.361*side,.053,'BellBoot'),
          (.449,.113,.113,.36*side,.05,'BellGold'),
          (.47,.117,.118,.359*side,.048,'BellGold'),
          (.498,.112,.114,.358*side,.046,'BellSleeve'),
          (.521,.113,.115,.355*side,.045,'BellSleeve'),
          (.553,.113,.113,.350*side,.043,'BellSleeve'),
          (.607,.115,.113,.34*side,.041,'BellSleeve'),
          (.655,.122,.115,.324*side,.037,'BellSleeve'),
          (.731,.093,.083,.305*side,.031,'BellSleeve'),
          (.745,.054,.043,.282*side,.022,'BellSleeve')],sleeve,20)
    # A mitten: a round palm and a thumb.
    bead((side*.364,.372,.066),(.100,.112,.112),'BellBoot',hand,20)
    bead((side*.300,.392,.138),(.044,.056,.048),'BellBoot',hand,16)
    boot_weights = [boot]*4+[{boot:.82,shin:.18},{boot:.26,shin:.74},shin,shin,
                    {shin:.86,leg:.14},{shin:.28,leg:.72},leg,leg]
    loft([(.006,.093,.136,.155*side,.045,'BellLining'),
          (.022,.113,.166,.155*side,.047,'BellBoot'),
          (.037,.120,.175,.155*side,.048,'BellBoot'),
          (.071,.121,.178,.155*side,.053,'BellBoot'),
          (.107,.112,.164,.155*side,.043,'BellBoot'),
          (.134,.102,.126,.155*side,.021,'BellBoot'),
          (.159,.099,.109,.155*side,.003,'BellBoot'),
          (.174,.101,.106,.155*side,0,'BellBoot'),
          (.189,.102,.104,.155*side,0,'BellBoot'),
          (.234,.098,.095,.155*side,0,'BellBoot'),
          (.297,.093,.095,.155*side,0,'BellBoot'),
          (.365,.086,.083,.155*side,0,'BellBoot')],boot_weights,20)

def sash(side,key):
    names = ['Ribbon'+key+str(i) for i in range(7)]
    # A continuous rounded ribbon, two influences per row, inlaid bright hem.
    prev=None
    for i in range(30):
        t = i/29
        z = t*1.21
        w = (.082+.025*sin(pi*t)-.012*t)*max(.04,min(1,(1-t)*8))
        index=min(6,max(0,z/.173-.5))
        a = int(index)
        weight = {names[a]:1.0-(index-a)}
        if a<6: weight[names[a+1]] = index-a
        loop=[]
        for k in range(12):
            angle=k*tau/12
            x=cos(angle)
            loop.append(v((side*.101+w*x,.825+.019*sin(angle)-.013*x*x,-.32-z),weight))
        if prev:
            for k in range(12):
                n=(k+1)%12
                material='BellScarf'
                if i>=26: material='BellGold'
                face((prev[k],loop[k],loop[n],prev[n]),material)
        else: face(loop,'BellScarf')
        prev=loop
    face(prev[::-1],'BellGold')

def lop(side,joint):
    # Up, over, and down past the cheek, with a soft round end.
    rows=[(.22,1.41,.075,.07,0),(.30,1.54,.105,.085,0),(.42,1.625,.115,.085,0),(.56,1.61,.122,.078,.25),
          (.665,1.49,.140,.070,.8),(.715,1.32,.158,.064,1),(.728,1.15,.165,.060,1),(.722,1.00,.140,.052,1),(.712,.915,.075,.036,1),(.708,.885,.012,.010,1)]
    def across(j,a):
        x,y,w,d,_=rows[j]; p,q=rows[max(0,j-1)],rows[min(len(rows)-1,j+1)]
        tx,ty=side*(q[0]-p[0]),q[1]-p[1]; n=(tx*tx+ty*ty)**.5; tx/=n; ty/=n
        dent=max(0,sin(a))**3*(.034 if 4<=j<=7 else .008)
        return side*x+ty*w*.9*cos(a),y-tx*w*.9*cos(a),-.03+.035*(j/9)+d*sin(a)-dent
    shell(rows,across,joint,(4.2,8.2,1.02))

def geometry():
    bones['Body']=(None,(0,0,0),.7)
    bones['Head']=('Body',drawn((0,1.2,0)),.4)
    hood()
    dress()
    for label,x,z in [('Left',-.22,0),('Right',.22,0),('Front',0,.21),('Back',0,-.21)]:
        bones['Hem'+label]=('Body',(x,.513,z),.223)
    for side,key in [(-1,'Left'),(1,'Right')]:
        bones['Ear'+key]=('Head',drawn((side*.25,1.46,0)),.42)
        bones['Arm'+key]=('Body',(side*.293,.705,.035),.28)
        bones['Ear'+key+'Tip']=('Ear'+key,drawn((side*.293,1.798,-.044) if person=='spirit' else (side*.60,1.57,-.02)),.23)
        bones['Arm'+key+'Elbow']=('Arm'+key,(side*.35,.555,.043),.117)
        bones['Arm'+key+'Wrist']=('Arm'+key+'Elbow',(side*.362,.44,.053),.075)
        bones['Leg'+key]=(None,(side*.155,.366,0),.135)
        bones['Leg'+key+'Knee']=('Leg'+key,(side*.155,.231,0),.116)
        bones['Leg'+key+'Ankle']=('Leg'+key+'Knee',(side*.155,.115,0),.103)
        (ear if person=='spirit' else lop)(side,'Ear'+key)
        limb(side,'Arm'+key,'Leg'+key)
        prior = 'Body'
        for i in range(7):
            name = 'Ribbon'+key+str(i)
            bones[name]=(prior,(side*.101,.825,-.32-.173*i),.114)
            prior=name
        sash(side,key)

def export_character(path):
    geometry()
    context = bpy.context
    if context.mode!='OBJECT': raise RuntimeError('Return to object mode before building.')
    original = list(context.selected_objects)
    active = context.view_layer.objects.active
    mesh = bpy.data.meshes.new('BellwakeWeave')
    arm = bpy.data.armatures.new('BellwakeControls')
    skin = bpy.data.objects.new('SpiritSkin',mesh)
    rig = bpy.data.objects.new('SpiritRig',arm)
    layer = context.view_layer
    created = []
    modes = [e.identifier for e in bpy.ops.object.mode_set.get_rna_type().properties['mode'].enum_items]
    edit = next(m for m in modes if m=='EDIT')
    obj = next(m for m in modes if m=='OBJECT')
    try:
        for old in original: old.select_set(False)
        context.scene.collection.objects.link(rig)
        context.scene.collection.objects.link(skin)
        rig.select_set(True)
        layer.objects.active=rig
        bpy.ops.object.mode_set(mode=edit)
        for name,(parent,p,length) in bones.items():
            b=arm.edit_bones.new(name)
            b.head=xyz(p)
            b.tail=xyz((p[0],p[1]+length,p[2]))
            if parent: b.parent=arm.edit_bones[parent]
        bpy.ops.object.mode_set(mode=obj)
        for label,hexcolor in palette.items():
            material=bpy.data.materials.new(label)
            created.append(material)
            material.use_nodes=True
            shader=next(n for n in material.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
            linear=tuple((int(hexcolor[i:i+2],16)/255)**2.2 for i in (0,2,4))
            shader.inputs['Base Color'].default_value=linear+(1,)
            shader.inputs['Roughness'].default_value=.68
            mesh.materials.append(material)
        labels=list(palette)
        def dress_up(thing,shape,wanted):
            """One mesh out of the chosen faces, with its materials and weights."""
            used=sorted({k for i in wanted for k in faces[i]}); place={k:n for n,k in enumerate(used)}
            shape.from_pydata([verts[k] for k in used],[],[[place[k] for k in faces[i]] for i in wanted])
            if shape.validate(): raise RuntimeError('Invalid mesh data')
            shape.update()
            for poly,i in zip(shape.polygons,wanted):
                poly.material_index=labels.index(colors[i])
                poly.use_smooth=len(poly.vertices)==4 or i not in trim
            groups={name:thing.vertex_groups.new(name=name) for name in bones}
            for k in used:
                for name,w in influences[k].items():
                    if w>.00001: groups[name].add([place[k]],w,'REPLACE')
        if len(bones)!=36 or any(abs(sum(i.values())-1)>.0001 for i in influences):
            raise ValueError('Unexpected joint count or unnormalised vertex weight')
        extra=bpy.data.meshes.new('BellwakeTrim'); sewing=bpy.data.objects.new('SpiritTrim',extra)
        context.scene.collection.objects.link(sewing)
        for m in mesh.materials: extra.materials.append(m)
        dress_up(skin,mesh,[i for i in range(len(faces)) if i not in trim])
        dress_up(sewing,extra,sorted(trim))
        # Round the body off once more; what is sewn on is fine as it is.
        smooth=skin.modifiers.new(name='Rounded',type='SUBSURF')
        smooth.levels=smooth.render_levels=1
        for old in list(context.selected_objects): old.select_set(False)
        skin.select_set(True); layer.objects.active=skin
        bpy.ops.object.modifier_apply(modifier='Rounded')
        # Thread and rivets cast no shade of their own.
        mesh=skin.data
        tree=BVHTree.FromPolygons([w.co.copy() for w in mesh.vertices],[tuple(q.vertices) for q in mesh.polygons])
        sewing.select_set(True); bpy.ops.object.join(); bpy.data.meshes.remove(extra)
        mesh=skin.data
        # Where every point rests, and how sheltered it is, for the shader.
        rays=[]
        for k in range(40):
            up=(k+.5)/40; turn=k*2.399963; flat=(1-up*up)**.5
            rays.append(Vector((flat*cos(turn),flat*sin(turn),up)))
        shelter=[]
        for w in mesh.vertices:
            n=w.normal; spin=n.to_track_quat('Z','Y'); at=w.co+n*.004; lost=0
            for ray in rays:
                hit=tree.ray_cast(at,spin@ray,.26)
                if hit[0] is not None: lost+=(1-hit[3]/.26)*ray.z
            shelter.append(max(0,1-1.9*lost/20))
        rest=mesh.uv_layers.new(name='Rest').data; depth=mesh.uv_layers.new(name='Depth').data
        for k,l in enumerate(mesh.loops):
            c=mesh.vertices[l.vertex_index].co
            rest[k].uv=(c.x,1-c.z); depth[k].uv=(-c.y,1-shelter[l.vertex_index])
        rig.select_set(True); layer.objects.active=rig
        modkind = next(it.identifier for it in bpy.types.Modifier.bl_rna.properties['type'].enum_items if it.identifier=='ARMATURE')
        modifier=skin.modifiers.new(name='Spirit joints',type=modkind)
        modifier.object=rig
        skin.parent=rig
        skin.select_set(True)
        layer.update()
        print('Spirit',len(mesh.vertices),'vertices',len(arm.bones),'bones')
        print(bpy.ops.export_scene.gltf(filepath=path,use_selection=True,export_skins=True,export_animations=False,export_yup=True))
    finally:
        if context.mode!=obj: bpy.ops.object.mode_set(mode=obj)
        bpy.data.objects.remove(skin,do_unlink=True)
        bpy.data.objects.remove(rig,do_unlink=True)
        bpy.data.armatures.remove(arm)
        bpy.data.meshes.remove(mesh)
        for m in created:
            if m.users==0: bpy.data.materials.remove(m)
        for old in original: old.select_set(True)
        layer.objects.active=active

export_character(output_path)
