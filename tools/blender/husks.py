"""The husks: python husks.py [names] [--shots folder]

Minutes that have been used too often. Under the cloth, the stone or the iron
there is always the same thing: the dial of a clock with its numbers still on
it, and a hole where somebody pulled out the hands. Something is alight at the
bottom of the hole, in the colour of the hour it was taken from.
Joints keep the names game/foe.gd bends: head, arm_l/r, foot_l/r, wing_l/r...
"""
import os, sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from forge import *
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../art/story')
VOID='060509'
def clamp(t,a=0.0,b=1.0): return max(a,min(b,t))
def lerp_(a,b,t): return a+(b-a)*t
def two(fn):
    for s,k in((-1,'r'),(1,'l')): fn(s,k)
# Specks finer than the points that carry them would only come out as dirt.
def nz(p,k=1.0,s=0): return (1 if k<9 else 9/k*.45)*noise.noise(Vector((p[0]*k+s*7.3,p[1]*k+s*3.1,p[2]*k-s*5.7)))

# --- What they are made of ------------------------------------------------------
def ash(ac='5a5570',lo=0.0,hi=1.5,deep='1c1a25',top='736d80',dust='a89f99',s=0):
    """Cloth that has been outside a long time: the hour's colour soaked in at
    the hem, and the dust of the road over it."""
    def f(p,n):
        c=mix(deep,top,clamp(.30+.55*n.y+.42*nz(p,4,s)+.22*nz(p,15,s))); hem=clamp((lo+.42*(hi-lo)-p.y)/(.42*(hi-lo))); c=mix(c,ac,.16+.34*hem)
        return mix(c,dust,.55*hem**1.6*clamp(.35+nz(p,11,s+2)))
    return f
def iron(lo='17171d',hi='74717c',rust='6a4436',s=0): return lambda p,n: mix(mix(lo,hi,clamp(.28+.45*n.y+.45*nz(p,7,s)+.25*nz(p,24,s))),rust,.55*clamp(nz(p,5,s+4)*2.2))
def stone(lo='3f3c42',hi='aaa39c',s=0,moss=None):
    def f(p,n):
        c=mix(lo,hi,clamp(.36+.42*n.y+.45*nz(p,4,s)+.28*nz(p,18,s))); return mix(c,moss,.7*clamp(n.y*1.2-.35+nz(p,6,s+3)*1.4)) if moss else c
    return f
def bronze(): return gilt('3a342c','a2926c')
def patina(s=0,green='5d7d74'):
    g=bronze(); f=lambda p,n: mix(g(p,n) if callable(g) else g,green,.75*clamp(.10+1.5*nz(p,4,s)+.6*nz(p,15,s)-.2*n.y)); f.metal=True; return f
def bone(p,n): return mix('8a7f74','efe6d8',clamp(.52+.42*n.y+.16*n.z+.35*nz(p,8)))
def enamel(p,n): return mix('a59a90','f1eadf',clamp(.62+.30*n.y+.16*n.z+.40*nz(p,5,1)+.20*nz(p,20,1)))

class Mask:
    """A domed dial. shape(a) says how far out it goes; at(x,y) finds its surface."""
    def __init__(self,c,w,h,dome,shape=None,tilt=0.0):
        self.c=Vector(c); self.w=w; self.h=h; self.dome=dome; self.shape=shape or (lambda a:1.0); self.M=turn((tilt,0,0)).to_3x3()
    def edge(self,a): k=self.shape(a); return Vector((self.w*k*cos(a),self.h*k*sin(a),0))
    def at(self,x,y,lift=0.0):
        a=math.atan2(y/self.h,x/self.w); k=self.shape(a); r=clamp(math.hypot(x/self.w,y/self.h)/k)
        return self.c+self.M@Vector((x,y,self.dome*math.sqrt(max(0,1-r**2.4))+lift))
    def patch(self,m,pv,pts,paint=VOID,lift=.007,rings=4,**k):
        s=Sketch(); n=len(pts); cx=sum(p[0] for p in pts)/n; cy=sum(p[1] for p in pts)/n; prev=None
        mid=s.bm.verts.new(TO@self.at(cx,cy,lift))
        for r in range(1,rings+1):
            t=r/rings; ring=[s.bm.verts.new(TO@self.at(cx+(x-cx)*t,cy+(y-cy)*t,lift*(1 if r<rings else -.8))) for x,y in pts]
            for i in range(n):
                j=(i+1)%n
                s.bm.faces.new((mid,ring[i],ring[j])) if prev is None else s.bm.faces.new((prev[i],ring[i],ring[j],prev[j]))
            prev=ring
        m.add(pv,s,paint,ao=0,**({'kind':'matte'}|k))
def dial(m,pv,c,w,h,dome,ac,tilt=0.0,gone=.95,shape=None,hole=.17,seed=1,paint=enamel,rim=None):
    """The one thing they all have. gone: where a piece has broken off the edge."""
    base=shape or (lambda a:1.0)
    def sh(a):
        if gone is None: return base(a)
        d=(a-gone+pi)%tau-pi; return base(a)*(1-(.24+.07*sin(a*23))*math.exp(-(d/.24)**4))
    M=Mask(c,w,h,dome,sh,tilt); s=Sketch(); R=9; N=64; g=[]
    m.dials=getattr(m,'dials',[])+[dict(pv=pv,c=M.c,w=w,h=h,dome=dome,M=M.M,ac=ac)]
    for r in range(R+1):
        t=r/R; ring=[]
        for i in range(N): e=M.edge(tau*i/N)*t; ring.append(s.bm.verts.new(TO@(M.c+M.M@Vector((e.x,e.y,dome*math.sqrt(max(0,1-t**2.4)))))))
        g.append(ring)
    for back,z in((1.03,-.03),(.9,-.075),(.02,-.09)): g.append([s.bm.verts.new(TO@(M.c+M.M@(M.edge(tau*i/N)*back+Vector((0,0,z))))) for i in range(N)])
    for a,b in zip(g,g[1:]):
        for i in range(N): s.bm.faces.new((a[i],b[i],b[(i+1)%N],a[(i+1)%N]))
    bmesh.ops.remove_doubles(s.bm,verts=s.bm.verts,dist=1e-5); m.add(pv,s,paint,ao=.7,kind='stone')
    k=min(w,h); u=k*hole
    # Twelve numbers, cut as strokes: one, two or three to a place.
    for i in range(12):
        a=pi/2-tau*i/12; e=M.edge(a)
        if gone is not None and abs((a-gone+pi)%tau-pi)<.26: continue
        d=Vector((-e.y,e.x,0)).normalized(); marks=(-1,1) if i%3==0 else (0,)
        for q in marks:
            o=d*q*k*.055; b=d*k*(.024 if i%3==0 else .019); lo,hi=(.70,.90) if i%3==0 else (.76,.89)
            M.patch(m,pv,[(e.x*lo+o.x-b.x*.6,e.y*lo+o.y-b.y*.6),(e.x*hi+o.x-b.x,e.y*hi+o.y-b.y),(e.x*hi+o.x+b.x,e.y*hi+o.y+b.y),(e.x*lo+o.x+b.x*.6,e.y*lo+o.y+b.y*.6)],'2d2830',.004,2)
    # Two circles scratched by the hands as they came out.
    for r,q in((.56,.006),(.40,.0045)):
        P=[(*M.at(w*r*cos(a),h*r*sin(a),.001),q*k/.3) for a in [tau*i/40 for i in range(41)]]; m.add(pv,Sketch().tube(P,4),'6d6267',ao=0)
    ring=lambda r,j=0: [(r*cos(tau*i/22)*(1+j*sin(i*2.7)),r*sin(tau*i/22)*(1+j*sin(i*1.9))) for i in range(22)]
    M.patch(m,pv,ring(u*1.42,.10),'3b2f35',.006,2); M.patch(m,pv,ring(u*1.12,.05),ac,.010,2,glow=.95); M.patch(m,pv,ring(u*.86,.05),VOID,.016,2)
    # Cracks from the hole outwards.
    random.seed(seed)
    for j in range(4):
        a=random.uniform(0,tau) if j or gone is None else gone; r=u*1.2; P=[]
        for i in range(6): P.append((r*cos(a),r*sin(a))); r+=(k*.95-u)/5.2*random.uniform(.7,1.15)*(1 if j<2 else .6); a+=random.uniform(-.24,.24)
        P=[(x*w/k,y*h/k) for x,y in P]; m.add(pv,Sketch().tube([(*M.at(x,y,.002),k*.030*(1-i/6)+.0025) for i,(x,y) in enumerate(P)],5),'2a2329',ao=0)
    if rim: m.add(pv,Sketch().tube([(*(M.c+M.M@(M.edge(tau*i/48)*1.05)),k*.055) for i in range(49)],8),rim)
    return M
def cowl(m,pv,c,w,h,paint,depth=.30,peak=(0,.12,-.10),thick=.045,fuse=.022,tris=2000,tilt=0.0,fall=.0):
    """A hood round a dial at c, w by h, with its point thrown back."""
    c=Vector(c); s=Sketch(); s.ball(c+Vector((0,.01,-depth*.98)),(w*2.36,h*2.34,depth*1.9))
    T=turn((tilt,0,0)).to_3x3(); P=[]
    for i in range(33):
        a=tau*i/32; up=max(0,sin(a)); P.append((*(c+T@Vector((w*1.10*cos(a)*(1-.10*up),h*(1.09+.10*up**3)*sin(a),.035+.05*up-.03*abs(cos(a))))),thick*(1+.25*up)))
    s.limb(P,10); top=c+Vector((0,h*1.12,-depth*.55)); q=Vector(peak)
    s.limb([(*top,w*.62),(*(top+q*.5),w*.40),(*(top+q),w*.12)],12)
    # Folds from the point down to the nape.
    for k in (-1,1):
        for j,b in enumerate((.35,.75)): s.limb([(*(top+q*.35+Vector((k*w*.2,0,0))),.022),(c.x+k*w*(.9+.1*j),c.y+h*(.55-.5*j),c.z-depth*b,.032),(c.x+k*w*(1.0+.05*j),c.y-h*(.55+.2*j),c.z-depth*b*.9,.020)],8)
    if fall: s.limb([(c.x,c.y-h*.6,c.z-depth,w*.8),(c.x,c.y-h*.8-fall,c.z-depth*1.1,w*1.15)],14)
    m.add(pv,s,paint,fuse=fuse,smooth=4,tris=tris,kind='cloth')

