"""The emptied hours: python husks.py [names] [--shots folder]

One family. Ink-dark bodies with simple silhouettes, a pale enamel dial for a
face with its hands pulled out, and a single colour that says which is which.
Joints keep the names game/foe.gd bends: head, arm_l/r, foot_l/r, wing_l/r...
"""
import os, sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from forge import *
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../art/story')
VOID='07040e'
INKY='241a3e'
def lined(lo='e9dcc0',hi='fffaf0',step=9,ink='9db4d8'):
    # Ruled notepaper: the lines wrap around whatever it was folded into.
    return lambda p,n: mix(mix(lo,hi,.5+.5*n.y),ink,.75 if (p.y*step)%1<.13 else 0)
def fold(m,pv,tris,paint,thick=.03):
    # Origami: stiff faceted sheets given a little thickness.
    s=Sketch()
    for t in tris:
        a,b,c=[Vector(q) for q in t]; n=(b-a).cross(c-a).normalized()*thick/2
        top=[s.bm.verts.new(TO@(q+n)) for q in (a,b,c)]; low=[s.bm.verts.new(TO@(q-n)) for q in (a,b,c)]
        s.bm.faces.new(top); s.bm.faces.new(low[::-1])
        for i in range(3): s.bm.faces.new((top[i],low[i],low[(i+1)%3],top[(i+1)%3]))
    m.add(pv,s,paint,bevel=thick*.3,kind='paper')

def clamp(t,a=0.0,b=1.0): return max(a,min(b,t))
def two(fn):
    for s,k in((-1,'r'),(1,'l')): fn(s,k)
def ink(accent='4a4478',lo=0.0,hi=1.6,deep='1c1730'):
    # Nearly black, with the accent soaking up from the hem and down the top.
    top=mix('443a78',accent,.35)
    return lambda p,n: mix(mix(deep,top,clamp(.32+.68*n.y)),accent,.82*(1-clamp((p.y-lo)/(hi-lo)))**1.7)
def bone(p,n): return mix('b9ab9c','fff8ea',clamp(.55+.5*n.y+.12*n.z))
brass=lambda: gilt('7a4a26','f2c67c')

class Mask:
    """A domed dial. outline(a) gives its radius; at(x,y) finds its surface."""
    def __init__(self,c,w,h,dome,shape=None,tilt=0.0):
        self.c=Vector(c); self.w=w; self.h=h; self.dome=dome; self.shape=shape or (lambda a:1.0); self.M=turn((tilt,0,0)).to_3x3()
    def edge(self,a): k=self.shape(a); return Vector((self.w*k*cos(a),self.h*k*sin(a),0))
    def at(self,x,y,lift=0.0):
        a=math.atan2(y/self.h,x/self.w); k=self.shape(a); r=clamp(math.hypot(x/self.w,y/self.h)/k)
        return self.c+self.M@Vector((x,y,self.dome*math.sqrt(max(0,1-r**2.4))+lift))
    def patch(self,m,pv,pts,paint=VOID,lift=.007,rings=5,**k):
        # A flat shape laid over the dome, following it.
        s=Sketch(); n=len(pts); cx=sum(p[0] for p in pts)/n; cy=sum(p[1] for p in pts)/n; prev=None
        mid=s.bm.verts.new(TO@self.at(cx,cy,lift))
        for r in range(1,rings+1):
            t=r/rings; ring=[s.bm.verts.new(TO@self.at(cx+(x-cx)*t,cy+(y-cy)*t,lift*(1 if r<rings else -.8))) for x,y in pts]
            for i in range(n):
                j=(i+1)%n
                s.bm.faces.new((mid,ring[i],ring[j])) if prev is None else s.bm.faces.new((prev[i],ring[i],ring[j],prev[j]))
            prev=ring
        m.add(pv,s,paint,ao=0,**({'kind':'matte'}|k))
    def build(self,m,pv,eyes,accent='8fb8ff',ticks=12,crack=((.1,.75),(.02,.5),(.2,.34),(.12,.14)),pin=True,paint=bone):
        s=Sketch(); R=9; N=56; g=[]
        for r in range(R+1):
            t=r/R; ring=[]
            for i in range(N):
                e=self.edge(tau*i/N)*t; ring.append(s.bm.verts.new(TO@(self.c+self.M@Vector((e.x,e.y,self.dome*math.sqrt(max(0,1-t**2.4)))))))
            g.append(ring)
        for back,z in((1.03,-.03),(.9,-.075),(.02,-.09)): g.append([s.bm.verts.new(TO@(self.c+self.M@(self.edge(tau*i/N)*back+Vector((0,0,z))))) for i in range(N)])
        for a,b in zip(g,g[1:]):
            for i in range(N): s.bm.faces.new((a[i],b[i],b[(i+1)%N],a[(i+1)%N]))
        bmesh.ops.remove_doubles(s.bm,verts=s.bm.verts,dist=1e-5); m.add(pv,s,paint,ao=.55,kind='skin')
        # The hours are still marked round the edge. Nothing points at them.
        for i in range(ticks):
            a=tau*i/ticks+pi/2; e=self.edge(a); d=Vector((-e.y,e.x,0)).normalized()*(.013 if i%3 else .02)*min(1.4,self.h/.3); lo,hi=(.80 if i%3 else .74),.9
            self.patch(m,pv,[(e.x*lo-d.x,e.y*lo-d.y),(e.x*hi-d.x,e.y*hi-d.y),(e.x*hi+d.x,e.y*hi+d.y),(e.x*lo+d.x,e.y*lo+d.y)],'6b5a6e',.005,2)
        for ex,ey,ew,eh,lean in eyes:
            for sg in((-1,1) if ex else (1,)):
                pts=[]
                for i in range(22):
                    a=tau*i/22; x=ew*cos(a)*(1-.22*sin(a)); y=eh*sin(a); l=lean*sg; pts.append((ex*sg+x*cos(l)-y*sin(l),ey+x*sin(l)+y*cos(l)))
                self.patch(m,pv,[(ex*sg+(x-ex*sg)*1.16,ey+(y-ey)*1.1) for x,y in pts],'8d7c86',.004); self.patch(m,pv,pts,VOID,.011)
                # One spark of the hour's colour, far down inside.
                q=self.at(ex*sg,ey-eh*.18,.012); self.patch(m,pv,[(ex*sg+ew*.3*cos(tau*i/10),ey-eh*.2+eh*.24*sin(tau*i/10)) for i in range(10)],accent,.017,2,glow=.95)
        if pin: q=self.at(0,0,.004); m.add(pv,Sketch().ball(q,(.05*self.h/.3,.05*self.h/.3,.03),seg=14),brass(),ao=0)
        if crack:
            P=[(self.w*x,self.h*y) for x,y in crack]; m.add(pv,Sketch().tube([(*self.at(x,y,.003),.011*(1-i/len(P))*self.h/.3+.003) for i,(x,y) in enumerate(P)],5),'4a3a50',ao=0)

def cloak(m,pv,rows,paint,tears=9,depth=.12,seg=72,c=(0,0),squash=1.0,sway=.0,sharp=1.6,kind='cloth',seed=1,fold=.05,ember=None,lining=None,**k):
    # rows: (radius,height,z shift) from the neck down; the hem is torn.
    # ember: the hem is still burning down in this colour. lining: what shows
    # in the tears.
    if lining:
        cloak(m,pv,[(r*.93,y-.02,z) for r,y,z in rows],lining,tears+2,depth*.7,seg,c,squash,sway,sharp,kind,seed+3,fold*.6)
    if ember:
        low=rows[-1][1]; old=paint; edge=lambda p: clamp((low+depth*.35-p.y)/(depth*1.1))
        paint=lambda p,n: mix(old(p,n) if callable(old) else old,ember,edge(p)**1.3); k['glow']=lambda p,n: .62*edge(p)**2
    s=Sketch(); g=[]; n=len(rows)
    for j,(r,y,z) in enumerate(rows):
        t=j/(n-1); ring=[]
        for i in range(seg):
            a=tau*i/seg; w=1+fold*t*sin(a*tears+seed)+.02*sin(a*3+seed*2)
            tooth=abs(((a*tears/tau+.13*sin(a*2+seed))%1)*2-1)**sharp
            ring.append(s.bm.verts.new(TO@Vector((c[0]+r*w*cos(a),y-depth*(tooth-.35+.25*sin(a*2.3+seed))*t**4,c[1]+z+r*w*sin(a)*squash))))
        g.append(ring)
    for a,b in zip(g,g[1:]):
        for i in range(seg): s.bm.faces.new((a[i],b[i],b[(i+1)%seg],a[(i+1)%seg]))
    m.add(pv,s,paint,kind=kind,ao=.6,**k)

def horn(pts,sides=12): return Sketch().tube(pts,sides)
def curve(a,b,c,r0,r1,n=12,power=1.0):
    A,B,C=Vector(a),Vector(b),Vector(c); return [(*(A*(1-t)**2+B*2*t*(1-t)+C*t*t),r0+(r1-r0)*t**power) for t in [i/n for i in range(n+1)]]
def bell(m,pv,p,r,rot=(0,0,0),paint=None,inner='ffb860'):
    s=Sketch().lathe([(0,.0),(.32*r,-.02*r),(.62*r,-.2*r),(.74*r,-.62*r),(.84*r,-1.0*r),(1.06*r,-1.24*r),(1.02*r,-1.3*r),(.86*r,-1.18*r),(.66*r,-.7*r),(.4*r,-.3*r),(0,-.22*r)],p,rot,36); m.add(pv,s,paint or brass(),kind='metal')
    q=Vector(p)+turn(rot).to_3x3()@Vector((0,-.98*r,0)); m.add(pv,Sketch().torus(Vector(p)+turn(rot).to_3x3()@Vector((0,-.8*r,0)),.8*r,.045*r,rot),brass()); m.add(pv,Sketch().ball(q,.44*r),inner,glow=.35)
def claw(m,pv,p,s_,k=1.0,n=3,paint='d8cbb8',down=(0,-.13,.05)):
    for i in range(n):
        x=(i-(n-1)/2)*.075*k; a=Vector(p)+Vector((x,0,.02)); d=Vector(down)*k; m.add(pv,horn(curve(a,a+d*.6+Vector((x*.35,0,.05*k)),a+d+Vector((x*.1,0,-.0)),.032*k,.003,6),8),paint)

def cog(m,pv,p,R,h,rot=(0,0,0),n=12,paint=None,hole=.42):
    # A toothed wheel with a hub and a bright middle.
    s=Sketch().lathe([(R*hole,-h/2),(R*.92,-h/2),(R,-h*.3),(R,h*.3),(R*.92,h/2),(R*hole,h/2),(R*hole,-h/2)],p,rot,n*4,wave=lambda a,y:1+.13*(1 if cos(a*n+.4)>.0 else -.35)); m.add(pv,s,paint or brass(),kind='metal')
    for i in range(4): a=pi*i/4; m.add(pv,Sketch().box(p,(R*hole*2.1,h*.5,R*.1),tuple(rot)) if i%2==0 and 0 else Sketch().tube([(*(Vector(p)+turn(rot).to_3x3()@Vector((R*hole*1.05*cos(a+j),0,R*hole*1.05*sin(a+j)))),R*.06) for j in(0,pi)],8),paint or brass())
    m.add(pv,Sketch().ball(p,(R*.36,)*3),brass())
def chain(m,pv,pts,r=.045,paint=None):
    P=[Vector(q) for q in pts]
    for i,(a,b) in enumerate(zip(P,P[1:])):
        d=(b-a).normalized(); c=(a+b)/2; yaw=math.atan2(d.x,d.z); m.add(pv,Sketch().torus(tuple(c),r,r*.3,(math.asin(clamp(-d.y,-1,1)),yaw,pi/2*(i%2)),12,5,(.72,1.25)),paint or brass())
