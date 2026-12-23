"""The four weapons of the Missing Tuesday, one for each school.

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
def blade(m,outline,depth,core,rim,glow,grow=1.0,p=(0,0,0)):
    # A bright face inside a thinner edge of the school's own colour.
    cx=sum(x for x,_ in outline)/len(outline); cy=sum(y for _,y in outline)/len(outline)
    a=Sketch(); a.plate(outline,depth*.55,p); m.add('root',a,rim,bevel=depth*.18,kind='gloss',glow=glow)
    pts=[Vector(q) for q in outline]; n=len(pts); inner=[]
    for i,v in enumerate(pts):
        d=(pts[(i+1)%n]-pts[i-1]); nrm=Vector((-d.y,d.x)).normalized(); inner.append(v+nrm*.026*grow)
    if sum(abs(v.x-cx) for v in inner)>sum(abs(v.x-cx) for v in pts): inner=[v*2-w for v,w in zip(pts,inner)]
    b=Sketch(); b.plate([(v.x,v.y) for v in inner],depth,p); m.add('root',b,core,bevel=depth*.2,kind='gloss',glow=glow*.35)

def grip(m,y0,y1,r,tint):
    s=Sketch(); n=max(3,int((y1-y0)/.055))
    s.lathe([(r*.7,y0)]+[(r*(1.12 if i%2 else .92),y0+(y1-y0)*i/n) for i in range(n+1)]+[(r*.7,y1)],seg=18); m.add('root',s,tint,kind='cloth')

def bellblade():
    # The long hand of a very large clock, still warm.
    m=Model('WpnFire'); grip(m,-.2,.13,.05,'6a2440')
    g=Sketch(); g.lathe([(0,.36),(.05,.35),(.09,.3),(.11,.22),(.19,.14),(.2,.115),(.17,.12),(.1,.2),(.04,.24)],seg=36); g.ball((0,-.24,0),.12); g.torus((0,-.165,0),.05,.02); m.add('root',g,gilt())
    half=curve([(.045,.26),(.05,.45),(.09,.6),(.19,.74),(.215,.88),(.16,1.02),(.075,1.14),(.055,1.26),(.09,1.38),(.075,1.5),(0,1.9)])
    blade(m,mirror(half),.06,'fff2d6','ff7a34',.55)
    e=Sketch(); e.torus((0,.88,0),.105,.026,(pi/2,0,0),seg=36); e.tube([(0,.34,0,.026),(0,.76,0,.03)],10); e.tube([(0,1.0,0,.03),(0,1.62,0,.012)],10); m.add('root',e,gilt('c06a2c','ffdf84'))
    j=Sketch(); j.ball((0,.88,0),(.13,.13,.1)); m.add('root',j,'ff6a3a',kind='gloss',glow=.75); return m

def tide():
    # A spear that is always in, never out.
    m=Model('WpnWater'); s=Sketch(); s.tube([(0,-1.05,0,.03),(0,-.4,0,.036),(0,.9,0,.034),(0,1.12,0,.04)],14); m.add('root',s,lambda p,n: mix('2f5f86','4f9ab4',.5+.5*sin(p.y*34)),kind='gloss')
    g=Sketch(); 
    for y in(-1.0,-.42,.3,.98): g.torus((0,y,0),.04,.018)
    g.cone((0,-1.14,0),.2,.012,.05); m.add('root',g,gilt())
    shell=Sketch(); shell.lathe([(.03,.98),(.13,1.06),(.17,1.15),(.12,1.2),(.03,1.2)],seg=40,wave=lambda a,y:1+.12*cos(a*10)); m.add('root',shell,fade('ffd9c8','fff6ea',1,1.2),kind='gloss')
    blade(m,mirror(curve([(.05,1.14),(.08,1.24),(.15,1.38),(.155,1.5),(.09,1.72),(0,2.06)])),.06,'effcff','35bdf0',.5)
    w=Sketch()
    for k in(-1,1):
        pts=[]
        for i in range(17):
            t=i/16; a=-1.2+t*4.6; r=.21*(1-.62*t); pts.append((k*(.12+.17+r*sin(a)*.9-.05),1.32-r*cos(a)+.12*t,0,.042*(1-.72*t)+.006))
        w.tube(pts,10)
    m.add('root',w,lambda p,n: mix('2f9fd0','c4f6ff',max(0,min(1,(p.y-1.15)*3))),kind='gloss',glow=.12); return m

def nap():
    # Nobody has ever been hit with it twice.
    m=Model('WpnNature'); s=Sketch(); s.limb([(0,-.42,0,.05),(.02,0,0,.045),(-.015,.5,.01,.05),(0,1.0,0,.065)],14); m.add('root',s,lambda p,n: mix('6b4028','a8703f',.5+.5*noise.noise(Vector((p.x*9,p.y*3,p.z*9)))),fuse=.018,smooth=3,tris=1500,kind='matte')
    grip(m,-.24,.16,.062,'4f7a4a')
    h=Sketch(); h.lathe([(.0,-.46),(.27,-.46),(.31,-.42),(.285,-.3),(.27,0),(.285,.3),(.31,.42),(.27,.46),(0,.46)],(0,1.2,0),(0,0,pi/2),seg=40,wave=lambda a,y:1+.035*sin(a*7+y*5)+.02*sin(a*13)); m.add('root',h,lambda p,n: mix('e9c48a','c48a50',.5+.5*sin(math.hypot(p.y-1.2,p.z)*75)) if abs(n.x)>.7 else mix('5a3524','8a5836',.5+.5*noise.noise(Vector((p.x*2,p.y*11,p.z*11)))),kind='matte')
    g=Sketch()
    for x in(-.3,.3): g.torus((x,1.2,0),.29,.032,(0,0,pi/2),seg=44)
    m.add('root',g,gilt())
    t=Sketch(); random.seed(4)
    for i in range(26): a=random.uniform(-1.1,1.1); t.ball((random.uniform(-.2,.2),1.2+.28*cos(a),.28*sin(a)),(.16,.09,.16),seg=10)
    m.add('root',t,lambda p,n: mix('4f8a45','b8e070',.5+.5*n.y),fuse=.022,smooth=3,tris=1600,kind='leaf')
    f=Sketch()
    for k,(x,z) in enumerate(((-.1,.1),(.12,-.06),(.03,.17))):
        for j in range(5): a=tau*j/5+k; f.ball((x+.05*cos(a),1.53-.1*(z>.15),z+.05*sin(a)),(.065,.03,.065),seg=8)
    m.add('root',f,'fff2f6',kind='paper'); c=Sketch(); [c.ball((x,1.55-.1*(z>.15),z),.045,seg=8) for x,z in((-.1,.1),(.12,-.06),(.03,.17))]; m.add('root',c,'ffd04a',glow=.35)
    r=Sketch()
    for x in(-1,1):
        pts=[(x*.462,1.2+.05*cos(i*.55)*(1-i/34)*3.2,.05*sin(i*.55)*(1-i/34)*3.2,.014) for i in range(26)]; r.tube(pts,6)
    m.add('root',r,'7fc45a',glow=.55); return m

def seconds():
    # Sixty of these to the minute. Two is already plenty.
    m=Model('WpnWind'); grip(m,-.13,.11,.036,'5a3f8a')
    g=Sketch(); g.torus((0,-.2,0),.06,.018,(pi/2,0,0)); g.ball((0,.14,0),(.17,.09,.1)); m.add('root',g,gilt())
    right=curve([(.03,.14),(.12,.26),(.2,.42),(.2,.6),(.13,.82),(.0,1.02)]); left=curve([(.0,1.02),(.05,.84),(.07,.66),(.06,.48),(.01,.34),(-.035,.24),(-.03,.14)])
    blade(m,right+left[1:],.04,'fbf6ff','9a6cf2',.5,.8)
    e=Sketch(); e.ball((.015,.24,.0),(.07,.07,.08)); m.add('root',e,'d48cff',kind='gloss',glow=.8)
    q=Sketch()
    for k in range(3): q.plate([(0,0),(.05,-.09),(.045,-.24),(0,-.33),(-.045,-.24),(-.05,-.09)],.014,(.0,-.22,.0),(0,.5*k,(-.45+.45*k)))
    m.add('root',q,lambda p,n: mix('fff6ff','e06a8a',max(0,min(1,(-p.y-.3)*4))),kind='leaf'); return m

if __name__=='__main__':
    reset(); made=[]
    for fn in (bellblade,tide,nap,seconds):
        m=fn(); m.bake(24,.35); m.join(); o=[c for c in bpy.data.objects if c.parent==m.root and c.type=='MESH'][0]
        o.parent=None; o.name=m.name; o.data.name=m.name; made.append(o)
    print({o.name:sum(len(p.vertices)-2 for p in o.data.polygons) for o in made},'triangles')
    export(os.path.join(OUT,'arms.glb'),made)
    if '--shots' in sys.argv:
        for o,x,y in zip(made,(-2.3,-.8,.8,2.1),(-.1,.0,.1,.25)): o.location=V((x,y,0)); o.rotation_euler=(0,.12,.25)
        lamp('SUN',(-6,9,7),3.4,'fff0d8',.12,(0,0,0)); lamp('AREA',(5,3,5),120,'ffb8d0',4)
        shoot(os.path.join(sys.argv[sys.argv.index('--shots')+1],'arms.png'),(0,.7,7.2),(0,.62,0),52,(1100,560),24)