def cloak(m,pv,rows,paint,tears=9,depth=.12,seg=72,c=(0,0),squash=1.0,sway=.0,sharp=1.6,kind='cloth',seed=1,fold=.08,lining='0e0d13',ember=None,raw=True,**k):
    # rows: (radius,height,z shift) from the neck down; the hem is torn. ember:
    # a thread of the hour's colour still going out along it.
    if raw:
        # A cloth falls in a curve: one more turn of it between any two given.
        from sculpt import curve as through
        rows=[tuple(p) for p in through(rows,len(rows)*2-1).tolist()]
    if lining:
        # The inside follows every fold of the outside, a finger's width behind it.
        inner=[]
        for j,(r,y,z) in enumerate(rows):
            a,b=rows[max(0,j-1)],rows[min(len(rows)-1,j+1)]; dr,dy=b[0]-a[0],b[1]-a[1]; l=math.hypot(dr,dy) or 1; e=.010+.022*r; inner.append((r-e*abs(dy)/l,y-e*abs(dr)/l+(.02*abs(dy)/l if j==len(rows)-1 else 0),z))
        cloak(m,pv,inner,lining,tears,depth,seg,c,squash,sway,sharp,kind,seed,fold,None,raw=False)
    if lining and fold:
        # Shade lies in the valleys, deeper towards the hem.
        cloth=paint; hi,lo=rows[0][1],rows[-1][1]
        def paint(p,n):
            t=clamp((hi-p.y)/(hi-lo)); a=math.atan2((p.z-c[1]-lerp_(rows[0][2],rows[-1][2],t))/squash,p.x-c[0]); v=1-abs(sin(a*tears*.5+seed)); q=cloth(p,n) if callable(cloth) else cloth
            return mix(q,'0d0b14',clamp(fold*9)*(.25+.40*t)*v**2.2)
        if metallic(cloth): paint.metal=True
    if ember:
        low=rows[-1][1]; old=paint; edge=lambda p: clamp((low-depth*.10-p.y)/(depth*.5))
        paint=lambda p,n: mix(old(p,n) if callable(old) else old,ember,edge(p)**1.2); k['glow']=lambda p,n: .75*edge(p)**1.5
    s=Sketch(); g=[]; n=len(rows)
    for j,(r,y,z) in enumerate(rows):
        t=j/(n-1); ring=[]
        for i in range(seg):
            a=tau*i/seg; w=1+fold*(.3+t)*(abs(sin(a*tears*.5+seed))**.7*2-1.2)+.025*sin(a*3+seed*2)
            tooth=abs(((a*tears/tau+.13*sin(a*2+seed))%1)*2-1)**sharp
            ring.append(s.bm.verts.new(TO@Vector((c[0]+r*w*cos(a),y-depth*(tooth-.35+.45*sin(a*2+seed)+.2*sin(a*7+seed))*t**4,c[1]+z+r*w*sin(a)*squash))))
        g.append(ring)
    for a,b in zip(g,g[1:]):
        for i in range(seg): s.bm.faces.new((a[i],b[i],b[(i+1)%seg],a[(i+1)%seg]))
    m.add(pv,s,paint,kind=kind,ao=.8,**k)
def horn(pts,sides=12): return Sketch().tube(pts,sides)
def curve(a,b,c,r0,r1,n=12,power=1.0):
    A,B,C=Vector(a),Vector(b),Vector(c); return [(*(A*(1-t)**2+B*2*t*(1-t)+C*t*t),r0+(r1-r0)*t**power) for t in [i/n for i in range(n+1)]]
def bell(m,pv,p,r,rot=(0,0,0),paint=None,inner=None,band=True):
    s=Sketch().lathe([(0,.0),(.32*r,-.02*r),(.62*r,-.2*r),(.74*r,-.62*r),(.84*r,-1.0*r),(1.06*r,-1.24*r),(1.02*r,-1.3*r),(.86*r,-1.18*r),(.66*r,-.7*r),(.4*r,-.3*r),(0,-.22*r)],p,rot,36); m.add(pv,s,paint or patina(),kind='metal')
    R=turn(rot).to_3x3()
    if band:
        for y,q in((-.30,.67),(-.88,.82)): m.add(pv,Sketch().torus(Vector(p)+R@Vector((0,y*r,0)),q*r,.030*r,rot),bronze())
    if inner: m.add(pv,Sketch().ball(Vector(p)+R@Vector((0,-.95*r,0)),.62*r),inner,glow=.6)
def claws(m,pv,p,s_,k=1.0,n=4,paint=bone,down=(0,-.17,.07),spread=.06):
    """One hand, all bone and in one piece: a narrow back that comes out of the
    sleeve, knuckles, fingers a joint too long, and a thumb on the inside."""
    p=Vector(p); d=Vector(down)*k; e=d.normalized(); up=Vector((0,-e.z,e.y)); up=up if up.z+.4*up.y>0 else -up; X=Vector((1,0,0))
    if abs(e.x)>.6: X=Vector((0,0,-1 if e.x>0 else 1)); up=X.cross(e); up=up if up.y>0 else -up; X=(X-e*X.dot(e)).normalized(); s_=1
    at=lambda x,y,z: p+X*x*k+e*y*k+up*z*k; L=d.length/k; c=Clay(.013*k)
    c.limb([(*at(0,-.055,0),.027*k),(*at(0,-.01,.002),.026*k)],k=.02*k)
    half=spread*(n-1)*.36
    for i in range(n):
        q=(i-(n-1)/2); x=q*spread; l=1-.15*abs(q); y=.052-.007*q*q
        # The back of the hand is the bones of it, close together.
        c.limb([(*at(x*.30,-.004,.004),.019*k),(*at(x*.72,y,.012),.0185*k)],k=.020*k)
        c.limb([(*at(x*.72,y,.012),.0205*k),(*at(x*1.02,y+(L*1.05*l-y)*.40,.046),.0145*k)]); c.limb([(*at(x*1.02,y+(L*1.05*l-y)*.40,.046),.0175*k),(*at(x*1.04,y+(L*1.05*l-y)*.72,.038),.0125*k),(*at(x*.94,L*1.08*l,.0),.0035*k)])
    t=-s_; c.limb([(*at(t*.018,.0,.004),.020*k),(*at(t*(half+.034),.040,.030),.0165*k)],k=.018*k); c.limb([(*at(t*(half+.034),.040,.030),.0175*k),(*at(t*(half+.040),.092,.052),.0125*k),(*at(t*(half+.026),.142,.046),.003*k)])
    m.add(pv,c,(lambda q,n_: mix(paint(q,n_) if callable(paint) else paint,'2a2430',.55*clamp(1-((q-p).dot(e)/k+.045)/.075))),step=.0052*k,tris=560+130*(n-4),even=3)
def arm(m,k,pts,paint,wrap='8d857c',hand=None,s_=1,grip=1.0,down=(0,-.17,.07),n=4,fuse=.018):
    s=Sketch().limb(pts,12); m.add('arm_'+k,s,paint,fuse=fuse,smooth=3,tris=900,kind='cloth')
    a,b=Vector(pts[-2][:3]),Vector(pts[-1][:3]); ra,rb=pts[-2][3],pts[-1][3]
    if wrap:
        # A strip of linen, each turn lying half over the last one.
        s=Sketch(); prev=None; d=(b-a).normalized(); u=d.cross(Vector((0,0,1))).normalized(); v=d.cross(u); far=(b-a).length*.70; N=108; pitch=far/6; half=pitch*.62
        for i in range(N+1):
            t=i/N; w=t*6*tau; g=min(1,t*14,(1-t)*14); o=.30*(b-a).length+far*t+.10*pitch*sin(t*31+s_); r=lambda x: lerp_(ra,rb,clamp(x/(b-a).length))*1.03; q=u*cos(w)+v*sin(w); row=[]
            for y,z in((-half,.001),(-half*.86,.0095),(half*.7,.0125),(half,.004)): row.append(s.bm.verts.new(TO@(a+d*(o+y*(.4+.6*g))+q*(r(o+y)+z*(.5+.5*g)))))
            if prev: [s.bm.faces.new((prev[j],row[j],row[j+1],prev[j+1])) for j in range(3)]
            prev=row
        m.add('arm_'+k,s,lambda p,n: mix('4c4642',wrap,clamp(.42+.5*n.y+.5*nz(p,16))),kind='cloth')
    if hand!=False: claws(m,'arm_'+k,b+(b-a).normalized()*.02,s_,grip,n,bone,down)
def chain(m,pv,a,b,sag=.1,r=.030,n=0,paint=None):
    A,B=Vector(a),Vector(b); n=n or max(3,int((B-A).length/(r*2.3))); s=Sketch()
    P=[A.lerp(B,i/n)-Vector((0,sag*4*(i/n)*(1-i/n),0)) for i in range(n+1)]
    for i,(p,q) in enumerate(zip(P,P[1:])):
        d=(q-p); yaw=math.atan2(d.x,d.z); pitch=math.atan2(math.hypot(d.x,d.z),d.y); s.torus((p+q)/2,r,r*.30,(pitch,yaw,0) if i%2 else (pitch,yaw,0),seg=12,sides=6,squash=(.72,1.25) if i%2 else (1,1))
    m.add(pv,s,paint or iron(),kind='metal')
def broken_ring(m,pv,c,R,t,rot=(0,0,0),gap=(.6,1.5),paint=None,ticks=True):
    """The rim of something larger: twelve strokes less however many are lost."""
    c=Vector(c); T=turn(rot).to_3x3(); P=[]; n=44
    for i in range(n+1): a=gap[1]+(tau-(gap[1]-gap[0]))*i/n; P.append((*(c+T@Vector((R*sin(a),R*cos(a),0))),t*(1 if 0<i<n else .55)))
    s=Sketch().tube(P,8)
    if ticks:
        for i in range(12):
            a=tau*i/12
            if gap[0]-.06<a<gap[1]+.06: continue
            l=t*(3.4 if i%3==0 else 2.0); s.tube([(*(c+T@Vector(((R+t*.4)*sin(a),(R+t*.4)*cos(a),0))),t*.42),(*(c+T@Vector(((R+l)*sin(a),(R+l)*cos(a),0))),t*.26)],6)
    m.add(pv,s,paint or bronze(),kind='metal')
def slab(m,pv,p,size,rot=(0,0,0),paint=None,b=.03,r=0): m.add(pv,Sketch().box(p,size,rot),paint or stone(),bevel=b,kind='stone')
def foot(m,k,s_,x,y,r,paint,long=.26,z=0.0): m.add('foot_'+k,Sketch().limb([(x*s_,y,z,r),(x*1.03*s_,.10,z+.02,r*.78)],12).ball((x*1.03*s_,.055,z+long*.30),(r*1.9,.11,long)),paint,fuse=.020,smooth=3,tris=360,kind='cloth')
def strips(m,pv,pts,l,w,paint,seed=1):
    """Rags on a line."""
    random.seed(seed)
    for x,y,z in pts:
        h=l*random.uniform(.6,1.2); q=random.uniform(-.03,.03); W=w*random.uniform(.7,1.2); s=Sketch(); prev=None
        for i in range(7): t=i/6; k=W*(1-.35*t)*(1 if i<6 else .15); o=(x+q*t*2,y-h*t,z+.03*sin(t*5+seed+x*9)); now=[s.bm.verts.new(TO@Vector((o[0]+a*k,o[1],o[2]+.004*b))) for a,b in((-1,-1),(1,-1),(1,1),(-1,1))]; prev and [s.bm.faces.new((prev[j],now[j],now[(j+1)%4],prev[(j+1)%4])) for j in range(4)]; prev=now
        m.add(pv,s,paint,kind='cloth',ao=.6)
def flame(m,pv,p,h,w,ac,core='fff0cf'):
    """One teardrop, leaning a little; the light is a colour inside it, not a second shape."""
    x,y,z=p; s=Sketch(); g=[]; N=24; J=22
    for j in range(J+1):
        t=j/J; r=w*1.06*sin(pi*min(1,t*1.02+.0)**.62)**.9*(1-.18*t)+.0012; lean=w*(.42*sin(t*pi*.9)*t-.30*t**3)
        g.append([s.bm.verts.new(TO@Vector((x+lean+r*cos(tau*i/N),y+h*t,z+r*sin(tau*i/N)))) for i in range(N)])
    for a_,b_ in zip(g,g[1:]):
        for i in range(N): s.bm.faces.new((a_[i],b_[i],b_[(i+1)%N],a_[(i+1)%N]))
    s.bm.faces.new(g[0]); s.bm.faces.new(g[-1])
    m.add(pv,s,lambda q,n: mix(core,ac,clamp(((q.y-y)/h-.10)*1.9)**.8),kind='gloss',glow=.95)

