"""The four weapons, one for each corner of the world, and the roots one of them calls.

    python arms.py [--shots folder]

Each one is held at the origin and points along +Y.
"""
import os, sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from forge import *
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../art/story')

def mirror(half): return half+[(-x,y) for x,y in reversed(half) if abs(x)>1e-4]
def curve(pts,k=5):
    # A smooth outline through the points; the last one stays a sharp tip.
    out=[]; n=len(pts); q=[Vector(p) for p in pts]
    for i in range(n-1):
        a,b,c,d=q[max(0,i-1)],q[i],q[i+1],q[min(n-1,i+2)]
        for j in range(k):
            t=j/k; v=.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3); out.append((v.x,v.y))
    return out+[tuple(q[-1])]
def grip(m,y0,y1,r,tint):
    # Cloth wound round and round, by somebody with time to spare.
    s=Sketch(); n=max(4,int((y1-y0)/.034))
    s.lathe([(r*.6,y0)]+[(r*(1.10 if i%2 else .93),y0+(y1-y0)*i/n) for i in range(n+1)]+[(r*.6,y1)],seg=18,wave=lambda a,y:1+.05*sin(a+y*70)); m.add('root',s,lambda p,n: mix(mix(tint,'0c0a10',.45),tint,.35+.65*abs(sin(p.y*92+math.atan2(p.x,p.z)))),kind='cloth')
def nz(p,k=1.0,s=0): return noise.noise(Vector((p[0]*k+s*7.3,p[1]*k+s*3.1,p[2]*k-s*5.7)))
def dark(lo='16151d',hi='57525f',s=0): return lambda p,n: mix(lo,hi,max(0,min(1,.34+.5*nz(p,6,s)+.35*nz(p,22,s)+.22*n.y)))
def bronze(): return gilt('3a342c','a2926c')
def ember(m,pts,col,glow=1.0): # a crack with something still alight in it
    s=Sketch(); s.tube(pts,6); m.add('root',s,col,glow=glow)
def edgework(m,outline,depth,body,rim,glow=.55,grow=1.0,bevel=.42):
    """A dark blade with one bright edge all the way round."""
    a=Sketch(); a.plate(outline,depth*.40,cut=True); m.add('root',a,rim,bevel=depth*.13,kind='gloss',glow=glow)
    pts=[Vector(q) for q in outline]; n=len(pts); inner=[]
    area=sum(pts[i].x*pts[(i+1)%n].y-pts[(i+1)%n].x*pts[i].y for i in range(n)); k=-1 if area<0 else 1
    for i,v in enumerate(pts): d=pts[(i+1)%n]-pts[i-1]; nrm=Vector((-d.y,d.x)).normalized()*k; inner.append(v+nrm*.021*grow)
    b=Sketch(); b.plate([(v.x,v.y) for v in inner],depth,cut=True); m.add('root',b,body,bevel=depth*bevel,kind='metal')

def last_minute():
    # The long hand of a very large clock. It was pulled off, not unscrewed.
    m=Model('WpnFire'); grip(m,-.21,.12,.036,'5b3a34')
    g=Sketch(); g.torus((0,-.265,0),.052,.014,(pi/2,0,0),seg=30); g.lathe([(0,.115),(.052,.12),(.060,.145),(.044,.175),(.030,.24),(.026,.30)],seg=20)
    # A guard like a ring with a piece gone.
    R=.150; pts=[(R*sin(a),.205+R*.72*cos(a),0,.0145 if 0<i<22 else .006) for i,a in enumerate([pi*.62+tau*.76*j/22 for j in range(23)])]; g.tube(pts,8); m.add('root',g,bronze())
    k=Sketch()
    for a in (-.9,-.45,.45,.9): k.box((R*1.02*sin(a+pi),.205-R*.74*cos(a),0),(.012,.050,.014),(0,0,a))
    m.add('root',k,bronze())
    right=curve([(.026,.27),(.034,.42),(.045,.56),(.098,.69),(.124,.80),(.108,.92),(.060,1.05),(.050,1.20),(.058,1.38),(.047,1.62),(.0,1.92)],6)
    left=[(-x,y) for x,y in reversed(curve([(.026,.27),(.034,.42),(.045,.56),(.100,.69),(.124,.80),(.106,.92),(.060,1.05),(.050,1.20),(.056,1.36),(.024,1.44),(.044,1.52),(.0,1.92)],6)[:-1])]
    edgework(m,right+left,.052,dark(s=1),'ff7a34',.80,.62)
    # The eye of the hand, and what still burns in it.
    e=Sketch(); e.torus((0,.80,.022),.052,.0125,(pi/2,0,0),seg=30); e.torus((0,.80,-.022),.052,.0125,(pi/2,0,0),seg=30); m.add('root',e,bronze()); c=Sketch(); c.ball((0,.80,0),(.074,.074,.080)); m.add('root',c,'ff8a3c',kind='gloss',glow=.95)
    for z in (.030,-.030): ember(m,[(.004,.90,z,.003),(-.010,1.02,z,.006),(.010,1.16,z,.0055),(-.004,1.30,z,.005),(.008,1.44,z,.004),(.0,1.60,z,.0012)],'ffb060')
    return m

