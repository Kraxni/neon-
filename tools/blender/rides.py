"""What carries, chases and falls in the big moments: python rides.py
Everything rests on y=0 and faces -Z unless a note says otherwise."""
from props import *
made.clear()
@piece
def Saucer(m):
    """The mouth of a small bell. It floats; nobody has asked why."""
    s=S(); s.lathe([(0,.04),(.5,.05),(.86,.18),(1.12,.40),(1.22,.52),(1.16,.54),(1.02,.40),(.76,.24),(0,.18)],seg=48); m.add('root',s,brass(),kind='metal'); b=S(); [b.torus((0,y,0),r,.028,seg=48,sides=6) for y,r in((.52,1.2),(.33,1.05),(.16,.80))]; m.add('root',b,EDGE,kind='metal'); mark(m,(0,.19,0),.36,(0,0,0),0,.7)
@piece
def Sugar(m):
    s=S(); rr=random.Random(3)
    for x,y,z,k in((-.42,.34,.1,.9),(.44,.30,-.05,.8),(.04,.92,.02,.74)): s.box((x,y,z),(k,k*.86,k*.9),(rr.random()*.4,rr.random()*3,rr.random()*.4))
    m.add('root',rough(s,4,.08,2.4),lambda p,n: mix(mix('1d1820','4d434e',clamp(.5+.5*n.y)),'ff7a34',clamp(nz((p.x,p.y,p.z),2.6,2)*3-.7)),bevel=.05,glow=lambda p,n:.85*clamp(nz((p.x,p.y,p.z),2.6,2)*3-.7),flat=True)
def fallen(m,l,w,p):
    o=[(-l,0),(-l*.98,w*.5),(-l*.5,w*.36),(l*.1,w*.34),(l*.3,w*1.0),(l*.5,w*.4),(l*.62,w*.24),(l*.84,w*.22),(l*.92,w*.62),(l*1.02,0)]; s=S(); s.plate(o+[(x,-y) for x,y in o[-2:0:-1]],.22,p,(-pi/2+.05,0,0)); m.add('root',s,brass(),bevel=.03,kind='metal'); b=S(); b.torus((l*.3,p[1]+.1,0),w*.44,.03,(0,0,0),20,5); m.add('root',b,EDGE,kind='metal')
@piece
def Spoon(m):
    """The hand of a clock, lying where it fell."""
    fallen(m,2.45,.48,(0,.38,0))
@piece
def Alarm(m):
    """Radius one, turning about X: a clock that has come off its tower and has not stopped."""
    s=S(); n=22
    for i in range(n): a=tau*i/n; s.box((0,cos(a)*.86,sin(a)*.86),(.84,tau*.86/n*.98,.30) if False else (.84,.30,tau*.86/n*.98),(a,0,0))
    m.add('root',rough(s,5,.03),lambda p,n: mix(L['rock2'],L['path2'],clamp(.4+.6*nz((p.x*2,p.y*2,p.z*2),1.6,4)+.2*n.y)),bevel=.03); d=S(); d.lathe([(.74,-.30),(.74,.30),(0,.30)],(0,0,0),(0,0,pi/2),36); d.lathe([(.74,-.30),(0,-.30)],(0,0,0),(0,0,pi/2),36); m.add('root',d,DARK,kind='stone')
    for k in(-1,1):
        b=S(); b.torus((k*.32,0,0),.70,.045,(0,0,pi/2),40,7); [b.box((k*.34,cos(tau*i/12)*.56,sin(tau*i/12)*.56),(.05,.20 if i%3==0 else .10,.05),(tau*i/12,0,0)) for i in range(12)]; [b.tube([(k*.36,0,0,.05),(k*.36,cos(a)*l,sin(a)*l,.02)],5) for a,l in((.6,.34),(2.4,.5))]; m.add('root',b,EDGE,kind='metal'); g=S(); g.lathe([(.16,0),(.1,.05),(0,.06)],(k*.31,0,0),(0,0,-k*pi/2),18); m.add('root',g,'ff8a4a',glow=.95,ao=0)
    s=S(); [s.box((0,cos(tau*i/16)*1.0,sin(tau*i/16)*1.0),(.66,.10,.15),(tau*i/16,0,0)) for i in range(16)]; m.add('root',s,brass(),bevel=.02,kind='metal')