# --- The first hours -----------------------------------------------------------
def blot():
    # It kneels, even when it walks.
    m=Model('blot'); b=m.pivot; b('body','root',(0,.5,0)); b('head','body',(0,.86,.05)); b('tail','body',(0,.62,-.42))
    two(lambda s,k:(b('arm_'+k,'body',(.4*s,.76,.08)),b('foot_'+k,'root',(.24*s,.3,0))))
    A='e07a48'; body=ash('6a4a44',.1,1.3)
    m.add('body',Sketch().limb([(0,.42,-.02,.34),(0,.72,-.12,.36),(0,.98,-.10,.27),(0,1.06,.08,.17)],16).limb([(-.36,.90,-.02,.15),(0,.98,-.12,.24),(.36,.90,-.02,.15)],14),body,fuse=.028,smooth=5,tris=1800,kind='cloth')
    cloak(m,'body',[(.40,1.00,-.08),(.50,.84,-.08),(.54,.62,-.07),(.60,.40,-.06),(.68,.17,-.07)],body,11,.20,squash=.92,seed=2,ember=A)
    # The back is one long ridge, like something carried under the cloth.
    for i in range(5): t=i/4; m.add('body',horn(curve((0,1.14-.62*t,-.36-.10*sin(t*3)),(0,1.18-.60*t,-.46-.12*sin(t*3)),(0,1.10-.62*t,-.55-.12*sin(t*3)),.045,.006,6),8),bone)
    m.add('tail',Sketch().limb([(0,.62,-.40,.16),(.03,.42,-.66,.10),(-.02,.24,-.92,.05),(.04,.14,-1.12,.010)],12),body,fuse=.020,smooth=3,tris=600,kind='cloth')
    dial(m,'head',(0,.96,.33),.29,.31,.10,A,-.10,2.2,seed=3); cowl(m,'head',(0,.96,.30),.29,.31,body,.27,(0,.16,-.24))
    def side(s_,k):
        arm(m,k,[(.36*s_,.84,.02,.125),(.56*s_,.62,.14,.080),(.55*s_,.40,.34,.055)],body,s_=s_,grip=1.35,down=(0,-.19,.10)); foot(m,k,s_,.24,.32,.10,ash(s=3),.34)
    two(side); return m
def inkling():
    # A minute, or most of one. Someone blew it out.
    m=Model('inkling'); b=m.pivot; b('body','root',(0,.34,0)); b('head','body',(0,.5,.0)); two(lambda s,k:(b('foot_'+k,'root',(.14*s,.22,0)),b('arm_'+k,'body',(.3*s,.46,.05))))
    A='c9a0ff'; body=ash('5c4a72',.05,1.0)
    dial(m,'head',(0,.55,.24),.235,.25,.08,A,.05,.7,seed=5,hole=.2); cowl(m,'head',(0,.55,.21),.235,.25,body,.23,(.05,.30,-.16),.038,tris=1500)
    cloak(m,'body',[(.22,.50,-.02),(.29,.38,-.02),(.32,.24,-.02),(.37,.09,-.03)],body,9,.14,48,seed=4,ember=A)
    # What is left of its light: a wick, and the smoke of it.
    m.add('head',Sketch().tube(curve((.05,1.10,-.17),(.10,1.26,-.20),(.02,1.40,-.12),.020,.004,10),6),'8c8496',kind='cloth'); m.add('head',Sketch().ball((.05,1.10,-.17),.07,seg=10),A,glow=.9)
    def side(s_,k):
        foot(m,k,s_,.14,.22,.055,'17161e',.18); m.add('arm_'+k,horn([(.27*s_,.46,.05,.05),(.42*s_,.38,.13,.032),(.46*s_,.30,.22,.022)],8),body,kind='cloth'); claws(m,'arm_'+k,(.46*s_,.30,.23),s_,.55,3)
    two(side); return m
def quill():
    # It keeps the minutes. All of them are the same.
    m=Model('quill'); b=m.pivot; b('body','root',(0,.6,0)); b('head','body',(0,1.36,.02)); b('hem','body',(0,.72,0))
    two(lambda s,k:(b('arm_'+k,'body',(.24*s,1.2,.03)),b('foot_'+k,'root',(.12*s,.34,0)))); b('crest','head',(0,1.72,-.1))
    A='58c8bc'; body=ash('2f5f60',.05,1.4)
    cloak(m,'body',[(.11,1.38,0),(.22,1.27,-.01),(.25,1.10,0),(.21,.92,0),(.23,.76,0)],body,8,0,squash=.86,fold=.05)
    cloak(m,'hem',[(.21,.92,0),(.26,.74,0),(.33,.52,-.03),(.42,.30,-.07),(.53,.08,-.12)],body,10,.22,squash=.9,seed=3,fold=.10,ember=A)
    # Everything it has written down, tied round its waist.
    strips(m,'body',[(-.17,.90,.17),(-.06,.89,.21),(.06,.89,.21),(.17,.90,.17),(-.22,.90,-.02),(.22,.90,-.02),(.10,.90,-.20),(-.10,.90,-.20)],.52,.042,lambda p,n: mix('9a9083','e8dfcf',clamp(.6+.4*nz(p,8)-.5*(abs((p.y*26)%1-.5)<.14))),4)
    m.add('body',Sketch().torus((0,.91,0),.215,.020,squash=(1,.86)),'4a3a34',kind='cloth')
    s=Sketch(); s.limb([(-.26,1.30,-.02,.075),(0,1.34,-.09,.12),(.26,1.30,-.02,.075)],12); s.limb([(0,1.30,-.08,.13),(0,1.42,-.06,.09)],12); m.add('body',s,body,fuse=.02,smooth=3,tris=900,kind='cloth')
    nar=lambda a:1+.20*clamp(-sin(a))**5-.16*clamp(-sin(a))*abs(cos(a))
    dial(m,'head',(0,1.66,.13),.165,.31,.10,A,-.06,2.5,nar,hole=.24,seed=7); cowl(m,'head',(0,1.68,.10),.165,.29,body,.20,(0,.10,-.20),.034,.018,1700)
    # The pen went in at the back and has not come out.
    m.add('crest',Sketch().tube([(0,1.70,-.06,.016),(0,2.06,-.24,.020),(0,2.58,-.50,.010)],8),bronze()); m.add('crest',Sketch().plate([(0,0),(.055,.12),(.062,.22),(.03,.34),(0,.62),(-.03,.34),(-.062,.22),(-.055,.12)],.022,(0,2.10,-.26),(-.46,0,0)),iron(s=2),bevel=.006,kind='metal'); m.add('crest',Sketch().torus((0,2.29,-.353),.030,.011,(pi/2-.46,0,0)),A,glow=.7)
    def side(s_,k):
        arm(m,k,[(.24*s_,1.28,-.01,.070),(.39*s_,1.02,.02,.045),(.34*s_,.80,.22,.034)],body,s_=s_,grip=1.15,down=(0,-.20,.05)); foot(m,k,s_,.12,.34,.05,'17161e',.24)
    two(side); return m
def beetle():
    # It was a lid once. What it was the lid of is not known.
    m=Model('beetle'); b=m.pivot; b('body','root',(0,.5,0)); b('head','body',(0,.62,.5)); b('key','body',(0,1.32,-.22))
    two(lambda s,k:(b('arm_'+k,'body',(.5*s,.5,.34)),b('foot_'+k,'root',(.44*s,.36,-.12)),b('shell_'+k,'body',(.1*s,1.08,.34))))
    A='f0a050'; m.add('body',Sketch().ball((0,.56,-.08),(1.0,.66,1.2)).ball((0,.60,.34),(.74,.54,.5)),iron('121117','4a4650'),fuse=.035,smooth=4,tris=1500,kind='matte')
    def side(s_,k):
        # Half of a great worn dome each, with its figures still on it.
        s=Sketch(); g=[]; R=10; N=18
        for i in range(R+1):
            v=i/R*.5*pi; ring=[]
            for j in range(N+1):
                a=-pi/2+pi*j/N; r=sin(v); q=Vector((s_*(.045+.66*r*cos(a)**1.0),.50+.80*cos(v)**.8*(1-.10*sin(a)),-.12+.86*r*sin(a))); e=1-.035*(abs(((a/pi*6+.5)%1)-.5)<.07)*(i>3)-.03*(i in(4,8)); ring.append(s.bm.verts.new(TO@Vector((s_*.045+(q.x-s_*.045)*e,.5+(q.y-.5)*e,q.z*e))))
            g.append(ring)
        for a_,b_ in zip(g,g[1:]):
            for j in range(N): s.bm.faces.new((a_[j],b_[j],b_[j+1],a_[j+1]))
        bmesh.ops.remove_doubles(s.bm,verts=s.bm.verts,dist=1e-4); s.thick(.05); m.add('shell_'+k,s,patina(2,'6b7a62'),kind='metal')
        m.add('shell_'+k,Sketch().tube([(s_*(.045+.68*cos(a)),.50,-.12+.88*sin(a),.028) for a in [-pi/2+pi*i/20 for i in range(21)]],7),bronze())
        for z,q,l in((.34,'arm_',.0),(-.14,'foot_',.0),(-.52,'foot_',.1)):
            m.add(q+k,horn([(.40*s_,.52,z,.075),(.66*s_,.60-l,z+(.10 if z>0 else -.06),.052),(.70*s_,.57-l,z+(.12 if z>0 else -.07),.060),(.84*s_,.26,z+(.24 if z>0 else -.12),.034),(.80*s_,.02,z+(.36 if z>0 else -.16),.006)],9),iron(s=5),kind='metal')
        m.add('head',horn([(.20*s_,.74,.66,.075),(.44*s_,.84,.88,.060),(.46*s_,1.02,1.16,.040),(.24*s_,1.16,1.40,.006)],10),iron(s=6),kind='metal')
        m.add('head',horn(curve((.18*s_,.42,.86),(.30*s_,.30,1.12),(.05*s_,.28,1.22),.045,.006,8),8),bone)
    two(side); m.add('head',Sketch().ball((0,.62,.58),(.74,.62,.52)),iron('121117','4a4650'),kind='matte'); dial(m,'head',(0,.64,.74),.27,.26,.12,A,-.12,.5,seed=9)
    # The stem of a sundial, still casting a shadow the wrong way.
    broken_ring(m,'key',(0,1.60,-.22),.22,.022,(0,0,0),(.5,1.3)); m.add('key',Sketch().tube([(0,1.26,-.22,.035),(0,1.42,-.22,.024),(0,1.92,-.22,.006)],8),bronze()); return m