def undertow():
    # A spear for something that always comes back.
    m=Model('WpnWater'); s=Sketch(); s.tube([(0,-1.10,0,.020),(0,-.6,0,.026),(.006,.1,0,.028),(0,.8,0,.026),(0,1.10,0,.030)],14); m.add('root',s,lambda p,n: mix('1b2530','4d6470',max(0,min(1,.4+.6*nz(p,9,2)+.2*n.y))),kind='matte')
    grip(m,-.26,.22,.034,'3d5560'); grip(m,-.78,-.62,.030,'3d5560')
    g=Sketch()
    for y in (-1.02,-.50,.38,.93): g.lathe([(.024,y-.030),(.040,y-.018),(.036,y),(.040,y+.018),(.024,y+.030)],seg=18)
    # A bell for a counterweight, hanging mouth down when it is carried.
    g.lathe([(.0,-1.07),(.026,-1.08),(.040,-1.12),(.046,-1.18),(.066,-1.235),(.062,-1.240),(.040,-1.18),(.0,-1.12)],seg=26); m.add('root',g,bronze())
    # The moon that pulls it.
    R=.205; a=[-2.35+i*4.7/34 for i in range(35)]; w=lambda t: .044*max(.02,cos(t/2.35*pi/2))**.8
    c=Sketch(); c.tube([((R-w(t)*.4)*sin(t),1.250-(R-w(t)*.4)*cos(t),0,w(t)) for t in a],12); m.add('root',c,dark('1d3440','8fb0b4',4),kind='metal')
    ember(m,[((R+w(t)*.62)*sin(t),1.250-(R+w(t)*.62)*cos(t),0,.0065*max(.15,cos(t/2.35*pi/2))) for t in a],'8fe0f4',.8)
    edgework(m,mirror(curve([(.022,1.02),(.030,1.16),(.062,1.32),(.082,1.46),(.066,1.62),(.034,1.84),(0,2.08)],6)),.050,dark('1d3440','86a8ae',3),'8fe0f4',.85)
    for z in (.028,-.028): ember(m,[(0,1.18,z,.003),(.010,1.32,z,.007),(-.009,1.47,z,.007),(.007,1.62,z,.005),(0,1.80,z,.0012)],'c4f4ff',.9)
    return m

