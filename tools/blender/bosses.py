"""The hours' champions and the walking fuse: python bosses.py [names] [--shots folder]"""
import os, sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from forge import *
from foes import eye, fold, lined, INKY, OUT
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
    teal=lambda p,n: mix('1f5a66','4fb0ac',.5+.5*n.y)
    s=Sketch(); s.lathe([(0,.5),(.62,.54),(.92,.78),(1.05,1.2),(1.05,1.6),(.92,2.02),(.62,2.26),(0,2.32)],seg=64); m.add('body',s,teal,kind='gloss')
    for y,r in((.8,.95),(2.0,.95)): s=Sketch(); s.torus((0,y,0),r,.075,squash=(1,1.4)); m.add('body',s,BRASS()); rivets(m,'body',(0,y,0),r+.06,18,.032)
    # The clock it swallowed. Numerals are studs, noon is a ruby.
    s=Sketch(); s.lathe([(0,0),(.66,0),(.7,.05),(.6,.09),(0,.09)],(0,1.42,1.04),(pi/2,0,0),56); m.add('body',s,'fff1cf',kind='paper')
    s=Sketch(); s.torus((0,1.42,1.1),.68,.075,(pi/2,0,0),56,12); m.add('body',s,BRASS())
    for i in range(12):
        a=tau*i/12; s=Sketch(); s.ball((.53*sin(a),1.42+.53*cos(a),1.145),(.08 if i%3 else .13,)*3); m.add('body',s,'e8364f' if i==0 else '4a2c3e',kind='gloss',glow=.6 if i==0 else 0)
    for a,l,w in((.3,.4,.05),(2.2,.27,.075)): s=Sketch(); s.box((sin(a)*l/2,1.42+cos(a)*l/2,1.17),(w,l,.03),(0,0,-a)); m.add('hand',s,'4a2c3e',bevel=.012,kind='gloss')
    s=Sketch(); s.ball((0,1.42,1.18),.12); m.add('hand',s,BRASS())
    # Head: two enormous lenses, a grille of teeth and a chimney worn as a hat.
    s=Sketch(); s.lathe([(0,2.26),(.5,2.26),(.62,2.4),(.62,2.72),(.5,2.92),(0,2.98)],seg=48); m.add('head',s,teal,kind='gloss'); s=Sketch(); s.torus((0,2.3,0),.56,.06); m.add('head',s,BRASS())
    for x in(-.31,.31):
        s=Sketch(); s.lathe([(.18,0),(.3,0),(.33,.1),(.3,.2),(.24,.2),(.22,.12)],(x,2.68,.42),(pi/2,0,0),36); m.add('head',s,BRASS()); s=Sketch(); s.ball((x,2.68,.5),(.47,.47,.26)); m.add('head',s,'fff6dc',glow=.35)
        s=Sketch(); s.ball((x*.93,2.67,.63),(.13,.13,.08)); m.add('head',s,INKY,kind='gloss'); s=Sketch(); s.box((x,2.99,.5),(.42,.09,.12),(.2,0,-.42 if x<0 else .42)); m.add('head',s,BRASS(),bevel=.025)
    for i in range(6): s=Sketch(); s.box((-.25+.1*i,2.38,.6-.03*abs(i-2.5)),(.075,.15,.06)); m.add('head',s,'fff1cf',bevel=.02)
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
    cloth=['8d3347','356a75','c98a3a','6a4585','47704a']
    # An abdomen of closed books, each leaning its own way.
    y=.35
    for i in range(6):
        w=.62+.34*sin((i+.6)/6*pi); h=.22; r=.22*sin(i*2.1); q=(.05*sin(i*3),y+h/2,.02*cos(i*4))
        s=Sketch(); s.box(q,(w*1.5,h*.68,w*1.12),(0,r,0)); m.add('body',s,lambda p,n: mix('cbb488','fff3d2',.6+.4*sin(p.y*120)),kind='paper')
        for dy in(-h*.42,h*.42): s=Sketch(); s.box((q[0],q[1]+dy,q[2]),(w*1.62,.045,w*1.24),(0,r,0)); m.add('body',s,cloth[i%5],bevel=.015,kind='cloth')
        y+=h
    # Ruff of soft page-coloured fur.
    s=Sketch()
    for i in range(16): a=tau*i/16; s.limb([(.3*cos(a),1.98,-.3*sin(a)*.9,.2),(.62*cos(a),1.8+.05*sin(i*3),-.6*sin(a)*.85,.1)],10)
    m.add('body',s,lambda p,n: mix('b99a78','fff2dc',max(0,min(1,(p.y-1.65)*2.2))),fuse=.05,smooth=3,tris=3200,kind='cloth')
    s=Sketch(); s.ball((0,2.45,.18),(1.0,.86,.86)); m.add('head',s,lambda p,n: mix('8a6a80','e8d3cc',.5+.5*n.y),kind='cloth')
    for x in(-.28,.28):
        s=Sketch(); s.ball((x,2.48,.5),(.46,.5,.3)); m.add('head',s,INKY,kind='gloss'); s=Sketch(); s.ball((x,2.47,.57),(.36,.38,.22)); m.add('head',s,'ffb84a',glow=.8); s=Sketch(); s.ball((x*.86,2.45,.68),(.1,.24,.06)); m.add('head',s,INKY,kind='gloss')
        s=Sketch(); s.ball((x,2.6,.55),(.5,.3,.34),(.35,0,.22 if x<0 else -.22)); m.add('head',s,'8a6a80',kind='cloth')
    # A mouth sewn shut with red bookbinder's thread.
    s=Sketch(); s.tube([(-.24+.06*i,2.16-.035*sin(i*pi/8),.56,.018) for i in range(9)],8); m.add('head',s,INKY)
    for i in range(6): x=-.2+.08*i; s=Sketch(); s.tube([(x-.02,2.21,.585,.014),(x+.02,2.09,.585,.014)],7); m.add('head',s,'d8384e')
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
                col=(lambda p,n: '7d2f49' if part=='wing' else '35506e') if j==0 else lined('d8c49c','fff6de',11,'b98a7a')
                fold(m,part+'_'+k,[(q(0,-w*.3),q(l*.96,-w*.42+e),q(l,w*.5-e)),(q(0,-w*.3),q(l,w*.5-e),q(.08,w*.34))],col,.045 if j==0 else .02)
            for t,r in((.72,.2),(.38,.12)): c=R@Vector((ln*t*s_,.05,.06)); s=Sketch(); s.lathe([(0,0),(r,0),(r,.03),(0,.03)],tuple(c),(pi/2,0,0),28); m.add(part+'_'+k,s,'ffc85e',glow=.45); s=Sketch(); s.lathe([(0,.03),(r*.5,.03),(r*.5,.05),(0,.05)],tuple(c),(pi/2,0,0),24); m.add(part+'_'+k,s,INKY,kind='gloss')
        s=Sketch(); s.limb([(.5*s_,1.85,.2,.09),(.82*s_,1.5,.5,.07),(.62*s_,1.2,.78,.075)],12); m.add('arm_'+k,s,'8a6a80',fuse=.035,smooth=3,tris=900,kind='cloth')
        for i in range(3): s=Sketch(); s.limb([(.62*s_,1.2,.78,.045),((.5+.13*i)*s_,1.06,.95,.02)],8); m.add('arm_'+k,s,INKY,kind='gloss')
    two(side)
    # Candle snuffer.
    s=Sketch(); s.tube([(-.62,.55,.86,.035),(-.62,2.7,.86,.035)],10); m.add('arm_r',s,BRASS()); s=Sketch(); s.lathe([(.02,.32),(.06,.28),(.2,-.1),(.23,-.12),(.19,-.12),(.03,.2)],(-.62,2.8,1.0),(.6,0,0),28); m.add('arm_r',s,BRASS()); return m