def brute():
    # Whoever used to ring the bells is still inside them, up to the elbows.
    m=Model('brute'); b=m.pivot; b('body','root',(0,.5,0)); b('head','body',(0,1.12,.36))
    two(lambda s,k:(b('arm_'+k,'body',(.62*s,1.28,.02)),b('foot_'+k,'root',(.26*s,.36,-.04))))
    A='ff7a4a'; body=ash('5a3a3c',.1,1.9)
    m.add('body',Sketch().limb([(0,.55,-.05,.36),(0,.95,-.10,.50),(0,1.38,-.16,.50)],18).limb([(-.58,1.42,-.06,.27),(0,1.62,-.20,.38),(.58,1.42,-.06,.27)],16),body,fuse=.035,smooth=5,tris=2200,kind='cloth')
    cloak(m,'body',[(.46,.94,-.08),(.50,.72,-.07),(.56,.48,-.06),(.64,.22,-.07)],body,11,.20,squash=.86,seed=6,ember=A,fold=.10)
    m.add('body',Sketch().torus((0,.90,-.09),.50,.05,squash=(1,.90)),'3a2c2a',kind='cloth'); chain(m,'body',(-.40,.92,.30),(.40,.92,.30),.16,.05)
    # A wheel's worth of rim, driven in behind the shoulders.
    broken_ring(m,'body',(0,1.52,-.60),.62,.055,(-.12,0,0),(.35,1.25))
    for x,y in((-.32,1.40),(.32,1.40)): m.add('body',Sketch().tube([(x,y,-.42,.035),(x*1.1,y+.02,-.66,.030)],8),iron(),kind='metal')
    dial(m,'head',(0,1.24,.40),.30,.31,.11,A,.10,2.6,seed=11,hole=.19); cowl(m,'head',(0,1.25,.36),.31,.32,body,.30,(0,.14,-.20),.055)
    def side(s_,k):
        m.add('arm_'+k,Sketch().limb([(.58*s_,1.36,0,.23),(.90*s_,1.10,.05,.17),(.95*s_,.86,.13,.15)],14),body,fuse=.028,smooth=4,tris=900,kind='cloth')
        # Two stones for a pauldron, one laid on the other.
        slab(m,'arm_'+k,(.66*s_,1.56,-.02),(.50,.14,.50),(0,.15*s_,-.42*s_),stone(s=3)); slab(m,'arm_'+k,(.72*s_,1.68,-.03),(.34,.12,.36),(.05,-.2*s_,-.36*s_),stone(s=5))
        bell(m,'arm_'+k,(.96*s_,.92,.16),.44,(-.18,0,.10*s_),patina(4+s_)); m.add('arm_'+k,Sketch().ball((1.0*s_,.42,.26),(.40,.30,.40)),iron('0f0e13','3a3640'),kind='matte')
        foot(m,k,s_,.26,.38,.15,ash(s=4),.44,-.04)
    two(side); return m
def pinion(m,pv,pts,paint,n=6,l=.55,w=.085,sweep=.35,s_=1,edge=None,taper=.45):
    """Feathers in a row along a bone, the farthest the longest."""
    P=[Vector(p) for p in pts]
    for i in range(n):
        t=(i+.5)/n; q=t*(len(P)-1); j=min(int(q),len(P)-2); a=P[j].lerp(P[j+1],q-j); L=l*(taper+(1-taper)*t); d=Vector((s_*sweep*t,-.10-.05*(i%2),-1)).normalized(); side_=Vector((1,0,0)); s=Sketch(); prev=None
        for u in range(9):
            v=u/8; W=w*(sin(pi*clamp(.14+.80*v))**.6)*(1-.25*(u in(4,)))*(1 if u<8 else .10); c=a+d*L*v+Vector((0,-.10*v*v*L+.010*i,0)); now=[s.bm.verts.new(TO@(c+side_*W*k+Vector((0,-.018*abs(k)+z,0)))) for k,z in((-1,-.004),(0,-.006),(1,-.004),(1,.004),(0,.010),(-1,.004))]
            if prev: [s.bm.faces.new((prev[k],now[k],now[(k+1)%6],prev[(k+1)%6])) for k in range(6)]
            prev=now
        m.add(pv,s,(lambda p,n,a=a,L=L: mix(paint(p,n),edge,clamp((p-a).length/L*2.2-1.35))) if edge else paint,kind='leaf',ao=.6)
def crane():
    # It has been circling the same moment since it happened.
    m=Model('crane'); b=m.pivot; b('body','root',(0,1.0,0)); b('head','body',(0,1.24,.4)); b('tail','body',(0,1,-.42))
    two(lambda s,k:(b('wing_'+k,'body',(.12*s,1.14,.02)),b('tip_'+k,'wing_'+k,(.84*s,1.3,-.06))))
    A='ff8a6a'; dark=lambda p,n: mix('14131a','57525f',clamp(.32+.45*n.y+.5*nz(p,9)))
    m.add('body',Sketch().limb([(0,.96,-.46,.07),(0,1.02,-.14,.21),(0,1.10,.20,.19),(0,1.24,.44,.10)],14),dark,fuse=.02,smooth=4,tris=1200,kind='leaf')
    # A ruff of somebody else's feathers.
    for i in range(15): a=tau*i/15; q=Vector((.16*cos(a),1.20+.15*sin(a),.36)); d=Vector((cos(a)*.75,sin(a)*.75,-.75)).normalized(); m.add('body',Sketch().tube([(*q,.028),(*(q+d*.14),.034),(*(q+d*.29),.003)],6),bone,kind='leaf')
    m.add('body',Sketch().limb([(.07,.88,.0,.035),(.09,.68,-.10,.018),(.09,.62,-.22,.012)],8).limb([(-.07,.88,.0,.035),(-.09,.66,-.08,.018),(-.09,.60,-.20,.012)],8),iron(),kind='metal')
    m.add('head',Sketch().limb([(0,1.24,.40,.11),(0,1.46,.52,.075),(0,1.62,.60,.13)],12),dark,fuse=.016,smooth=3,tris=700,kind='leaf')
    dial(m,'head',(0,1.68,.68),.165,.175,.06,A,-.05,2.0,seed=13,hole=.24); m.add('head',horn([(0,1.60,.72,.052),(0,1.56,.96,.036),(0,1.46,1.22,.020),(0,1.34,1.40,.003)],9),bone)
    for x,y,z in((-.07,1.90,.40),(0,1.96,.34),(.07,1.90,.40)): m.add('head',horn(curve((x*.6,1.76,.56),(x,1.88,.44),(x*1.8,y,z-.10),.020,.003,7),6),iron(),kind='metal')
    def side(s_,k):
        m.add('wing_'+k,horn([(.10*s_,1.14,.04,.060),(.46*s_,1.32,.12,.042),(.84*s_,1.30,-.02,.034)],8),dark); pinion(m,'wing_'+k,[(.16*s_,1.17,.02),(.46*s_,1.30,.08),(.84*s_,1.29,-.04)],dark,7,.74,.085,.22,s_,A,.80)
        m.add('tip_'+k,horn([(.84*s_,1.30,-.02,.034),(1.26*s_,1.36,-.02,.022),(1.62*s_,1.42,-.16,.006)],8),dark); pinion(m,'tip_'+k,[(.88*s_,1.30,-.04),(1.26*s_,1.35,-.05),(1.60*s_,1.41,-.17)],dark,7,.80,.070,.85,s_,A,.90)
    two(side)
    for i in range(5): x=(i-2)*.09; m.add('tail',Sketch().tube([(x*.4,1.0,-.40,.030),(x*1.3,1.0,-.85,.040),(x*2.2,1.04+.06*(i%2),-1.35-.10*(i%2),.004)],6),dark,kind='leaf')
    return m
def knight():
    # It was told to hold this place for a minute.
    m=Model('knight'); b=m.pivot; b('body','root',(0,.7,0)); b('head','body',(0,1.62,0)); b('hem','body',(0,.96,0))
    two(lambda s,k:(b('arm_'+k,'body',(.32*s,1.46,0)),b('foot_'+k,'root',(.14*s,.56,0))))
    A='7fb4ff'; plate=iron(s=1); body=ash('34405e',.1,1.6)
    m.add('body',Sketch().lathe([(.15,.90),(.19,1.00),(.27,1.18),(.30,1.36),(.24,1.50),(.12,1.60),(.08,1.68)],squash=.80,seg=30,wave=lambda a,y:1+.05*abs(cos(a*3))),plate,kind='metal'); m.add('body',Sketch().torus((0,1.00,0),.205,.026,squash=(1,.82)),bronze())
    for i in range(3): m.add('body',Sketch().tube([(.26*sin(a),1.36-.09*i-.10*cos(a),.235*cos(a)*.95+.015,.010) for a in [-1.0+2.0*j/12 for j in range(13)]],5),bronze())
    cloak(m,'hem',[(.21,1.0,0),(.27,.82,0),(.34,.58,-.02),(.42,.34,-.05),(.50,.13,-.08)],body,10,.18,squash=.92,seed=5,fold=.10)
    s=Sketch(); g=[]   # a cape on one shoulder only
    for i in range(12):
        t=i/11; g.append([s.bm.verts.new(TO@Vector((lerp_(-.10,.40,u/10)*(1+.45*t)+.02*sin(u*2+t*4),1.54-1.36*t-.10*t*(u%3==0)-.05*abs(u-5)/5*(1-t),-.285-.15*t-.06*sin(u*1.6+t*3)*t))) for u in range(11)])
    for a_,b_ in zip(g,g[1:]):
        for u in range(10): s.bm.faces.new((a_[u],b_[u],b_[u+1],a_[u+1]))
    s.thick(.02); m.add('hem',s,body,kind='cloth')
    nar=lambda a:1+.24*clamp(sin(a))**4+.10*clamp(-sin(a))**4
    dial(m,'head',(0,1.88,.13),.150,.225,.09,A,-.04,1.0,nar,hole=.22,seed=15); s=Sketch().lathe([(.10,1.58),(.20,1.66),(.245,1.84),(.225,2.04),(.12,2.22),(.02,2.40),(0,2.42)],(0,0,-.05),seg=30,squash=1.0); m.add('head',s,plate,kind='metal')
    m.add('head',Sketch().tube([(.176*cos(a),1.885+.262*sin(a)*(1+.16*max(0,sin(a))**3),.145-.05*abs(cos(a)),.026) for a in [tau*i/28 for i in range(29)]],7),bronze())
    m.add('head',Sketch().tube([(0,2.12,.16,.016),(0,2.30,.05,.020),(0,2.40,-.10,.016),(0,2.24,-.27,.012)],7),bronze()); broken_ring(m,'head',(0,2.02,-.30),.36,.020,(-.10,0,0),(.4,1.9))
    def side(s_,k):
        m.add('arm_'+k,Sketch().lathe([(.02,.12),(.12,.09),(.17,.0),(.15,-.09),(.05,-.06)],(.34*s_,1.50,0),(0,0,-.40*s_),24),plate,kind='metal'); m.add('arm_'+k,Sketch().limb([(.34*s_,1.44,0,.075),(.43*s_,1.18,.04,.058),(.38*s_,.96,.24,.056)],12),plate,fuse=.016,smooth=2,tris=700,kind='metal')
        m.add('arm_'+k,Sketch().ball((.38*s_,.93,.29),(.13,.12,.14)),iron(s=3),kind='metal'); m.add('foot_'+k,Sketch().limb([(.14*s_,.58,0,.075),(.15*s_,.30,.01,.060),(.15*s_,.09,.0,.058)],12).ball((.15*s_,.05,.09),(.14,.10,.30)),plate,fuse=.018,smooth=2,tris=420,kind='metal')
    two(side)
    # The long hand of the clock it guards, for a lance.
    m.add('arm_r',Sketch().tube([(-.38,.93,-.20,.018),(-.38,.94,.70,.020),(-.38,.95,.96,.016)],9),iron(s=7),kind='metal'); m.add('arm_r',Sketch().plate([(0,-.02),(.05,.06),(.085,.16),(.05,.27),(.028,.34),(.022,.42),(0,.64),(-.022,.42),(-.028,.34),(-.05,.27),(-.085,.16),(-.05,.06)],.026,(-.38,.95,.80),(pi/2,0,pi/2)),iron('2a2a34','a4a2ac'),bevel=.007,kind='metal'); m.add('arm_r',Sketch().ball((-.38,.95,.96),(.05,.05,.05),seg=10),A,glow=.9)
    # and the clock.
    D=Vector((.58,1.10,.40)); m.add('arm_l',Sketch().lathe([(0,-.05),(.30,-.045),(.435,-.01),(.45,.02),(.42,.045),(.36,.03),(0,.035)],D,(pi/2,0,0),44),plate,kind='metal'); dial(m,'arm_l',(D.x,D.y,D.z+.015),.375,.375,.07,A,0,5.4,hole=.14,seed=21); m.add('arm_l',Sketch().torus(D+Vector((0,0,.02)),.415,.030,(pi/2,0,0),seg=44),bronze()); return m