def long_wait():
    # A scythe nobody made. It was planted, and somebody waited.
    m=Model('WpnNature'); bark=lambda p,n: mix('2a211a','86765a',max(0,min(1,.40+.62*nz((p.x*3,p.y*.8,p.z*3),7,1)+.30*nz(p,30,4)+.20*n.y)))
    s=Sketch(); H=[-.95+.075*i for i in range(31)]
    up=lambda y: max(0,y-.22); lean=lambda y: (-.055*sin(up(y)*2.9),.030*sin(up(y)*4.2))
    for k in range(3):
        row=[]
        for y in H:
            q=tau*k/3+y*5.2; o=.0200+.016*max(0,y-.75)*2; cx,cz=lean(y); row.append((cx+o*cos(q),y,cz+o*sin(q),(.0175 if k else .0215)*(1-.35*max(0,(-.70-y)*3))))
        s.limb(row,8)
    cx,cz=lean(1.30)
    # Where the strands part, take hold of the blade, and close again.
    for pts in ([(cx,1.22,cz,.022),(cx-.05,1.34,.035,.020),(cx+.02,1.45,.050,.016),(.13,1.47,.040,.011),(.20,1.41,.034,.005)],[(cx,1.20,cz,.022),(cx+.03,1.30,-.045,.018),(.10,1.36,-.052,.014),(.17,1.31,-.044,.010),(.20,1.24,-.036,.004)],
                [(cx,1.24,cz,.020),(cx-.07,1.36,-.02,.018),(cx-.13,1.50,-.01,.013),(cx-.12,1.64,.0,.008),(cx-.05,1.74,.0,.003)],[(cx,1.12,cz,.018),(.07,1.18,.045,.013),(.16,1.20,.046,.009),(.24,1.27,.036,.004)]): s.limb(pts,8)
    # Thorns, wherever a hand is not.
    random.seed(12)
    for y,q in ((-.80,.4),(-.70,2.6),(-.28,1.2),(.36,3.9),(.47,.8),(.60,5.2),(.72,2.2),(.84,4.4),(.95,.9),(1.06,3.1)):
        ox,oz=lean(y); r=random.uniform(.080,.125); s.limb([(ox+.02*cos(q),y,oz+.02*sin(q),.018),(ox+.6*r*cos(q)+.012*cos(q),y+.022,oz+.6*r*sin(q)+.012*sin(q),.0105),(ox+(r+.014)*cos(q),y+.050,oz+(r+.014)*sin(q),.0015)],7)
    m.add('root',s,bark,fuse=.0068,smooth=1,tris=6200,kind='matte')
    for y0,y1,r in ((-.17,.17,.038),(-.62,-.38,.036)): grip(m,y0,y1,r,'4c4a34')
    g=Sketch()
    for y in (-.36,-.64,.19,-.19): g.lathe([(.028,y-.016),(.045,y-.008),(.045,y+.008),(.028,y+.016)],seg=20)
    g.lathe([(0,-1.10),(.012,-1.04),(.026,-.98),(.032,-.93),(.024,-.90)],seg=18); g.torus((.075,1.335,0),.062,.0125,(pi/2,0,0),seg=28); m.add('root',g,bronze())
    # The blade is one long thorn, and it has not stopped growing.
    back=curve([(-.13,1.33),(.06,1.455),(.34,1.545),(.68,1.505),(.98,1.330),(1.20,1.060),(1.30,.740)],7)
    front=curve([(1.30,.740),(1.10,1.005),(.90,1.165),(.80,1.175),(.62,1.275),(.50,1.262),(.32,1.300),(.12,1.272),(-.02,1.262),(-.13,1.33)],6)
    edgework(m,back+front[1:-1],.050,lambda p,n: mix('10201a','3f6248',max(0,min(1,.36+.55*nz((p.x*2.2,p.y*4,p.z),4,3)+.30*nz(p,24,6)+.20*n.y))),'c6ea74',.80,.80,.40)
    at=lambda row,t: Vector(row[min(len(row)-1,int(t*(len(row)-1)+.5))]); mid=lambda t: (at(back,.10+.86*t).lerp(at(front,.90-.86*t),.46)).to_3d()
    for z in (.0275,-.0275):
        ember(m,[(mid(t).x,mid(t).y,z,.0068*(1-t)**.6+.0012) for t in [i/16 for i in range(16)]],'d8f58c',.95)
        for t,l in ((.14,.10),(.28,.115),(.42,.11),(.56,.095),(.70,.07)):
            c=mid(t); d=(mid(t+.06)-mid(t-.06)).normalized(); up=Vector((-d.y,d.x,0))
            for sd,k in ((1,.92),(-1,.50)): e=c+up*l*sd*k+d*l*.95; h=c.lerp(e,.5)+up*sd*-.010; ember(m,[(c.x,c.y,z,.0040),(h.x,h.y,z*.99,.0032),(e.x,e.y,z*.90,.0008)],'a8d860',.85)
    # Leaves at the neck, and one strand of them that hangs.
    l=Sketch(); random.seed(5)
    def leaf(p,rot,k): l.plate(curve([(0,0),(.030*k,.035*k),(.036*k,.080*k),(.018*k,.130*k),(0,.165*k)],3)+[(-x,y) for x,y in reversed(curve([(0,0),(.030*k,.035*k),(.036*k,.080*k),(.018*k,.130*k),(0,.165*k)],3)[1:-1])],.006,p,rot,bow=1.4)
    for i in range(13): a=random.uniform(0,tau); leaf((cx+.045*cos(a),1.13+.022*i,.045*sin(a)),(random.uniform(-.5,.7),a,random.uniform(-1.9,1.9)),random.uniform(.75,1.25))
    m.add('root',l,lambda p,n: mix('24402a','8fae58',max(0,min(1,.42+.5*nz(p,16,5)+.25*n.y))),kind='leaf',flat=False)
    v=Sketch(); hang=[(cx-.10,1.44,.0,.007),(cx-.17,1.33,.02,.006),(cx-.18,1.18,.03,.005),(cx-.155,1.02,.02,.004),(cx-.17,.88,.03,.002)]; v.tube(hang,6); m.add('root',v,'3b4a2c',kind='leaf')
    l=Sketch()
    for i in range(9): t=i/8; j=min(3,int(t*4)); f=t*4-j; q=Vector(hang[j][:3]).lerp(Vector(hang[j+1][:3]),f); leaf(tuple(q),(random.uniform(-.4,.4),random.uniform(0,tau),pi*.5+(i%2)*pi*.55+random.uniform(-.3,.3)),.78-.28*t)
    m.add('root',l,lambda p,n: mix('2c4a2e','a3bc66',max(0,min(1,.45+.5*nz(p,16,8)+.25*n.y))),kind='leaf'); return m

