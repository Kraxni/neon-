"""Things the hours have left standing: python props.py [--shots folder]
Stone the colour of nothing in particular, and bronze that has stopped being
polished; the game washes both with the hour. A piece whose name ends in Dye is
painted nearly white and tinted there."""
import os, sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import lands
from lands import *
from math import atan
lands.L=dict(turf='c2bcc4',turf2='7d7684',path='bdb6bf',path2='857d8c',rock='655d70',rock2='2f2939',trim='463d50',leaf=['a8a49e','bdb6ae'],glow='ffd9a0')
L=lands.L
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../art/story')
DARK=lambda p,n: mix('1f1a28','463c54',clamp(.45+.5*n.y))
PALE=lambda p,n: mix('b9b3c0','ffffff',.5+.5*n.y)
EDGE=gilt('5a4e38','cbb888')
EMBER='ffb060'
made=[]
def piece(fn): made.append(fn); return fn
def S(): return Sketch()
def slat(m,p,size,paint,rot=(0,0,0),b=.03,**k): s=S(); s.box(p,size,rot); m.add('root',s,paint,bevel=b,**k)
def stone(m,s,seed=1,k=.02,b=.025): m.add('root',rough(s,seed,k),worn(seed,.55),bevel=b)
def mark(m,p,r,rot=(pi/2,0,0),kind=0,glow=.75,col=None):
    """The four signs: what is over, what returns, what is to come, what passes."""
    q=Matrix.Translation(p)@turn(rot); s=S(); at=lambda x,y: tuple(q@Vector((x*r,.0,y*r)))
    s.torus(p,r,r*.07,rot,28,5)
    if kind==0: s.tube([(*at(0,-.62),r*.07),(*at(.30,-.05),r*.07),(*at(0,.55),r*.07),(*at(-.30,-.05),r*.07),(*at(0,-.62),r*.07)],5)
    elif kind==1: [s.tube([(*at(-.6+1.2*i/8,.22*sin(i/8*tau)+dy),r*.06) for i in range(9)],5) for dy in(-.2,.2)]
    elif kind==2: s.tube([(*at(0,.6),r*.07),(*at(0,-.6),r*.07)],5); [s.tube([(*at(0,.1),r*.06),(*at(k*.4,-.3),r*.05)],5) for k in(-1,1)]
    else: s.tube([(*at(-.6+.1*i,.45*cos(i*.62)*(1-i/14)),r*.06) for i in range(12)],5)
    m.add('root',s,col or L['glow'],glow=glow,ao=0,kind='gloss')
def dialface(m,p,r,rot=(pi/2,0,0),hands=(),deep=.05,broken=False):
    s=S(); s.lathe([(0,0),(r*.98,0),(r,deep*.4),(r*.92,deep),(r*.86,deep*.55),(0,deep*.55)],p,rot,40); m.add('root',rough(s,3,.008),worn(4,.2,.3)); q=Matrix.Translation(p)@turn(rot); b=S()
    for i in range(12): a=tau*i/12; c=q@Vector((sin(a)*r*.74,deep*.62,-cos(a)*r*.74)); b.box(tuple(c),(r*.04,r*.03,r*(.20 if i%3==0 else .10)),(rot[0],rot[1],rot[2])) if False else b.ball(tuple(c),r*(.09 if i%3==0 else .05),seg=6)
    b.torus(p,r*1.0,r*.045,rot,40,6)
    for a,l in hands: b.tube([(*tuple(q@Vector((0,deep*.9,0))),r*.05),(*tuple(q@Vector((sin(a)*l*r,deep*.9,-cos(a)*l*r))),r*.02)],5)
    m.add('root',b,EDGE,kind='metal')