def book(m,pv,p,size,rot,cover,tilt=0):
    w,h,d=size; M=Matrix.Translation(p)@turn(rot)
    m.add(pv,Sketch().box(p,(w*.94,h*.7,d*.94),rot),lambda q,n: mix('d8c49c','fff6de',.6+.4*sin(q.y*110)),kind='paper')
    for y in(-h*.42,h*.42): m.add(pv,Sketch().box(tuple(M@Vector((0,y,0))),(w,h*.16,d),rot),cover,bevel=.01,kind='cloth')
    m.add(pv,Sketch().box(tuple(M@Vector((-w*.48,0,0))),(w*.07,h,d),rot),cover,bevel=.01,kind='cloth')

def blot():
    # What is left of an alarm that nobody got up for.
    m=Model('blot'); b=m.pivot; b('body','root',(0,.5,0)); b('head','body',(0,.86,.05)); b('tail','body',(0,.62,-.42))
    two(lambda s,k:(b('arm_'+k,'body',(.4*s,.76,.08)),b('foot_'+k,'root',(.24*s,.3,0))))
    A='5a55c8'; body=ink(A,.15,1.2)
    s=Sketch().ball((0,.62,-.04),(1.0,.86,.92)).ball((0,.42,-.02),(.86,.52,.82)).ball((0,.95,-.06),(.74,.62,.7)); m.add('body',s,body,fuse=.035,smooth=6,tris=2600,kind='cloth')
    cloak(m,'body',[(.36,.98,-.04),(.5,.8,-.04),(.56,.6,-.04),(.6,.42,-.04),(.66,.24,-.04)],body,9,.16,squash=.94,seed=2,ember='b79cff',lining='8f6cf0')
    # Mended at the back, twice, by somebody fond of it.
    m.add('body',Sketch().ball((.2,.62,-.44),(.3,.28,.1),(0,2.75,.2)),'e88fc4',kind='cloth'); m.add('body',Sketch().ball((-.26,.44,-.45),(.24,.22,.1),(0,-2.7,-.3)),'6fd0e8',kind='cloth')
    for i in range(6): a=tau*i/6; m.add('body',Sketch().ball((.2+.13*cos(a),.62+.12*sin(a),-.49+.02*cos(a)),(.03,.03,.03),seg=8),bone,ao=0)
    s=Sketch().limb([(0,.62,-.36,.2),(0,.6,-.62,.13),(.03,.78,-.82,.08),(.0,1.0,-.86,.03),(-.03,1.12,-.78,.008)]); m.add('tail',s,body,fuse=.022,smooth=5,tris=700,kind='cloth')
    s=Sketch().ball((0,1.0,.02),(.86,.78,.72)); m.add('head',s,body,kind='cloth')
    Mask((0,.98,.27),.4,.38,.2,lambda a:1+.05*sin(a*2+pi/2)*0-.10*clamp(-sin(a))*abs(cos(a))).build(m,'head',[(.15,-.03,.075,.135,.12)],A and '9d98ff')
    # Twin bells where ears would go, and the hammer that never stops worrying.
    def side(s_,k):
        m.add('head',horn(curve((.2*s_,1.26,.02),(.3*s_,1.42,0),(.36*s_,1.5,-.02),.045,.04,6)),brass()); bell(m,'head',(.4*s_,1.62,-.03),.2,(0,0,-.62*s_),inner='c9b4ff')
        s=Sketch().limb([(.4*s_,.76,.08,.11),(.58*s_,.56,.2,.075),(.56*s_,.42,.34,.09)],12); m.add('arm_'+k,s,body,fuse=.022,smooth=4,tris=900,kind='cloth'); claw(m,'arm_'+k,(.56*s_,.4,.38),s_,1.15)
        s=Sketch().limb([(.24*s_,.3,0,.1),(.25*s_,.13,.02,.085)],12).ball((.25*s_,.08,.09),(.22,.16,.36)); m.add('foot_'+k,s,body,fuse=.022,smooth=4,tris=600,kind='cloth')
    two(side); m.add('head',horn(curve((0,1.34,-.05),(0,1.5,-.1),(.04,1.6,-.04),.03,.022,6)),brass()); m.add('head',Sketch().ball((.05,1.62,-.03),(.13,.1,.1)),brass()); return m

def inkling():
    # A minute, or most of one.
    m=Model('inkling'); b=m.pivot; b('body','root',(0,.34,0)); b('head','body',(0,.5,.0)); two(lambda s,k:(b('foot_'+k,'root',(.14*s,.22,0)),b('arm_'+k,'body',(.3*s,.46,.05))))
    body=lambda p,n: mix(mix('4a1a6a','c04ac8',clamp(.3+.7*n.y)),'ff7ad0',.9*clamp((p.y-.95)*2.2)+.5*clamp((.3-p.y)*3))
    s=Sketch().ball((0,.52,0),(.78,.72,.74)).limb([(0,.8,-.04,.2),(.0,1.08,-.14,.1),(.06,1.28,-.12,.05),(.16,1.38,-.06,.012)]); m.add('head',s,body,fuse=.03,smooth=6,tris=1700,kind='gloss',glow=lambda p,n:.55*clamp((p.y-1.05)*3))
    # It never quite holds its shape: drips below, beads that fly off above.
    s=Sketch()
    for i in range(9): a=tau*i/9+.2; l=.1+.07*(i*5%3); s.limb([(.27*cos(a),.36,.25*sin(a),.075),(.3*cos(a),.3-l*.6,.28*sin(a),.05),(.31*cos(a),.27-l,.29*sin(a),.06)],10)
    m.add('body',s,body,fuse=.022,smooth=2,tris=1500,kind='gloss')
    for x,y,z,r in((.27,1.42,-.02,.075),(-.1,1.2,.12,.055),(.34,1.22,-.16,.045)): m.add('head',Sketch().ball((x,y,z),r*1.6,seg=14),'ff9be0',kind='gloss',glow=.6)
    Mask((0,.52,.2),.29,.27,.18).build(m,'head',[(.11,-.02,.055,.095,.1)],'ff9be0',ticks=8,crack=((-.3,.8),(-.2,.5),(-.4,.3)),pin=False)
    def side(s_,k):
        s=Sketch().limb([(.14*s_,.24,0,.07),(.15*s_,.1,.02,.055)],10).ball((.15*s_,.06,.06),(.15,.11,.24)); m.add('foot_'+k,s,body,fuse=.02,smooth=3,tris=300,kind='cloth')
        m.add('arm_'+k,horn(curve((.3*s_,.46,.05),(.5*s_,.44,.12),(.56*s_,.3,.24),.055,.008,8)),body,kind='cloth')
    two(side); return m

def quill():
    # It signs for things on behalf of people who are not in.
    m=Model('quill'); b=m.pivot; b('body','root',(0,.6,0)); b('head','body',(0,1.36,.02)); b('hem','body',(0,.72,0))
    two(lambda s,k:(b('arm_'+k,'body',(.24*s,1.2,.03)),b('foot_'+k,'root',(.12*s,.34,0)))); b('crest','head',(0,1.72,-.1))
    A='2fa39a'; body=ink(A,.1,1.3)
    cloak(m,'body',[(.13,1.36,0),(.25,1.24,0),(.29,1.08,0),(.25,.9,0),(.27,.76,0)],body,7,0,squash=.86,fold=.02)
    cloak(m,'hem',[(.24,.92,0),(.29,.74,0),(.36,.52,-.02),(.44,.32,-.05),(.52,.14,-.08)],body,8,.2,squash=.9,seed=3,fold=.08,ember='7dfff0',lining='27b8b0')
    # A satchel of other people's letters, and an inkwell at the hip.
    m.add('body',Sketch().tube([(-.2,1.3,.14,.022),(0,1.08,.3,.022),(.26,.86,.1,.022)],8),'9a5a34',kind='cloth'); m.add('body',Sketch().tube([(-.2,1.3,.14,.022),(-.06,1.2,-.26,.022),(.26,.86,-.1,.022)],8),'9a5a34',kind='cloth')
    for i,(x,y,r) in enumerate(((-.05,1.12,.075),(.1,1.05,.06),(.02,1.0,.055))): m.add('body',Sketch().lathe([(0,-.27),(r,-.27),(r,.27),(0,.27)],(x,y,-.33-.03*i),(0,0,1.05),18),lined(step=30),kind='paper'); m.add('body',Sketch().lathe([(r*1.08,-.035),(r*1.12,0),(r*1.08,.035)],(x,y,-.33-.03*i),(0,0,1.05),18),['e0445c','f2b33a','4a8ae0'][i],kind='cloth')
    m.add('body',Sketch().lathe([(0,-.1),(.1,-.09),(.115,-.02),(.08,.05),(.05,.07),(.05,.11),(0,.11)],(.31,.8,.1),seg=20),'2fd0c4',kind='gloss',glow=.5); m.add('body',Sketch().torus((.31,.9,.1),.055,.016),brass())
    # A collar like an upturned page.
    s=Sketch(); g=[]
    for i in range(23):
        a=lerp_(-2.3,2.3,i/22)-pi/2; g.append([s.bm.verts.new(TO@Vector((r*cos(a),y+.05*sin(i*1.7)*(q>1),-.02-r*sin(a)*-1*.9))) for q,(r,y) in enumerate(((.15,1.28),(.25,1.4),(.36,1.56)))])
    for a_,b_ in zip(g,g[1:]):
        for k in range(2): s.bm.faces.new((a_[k],b_[k],b_[k+1],a_[k+1]))
    m.add('body',s,lambda p,n: mix('2a2440',A,clamp((p.y-1.3)*3.4)),kind='cloth')
    s=Sketch().ball((0,1.62,-.03),(.42,.56,.42)); m.add('head',s,body,kind='cloth')
    Mask((0,1.58,.08),.2,.36,.17,lambda a:1+.16*clamp(-sin(a))**6-.22*clamp(-sin(a))*abs(cos(a))).build(m,'head',[(.083,.06,.045,.125,.14)],'7dfff0',ticks=12,crack=((-.5,.75),(-.3,.55),(-.62,.36)),pin=False)
    m.add('head',horn(curve((0,1.36,.21),(0,1.24,.3),(0,1.06,.29),.035,.003,8),8),brass())
    # The feather it writes with has grown in.
    P=curve((0,1.74,-.1),(0,2.25,-.12),(.0,2.6,-.62),.026,.006,22); m.add('crest',Sketch().tube(P,8),'e9dcc4')
    for sg in(-1,1):
        s=Sketch(); prev=None; N=len(P)
        for i in range(2,N):
            q=Vector(P[i][:3]); t=(i-2)/(N-3); w=.19*sin(pi*clamp(.12+.88*t))**.7*(1-.22*((i*3)%4==0)); d=(Vector(P[i][:3])-Vector(P[i-1][:3])).normalized()
            now=(s.bm.verts.new(TO@q),s.bm.verts.new(TO@(q+Vector((sg*w*.8,0,0))-d*w*.55+Vector((0,0,.03*w)))),s.bm.verts.new(TO@(q+Vector((sg*w*.4,.0,.0))-d*w*.22)))
            if prev: s.bm.faces.new((prev[0],now[0],now[2],prev[2])); s.bm.faces.new((prev[2],now[2],now[1],prev[1]))
            prev=now
        m.add('crest',s,lambda p,n: mix('3fb8ac','f4f0e2',clamp((p.y-1.9)*1.6-abs(p.x)*1.2)),kind='leaf' if 0 else 'cloth',ao=.3)
    def side(s_,k):
        s=Sketch().limb([(.24*s_,1.2,.03,.085),(.38*s_,.98,.05,.055),(.34*s_,.78,.22,.05)],12); m.add('arm_'+k,s,body,fuse=.02,smooth=4,tris=700,kind='cloth')
        cloak(m,'arm_'+k,[(.07,.98,0),(.1,.88,.06),(.13,.76,.14)],body,5,.07,28,(.355*s_,.07)); claw(m,'arm_'+k,(.34*s_,.76,.25),s_,.9)
        s=Sketch().limb([(.12*s_,.36,0,.05),(.13*s_,.1,0,.04)],10); m.add('foot_'+k,s,'1c1730',kind='cloth'); m.add('foot_'+k,horn(curve((.13*s_,.09,-.04),(.13*s_,.06,.1),(.13*s_,.02,.26),.055,.006,7)),'2a2440',kind='cloth')
    two(side); return m
