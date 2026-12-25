"""The hours' champions: python bosses.py [names] [--shots folder]"""
import os, sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from forge import *
from husks import fold, lined, INKY, OUT, Mask, bone, horn, curve, clamp, cog, chain, boxy
BRASS=lambda: gilt('8f4f24','ffd98a')
def two(fn):
    for s,k in((-1,'r'),(1,'l')): fn(s,k)
def strap(m,pv,p,R,r,paint='7c4a2c',rot=(0,0,0)): s=Sketch(); s.torus(p,R,r,rot); m.add(pv,s,paint,kind='cloth')
def rivets(m,pv,p,R,n,r=.05,rot=0):
    s=Sketch()
    for i in range(n): a=tau*i/n+rot; s.ball((p[0]+R*cos(a),p[1],p[2]-R*sin(a)),(r*2,r*2,r*2),seg=10)
    m.add(pv,s,BRASS())
def spring(m,pv,a,b,r,n,wire=.03,paint=None):
    A,B=Vector(a),Vector(b); up=(B-A).normalized(); u=up.orthogonal().normalized(); v=up.cross(u); k=n*12
    s=Sketch(); s.tube([(*(A.lerp(B,i/k)+u*r*cos(tau*n*i/k)+v*r*sin(tau*n*i/k)),wire) for i in range(k+1)],7); m.add(pv,s,paint or BRASS())