def thorn(name,seed,tall,count):
    # What comes up through the floor when the scythe goes into it.
    m=Model(name); random.seed(seed); s=Sketch(); veins=[]
    for j in range(count):
        h=tall*(1 if j==0 else random.uniform(.42,.70)); q=j*2.3+seed; away=(.16 if j==0 else random.uniform(.42,.62))*h; hook=random.uniform(.10,.22)*h; r0=.052*h**.6; at=(0 if j==0 else .07)
        spine=lambda t: (at*cos(q)+away*sin(t*pi*.62)*cos(q)-hook*t**3*cos(q+.5)+.022*sin(t*9+j),h*(t**.92)-.08,at*sin(q)+away*sin(t*pi*.62)*sin(q)-hook*t**3*sin(q+.5)+.022*cos(t*8+j))
        s.limb([(*spine(i/16),r0*(1-i/16)**.8+.0025) for i in range(17)],8)
        # A thinner one climbs it.
        s.limb([(*(Vector(spine(i/12*.72))+Vector((cos(i*.95+j),0,sin(i*.95+j)))*(r0*(1-i/17)**.8+.006)),.020*h**.5*(1-i/15)+.003) for i in range(13)],7)
        for i in range(5 if j==0 else 3):
            t=.14+.62*i/5+random.uniform(-.04,.04); p=Vector(spine(t)); g=i*2.4+j+seed; r=random.uniform(.10,.16)*(1.2-t)*h**.5; d=Vector((cos(g),.45,sin(g)))
            s.limb([(*p,.030*(1.1-t)*h**.5),(*(p+d*r*.6),.016*(1.1-t)),(*(p+d*r*1.15+Vector((0,r*.35,0))),.0016)],7)
        veins.append([(*(Vector(spine(.05+i/10*.80))+Vector((cos(i*.55+j+2),0,sin(i*.55+j+2)))*(r0*(1-i/12.5)**.8+.002)),.0065*(1-i/11)+.0015) for i in range(11)])
    m.add('root',s,lambda p,n: mix(mix('3c2c22','b09a70',max(0,min(1,.38+.62*nz((p.x*3,p.y,p.z*3),7,1)+.25*n.y))),'c4e077',max(0,min(1,(p.y/tall-.62)*2.2))),fuse=.0125,smooth=1,tris=1900,kind='matte')
    for v in veins: ember(m,v,'b8e060',.95)
    return m

def seconds():
    # Sixty of these to the minute. Two is already plenty.
    m=Model('WpnWind'); grip(m,-.13,.115,.027,'4e4860')
    g=Sketch(); g.torus((0,-.185,0),.050,.0120,(pi/2,0,0),seg=28); g.lathe([(0,.10),(.036,.11),(.040,.135),(.022,.17)],seg=16); m.add('root',g,bronze())
    # One long feather of bone, split along its hinder edge.
    right=curve([(.026,.14),(.100,.25),(.176,.41),(.196,.58),(.150,.78),(.040,.97),(-.050,1.06)],7); left=[(-.050,1.06),(.010,.93),(.046,.82),(.010,.80),(.058,.70),(.066,.62),(.026,.60),(.062,.50),(.050,.42),(.012,.40),(.030,.31),(-.012,.22),(-.022,.14)]
    edgework(m,right+left[1:],.034,lambda p,n: mix('6c6878','e4deda',max(0,min(1,.62+.45*nz((p.x*2,p.y*.7,0),7,2)+.25*sin(p.y*70+p.x*60)*.3))),'c6b4f4',.70,.62)
    for z in (.019,-.019): ember(m,[(.006,.17,z,.0045),(.070,.32,z,.0055),(.118,.50,z,.0055),(.104,.70,z,.004),(.030,.90,z,.0012)],'e6dcff',.95)
    return m

if __name__=='__main__':
    reset(); made=[]
    roots=[lambda a=a: thorn(*a) for a in (('RootA',1,1.75,3),('RootB',4,1.30,4),('RootC',7,.95,3))]
    for fn in (last_minute,undertow,long_wait,seconds,*roots):
        m=fn(); m.bake(24,.35); m.join(); o=[c for c in bpy.data.objects if c.parent==m.root and c.type=='MESH'][0]
        o.parent=None; o.name=m.name; o.data.name=m.name; made.append(o)
    print({o.name:sum(len(p.vertices)-2 for p in o.data.polygons) for o in made},'triangles')
    export(os.path.join(OUT,'arms.glb'),made)
    if '--shots' in sys.argv:
        for o,x,y in zip(made,(-2.3,-1.2,.0,1.9),(-.35,-.1,.0,.15)): o.location=V((x,y,0)); o.rotation_euler=(0,.12,.25)
        lamp('SUN',(-6,9,7),3.4,'fff0d8',.12,(0,0,0)); lamp('AREA',(5,3,5),120,'ffb8d0',4)
        shoot(os.path.join(sys.argv[sys.argv.index('--shots')+1],'arms.png'),(0,.6,7.6),(0,.52,0),52,(1300,760),24)