# ---- Doors, gates, lights ----------------------------------------------------
@piece
def Door(m):
    """One of seven. It has been leaned on a great deal."""
    s=S()
    for x in(-1,1):
        s.box((x*1.16,.16,0),(.62,.34,.74)); [s.box((x*1.16,.33+.62*(i+.5),0),(.46,.60,.52),(0,.03*sin(i*3+x),0)) for i in range(4)]; s.box((x*1.16,2.9,0),(.62,.2,.68))
    for i in range(7): a=pi*(i+.5)/7; s.box((cos(a)*1.16,3.05+sin(a)*1.0,0),(.44,.56,.54),(0,0,a+ (pi/2 if False else 0)))
    s.box((0,.05,.3),(2.5,.12,1.2)); stone(m,s,5,.03,.03); q=S(); q.plate([(cos(pi*i/16)*.96,sin(pi*i/16)*.86) for i in range(17)],.16,(0,3.02,0)); stone(m,q,7,.01,.02); dialface(m,(0,3.72,.1),.44,(pi/2,0,0),(),.06)
@piece
def DoorDye(m):
    s=S()
    for i in range(5): s.box((-.70+.35*i,1.54,0),(.335,2.86,.10))
    m.add('root',s,lambda p,n: mix('6e6878','cfc8d6',clamp(.45+.5*nz((p.x*5,p.y*.4,p.z*5),2.2,3))),bevel=.015,kind='stone'); b=S(); [b.box((0,y,.055),(1.74,.09,.03)) for y in(.42,1.54,2.66)]; m.add('root',b,DARK,kind='metal')
@piece
def DoorKnob(m):
    s=S(); s.torus((.60,1.45,.12),.13,.024,(pi/2-.2,0,0),20,7); s.ball((.60,1.58,.09),.07,seg=8); m.add('root',s,EDGE,kind='metal')
    for y in(.55,2.45): c=S(); c.box((-.84,y,.09),(.12,.3,.05)); m.add('root',c,DARK,bevel=.01,kind='metal')
@piece
def GateFoot(m):
    """The way out of an hour: a ring standing in two hands of stone."""
    s=S(); s.lathe([(1.7,0),(1.72,.1),(1.5,.16),(1.48,.26),(1.2,.30),(0,.30)],seg=36,squash=.5)
    for x in(-1,1): s.box((x*1.22,.55,0),(.46,.9,.62),(0,0,-x*.16)); s.box((x*1.36,.98,0),(.34,.5,.48),(0,0,-x*.42))
    stone(m,s,4,.03,.04)
@piece
def Gate(m):
    s=S(); n=20
    for i in range(n): a=tau*(i+.5)/n; s.box((sin(a)*1.38,cos(a)*1.38,0),(tau*1.38/n*.96,.34,.32),(0,0,-a))
    stone(m,s,6,.018,.02); b=S(); b.torus((0,0,0),1.18,.035,(pi/2,0,0),48,7); [b.box((sin(tau*i/12)*1.42,cos(tau*i/12)*1.42,.17),(.05,.26 if i%3==0 else .13,.03),(0,0,-tau*i/12)) for i in range(12)]; m.add('root',b,EDGE,kind='metal')
@piece
def LampPost(m):
    s=S(); s.lathe([(.5,0),(.5,.1),(.36,.18),(.30,.24),(.16,.42),(.13,.75),(.16,.92),(.34,1.02),(.40,1.08),(.36,1.12),(0,1.12)],seg=8); stone(m,s,3,.012,.012); b=S()
    for i in range(4): a=tau*i/4+pi/4; b.tube([(cos(a)*.33,1.1,sin(a)*.33,.024),(cos(a)*.36,1.55,sin(a)*.36,.02),(cos(a)*.28,1.96,sin(a)*.28,.022)],6)
    b.lathe([(.44,1.94),(.40,2.0),(.16,2.2),(.05,2.28),(.07,2.36),(0,2.4)],seg=8); m.add('root',b,brass(),kind='metal')
@piece
def Glass(m):
    s=S(); s.lathe([(0,-.38),(.16,-.36),(.2,-.24),(.14,-.12),(.03,-.02),(0,.0)],seg=9); m.add('root',s,'8d8698',kind='skin'); q=S(); q.lathe([(.012,-.02),(.012,.1),(0,.1)],seg=5); m.add('root',q,'1d1824')
@piece
def GlassLit(m):
    s=S(); s.lathe([(0,-.1),(.10,-.04),(.15,.06),(.12,.18),(.05,.30),(0,.40)],seg=10); m.add('root',s,'ffc878',glow=.98,ao=0,kind='gloss')