# --- The later hours -----------------------------------------------------------
def glass():
    # She has turned it over herself, every time, so far.
    m=Model('glass'); b=m.pivot; b('body','root',(0,.7,0)); b('head','body',(0,1.62,0)); b('hem','body',(0,.7,0)); b('sand','body',(0,.98,0))
    two(lambda s,k:(b('arm_'+k,'body',(.24*s,1.44,0)),b('foot_'+k,'root',(.12*s,.3,0))))
    A='9fe8b4'; body=ash('45685a',.0,1.7)
    # Where a chest should be there is a frame, and the glass in it.
    m.add('body',Sketch().lathe([(.05,1.10),(.14,1.20),(.165,1.30),(.13,1.40)],seg=30),lambda p,n: mix('7f9c98','d8ece4',clamp(.4+.6*n.y+.3*n.x)),kind='gloss',glow=.10); m.add('body',Sketch().lathe([(.15,.80),(.185,.90),(.16,1.00),(.05,1.10)],seg=30),lambda p,n: mix('7f9c98','d8ece4',clamp(.4+.6*n.y+.3*n.x)),kind='gloss',glow=.10)
    m.add('sand',Sketch().lathe([(0,.82),(.150,.84),(.176,.91),(.11,.99),(0,1.06)],seg=24),A,glow=.75); m.add('body',Sketch().tube([(0,1.22,0,.010),(0,1.0,0,.007)],6),A,glow=.9)
    for y,r in((.78,.235),(1.42,.215)): m.add('body',Sketch().lathe([(0,y-.030),(r,y-.026),(r*1.06,y),(r,y+.026),(0,y+.030)],seg=32),bronze(),kind='metal')
    for i in range(4): a=tau*i/4+pi/4; m.add('body',Sketch().tube([(.21*cos(a),.78,.21*sin(a),.020),(.245*cos(a+.2),.95,.245*sin(a+.2),.014),(.245*cos(a+.35),1.22,.245*sin(a+.35),.014),(.20*cos(a+.5),1.42,.20*sin(a+.5),.020)],8),iron(s=i),kind='metal')
    cloak(m,'body',[(.10,1.62,-.01),(.25,1.53,-.02),(.34,1.40,-.03),(.39,1.24,-.04)],body,9,.16,squash=.82,seed=7,fold=.08)
    cloak(m,'hem',[(.21,.80,0),(.27,.64,-.01),(.36,.42,-.03),(.49,.20,-.06),(.64,.03,-.10)],body,12,.13,squash=.95,seed=8,fold=.13,ember=A)
    m.add('body',Sketch().limb([(0,1.44,-.02,.10),(0,1.66,-.01,.075)],12),body,kind='cloth')
    nar=lambda a:1-.18*clamp(-sin(a))*abs(cos(a))
    dial(m,'head',(0,1.92,.12),.175,.25,.09,A,.06,1.9,nar,hole=.22,seed=17)
    # A veil over the crown and down the back, almost to the floor.
    m.add('head',Sketch().ball((0,1.94,-.06),(.44,.62,.38)),body,kind='cloth'); veil=lambda p,n: mix('4d5a56','c4cfc6',clamp(.42+.4*n.y+.5*nz(p,5)-.25*(1.9-p.y)))
    s=Sketch(); g=[]
    for i in range(14):
        t=i/13; ring=[]
        for u in range(19):
            a=lerp_(-.20,pi+.20,u/18); top=clamp(t/.30); r=.235*sin(top*pi/2)**.8+.16*clamp((t-.3)/.7); y=2.27-.30*(1-cos(top*pi/2))-1.35*clamp((t-.28)/.72)-(.10*(u%4==1)+.05*(u%3==0))*clamp((t-.6)/.4); w=1+.10*clamp((t-.3)/.7)*(abs(sin(a*5.5))*2-1); ring.append(s.bm.verts.new(TO@Vector((r*w*cos(a)*1.05,y,-.05+(-r*w*sin(a) if t>0 else 0)+.06*(1-t)-.10*clamp((t-.4)/.6)))))
        g.append(ring)
    for a_,b_ in zip(g,g[1:]):
        for u in range(18): s.bm.faces.new((a_[u],b_[u],b_[u+1],a_[u+1]))
    s.thick(.014); m.add('head',s,veil,kind='cloth',ao=.7)
    broken_ring(m,'head',(0,2.02,-.12),.40,.013,(-.12,0,0),(3.9,5.2))
    def side(s_,k):
        arm(m,k,[(.23*s_,1.48,0,.060),(.42*s_,1.22,.06,.040),(.44*s_,.98,.26,.031)],body,s_=s_,hand=None if s_<0 else False,grip=1.0,down=(0,-.18,.08))
        cloak(m,'arm_'+k,[(.050,1.20,-.02),(.085,1.08,.04),(.13,.92,.10)],body,6,.12,30,(.43*s_,.10),seed=9)
        foot(m,k,s_,.12,.2,.05,'17161e',.22)
    two(side); x,y,z=.45,.62,.30   # a lamp with something slow in it
    claws(m,'arm_l',(.44,.96,.27),1,.8,4,bone,(0,-.10,.05)); chain(m,'arm_l',(x,.90,z),(x,.78,z),0,.020)
    m.add('arm_l',Sketch().lathe([(0,.80),(.05,.78),(.095,.73),(.085,.715),(0,.715)],(x,0,z),seg=16),bronze()); m.add('arm_l',Sketch().lathe([(0,.715),(.070,.70),(.078,.62),(.060,.555),(0,.55)],(x,0,z),seg=16),A,glow=.85); m.add('arm_l',Sketch().lathe([(0,.565),(.085,.555),(.075,.53),(0,.50)],(x,0,z),seg=16),bronze())
    for i in range(4): a=tau*i/4+.4; m.add('arm_l',Sketch().tube([(x+.088*cos(a),.72,z+.088*sin(a),.007),(x+.080*cos(a),.55,z+.080*sin(a),.007)],5),bronze())
    return m
def fuse():
    # A seed that was only ever going to do one thing.
    m=Model('fuse'); b=m.pivot; b('body','root',(0,.52,0)); b('flame','body',(.06,1.32,0)); two(lambda s,k: b('foot_'+k,'root',(.2*s,.22,.03)))
    A='ff7a3a'; m.add('body',Sketch().ball((0,.60,0),(.66,.80,.66)),lambda p,n: mix('ff5a26','ffd28a',clamp(.4+.6*nz(p,6))),glow=.85,kind='gloss')
    # Petals of iron closed over it, and not quite meeting.
    # Each lies round the seed with one edge under its neighbour, like a bud.
    for i in range(7):
        a=tau*i/7+pi/2+tau/14; s=Sketch(); g=[]
        for j in range(25):
            t=j/24; ph=-pi/2*.92+pi*.93*t; k=.94*cos(ph)**.12*tau/14*(1-.10*t); r=.42*cos(ph)**.85+.004; y=.60+.50*sin(ph)+.20*t**4; row=[]
            for u in range(13):
                e=u/6-1; q=a+k*e; o=r*(1+.045*(1-e*e))+.016*e*cos(ph); row.append(s.bm.verts.new(TO@Vector((o*cos(q),y,o*sin(q)))))
            g.append(row)
        for a_,b_ in zip(g,g[1:]):
            for u in range(12): s.bm.faces.new((a_[u],b_[u],b_[u+1],a_[u+1]))
        s.thick(.026); m.add('body',s,iron(s=i),kind='metal')
    dial(m,'body',(0,.62,.42),.27,.27,.08,A,-.05,2.3,hole=.26,seed=19)
    m.add('body',Sketch().tube([(0,1.22,0,.050),(.03,1.30,.01,.030),(.06,1.36,0,.016)],8),bronze()); flame(m,'flame',(.06,1.34,0),.34,.075,A)
    def side(s_,k): m.add('foot_'+k,horn([(.18*s_,.30,.02,.055),(.30*s_,.24,.10,.036),(.28*s_,.02,.20,.008)],8),iron(),kind='metal'); m.add('foot_'+k,horn([(.16*s_,.28,-.08,.045),(.26*s_,.20,-.20,.030),(.24*s_,.02,-.26,.006)],8),iron(),kind='metal')
    two(side); return m
def brolly():
    # It walks in front of processions. There has not been one since.
    m=Model('brolly'); b=m.pivot; b('body','root',(0,.6,0)); b('head','body',(0,1.3,.03)); b('hem','body',(0,.74,0))
    two(lambda s,k:(b('arm_'+k,'body',(.25*s,1.2,.03)),b('foot_'+k,'root',(.13*s,.34,0)))); b('canopy','arm_r',(-.12,2.34,.1))
    A='f0c070'; body=ash('6a5a40',.0,1.4); X=-.12; Z=.10
    cloak(m,'body',[(.12,1.42,0),(.28,1.30,-.01),(.34,1.12,-.02),(.33,.92,-.01),(.32,.78,0)],body,8,.0,squash=.84,fold=.06)
    cloak(m,'hem',[(.30,.90,0),(.36,.70,0),(.43,.46,-.02),(.52,.18,-.04)],body,10,.20,squash=.9,seed=3,fold=.10,ember=A)
    dial(m,'head',(0,1.60,.19),.20,.225,.08,A,.06,2.2,seed=23,hole=.2); cowl(m,'head',(0,1.60,.16),.20,.225,body,.22,(0,.09,-.24),.038,.020)
    # The canopy: black cloth over ribs, let go at two of the seams.
    N=10; rib=lambda a,t,sag=0: Vector((X+1.12*sin(t*pi/2)**.96*cos(a),2.96-.62*(1-cos(t*pi/2*.94))-sag,Z+1.12*sin(t*pi/2)**.96*sin(a)))
    for i in range(N):
        a0,a1=tau*i/N,tau*(i+1)/N; m.add('canopy',Sketch().tube([(*rib(a0,j/9),.014*(1.25-.6*j/9)) for j in range(10)],6),bone); s=Sketch(); g=[]
        for j in range(1,10):
            t=j/9; g.append([s.bm.verts.new(TO@(rib(lerp_(a0,a1,u/6),t*(1-(.16*sin(pi*u/6)+(.20*(u%2) if i in(2,7) else .05*(u%2)))*t**5),.050*sin(pi*u/6)*t)+Vector((0,-.008,0)))) for u in range(7)])
        for a_,b_ in zip(g,g[1:]):
            for u in range(6): s.bm.faces.new((a_[u],b_[u],b_[u+1],a_[u+1]))
        c=s.bm.verts.new(TO@(rib(a0,0)+Vector((0,-.008,0)))); [s.bm.faces.new((c,g[0][u],g[0][u+1])) for u in range(6)]
        s.thick(.012); m.add('canopy',s,lambda p,n,i=i: mix(ash('5c4e3a',1.9,3.0,s=i)(p,n),'b8a888',.55*clamp((math.hypot(p.x-X,p.z-Z)-.86)*5)),kind='cloth',ao=.6)
        q=rib(a0,1.0); bell(m,'canopy',q+Vector((0,-.03,0)),.050,(0,0,0),bronze(),None,False)
        if i%2==0: strips(m,'canopy',[(q.x*.97,q.y-.02,q.z*.97)],.50,.030,'b0a48c',i)
    m.add('canopy',Sketch().tube([(X,2.92,Z,.030),(X,3.06,Z,.020),(X,3.20,Z,.004)],8),bronze()); m.add('arm_r',Sketch().tube([(X-.02,.70,Z+.18,.018),(X,1.6,Z+.10,.018),(X,2.94,Z,.016)],8),iron(s=2),kind='metal')
    m.add('canopy',Sketch().ball((X,2.58,Z),(.13,.18,.13),seg=14),A,glow=.7); m.add('canopy',Sketch().torus((X,2.58,Z),.080,.010),bronze()); m.add('canopy',Sketch().torus((X,2.58,Z),.082,.008,(pi/2,0,0)),bronze())
    def side(s_,k):
        arm(m,k,[(.27*s_,1.26,0,.080),(.42*s_,1.02,.08,.055),((.30 if s_>0 else .14)*s_,.98,.26,.040)],body,s_=s_,grip=.7,hand=None if s_>0 else False); foot(m,k,s_,.13,.34,.055,'17161e',.24)
    two(side); m.add('arm_r',Sketch().ball((-.135,.97,.26),(.11,.13,.11)),bone); return m