def lerp_(a,b,t): return a+(b-a)*t

def beetle():
    # Wound up in spring. Nobody told it that it could stop.
    m=Model('beetle'); b=m.pivot; b('body','root',(0,.5,0)); b('head','body',(0,.62,.5)); b('key','body',(0,1.32,-.22))
    two(lambda s,k:(b('arm_'+k,'body',(.5*s,.5,.34)),b('foot_'+k,'root',(.44*s,.36,-.12)),b('shell_'+k,'body',(.1*s,1.08,.34))))
    A='c98a2e'; body=ink('7a5530',.1,.9)
    m.add('body',Sketch().ball((0,.58,-.06),(1.06,.76,1.24)).ball((0,.62,.36),(.76,.6,.5)),body,fuse=.035,smooth=5,tris=1800,kind='cloth')
    # Two wing cases like the halves of a watch, chased with brass.
    def side(s_,k):
        s=Sketch(); g=[]
        for i in range(17):
            u=i/16; row=[]
            for j in range(13):
                v=j/12; a=pi*.5*v; th=pi*u; r=sin(th)**.62; q=Vector((s_*(.035+.68*r*sin(a)),.52+.86*r*cos(a)*1.0-.02,-.12-.86*cos(th)*-1*(-1 if 0 else 1)))
                row.append(s.bm.verts.new(TO@q))
            g.append(row)
        for a_,b_ in zip(g,g[1:]):
            for j in range(12): s.bm.faces.new((a_[j],b_[j],b_[j+1],a_[j+1]))
        bmesh.ops.remove_doubles(s.bm,verts=s.bm.verts,dist=1e-4)
        m.add('shell_'+k,s,lambda p,n: mix(mix(mix('251a66','2f8fb8',clamp((p.z+.7)*.8)),'9a7bff',clamp(n.y*.8-.1)),'ffb23c',.85*clamp((.74-p.y)*3)),kind='gloss')
        for v in(.38,.72):
            a=pi*.5*v; m.add('shell_'+k,Sketch().tube([(s_*(.035+.69*sin(pi*u)**.62*sin(a)),.52+.87*sin(pi*u)**.62*cos(a),-.12-.86*cos(pi*u),.02) for u in [.1+.8*i/18 for i in range(19)]],7),brass())
        # Horns like a pair of hour hands, for tossing.
        P=curve((.24*s_,.78,.76),(.62*s_,1.0,1.08),(.2*s_,1.34,1.38),.085,.012,14); m.add('head',horn(P),bone,kind='skin'); q=Vector(P[8][:3]); m.add('head',Sketch().torus(q,.075,.022,(.9,0,-.3*s_)),brass())
        for i,(z,kz) in enumerate(((.34,1),)):
            s=Sketch().limb([(.5*s_,.52,z,.1),(.78*s_,.5,z+.14,.07),(.76*s_,.16,z+.26,.055)],12); m.add('arm_'+k,s,body,fuse=.022,smooth=4,tris=700,kind='cloth'); m.add('arm_'+k,horn(curve((.76*s_,.18,z+.26),(.77*s_,.06,z+.34),(.74*s_,.02,z+.46),.055,.005,6)),bone)
        for z in(-.12,-.58):
            s=Sketch().limb([(.42*s_,.44,z,.1),(.76*s_,.52,z-.06,.065),(.82*s_,.12,z-.1,.05)],12); m.add('foot_'+k,s,body,fuse=.022,smooth=4,tris=700,kind='cloth'); m.add('foot_'+k,horn(curve((.82*s_,.14,z-.1),(.86*s_,.04,z-.06),(.86*s_,.02,z+.06),.05,.005,6)),bone)
    two(side)
    m.add('head',Sketch().ball((0,.62,.56),(.72,.6,.5)),body,kind='cloth')
    Mask((0,.62,.68),.38,.27,.17,lambda a:1-.12*clamp(sin(a))*abs(cos(a))+.08*clamp(-sin(a))**4).build(m,'head',[(.15,.0,.062,.095,-.42)],'ffc861',ticks=12,crack=((.5,.8),(.36,.45),(.6,.2)),pin=True)
    # The key turns on its own. It is best not to ask what with.
    m.add('key',Sketch().cone((0,1.42,-.22),.36,.06,.06),brass()); two(lambda s_,k: m.add('key',Sketch().torus((.17*s_,1.7,-.22),.14,.045,(pi/2,0,0),28,10),brass())); m.add('key',Sketch().torus((0,1.36,-.22),.12,.035),brass()); return m

def brute():
    # The noon bell, with nobody left to call in.
    m=Model('brute'); b=m.pivot; b('body','root',(0,.5,0)); b('head','body',(0,1.12,.36))
    two(lambda s,k:(b('arm_'+k,'body',(.62*s,1.28,.02)),b('foot_'+k,'root',(.26*s,.36,-.04))))
    A='d8503a'; body=ink('8a3040',.1,1.3)
    s=Sketch().ball((0,1.12,-.1),(1.5,.98,1.06)).ball((0,.72,-.06),(.96,.78,.82)).ball((.5,1.34,-.08),(.72,.6,.72)).ball((-.5,1.34,-.08),(.72,.6,.72)).ball((0,1.42,-.26),(.9,.66,.7)); m.add('body',s,body,fuse=.045,smooth=7,tris=3200,kind='cloth')
    cloak(m,'body',[(.5,.86,-.05),(.54,.7,-.05),(.58,.52,-.05),(.64,.32,-.05)],lambda p,n: mix('a8303c','3a1c44',clamp((p.y-.3)*1.8)),8,.2,squash=.86,seed=4,fold=.06,ember='ff8a4a',lining='e0563a')
    # A gear it no longer drives, and the chain that used to ring it.
    cog(m,'body',(0,1.12,-.62),.4,.1,(pi/2+.12,0,0),11,gilt('7a4422','ffc46a')); m.add('body',Sketch().ball((0,1.12,-.68),(.2,.2,.1)),'ff8a4a',glow=.8,ao=0)
    chain(m,'body',[(-.46,1.42,.36),(-.42,1.3,.41),(-.36,1.18,.44),(-.28,1.07,.46),(-.2,.97,.46),(-.1,.88,.45),(0,.83,.44)],.055)
    chain(m,'body',[(.46,1.42,.36),(.42,1.3,.41),(.36,1.18,.44),(.28,1.07,.46),(.2,.97,.46),(.1,.88,.45),(0,.83,.44)],.055)
    # A mainspring, sprung, through the shoulders.
    P=[]; 
    for i in range(64): a=i/64*tau*2.6; r=.1+.42*(i/63); P.append((r*cos(a),1.56+r*sin(a)*.86,-.52-.06*sin(a),.03))
    m.add('body',Sketch().tube(P,8),brass())
    s=Sketch().torus((0,.8,-.05),.5,.055,squash=(1,.86)); m.add('body',s,'7c4a2c',kind='cloth'); m.add('body',Sketch().lathe([(0,-.02),(.11,-.02),(.115,.02),(0,.04)],(0,.8,.4),(pi/2,0,0),26),brass())
    m.add('head',Sketch().ball((0,1.16,.38),(.56,.52,.42)),body,kind='cloth')
    Mask((0,1.14,.5),.26,.27,.13,lambda a:1-.1*clamp(-sin(a))*abs(cos(a))).build(m,'head',[(.1,-.01,.045,.075,-.3)],'ff8a5c',ticks=12,crack=((.2,.9),(.0,.55),(.3,.3),(.1,.05)),pin=False)
    two(lambda s_,k: m.add('head',horn(curve((.18*s_,1.34,.46),(.4*s_,1.5,.52),(.42*s_,1.76,.44),.06,.006,9)),bone,kind='skin'))
    def side(s_,k):
        s=Sketch().ball((.66*s_,1.3,.02),(.6,.58,.6)).limb([(.7*s_,1.24,.02,.2),(.95*s_,.94,.12,.15),(.94*s_,.74,.24,.17)],14); m.add('arm_'+k,s,body,fuse=.035,smooth=5,tris=1500,kind='cloth')
        m.add('arm_'+k,Sketch().lathe([(0,.36),(.17,.33),(.3,.22),(.355,.06),(.375,.0),(.34,-.0),(.26,.17),(0,.28)],(.7*s_,1.32,.02),(0,0,-.5*s_),36),gilt('8a4a26','ffcf7a'),kind='metal')
        for i in range(7): a=tau*i/7; q=Vector((.7*s_,1.32,.02))+turn((0,0,-.5*s_)).to_3x3()@Vector((.355*cos(a),.09,.355*sin(a))); m.add('arm_'+k,Sketch().ball(tuple(q),(.06,.06,.06),seg=10),bone,ao=0)
        m.add('arm_'+k,Sketch().torus((.95*s_,.84,.18),.19,.05,(.35,0,0)),'7c4a2c',kind='cloth')
        bell(m,'arm_'+k,(.94*s_,.84,.24),.36,(.18,0,-.06*s_),gilt('6a3a22','e8ac62'),'ff7a4a')
        s=Sketch().limb([(.26*s_,.4,-.04,.16),(.27*s_,.16,-.02,.13)],12).ball((.27*s_,.09,.05),(.32,.2,.44)); m.add('foot_'+k,s,body,fuse=.028,smooth=4,tris=700,kind='cloth')
    two(side); return m

def crane():
    # A letter that was never sent and has been furious about it since.
    m=Model('crane'); b=m.pivot; b('body','root',(0,1.0,0)); b('head','body',(0,1.24,.4)); b('tail','body',(0,1.0,-.42))
    for s,k in((-1,'r'),(1,'l')): b('wing_'+k,'body',(.12*s,1.14,.02)); b('tip_'+k,'wing_'+k,(.84*s,1.3,-.06))
    A='e0475a'; page=lambda p,n: mix('4a4266','241d3a',.5+.5*n.y) if n.y<.0 and 0 else mix(mix('d9cdb8','fffaf0',clamp(.5+.6*n.y)),A,clamp((abs(p.x)-1.05)*1.9))
    dark=lambda p,n: mix('1c1730','4a4070',clamp(.5+.5*n.y))
    keel=(0,.62,.05); chest=(0,1.0,.52); back=(0,1.02,-.5); top=(0,1.3,.04)
    for s in(-1,1):
        side=(.25*s,1.06,.02); fold(m,'body',[(keel,chest,side),(keel,side,back),(chest,top,side),(side,top,back)],dark,.035)
        fold(m,'tail',[((0,1.04,-.3),(.12*s,1.05,-.6),(.05*s,1.7,-1.2)),((0,.98,-.4),(.2*s,1.0,-.8),(.34*s,1.16,-1.5))],lambda p,n: mix('4a4070',A,clamp((-p.z-.8)*1.7)),.03)
        fold(m,'head',[((0,1.0,.32),(.12*s,1.12,.42),(0,1.76,.7)),((.12*s,1.12,.42),(0,1.22,.54),(0,1.76,.7))],dark,.03)
        k='r' if s<0 else 'l'
        fold(m,'wing_'+k,[((.05*s,1.14,.36),(.88*s,1.36,.24),(.05*s,1.14,-.32)),((.88*s,1.36,.24),(.84*s,1.26,-.46),(.05*s,1.14,-.32)),((.05*s,1.14,-.3),(.84*s,1.26,-.44),(.46*s,1.12,-.72))],page,.03)
        fold(m,'tip_'+k,[((.86*s,1.35,.24),(1.8*s,1.62,-.1),(.84*s,1.27,-.46)),((.84*s,1.27,-.46),(1.8*s,1.62,-.1),(1.36*s,1.28,-.7)),((.84*s,1.27,-.44),(1.36*s,1.28,-.7),(.9*s,1.14,-.8))],page,.028)
        for t in(.25,.5,.75): fold(m,'wing_'+k,[((.12*s,1.175-.0*t,.3-.55*t),(.84*s,1.365-.1*t,.2-.6*t),(.84*s,1.365-.1*t,.17-.6*t))],'8d83a8',.012)
        m.add('head',horn(curve((.09*s,1.86,.62),(.2*s,2.02,.5),(.24*s,2.2,.3),.035,.004,8),8),bone)
    m.add('head',Sketch().ball((0,1.72,.66),(.3,.34,.3)),dark,kind='paper')
    Mask((0,1.72,.72),.175,.2,.13,lambda a:1+.1*clamp(-sin(a))**4).build(m,'head',[(.075,.03,.036,.062,-.3)],'ff6a70',ticks=0,crack=((-.2,.8),(-.05,.5),(-.3,.3)),pin=False)
    m.add('head',horn(curve((0,1.67,.8),(0,1.66,1.12),(0,1.5,1.36),.066,.004,10)),lambda p,n: mix('fff4e0','f0a03c',clamp((p.z-.86)*3)))
    s=Sketch(); s.lathe([(0,-.03),(.12,-.03),(.14,0),(.12,.04),(.085,.05),(.075,.03),(0,.03)],(0,.96,.5),(1.35,0,0),30,wave=lambda a,y:1+.06*sin(a*5)); m.add('body',s,A,kind='gloss',glow=.25); return m