# ---- Things that are read ------------------------------------------------------
@piece
def Envelope(m):
    """Folded once, sealed twice."""
    s=S(); s.box((0,0,0),(.86,.56,.035)); m.add('root',s,lambda p,n: mix('a8957c','e6d8be',clamp(.55+.5*nz((p.x,p.y,p.z),4,2))),bevel=.012,kind='paper',glow=.10); f=S(); f.plate([(-.425,.27),(.425,.27),(.03,-.04),(-.03,-.04)],.02,(0,.0,.026)); f.tube([(-.42,-.26,.021,.006),(-.08,.02,.021,.006)],4); f.tube([(.42,-.26,.021,.006),(.08,.02,.021,.006)],4); m.add('root',f,'c9b797',kind='paper',glow=.06)
    w=S(); w.lathe([(.11,0),(.12,.02),(.085,.045),(.075,.03),(0,.03)],(0,-.0,.038),(pi/2,0,0),14,wave=lambda a,y:1+.08*sin(a*5+1)); m.add('root',w,'5a1c26',kind='gloss'); c=S(); c.box((0,.0,.082),(.09,.014,.01)); c.box((0,-.0,.082),(.014,.09,.01),(0,0,.3)); m.add('root',c,'8d3a40')
@piece
def Stele(m):
    """Somebody wrote it down where it could not be lost, and then lost the wall."""
    s=S(); s.box((0,.12,0),(1.3,.26,.72)); s.box((0,.30,0),(1.1,.14,.56)); out=[(-.46,0),(-.43,1.35),(-.34,1.58),(-.12,1.70),(.10,1.66),(.30,1.50),(.42,1.28),(.46,0)]; s.plate(out,.24,(0,.34,0)); stone(m,s,8,.03,.03); p=S(); p.plate([(-.33,.0),(-.32,.92),(.31,.90),(.33,.0)],.02,(0,.58,.125)); m.add('root',p,lambda q,n: mix('3a3344','5a5266',.5+.5*nz((q.x,q.y,q.z),5)),kind='stone'); g=S(); rr=random.Random(4)
    for i in range(6):
        x=-.25
        while x<.24: w=.03+.09*rr.random(); g.box((x+w/2,1.38-.135*i,.139),(w,.026,.008)); x+=w+.028
    m.add('root',g,'d8c49a',glow=.38,ao=0); mark(m,(0,1.72,.13),.1,(pi/2,0,0),1,.5,'d8c49a')
@piece
def Lectern(m):
    s=S(); s.box((0,.08,0),(1.06,.18,.9)); s.lathe([(.32,.17),(.2,.3),(.16,.85),(.3,1.0)],seg=8); s.box((0,1.12,.02),(1.0,.12,.72),(.42,0,0)); stone(m,s,5,.02,.02); p=S(); [p.box((x*.225,1.225,.03),(.42,.03,.56),(.42,0,-x*.07)) for x in(-1,1)]; m.add('root',p,lambda q,n: mix('a8957c','e6d8be',clamp(.6+.5*nz((q.x,q.y,q.z),4))),kind='paper',bevel=.008)
@piece
def Board(m):
    """A wall of tally marks. Four strokes, and one across. Then again."""
    s=S(); out=[(-1.8,0),(-1.78,2.1),(-1.45,2.75),(-.7,3.2),(.2,3.32),(1.1,3.0),(1.62,2.45),(1.82,1.7),(1.85,0)]; s.plate(out,.42,(0,.1,0)); s.box((0,.12,0),(4.0,.26,1.0)); stone(m,s,7,.05,.05); g=S(); rr=random.Random(9)
    for r in range(7):
        y=2.75-.33*r; w=1.05 if r==0 else (1.45 if r==1 else 1.62); x=-w+.05
        while x<w-.3:
            for k in range(5 if rr.random()<.9 else 3):
                if k<4: g.box((x+k*.06,y,.222),(.016,.2+.03*rr.random(),.012),(0,0,.08*(rr.random()-.5)))
                else: g.box((x+.09,y,.226),(.30,.016,.012),(0,0,.5))
            x+=.36
    m.add('root',g,'e0cba0',glow=.32,ao=0)