@piece
def Bell(m): bell(m,(0,-.44,0),.54)
@piece
def Cart(m):
    s=S(); s.lathe([(0,.30),(.6,.32),(.78,.46),(.9,.8),(.97,1.04),(.9,1.08),(.8,.7),(.62,.48),(0,.44)],seg=12,squash=1.24); m.add('root',s,brass(),bevel=.0,kind='metal'); b=S(); b.torus((0,1.05,0),.95,.05,seg=36,sides=7,squash=(1,1.24)); b.torus((0,.62,0),.88,.03,seg=36,sides=6,squash=(1,1.24)); m.add('root',b,EDGE,kind='metal')
    w=S()
    for z in(-.72,.72):
        w.tube([(-.86,.27,z,.05),(.86,.27,z,.05)],7)
        for x in(-.82,.82): w.torus((x,.27,z),.23,.055,(0,0,pi/2),20,7); [w.tube([(x,.27,z,.025),(x,.27+.22*cos(tau*k/6),z+.22*sin(tau*k/6),.025)],5) for k in range(6)]
    m.add('root',w,DARK,kind='metal'); g=S(); g.ball((0,.9,-1.22),(.26,.3,.16),seg=12); m.add('root',g,EMBER,glow=.95,ao=0); c=S(); c.torus((0,.9,-1.2),.18,.035,(pi/2,0,0),20,6); m.add('root',c,EDGE,kind='metal')
@piece
def Buffer(m):
    s=S(); s.box((0,.50,0),(1.5,.2,.2)); [s.box((x,.32,.02),(.16,.66,.2)) for x in(-.55,.55)]; m.add('root',rough(s,3,.02),DARK,bevel=.02); b=S(); [b.box((x,.5,0),(.09,.26,.26)) for x in(-.3,0,.3)]; m.add('root',b,brass(),bevel=.01,kind='metal')
    for x in(-.55,.55): flame(m,(x,.66,.02),.24,.07)
@piece
def Stopper(m):
    s=S(); s.lathe([(.54,0),(.54,.14),(.36,.24),(.30,.5),(.27,1.7),(.38,1.84),(.42,1.98),(0,1.98)],seg=10); stone(m,s,4,.02,.02); b=S(); [b.torus((0,y,0),r,.04,seg=24,sides=6) for y,r in((.6,.31),(1.5,.29))]; m.add('root',b,brass(),kind='metal'); flame(m,(0,1.96,0),.55,.2,col='ff8a4a')
@piece
def Piston(m):
    """Hangs from y=0 upwards; the mouth of it is the last thing seen."""
    s=S(); s.lathe([(.98,0),(1.08,.04),(1.04,.16),(.88,.46),(.74,.84),(.6,1.1),(.3,1.24),(.26,1.4),(0,1.4)],seg=40); s.lathe([(.98,0),(.7,.3),(0,.5)],seg=32); m.add('root',s,brass(),kind='metal'); b=S(); [b.torus((0,y,0),r,.035,seg=40,sides=6) for y,r in((.14,1.05),(.5,.87),(.98,.68))]; m.add('root',b,EDGE,kind='metal'); r=S(); r.lathe([(.2,1.3),(.2,7.0),(0,7.0)],seg=12); m.add('root',r,DARK,kind='metal'); g=S(); g.torus((0,.02,0),.98,.045,seg=40,sides=6); m.add('root',g,'ff7a3d',glow=.75,ao=0)
@piece
def Tome(m):
    """A slab with everything on it worn off but the edges."""
    s=S(); s.box((0,.32,0),(1.94,.6,2.6)); stone(m,s,6,.06,.06); mark(m,(0,.655,0),.55,(0,0,0),2,.55)
@piece
def Quill(m):
    """A leaf three metres long. It is on its way down, or up."""
    s=S(); out=[(0,-1.2)]+[(.44*sin(pi*(t/9)**.8),-1.2+2.9*t/9) for t in range(1,9)]+[(.10,1.85)]+[(-.38*sin(pi*(t/9)**.8),-1.2+2.9*t/9) for t in range(8,0,-1)]; s.plate(out,.03); m.add('root',s,lambda p,n: mix('4a5a34','c9b05a',clamp((p.y+1.2)/3+.3*nz((p.x*4,p.y,p.z),2))),kind='leaf'); v=S(); v.tube([(0,-1.6,0,.035),(0,0,0,.026),(.06,1.6,0,.01)],5); [v.tube([(0,-.9+.4*i,0,.012),(x*.3,-.55+.4*i,0,.005)],4) for i in range(6) for x in(-1,1)]; m.add('root',v,'5a4a34')
