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
    'BellMask': '191931', 'BellBoot': '20234b', 'BellCoat': '263f81',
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
    # A continuous turned shell with a gilded bevel around the recessed face.
    rings = [
        (-.498,.041,.043,.016,'BellIvory'),(-.468,.18,.182,.012,'BellIvory'),
        (-.402,.315,.287,.008,'BellIvory'),(-.26,.447,.406,.013,'BellIvory'),
        (-.11,.514,.46,.012,'BellIvory'),(.042,.525,.465,.004,'BellIvory'),
        (.183,.508,.443,-.004,'BellIvory'),(.297,.473,.395,-.011,'BellIvory'),
        (.331,.436,.353,-.018,'BellIvory'),(.335,.420,.343,-.019,'BellGold'),
        (.332,.408,.328,-.019,'BellShadow'),(.313,.397,.319,-.019,'BellShadow'),
        (.331,.389,.310,-.019,'BellMask'),(.395,.338,.258,-.019,'BellMask'),
        (.456,.232,.188,-.019,'BellMask'),(.484,.126,.092,-.019,'BellMask'),
        (.495,.025,.018,-.019,'BellMask')]
    def shell(z,a,out=0):
        # A point on the finished hood, for whatever is sewn onto it.
        for p,q in zip(rings,rings[1:9]):
            if p[0]<=z<=q[0]:
                k=(z-p[0])/(q[0]-p[0]); rx,ry,dy=[p[n]+(q[n]-p[n])*k for n in (1,2,3)]
                s=sin(a); return (rx*cos(a)*(1.0-.15*s-.05*s*s)*(1+out),1.2+dy+ry*(1+out)*(s*1.03+.03),z)
    # Seams: a raised welt over the crown, thread either side, and two darts.
    welt=[shell(-.40+.68*k/22,pi/2,.016) for k in range(23)]
    rod(welt,.013,'BellIvory','Head')
    for k in range(17):
        z=-.385+.64*k/16
        for lean in (-.075,.075): thread(shell(z-.012,pi/2+lean,.013),shell(z+.012,pi/2+lean,.013),'BellGold','Head')
    for side in (-1,1):
        for k in range(15):
            z=-.30+.56*k/14; a=pi/2+side*(1.28+.16*sin(3*z))
            thread(shell(z-.013,a,.013),shell(z+.013,a,.013),'BellGold','Head')
    # Rivets round the brass rim of the mask.
    for k in range(20):
        a=tau*(k+.5)/20; s=sin(a)
        bead((.424*cos(a)*(1.0-.15*s-.05*s*s),1.181+.347*(s*1.03+.03),.338),(.012,.012,.010),'BellGold','Head',8)
    prev = None
    for j,(z,rx,ry,dy,mat) in enumerate(rings):
        loop=[]
        for i in range(48):
            a = i*tau/48
            s = sin(a)
            ridge = max(0,s)**14 * max(0,1-abs(j-9)/5)*.045
            # Broad at the cheek, narrow at the crown: a mask more than a ball.
            loop.append(v((rx*cos(a)*(1.0-.15*s-.05*s*s),1.2+dy+ry*(s*1.03+.03)-ridge,z),'Head'))
        if prev is None:
            face(loop[::-1],mat)
        else: band(prev,loop,mat)
        prev = loop
    face(prev,'BellMask')
    jewel(0,1.504,.348,.069,.081,'BellGold','Head')
    jewel(0,1.503,.385,.027,.041,'BellStitch','Head')
    # The eight points of the brass compass on the back of the hood.
    if person=='dally':
        # A moon that is not quite up yet, in place of the compass.
        rim=[(.125*cos(t),.125*sin(t)) for t in [pi*(.62+1.36*i/14) for i in range(15)]]
        inner=[(.052+.098*cos(t),.03+.098*sin(t)) for t in [pi*(.62+1.36*i/14) for i in range(15)]]
        for p,q in zip(zip(rim,inner),zip(rim[1:],inner[1:])):
            ids=[v((x,1.245+y,-.516+.74*(x*x+y*y)),'Head') for x,y in (p[0],q[0],q[1],p[1])]
            face(ids[::-1],'BellGold')
    for j in range(8 if person=='spirit' else 0):
        a=tau*j/8
        radial=.175 if j%2==0 else .125
        shape=[(.072,a-.29),(radial,a),(.072,a+.29),(.048,a)]
        ids=[v((r*cos(t),1.245+r*sin(t),-.51+.74*r*r),'Head') for r,t in shape]
        face(ids[::-1],'BellShadow')
    if person=='spirit': jewel(0,1.245,-.511,.068,.089,'BellGold','Head')
    # Inset compass dial around the back emblem.
    for r in [.187,.207]:
        path=[(r*cos(tau*i/48),1.232+r*sin(tau*i/48),-.499+.777*r*r-.018*cos(tau*i/48)**2)
              for i in range(49)]
        piping(path,.007 if r>.2 else .009,'BellGold','Head')
    for s in (-1,1):
        for j in range(3):
            a=j*.084
            bead((s*(.254+a*.68),1.285-a*.77,-.438+a*.322),(.018-j*.002,.018-j*.002,.019),'BellGold','Head',8)
    for j in range(3):
        bead((0,1.109-.052*j,-.49+.019*j),(.022,.022,.023),'BellGold','Head',8)