@piece
def Counter(m):
    """An offering stone. Nobody attends it. The price is always right."""
    s=S(); s.box((0,.12,0),(3.0,.26,1.2)); s.box((0,.52,0),(2.5,.58,.86)); s.box((0,.9,0),(2.8,.2,1.06)); stone(m,s,6,.03,.04); veil(m,1.5,31,'kneel'); q=m.parts[-1]['o']; q.data.transform(TO@Matrix.Translation((0,1.0,.12))@turn((0,pi,0))@TO.inverted())
    wax(m,[(-1.1,1.0,-.2,.3,.07),(-.92,1.0,.1,.18,.05),(1.12,1.0,-.05,.36,.07),(.9,1.0,-.3,.16,.05),(1.0,1.0,.28,.22,.055)],5,.8); b=S(); b.lathe([(.20,0),(.3,.08),(.33,.16),(.28,.13),(.1,.05),(0,.05)],(0,1.0,-.34),seg=20); m.add('root',b,brass(),kind='metal')
# ---- The hub --------------------------------------------------------------------
@piece
def Tower(m):
    """What the bell used to hang in."""
    s=S(); s.lathe([(1.0,0),(1.0,.18),(.86,.24),(.84,.40),(0,.40)],seg=8)
    for i in range(4): a=tau*i/4+pi/4; [s.box((cos(a)*(.72-.03*k),.4+.42*(k+.5),sin(a)*(.72-.03*k)),(.26,.41,.26),(0,-a+.03*k,0)) for k in range(6)]
    s.lathe([(.86,2.9),(.92,2.98),(.92,3.14),(.7,3.2),(0,3.2)],seg=8); stone(m,s,4,.025,.03); r=S(); r.tube([(0,2.95,0,.03),(.02,1.6,.02,.028),(-.03,.9,.0,.03),(.03,.62,.03,.034)],6); m.add('root',r,'a8906c',kind='cloth')
@piece
def TowerHead(m):
    """A bell with nothing in it."""
    bell(m,(0,-.86,0),1.02); s=S(); s.torus((0,1.12,0),.2,.05,(pi/2,0,0),20,7); m.add('root',s,DARK,kind='metal')
# ---- Working parts ---------------------------------------------------------------
@piece
def Barrel(m):
    """A bell the wrong way up. Whatever is put in it is somewhere else."""
    s=S(); s.lathe([(0,-.68),(.16,-.68),(.2,-.6),(.42,-.52),(.56,-.2),(.6,.4),(.66,.9),(.74,1.28),(.75,1.38),(.68,1.4),(.6,1.0),(.5,.2),(.3,-.2),(0,-.24)],seg=36); m.add('root',s,brass(),kind='metal'); b=S(); [b.torus((0,y,0),r,.03,seg=36,sides=6) for y,r in((1.3,.75),(.9,.67),(-.1,.59))]; m.add('root',b,EDGE,kind='metal'); g=S(); g.lathe([(.5,.35),(0,.4)],seg=24); m.add('root',g,'cfe6ff',glow=.7,ao=0)
@piece
def Wheel(m):
    s=S(); s.torus((0,0,0),.46,.07,(0,0,pi/2),22,7); [s.tube([(0,0,0,.04),(0,cos(tau*k/6)*.44,sin(tau*k/6)*.44,.032)],5) for k in range(6)]; s.ball((0,0,0),(.24,.22,.22),seg=10); m.add('root',s,brass(),kind='metal')
@piece
def BellPost(m):
    gallows(m,1.12,1.98,.12,4)
@piece
def BellDye(m):
    s=S(); r=.5; s.lathe([(r*.9,-.52),(r*1.0,-.48),(r*.96,-.38),(r*.76,-.12),(r*.62,.18),(r*.52,.36),(r*.3,.46),(0,.48)],seg=30); s.lathe([(r*.9,-.52),(r*.6,-.2),(0,.3)],seg=24); s.torus((0,.54,0),.08,.026,(pi/2,0,0),14,6); [s.torus((0,y,0),k,.018,seg=30,sides=5) for y,k in((-.36,.485),(.14,.325))]; s.ball((0,-.5,0),.16,seg=10); m.add('root',s,PALE,kind='metal')