def knight():
    # It keeps the time it was given, and lets nobody past it.
    m=Model('knight'); b=m.pivot; b('body','root',(0,.7,0)); b('head','body',(0,1.62,0)); b('hem','body',(0,.96,0))
    two(lambda s,k:(b('arm_'+k,'body',(.32*s,1.46,0)),b('foot_'+k,'root',(.14*s,.56,0))))
    A='4a7fe0'; body=ink('3a4f98',.2,1.5)
    s=Sketch().lathe([(0,.86),(.2,.88),(.2,1.04),(.28,1.3),(.32,1.46),(.22,1.58),(.1,1.66),(0,1.68)],seg=36,squash=.8); m.add('body',s,body,kind='cloth')
    s=Sketch().lathe([(.215,1.04),(.3,1.28),(.345,1.44),(.33,1.5),(.2,1.55),(.19,1.5),(.27,1.42),(.2,1.1)],seg=36,squash=.86); m.add('body',s,lambda p,n: mix('56618c','dfe6fa',clamp(.45+.6*n.y+.2*n.z)),kind='metal')
    cloak(m,'hem',[(.21,1.06,0),(.27,.9,0),(.34,.68,-.01),(.4,.46,-.03),(.46,.28,-.06)],lambda p,n: mix('26346e','4a62b8',clamp((p.y-.3)*1.3)) if p.z>.1 and abs(p.x)<.17 else body(p,n),8,.17,squash=.85,seed=5,fold=.07,ember='9cc4ff',lining='5a8cff')
    m.add('body',Sketch().torus((0,1.05,0),.225,.04,squash=(1,.84)),brass())
    # Long torn cape behind.
    s=Sketch(); g=[]
    for i in range(15):
        u=i/14*2-1; row=[]
        for j in range(12): v=j/11; row.append(s.bm.verts.new(TO@Vector((u*(.26+.26*v),1.54-1.3*v-.14*(abs(((u*3.3)%1)*2-1)*v**5),-.2-.3*v+.1*u*u-.03*sin(u*9)*v))))
        g.append(row)
    for a_,b_ in zip(g,g[1:]):
        for j in range(11): s.bm.faces.new((a_[j],b_[j],b_[j+1],a_[j+1]))
    m.add('hem',s,lambda p,n: mix(mix('2c3f9c','5f8cff',clamp(1-(p.y-.2)*.9)),'ffd98a',1 if abs(abs(p.x)-(.26+.26*clamp((1.54-p.y)/1.3)))<.035 else 0),kind='cloth',ao=.5)
    # A sun on its back, for want of one overhead.
    m.add('hem',Sketch().lathe([(0,0),(.105,0),(.105,.03),(0,.045)],(0,1.0,-.37),(-pi/2-.22,0,0),26),brass())
    for i in range(8): a=tau*i/8; m.add('hem',Sketch().box((.17*cos(a),1.0+.17*sin(a),-.375+.04*sin(a)),(.09,.035,.02),(0,0,a)),brass())
    m.add('head',Sketch().ball((0,1.84,-.03),(.44,.54,.46)),lambda p,n: mix('56618c','dfe6fa',clamp(.4+.6*n.y)),kind='metal')
    Mask((0,1.8,.1),.205,.31,.15,lambda a:1+.12*clamp(-sin(a))**5-.2*clamp(-sin(a))*abs(cos(a))).build(m,'head',[(.085,.04,.038,.1,-.22)],'a8c8ff',ticks=12,crack=((.4,.8),(.2,.5),(.45,.25)),pin=False)
    # Its crest is a pair of hands, stopped at ten to two.
    two(lambda s_,k: m.add('head',Sketch().plate([(-.03,0),(-.055,.3),(-.02,.42),(0,.66 if s_<0 else .5),(.02,.42),(.055,.3),(.03,0)],.035,(.07*s_,2.04,-.08),(-.25,0,-.62*s_)),brass(),bevel=.01))
    def side(s_,k):
        m.add('arm_'+k,Sketch().lathe([(0,.13),(.12,.11),(.19,.02),(.21,-.09),(.17,-.08),(0,0)],(.36*s_,1.46,0),(0,0,-.35*s_),28),lambda p,n: mix('56618c','dfe6fa',clamp(.45+.6*n.y)),kind='metal')
        s=Sketch().limb([(.35*s_,1.42,0,.08),(.47*s_,1.16,.02,.06),(.44*s_,.94,.2,.06)],12).ball((.44*s_,.92,.24),(.15,.16,.16)); m.add('arm_'+k,s,body,fuse=.02,smooth=4,tris=800,kind='cloth')
        s=Sketch().limb([(.14*s_,.6,0,.075),(.15*s_,.12,0,.055)],12); m.add('foot_'+k,s,body,kind='cloth'); m.add('foot_'+k,horn(curve((.15*s_,.1,-.06),(.15*s_,.1,.12),(.15*s_,.02,.3),.08,.008,8)),lambda p,n: mix('56618c','dfe6fa',clamp(.45+.6*n.y)),kind='metal')
    two(side)
    # The minute hand of something very large.
    q=(-.44,.92,.26); s=Sketch().tube([(-.44,.92-.32,.26-.44,.03),(-.44,.92+.0,.26,.03),(-.44,1.2,.64,.026)],10); m.add('arm_r',s,'4a2c3e',kind='gloss'); M=(.94,0,0)
    s=Sketch().plate([(-.03,0),(-.1,.16),(-.035,.3),(-.055,.62),(0,1.0),(.055,.62),(.035,.3),(.1,.16),(.03,0)],.04,(-.44,1.16,.59),M); m.add('arm_r',s,lambda p,n: mix('aeb9dc','ffffff',clamp(.5+.5*n.x+.3*n.y)),bevel=.012,kind='metal'); m.add('arm_r',Sketch().torus((-.44,1.15,.58),.075,.022,(.94+pi/2,0,0)),brass())
    # The dial it was cut from makes a respectable shield.
    c=Vector((.5,1.02,.36)); R=(pi/2-.05,.3,0); s=Sketch().lathe([(0,-.03),(.38,-.03),(.42,0),(.4,.04),(.34,.05),(0,.085)],c,R,44); m.add('arm_l',s,bone,kind='skin'); M=turn(R).to_3x3(); m.add('arm_l',Sketch().torus(c+M@Vector((0,.03,0)),.4,.035,R),brass())
    for i in range(12): a=tau*i/12; q=c+M@Vector((.3*cos(a),.066,.3*sin(a))); m.add('arm_l',Sketch().box(q,(.03 if i%3 else .045,.075,.02),(-.05,.3,a-pi/2)),'3a3050',ao=0)
    m.add('arm_l',Sketch().ball(c+M@Vector((0,.09,0)),(.12,.12,.1)),A,kind='gloss',glow=.35); return m

def glass():
    # The hourglass turns everybody else over. It would rather you left.
    m=Model('glass'); b=m.pivot; b('body','root',(0,.7,0)); b('head','body',(0,1.62,0)); b('sand','body',(0,.98,.0)); b('hem','body',(0,.7,0))
    two(lambda s,k:(b('arm_'+k,'body',(.24*s,1.44,0)),b('foot_'+k,'root',(.12*s,.3,0))))
    A='5fe0b0'; body=ink('2f7a68',.1,1.3)
    # Ribs of brass round a waist of falling light.
    s=Sketch().lathe([(.2,.78),(.27,.86),(.24,.98),(.07,1.1),(.07,1.13),(.21,1.25),(.24,1.38),(.16,1.48)],seg=40); m.add('body',s,lambda p,n: mix('2f7a68','c8fff0',clamp(.2+.8*abs(n.x))),kind='gloss',glow=lambda p,n:.25+.35*abs(n.x))
    m.add('sand',Sketch().lathe([(0,.8),(.21,.86),(.19,.95),(.06,1.05),(0,1.08)],seg=28),A,glow=.85)
    for k in range(5): a=tau*k/5+pi/2+tau/10; m.add('body',Sketch().tube([((.29+.03*sin(pi*i/8))*cos(a),.78+.74*i/8,-(.29+.03*sin(pi*i/8))*sin(a),.02) for i in range(9)],8),brass())
    for y in(.78,1.5): m.add('body',Sketch().torus((0,y,0),.29,.035),brass())
    cloak(m,'hem',[(.29,.8,0),(.36,.66,0),(.46,.44,0),(.56,.24,0),(.66,.08,0)],body,10,.13,seed=6,fold=.07,ember='8dffd0',lining='35c79c')
    cloak(m,'body',[(.1,1.66,0),(.22,1.6,0),(.34,1.48,0),(.4,1.34,0),(.42,1.2,0)],body,8,.12,squash=.9,seed=2,fold=.05)
    # A nurse's veil, pinned high.
    s=Sketch().ball((0,1.86,-.05),(.5,.54,.5)).limb([(0,2.04,-.1,.2),(0,2.2,-.22,.12),(0,2.24,-.42,.05),(0,2.16,-.54,.012)]); m.add('head',s,lambda p,n: mix('cdbfae','fff8ec',clamp(.5+.5*n.y)),fuse=.026,smooth=6,tris=1500,kind='cloth')
    s=Sketch(); g=[]
    for i in range(17):
        a=lerp_(.12*pi,.88*pi,i/16); g.append([s.bm.verts.new(TO@Vector(((.25+.13*v)*cos(a),2.0-.78*v-.05*(i%2)*v**4,-.06-(.25+.16*v)*sin(a)))) for v in [j/8 for j in range(9)]])
    for a_,b_ in zip(g,g[1:]):
        for j in range(8): s.bm.faces.new((a_[j],b_[j],b_[j+1],a_[j+1]))
    m.add('head',s,lambda p,n: mix('8fc8b4','fff8ec',clamp((p.y-1.2)*1.6)),kind='cloth',ao=.4)
    Mask((0,1.83,.09),.2,.25,.14,lambda a:1-.12*clamp(-sin(a))*abs(cos(a))).build(m,'head',[(.083,-.02,.042,.08,.3)],'8dffd0',ticks=12,crack=((.2,.9),(.3,.55),(.12,.3)),pin=False)
    m.add('head',Sketch().box((0,2.075,.215),(.035,.12,.02),(-.4,0,0)).box((0,2.075,.215),(.12,.035,.02),(-.4,0,0)),A,glow=.85,ao=0)
    def side(s_,k):
        s=Sketch().limb([(.26*s_,1.44,0,.07),(.46*s_,1.2,.06,.05),(.5*s_,1.0,.24,.05)],12); m.add('arm_'+k,s,body,fuse=.02,smooth=4,tris=700,kind='cloth'); claw(m,'arm_'+k,(.5*s_,.98,.27),s_,.8)
        cloak(m,'arm_'+k,[(.07,1.22,0),(.1,1.12,.06),(.14,.98,.14)],body,5,.09,28,(.47*s_,.08))
        m.add('foot_'+k,horn(curve((.12*s_,.2,-.05),(.12*s_,.12,.1),(.12*s_,.04,.26),.07,.01,7)),body,kind='cloth')
    two(side)
    s=Sketch().lathe([(.02,-.2),(.09,-.18),(.11,-.07),(.07,.03),(.02,.05)],(.5,.76,.32),seg=20); m.add('arm_l',s,A,glow=.95)
    for y,r in((-.2,.09),(.05,.055)): m.add('arm_l',Sketch().torus((.5,.76+y,.32),r,.018),brass())
    for i in range(4): a=tau*i/4; m.add('arm_l',Sketch().tube([(.5+.09*cos(a),.56,.32+.09*sin(a),.01),(.5+.125*cos(a),.69,.32+.125*sin(a),.01),(.5+.05*cos(a),.82,.32+.05*sin(a),.01)],6),brass())
    m.add('arm_l',Sketch().tube([(.5,.82,.32,.012),(.5,.96,.29,.012)],6),brass()); return m