def spiller():
    # An urn. The ashes got up.
    m=Model('spiller'); b=m.pivot; b('body','root',(0,.44,0)); b('head','body',(0,.98,0))
    two(lambda s,k:(b('arm_'+k,'body',(.46*s,.86,.06)),b('foot_'+k,'root',(.24*s,.26,.02))))
    A='7f96ff'; glaze=lambda p,n: mix('181b2c','56618e',clamp(.26+.45*n.y+.35*nz(p,5)+.25*n.z)); rows=[(0,.20),(.20,.20),(.24,.25),(.36,.40),(.50,.62),(.54,.80),(.46,.98),(.28,1.10),(.21,1.17),(.25,1.24),(.27,1.27),(.21,1.27),(.17,1.18),(0,1.12)]
    m.add('body',Sketch().lathe(rows,seg=46,wave=lambda a,y:1+.012*sin(a*3+y*7)),glaze,kind='gloss')
    for y,r in((.26,.255),(1.10,.292)): m.add('body',Sketch().torus((0,y,0),r,.020),bronze())
    # Broken once and mended with gold, so it is worth more than it was.
    P=[(.24,.25),(.36,.40),(.50,.62),(.54,.80),(.46,.98),(.28,1.10)]
    def on(a,y): r=next(lerp_(p[0],q[0],(y-p[1])/(q[1]-p[1])) for p,q in zip(P,P[1:]) if y<=q[1]); return (r*1.005*cos(a),y,r*1.005*sin(a))
    random.seed(12)
    for a0,y0 in((.35,1.08),(2.75,1.05),(4.2,1.06),(5.3,.98)):
        a,y=a0,y0; Q=[]
        while y>.30: Q.append((*on(a,y),.011)); y-=random.uniform(.05,.10); a+=random.uniform(-.24,.24)
        m.add('body',Sketch().tube(Q,5),'e8c070',kind='metal',glow=.12)
    dial(m,'body',(0,.70,.49),.255,.255,.09,A,-.20,2.6,seed=25,hole=.2)
    # What was in it, looking out.
    m.add('head',Sketch().limb([(0,1.12,0,.17),(.02,1.34,-.02,.12),(-.03,1.52,-.08,.15),(.02,1.70,-.20,.085),(.06,1.78,-.32,.02)],14),lambda p,n: mix('0c0c14','3d4266',clamp(.3+.5*n.y+.4*nz(p,6))),fuse=.020,smooth=4,tris=1000,kind='gloss')
    for a,l in((.7,.30),(1.9,.44),(2.6,.24),(4.4,.36),(5.6,.28)): m.add('head',Sketch().limb([(.20*cos(a),1.25,.20*sin(a),.050),(.28*cos(a),1.25,.28*sin(a),.045),(.30*cos(a),1.14,.30*sin(a),.034),((.32+.14*(l>.3))*cos(a),1.22-l,(.32+.14*(l>.3))*sin(a),.026)],8),'14141f',fuse=.018,smooth=2,tris=240,kind='gloss')
    for s_ in(-1,1): m.add('head',Sketch().ball((.055*s_-.03,1.54,.055),(.040,.055,.03),seg=10),A,glow=.95)
    def side(s_,k):
        arm(m,k,[(.47*s_,.92,.04,.085),(.68*s_,.72,.12,.055),(.62*s_,.52,.32,.038)],lambda p,n: mix('0f0f18','43496e',clamp(.3+.5*n.y+.4*nz(p,7))),None,s_=s_,grip=1.0); foot(m,k,s_,.24,.28,.08,iron(s=3),.26)
    two(side)   # a censer on the end of a chain
    m.add('arm_r',Sketch().tube([(-.62,.46,.28,.018),(-.66,.70,.62,.017),(-.66,.86,.84,.015)],8),iron(),kind='metal'); chain(m,'arm_r',(-.66,.86,.84),(-.66,.70,.90),0,.020); m.add('arm_r',Sketch().lathe([(0,.0),(.06,.01),(.115,.08),(.125,.15),(.10,.16),(0,.15)],(-.66,.54,.90),seg=20),bronze(),kind='metal'); m.add('arm_r',Sketch().ball((-.66,.69,.90),(.19,.07,.19),seg=16),A,glow=.7); return m
def popper():
    # A chest for keeping something in. It has been trying to give it back.
    m=Model('popper'); b=m.pivot; b('body','root',(0,.4,0)); b('head','body',(0,1.2,0)); b('slice_a','head',(0,1.0,.13)); b('slice_b','head',(0,1.0,-.13)); b('tail','body',(0,.5,-.4))
    two(lambda s,k:(b('arm_'+k,'body',(.62*s,.82,.04)),b('foot_'+k,'root',(.3*s,.28,.02))))
    A='ff8446'; ST=stone('453b3a','ab9a8c',2)
    def chip(p,d): x,y,z=p; return d+.012*np.sin(x*13+2*np.sin(y*11))*np.sin(z*15+1.7)+.007*np.sin(y*37+x*19)*np.sin(z*31)
    c=Clay(.02); c.box((0,.68,0),(1.12,.92,.68),r=.04); c.op(chip); m.add('body',c,ST,kind='stone',step=.022,tris=2600,even=1)
    slab(m,'body',(0,.26,0),(1.28,.14,.82),paint=ST); slab(m,'body',(0,1.10,0),(1.22,.10,.76),(0,0,0),ST)
    # Little arches down the sides with the light still on behind them.
    for s_ in(-1,1):
        for z in(-.17,.17): m.add('body',Sketch().plate([(-.075,-.17),(.075,-.17),(.075,.06),(.05,.13),(0,.17),(-.05,.13),(-.075,.06)],.05,(.57*s_,.68,z),(0,pi/2,0)),A,glow=.75); m.add('body',Sketch().tube([(.585*s_,.50,z-.09,.018),(.585*s_,.75,z-.09,.018),(.585*s_,.86,z,.018),(.585*s_,.75,z+.09,.018),(.585*s_,.50,z+.09,.018)],6),ST,kind='stone')
    for x in(-.22,.22): m.add('body',Sketch().plate([(-.10,-.20),(.10,-.20),(.10,.06),(.06,.15),(0,.20),(-.06,.15),(-.10,.06)],.05,(x,.68,-.35)),A,glow=.7)
    dial(m,'body',(0,.70,.36),.32,.32,.10,A,0,.8,hole=.2,seed=27); m.add('body',Sketch().torus((0,.70,.36),.355,.026,(pi/2,0,0),seg=40),bronze())
    # The lid has split, and two things stand up in the gap.
    slab(m,'head',(-.02,1.19,.27),(1.10,.09,.16),(0,.03,0),ST); slab(m,'head',(.02,1.19,-.27),(1.10,.09,.16),(0,-.04,0),ST); slab(m,'head',(.48,1.20,0),(.18,.09,.62),(0,0,-.06),ST); slab(m,'head',(-.48,1.20,0),(.18,.09,.62),(0,0,.05),ST)
    for nme,z,q in(('slice_a',.13,.05),('slice_b',-.13,-.06)): m.add(nme,Sketch().plate([(-.27,-.26),(.27,-.26),(.27,.10),(.17,.22),(0,.28),(-.17,.22),(-.27,.10)],.09,(0,1.34,z),(0,q,0)),lambda p,n: mix('2a2022','ff8a48',clamp((1.40-p.y)*2.4+.5*nz(p,7))),bevel=.015,kind='stone',glow=lambda p,n:.8*clamp((1.36-p.y)*2.6+.4*nz(p,7)))
    chain(m,'tail',(0,.54,-.36),(0,.40,-.90),.10,.045); m.add('tail',Sketch().ball((0,.34,-1.0),(.26,.26,.26),seg=20),iron(s=4),kind='metal')
    def side(s_,k):
        arm(m,k,[(.60*s_,.84,.02,.105),(.80*s_,.68,.12,.085),(.80*s_,.56,.32,.080)],ash('5a3a34',.2,1.0),s_=s_,hand=False)
        c=Clay(.02); c.box((.80*s_,.50,.42),(.27,.26,.28),(.2,.2*s_,0),r=.05); c.op(chip); m.add('arm_'+k,c,ST,kind='stone',step=.018,tris=500,even=1); m.add('arm_'+k,Sketch().torus((.80*s_,.565,.31),.105,.022,(1.1,0,0)),bronze())
        slab(m,'foot_'+k,(.30*s_,.15,.06),(.25,.30,.36),(0,.08*s_,0),ST)
    two(side); return m
def stoker():
    # A brazier. It was left burning for someone who would be back in a minute.
    m=Model('stoker'); b=m.pivot; b('body','root',(0,.42,0)); b('head','body',(0,1.32,0))
    two(lambda s,k:(b('arm_'+k,'body',(.56*s,.98,.04)),b('foot_'+k,'root',(.28*s,.3,.02))))
    A='ff6a30'; I=iron('151418','6a6268',s=2); m.add('body',Sketch().ball((0,.82,0),(1.02,.90,1.02)),lambda p,n: mix('e0421c','ffc46a',clamp(.45+.7*nz(p,5)+.5*(.7-p.y))),glow=.85,kind='gloss')
    # Staves of iron round the fire.
    N=16
    for i in range(N):
        a=tau*i/N+tau/N/2; m.add('body',Sketch().tube([(.30*cos(a),.26,.30*sin(a),.034),(.48*cos(a),.46,.48*sin(a),.040),(.585*cos(a),.82,.585*sin(a),.044),(.49*cos(a),1.16,.49*sin(a),.038),(.33*cos(a),1.36,.33*sin(a),.030)],7),I,kind='metal')
    for y,r,t in((.28,.36,.055),(.62,.565,.040),(1.04,.565,.040),(1.34,.37,.050)): m.add('body',Sketch().torus((0,y,0),r,t),I,kind='metal')
    for i in range(12): a=tau*i/12; m.add('body',Sketch().ball((.61*cos(a),1.04,.61*sin(a)),(.06,.06,.06),seg=8),bronze())
    dial(m,'body',(0,.80,.60),.31,.31,.09,A,-.04,2.4,seed=29,hole=.21); m.add('body',Sketch().torus((0,.80,.60),.345,.032,(pi/2,0,0),seg=40),bronze())
    m.add('head',Sketch().lathe([(.36,1.36),(.30,1.46),(.20,1.52),(.15,1.62),(.17,1.68),(.13,1.70),(.10,1.62),(0,1.60)],seg=30),I,kind='metal')
    for i in range(8): a=tau*i/8; m.add('head',horn(curve((.30*cos(a),1.44,.30*sin(a)),(.42*cos(a),1.62,.42*sin(a)),(.36*cos(a),1.90+.08*(i%2),.36*sin(a)),.034,.004,8),7),I,kind='metal')
    flame(m,'head',(0,1.60,0),.38,.11,A)
    def side(s_,k):
        arm(m,k,[(.56*s_,1.04,.02,.115),(.80*s_,.82,.10,.080),(.74*s_,.62,.30,.060)],ash('5e3430',.4,1.1),s_=s_,grip=1.0); chain(m,'arm_'+k,(.80*s_,.84,.08),(.74*s_,.52,.20),.05,.035); m.add('foot_'+k,Sketch().limb([(.28*s_,.40,.0,.10),(.31*s_,.16,.04,.080)],12).ball((.31*s_,.07,.09),(.22,.14,.36)),I,fuse=.022,smooth=2,tris=420,kind='metal')
    two(side)   # the rake it banks itself with
    m.add('arm_r',Sketch().tube([(-.74,.44,-.05,.022),(-.74,.56,.40,.024),(-.74,.66,1.00,.022)],8),I,kind='metal'); m.add('arm_r',Sketch().tube([(-.92,.62,1.02,.024),(-.74,.67,1.02,.030),(-.56,.62,1.02,.024)],8),I,kind='metal')
    for x in(-.90,-.79,-.69,-.58): m.add('arm_r',horn([(x,.63,1.02,.022),(x,.58,1.12,.017),(x,.46,1.17,.003)],6),I,kind='metal')
    m.add('arm_r',Sketch().ball((-.74,.60,1.10),(.10,.10,.10),seg=10),A,glow=.8); return m