def rushhour():
    # Every five o'clock commuter, in one body, honking.
    m=Model('rushhour'); b=m.pivot; b('body','root',(0,1.3,0)); b('head','body',(0,2.1,.2)); b('jaw','head',(0,1.5,.75))
    two(lambda s,k:(b('arm_'+k,'body',(1.0*s,1.75,.1)),b('foot_'+k,'root',(.78*s,.45,.1))))
    red=lambda p,n: mix('7d2234','e4575a',.5+.5*n.y)
    s=Sketch(); s.box((0,1.45,-.05),(1.75,1.35,1.5)); m.add('body',s,red,bevel=.24,kind='gloss'); s=Sketch(); s.box((0,.92,-.05),(1.86,.24,1.62)); m.add('body',s,BRASS(),bevel=.07)
    s=Sketch(); s.box((0,2.32,-.1),(1.45,.62,1.2)); m.add('head',s,lambda p,n: mix('e9d9b8','fffaf0',.5+.5*n.y),bevel=.2,kind='gloss'); s=Sketch(); s.box((0,2.34,.3),(1.2,.36,.62)); m.add('head',s,'2b3a5a',bevel=.09,kind='gloss')
    # Headlamp eyes under the windscreen, wipers for eyebrows.
    for x in(-.52,.52):
        s=Sketch(); s.lathe([(.2,0),(.3,0),(.33,.1),(.29,.18),(.22,.12)],(x,1.86,.68),(pi/2,0,0),36); m.add('head',s,BRASS()); s=Sketch(); s.ball((x,1.86,.74),(.46,.46,.24)); m.add('head',s,'fff0a8',glow=.75); s=Sketch(); s.ball((x*.9,1.84,.86),(.15,.18,.06)); m.add('head',s,INKY,kind='gloss')
        s=Sketch(); s.limb([(x*1.5,2.27,.72,.035),(x*.45,2.09,.86,.05)],10); m.add('head',s,INKY,kind='gloss')
    # Grille: a furious mouth of chrome teeth.
    s=Sketch(); s.box((0,1.4,.72),(1.12,.44,.16)); m.add('jaw',s,INKY,bevel=.07,kind='gloss')
    for i in range(8): x=-.45+.129*i; s=Sketch(); s.box((x,1.41,.81),(.095,.34-.05*abs(i-3.5)/3.5,.07)); m.add('jaw',s,'e8ecf8',bevel=.025,kind='metal')
    s=Sketch(); s.torus((0,1.4,.79),.33,.045,(pi/2,0,0),44,10,(1.8,1)); m.add('jaw',s,BRASS())
    s=Sketch(); s.box((0,2.7,.32),(.9,.2,.1)); m.add('head',s,INKY,bevel=.04); s=Sketch(); s.box((0,2.7,.38),(.8,.12,.03)); m.add('head',s,'ffb33a',glow=.8)
    # Luggage strapped on by somebody in a hurry.
    for p,z,r,c in(((-.3,2.95,-.2),(.95,.42,.6),.1,'9a5a34'),((.28,3.3,-.25),(.7,.34,.5),-.14,'3f7a78'),((-.12,3.6,-.2),(.5,.3,.4),.2,'e0a53a')):
        s=Sketch(); s.box(p,z,(0,r,r*.6)); m.add('head',s,c,bevel=.06,kind='cloth')
        for d in(-.26,.26): s=Sketch(); s.box((p[0]+d*z[0],p[1],p[2]),(.06,z[1]*1.05,z[2]*1.05),(0,r,r*.6)); m.add('head',s,'4f2c22',bevel=.01)
        s=Sketch(); s.torus((p[0],p[1]+z[1]/2,p[2]),.1,.022,(pi/2,r,0)); m.add('head',s,BRASS())
    s=Sketch(); s.lathe([(0,.62),(.04,.6),(.42,.2),(.4,.18),(.02,.52)],(.62,2.95,-.2),(0,0,-.35),8); m.add('head',s,'5a4aa0',kind='cloth',flat=True); s=Sketch(); s.tube([(.74,2.95,-.2,.02),(.62,2.55,-.2,.02)],8); m.add('head',s,INKY)
    for x in(-1,1): s=Sketch(); s.lathe([(.03,-.3),(.05,-.1),(.08,.1),(.2,.26),(.17,.26),(.03,.08)],(.95*x,2.6,.1),(pi/2,0,0),28); m.add('head',s,BRASS())
    def side(s_,k):
        s=Sketch(); s.ball((1.06*s_,1.78,.08),(.52,.52,.52)); m.add('arm_'+k,s,BRASS()); s=Sketch(); s.limb([(1.1*s_,1.72,.1,.13),(1.42*s_,1.36,.3,.11),(1.46*s_,1.02,.62,.12)],14); m.add('arm_'+k,s,'34405e',fuse=.04,smooth=3,tris=1200,kind='cloth')
        s=Sketch(); s.ball((1.46*s_,.98,.7),(.46,.42,.46)); m.add('arm_'+k,s,'fff4dc',kind='cloth')
        # A stop paddle and a go paddle. They disagree.
        s=Sketch(); s.tube([(1.46*s_,.8,.72,.04),(1.46*s_,1.72,.98,.04)],10); m.add('arm_'+k,s,INKY); s=Sketch(); s.lathe([(0,-.04),(.36,-.04),(.38,0),(.36,.04),(0,.04)],(1.46*s_,1.98,1.05),(pi/2-.28,0,0),8 if s_>0 else 36); m.add('arm_'+k,s,'d8384e' if s_>0 else '48b06a',bevel=.015,kind='gloss'); s=Sketch(); s.box((1.46*s_,1.99,1.1),(.42,.1,.03),(-.28,0,0)); m.add('arm_'+k,s,'fffaf0',bevel=.01)
        for z in(-.45,.5):
            s=Sketch(); s.lathe([(0,-.16),(.34,-.16),(.42,-.1),(.42,.1),(.34,.16),(0,.16)],(.86*s_,.42,z),(0,0,pi/2),36); m.add('foot_'+k,s,'2c2740'); s=Sketch(); s.lathe([(0,-.18),(.2,-.18),(.22,0),(.2,.18),(0,.18)],(.86*s_,.42,z),(0,0,pi/2),24); m.add('foot_'+k,s,BRASS())
    two(side); return m