def fuse():
    # A birthday nobody came to, now with a short temper.
    m=Model('fuse'); b=m.pivot; b('body','root',(0,.52,0)); b('flame','body',(.06,1.32,0)); two(lambda s,k: b('foot_'+k,'root',(.2*s,.22,.03)))
    wax=lambda p,n: mix(mix('3a1c34','6b2f4a',clamp(.5+.5*n.y)),'ff8a3c',.75*clamp((p.y-.86)*3.2))
    s=Sketch().ball((0,.58,0),(.98,.92,.96)).limb([(0,.9,0,.28),(0,1.08,0,.2)])
    for a,l in((.5,.3),(1.9,.44),(2.9,.24),(4.0,.4),(5.4,.34)): s.limb([(.2*cos(a),1.08,.2*sin(a),.075),(.34*cos(a),1.0-l*.3,.34*sin(a),.07),(.44*cos(a),.96-l,.44*sin(a),.085)],10)
    m.add('body',s,wax,fuse=.03,smooth=5,tris=2600,kind='skin',glow=lambda p,n:.5*clamp((p.y-.9)*3))
    m.add('body',Sketch().tube([(0,1.1,0,.03),(.01,1.22,0,.026),(.06,1.32,0,.022)],8),'e8d4b0',kind='cloth')
    m.add('flame',Sketch().lathe([(0,-.12),(.09,-.06),(.115,.03),(.055,.19),(0,.32)],(.06,1.42,0),(0,0,0),22),lambda p,n: mix('ff6a2a','ffe88a',clamp((p.y-1.3)*3)),glow=.95)
    Mask((0,.64,.32),.33,.3,.19).build(m,'body',[(.12,.0,.055,.095,-.34)],'ffb04a',ticks=12,crack=((.0,.95),(-.12,.6),(.1,.4),(-.02,.12)),pin=False)
    m.add('body',Sketch().torus((0,.27,0),.40,.035,(0,0,.06)),brass())
    two(lambda s_,k:(m.add('foot_'+k,Sketch().limb([(.2*s_,.24,.03,.08),(.22*s_,.1,.05,.07)],10).ball((.22*s_,.07,.11),(.22,.14,.34)),wax,fuse=.022,smooth=3,tris=400,kind='skin'))); return m

def brolly():
    # It was told to keep everybody dry. It has never been told to stop.
    m=Model('brolly'); b=m.pivot; b('body','root',(0,.6,0)); b('head','body',(0,1.3,.03)); b('hem','body',(0,.74,0))
    two(lambda s,k:(b('arm_'+k,'body',(.25*s,1.2,.03)),b('foot_'+k,'root',(.13*s,.34,0)))); b('canopy','arm_r',(-.12,2.34,.1))
    A='e9b63a'; body=ink('8a6320',.1,1.4)
    s=Sketch().lathe([(0,.66),(.25,.68),(.31,.86),(.3,1.06),(.24,1.24),(.12,1.36),(0,1.38)],seg=36,squash=.88); m.add('body',s,body,kind='cloth')
    cloak(m,'hem',[(.25,.92,0),(.31,.76,0),(.38,.56,0),(.45,.36,-.02),(.52,.16,-.03)],body,8,.15,squash=.9,seed=7,fold=.06,ember='ffe07a',lining='e8953a')
    # A raincoat with a proper collar, buttoned to the top.
    s=Sketch().lathe([(.32,.8),(.36,.96),(.35,1.12),(.27,1.28),(.17,1.36),(.27,1.45),(.3,1.44),(.19,1.33)],seg=40,squash=.9); m.add('body',s,lambda p,n: mix('b87d1c','f6cd58',clamp((p.y-.8)*1.7)),kind='gloss')
    for y in(.88,1.02,1.16): m.add('body',Sketch().ball((0,y,.325-.05*(y>1.1)),(.055,.055,.03),seg=14),bone,ao=0)
    m.add('head',Sketch().ball((0,1.58,-.02),(.5,.54,.48)),body,kind='cloth')
    Mask((0,1.56,.1),.25,.27,.16).build(m,'head',[(.1,-.0,.05,.075,-.18)],'ffe07a',ticks=12,crack=((-.3,.85),(-.15,.5),(-.35,.25)),pin=False)
    # A sou'wester, for the drips that get through.
    s=Sketch().lathe([(0,1.95),(.14,1.93),(.24,1.83),(.27,1.71),(.4,1.62),(.43,1.6),(.4,1.585),(.25,1.67)],(0,0,-.05),(-.16,0,0),40); m.add('head',s,lambda p,n: mix('9a6a18',A,clamp(.45+.6*n.y)),kind='gloss')
    def side(s_,k):
        P=[(.26*s_,1.2,.03,.085),(.4*s_,1.06,.12,.07),(.18*s_ if s_<0 else .42*s_,1.16 if s_<0 else .84,.32 if s_<0 else .16,.06)]
        s=Sketch().limb(P,12); m.add('arm_'+k,s,lambda p,n: mix('7a5414',A,clamp(.4+.6*n.y)),fuse=.02,smooth=4,tris=700,kind='gloss'); q=P[-1]; m.add('arm_'+k,Sketch().ball(q[:3],(.16,.15,.16)),body,kind='cloth')
        s=Sketch().limb([(.13*s_,.36,0,.06),(.14*s_,.14,0,.06)],10).ball((.15*s_,.08,.07),(.18,.15,.32)); m.add('foot_'+k,s,lambda p,n: mix('7a2a2a','d2503a',clamp(.4+.6*n.y)),fuse=.02,smooth=4,tris=500,kind='gloss')
    two(side)
    # The umbrella: eight ribs, striped, with weights in the hem.
    x,z=-.18,.32; m.add('arm_r',Sketch().tube([(x,.92,z,.026),(x+.01,1.5,z-.05,.024),(-.12,2.36,.1,.022)],10),'5a3626',kind='gloss')
    m.add('arm_r',Sketch().tube(curve((x,.94,z),(x-.01,.76,z+.02),(x+.13,.8,z),.034,.03,8),10),brass())
    N=8; R=1.08; s=Sketch(); g=[]; c=Vector((-.12,2.34,.1))
    for r in range(11):
        t=r/10; row=[]
        for i in range(N*8):
            a=tau*i/(N*8); f=abs(((i/8)%1)*2-1); rad=R*sin(t*1.42)*(1-.075*(1-f**2)*t**2); y=.56*cos(t*1.5)-.05+.075*(1-f**2)*t**3
            row.append(s.bm.verts.new(TO@(c+Vector((rad*cos(a),y,rad*sin(a))))))
        g.append(row)
    for a_,b_ in zip(g,g[1:]):
        for i in range(N*8): j=(i+1)%(N*8); s.bm.faces.new((a_[i],b_[i],b_[j],a_[j]))
    bmesh.ops.remove_doubles(s.bm,verts=s.bm.verts,dist=1e-4)
    stripe=lambda p,n: mix(A if int((math.atan2(p.z-c.z,p.x-c.x)/tau%1)*N)%2 else 'fff3dc','6b3a4a',.55*clamp((c.y+.12-p.y)*1.6)+(.35 if n.y<0 else 0))
    m.add('canopy',s,stripe,kind='cloth',ao=.35)
    for i in range(N):
        a=tau*i/N; m.add('canopy',Sketch().tube([(c.x+R*sin(t*1.42)*cos(a),c.y+.56*cos(t*1.5)-.075,c.z+R*sin(t*1.42)*sin(a),.012) for t in [j/8 for j in range(1,9)]],6),brass())
        q=(c.x+R*.99*cos(a),c.y-.06,c.z+R*.99*sin(a)); m.add('canopy',Sketch().ball(q,(.075,.1,.075),seg=12),brass())
    m.add('canopy',Sketch().lathe([(0,.24),(.025,.2),(.03,.08),(.07,.05),(.07,.0)],(c.x,c.y+.48,c.z),seg=18),brass()); return m

def spiller():
    # A full bottle, and no lid. Mind the floor.
    m=Model('spiller'); b=m.pivot; b('body','root',(0,.44,0)); b('head','body',(0,.98,0)); two(lambda s,k:(b('arm_'+k,'body',(.46*s,.86,.06)),b('foot_'+k,'root',(.24*s,.26,.02))))
    A='3f74ff'; body=ink('2b3f9a',.1,1.2)
    glassy=lambda p,n: mix(mix('0f1440','2a45b8',clamp((p.y-.2)*1.4)),'bcd8ff',clamp(1.5*abs(n.x)-.9)+.35*clamp(n.y))
    s=Sketch().lathe([(0,.2),(.4,.2),(.5,.26),(.54,.4),(.54,.78),(.48,.92),(.3,1.02),(.24,1.08),(.24,1.18),(.3,1.2),(.31,1.27),(.22,1.27),(.2,1.16)],seg=48,wave=lambda a,y:1+.045*cos(a*4)*(y<.95)); m.add('body',s,glassy,kind='gloss',glow=lambda p,n:.22*clamp((p.y-.3)*2))
    m.add('head',Sketch().ball((0,1.2,0),(.42,.12,.42)),A,kind='gloss',glow=.5)
    # The paper label is where the face is.
    Mask((0,.62,.47),.31,.28,.15,lambda a:1+.04*cos(4*a)).build(m,'body',[(.13,.0,.05,.09,.22)],'8fc0ff',ticks=12,crack=((.2,.85),(.1,.5),(.32,.2)),pin=True)
    m.add('body',Sketch().torus((0,1.05,0),.255,.035),brass()); m.add('body',Sketch().torus((0,.27,0),.5,.03),brass())
    # The label says whose it is. The rest has run.
    s=Sketch(); g=[]
    for i in range(15): a=lerp_(-.62,.62,i/14)-pi/2; g.append([s.bm.verts.new(TO@Vector((.555*(1+.045*cos(a*4))*cos(a),.42+.4*v+.012*sin(i*2.3)*(v in(0,1)),.555*(1+.045*cos(a*4))*sin(a)))) for v in [j/6 for j in range(7)]])
    for a_,b_ in zip(g,g[1:]):
        for j in range(6): s.bm.faces.new((a_[j],b_[j],b_[j+1],a_[j+1]))
    m.add('body',s,lambda p,n: mix('fff2d8','5a78e0',.8*clamp((.52-p.y)*7+.4*sin(p.x*30))) if p.y<.56 else ('fff2d8' if not(.62<p.y<.645 or .7<p.y<.725) or abs(p.x)>.22 else '3a3f8a'),kind='paper',ao=.3)
    # Ink climbing out over the rim.
    s=Sketch()
    for a,l in((.4,.34),(1.5,.5),(2.7,.28),(3.9,.42),(5.1,.3)): s.limb([(.18*cos(a),1.24,.18*sin(a),.07),(.32*cos(a),1.22,.32*sin(a),.06),(.37*cos(a),1.18-l*.5,.37*sin(a),.045),(.5*cos(a),1.02-l,.5*sin(a),.06)],10)
    m.add('body',s,ink('2b3f9a',.4,1.3,'0c1030'),fuse=.022,smooth=4,tris=1400,kind='gloss')
    s=Sketch().limb([(0,1.2,0,.17),(.02,1.42,-.02,.11),(-.06,1.6,.02,.07),(.05,1.74,.06,.02)]); m.add('head',s,ink('3f74ff',1.1,1.8,'0c1030'),fuse=.022,smooth=5,tris=700,kind='gloss')
    def side(s_,k):
        s=Sketch().limb([(.46*s_,.86,.06,.09),(.68*s_,.7,.16,.065),(.66*s_,.52,.32,.07)],12); m.add('arm_'+k,s,body,fuse=.02,smooth=4,tris=700,kind='cloth'); claw(m,'arm_'+k,(.66*s_,.5,.35),s_,1.0)
        s=Sketch().limb([(.24*s_,.28,.02,.09),(.25*s_,.12,.03,.075)],10).ball((.26*s_,.07,.1),(.2,.14,.34)); m.add('foot_'+k,s,body,fuse=.02,smooth=4,tris=500,kind='cloth')
    two(side)
    # A ladle, naturally.
    m.add('arm_r',Sketch().tube([(-.66,.36,.22,.022),(-.66,.54,.4,.022),(-.64,1.05,.78,.02)],8),brass()); m.add('arm_r',Sketch().lathe([(.02,-.13),(.12,-.1),(.17,0),(.18,.03),(.15,.03),(.1,-.06),(0,-.09)],(-.64,1.12,.86),(.3,0,0),26),brass()); m.add('arm_r',Sketch().ball((-.64,1.12,.86),(.28,.07,.28)),A,glow=.6); return m