def overwinder():
    # A boiler that was wound once too often and has not blinked since.
    m=Model('overwinder'); b=m.pivot; b('body','root',(0,1.35,0)); b('head','body',(0,2.35,.1)); b('key','body',(0,1.6,-.95)); b('hand','body',(0,1.42,1.17))
    two(lambda s,k:(b('arm_'+k,'body',(1.02*s,1.95,0)),b('foot_'+k,'root',(.5*s,.6,0))))
    teal=lambda p,n: mix(mix('12304e','1f9aa8',clamp(.42+.58*n.y)),'8affea',.4*clamp(n.y)**3)
    s=Sketch(); s.lathe([(0,.5),(.62,.54),(.92,.78),(1.05,1.2),(1.05,1.6),(.92,2.02),(.62,2.26),(0,2.32)],seg=64); m.add('body',s,teal,kind='gloss')
    for y,r in((.8,.95),(2.0,.95)): s=Sketch(); s.torus((0,y,0),r,.075,squash=(1,1.4)); m.add('body',s,BRASS()); rivets(m,'body',(0,y,0),r+.06,18,.032)
    # Riveted staves, portholes with the pressure showing, and pipes to let it out.
    for a in(.62,2.52,3.65,5.77): s=Sketch().tube([((r+.02)*cos(a),y,-(r+.02)*sin(a),.045) for r,y in((.92,.82),(1.03,1.1),(1.06,1.4),(1.03,1.7),(.94,1.98))],8); m.add('body',s,BRASS())
    for x in(-1,1):
        q=(1.03*x,1.38,-.12); m.add('body',Sketch().lathe([(.15,0),(.23,0),(.24,.06),(.18,.1),(.15,.07)],q,(0,0,-pi/2*x),30),BRASS()); m.add('body',Sketch().ball((1.05*x,1.38,-.12),(.1,.33,.33)),'ffb347',glow=.85,ao=0)
        m.add('body',Sketch().tube([(1.1*x,1.38+d*.16*0,-.12+d*.17,.014) for d in(-1,1)],6),INKY,ao=0); m.add('body',Sketch().tube([(1.1*x,1.38+d*.17,-.12,.014) for d in(-1,1)],6),INKY,ao=0)
        P=[(.5*x,1.95,-.72,.09),(.56*x,2.1,-.92,.095),(.6*x,2.4,-.98,.095),(.6*x,2.92,-.96,.095)]; m.add('body',Sketch().tube(P,14),BRASS()); m.add('body',Sketch().lathe([(.1,0),(.13,.04),(.19,.2),(.17,.21),(.09,.08)],(.6*x,2.9,-.96),seg=24),BRASS()); m.add('body',Sketch().ball((.6*x,3.06,-.96),(.3,.06,.3)),'ff8a3a',glow=.85,ao=0)
        for y in(2.35,2.62): m.add('body',Sketch().torus((.6*x,y,-.97),.105,.025),BRASS())
    for i in range(4): m.add('body',Sketch().box((0,.86+.085*i,-(.9+.045*i)),(.62-.05*i,.05,.12)),'ff7a2a',glow=.85,ao=0)
    m.add('body',Sketch().lathe([(0,0),(.17,0),(.19,.05),(.15,.07),(0,.07)],(.42,1.15,-.93),(-pi/2,-.42,0),28),'fff1cf',kind='paper'); m.add('body',Sketch().torus((.43,1.15,-.98),.17,.03,(pi/2,-.42,0)),BRASS()); m.add('body',Sketch().box((.46,1.19,-1.01),(.02,.15,.02),(0,-.42,-.8)),'e8364f',ao=0)
    # The clock it swallowed. Numerals are studs, noon is a ruby.
    s=Sketch(); s.lathe([(0,0),(.66,0),(.7,.05),(.6,.09),(0,.09)],(0,1.42,1.04),(pi/2,0,0),56); m.add('body',s,'fff1cf',kind='paper')
    s=Sketch(); s.torus((0,1.42,1.1),.68,.075,(pi/2,0,0),56,12); m.add('body',s,BRASS())
    for i in range(12):
        a=tau*i/12; s=Sketch(); s.ball((.53*sin(a),1.42+.53*cos(a),1.145),(.08 if i%3 else .13,)*3); m.add('body',s,'e8364f' if i==0 else '4a2c3e',kind='gloss',glow=.6 if i==0 else 0)
    for a,l,w in((.3,.4,.05),(2.2,.27,.075)): s=Sketch(); s.box((sin(a)*l/2,1.42+cos(a)*l/2,1.17),(w,l,.03),(0,0,-a)); m.add('hand',s,'4a2c3e',bevel=.012,kind='gloss')
    s=Sketch(); s.ball((0,1.42,1.18),.12); m.add('hand',s,BRASS())
    # Head: two enormous lenses, a grille of teeth and a chimney worn as a hat.
    s=Sketch(); s.lathe([(0,2.26),(.5,2.26),(.62,2.4),(.62,2.72),(.5,2.92),(0,2.98)],seg=48); m.add('head',s,teal,kind='gloss'); s=Sketch(); s.torus((0,2.3,0),.56,.06); m.add('head',s,BRASS())
    Mask((0,2.62,.48),.5,.44,.24,lambda a:1-.1*clamp(-sin(a))*abs(cos(a))).build(m,'head',[(.19,.03,.085,.16,-.34)],'ffb84a',ticks=12,crack=((.3,.92),(.1,.6),(.36,.38),(.2,.1),(.34,-.12)))
    two(lambda s_,k: m.add('head',horn(curve((.42*s_,2.86,.2),(.8*s_,3.1,.24),(.74*s_,3.52,.1),.1,.008,12)),bone,kind='skin'))
    s=Sketch(); s.lathe([(0,2.94),(.2,2.94),(.17,3.2),(.27,3.36),(.24,3.42),(.13,3.4),(0,3.3)],(.12,0,-.1),(0,0,-.12),32); m.add('head',s,BRASS())
    # Butterfly key.
    s=Sketch(); s.cone((0,1.6,-1.15),.5,.12,.12,(pi/2,0,0)); m.add('key',s,BRASS())
    for x in(-.42,.42): s=Sketch(); s.torus((x,1.6,-1.42),.32,.12,(pi/2,0,0),36,12); m.add('key',s,BRASS())
    s=Sketch(); s.box((0,1.6,-1.42),(.36,.3,.2)); m.add('key',s,BRASS(),bevel=.05)
    def side(s_,k):
        s=Sketch(); s.ball((1.1*s_,1.98,0),(.6,.62,.6)); m.add('arm_'+k,s,teal,kind='gloss'); s=Sketch(); s.torus((1.24*s_,1.86,0),.22,.05,(0,0,.7*s_)); m.add('arm_'+k,s,BRASS())
        spring(m,'arm_'+k,(1.28*s_,1.8,0),(1.5*s_,1.15,.2),.13,5,.036)
        s=Sketch(); s.limb([(1.28*s_,1.8,0,.07),(1.5*s_,1.15,.2,.07)],12); m.add('arm_'+k,s,'5c3a30')
        s=Sketch(); s.lathe([(0,-.34),(.32,-.34),(.38,-.26),(.38,.2),(.3,.3),(0,.3)],(1.55*s_,.92,.28),(.25,0,.15*s_),36); m.add('arm_'+k,s,BRASS()); s=Sketch(); s.lathe([(0,-.44),(.3,-.44),(.34,-.36),(.34,-.3),(0,-.3)],(1.55*s_,.92,.28),(.25,0,.15*s_),36); m.add('arm_'+k,s,'e8364f',kind='gloss')
        s=Sketch(); s.limb([(.5*s_,.66,0,.16),(.54*s_,.3,0,.14)],14); m.add('foot_'+k,s,'5c3a30'); s=Sketch(); s.lathe([(0,0),(.4,0),(.42,.1),(.3,.28),(0,.34)],(.56*s_,0,.1),(0,0,0),36,1.25); m.add('foot_'+k,s,BRASS())
    two(side)
    spring(m,'body',(-.5,2.15,.35),(-.78,2.75,.5),.09,4,.026); return m