def unfiled():
    # Every day that was ever left off a calendar, in one coat.
    m=Model('unfiled'); b=m.pivot; b('body','root',(0,1.4,0)); b('head','body',(0,2.55,.1)); b('hem','body',(0,1.0,0))
    two(lambda s,k: b('arm_'+k,'body',(.72*s,2.2,.05)))
    page=lambda hi: lined('6a62a8',hi,7,'5a4f9a')
    # Layers of torn calendar leaves, hung like feathers.
    for row in range(9):
        y=2.35-.24*row; R=.42+.115*row+.02*row*row*.35; n=9+row
        for i in range(n):
            a=tau*(i+.5*(row%2))/n; u=Vector((cos(a),0,-sin(a))); t=Vector((-sin(a),0,-cos(a))); w=.62*R*tau/n; j=.05*sin(i*7.3+row*3.1)
            A=u*(R*.86)+Vector((0,y+.16,0)); C=u*(R*1.17+j)+Vector((0,y-.3+j,0))
            q=lambda v: tuple(v); hi=['b9b2ea','d9a8d8','a9c4ee','e8c79a'][(i*5+row*3)%4]; pv='hem' if row>5 else 'body'
            fold(m,pv,[(q(A-t*w),q(A+t*w),q(C+t*w*1.02)),(q(A-t*w),q(C+t*w*1.02),q(C-t*w*.96))],page(hi),.03)
            if (i+row)%3==0:
                p=(A.lerp(C,.42))+u*.075; s=Sketch(); s.box(tuple(p),(w*.8,.05,.025),(.0,a+pi/2,0)); m.add(pv,s,'e0445c',kind='paper')
    s=Sketch(); s.lathe([(0,.25),(1.25,.3),(.9,1.2),(.5,2.2),(.3,2.5),(0,2.5)],seg=40); m.add('body',s,'2a2350')
    # A deep hood. Something looks out of it, several times.
    s=Sketch(); s.lathe([(.5,2.3),(.62,2.5),(.64,2.85),(.5,3.2),(.2,3.42),(0,3.46),(0,3.36),(.16,3.32),(.42,3.12),(.54,2.82),(.52,2.52),(.42,2.36)],(0,0,-.02),(0,0,0),44); 
    m.add('head',s,lambda p,n: mix('5b5f8a','dfe3f6',max(0,min(1,.5+.5*n.y))),kind='cloth')
    s=Sketch(); s.ball((0,2.82,.16),(.98,.98,.98)); m.add('head',s,'140f2c',kind='gloss')
    for x,y,r in((-.2,2.92,.12),(.2,2.9,.12),(0,3.1,.065),(-.33,2.7,.06),(.32,2.68,.07),(.03,2.66,.05)): z=.16+sqrt_(.49**2-x*x-(y-2.82)**2); s=Sketch(); s.ball((x,y,z),(r*2,r*2.1,r*1.1)); m.add('head',s,'bfe6ff',glow=.9); s=Sketch(); s.ball((x,y-.01,z+r*.5),(r*.7,r*1.0,r*.3)); m.add('head',s,INKY,kind='gloss')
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
                q=lambda v: tuple(v); fold(m,'arm_'+k,[(q(A+d-w),q(A+d+w),q(A+d*1.35+e+w)),(q(A+d-w),q(A+d*1.35+e+w),q(A+d*1.35+e-w))],page(['b9b2ea','a9c4ee','d9a8d8'][(i+j)%3]),.024)
        for i in range(4): x=(i-1.5)*.14; s=Sketch(); s.limb([(1.46*s_+x*.6,1.24,.7,.07),(1.5*s_+x,1.04,.95,.055),(1.48*s_+x*1.1,.9,1.02,.02)],10); m.add('arm_'+k,s,'140f2c',kind='gloss')
    two(side); return m
