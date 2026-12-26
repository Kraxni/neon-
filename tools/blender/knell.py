"""The bell itself, seen from every hour and reached from none of them.

python knell.py [--shots DIR]
Mouth of radius 1 at y=0, crown at 1.8. Whatever has happened to it in an hour
is a separate piece with the same origin, so the game can hang one on it.
"""
import sys
from lands import *

def mouth(t):
    """Radius of the outside, from the lip (0) to the shoulder (1)."""
    rows=[(0,1.0),(.03,1.02),(.10,.985),(.22,.88),(.40,.765),(.62,.690),(.80,.640),(.92,.565),(1,.40)]
    for (a,r),(b,q) in zip(rows,rows[1:]):
        if t<=b: k=(t-a)/(b-a); k=k*k*(3-2*k)*.35+k*.65; return r+(q-r)*k
    return rows[-1][1]
TALL=1.55
def whole():
    m=solo('Bell'); s=Sketch(); n=40
    out=[(mouth(i/n),TALL*i/n) for i in range(n+1)]
    s.lathe([(.86,.0)]+out+[(.22,TALL+.055),(.0,TALL+.075)],(0,0,0),(0,0,0),seg=72)
    s.lathe([(.86,.0),(.84,.10),(.70,.42),(.60,1.0),(.52,1.34),(.0,1.46)],(0,0,0),(0,0,0),seg=48)
    m.add('root',rough(s,3,.010,2.6),lambda p,n:mix(mix('3a342c','a2926c',clamp(.36+.42*nz((p.x,p.y*1.7,p.z),2.2)+.22*n.y)),'56706a',.55*clamp(nz((p.x*1.2,p.y*.5,p.z*1.2),2.6,5)*1.8-.1)),kind='metal')
    b=Sketch()
    # Mouldings, in the pairs a founder makes them.
    for t,w in ((.045,.030),(.115,.018),(.36,.014),(.385,.022),(.78,.020),(.815,.012),(.90,.018)):
        b.torus((0,TALL*t,0),mouth(t)+.004,w,(0,0,0),seg=72,sides=6)
    # Twelve strokes round the waist. The thirteenth has been filed off.
    for j in range(13):
        a=tau*j/13; y0,y1=.44,(.72 if j%3==0 else .62)
        if j==9: continue
        q=[]
        for k in range(5): t=y0+(y1-y0)*k/4; r=mouth(t)+.006; q.append((sin(a)*r,TALL*t,cos(a)*r,.024*(1-abs(k-2)*.28)))
        b.tube(q,6)
    m.add('root',b,gilt('5a4e38','d6c08a'),kind='metal')
    # What it was hung by: six loops, and a beam that nothing holds up.
    c=Sketch()
    for j in range(6):
        a=tau*j/6; q=[]
        for k in range(9): t=k/8; r=.10+.20*sin(pi*t)**.8; q.append((sin(a)*r,TALL+.03+.30*t,cos(a)*r,.042))
        c.tube(q,7)
    c.lathe([(.0,0),(.16,.02),(.17,.10),(.09,.16),(.0,.17)],(0,TALL+.30,0),(0,0,0),seg=24)
    m.add('root',c,brass(),kind='metal')
    w=Sketch(); w.box((0,TALL+.58,0),(1.75,.21,.24)); w.box((0,TALL+.74,0),(1.05,.15,.20)); w.box((-.99,TALL+.58,0),(.24,.12,.12)); w.box((.99,TALL+.58,0),(.24,.12,.12))
    m.add('root',rough(w,8,.020),lambda p,n:mix('2c2422','6e5a4e',clamp(.35+.5*nz((p.x*1.4,p.y*6,p.z*6),2.0)+.25*n.y)),bevel=.03)
    i=Sketch()
    for x in(-.42,0,.42): i.box((x,TALL+.60,0),(.09,.34,.29))
    m.add('root',i,brass(),bevel=.012,kind='metal'); return m
def chains():
    """Cut, all of them, a long time ago and at the same height."""
    m=solo('Chains'); s=Sketch()
    for x,z,l,g in((-.86,.0,2.3,.10),(.86,.0,1.55,-.16),(-.36,.0,1.1,-.05),(.40,.0,2.9,.22)): chainlet(s,(x,TALL+.66,z),(x+g,TALL+.66+l,z+g*.4),.0,.085)
    m.add('root',s,brass(),kind='metal'); return m
def weed():
    """What the sea does with a thing it has had for long enough."""
    m=solo('Weed'); rr=random.Random(4); s=Sketch(); c=Sketch()
    for i in range(34):
        a=rr.random()*tau; t=.02+.75*rr.random()**1.6; r=mouth(t)+.01; x,z=sin(a)*r,cos(a)*r; y=TALL*t; l=.35+.9*rr.random(); w=rr.random()*6
        s.tube([(x*(1+.10*k/7)+.05*sin(w+k*1.1),y-l*k/7,z*(1+.10*k/7)+.05*cos(w+k*1.3),.022*(1-.75*k/7)) for k in range(8)],5)
    for i in range(46):
        a=rr.random()*tau; t=.03+.5*rr.random()**1.5; r=mouth(t); z=.035+.055*rr.random(); boulder(c,(sin(a)*r,TALL*t,cos(a)*r),(z,z*.8,z),(rr.random()*6,rr.random()*6,0),i,10)
    m.add('root',s,lambda p,n:mix('1f3a3a','4f8a78',clamp(.4+.5*n.y+.3*nz((p.x,p.y,p.z),4)))); m.add('root',c,lambda p,n:mix('5e7a78','cfe0d2',clamp(.4+.5*n.y))); return m