def hushkeeper():
    # A moth that lives on last chapters. It is very soft and very hungry.
    m=Model('hushkeeper'); b=m.pivot; b('body','root',(0,1.5,0)); b('head','body',(0,2.35,.15))
    two(lambda s,k:(b('wing_'+k,'body',(.45*s,2.0,-.25)),b('tip_'+k,'body',(.4*s,1.5,-.25)),b('arm_'+k,'body',(.55*s,1.85,.2))))
    cloth=['c4405a','2f9aa8','e8a040','8a5ac0','4fa060']
    # An abdomen of closed books, each leaning its own way.
    y=.35
    for i in range(6):
        w=.62+.34*sin((i+.6)/6*pi); h=.22; r=.22*sin(i*2.1); q=(.05*sin(i*3),y+h/2,.02*cos(i*4))
        s=Sketch(); s.box(q,(w*1.5,h*.68,w*1.12),(0,r,0)); m.add('body',s,lambda p,n: mix('cbb488','fff3d2',.6+.4*sin(p.y*120)),kind='paper')
        for dy in(-h*.42,h*.42): s=Sketch(); s.box((q[0],q[1]+dy,q[2]),(w*1.62,.045,w*1.24),(0,r,0)); m.add('body',s,cloth[i%5],bevel=.015,kind='cloth')
        y+=h
    # Everybody's places, kept for them.
    for i,(a,y,c) in enumerate(((.5,1.5,'e0445c'),(2.4,1.25,'f2b33a'),(3.7,1.05,'35b8c4'),(5.3,1.35,'b86ae0'),(1.5,.8,'5ac46a'))):
        o=Vector((cos(a),0,-sin(a))); t=Vector((-sin(a),0,-cos(a)))*.07; g=[]
        s=Sketch(); prev=None
        for j in range(9):
            u=j/8; q=o*(.62+.34*sin(u*2.4))+Vector((0,y-.75*u*u-.02*sin(u*9),0))+t*1.2*sin(u*5+i); now=(s.bm.verts.new(TO@(q-t)),s.bm.verts.new(TO@(q+t)))
            if prev: s.bm.faces.new((prev[0],now[0],now[1],prev[1]))
            prev=now
        m.add('body',s,c,kind='cloth',ao=.4)
    # Ruff of soft page-coloured fur.
    s=Sketch()
    for i in range(16): a=tau*i/16; s.limb([(.3*cos(a),1.98,-.3*sin(a)*.9,.2),(.62*cos(a),1.8+.05*sin(i*3),-.6*sin(a)*.85,.1)],10)
    m.add('body',s,lambda p,n: mix('5a4668','efe2cf',max(0,min(1,(p.y-1.6)*2.0))),fuse=.05,smooth=3,tris=3200,kind='cloth')
    s=Sketch(); s.ball((0,2.45,.18),(1.0,.86,.86)); m.add('head',s,lambda p,n: mix('2a2040','5e4a72',clamp(.5+.5*n.y)),kind='cloth')
    Mask((0,2.44,.3),.42,.48,.32,lambda a:1+.14*clamp(-sin(a))**5-.18*clamp(-sin(a))*abs(cos(a))).build(m,'head',[(.17,.07,.085,.19,.3),(.3,-.12,.028,.05,.3)],'ffb84a',ticks=12,crack=((-.4,.8),(-.2,.5),(-.44,.3),(-.3,.0)))
    # A mouth sewn shut with red bookbinder's thread.
    for i in range(6): x=-.13+.052*i; m.add('head',Sketch().tube([(x-.014,2.22,.585,.012),(x+.014,2.11,.565,.012)],7),'d8384e')
    def side(s_,k):
        # Feather antennae made of quills.
        P=[(.2*s_+.5*s_*t*t,2.82+.75*t,.15+.25*t) for t in [i/9 for i in range(10)]]; s=Sketch(); s.tube([(*p,.03-.002*i) for i,p in enumerate(P)],8); m.add('head',s,'6a4a5c')
        for i in range(2,10):
            for d in(-1,1): a=Vector(P[i]); fold(m,'head',[(tuple(a),tuple(a+Vector((d*.05,.09,0))),tuple(a+Vector((d*.2,.02+.03*i*.3,.02))))],lambda p,n:'f6dfc0',.018)
        # Upper wings are open covers with loose pages behind them.
        for part,base,ln,wd,tilt,n in(('wing',(.4*s_,2.02,-.25),1.75,1.25,.55,5),('tip',(.36*s_,1.45,-.28),1.15,.95,-.35,4)):
            R=Matrix.Translation(base)@turn((0,0,tilt*s_))
            for j in range(n):
                e=.05*j; q=lambda x,y: tuple(R@Vector((x*s_,y,-.05*j)))
                l=ln*(1-.07*j) if j else ln*1.04; w=wd*(1-.05*j) if j else wd*1.05
                col=(lambda p,n,part=part: mix('5a1840' if part=='wing' else '1a3a78','e04a78' if part=='wing' else '3fa0e0',clamp(abs(p.x)*.62-.1))) if j==0 else lined('d8c49c','fff6de',11,'b98a7a')
                fold(m,part+'_'+k,[(q(0,-w*.3),q(l*.96,-w*.42+e),q(l,w*.5-e)),(q(0,-w*.3),q(l,w*.5-e),q(.08,w*.34))],col,.045 if j==0 else .02)
            for t,r in((.72,.2),(.38,.12)): c=R@Vector((ln*t*s_,.05,.06)); s=Sketch(); s.lathe([(0,0),(r,0),(r,.03),(0,.03)],tuple(c),(pi/2,0,0),28); m.add(part+'_'+k,s,'ffc85e',glow=.45); s=Sketch(); s.lathe([(0,.03),(r*.5,.03),(r*.5,.05),(0,.05)],tuple(c),(pi/2,0,0),24); m.add(part+'_'+k,s,INKY,kind='gloss')
        s=Sketch(); s.limb([(.5*s_,1.85,.2,.09),(.82*s_,1.5,.5,.07),(.62*s_,1.2,.78,.075)],12); m.add('arm_'+k,s,'2a2040',fuse=.035,smooth=3,tris=900,kind='cloth')
        for i in range(3): s=Sketch(); s.limb([(.62*s_,1.2,.78,.045),((.5+.13*i)*s_,1.06,.95,.02)],8); m.add('arm_'+k,s,INKY,kind='gloss')
    two(side)
    # Candle snuffer.
    s=Sketch(); s.tube([(-.62,.55,.86,.035),(-.62,2.7,.86,.035)],10); m.add('arm_r',s,BRASS()); s=Sketch(); s.lathe([(.02,.32),(.06,.28),(.2,-.1),(.23,-.12),(.19,-.12),(.03,.2)],(-.62,2.8,1.0),(.6,0,0),28); m.add('arm_r',s,BRASS()); return m