@piece
def Claw(m):
    """A hand held out from underneath, for something that would not stay put."""
    s=Clay(.05); s.ball((0,-1.0,0),(.34,.3,.34)); s.limb([(0,-1.2,0,.11),(0,-1.02,0,.13)])
    for i in range(4): a=tau*i/4+pi/4; s.limb([(cos(a)*.10,-.96,sin(a)*.10,.075),(cos(a)*.42,-.78,sin(a)*.42,.065),(cos(a)*.50,-.45,sin(a)*.50,.05),(cos(a)*.40,-.18,sin(a)*.40,.03)])
    m.form('root',s,None,.018,900,worn(3,.5),0,'stone',1.0,even=2)
@piece
def GemDye(m):
    s=S(); ringed=[(0,-.66),(.34,-.12),(.38,.1),(.2,.52),(0,.78)]; s.lathe(ringed,seg=6); m.add('root',s,PALE,kind='gloss',flat=True)
    for x,z,h,t in((.33,.1,.4,-.4),(-.3,.16,.34,.42),(.02,-.3,.3,.1)): q=S(); q.lathe([(0,-.3),(.12,-.05),(.09,h*.5),(0,h)],(x,-.2,z),(0,0,t),5); m.add('root',q,PALE,kind='gloss',flat=True)
@piece
def Hub(m):
    s=S(); s.lathe([(.56,-.5),(.58,-.36),(.44,-.28),(.36,.0),(.42,.08),(.36,.16),(0,.2)],seg=16); stone(m,s,5,.012,.012); b=S(); b.lathe([(.26,.16),(.22,.24),(0,.28)],seg=18); m.add('root',b,EDGE,kind='metal')
@piece
def Hand(m):
    s=S(); o=[(0,.05),(.42,.038),(.52,.034),(.60,.115),(.68,.05),(.72,.03),(.88,.024),(.93,.06),(1.0,0)]; s.plate(o+[(x,-y) for x,y in o[-2::-1]],.10,(0,0,0),(-pi/2,0,0)); m.add('root',s,brass(),bevel=.012,kind='metal'); r=S(); r.torus((.615,.055,0),.06,.012,(0,0,0),14,5); m.add('root',r,EDGE,kind='metal')
@piece
def Burner(m):
    s=S(); s.lathe([(1.02,0),(1.03,.12),(.92,.2),(.84,.2),(.8,.08),(0,.08)],seg=12); stone(m,s,4,.02,.02); b=S()
    for i in range(5): z=-.6+.3*i; w=math.sqrt(max(0,.84**2-z*z)); b.box((0,.17,z),(w*2,.05,.07))
    m.add('root',b,DARK,kind='metal'); g=S(); [g.ball((cos(i*2.4)*.13*(i%6),.1,sin(i*2.4)*.13*(i%6)),(.2,.09,.17),(0,i,0),6) for i in range(16)]; m.add('root',g,lambda p,n: mix('2a1a20','ff7a34',clamp(nz((p.x,p.y,p.z),6)*1.8+.2)),glow=lambda p,n:.8*clamp(nz((p.x,p.y,p.z),6)*1.8+.1),flat=True)
@piece
def Stand(m):
    s=S(); s.box((0,.07,0),(1.0,.14,1.0)); s.lathe([(.42,.14),(.34,.22),(.30,.56),(.42,.68),(.46,.72),(.46,.78),(0,.78)],seg=8,rot=(0,pi/8,0)); stone(m,s,3,.018,.02)
@piece
def Mirror(m):
    s=S(); s.lathe([(0,-.02),(.62,-.02),(.64,0),(.62,.02),(0,.02)],(0,.1,0),(pi/2,0,0),32); m.add('root',s,'cfe0ea',kind='gloss',glow=.18); b=S(); b.torus((0,.1,0),.68,.06,(pi/2,0,0),40,8); b.lathe([(.22,-.95),(.2,-.86),(.07,-.78),(.06,-.58)],seg=10); [b.box((sin(tau*i/12)*.70,.1+cos(tau*i/12)*.70,.05),(.03,.10,.03),(0,0,-tau*i/12)) for i in range(12)]; m.add('root',b,brass(),kind='metal')