# --- One for every hour: they live in one place and nowhere else -----------
def boxy(k=4.0):
    # Turns a lathe into a rounded box.
    return lambda a,y: (abs(cos(a))**k+abs(sin(a))**k)**(-1/k)
chrome=lambda lo='5f5878',hi='f4f0ff': gilt(lo,hi)

def popper():
    # Six o'clock. Breakfast was ready weeks ago, and it is still being served.
    m=Model('popper'); b=m.pivot; b('body','root',(0,.4,0)); b('head','body',(0,1.2,0)); b('tail','body',(0,.5,-.4))
    for k,z in(('a',.13),('b',-.13)): b('slice_'+k,'head',(0,1.0,z))
    two(lambda s,k:(b('arm_'+k,'body',(.62*s,.82,.04)),b('foot_'+k,'root',(.3*s,.28,.02))))
    A='f08a5c'; body=ink('a8503a',.05,1.0)
    s=Sketch().lathe([(0,.24),(.5,.24),(.6,.3),(.64,.46),(.64,.9),(.6,1.08),(.5,1.17),(0,1.19)],seg=64,squash=.62,wave=boxy(3.4)); m.add('body',s,lambda p,n: mix(mix('b04a3a','ff9f78',clamp(.45+.55*n.y+.2*n.z)),'fff0dc',.8 if abs(p.y-.42)<.035 else 0),kind='gloss')
    s=Sketch().lathe([(.5,1.13),(.56,1.15),(.56,1.2),(.5,1.23),(.0,1.23)],seg=64,squash=.58,wave=boxy(3.4)); m.add('head',s,chrome(),kind='metal')
    for z in(.13,-.13): m.add('head',Sketch().box((0,1.232,z),(.74,.02,.15)),VOID,ao=0); m.add('head',Sketch().box((0,1.2,z),(.7,.03,.1)),'ff7a3a',glow=.9,ao=0)
    s=Sketch().lathe([(.61,.2),(.67,.23),(.67,.3),(.61,.32)],seg=64,squash=.62,wave=boxy(3.4)); m.add('body',s,chrome(),kind='metal')
    Mask((0,.74,.33),.36,.29,.13,boxy(3.0) and (lambda a:1+.03*cos(4*a))).build(m,'body',[(.15,.0,.055,.095,-.3)],'ffb27a',ticks=12,crack=((-.3,.9),(-.12,.5),(-.34,.22)),pin=True)
    # Toast, a little past brown.
    crust=[(-.26,-.24),(.26,-.24),(.27,.06),(.33,.14),(.3,.27),(.17,.33),(0,.31),(-.17,.33),(-.3,.27),(-.33,.14),(-.27,.06)]
    for k,z in(('a',.13),('b',-.13)):
        m.add('slice_'+k,Sketch().plate(crust,.1,(0,1.3,z)),lambda p,n: 'fbd793' if abs(n.z)>.8 and abs(p.x)<.24 and p.y<1.56 else '9a5226',bevel=.022,kind='matte')
        for sg in(-1,1): m.add('slice_'+k,Sketch().ball((.1*sg,1.4,z+.055),(.06,.09,.02),seg=12),'5a2a1a',ao=0)
    # The lever, and a plug that is not in anything.
    m.add('body',Sketch().box((.66,.86,0),(.05,.4,.07)),VOID,ao=0); m.add('body',Sketch().ball((.75,.98,0),(.2,.12,.2)),A,kind='gloss')
    m.add('tail',Sketch().tube([(.0,.46,-.36,.035),(.1,.34,-.6,.035),(-.12,.3,-.8,.035),(.02,.5,-.98,.035),(.0,.72,-1.02,.035)],10),'3a2a44',kind='cloth'); m.add('tail',Sketch().cone((0,.8,-1.02),.16,.07,.1),bone); 
    for sg in(-1,1): m.add('tail',Sketch().box((.045*sg,.93,-1.02),(.025,.13,.04)),brass())
    def side(s_,k):
        s=Sketch().limb([(.62*s_,.82,.04,.09),(.84*s_,.66,.14,.07),(.82*s_,.54,.34,.08)],12); m.add('arm_'+k,s,body,fuse=.022,smooth=4,tris=700,kind='cloth')
        s=Sketch().ball((.82*s_,.52,.42),(.24,.26,.32)).ball((.7*s_,.58,.42),(.12,.12,.2)); m.add('arm_'+k,s,lambda p,n: mix('fff2e0','e8584a',.9 if int((p.x+p.y+p.z)*11)%2 else .1),fuse=.02,smooth=3,tris=600,kind='cloth')
        s=Sketch().limb([(.3*s_,.32,.0,.1),(.31*s_,.12,.02,.08)],12).ball((.32*s_,.08,.1),(.24,.16,.36)); m.add('foot_'+k,s,body,fuse=.022,smooth=4,tris=600,kind='cloth')
    two(side); return m

def stoker():
    # Noon. It was put on for tea. Nobody has come to take it off.
    m=Model('stoker'); b=m.pivot; b('body','root',(0,.42,0)); b('head','body',(0,1.32,0))
    two(lambda s,k:(b('arm_'+k,'body',(.56*s,.98,.04)),b('foot_'+k,'root',(.28*s,.3,.02))))
    A='e0663a'; body=ink('8a3a24',.05,1.1); copper=lambda p,n: mix(mix('6a2a22','e98a58',clamp(.42+.55*n.y+.25*n.z)),'3f9a8c',.55*clamp(sin(p.x*9+p.y*5)*sin(p.y*11-p.z*7)*2-1.1))
    s=Sketch().lathe([(0,.2),(.42,.2),(.56,.34),(.64,.6),(.62,.88),(.5,1.14),(.36,1.28),(.3,1.32),(0,1.32)],seg=52,squash=.94); m.add('body',s,copper,kind='metal')
    for y,R in((.36,.585),(1.14,.51)):
        m.add('body',Sketch().torus((0,y,0),R,.04,squash=(1,.94)),brass())
        for i in range(12): a=tau*i/12; m.add('body',Sketch().ball((cos(a)*(R+.03),y,sin(a)*(R+.03)*.94),.065,seg=10),brass(),ao=0)
    Mask((0,.84,.5),.31,.27,.13).build(m,'body',[(.12,.02,.05,.08,-.36)],'ff9a4a',ticks=12,crack=((.3,.9),(.12,.5),(.36,.2)),pin=True)
    # A grate, where the noon used to be.
    m.add('body',Sketch().ball((0,.42,.5),(.52,.22,.16)),'ff7a2a',glow=.95,ao=0)
    for i in range(5): m.add('body',Sketch().tube([((i-2)*.1,.32,.58,.018),((i-2)*.1,.52,.6,.018)],6),'2a1a24',kind='metal')
    # The lid rattles; the whistle does the shouting.
    m.add('head',Sketch().lathe([(0,1.3),(.34,1.3),(.37,1.35),(.3,1.43),(.14,1.5),(0,1.52)],seg=44),copper,kind='metal'); m.add('head',Sketch().torus((0,1.34,0),.355,.03),brass())
    for x,h in((-.1,.3),(.0,.42),(.1,.34)):
        m.add('head',Sketch().lathe([(0,0),(.05,0),(.05,h*.55),(.03,h*.6),(.055,h*.66),(.055,h),(0,h+.03)],(x,1.48,0),(0,0,-x*1.6),20),brass()); m.add('head',Sketch().box((x*1.06,1.48+h*.6,.045),(.05,.03,.03)),VOID,ao=0)
    # Spout: this is the end to stay away from.
    s=Sketch().tube(curve((0,1.1,.36),(0,1.2,.74),(0,1.5,.88),.16,.1,14),18); m.add('body',s,copper,kind='metal'); m.add('body',Sketch().torus((0,1.5,.88),.1,.03,(.35,0,0)),brass()); m.add('body',Sketch().ball((0,1.505,.882),(.15,.03,.15),(.35,0,0)),'fff0dc',glow=.5,ao=0)
    m.add('body',Sketch().tube([(-.42*cos(a),1.06+.62*sin(a),-.3,.035) for a in [pi*i/14 for i in range(15)]],10),'4a2a34',kind='gloss')
    def side(s_,k):
        s=Sketch().limb([(.56*s_,.98,.04,.1),(.82*s_,.78,.1,.075),(.8*s_,.6,.3,.085)],12); m.add('arm_'+k,s,body,fuse=.022,smooth=4,tris=700,kind='cloth'); claw(m,'arm_'+k,(.8*s_,.58,.34),s_,1.15,paint='c9a06a')
        s=Sketch().limb([(.28*s_,.34,.0,.12),(.29*s_,.14,.02,.1)],12).ball((.3*s_,.09,.1),(.28,.18,.42)); m.add('foot_'+k,s,'3a2434',fuse=.022,smooth=4,tris=600,kind='metal')
    two(side)
    m.add('arm_r',Sketch().tube([(-.8,.3,.02,.026),(-.8,.6,.36,.026),(-.8,.98,.78,.024)],8),'5a3626',kind='gloss'); m.add('arm_r',Sketch().plate([(-.15,0),(-.17,.26),(-.08,.36),(.08,.36),(.17,.26),(.15,0)],.05,(-.8,.98,.8),(.85,0,0),bow=1.4),chrome('3a3448','b8b0c8'),bevel=.012,kind='metal'); return m