def worm():
    # Whatever is wrapped in there is longer than the wrapping.
    m=Model('worm'); b=m.pivot; b('body','root',(0,.3,0)); b('head','body',(0,1.36,.08)); b('crest','head',(0,1.78,-.12)); two(lambda s,k: b('arm_'+k,'body',(.38*s,.86,.12)))
    A='e8b070'; wrap=lambda p,n: mix(mix('4f473f','c9bda8',clamp(.42+.42*n.y+.4*nz(p,5)+.18*n.z)),'2d2624',.8*clamp(abs(((p.y*7.5+.35*math.atan2(p.x,p.z)+.5*nz(p,2)))%1-.5)*-9+.9))
    spine=[(0,1.32,.04,.25),(0,1.10,-.04,.31),(0,.86,-.06,.36),(0,.62,-.01,.40),(0,.38,.02,.42),(0,.16,-.16,.40),(.04,.06,-.50,.32),(.16,.03,-.82,.22),(.34,.02,-1.02,.11),(.50,.05,-1.08,.03)]
    m.add('body',Sketch().limb(spine,22),wrap,fuse=.030,smooth=3,tris=2600,kind='cloth')
    # Bandages, some of them coming loose.
    for i in range(9):
        t=i/9; q=t*4.2; j=int(q); f=q-j; c=[lerp_(spine[j][u],spine[j+1][u],f) for u in range(4)]; m.add('body',Sketch().tube([(c[0]+c[3]*1.03*cos(a),c[1]+.055*sin(a+i),c[2]+c[3]*1.03*sin(a),.024) for a in [tau*u/30 for u in range(31)]],5),lambda p,n: mix('5b5248','d8ccb6',clamp(.45+.5*n.y+.4*nz(p,9))),kind='cloth')
    strips(m,'body',[(-.30,1.05,.12),(.34,.74,.20),(-.40,.50,.16),(.24,1.16,-.16)],.34,.036,'b9ac96',3)
    for i in range(6): t=i/5; m.add('body',horn(curve((0,1.26-.92*t,-.20-.17*t),(0,1.32-.92*t,-.38-.20*t),(0,1.14-.94*t,-.50-.20*t),.040,.004,7),7),bone)
    # Ribs that have found their way out, and hold on to things.
    for i in range(3):
        for s_ in(-1,1): y=1.02-.22*i; m.add('body',horn(curve((.30*s_,y,.05),(.50*s_,y+.04,.30),(.20*s_,y-.10,.50),.030,.004,9),7),bone)
    dial(m,'head',(0,1.52,.36),.275,.275,.10,A,-.06,1.2,seed=31,hole=.21); cowl(m,'head',(0,1.52,.32),.275,.275,wrap,.26,(0,.04,-.16),.045,.022)
    for s_ in(-1,1): m.add('head',horn(curve((.22*s_,1.32,.36),(.34*s_,1.16,.58),(.05*s_,1.12,.64),.040,.005,9),8),bone)
    for i in range(5): x=(i-2)*.11; m.add('crest',horn(curve((x,1.76,-.08),(x*1.5,1.98,-.16),(x*2.1,2.10-.05*abs(i-2),-.42),.032,.004,8),7),bone)
    two(lambda s_,k: arm(m,k,[(.33*s_,.90,.10,.065),(.52*s_,.78,.24,.040),(.44*s_,.68,.42,.030)],wrap,None,s_=s_,grip=1.0)); return m
def cock():
    # It was put up there to say which way things were going.
    m=Model('cock'); b=m.pivot; b('body','root',(0,.9,0)); b('head','body',(0,1.5,.36)); b('crest','head',(0,1.92,.36)); b('tail','body',(0,1.2,-.46)); b('foot_cross','root',(0,.46,0)); b('foot_stand','root',(0,0,0))
    two(lambda s,k: b('arm_'+k,'body',(.3*s,1.3,.06)))
    A='8fd8e8'; I=iron('16181f','6b7680','6a5046',s=1)
    m.add('body',Sketch().limb([(0,1.22,-.46,.08),(0,1.18,-.14,.25),(0,1.26,.16,.27),(0,1.46,.34,.16),(0,1.62,.40,.13)],16),I,fuse=.024,smooth=3,tris=1300,kind='metal')
    for j in range(4):
        for i in range(7): a=-1.1+2.2*i/6; y=1.44-.10*j; z=.36-.02*j; m.add('body',Sketch().plate([(-.045,.05),(.045,.05),(.05,-.03),(0,-.10),(-.05,-.03)],.014,((.17+.035*j)*sin(a),y,(.06+.10*(1-j*.1))+(.20+.02*j)*cos(a)),(-.28,a,0)),I,bevel=.004,kind='metal')
    dial(m,'head',(0,1.70,.50),.185,.20,.06,A,0,.6,seed=33,hole=.23); m.add('head',Sketch().ball((0,1.68,.42),(.36,.42,.30)),I,kind='metal'); m.add('head',horn([(0,1.62,.56,.060),(0,1.62,.80,.040),(0,1.54,.98,.020),(0,1.42,1.04,.003)],9),bronze()); m.add('head',horn([(0,1.54,.56,.040),(0,1.48,.74,.022),(0,1.44,.82,.003)],8),bronze())
    # The comb is a row of old hands.
    for i in range(5): t=i/4; a=-.5+1.5*t; m.add('crest',Sketch().plate([(-.028,0),(.028,0),(.034,.10),(.016,.18),(0,.36-.10*abs(t-.45)),(-.016,.18),(-.034,.10)],.020,(0,1.84+.05*sin(pi*t),.52-.30*t),(-a,pi/2,0)),bronze(),bevel=.004,kind='metal')
    def fan(pv,p,n,a0,a1,l,w,yaw=0,s_=1):
        for i in range(n): a=lerp_(a0,a1,i/(n-1)); L=l*(1-.10*(i%2)); m.add(pv,Sketch().plate([(-w*.5,0),(w*.5,0),(w,L*.45),(w*.7,L*.80),(0,L),(-w*.7,L*.80),(-w,L*.45)],.020,(p[0]+.012*s_*i,p[1],p[2]),(0,yaw,a)),lambda q,k: mix(I(q,k),A,clamp((Vector(q)-Vector(p)).length/l*2-1.35)*.8),bevel=.005,kind='metal')
    two(lambda s_,k: fan('arm_'+k,(.27*s_,1.36,.04),6,pi*.62*-s_,pi*1.02*-s_,.70,.055,-.42*s_,s_))
    for i in range(9): a=lerp_(-1.0,1.0,i/8); m.add('tail',Sketch().tube([(.10*sin(a),1.24,-.42,.030),(.34*sin(a),1.62+.10*cos(a*2),-.78,.036),(.62*sin(a),1.86+.18*cos(a*1.4),-1.02,.030),(.80*sin(a),1.78+.22*cos(a*1.4),-1.24,.004)],6),lambda p,n: mix(I(p,n),A,.5*clamp(-p.z-.95)*3),kind='metal')
    m.add('foot_stand',Sketch().tube([(0,.05,0,.040),(0,.60,0,.030),(0,.98,0,.034)],10),I,kind='metal'); m.add('foot_stand',Sketch().lathe([(0,0),(.36,0),(.35,.08),(.24,.13),(.17,.24),(.06,.28),(0,.28)],seg=24),stone(s=5),kind='stone')
    broken_ring(m,'foot_cross',(0,.46,0),.40,.018,(pi/2,0,0),(.4,1.0))
    for i in range(4): a=tau*i/4; m.add('foot_cross',Sketch().tube([(0,.46,0,.020),(.52*cos(a),.46,.52*sin(a),.014)],7),I,kind='metal'); m.add('foot_cross',Sketch().cone((.57*cos(a),.46,.57*sin(a)),.14,.050,.002,(0,-a,-pi/2),10),bronze())
    return m
def snuffer():
    # It goes round after dark and puts out whatever is still asking.
    m=Model('snuffer'); b=m.pivot; b('body','root',(0,.7,0)); b('head','body',(0,1.6,.03)); b('hem','body',(0,.86,0)); b('crest','head',(0,2.0,-.02))
    two(lambda s,k: b('arm_'+k,'body',(.27*s,1.42,.03))); b('flame','arm_l',(.5,1.36,.46))
    A='c8a4ff'; body=ash('4c3c66',-.05,1.7)
    cloak(m,'body',[(.11,1.64,0),(.25,1.52,-.01),(.27,1.32,-.01),(.22,1.10,0),(.23,.92,0)],body,8,0,squash=.84,fold=.06); cloak(m,'hem',[(.22,1.06,0),(.28,.84,0),(.37,.56,-.03),(.50,.26,-.06),(.64,.00,-.10)],body,12,.18,squash=.92,seed=5,fold=.12,ember=A)
    cloak(m,'body',[(.13,1.64,0),(.32,1.50,-.01),(.40,1.32,-.02)],ash('6a5a80',1.1,1.7,s=3),11,.16,squash=.82,seed=9,fold=.08); m.add('body',Sketch().tube([(-.10,1.46,.25,.016),(0,1.30,.33,.016),(.10,1.46,.25,.016)],6),bronze()); broken_ring(m,'body',(0,1.20,.34),.075,.011,(0,0,0),(.4,1.2),ticks=False)
    nar=lambda a:1+.14*clamp(-sin(a))**5
    m.add('head',Sketch().ball((0,1.82,-.02),(.40,.54,.38)),'0f0e14',kind='cloth'); dial(m,'head',(0,1.82,.13),.165,.235,.08,A,-.04,None,nar,hole=.24,seed=35)
    # The snuffer itself, worn low.
    m.add('crest',Sketch().lathe([(.40,1.90),(.42,1.93),(.37,1.98),(.28,2.18),(.18,2.54),(.085,2.94),(.04,3.08),(0,3.10)],(0,0,-.03),(-.07,0,0),36),patina(3,'6a6480'),kind='metal'); m.add('crest',Sketch().torus((0,1.93,.10),.405,.026,(-.07,0,0)),bronze()); m.add('crest',Sketch().torus((0,3.16,-.24),.050,.014,(pi/2,0,0)),bronze())
    for i in range(12): a=tau*i/12; m.add('crest',Sketch().tube([(.365*cos(a),2.00-.026*sin(a),.10+.365*sin(a),.010),(.31*cos(a),2.13,.085+.31*sin(a),.008)],5),bronze())
    arm(m,'l',[(.26,1.46,0,.065),(.47,1.24,.12,.044),(.50,1.16,.38,.032)],body,s_=1,grip=.8,down=(0,-.06,.14)); arm(m,'r',[(-.26,1.46,0,.065),(-.48,1.20,.10,.044),(-.48,1.10,.36,.032)],body,s_=-1,hand=False); m.add('arm_r',Sketch().ball((-.48,1.09,.40),(.12,.12,.13)),bone)
    m.add('arm_l',Sketch().lathe([(0,1.16),(.12,1.17),(.14,1.20),(.05,1.20),(.045,1.34),(0,1.35)],(.50,0,.46),seg=20),lambda p,n: mix('8a7f74','e8dcc8',clamp(.5+.5*n.y)),kind='skin'); flame(m,'flame',(.50,1.345,.46),.24,.045,A,'f6ecff')
    m.add('arm_r',Sketch().tube([(-.48,.62,-.10,.020),(-.48,1.09,.40,.022),(-.48,1.60,.95,.020),(-.48,1.74,1.12,.018),(-.48,1.68,1.24,.014)],8),iron(),kind='metal'); chain(m,'arm_r',(-.48,1.68,1.24),(-.48,1.58,1.26),0,.018); m.add('arm_r',Sketch().lathe([(0,1.60),(.03,1.58),(.07,1.44),(.125,1.30),(.135,1.28),(.11,1.29),(.05,1.45),(0,1.50)],(-.48,0,1.26),seg=22),patina(5,'6a6480'),kind='metal'); return m