@piece
def Projector(m):
    """A lamp that has been told to look in one direction."""
    s=S(); s.lathe([(.24,.92),(.1,1.0),(.09,1.08)],seg=10); s.ball((-.08,1.32,0),(.56,.56,.5),seg=14); s.lathe([(.12,0),(.17,.1),(.24,.42),(.27,.44),(.2,.36),(0,.2)],(.14,1.32,0),(0,0,-pi/2),16); s.lathe([(.12,1.56),(.09,1.66),(.13,1.72),(0,1.78)],(-.08,0,0),seg=10); m.add('root',s,brass(),kind='metal'); g=S(); g.ball((.42,1.32,0),(.08,.36,.36),seg=12); m.add('root',g,'ffe2a0',glow=.95,ao=0)
@piece
def Plate(m):
    s=S(); s.lathe([(.68,0),(.68,.05),(.6,.08),(0,.08)],seg=28); stone(m,s,3,.008,.008); b=S(); b.torus((0,.085,0),.5,.022,seg=30,sides=5); m.add('root',b,EDGE,kind='metal'); mark(m,(0,.095,0),.24,(0,0,0),1,.6)
@piece
def Pole(m):
    s=S(); s.lathe([(.2,0),(.2,.08),(.12,.16),(.07,.24)],seg=8); stone(m,s,2,.008,.01); b=S(); b.tube([(0,.2,0,.045),(0,2.6,0,.035)],8); b.lathe([(.035,2.5),(.075,2.56),(.03,2.62),(0,2.74)],seg=8); b.tube([(-.05,2.36,0,.028),(1.02,2.36,0,.022)],6); m.add('root',b,brass(),kind='metal')
@piece
def FlagDye(m):
    cloth(m,.1,.92,1.0,2.35,0,5,('77707f','f4eff4'),.38,.10)
@piece
def Pouffe(m):
    """A drum. Something large used to keep time on it."""
    s=S(); s.lathe([(.86,.02),(.9,.1),(.80,.34),(.84,.48),(.9,.54)],seg=30); m.add('root',s,lambda p,n: mix(L['rock2'],L['trim'],clamp(.5+.6*nz((p.x*3,p.y*.4,p.z*3),2))),kind='stone'); k=S(); k.lathe([(.88,.52),(.86,.6),(.6,.64),(0,.66)],seg=30); m.add('root',k,lambda p,n: mix('8a7c70','d8ccb8',clamp(1.1-math.hypot(p.x,p.z))),kind='skin'); b=S(); b.torus((0,.54,0),.90,.03,seg=36,sides=6); b.torus((0,.1,0),.90,.03,seg=36,sides=6); [b.tube([(cos(tau*i/12)*.9,.1,sin(tau*i/12)*.9,.014),(cos(tau*(i+.5)/12)*.9,.54,sin(tau*(i+.5)/12)*.9,.014),(cos(tau*(i+1)/12)*.9,.1,sin(tau*(i+1)/12)*.9,.014)],4) for i in range(12)]; m.add('root',b,brass(),kind='metal'); mark(m,(0,.655,0),.42,(0,0,0),3,.6)
@piece
def Crate(m):
    s=S(); s.box((0,.59,0),(1.08,1.06,1.08)); stone(m,s,6,.03,.05); b=S(); [b.box((0,y,0),(1.14,.09,1.14)) for y in(.22,.96)]; m.add('root',b,brass(),bevel=.015,kind='metal'); [mark(m,(0,.59,z),.27,(pi/2 if z>0 else -pi/2,0,0),2,.45) for z in(-.555,.555)]
@piece
def Trunk(m):
    s=S(); s.box((0,.62,0),(1.34,1.1,1.34)); s.box((0,.1,0),(1.44,.12,1.44)); s.box((0,1.16,0),(1.42,.1,1.42)); stone(m,s,7,.025,.04); [mark(m,p,.34,r,0,.5) for p,r in(((0,.62,.685),(pi/2,0,0)),((0,.62,-.685),(-pi/2,0,0)),((.685,.62,0),(pi/2,pi/2,0)),((-.685,.62,0),(pi/2,-pi/2,0)))]; b=S(); [b.box((x*.66,.62,z*.66),(.1,1.0,.1)) for x in(-1,1) for z in(-1,1)]; m.add('root',b,brass(),bevel=.015,kind='metal')
