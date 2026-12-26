"""The four weapons, one for each corner of the world.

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
    a=Sketch(); a.plate(outline,depth*.40); m.add('root',a,rim,bevel=depth*.13,kind='gloss',glow=glow)
    pts=[Vector(q) for q in outline]; n=len(pts); inner=[]
    area=sum(pts[i].x*pts[(i+1)%n].y-pts[(i+1)%n].x*pts[i].y for i in range(n)); k=-1 if area<0 else 1
    for i,v in enumerate(pts): d=pts[(i+1)%n]-pts[i-1]; nrm=Vector((-d.y,d.x)).normalized()*k; inner.append(v+nrm*.021*grow)
    b=Sketch(); b.plate([(v.x,v.y) for v in inner],depth); m.add('root',b,body,bevel=depth*bevel,kind='metal')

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

def standing_stone():
    # Something grew through it, and would not let go.
    m=Model('WpnNature'); s=Sketch(); s.limb([(.012,-.46,0,.030),(.0,-.2,.0,.036),(.0,.1,.0,.035),(-.018,.5,.010,.037),(.0,.92,0,.050),(.0,1.2,0,.060)],14)
    for k in range(6):
        a=tau*k/6+.4; s.limb([(.02*cos(a),.80,.02*sin(a),.026),(.095*cos(a+.3),.96,.095*sin(a+.3),.026),(.190*cos(a+.55),1.08,.165*sin(a+.55),.022),(.205*cos(a+.8),1.26,.175*sin(a+.8),.016),(.150*cos(a+1.1),1.42,.150*sin(a+1.1),.009)],8)
    m.add('root',s,lambda p,n: mix('33281f','7c6a50',max(0,min(1,.45+.7*nz((p.x*3,p.y,p.z*3),5,1)+.2*n.y))),fuse=.016,smooth=3,tris=2600,kind='matte')
    grip(m,-.24,.18,.044,'5a5a3c')
    random.seed(9); h=Clay(.012)
    for x,w,t in ((-.27,.33,.05),(.02,.37,.0),(.30,.31,-.06)): h.box((x,1.20+t*.4,0),(.34,w*1.16,w*1.0),(t*2,t,t*1.6),r=.012)
    # Struck a great many times, and a flake lost at each.
    cuts=[]
    for k in range(26):
        n=Vector((random.uniform(-.75,.75),random.gauss(0,1),random.gauss(0,1))).normalized(); cuts.append((n,(.415*abs(n.x)+.185*max(abs(n.y),abs(n.z))+.055*min(abs(n.y),abs(n.z)))*random.uniform(.96,1.10)))
    def chip(p,d):
        from sculpt import smax
        for n,k in cuts: d=smax(d,(p[0]-.015)*n.x+(p[1]-1.20)*n.y+p[2]*n.z-k,.006)
        return d+.0040*np.sin(p[0]*41+3*np.sin(p[1]*23))*np.sin(p[2]*37+p[1]*19)
    h.op(chip); m.form('root',h,None,.012,3600,lambda p,n: mix('45463f','aaa695',max(0,min(1,.40+.50*nz(p,5,3)+.35*nz(p,19,2)+.20*n.y))),kind='stone',even=1)
    g=Sketch()
    for x in (-.40,.42): g.torus((x,1.20,0),.178,.017,(0,0,pi/2),seg=36,squash=(1,1))
    m.add('root',g,bronze())
    # The sign for what is to come, cut in both faces.
    for x,f in ((.462,1),(-.442,-1)):
        ember(m,[(x,1.08,0,.008),(x,1.19,0,.009)],'c8e070',.95)
        for q in (-1,1): ember(m,[(x,1.17,0,.008),(x,1.24,q*.045,.008),(x,1.31,q*.070,.004)],'c8e070',.95)
        ember(m,[(x,1.19,0,.008),(x,1.33,0,.004)],'c8e070',.95)
    for z in (.178,-.178): ember(m,[(-.20,1.09,z,.004),(-.09,1.17,z*1.0,.010),(.02,1.15,z*1.0,.010),(.12,1.27,z,.009),(.22,1.30,z*.98,.003)],'a6d060',.9)
    t=Sketch(); random.seed(4)
    for i in range(24): a=random.uniform(-.9,.9); t.ball((random.uniform(-.36,.34),1.385+.03*cos(a*2),.13*sin(a)),(.15,.05,.13),seg=8)
    m.add('root',t,lambda p,n: mix('3f5232','93a45e',max(0,min(1,.4+.5*n.y+.6*nz(p,14,5)))),fuse=.018,smooth=2,tris=1100,kind='leaf'); return m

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
    for fn in (last_minute,undertow,standing_stone,seconds):
        m=fn(); m.bake(24,.35); m.join(); o=[c for c in bpy.data.objects if c.parent==m.root and c.type=='MESH'][0]
        o.parent=None; o.name=m.name; o.data.name=m.name; made.append(o)
    print({o.name:sum(len(p.vertices)-2 for p in o.data.polygons) for o in made},'triangles')
    export(os.path.join(OUT,'arms.glb'),made)
    if '--shots' in sys.argv:
        for o,x,y in zip(made,(-1.9,-.7,.6,1.8),(-.25,-.1,-.2,.15)): o.location=V((x,y,0)); o.rotation_euler=(0,.12,.25)
        lamp('SUN',(-6,9,7),3.4,'fff0d8',.12,(0,0,0)); lamp('AREA',(5,3,5),120,'ffb8d0',4)
        shoot(os.path.join(sys.argv[sys.argv.index('--shots')+1],'arms.png'),(0,.7,7.2),(0,.62,0),52,(1100,560),24)
