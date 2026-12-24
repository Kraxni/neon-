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
    return lambda p,n: mix(mix(deep,'393156',clamp(.35+.65*n.y)),accent,.55*(1-clamp((p.y-lo)/(hi-lo)))**2)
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

def cloak(m,pv,rows,paint,tears=9,depth=.12,seg=72,c=(0,0),squash=1.0,sway=.0,sharp=1.6,kind='cloth',seed=1,fold=.05,**k):
    # rows: (radius,height,z shift) from the neck down; the hem is torn.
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

def blot():
    # What is left of an alarm that nobody got up for.
    m=Model('blot'); b=m.pivot; b('body','root',(0,.5,0)); b('head','body',(0,.86,.05)); b('tail','body',(0,.62,-.42))
    two(lambda s,k:(b('arm_'+k,'body',(.4*s,.76,.08)),b('foot_'+k,'root',(.24*s,.3,0))))
    A='5a55c8'; body=ink(A,.15,1.2)
    s=Sketch().ball((0,.62,-.04),(1.0,.86,.92)).ball((0,.42,-.02),(.86,.52,.82)).ball((0,.95,-.06),(.74,.62,.7)); m.add('body',s,body,fuse=.035,smooth=6,tris=2600,kind='cloth')
    cloak(m,'body',[(.36,.98,-.04),(.5,.8,-.04),(.56,.6,-.04),(.6,.42,-.04),(.66,.24,-.04)],body,9,.16,squash=.94,seed=2)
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
    body=ink('b0479a',.05,.9)
    s=Sketch().ball((0,.52,0),(.78,.72,.74)).limb([(0,.8,-.04,.2),(.0,1.08,-.14,.1),(.06,1.28,-.12,.05),(.16,1.38,-.06,.012)]); m.add('head',s,body,fuse=.03,smooth=6,tris=1700,kind='cloth')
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
    cloak(m,'hem',[(.24,.92,0),(.29,.74,0),(.36,.52,-.02),(.44,.32,-.05),(.52,.14,-.08)],body,8,.2,squash=.9,seed=3,fold=.08)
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
        m.add('shell_'+k,s,lambda p,n: mix(mix('171226','4d3f63',clamp(n.y*.9)),A,.7*clamp((.72-p.y)*3)),kind='gloss')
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
    cloak(m,'body',[(.5,.86,-.05),(.54,.7,-.05),(.58,.52,-.05),(.64,.32,-.05)],lambda p,n: mix('5a2430','241a33',clamp((p.y-.3)*2)),8,.2,squash=.86,seed=4,fold=.06)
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
    cloak(m,'hem',[(.21,1.06,0),(.27,.9,0),(.34,.68,-.01),(.4,.46,-.03),(.46,.28,-.06)],lambda p,n: mix('26346e','4a62b8',clamp((p.y-.3)*1.3)) if p.z>.1 and abs(p.x)<.17 else body(p,n),8,.17,squash=.85,seed=5,fold=.07)
    m.add('body',Sketch().torus((0,1.05,0),.225,.04,squash=(1,.84)),brass())
    # Long torn cape behind.
    s=Sketch(); g=[]
    for i in range(15):
        u=i/14*2-1; row=[]
        for j in range(12): v=j/11; row.append(s.bm.verts.new(TO@Vector((u*(.26+.26*v),1.54-1.3*v-.14*(abs(((u*3.3)%1)*2-1)*v**5),-.2-.3*v+.1*u*u-.03*sin(u*9)*v))))
        g.append(row)
    for a_,b_ in zip(g,g[1:]):
        for j in range(11): s.bm.faces.new((a_[j],b_[j],b_[j+1],a_[j+1]))
    m.add('hem',s,lambda p,n: mix('2c3f8c','6f93ee',clamp(1-(p.y-.2)*.9)),kind='cloth',ao=.5)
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
    cloak(m,'hem',[(.29,.8,0),(.36,.66,0),(.46,.44,0),(.56,.24,0),(.66,.08,0)],body,10,.13,seed=6,fold=.07)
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
    cloak(m,'hem',[(.25,.92,0),(.31,.76,0),(.38,.56,0),(.45,.36,-.02),(.52,.16,-.03)],body,8,.15,squash=.9,seed=7,fold=.06)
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

ALL={f.__name__:f for f in(blot,inkling,quill,beetle,brute,crane,knight,glass,fuse,brolly,spiller)}
if __name__=='__main__':
    shots=sys.argv[sys.argv.index('--shots')+1] if '--shots' in sys.argv else None
    for name in [a for a in sys.argv[1:] if a in ALL] or list(ALL):
        reset(); m=ALL[name](); m.bake(28,.45,skip=()); m.join()
        print(name,sum(len(p.vertices)-2 for o in bpy.data.objects if o.type=='MESH' for p in o.data.polygons),'triangles')
        export(os.path.join(OUT,'foe_%s.glb'%name),[m.root])
        if shots: lamp('SUN',(-6,9,7),3.4,'fff0d8',.12,(0,0,0)); lamp('AREA',(5,3,5),120,'ffb8d0',4); shoot(os.path.join(shots,'foe_%s.png'%name),(2.3,1.9,5.4),(0,1.05,0),55,(640,600),20)