@piece
def WallDye(m):
    s=S(); [s.box(((i-.5)*.51,.22+.40*j,(k-.5)*.51),(.5,.39,.5)) for i in range(2) for j in range(2) for k in range(2)]; m.add('root',rough(s,5,.02),lambda p,n: mix('847c8c','d6d0da',clamp(.4+.35*n.y+.4*nz((p.x,p.y,p.z),2.4))),bevel=.03,kind='stone')
@piece
def Tile(m):
    s=S(); s.box((0,0,0),(.98,.07,.98)); m.add('root',s,lambda p,n: mix('a49cac','ffffff',clamp(.55+.5*nz((p.x,p.y,p.z),1.8,3))),bevel=.02,kind='stone')
@piece
def Shelf(m):
    """A standing stone, tired of it."""
    s=S(); out=[(-1.22,0),(-1.16,2.3),(-.9,2.95),(-.2,3.25),(.6,3.1),(1.08,2.55),(1.2,0)]; s.plate(out,.62,(0,0,0),(0,pi/2,0)); stone(m,s,9,.07,.05); g=S(); rr=random.Random(3)
    for sx in(-1,1):
        for i in range(5): [g.box((sx*.335,2.5-.4*i,-.7+.35*j+.1*rr.random()),(.012,.03+.16*(rr.random()<.4),.05+.18*rr.random())) for j in range(5)]
    m.add('root',g,'d8c49a',glow=.4,ao=0)
# ---- One thing for each of the four, set down in one hour and found in another ----
@piece
def Brazier(m):
    bowl(m,(0,0,0),.72,1.1,None,3); s=S(); [s.ball((cos(i*2.4)*.13*(i%5),1.02,sin(i*2.4)*.13*(i%5)),(.24,.13,.2),(0,i,0),7) for i in range(12)]; m.add('root',s,'241d28',flat=True); mark(m,(0,.62,.42),.12,(pi/2,0,0),0,.4)
@piece
def Basin(m):
    s=S(); s.lathe([(1.25,0),(1.28,.2),(1.18,.46),(1.02,.46),(.95,.18),(0,.14)],seg=30); stone(m,s,4,.03,.03); [mark(m,(sin(a)*1.22,.27,cos(a)*1.22),.12,(pi/2,a,0),1,.4) for a in(0,tau/3,2*tau/3)]
@piece
def Plot(m):
    s=S(); [s.box((sin(a)*.86,.13,cos(a)*.86),(.44,.3,.24),(0,a,0)) for a in[tau*i/11 for i in range(11)]]; stone(m,s,5,.03,.03); q=S(); q.lathe([(.84,.08),(.5,.2),(0,.24)],seg=24); m.add('root',rough(q,3,.03,5),lambda p,n: mix('2a2024','54423e',clamp(.5+nz((p.x,p.y,p.z),5))),kind='matte')
@piece
def Vane(m):
    s=S(); s.lathe([(.46,0),(.46,.14),(.2,.26),(.1,.34)],seg=8); stone(m,s,3,.014,.015); b=S(); b.tube([(0,.3,0,.05),(0,2.2,0,.035)],7); b.torus((0,1.3,0),.34,.02,(0,0,0),24,5); [b.tube([(0,1.3,0,.018),(cos(tau*i/4)*.42,1.3,sin(tau*i/4)*.42,.012)],5) for i in range(4)]; m.add('root',b,brass(),kind='metal')
@piece
def VaneTop(m):
    s=S(); s.tube([(-.62,0,0,.02),(.62,0,0,.02)],6); s.plate([(.9,0),(.6,.16),(.6,-.16)],.03); s.plate([(-.46,0),(-.88,.3),(-.74,0),(-.88,-.3)],.03); s.ball((0,.1,0),.12,seg=8); m.add('root',s,EDGE,kind='metal')