def worm():
    # Half past three. It has read everything, and it did not care for the middles.
    m=Model('worm'); b=m.pivot; b('body','root',(0,.3,0)); b('head','body',(0,1.36,.08)); b('crest','head',(0,1.78,-.12))
    two(lambda s,k: b('arm_'+k,'body',(.38*s,.86,.12)))
    A='e29a4a'; ring=lambda p,n: mix(mix('8a3458','ff9468',clamp(.45+.5*n.y+.3*n.z)),'ffd9a0',.75*clamp((n.z-.35)*1.6)*(1 if (p.y*5.2)%1>.22 else .3))
    s=Sketch()
    for i,(y,z,r) in enumerate(((-.14,-.06,.52),(.1,-.04,.54),(.36,-.02,.51),(.6,.0,.47),(.83,.02,.43),(1.04,.04,.38))): s.ball((0,y,z),(2*r,r*1.05,2*r))
    m.add('body',s,ring,fuse=.03,smooth=2,tris=2600,kind='skin')
    m.add('head',Sketch().ball((0,1.5,.08),(.86,.8,.8)).ball((0,1.3,.1),(.62,.4,.6)),ring,fuse=.03,smooth=5,tris=1600,kind='skin')
    Mask((0,1.5,.34),.3,.28,.16).build(m,'head',[(.125,.0,.055,.09,.1)],'ffd07a',ticks=12,crack=((.2,.92),(.08,.5),(.3,.3)),pin=False)
    # Reading glasses. Somebody else's.
    for sg in(-1,1): m.add('head',Sketch().torus((.135*sg,1.51,.53),.115,.018,(pi/2-.05,.12*sg,0),28,8),brass()); m.add('head',Sketch().tube([(.24*sg,1.53,.5,.013),(.4*sg,1.56,.3,.013),(.43*sg,1.54,.08,.013)],6),brass())
    m.add('head',Sketch().tube([(-.03,1.53,.555,.014),(0,1.55,.57,.014),(.03,1.53,.555,.014)],6),brass())
    # A book it got stuck in: the pages make a ruff.
    for i in range(15):
        a=tau*i/15; d=Vector((cos(a),0,sin(a))); q=Vector((-sin(a),0,cos(a))); w=.17; r0,r1=.3,.66; y=1.12
        fold(m,'body',[(Vector((0,y,.04))+d*r0-q*w*.5,Vector((0,y+.13,.04))+d*r1-q*w,Vector((0,y+.03,.04))+d*r1*.97+q*w*.7),(Vector((0,y,.04))+d*r0-q*w*.5,Vector((0,y+.03,.04))+d*r1*.97+q*w*.7,Vector((0,y,.04))+d*r0+q*w*.5)],lined(step=24),.022)
    m.add('body',Sketch().torus((0,1.07,.04),.38,.05),'8a3a4a',kind='cloth')
    # What it means to get to next, strapped on behind.
    book(m,'body',(.03,.52,-.56),(.5,.13,.34),(pi/2-.12,0,.08),'3f7ab8'); book(m,'body',(-.02,.54,-.7),(.42,.11,.3),(pi/2-.12,0,-.12),'e0a53a'); book(m,'body',(.03,.55,-.81),(.34,.1,.26),(pi/2-.12,0,.2),'5aa06a')
    for x in(-.14,.14): m.add('body',Sketch().tube([(x,.84,-.42,.022),(x,.82,-.72,.022),(x,.74,-.9,.022),(x,.4,-.9,.022),(x,.26,-.6,.022)],8),'7c3a2c',kind='cloth')
    s=Sketch().plate([(-.05,0),(.05,0),(.05,-.4),(0,-.32),(-.05,-.4)],.02,(.02,.38,-.92),(.25,0,.1)); m.add('body',s,'e0445c',kind='cloth')
    # A nightcap.
    s=Sketch().limb([(0,1.8,-.0,.3),(0,1.98,-.1,.2),(.12,2.1,-.26,.11),(.34,2.06,-.38,.05)]); m.add('crest',s,lambda p,n: mix('6a4a9a','f0e0c8',1 if int(p.y*13+p.x*3)%2 else 0),fuse=.028,smooth=5,tris=900,kind='cloth'); m.add('crest',Sketch().torus((0,1.79,.0),.33,.055,(-.1,0,0)),bone,kind='cloth'); m.add('crest',Sketch().ball((.4,2.0,-.42),.16),bone,kind='cloth')
    def side(s_,k): s=Sketch().limb([(.38*s_,.86,.12,.09),(.58*s_,.78,.26,.06),(.52*s_,.7,.46,.07)],12); m.add('arm_'+k,s,ring,fuse=.02,smooth=4,tris=500,kind='skin'); claw(m,'arm_'+k,(.52*s_,.68,.5),s_,.8)
    two(side); return m

def cock():
    # Five o'clock. It was asked which way the wind was blowing, and took it personally.
    m=Model('cock'); b=m.pivot; b('body','root',(0,.9,0)); b('head','body',(0,1.5,.36)); b('tail','body',(0,1.2,-.46)); b('crest','head',(0,1.92,.36)); b('foot_cross','root',(0,.46,0)); b('foot_stand','root',(0,0,0))
    two(lambda s,k: b('arm_'+k,'body',(.3*s,1.3,.06)))
    A='ffb347'; verd=lambda p,n: mix(mix('2f4a5c','7fd0b8',clamp(.4+.5*n.y+.3*n.z)),'d98a4a',.7*clamp(sin(p.x*8+p.z*6)*sin(p.y*9+p.z*3)*2.2-.9))
    m.add('foot_stand',Sketch().lathe([(0,0),(.34,0),(.36,.05),(.2,.1),(.07,.16),(.05,.5),(.05,.92),(0,.95)],seg=36),'3a4668',kind='metal')
    m.add('foot_cross',Sketch().ball((0,.46,0),.2),brass())
    for i in range(4):
        a=tau*i/4; d=Vector((sin(a),0,cos(a))); q=Vector((0,.46,0)); m.add('foot_cross',Sketch().tube([(*(q+d*.05),.022),(*(q+d*.5),.022)],8),brass())
        m.add('foot_cross',Sketch().plate([[(-.07,-.09),(-.07,.09),(-.035,.09),(.035,-.02),(.035,.09),(.07,.09),(.07,-.09),(.035,-.09),(-.035,.02),(-.035,-.09)],[(-.06,-.09),(-.06,.09),(.06,.09),(.06,.05),(-.02,.05),(-.02,.02),(.04,.02),(.04,-.02),(-.02,-.02),(-.02,-.05),(.06,-.05),(.06,-.09)],[(-.06,-.09),(.06,-.09),(.06,.02),(-.02,.03),(-.02,.05),(.06,.05),(.06,.09),(-.06,.09),(-.06,-.01),(.02,-.03),(.02,-.05),(-.06,-.05)],[(-.09,.09),(-.05,.09),(-.035,-.02),(0,.06),(.035,-.02),(.05,.09),(.09,.09),(.055,-.09),(.025,-.09),(0,-.02),(-.025,-.09),(-.055,-.09)]][i],.03,q+d*.6,(0,a,0)),A,kind='metal')
    s=Sketch().ball((0,1.2,-.02),(.74,.76,1.0)).ball((0,1.32,.26),(.56,.7,.5)).limb([(0,1.36,.3,.24),(0,1.62,.4,.2)]); m.add('body',s,verd,fuse=.035,smooth=6,tris=2400,kind='metal')
    m.add('head',Sketch().ball((0,1.7,.42),(.5,.52,.5)),verd,kind='metal')
    Mask((0,1.7,.52),.22,.24,.14).build(m,'head',[(.095,.03,.042,.07,-.4)],'ffd27a',ticks=12,crack=((-.2,.9),(.02,.5),(-.25,.3)),pin=False)
    m.add('head',horn(curve((0,1.67,.66),(0,1.7,.9),(0,1.55,1.04),.085,.006,10)),lambda p,n: mix('ffd98a','e8762c',clamp((p.z-.7)*3)),kind='gloss')
    for sg in(-1,1): m.add('head',Sketch().ball((.05*sg,1.46,.64),(.09,.2,.1)),'e8483c',kind='gloss')
    # Comb and tail cut from sheet copper.
    m.add('crest',Sketch().plate([(-.24,0),(-.3,.2),(-.17,.14),(-.12,.34),(0,.18),(.08,.38),(.15,.16),(.28,.22),(.22,-.04)],.07,(0,1.9,.4),(0,pi/2,0)),lambda p,n: mix('a02438','ff6a50',clamp((p.y-1.85)*3)),bevel=.02,kind='gloss')
    for i in range(7):
        a=(i-3)*.2; L=.95+.12*cos((i-3)*1.1); P=curve((.03*(i-3),1.2,-.42),(.1*(i-3),1.75+.1*cos(a*3),-.62),(.24*(i-3),1.6+L*.42*cos(a),-.72-L*.52),.1,.03,12)
        s=Sketch()
        prev=None
        for j,(x,y,z,r) in enumerate(P):
            w=.05+.13*sin(pi*min(1,j/12*.92+.06)); ring=[s.bm.verts.new(TO@Vector((x+w*cos(t)*cos(a),y+.02*sin(t),z+w*cos(t)*sin(a)*.4+.025*sin(t)))) for t in [tau*q/8 for q in range(8)]]
            if prev:
                for q in range(8): s.bm.faces.new((prev[q],prev[(q+1)%8],ring[(q+1)%8],ring[q]))
            prev=ring
        s.bm.faces.new(prev); m.add('tail',s,(lambda c: lambda p,n: mix(c,'fff0c8',.6*clamp((p.y-1.75)*1.8)))(['2f6a8c','4a9a9a','e8a040','d2503a','e8a040','4a9a9a','2f6a8c'][i]),kind='metal')
    def side(s_,k):
        for j in range(4):
            q=[(0,.09),(.2,.13),(.62-.07*j,.05),(.72-.08*j,-.03),(.55-.07*j,-.09),(0,-.06)]
            m.add('arm_'+k,Sketch().plate([(x*s_,y) for x,y in q][::s_],.04,(.32*s_,1.32-.11*j,.06-.07*j),(.12,.35*s_,(-.28-.2*j)*s_)),(lambda c: lambda p,n: mix(c,'fff0c8',.45*clamp(n.y)))(['4a9a9a','2f6a8c','e8a040','d2503a'][j]),bevel=.012,kind='metal')
    two(side); return m

def snuffer():
    # Midnight. It puts out the lights, and has begun to be thorough.
    m=Model('snuffer'); b=m.pivot; b('body','root',(0,.7,0)); b('head','body',(0,1.6,.03)); b('hem','body',(0,.86,0)); b('crest','head',(0,2.0,-.02))
    two(lambda s,k: b('arm_'+k,'body',(.27*s,1.42,.03))); b('flame','arm_l',(.5,1.36,.46))
    A='c86fd0'; body=ink('5a3a9a',.05,1.5)
    cloak(m,'body',[(.13,1.62,0),(.28,1.52,0),(.35,1.34,0),(.32,1.1,0),(.3,.92,0)],body,7,0,squash=.86,fold=.03)
    cloak(m,'hem',[(.28,1.06,0),(.33,.86,0),(.42,.58,-.02),(.54,.3,-.05),(.68,.05,-.08)],body,11,.2,squash=.92,seed=4,fold=.09,ember='e79bff',lining='9a4ad0')
    cloak(m,'body',[(.12,1.66,0),(.3,1.58,0),(.42,1.44,0),(.46,1.3,0)],lambda p,n: mix('d9b06a','6a4a9a',clamp((p.y-1.32)*6)),9,.07,squash=.88,seed=2,fold=.04)
    m.add('head',Sketch().ball((0,1.82,-.02),(.46,.56,.46)),body,kind='cloth')
    Mask((0,1.78,.1),.21,.29,.15,lambda a:1+.1*clamp(-sin(a))**4-.16*clamp(-sin(a))*abs(cos(a))).build(m,'head',[(.085,.02,.05,.05,0)],'e79bff',ticks=12,crack=((.3,.9),(.1,.55),(.34,.25)),pin=False)
    # The hat is a snuffer. Whatever was under it went out years ago.
    m.add('crest',Sketch().lathe([(.36,1.93),(.42,1.9),(.43,1.95),(.33,2.02),(.25,2.26),(.15,2.62),(.07,2.92),(.035,3.0),(0,3.02)],(0,0,-.02),(-.0,0,0),44),lambda p,n: mix('4a3458','e2c07a',clamp(.35+.6*n.y+.5*n.x)),kind='metal')
    for y,r in((2.03,.335),(2.3,.245)): m.add('crest',Sketch().torus((0,y,-.02),r,.022),brass())
    m.add('crest',Sketch().torus((0,3.1,-.02),.085,.022,(pi/2,0,0)),brass()); m.add('crest',Sketch().tube(curve((0,2.96,-.06),(0,2.7,-.5),(0,2.3,-.52),.015,.012,10),6),brass()); m.add('crest',Sketch().ball((0,2.26,-.52),.09),A,glow=.5)
    def side(s_,k):
        s=Sketch().limb([(.27*s_,1.42,.03,.09),(.46*s_,1.2,.1,.065),(.46*s_,1.06,.36,.055)],12); m.add('arm_'+k,s,body,fuse=.02,smooth=4,tris=700,kind='cloth')
        cloak(m,'arm_'+k,[(.08,1.22,.06),(.13,1.1,.16),(.18,.94,.24)],body,6,.1,32,(.46*s_,.06)); claw(m,'arm_'+k,(.46*s_,1.06,.4),s_,.85)
    two(side)
    # In one hand the candle it cannot bring itself to put out.
    c=(.5,0,.46); m.add('arm_l',Sketch().lathe([(0,1.0),(.17,1.02),(.2,1.07),(.18,1.08),(.06,1.05),(.055,1.1),(0,1.1)],c,seg=30),brass()); m.add('arm_l',Sketch().lathe([(0,1.08),(.055,1.08),(.052,1.32),(.03,1.335),(0,1.33)],c,seg=20),bone,kind='skin')
    m.add('flame',Sketch().lathe([(0,1.32),(.05,1.36),(.065,1.42),(.035,1.52),(0,1.62)],c,seg=18),lambda p,n: mix('ff9a3a','fff2b0',clamp((p.y-1.34)*5)),glow=1.0,ao=0)
    # And in the other, what it does to everybody else's.
    m.add('arm_r',Sketch().tube([(-.46,.5,.06,.02),(-.46,1.06,.42,.022),(-.44,1.72,.86,.02)],8),'4a2c3e',kind='gloss'); m.add('arm_r',Sketch().tube(curve((-.44,1.7,.85),(-.44,1.92,1.0),(-.44,1.78,1.16),.02,.018,8),8),brass())
    m.add('arm_r',Sketch().lathe([(0,.1),(.03,.09),(.06,-.02),(.14,-.24),(.17,-.27),(.13,-.25),(.04,-.03)],(-.44,1.7,1.17),(-.18,0,0),28),lambda p,n: mix('6a4a34','f6d68c',clamp(.4+.6*n.y)),kind='metal'); return m