def pane(m,pv,p,w,h,yaw,guests=1,seed=0,paint='ffcf7a',frame=None):
    # A lit window with whoever is stuck behind it.
    M=Matrix.Translation(p)@turn((0,yaw,0)); at=lambda x,y,z: tuple(M@Vector((x,y,z))); rot=(0,yaw,0)
    m.add(pv,Sketch().box(at(0,0,-.03),(w+.1,h+.1,.1),rot),frame or BRASS(),bevel=.03)
    m.add(pv,Sketch().box(at(0,0,.012),(w,h,.04),rot),lambda q,n: mix('ff9a4a',paint,clamp((q.y-p[1])/h+.55)),glow=.82,ao=0)
    for i in range(guests):
        x=(i-(guests-1)/2)*w/guests+.02*sin(seed+i*3); y=-h*.24+.05*sin(seed*2+i*5)
        m.add(pv,Sketch().ball(at(x,y,.03),(w/guests*.62,h*.5,.05),rot,16).ball(at(x,y-h*.24,.03),(w/guests*.86,h*.34,.05),rot,14),INKY,ao=0)
        for d in(-1,1): m.add(pv,Sketch().ball(at(x+d*w/guests*.13,y+h*.05,.058),(.034,.05,.02),rot,10),'fff6dc',glow=.9,ao=0)