@piece
def Bird(m):
    """Folded from a page."""
    s=S(); f=lambda *q: s.sheet([[q[0],q[1]],[q[2],q[2]]])
    for x in(-1,1): f((0,.02,-.12),(0,.02,.14),(x*.42,.20,.02)); f((0,.02,-.12),(x*.42,.20,.02),(0,-.06,.0))
    f((0,.02,.14),(0,-.06,.0),(0,.16,.36)); f((0,.02,-.12),(0,-.06,0),(0,.10,-.38)); f((0,.16,.36),(.02,.14,.34),(0,.08,.46)); m.add('root',s,'f2e8d2',glow=.35,ao=0,kind='paper')
@piece
def Rope(m):
    """It goes up. Seven metres of it, and the end worn smooth by hands."""
    s=S(); s.tube([(0,7.0,0,.045),(0,3.0,0,.045),(.015,1.0,0,.045),(0,.62,0,.05)],7); s.ball((0,.54,0),(.2,.24,.2),seg=10); s.lathe([(.05,.44),(.09,.3),(.06,.1),(.02,.06)],seg=9,wave=lambda a,y:1+.2*sin(a*5)); m.add('root',s,lambda p,n: mix('6a5540','c9b08a',clamp(.5+.5*sin(p.y*34+math.atan2(p.z,p.x)))),kind='cloth')
@piece
def Clapper(m):
    s=S(); s.torus((0,1.9,0),.12,.035,(pi/2,0,0),16,6); s.lathe([(.05,1.8),(.06,1.0),(.11,.6),(.26,.36),(.3,.18),(.22,.04),(.1,-.06),(0,-.08)],seg=18); m.add('root',s,brass(),kind='metal')

@piece
def Needle(m):
    """A minute, on its way down, point first."""
    s=S(); s.plate([(-.045,.62),(.045,.62),(.05,.10),(.17,-.02),(.15,-.16),(.06,-.30),(0,-.86),(-.06,-.30),(-.15,-.16),(-.17,-.02),(-.05,.10)],.05); m.add('root',s,EDGE,bevel=.014,kind='metal')
    s=S(); s.torus((0,.76,0),.13,.030,(pi/2,0,0),20,7); s.torus((0,-.09,0),.115,.020,(pi/2,0,0),20,6); m.add('root',s,brass(),kind='metal')
    for z in(-1,1): s=S(); s.tube([(0,.54,.034*z,.010),(0,.10,.034*z,.012)],6); s.tube([(0,-.24,.034*z,.020),(0,-.50,.032*z,.017),(0,-.84,.010*z,.004)],6); m.add('root',s,'ff4458',glow=.95,ao=0)
@piece
def Splash(m):
    """What a spiller throws: a fistful of ink that has not decided on a shape."""
    c=Clay(.16); c.ball((0,0,0),(.40,.36,.40)); c.ball((.16,.13,-.14),(.25,.23,.25)); c.ball((-.18,-.05,-.12),(.23,.22,.24)); c.ball((.03,.05,-.40),(.17,.16,.22)); c.ball((-.04,.10,-.66),(.09,.09,.12))
    m.add('root',c,lambda p,n: mix('0a0c1c','3a4a96',clamp(n.y*.7+.1)**2),kind='gloss',step=.03,tris=700); s=S(); s.ball((.26,.34,-.52),.045,seg=8); s.ball((-.22,.20,-.62),.06,seg=8); s.ball((.08,-.10,-.88),.04,seg=8); m.add('root',s,'10142c',kind='gloss')

if __name__=='__main__':
    reset(); objs=[]; only=[a for a in sys.argv[1:] if a in[f.__name__ for f in made]]
    for fn in made:
        if only and fn.__name__ not in only: continue
        m=Model(fn.__name__); fn(m); m.bake(16,.55); m.join(); o=[c for c in bpy.data.objects if c.parent==m.root and c.type=='MESH'][0]
        o.parent=None; bpy.data.objects.remove(m.root); o.name=fn.__name__; o.data.name='prop_'+o.name; objs.append(o)
    print('props',{o.name:sum(len(p.vertices)-2 for p in o.data.polygons) for o in objs})
    if not only: export(os.path.join(OUT,'props.glb'),objs)