@sewn
def rod(path,radius,mat,joint,sides=8):
    """A round cord through any path in space."""
    pts=[Vector(p) for p in path]; old=None
    for i,p in enumerate(pts):
        way=(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized()
        u=way.cross(Vector((0,1,0)) if abs(way.y)<.9 else Vector((1,0,0))).normalized(); w=way.cross(u)
        thin=radius*(.35 if i in (0,len(pts)-1) else 1.0)
        ring=[v(tuple(p+u*cos(k*tau/sides)*thin+w*sin(k*tau/sides)*thin),joint) for k in range(sides)]
        if old: band(old,ring,mat)
        else: face(ring[::-1],mat)
        old=ring
    face(old,mat)

def thread(a,b,mat,joint):
    a,b=Vector(a),Vector(b); way=b-a
    rod([a,a+way*.25,a+way*.75,b],.0058,mat,joint,4)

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
    loft([(.196,.425,.392,0,-.062,'BellLining',.092),
          (.212,.443,.409,0,-.058,'BellGold',.093),
          (.234,.442,.407,0,-.055,'BellGold',.090),
          (.262,.428,.398,0,-.05,'BellCoat',.076),
          (.37,.377,.35,0,-.03,'BellCoat',.042),
          (.546,.307,.309,0,0,'BellCoat',.008),
          (.662,.31,.286,0,0,'BellCoat'),
          (.729,.344,.307,0,0,'BellCoat'),
          (.786,.295,.273,0,0,'BellCoat')], 'Hem',64)
    # The hem is embroidered: a running stitch, and a small star on each fold.
    def cloth(y,a,out=0):
        k=(y-.262)/(.37-.262); mixed=lambda p,q:p+(q-p)*k
        hem=mixed(.076,.042); f=1+hem*.42*cos(8*a)+out
        return (mixed(.428,.377)*f*cos(a),y-hem*(.74*cos(8*a)-.55*sin(a)),mixed(-.05,-.03)+mixed(.398,.35)*f*sin(a))
    for i in range(72):
        a=tau*i/72
        for y in (.272,.352): thread(cloth(y,a-.022,.012),cloth(y,a+.022,.012),'BellStitch' if y<.3 else 'BellGold',hem_share(.80 if y<.3 else .52,a))
    for i in range(16):
        a=tau*(i+.5)/16
        for lean,rise in ((.05,0),(0,.026)):
            thread(cloth(.312-rise,a-lean,.013),cloth(.312+rise,a+lean,.013),'BellGold',hem_share(.66,a))
    # Asymmetric rolled scarf collar
    prev=None
    for height,rx,rz,material in [(.713,.305,.3,'BellPlum'),(.735,.393,.373,'BellPlum'),
            (.76,.431,.391,'BellScarf'),(.826,.45,.421,'BellScarf'),
            (.865,.438,.4,'BellScarf'),(.879,.445,.417,'BellGold'),
            (.929,.407,.386,'BellScarf'),(.955,.34,.34,'BellScarf')]:
        ring=[]
        for j in range(36):
            a=tau*j/36
            ring.append(v((rx*cos(a),height+.038*cos(a+.6)-.029*sin(2*a),rz*sin(a)),'Body'))
        if prev: band(prev,ring,material,True)
        prev=ring
    # The scarf is knitted, so its folds are ribs.
    for i in range(44):
        a=tau*i/44
        rib=[(rx*cos(a),h+.038*cos(a+.6)-.029*sin(2*a),rz*sin(a)) for h,rx,rz in ((.758,.428,.389),(.79,.446,.411),(.826,.455,.426),(.862,.443,.405))]
        rod(rib,.0125,'BellScarf','Body',5)
    for side in [-1,1]:
        jewel(0,.60,side*.306,.112,.129,'BellGold','Body')
        jewel(0,.60,side*.344,.054,.063,'BellStitch','Body')
        for i in range(3):
            bead((side*.106,.478-i*.062,.303+i*.006),(.015,.015,.017),'BellGold',{'Body':.8,'HemFront':.2},8)
        # A leaf-shaped lapel either side of the brooch and twin gold seams.
        path=[(side*(.025+.173*t),.577+.107*t*t,.319-.076*t*t) for t in [j/9 for j in range(10)]]
        piping(path,.009,'BellGold','Body')
        path=[(side*(.15+.04*t),.528-.148*t,.281+.014*t) for t in [j/8 for j in range(9)]]
        piping(path,.005,'BellShadow',{'Body':.64,'HemFront':.36})

def ear(side,joint):
    # Curved shell. Front panelling and contrasting inset share edge loops.
    prev=None
    rows=[(-.045,.085,.075,.01),(.065,.127,.102,.006),(.121,.147,.115,.0),
          (.161,.15,.123,-.005),(.249,.158,.118,-.014),(.356,.143,.101,-.047),
          (.46,.106,.076,-.094),(.565,.058,.048,-.166),(.666,.005,.008,-.236)]
    for j,(y,w,d,z) in enumerate(rows):
        ids=[]
        for k in range(24):
            a = k*tau/24
            dent = max(0,sin(a))**3*(.062 if j in (4,5,6) else .017)
            tip = [.0,.0,.0,.0,.07,.52,.92,1.,1.][j]
            ids.append(v((side*(.25+.13*y*y)+w*.9*cos(a),1.45+y,z+d*sin(a)-dent),
                         {joint:1-tip,joint+'Tip':tip}))
        if prev is not None:
            for k in range(24):
                n=(k+1)%24
                tint='BellIvory'
                if j==3: tint='BellGold'
                if 4<=j<=7 and abs(k-5.5)<(2.5 if j==7 else 3.5): tint='BellScarf'
                if 4<=j<=6 and abs(k-17.5)<1.1: tint='BellScarf'
                face((prev[k],ids[k],ids[n],prev[n]),tint)
        else: face(ids,'BellIvory')
        prev=ids
    face(prev[::-1],'BellIvory')
    bead((side*.355,1.59,-.081),(.04,.049,.046),'BellGold',joint,10)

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
          (.553,.103,.105,.350*side,.043,'BellSleeve'),
          (.607,.115,.113,.34*side,.041,'BellSleeve'),
          (.655,.128,.12,.324*side,.037,'BellSleeve'),
          (.731,.093,.083,.305*side,.031,'BellSleeve'),
          (.745,.054,.043,.282*side,.022,'BellSleeve')],sleeve,20)
    bead((side*.365,.38,.069),(.094,.11,.111),'BellBoot',hand)
    bead((side*.31,.407,.149),(.047,.064,.052),'BellBoot',hand)
    jewel(side*.36,.47,.163,.021,.032,'BellStitch',elbow)
    # Fingers, a quilted shoulder and its brass edge.
    for i in range(3):
        bead((side*(.328+.037*i),.318+.006*abs(i-1),.112-.016*i),(.026,.052,.034),'BellBoot',hand,10)
    loft([(.700,.139,.121,.318*side,.034,'BellGold'),(.712,.143,.126,.316*side,.034,'BellGold'),
          (.722,.134,.118,.313*side,.033,'BellPlum'),(.752,.112,.099,.300*side,.03,'BellPlum'),
          (.774,.066,.060,.284*side,.026,'BellPlum'),(.781,.018,.016,.274*side,.024,'BellPlum')],arm,20)
    bead((side*.292,.783,.026),(.022,.016,.022),'BellGold',arm,10)
    for i in range(14):
        a=tau*i/14
        thread((side*.355+.117*cos(a-.09),.533,.045+.119*sin(a-.09)),(side*.355+.117*cos(a+.09),.533,.045+.119*sin(a+.09)),'BellStitch',elbow)
    boot_weights = [boot]*4+[{boot:.82,shin:.18},{boot:.26,shin:.74},shin,shin,
                    {shin:.86,leg:.14},{shin:.28,leg:.72},leg,leg]
    loft([(.006,.093,.136,.155*side,.045,'BellLining'),
          (.022,.113,.166,.155*side,.047,'BellShadow'),
          (.037,.118,.172,.155*side,.048,'BellShadow'),
          (.071,.121,.178,.155*side,.053,'BellBoot'),
          (.107,.112,.164,.155*side,.043,'BellBoot'),
          (.134,.102,.126,.155*side,.021,'BellBoot'),
          (.159,.099,.109,.155*side,.003,'BellBoot'),
          (.174,.101,.108,.155*side,0,'BellGold'),
          (.189,.104,.109,.155*side,0,'BellGold'),
          (.234,.098,.095,.155*side,0,'BellBoot'),
          (.297,.093,.095,.155*side,0,'BellBoot'),
          (.365,.086,.083,.155*side,0,'BellBoot')],boot_weights,20)
    # A strap with its buckle, a brass toe and laces.
    loft([(.244,.099,.097,.155*side,0,'BellShadow'),(.250,.106,.105,.155*side,0,'BellShadow'),
          (.272,.105,.105,.155*side,0,'BellShadow'),(.278,.097,.096,.155*side,0,'BellShadow')],shin,20)
    jewel(.155*side,.261,.106,.026,.026,'BellGold',shin)
    bead((.155*side,.064,.186),(.078,.040,.048),'BellGold',boot,14)
    for i in range(3):
        y,z=.112+.018*i,.158-.026*i
        thread((.155*side-.036,y+.004,z-.008),(.155*side+.036,y-.004,z+.002),'BellStitch',boot)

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
                if k in (0,5,6,11): material='BellGold'
                if i in (23,25): material='BellStitch'
                face((prev[k],loop[k],loop[n],prev[n]),material)
        else: face(loop,'BellScarf')
        prev=loop
    face(prev[::-1],'BellGold')