def roots():
    """Something grew down through it, and then round it, and then stopped."""
    m=solo('Roots'); rr=random.Random(9); s=Sketch()
    for i in range(11):
        a=tau*i/11+.3*rr.random(); turnt=(.7+1.5*rr.random())*(1 if i%2 else -1); q=[(sin(a)*.10,TALL+.95+.5*rr.random(),cos(a)*.10,.075)]
        for k in range(1,15):
            t=1-k/13.0; b=a+turnt*(k/14)+.16*sin(k*1.3+i)
            if t>=0: r=mouth(max(0,t))+.035+.015*sin(k*2+i); y=TALL*t
            else: r=.86; y=-.30-.5*rr.random()
            q.append((sin(b)*r,y,cos(b)*r,.078*(1-.055*k)))
        s.tube(q,7)
        for k in(5,8,11):
            x,y,z,_=q[k]; w=rr.random()*tau; s.tube([(x,y,z,.03),(x*1.12+.10*sin(w),y-.12,z*1.12+.10*cos(w),.02),(x*1.20+.20*sin(w),y-.40,z*1.20+.2*cos(w),.006)],5)
    m.add('root',rough(s,5,.02,5),lambda p,n:mix('2a221c','7d7a4e',clamp(.32+.45*n.y+.35*nz((p.x,p.y,p.z),3)))); lv=Sketch()
    for i in range(60):
        a=rr.random()*tau; t=.15+.95*rr.random(); r=mouth(min(1,t))+.05; frond(lv,(sin(a)*r,TALL*t,cos(a)*r),pi/2-a+(rr.random()-.5),.13+.10*rr.random(),.55)
    m.add('root',lv,lambda p,n:mix('3c4a2a','8a9a4e',clamp(.4+.4*n.y))); return m
def bolt():
    """It came down once and is still coming down."""
    m=solo('Bolt'); rr=random.Random(12); s=Sketch()
    def fork(p,d,l,r,deep):
        q=[(p[0],p[1],p[2],r)]; x,y,z=p; n=6
        for k in range(1,n+1): x+=d[0]*l/n+(rr.random()-.5)*.24*l/2; y+=d[1]*l/n; z+=d[2]*l/n+(rr.random()-.5)*.16*l/2; q.append((x,y,z,r*(1-.8*k/n) if deep else r*(1-.35*k/n)))
        s.tube(q,5)
        for _ in range(2 if deep<2 else 0): i=1+int(rr.random()*4); fork(q[i][:3],(d[0]+(rr.random()-.5)*1.8,d[1],d[2]+(rr.random()-.5)*.8),l*.42,r*.5,deep+1)
    fork((.9,4.6,.2),(-.16,-1,0),2.9,.050,0); fork((.52,1.66,.50),(.10,-1,.16),1.0,.034,1); fork((.62,1.0,.52),(-.2,-1,.2),1.5,.022,1)
    m.add('root',s,'d0c8ff',glow=.95,ao=0,kind='gloss'); return m
def halo():
    """The day, round it, with nowhere to put the last of it."""
    m=solo('Halo'); s=Sketch(); M=turn((.30,0,.16)).to_4x4(); b=Sketch()
    for R,w in((1.62,.020),(1.50,.010)): s.torus((0,.80,0),R,w,(.30,0,.16),seg=110,sides=6)
    for j in range(60):
        a=tau*j/60; L0,L1=(1.36,1.62) if j%15==0 else ((1.44,1.62) if j%5==0 else (1.52,1.60)); p=M@Vector((sin(a)*L0,0,cos(a)*L0)); q=M@Vector((sin(a)*L1,0,cos(a)*L1))
        b.tube([(p.x,p.y+.80,p.z,.016 if j%5==0 else .007),(q.x,q.y+.80,q.z,.016 if j%5==0 else .007)],5)
    m.add('root',s,brass(),kind='metal'); m.add('root',b,gilt('7a6a48','ffe0a0'),glow=.35,kind='metal'); return m
def cracked():
    """Lip and all. The pieces have not finished leaving."""
    m=solo('Broken'); s=Sketch(); rr=random.Random(21)
    for i in range(15):
        a=.35+(rr.random()-.5)*1.1; d=1.12+.65*rr.random(); z=.05+.13*rr.random()**2
        boulder(s,(sin(a)*d,.05+.85*rr.random(),cos(a)*d),(z*1.5,z*1.1,z*.5),(rr.random()*6,rr.random()*6,rr.random()*6),40+i,12)
    m.add('root',s,brass(),kind='metal'); c=Sketch(); q=[]
    for k in range(9): t=k/8*.72; r=mouth(t)+.004; a=.35+.13*sin(k*2.6)+.05*k/8; q.append((sin(a)*r,TALL*t-.01,cos(a)*r,.036*(1-k/9.5)))
    c.tube(q,6); m.add('root',c,'ffbe6a',glow=.9,ao=0); return m
def main():
    reset(); made=[]
    for f in(whole,chains,weed,roots,bolt,halo,cracked):
        m=f(); print(f.__name__,flush=True); m.bake(18,.5); m.join(); o=[c for c in bpy.data.objects if c.parent==m.root and c.type=='MESH'][0]
        w=o.matrix_world.copy(); o.parent=None; o.data.name='knell_'+m.root.name.split('_')[0]; made.append((f.__name__,o)); bpy.data.objects.remove(m.root)
    for (n,o),k in zip(made,('Bell','Chains','Weed','Roots','Bolt','Halo','Broken')): o.name=k
    print({o.name:sum(len(p.vertices)-2 for p in o.data.polygons) for _,o in made})
    export(os.path.join(OUT,'knell.glb'),[o for _,o in made])
if __name__=='__main__': main()