def sqrt_(v): return math.sqrt(max(.001,v))

def fuse():
    # A birthday nobody came to, now with a short fuse.
    m=Model('fuse'); b=m.pivot; b('body','root',(0,.62,0)); b('flame','body',(.1,1.32,0)); two(lambda s,k: b('foot_'+k,'root',(.2*s,.2,.05)))
    s=Sketch(); s.ball((0,.64,0),(1.02,.98,1.02),seg=40); m.add('body',s,lambda p,n: mix('2a1c48','6b4a9a',.5+.5*n.y),kind='gloss')
    s=Sketch(); s.torus((0,.64,0),.515,.05,(0,0,.12)); m.add('body',s,BRASS()); s=Sketch(); s.lathe([(0,1.06),(.2,1.06),(.22,1.12),(.2,1.2),(0,1.2)],seg=28); m.add('body',s,BRASS())
    s=Sketch(); s.tube([(0,1.18,0,.045),(.02,1.26,0,.04),(.08,1.33,0,.034)],9); m.add('body',s,'e8d4b0',kind='cloth')
    s=Sketch(); s.lathe([(0,-.12),(.09,-.06),(.11,.03),(.05,.17),(0,.27)],(.1,1.42,0),(0,0,0),22); m.add('flame',s,lambda p,n: mix('ff7a2a','ffe27a',max(0,min(1,(p.y-1.3)*3))),glow=.95)
    for x in(-.18,.18):
        s=Sketch(); s.ball((x,.74,.42),(.27,.32,.2)); m.add('body',s,'fff6dc',kind='gloss'); s=Sketch(); s.ball((x*.8,.73,.52),(.11,.15,.06)); m.add('body',s,INKY,kind='gloss'); s=Sketch(); s.box((x,.95,.44),(.26,.06,.08),(-.4,0,-.4 if x<0 else .4)); m.add('body',s,BRASS(),bevel=.018)
    s=Sketch(); s.box((0,.48,.47),(.36,.13,.06)); m.add('body',s,INKY,bevel=.03)
    for i in range(5): s=Sketch(); s.box((-.13+.065*i,.48,.505),(.05,.1,.03)); m.add('body',s,'fff6dc',bevel=.012)
    two(lambda s_,k: m.add('foot_'+k,Sketch().ball((.22*s_,.09,.1),(.28,.19,.4)),BRASS())); return m

ALL={f.__name__:f for f in(overwinder,hushkeeper,rushhour,unfiled,fuse)}
if __name__=='__main__':
    shots=sys.argv[sys.argv.index('--shots')+1] if '--shots' in sys.argv else None
    for name in [a for a in sys.argv[1:] if a in ALL] or list(ALL):
        reset(); m=ALL[name](); m.bake(20,.6,skip=()); m.join()
        print(name,sum(len(p.vertices)-2 for o in bpy.data.objects if o.type=='MESH' for p in o.data.polygons),'triangles')
        export(os.path.join(OUT,('foe_%s.glb' if name=='fuse' else 'boss_%s.glb')%name),[m.root])
        k=.42 if name=='fuse' else 1
        if shots: lamp('SUN',(-6,9,7),3.4,'fff0d8',.12,(0,0,0)); lamp('AREA',(5,3,5),160,'ffb8d0',4); shoot(os.path.join(shots,'boss_%s.png'%name),(3.4*k,3.0*k,9.4*k),(0,1.75*k,0),52,(700,640),12)