def lop(side,joint):
    # Up, over, and down past the cheek, with a soft round end.
    path=[(.22,1.41,.075,.07,0),(.30,1.54,.105,.085,0),(.42,1.625,.115,.085,0),(.56,1.61,.122,.078,.25),
          (.665,1.49,.140,.070,.8),(.715,1.32,.158,.064,1),(.728,1.15,.165,.060,1),(.722,1.00,.140,.052,1),(.712,.915,.075,.036,1),(.708,.885,.012,.010,1)]
    prev=None
    for j,(x,y,w,d,tip) in enumerate(path):
        a,b=path[max(0,j-1)],path[min(len(path)-1,j+1)]
        tx,ty=side*(b[0]-a[0]),b[1]-a[1]; n=(tx*tx+ty*ty)**.5; tx/=n; ty/=n
        ids=[]
        for k in range(24):
            t=k*tau/24
            dent=max(0,side*0+sin(t))**3*(.034 if 4<=j<=7 else .008)
            ids.append(v((side*x+ty*w*.9*cos(t),y-tx*w*.9*cos(t),-.03+.035*(j/9)+d*sin(t)-dent),{joint:1-tip,joint+'Tip':tip}))
        if prev is not None:
            for k in range(24):
                n=(k+1)%24; tint='BellIvory'
                if j==3: tint='BellGold'
                if 5<=j<=8 and abs(k-5.5)<(2.5 if j==8 else 3.5): tint='BellScarf'
                face((prev[k],ids[k],ids[n],prev[n]),tint)
        else: face(ids,'BellIvory')
        prev=ids
    face(prev[::-1],'BellIvory')
    # One ear has been sewn back on at some point.
    if side>0:
        for k in range(4): thread((.60+.035*k,1.33-.012*k,.062),(.615+.035*k,1.27-.012*k,.062),'BellStitch',joint+'Tip')
    bead((side*.735,.985,.03),(.036,.044,.036),'BellGold',joint+'Tip',10)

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