def doll():
    # Thirteen o'clock. Cut out in a hurry, holding hands with somebody who was not.
    m=Model('doll'); b=m.pivot; b('body','root',(0,.7,0)); b('head','body',(0,1.42,0)); b('hem','body',(0,.96,0)); b('crest','head',(0,2.0,0))
    two(lambda s,k:(b('arm_'+k,'body',(.24*s,1.3,0)),b('foot_'+k,'root',(.15*s,.66,0))))
    A='e2566c'; page=lambda p,n: mix(mix('d6cde6','fffdf8',clamp(.55+.45*n.z+.2*n.y)),'9db4d8',.7 if (p.y*8.5)%1<.1 and abs(n.z)>.6 else 0)
    crayon=lambda p,n: mix(A,'ff9aa8',.5+.5*sin(p.x*60+p.y*42))
    def cut(pv,o,z=0.0,paint=page,d=.07): m.add(pv,Sketch().plate(o,d,(0,0,z)),paint,bevel=.012,kind='paper')
    cut('body',[(-.17,.8),(.17,.8),(.24,1.02),(.27,1.34),(.12,1.44),(-.12,1.44),(-.27,1.34),(-.24,1.02)])
    # A pleated skirt, coloured in, mostly inside the lines.
    s=[]; N=10
    for i in range(N):
        x0,x1=-1+2*i/N,-1+2*(i+1)/N; z0,z1=(.1 if i%2 else -.06),(.1 if (i+1)%2 else -.06)
        for f in(1,-1):
            if f<0: z0,z1=-z0-.06,-z1-.06
            s+= [((.2*x0,1.0,z0*.4),(.52*x0,.46-.03*(i%2),z0*1.7),(.52*x1,.46-.03*((i+1)%2),z1*1.7)),((.2*x0,1.0,z0*.4),(.52*x1,.46-.03*((i+1)%2),z1*1.7),(.2*x1,1.0,z1*.4))]
    fold(m,'hem',s,lambda p,n: crayon(p,n) if (p.y*6)%1<.55 else page(p,n),.026)
    m.add('hem',Sketch().box((0,.99,0),(.46,.08,.16)),A,kind='paper')
    N=26; cut('head',[(.4*cos(tau*i/N),1.74+.36*sin(tau*i/N)) for i in range(N)])
    Mask((0,1.72,.035),.31,.29,.07).build(m,'head',[(.12,.0,.05,.09,.0)],'ff8a9c',ticks=12,crack=((-.1,.95),(.05,.5),(-.2,.3)),pin=False)
    for sg in(-1,1): m.add('head',Sketch().ball((.25*sg,1.6,.05),(.12,.09,.03)),A,ao=0)
    # Hair in two bunches, and the corner that got folded.
    for sg in(-1,1): cut('crest',[(.3*sg,2.0),(.5*sg,2.16),(.66*sg,2.02),(.62*sg,1.8),(.48*sg,1.78),(.36*sg,1.9)][::sg],-.01,crayon,.06)
    cut('crest',[(-.34,1.96),(-.2,2.12),(0,2.17),(.2,2.12),(.34,1.96),(.18,2.0),(.06,1.94),(-.08,2.02),(-.2,1.95)],.05,crayon,.05)
    def side(s_,k):
        cut('arm_'+k,[(.2*s_,1.38),(.5*s_,1.24),(.74*s_,1.3),(.86*s_,1.24),(.86*s_,1.1),(.74*s_,1.05),(.5*s_,1.08),(.22*s_,1.16)][::-s_]); cut('arm_'+k,[(.68*s_,1.31),(.73*s_,1.31),(.73*s_,1.04),(.68*s_,1.05)][::-s_],.01,A,.08)
        # The torn edge where the next one was.
        cut('arm_'+k,[(.86*s_,1.24),(.93*s_,1.21),(.89*s_,1.18),(.95*s_,1.14),(.86*s_,1.1)][::-s_],0,'c9bfe0',.05)
        cut('foot_'+k,[(.05*s_,.74),(.24*s_,.74),(.24*s_,.18),(.36*s_,.1),(.36*s_,.0),(.05*s_,.0)][::-s_]); cut('foot_'+k,[(.04*s_,.17),(.25*s_,.17),(.37*s_,.1),(.37*s_,-.0),(.04*s_,-.0)][::-s_],.0,'5a59a0',.1)
    two(side); return m

def metronome():
    # The last minute. Everybody within earshot is keeping time for it.
    m=Model('metronome'); b=m.pivot; b('body','root',(0,.42,0)); b('head','body',(0,1.72,0)); b('needle','body',(0,.62,.42))
    two(lambda s,k:(b('arm_'+k,'body',(.46*s,.92,.05)),b('foot_'+k,'root',(.28*s,.28,.02))))
    A='ff5c74'; body=ink('8a2a44',.05,1.1); wood=lambda p,n: mix(mix('4a1c26','c8664a',clamp(.4+.45*n.y+.3*n.z)),'2a1020',.5*clamp(sin(p.y*34+sin(p.x*7)*2+p.z*5)*1.4-.5))
    s=Sketch().lathe([(0,.22),(.62,.22),(.64,.3),(.6,.36),(.52,.62),(.36,1.2),(.24,1.62),(.0,1.63)],seg=72,squash=.82,wave=boxy(6.0)); m.add('body',s,wood,kind='gloss')
    s=Sketch().lathe([(.6,.18),(.7,.2),(.71,.3),(.62,.33)],seg=72,squash=.82,wave=boxy(6.0)); m.add('body',s,brass(),kind='metal')
    # The scale: Grave at the top, Hurry Up at the bottom.
    s=Sketch().plate([(-.2,.0),(.2,.0),(.1,.86),(-.1,.86)],.03,(0,.78,.42),(-.23,0,0)); m.add('body',s,bone,kind='skin')
    for i in range(9): t=i/9; m.add('body',Sketch().box((0,.84+.78*t,.424-.183*t),((.3-.16*t)*(1 if i%2 else .6),.016,.012),(-.23,0,0)),'6a2a3a',ao=0)
    Mask((0,.53,.44),.32,.24,.12,lambda a:1+.03*cos(4*a)).build(m,'body',[(.13,.02,.052,.08,-.34)],'ff9aa8',ticks=12,crack=((.4,.85),(.2,.5),(.42,.2)),pin=True)
    m.add('head',Sketch().lathe([(.3,1.6),(.33,1.63),(.3,1.7),(.16,1.78),(.05,1.8),(0,1.8)],seg=60,squash=.82,wave=boxy(5.0)),brass(),kind='metal'); bell(m,'head',(0,2.06,0),.2,inner='ff9a8a')
    # The works, seen from behind: a fretted plate with something red in it.
    m.add('body',Sketch().lathe([(0,0),(.2,0),(.22,.03),(.17,.05),(0,.03)],(0,.8,-.42),(-pi/2+.24,0,0),36),brass()); m.add('body',Sketch().ball((0,.8,-.44),(.3,.3,.06)),A,glow=.7,ao=0)
    for i in range(6): a=pi*i/6; m.add('body',Sketch().box((0,.8,-.475),(.36,.022,.02),(.24,0,a)),brass(),ao=0)
    cog(m,'body',(.17,.5,-.52),.13,.05,(pi/2+.2,0,0),9); cog(m,'body',(-.14,.47,-.53),.17,.05,(pi/2+.2,0,0),11)
    for sx in(-1,1):
        for sz in(-1,1): m.add('body',Sketch().tube([(.55*sx,.36,.45*sz,.03),(.47*sx,.66,.385*sz,.03),(.33*sx,1.22,.27*sz,.028),(.22*sx,1.62,.18*sz,.026)],8),brass())
    # Swings, and means it.
    m.add('needle',Sketch().tube([(0,.6,.5,.02),(0,2.22,.5,.014)],8),chrome(),kind='metal'); m.add('needle',Sketch().plate([(-.16,-.1),(-.11,.12),(.11,.12),(.16,-.1)],.1,(0,1.62,.51)),A,bevel=.02,kind='gloss',glow=.3); m.add('needle',Sketch().ball((0,2.24,.5),.09),brass())
    m.add('body',Sketch().tube([(.52,.62,0,.03),(.72,.62,0,.03)],8),brass()); two(lambda s_,k: m.add('body',Sketch().torus((.8,.62,.09*s_),.08,.026,(0,0,pi/2),20,8),brass()))
    def side(s_,k):
        s=Sketch().limb([(.46*s_,.92,.05,.09),(.74*s_,.86,.14,.07),(.76*s_,1.02,.34,.08)],12); m.add('arm_'+k,s,body,fuse=.022,smooth=4,tris=700,kind='cloth'); claw(m,'arm_'+k,(.76*s_,1.04,.38),s_,1.0,down=(0,.13,.05))
        s=Sketch().limb([(.28*s_,.32,.0,.11),(.29*s_,.13,.02,.09)],12).ball((.3*s_,.08,.1),(.26,.16,.38)); m.add('foot_'+k,s,body,fuse=.022,smooth=4,tris=600,kind='cloth')
    two(side); return m

ALL={f.__name__:f for f in(blot,inkling,quill,beetle,brute,crane,knight,glass,fuse,brolly,spiller,popper,stoker,worm,cock,snuffer,doll,metronome)}
if __name__=='__main__':
    shots=sys.argv[sys.argv.index('--shots')+1] if '--shots' in sys.argv else None
    for name in [a for a in sys.argv[1:] if a in ALL] or list(ALL):
        reset(); m=ALL[name](); m.bake(28,.45,skip=()); m.join()
        print(name,sum(len(p.vertices)-2 for o in bpy.data.objects if o.type=='MESH' for p in o.data.polygons),'triangles')
        export(os.path.join(OUT,'foe_%s.glb'%name),[m.root])
        if shots: lamp('SUN',(-6,9,7),3.4,'fff0d8',.12,(0,0,0)); lamp('AREA',(5,3,5),120,'ffb8d0',4); shoot(os.path.join(shots,'foe_%s.png'%name),(2.3,1.9,5.4),(0,1.05,0),55,(640,600),20)