@piece
def Brolly(m):
    """What is left of a banner, holding on to the wind. Grip at the origin."""
    s=S(); n=34; k=14; rows=[]
    for i in range(k+1):
        t=i/k; rows.append([((j/n-.5)*2.6*(1-.12*t),2.55-1.0*((j/n-.5)*2)**2+.10*sin(j*.78+i*.42)-.05*t,(t-.42)*1.7+(.20*nz((j*.9,0,0),1.0,3)+.10*((j*7)%5)/4 if i==k else 0)) for j in range(n+1)])
    s.sheet(rows); s.sheet([[(p[0]*.985,p[1]-.05,p[2]) for p in r[::-1]] for r in rows]); m.add('root',s,lambda p,n: mix('5a6184','d0d6ea',clamp(.45+.4*nz((p.x,p.y,p.z),1.4)+.25*n.y)),kind='cloth'); r=S()
    for x in(-1,1): [r.tube([(x*.16,.0,0,.022),(x*(.6+.3*q),1.4,z*.5,.016),(x*(1.0+.2*q),1.75-.15*q,z,.014)],5) for q,z in((0,-.5),(1,.4))]
    m.add('root',r,'a8906c',kind='cloth'); b=S(); b.tube([(-.42,0,0,.04),(.42,0,0,.04)],7); m.add('root',b,brass(),kind='metal')
@piece
def Thunder(m):
    rr=random.Random(9); s=S()
    # Drawn out by the wind into shelves; the top of it leans the way it is going.
    for k in range(5):
        y=-.10+.23*k; w=(1.0,1.35,1.18,.85,.50)[k]; off=.20*k
        for i in range(9+2*(k==1)):
            a=tau*i/9+k*.7+rr.random()*.5; q=.45+.55*rr.random(); s.ball((off-.2+cos(a)*w*q,y+rr.uniform(-.05,.05),sin(a)*w*.62*q),(rr.uniform(.75,1.25),rr.uniform(.20,.34),rr.uniform(.45,.75)),(0,rr.uniform(-.5,.5),rr.uniform(-.10,.16)),seg=16)
    m.add('root',s,lambda p,n: mix('141628','7c86a8',clamp(.30+.55*n.y+.55*(p.y-.1)+.45*nz((p.x*.8,p.y*3.2,p.z*.8),1.8))),fuse=.045,smooth=2,tris=5200); g=S(); q=(.1,-.3,.1)
    for x,z in((-.4,.1),(.3,-.1)):
        pts=[(x,-.2,z,.05)]
        for i in range(5): x+=rr.uniform(-.22,.22); z+=rr.uniform(-.1,.1); pts.append((x,-.42-.22*i,z,.045*(1-i/5.5)))
        g.tube(pts,5)
    m.add('root',g,'dfe4ff',glow=.95,ao=0)
def bands(m,y,rs,d=.012): b=S(); [b.torus((0,y,0),r,d,seg=72,sides=5) for r in rs]; m.add('root',b,EDGE,kind='metal')
@piece
def Turntable(m):
    """Radius one: the floor of something round, turning without it."""
    s=S(); s.lathe([(0,-.16),(.7,-.14),(.93,-.09),(.985,-.055),(1.0,-.028),(.996,-.010),(.978,0),(.8,0),(.6,0),(.4,0),(.2,0),(0,0)],seg=96); m.add('root',s,lambda p,n: mix(L['rock2'],mix(L['path2'],L['path'],clamp(.5+.6*nz((p.x*3,0,p.z*3),2))),clamp(n.y+.25)),kind='stone')
    q=S(); q.lathe([(.8,-.12),(.5,-.24),(.3,-.42),(.12,-.60),(0,-.64)],seg=14); m.add('root',rough(q,3,.05),worn(3)); g=S(); g.torus((0,-.14,0),.84,.014,seg=48,sides=5); m.add('root',g,'cfd8ff',glow=.8,ao=0)
@piece
def Liftdeck(m):
    s=S(); s.lathe([(0,-.12),(.8,-.12),(.95,-.075),(.99,-.045),(1.0,-.022),(.995,-.008),(.978,0),(.8,0),(.6,0),(.4,0),(.2,0),(0,0)],seg=96); m.add('root',s,lambda p,n: mix('2c1c22',mix('6a4038','a87a62',clamp(.5+.6*nz((p.x*3,0,p.z*3),2,4))),clamp(n.y+.2)),kind='stone'); c=S()
    for i in range(4): a=tau*i/4+tau/8; chainlet(c,(cos(a)*.97,.0,sin(a)*.97),(cos(a)*.97,.9,sin(a)*.97),0,.03)
    m.add('root',c,brass(),kind='metal')
@piece
def Barrier(m):
    s=S(); chainlet(s,(-.5,0,0),(.5,0,0),0,.08); m.add('root',s,brass(),kind='metal')