def doll():
    # Cut out of a page. The page is the one that says what happens.
    m=Model('doll'); b=m.pivot; b('body','root',(0,.7,0)); b('head','body',(0,1.42,0)); b('hem','body',(0,.96,0)); b('crest','head',(0,2.0,0))
    two(lambda s,k:(b('arm_'+k,'body',(.24*s,1.3,0)),b('foot_'+k,'root',(.15*s,.66,0))))
    A='ff7a8c'; page=lambda p,n: mix(mix('8f8a92','f2eee8',clamp(.62+.30*n.y+.20*n.z+.25*nz(p,6))),'1a1820',clamp(1.7*nz(p,3.2,4)-.55)+.75*clamp((.34-p.y)*2.2+.6*nz(p,7)))
    lines=lambda p,n: mix(page(p,n),'4d4854',.55*((p.y*17)%1<.12)*(abs(p.x)<.9))
    cloak(m,'body',[(.075,1.48,0),(.17,1.41,0),(.225,1.30,0),(.185,1.12,0),(.150,.95,0)],lines,8,0,84,squash=.62,seed=3,fold=.07,kind='paper',lining='8d8792'); cloak(m,'body',[(.10,1.505,0),(.21,1.462,0),(.31,1.405,.01)],page,13,.09,104,squash=.70,seed=5,fold=.10,kind='paper',lining='8d8792')
    # A skirt folded like a fan, and torn along the fold.
    cloak(m,'hem',[(.150,.985,0),(.25,.84,0),(.37,.64,0),(.52,.42,0)],lines,19,.11,152,squash=.74,seed=2,fold=.13,sharp=1.1,kind='paper')
    m.add('hem',Sketch().tube([(.172*cos(tau*i/30),.965+.01*sin(i),.128*sin(tau*i/30),.016) for i in range(31)],8),A,kind='cloth',glow=.25); strips(m,'hem',[(.08,.96,.15),(.13,.95,.13)],.62,.020,A,2)
    dial(m,'head',(0,1.78,.05),.245,.265,.07,A,0,2.5,hole=.20,seed=37,paint=lambda p,n: mix('b5b0b4','faf7f2',clamp(.7+.3*n.y+.3*nz(p,6)))); m.add('head',Sketch().ball((0,1.78,-.03),(.40,.44,.14)),'1a1820',kind='paper'); m.add('head',Sketch().tube([(0,1.40,0,.035),(0,1.56,0,.030)],8),'1a1820',kind='paper')
    # A crown of torn strips, standing out like the rays round a saint.
    for i in range(17):
        a=lerp_(-1.85,1.85,i/16); l=.32+.13*(i%2)+.05*sin(i*2.3); T=turn((0,0,-a)).to_3x3(); o=Vector((.235*sin(a),1.80+.255*cos(a),-.02-.014*(i%2))); s=Sketch(); prev=None; R=11
        for u in range(R+1):
            t=u/R; w=.040*sin(pi*(.16+.84*t))**.75*(1+.12*sin(i*3+t*9)); now=[s.bm.verts.new(TO@(o+T@Vector((x*w+.03*sin(i*1.7)*t*t,l*t,-.09*t*t+z)))) for x,z in((-1,0),(-.35,.008),(0,.013),(.35,.008),(1,0),(.35,-.006),(-.35,-.006))]
            if prev: [s.bm.faces.new((prev[j],now[j],now[(j+1)%7],prev[(j+1)%7])) for j in range(7)]
            else: s.bm.faces.new(now)
            prev=now
        s.bm.faces.new(prev); m.add('crest',s,page,kind='paper')
    def side(s_,k):
        # Sleeves rolled from a sheet, open at the cuff; what reaches out of them is ink.
        g=[]; s=Sketch(); N=28
        for j in range(11):
            t=j/10; x=.13+.70*t; r=.052+.020*t+.062*t**4; ring=[]
            for i in range(N): b_=tau*i/N; q=r*(1+.10*t*sin(b_*3+s_)); ring.append(s.bm.verts.new(TO@Vector(((x+.055*t**6*sin(b_*5+s_*2)+.03*t**6*sin(b_*9))*s_,1.335-.05*t*t+q*sin(b_)*(1+.25*t*(sin(b_)<0)),.05*t+q*cos(b_)*.92))))
            g.append(ring)
        for a_,b_ in zip(g,g[1:]):
            for i in range(N): s.bm.faces.new((a_[i],b_[i],b_[(i+1)%N],a_[(i+1)%N]))
        bmesh.ops.recalc_face_normals(s.bm,faces=s.bm.faces[:]); s.thick(.012); m.add('arm_'+k,s,page,kind='paper')
        m.add('arm_'+k,Sketch().tube([(.20*s_,1.33,.0,.030),(.55*s_,1.32,.03,.028),(.84*s_,1.285,.05,.024)],10),'1a1820',kind='paper'); claws(m,'arm_'+k,(.85*s_,1.285,.05),s_,1.05,4,'24212e',(.19*s_,-.045,.02))
        m.add('foot_'+k,Sketch().tube([(.10*s_,.74,0,.050),(.125*s_,.42,.02,.036),(.13*s_,.10,.0,.026)],12),page,kind='paper'); m.add('foot_'+k,Sketch().limb([(.13*s_,.06,-.02,.042),(.13*s_,.045,.10,.038),(.13*s_,.05,.20,.012)],12),'1a1820',fuse=.012,smooth=3,tris=260,kind='paper')
    two(side); return m
def metronome():
    # A stone that counts. Nobody has asked it to stop, because it would.
    m=Model('metronome'); b=m.pivot; b('body','root',(0,.42,0)); b('head','body',(0,1.72,0)); b('needle','body',(0,.62,.42))
    two(lambda s,k:(b('arm_'+k,'body',(.46*s,.92,.05)),b('foot_'+k,'root',(.28*s,.28,.02))))
    A='ff6a86'; ST=stone('34303a','938b92',7); s=Sketch(); g=[]
    for y,w,d in((.20,.66,.54),(.32,.66,.54),(.36,.58,.47),(1.52,.27,.23),(1.60,.27,.23)): g.append([s.bm.verts.new(TO@Vector((x*w,y,z*d))) for x,z in((-1,-1),(1,-1),(1,1),(-1,1))])
    for a_,b_ in zip(g,g[1:]):
        for i in range(4): s.bm.faces.new((a_[i],b_[i],b_[(i+1)%4],a_[(i+1)%4]))
    s.bm.faces.new(g[0]); s.bm.faces.new(g[-1]); bmesh.ops.subdivide_edges(s.bm,edges=s.bm.edges[:],cuts=5,use_grid_fill=True)
    for v in s.bm.verts: q=nz(v.co,4.2,3)*.030+nz(v.co,11,5)*.012; v.co+=Vector((v.co.x,v.co.y,0)).normalized()*q
    m.add('body',s,ST,bevel=.012,kind='stone')
    # A slot down the front with the scale cut beside it, and its light behind.
    f=lambda y: .47-(y-.36)/(1.52-.36)*.24+.012; m.add('body',Sketch().tube([(0,.60,f(.60),.046),(0,1.0,f(1.0),.036),(0,1.46,f(1.46),.026)],6),VOID); m.add('body',Sketch().tube([(0,.66,f(.66)+.022,.018),(0,1.0,f(1.0)+.020,.014),(0,1.40,f(1.40)+.014,.008)],6),A,glow=.9)
    for i in range(9):
        y=.66+.09*i; w=(.13 if i%3==0 else .08)*(1-.05*i)
        for s_ in(-1,1): m.add('body',Sketch().box((s_*(.10+w/2),y,f(y)+.002),(w,.016,.016),(-.2,0,0)),A if i%3==0 else '1a171d',glow=.55 if i%3==0 else 0)
    for i,(x,y) in enumerate(((-.34,.86),(.32,1.10),(-.24,1.24))): m.add('body',Sketch().tube([(x*1.25,y,.02,.012),(x*1.1,y-.12,.20-.1*i,.010),(x*1.3,y-.26,.10,.004)],5),VOID)
    slab(m,'head',(0,1.68,0),(.66,.12,.58),(0,.10,0),ST); slab(m,'head',(.02,1.80,0),(.46,.13,.40),(0,-.14,.03),ST); m.add('head',Sketch().cone((0,1.98,0),.26,.17,.01,(0,.3,0),4),ST,kind='stone',flat=True)
    # The pendulum: a blade, and the dial for its weight.
    m.add('needle',Sketch().tube([(0,.62,.50,.022),(0,1.60,.52,.018),(0,2.28,.52,.006)],8),iron(s=3),kind='metal'); m.add('needle',Sketch().plate([(-.05,-.10),(.05,-.10),(.17,.06),(.20,.16),(.10,.13),(0,.20),(-.10,.13),(-.20,.16),(-.17,.06)],.040,(0,1.62,.52)),iron('1b1a22','8d8892'),bevel=.010,kind='metal'); m.add('needle',Sketch().ball((0,1.66,.545),(.07,.07,.05),seg=12),A,glow=.9)
    dial(m,'body',(0,.55,.555),.215,.215,.07,A,-.10,2.0,seed=39,hole=.21); m.add('body',Sketch().torus((0,.55,.555),.24,.024,(pi/2-.10,0,0),seg=36),bronze())
    def side(s_,k):
        chain(m,'arm_'+k,(.42*s_,.96,.05),(.68*s_,.98,.22),.05,.044); m.add('arm_'+k,Sketch().ball((.74*s_,.98,.28),(.16,.15,.17)),bone); claws(m,'arm_'+k,(.75*s_,.98,.33),s_,1.1,4,bone,(0,.04,.18)); slab(m,'foot_'+k,(.30*s_,.13,.08),(.24,.27,.38),(0,.12*s_,0),ST)
    two(side); return m
ALL={f.__name__:f for f in(blot,inkling,quill,beetle,brute,crane,knight,glass,fuse,brolly,spiller,popper,stoker,worm,cock,snuffer,doll,metronome)}
if __name__=='__main__':
    from broken import shatter
    Sketch.soft=True
    for name in [a for a in sys.argv[1:] if a in ALL] or list(ALL):
        reset(); m=ALL[name](); m.bake(28,.45,skip=()); m.join()
        print(name,sum(len(p.vertices)-2 for o in bpy.data.objects if o.type=='MESH' for p in o.data.polygons),'triangles')
        export(os.path.join(OUT,'foe_%s.glb'%name),[m.root]); shatter(m,os.path.join(OUT,'broken/foe_%s.glb'%name),small=name=='inkling')