def rushhour():
    # Every five o'clock commuter, in one body, honking.
    m=Model('rushhour'); b=m.pivot; b('body','root',(0,1.3,0)); b('head','body',(0,2.1,.2)); b('jaw','head',(0,1.5,.75))
    two(lambda s,k:(b('arm_'+k,'body',(1.0*s,1.75,.1)),b('foot_'+k,'root',(.78*s,.45,.1))))
    # A double-decker, rounded off by years of doors.
    coach=lambda p,n: mix(mix('6a1430','e8475a',clamp(.38+.6*n.y+.12*n.z)),'fff0d0',1 if abs(p.y-1.30)<.045 or abs(p.y-1.985)<.03 else 0)
    c=(0,0,-.05); S_=.87
    m.add('body',Sketch().lathe([(0,.84),(.8,.86),(.9,.96),(.93,1.2),(.93,1.7),(.9,1.95),(.8,2.09),(0,2.12)],c,(0,0,0),96,S_,boxy(5.0)),coach,kind='gloss')
    m.add('body',Sketch().lathe([(.86,.8),(.99,.82),(1.01,.92),(.99,1.0),(.86,1.02)],c,(0,0,0),96,S_,boxy(5.0)),BRASS()); m.add('body',Sketch().lathe([(.82,2.04),(.9,2.06),(.9,2.12),(.8,2.14)],c,(0,0,0),96,S_,boxy(5.0)),BRASS())
    for x in(-1,1):
        for z in(-.56,.42): pane(m,'body',(.93*x,1.66,z),.36,.42,pi/2*x,1,z*9+x)
        for z in(-.7,-.28,.2,.6): m.add('body',Sketch().ball((.955*x,1.12,z),(.03,.07,.07),seg=10),BRASS(),ao=0)
    # The back: nobody ever sees it, because nobody ever catches it.
    pane(m,'body',(0,1.70,-.845),.92,.40,pi,3,2.0)
    m.add('body',Sketch().torus((0,1.13,-.95),.21,.095,(pi/2,0,0),30,12),'2c2740',kind='cloth'); m.add('body',Sketch().lathe([(0,-.05),(.14,-.05),(.15,0),(.1,.05),(0,.06)],(0,1.13,-.95),(-pi/2,0,0),24),BRASS())
    for x in(-1,1):
        m.add('body',Sketch().lathe([(.09,0),(.13,0),(.135,.05),(.1,.08)],(.62*x,1.14,-.86),(-pi/2,0,0),24),BRASS()); m.add('body',Sketch().ball((.62*x,1.14,-.89),(.2,.2,.1)),'ff3d4a',glow=.85,ao=0)
        # Exhausts, one for each opinion.
        P=[(.78*x,.92,-.84,.07),(.86*x,.95,-1.02,.075),(.88*x,1.2,-1.1,.075),(.88*x,1.75,-1.1,.075),(.9*x,2.0,-1.14,.1)]; m.add('body',Sketch().tube(P,14),lambda p,n: mix('4a4058','e8dcff',clamp(.35+.6*n.y+.4*n.x*x)),kind='metal'); m.add('body',Sketch().ball((.9*x,2.0,-1.14),(.17,.05,.17)),'ff8a3a',glow=.9,ao=0)
        for y in(1.3,1.62): m.add('body',Sketch().torus((.88*x,y,-1.1),.085,.02),BRASS())
    # Upstairs, standing room only.
    upper=lambda p,n: mix(mix('352a5e','7a68c8',clamp(.4+.6*n.y)),'fff0d0',1 if abs(p.y-2.08)<.03 else 0)
    m.add('head',Sketch().lathe([(0,2.02),(.68,2.03),(.76,2.1),(.77,2.45),(.7,2.6),(.56,2.66),(0,2.68)],(0,0,-.1),(0,0,0),88,.82,boxy(4.4)),upper,kind='gloss')
    for x in(-1,1):
        for z in(-.42,-.08): pane(m,'head',(.755*x,2.35,z),.24,.26,pi/2*x,1,z*7,'ffd98a')
        m.add('head',Sketch().tube([(.5*x,2.62,-.55,.02),(.5*x,2.86,-.55,.02),(.5*x,2.86,.12,.02),(.5*x,2.62,.12,.02)],8),BRASS())
    m.add('head',Sketch().tube([(-.5,2.86,-.55,.02),(.5,2.86,-.55,.02)],8),BRASS()); pane(m,'head',(0,2.37,-.725),.66,.26,pi,2,5,'ffd98a')
    # The destination blind has gone, and this looks out instead.
    Mask((0,2.12,.56),.78,.5,.34,lambda a:1-.10*clamp(-sin(a))*abs(cos(a))+.05*clamp(sin(a))*abs(cos(a))).build(m,'head',[(.31,.0,.13,.2,-.42)],'ff7a4a',ticks=12,crack=((.5,.85),(.3,.5),(.52,.3),(.4,.02)))
    for x in(-1,1):
        m.add('head',Sketch().lathe([(.12,0),(.18,0),(.2,.07),(.17,.12),(.13,.08)],(.72*x,1.52,.76),(pi/2,0,0),30),BRASS()); m.add('head',Sketch().ball((.72*x,1.52,.8),(.27,.27,.14)),'fff0b0',glow=.9,ao=0)
        m.add('head',Sketch().tube([(.72*x+.21*cos(a),1.52+.21*sin(a),.80+.05*sin(a),.035) for a in [pi*(.08+.84*k/12) for k in range(13)]],8),'e8475a',kind='gloss')
        m.add('head',horn(curve((.6*x,2.5,.4),(1.0*x,2.75,.4),(1.05*x,3.15,.2),.1,.01,11)),bone,kind='skin'); m.add('head',Sketch().torus((.84*x,2.72,.385),.1,.028,(0,0,.9*x)),BRASS())
    # Grille: a furious mouth of chrome teeth.
    s=Sketch(); s.box((0,1.4,.76),(1.12,.44,.16)); m.add('jaw',s,INKY,bevel=.07,kind='gloss'); m.add('jaw',Sketch().box((0,1.4,.81),(.98,.32,.05)),'ff6a2a',glow=.7,ao=0)
    for i in range(8): x=-.45+.129*i; s=Sketch(); s.box((x,1.41,.86),(.095,.34-.05*abs(i-3.5)/3.5,.07)); m.add('jaw',s,'e8ecf8',bevel=.025,kind='metal')
    s=Sketch(); s.torus((0,1.4,.83),.33,.045,(pi/2,0,0),44,10,(1.8,1)); m.add('jaw',s,BRASS())
    s=Sketch(); s.box((0,2.7,.32),(.9,.24,.12)); m.add('head',s,INKY,bevel=.04); s=Sketch(); s.box((0,2.7,.385),(.8,.15,.03)); m.add('head',s,'ffb33a',glow=.85,ao=0)
    # Still five o'clock.
    m.add('head',Sketch().ball((-.27,2.7,.4),(.13,.13,.03)),INKY,ao=0); m.add('head',Sketch().box((-.27,2.725,.417),(.014,.05,.01)).box((-.259,2.683,.417),(.012,.036,.01),(0,0,.52)),'ffe9a0',glow=.8,ao=0)
    for i in range(5): m.add('head',Sketch().box((-.1+.1*i,2.7,.4),(.06,.09 if i%2 else .05,.012)),INKY,ao=0)
    # Luggage strapped on by somebody in a hurry.
    for p,z,r,c_ in(((-.3,2.95,-.2),(.95,.42,.6),.1,'b8683a'),((.28,3.3,-.25),(.7,.34,.5),-.14,'2f9a94'),((-.12,3.6,-.2),(.5,.3,.4),.2,'f2b33a')):
        s=Sketch(); s.box(p,z,(0,r,r*.6)); m.add('head',s,c_,bevel=.06,kind='cloth')
        for d in(-.26,.26): s=Sketch(); s.box((p[0]+d*z[0],p[1],p[2]),(.06,z[1]*1.05,z[2]*1.05),(0,r,r*.6)); m.add('head',s,'4f2c22',bevel=.01)
        for sx in(-1,1):
            for sz in(-1,1): q=Vector(p)+turn((0,r,r*.6)).to_3x3()@Vector((sx*z[0]*.46,z[1]*.4,sz*z[2]*.46)); m.add('head',Sketch().ball(tuple(q),(.1,.1,.1),seg=10),BRASS())
        s=Sketch(); s.torus((p[0],p[1]+z[1]/2,p[2]),.1,.022,(pi/2,r,0)); m.add('head',s,BRASS())
    s=Sketch(); s.lathe([(0,.62),(.04,.6),(.42,.2),(.4,.18),(.02,.52)],(.62,2.95,-.2),(0,0,-.35),8); m.add('head',s,lambda p,n: 'e0445c' if int((math.atan2(p.z+.2,p.x-.62)/tau%1)*8)%2 else 'fff0d0',kind='cloth',flat=True); s=Sketch(); s.tube([(.74,2.95,-.2,.02),(.62,2.55,-.2,.02)],8); m.add('head',s,INKY)
    for x in(-1,1): s=Sketch(); s.lathe([(.03,-.3),(.05,-.1),(.08,.1),(.2,.26),(.17,.26),(.03,.08)],(.95*x,2.6,.1),(pi/2,0,0),28); m.add('head',s,BRASS())
    def side(s_,k):
        s=Sketch(); s.ball((1.06*s_,1.78,.08),(.52,.52,.52)); m.add('arm_'+k,s,BRASS()); s=Sketch(); s.limb([(1.1*s_,1.72,.1,.13),(1.42*s_,1.36,.3,.11),(1.46*s_,1.02,.62,.12)],14); m.add('arm_'+k,s,lambda p,n: mix('2f3f80','5f7ae0',clamp(.4+.6*n.y)),fuse=.04,smooth=3,tris=1200,kind='cloth')
        m.add('arm_'+k,Sketch().torus((1.455*s_,1.06,.57),.14,.05,(.9,0,0)),'fff0d0',kind='cloth')
        s=Sketch(); s.ball((1.46*s_,.98,.7),(.46,.42,.46)); m.add('arm_'+k,s,'fff4dc',kind='cloth')
        # A stop paddle and a go paddle. They disagree.
        s=Sketch(); s.tube([(1.46*s_,.8,.72,.04),(1.46*s_,1.72,.98,.04)],10); m.add('arm_'+k,s,INKY); s=Sketch(); s.lathe([(0,-.04),(.36,-.04),(.38,0),(.36,.04),(0,.04)],(1.46*s_,1.98,1.05),(pi/2-.28,0,0),8 if s_>0 else 36); m.add('arm_'+k,s,'f03a50' if s_>0 else '35c46a',bevel=.015,kind='gloss',glow=.25); s=Sketch(); s.box((1.46*s_,1.99,1.1),(.42,.1,.03),(-.28,0,0)); m.add('arm_'+k,s,'fffaf0',bevel=.01)
        m.add('arm_'+k,Sketch().torus((1.46*s_,1.98,1.05),.37,.028,(pi/2-.28,0,0),8 if s_>0 else 40,8),BRASS())
        for z in(-.45,.5):
            q=(.86*s_,.42,z); out=.18*s_
            s=Sketch().lathe([(.2,-.16),(.34,-.17),(.41,-.12),(.42,0),(.41,.12),(.34,.17),(.2,.16),(.2,-.16)],q,(0,0,pi/2),36); m.add('foot_'+k,s,'322a4e',kind='cloth')
            for i in range(14): a=tau*i/14; m.add('foot_'+k,Sketch().box((q[0],q[1]+.42*sin(a),q[2]+.42*cos(a)),(.3,.045,.07),(-a+pi/2 if 0 else pi/2-a,0,0)),'241e3a',ao=.3)
            m.add('foot_'+k,Sketch().torus((q[0]+out*.8,q[1],q[2]),.25,.03,(0,0,pi/2),32,8),BRASS()); m.add('foot_'+k,Sketch().ball((q[0]+out,q[1],q[2]),(.16,.17,.17)),BRASS())
            for i in range(6): a=tau*i/6; m.add('foot_'+k,Sketch().tube([(q[0]+out*.8,q[1],q[2],.028),(q[0]+out*.8,q[1]+.25*sin(a),q[2]+.25*cos(a),.02)],7),BRASS())
            m.add('foot_'+k,Sketch().lathe([(.2,-.13),(.2,.1)],q,(0,0,pi/2),20),'8a2438',kind='gloss')
    two(side); return m