@piece
def Lamppost(m):
    s=S(); s.lathe([(.3,-4),(.26,-3.4),(.2,-3),(.16,3.0),(.26,3.2),(0,3.2)],seg=8); stone(m,s,4,.02,.02); b=S(); [b.tube([(cos(a)*.24,3.2,sin(a)*.24,.025),(cos(a)*.28,3.9,sin(a)*.28,.02),(0,4.4,0,.02)],5) for a in[tau*i/4 for i in range(4)]]; m.add('root',b,brass(),kind='metal'); flame(m,(0,3.25,0),.7,.2); cloth(m,.12,1.2,.6,2.6,0,3,('3a3f5e','8a90b8'),.35,.12); r=S(); r.tube([(0,2.62,0,.03),(1.3,2.62,0,.025)],6); m.add('root',r,brass(),kind='metal')
@piece
def Taper(m):
    wax(m,[(0,.0,0,1.5,.3),(.42,0,.2,.7,.16),(-.4,0,.12,.5,.14),(.1,0,-.46,.42,.13)],3,0); flame(m,(0,1.46,0),.75,.17); flame(m,(.42,.66,.2),.36,.09)
@piece
def Starbar(m):
    s=S(); [s.lathe([(.11,0),(.06,.1),(.045,.72),(.08,.78),(0,.8)],(x,0,0),seg=8) for x in(-.86,.86)]; chainlet(s,(-.86,.7,0),(.86,.7,0),.18,.06); m.add('root',s,brass(),kind='metal')
@piece
def Pencil(m):
    """A sliver of the page, black underneath. It leaves a line."""
    s=S(); rows=[]
    for i in range(13):
        t=i/12; z=-1.75+3.8*t; w=.52*sin(pi*min(1,t*.92+.06))**.7; y=.30+.22*(2*t-1)**2; rows.append([(-w,y+.10,z),(-w*.6,y-.12,z),(0,y-.2,z),(w*.6,y-.12,z),(w,y+.10,z),(w*.55,y-.02,z),(0,y-.08,z),(-w*.55,y-.02,z),(-w,y+.10,z)])
    s.sheet(rows); m.add('root',s,lambda p,n: mix('1c1a26','f0ecf2',clamp(.5+n.y*1.4)),kind='gloss')
@piece
def Blot(m):
    s=S(); s.ball((0,.12,0),(1.5,.3,1.1)); rr=random.Random(5)
    for i in range(6): a=i*1.05; d=.42*(i>0); s.limb([(cos(a)*d,0,sin(a)*d*.7,.24),(cos(a)*d*1.05,.5+.2*rr.random(),sin(a)*d*.75,.10),(cos(a)*d*1.2,.9+.4*rr.random(),sin(a)*d*.8,.02)],8)
    m.add('root',s,lambda p,n: mix('07060d','3a3650',max(0,n.y)),fuse=.05,smooth=3,tris=1500,kind='gloss')
@piece
def Clip(m):
    """A thorn across the line."""
    s=S(); s.tube([(-.82,.05,0,.05),(-.4,.42,.02,.07),(.1,.5,0,.07),(.55,.36,-.02,.06),(.84,.06,0,.04)],7); [s.tube([(x,y,0,.035),(x+dx,y+.24,.04,.004)],5) for x,y,dx in((-.5,.36,-.08),(-.1,.48,.05),(.35,.44,.08),(.62,.28,.12))]; m.add('root',s,lambda p,n: mix('07060d','4a4660',.5+.5*n.y),kind='gloss')
@piece
def Rubber(m):
    """The hand that takes things out. It wipes, and what was written under it was never there. Palm down, reaching towards -Z."""
    c=Clay(.16); c.ball((0,.44,.20),(1.02,.44,.98),(.10,0,0)); c.limb([(0,.50,.66,.36),(0,.58,1.05,.29),(.02,.74,1.55,.30),(.03,.90,1.95,.33)]); L_=[(-.38,-.24,.62,.115),(-.13,-.31,.76,.125),(.13,-.29,.71,.120),(.36,-.18,.52,.100)]
    for x,z,l,r in L_: sx=x*1.42; c.limb([(x*.92,.50,.02,r*1.25),(x*1.12,.60,z,r*1.18),(sx,.56,z-l*.36,r*.98),(sx*1.03,.32,z-l*.72,r*.92),(sx*1.03,.09,z-l*.95,r*.62)])
    c.limb([(-.40,.42,.44,.17),(-.72,.40,.20,.145),(-.92,.27,-.06,.125),(-.98,.10,-.28,.085)])
    def carve(p,d):
        x,y,z=p; d=d-.018*np.sin(x*9+2*np.sin(z*6))*np.sin(z*8+y*5); k=np.zeros_like(x)
        for a,b,l,r in L_: k=k+np.exp(-((x-a*.98)/.045)**2)*np.clip((z+.15)/.25,0,1)*np.clip((.75-z)/.4,0,1)
        return d-.022*k
    c.op(carve); ink=lambda p,n: clamp((-.50-p.z)*2.6+.9*nz((p.x*2,p.y*2,p.z*2),2,3)-.05)*clamp((.62-p.y)*3)
    m.form('root',c,None,.030,5200,lambda p,n: mix(mix(mix('4a4456','b9b1bf',clamp(.36+.42*n.y+.7*nz((p.x,p.y,p.z),2.2,1)-.25*clamp((.25-p.y)*4))),'2c2838',.75*clamp(1-abs(nz((p.x,p.y,p.z),1.7,6))*26)),'100e18',ink(p,n)),0,'stone',1.0,even=3)
    # Broken off at the wrist, with the pieces still keeping up.
    rr=random.Random(4); s=S()
    for i in range(9): a=tau*i/9+rr.random(); k=.10+.12*rr.random(); s.box((.03+.30*cos(a),1.02+.30*sin(a)+.05*i*.3,2.12+.45*rr.random()),(k,k*1.2,k),(rr.random()*3,rr.random()*3,0))
    m.add('root',rough(s,5,.03),worn(5,.6,.6),bevel=.02); dialface(m,(0,.845,.20),.30,(.10,0,0),(),.03); n_=S()
    for x,z,l,r in L_: n_.ball((x*1.42*1.03,.17,z-l*.955),(r*1.05,.16,.05),(-.5,0,0),10)
    m.add('root',n_,'0c0a14',kind='gloss')
@piece
def Cog(m):
    s=S(); gear(s,(0,0,0),1.0,.2,18,(pi/2,0,0),tooth=.13); m.add('root',s,brass(),bevel=.012,kind='metal'); b=S(); [b.torus((0,y,0),.66,.03,seg=40,sides=6) for y in(-.11,.11)]; b.ball((0,0,0),(.4,.34,.4),seg=14); m.add('root',b,EDGE,kind='metal'); h=S(); [h.ball((cos(tau*i/6)*.44,y,sin(tau*i/6)*.44),(.24,.05,.24),seg=10) for i in range(6) for y in(-.1,.1)]; m.add('root',h,'15121a',ao=0)
@piece
def Weight(m):
    s=S(); s.lathe([(.7,0),(.8,.1),(.8,1.5),(.66,1.62),(.3,1.7),(.14,1.9),(0,1.9)],seg=30); m.add('root',s,brass(),kind='metal'); b=S(); [b.torus((0,y,0),.8,.05,seg=36,sides=6) for y in(.2,1.4)]; b.torus((0,2.05,0),.18,.05,(pi/2,0,0),18,6); m.add('root',b,EDGE,kind='metal'); mark(m,(0,.8,.81),.34,(pi/2,0,0),1,.6)
@piece
def Hoop(m):
    s=S(); n=24
    for i in range(n): a=tau*i/n; s.box((sin(a)*1.0,cos(a)*1.0,0),(tau/n*.96,.13,.14),(0,0,-a))
    m.add('root',s,brass(),bevel=.012,kind='metal'); g=S(); g.torus((0,0,0),.91,.022,(pi/2,0,0),56,6); m.add('root',g,'ffe9bc',glow=.98,ao=0); b=S(); [b.box((sin(tau*i/12)*1.0,cos(tau*i/12)*1.0,.0),(.04,.15 if i%3 else .22,.18),(0,0,-tau*i/12)) for i in range(12)]; m.add('root',b,EDGE,kind='metal')
@piece
def Chevron(m):
    s=S(); [s.plate([(-.8,-.2),(0,.4),(.8,-.2),(.8,-.40),(0,.2),(-.8,-.40)],.04,(0,.04,.75*k),(-pi/2,0,0)) for k in(-1,0,1)]; m.add('root',s,'ffdf9a',glow=.95)

if __name__=='__main__':
    reset(); objs=[]
    for fn in made:
        m=Model(fn.__name__); fn(m); m.bake(16,.6); m.join(); o=[c for c in bpy.data.objects if c.parent==m.root and c.type=='MESH'][0]
        o.parent=None; bpy.data.objects.remove(m.root); o.name=fn.__name__; o.data.name='ride_'+o.name; objs.append(o)
    print('rides',{o.name:sum(len(p.vertices)-2 for p in o.data.polygons) for o in objs})
    export(os.path.join(OUT,'rides.glb'),objs)