def unfiled():
    # Every day that was ever left off a calendar, in one coat.
    m=Model('unfiled'); b=m.pivot; b('body','root',(0,1.4,0)); b('head','body',(0,2.55,.1)); b('hem','body',(0,1.0,0))
    two(lambda s,k: b('arm_'+k,'body',(.72*s,2.2,.05)))
    page=lambda hi: lined('4a3fa0',mix('5a50b0',hi,.8),7,'3a2f80')
    # Layers of torn calendar leaves, hung like feathers.
    for row in range(9):
        y=2.35-.24*row; R=.42+.115*row+.02*row*row*.35; n=9+row
        for i in range(n):
            a=tau*(i+.5*(row%2))/n; u=Vector((cos(a),0,-sin(a))); t=Vector((-sin(a),0,-cos(a))); w=.62*R*tau/n; j=.05*sin(i*7.3+row*3.1)
            A=u*(R*.86)+Vector((0,y+.16,0)); C=u*(R*1.17+j)+Vector((0,y-.3+j,0))
            q=lambda v: tuple(v); hi=['b9a8ff','ff9ad8','8ad0ff','ffd08a'][(i*5+row*3)%4]; pv='hem' if row>5 else 'body'
            fold(m,pv,[(q(A-t*w),q(A+t*w),q(C+t*w*1.02)),(q(A-t*w),q(C+t*w*1.02),q(C-t*w*.96))],page(hi),.03)
            if (i+row)%3==0:
                p=(A.lerp(C,.42))+u*.075; s=Sketch(); s.box(tuple(p),(w*.8,.05,.025),(.0,a+pi/2,0)); m.add(pv,s,'e0445c',kind='paper')
    s=Sketch(); s.lathe([(0,.25),(1.25,.3),(.9,1.2),(.5,2.2),(.3,2.5),(0,2.5)],seg=40); m.add('body',s,'2a2350')
    # A deep hood. Something looks out of it, several times.
    s=Sketch(); s.lathe([(.5,2.3),(.62,2.5),(.64,2.85),(.5,3.2),(.2,3.42),(0,3.46),(0,3.36),(.16,3.32),(.42,3.12),(.54,2.82),(.52,2.52),(.42,2.36)],(0,0,-.02),(0,0,0),44); 
    m.add('head',s,lambda p,n: mix('1e1a3a','5a5690',clamp(.5+.5*n.y)),kind='cloth')
    s=Sketch(); s.ball((0,2.82,.06),(.98,.98,.98)); m.add('head',s,'140f2c',kind='cloth')
    Mask((0,2.78,.56),.40,.50,.24,lambda a:1+.12*clamp(-sin(a))**5-.2*clamp(-sin(a))*abs(cos(a))).build(m,'head',[(.14,.1,.06,.135,.16),(.21,-.09,.034,.07,.2),(.09,-.17,.026,.055,.1)],'a8d8ff',ticks=12,crack=((-.2,.95),(-.02,.7),(-.16,.5),(.05,.2),(-.02,-.1)),pin=False)
    # They did have the party on the thirtieth of February.
    for x,z,rot,c in((-.2,0,.25,'e0445c'),(.22,-.05,-.3,'f2b33a')):
        s=Sketch(); s.cone((x*1.5,3.55,z),.56,.2,.012,(0,0,rot)); m.add('head',s,lambda p,n,c=c: c if int(p.y*11+p.x*5)%2 else 'fffaf0',kind='paper'); s=Sketch(); s.ball((x*1.5-sin(rot)*.3,3.55+cos(rot)*.3,z),.13); m.add('head',s,'8fd4ff',kind='cloth')
    def side(s_,k):
        P=[(.6*s_,2.25,.05),(1.12*s_,1.86,.2),(1.42*s_,1.36,.55)]
        s=Sketch(); s.limb([(*P[0],.2),(*P[1],.23),(*P[2],.3)],14); m.add('arm_'+k,s,'3a3368',fuse=.05,smooth=3,tris=1200,kind='cloth')
        for j in range(7):
            t=j/6; A=Vector(P[0]).lerp(Vector(P[1]),t*2) if t<.5 else Vector(P[1]).lerp(Vector(P[2]),t*2-1)
            for i in range(6):
                a=tau*i/6+j*.5; d=Vector((.25*cos(a)*s_,.1,.32*sin(a)))*(.85+.5*t); e=Vector((s_*.13,-.3,.14)); w=Vector((-sin(a)*s_,0,cos(a)))*.16
                q=lambda v: tuple(v); fold(m,'arm_'+k,[(q(A+d-w),q(A+d+w),q(A+d*1.35+e+w)),(q(A+d-w),q(A+d*1.35+e+w),q(A+d*1.35+e-w))],page(['b9a8ff','8ad0ff','ff9ad8'][(i+j)%3]),.024)
        for i in range(4): x=(i-1.5)*.14; s=Sketch(); s.limb([(1.46*s_+x*.6,1.24,.7,.07),(1.5*s_+x,1.04,.95,.055),(1.48*s_+x*1.1,.9,1.02,.02)],10); m.add('arm_'+k,s,'140f2c',kind='gloss')
    two(side); return m
def sqrt_(v): return math.sqrt(max(.001,v))

ALL={f.__name__:f for f in(overwinder,hushkeeper,rushhour,unfiled)}
if __name__=='__main__':
    shots=sys.argv[sys.argv.index('--shots')+1] if '--shots' in sys.argv else None
    for name in [a for a in sys.argv[1:] if a in ALL] or list(ALL):
        reset(); m=ALL[name](); m.bake(20,.6,skip=()); m.join()
        print(name,sum(len(p.vertices)-2 for o in bpy.data.objects if o.type=='MESH' for p in o.data.polygons),'triangles')
        export(os.path.join(OUT,'boss_%s.glb'%name),[m.root])
        k=1
        if shots: lamp('SUN',(-6,9,7),3.4,'fff0d8',.12,(0,0,0)); lamp('AREA',(5,3,5),160,'ffb8d0',4); shoot(os.path.join(shots,'boss_%s.png'%name),(3.4*k,3.0*k,9.4*k),(0,1.75*k,0),52,(700,640),12)
