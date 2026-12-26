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
    s.torus(p,r,r*.055,rot,64,10)
    if kind==0: s.tube([(*at(0,-.62),r*.07),(*at(.30,-.05),r*.07),(*at(0,.55),r*.07),(*at(-.30,-.05),r*.07),(*at(0,-.62),r*.07)],8)
    elif kind==1: [s.tube([(*at(-.6+1.2*i/8,.22*sin(i/8*tau)+dy),r*.06) for i in range(9)],8) for dy in(-.2,.2)]
    elif kind==2: s.tube([(*at(0,.6),r*.07),(*at(0,-.6),r*.05)],8); [s.tube([(*at(0,.1),r*.06),(*at(k*.4,-.3),r*.03)],8) for k in(-1,1)]
    else: s.tube([(*at(-.6+.1*i,.45*cos(i*.62)*(1-i/14)),r*.06) for i in range(12)],8)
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
    m.add('root',b,DARK,kind='metal'); g=S(); [g.ball((cos(i*2.4)*.13*(i%6),.1,sin(i*2.4)*.13*(i%6)),(.2,.09,.17),(0,i,0),10) for i in range(16)]; m.add('root',g,lambda p,n: mix('2a1a20','ff7a34',clamp(nz((p.x,p.y,p.z),6)*1.8+.2)),glow=lambda p,n:.8*clamp(nz((p.x,p.y,p.z),6)*1.8+.1))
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
# Jars that seconds were kept in. Every one has been broken before and mended with gold.
def glaze(lo,hi,band,at=.52):
    # Poured from the top: it runs, stops unevenly, and leaves the clay bare below.
    def paint(p,n):
        a=math.atan2(p.x,p.z); run=.17+.035*sin(a*3+at*9)+.022*sin(a*7+1.3)
        c=mix(lo,hi,clamp(.30+.40*n.y+.45*nz((p.x*2.2,p.y*2.2,p.z*2.2),1.6))); c=mix(band,c,clamp(abs(p.y-at)*26-.5))
        return mix('94775f',c,clamp((p.y-run)*40))
    return paint
def veins(m,rows,seed,n=4):
    import random; rnd_=random.Random(seed); s=S(); ys=[y for _,y in rows]; lo,hi=min(ys)+.06,max(ys)*.80
    def at(a,y):
        for(r0,y0),(r1,y1) in zip(rows,rows[1:]):
            if min(y0,y1)<=y<=max(y0,y1) and y1!=y0: r=r0+(r1-r0)*(y-y0)/(y1-y0); return(sin(a)*(r+.002),y,cos(a)*(r+.002))
        return(sin(a)*.2,y,cos(a)*.2)
    for i in range(n):
        a=tau*i/n+rnd_.uniform(-.3,.3); y=lo; P=[]
        while y<hi: P.append((*at(a,y),.011*(1-.45*(y-lo)/(hi-lo)))); a+=rnd_.uniform(-.22,.22); y+=rnd_.uniform(.05,.10)
        s.tube(P,5)
        if len(P)>4:
            k=len(P)//2; b=a; y=P[k][1]; a=math.atan2(P[k][0],P[k][2]); Q=[P[k][:3]+(.009,)]; way=rnd_.choice((-1,1))
            for _ in range(4): a+=way*rnd_.uniform(.10,.22); y+=rnd_.uniform(-.02,.06); Q.append((*at(a,min(hi,y)),.006))
            s.tube(Q,5)
    m.add('root',s,'e8b45c',glow=.42,ao=0,kind='metal')
def round_(rows,k=6):
    import numpy as np
    P=np.array([rows[0],*rows,rows[-1]],float); out=[]
    for a,b,c,d in zip(P,P[1:],P[2:],P[3:]):
        for i in range(k): u=i/k; out.append(tuple(.5*((2*b)+(c-a)*u+(2*a-5*b+4*c-d)*u*u+(3*b-a-3*c+d)*u**3)))
    return [(float(max(.01,r)),float(y)) for r,y in out]+[rows[-1]]
def jar(m,rows,inside,lo,hi,band,seed):
    R=round_(rows); s=S(); s.lathe([(0,rows[0][1])]+R+inside,seg=44); m.add('root',s,glaze(lo,hi,band,rows[3][1]+.10),kind='gloss'); veins(m,R,seed)
    r,y=inside[-1]; g=S(); g.ball((0,y+.02,0),(max(.05,inside[-2][0]*.9),.03,max(.05,inside[-2][0]*.9)),seg=16); m.add('root',g,'ffe0a0',glow=.8,ao=0)
@piece
def Urn0(m):
    """Tall, for a long afternoon."""
    jar(m,[(.15,0),(.20,.05),(.31,.30),(.35,.52),(.30,.74),(.17,.88),(.14,.96),(.21,1.05)],[(.18,1.05),(.115,.95),(.12,.88),(0,.86)],'473f78','8a7fc8','d8bd84',3); b=S(); b.torus((0,1.05,0),.20,.018,seg=36,sides=7); b.torus((0,.885,0),.168,.016,seg=36,sides=7); [b.tube([(k*.16,.94,0,.022),(k*.30,.96,0,.024),(k*.36,.84,0,.022),(k*.30,.72,0,.02)],7) for k in(-1,1)]; m.add('root',b,EDGE,kind='metal')
@piece
def Urn1(m):
    """Squat, with a lid tied down."""
    jar(m,[(.24,0),(.30,.05),(.42,.24),(.43,.42),(.33,.58),(.25,.63)],[(.22,.62),(.20,.56),(0,.55)],'2f5e60','78b4ab','d8bd84',8); c=S(); c.lathe([(.27,.60),(.285,.64),(.25,.69),(.12,.735),(0,.745)],seg=40,wave=lambda a,y: 1+.03*sin(a*9)); m.add('root',c,lambda p,n: mix('6e6358','b0a289',clamp(.5+.5*n.y)),kind='cloth'); b=S(); b.torus((0,.625,0),.275,.016,seg=36,sides=7); b.ball((0,.765,0),(.045,.04,.045),seg=12); m.add('root',b,EDGE,kind='metal')
@piece
def Urn2(m):
    """Two bulbs and a waist: nobody has turned it over."""
    R=round_([(.20,.08),(.285,.17),(.285,.30),(.17,.44),(.045,.54),(.17,.64),(.285,.78),(.285,.91),(.20,1.0)]); s=S(); s.lathe([(0,.07)]+R+[(0,1.01)],seg=40); m.add('root',s,lambda p,n: mix('566f93','b4cce4',clamp(.35+.45*n.y+.25*n.x)),kind='gloss'); g=S(); g.ball((0,.20,0),(.235,.11,.235),seg=20); m.add('root',g,'ffd58a',glow=.7,ao=0); veins(m,R,5,3)
    for y in(.03,1.05): d=S(); d.lathe([(0,y-.035),(.31,y-.035),(.34,y),(.31,y+.035),(0,y+.035)],seg=36); m.add('root',d,brass(),kind='metal')
    b=S(); [b.tube([(cos(tau*i/3)*.30,.03,sin(tau*i/3)*.30,.022),(cos(tau*i/3)*.325,.54,sin(tau*i/3)*.325,.028),(cos(tau*i/3)*.30,1.05,sin(tau*i/3)*.30,.022)],8) for i in range(3)]; m.add('root',b,EDGE,kind='metal')
@piece
def Rubble(m):
    """What jumps out of a floor that has been struck."""
    s=S(); s.box((0,.0,0),(.62,.20,.62)); stone(m,s,9,.05,.03)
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
def Perch(m):
    """A mounting block by the bell, worn hollow by whoever waits there. Top at nought."""
    s=S(); s.box((0,-.245,0),(1.60,.20,.80)); s.box((0,-.085,0),(1.88,.17,1.04))
    bmesh.ops.subdivide_edges(s.bm,edges=[e for e in s.bm.edges if e.calc_length()>.5],cuts=9,use_grid_fill=True)
    for v in s.bm.verts:
        if v.co.z>-.02: v.co.z-=.028*max(0,1-(v.co.x/.62)**2)*max(0,1-(v.co.y/.5)**2)
    stone(m,s,12,.018,.035)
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
    bowl(m,(0,0,0),.72,1.1,None,3); s=S(); [s.ball((cos(i*2.4)*.13*(i%5),1.02,sin(i*2.4)*.13*(i%5)),(.24,.13,.2),(0,i,0),12) for i in range(12)]; m.add('root',s,'241d28'); mark(m,(0,.62,.42),.12,(pi/2,0,0),0,.4)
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
@piece
def Thistle(m):
    """One seed, on its way somewhere else. It would carry you if you let it."""
    s=S(); s.lathe([(0,-.10),(.07,.0),(.12,.16),(.10,.34),(.045,.50),(.03,.56)],seg=10,wave=lambda a,y:1+.10*sin(a*7)); m.add('root',s,lambda p,n: mix('2a2024','8a6f52',clamp(p.y*1.5+.25*sin(p.y*40))),kind='cloth')
    stem=[(.10*sin(k/9*2.6),.5+k/9*1.75,.05*sin(k/9*4),.026-.010*k/9) for k in range(10)]; tx,ty,tz=stem[-1][:3]; s=S(); s.tube(stem,6); s.ball((tx,ty,tz),(.075,.06,.075),seg=8); m.add('root',s,lambda p,n: mix('6a5a4a','cfc4b4',clamp(p.y/2.3)),kind='leaf')
    rr=random.Random(5); s=S(); k=0
    for tier,(n,tilt,l) in enumerate([(5,.30,1.05),(9,.72,1.16),(14,1.14,1.20)]):
        for i in range(n):
            a=tau*(i+.5*tier)/n+rr.uniform(-.09,.09); b=tilt+rr.uniform(-.07,.07); q=l*rr.uniform(.92,1.05); d=lambda u:(tx+cos(a)*sin(b)*q*u,ty+cos(b)*q*u-.10*sin(b)*u*u,tz+sin(a)*sin(b)*q*u)
            s.tube([(*d(u),.011-.007*u) for u in(0,.35,.7,1.0)],4); e=(-sin(a),0,cos(a)); up=(cos(a)*cos(b),-sin(b),sin(a)*cos(b))
            for u in(.62,.76,.88,.98):
                c=d(u); w=.17*(1.25-u)+.05
                for z in(-1,1): f=d(min(1.10,u+.13)); s.sheet([[c,(c[0]+.008*up[0],c[1]+.012,c[2]+.008*up[2])],[(f[0]+e[0]*w*z,f[1]+.02,f[2]+e[2]*w*z)]*2])
    m.add('root',s,lambda p,n: mix('b9aecb','fff6e4',clamp((p.y-ty)*.9+.35)),glow=.34,ao=0,kind='leaf')
@piece
def Lit(m):
    """A stone that remembers being stood on."""
    s=S(); s.box((0,.012,0),(1.66,.024,1.66)); m.add('root',s,lambda p,n: mix('d98a34','4a2a1c',clamp((p.x*p.x+p.z*p.z)*.95)),glow=lambda p,n:.62*clamp(1.15-(p.x*p.x+p.z*p.z)*.75),ao=0,kind='gloss')
    s=S(); [s.box((x*.80,.03,0),(.045,.022,1.64)) for x in(-1,1)]; [s.box((0,.03,z*.80),(1.64,.022,.045)) for z in(-1,1)]; s.torus((0,.032,0),.52,.018,(0,0,0),32,5); [s.box((cos(tau*i/12)*.62,.03,sin(tau*i/12)*.62),(.12 if i%3 else .19,.02,.028),(0,-tau*i/12,0)) for i in range(12)]; s.plate([(0,.20),(.07,0),(0,-.20),(-.07,0)],.02,(0,.032,0),(pi/2,0,0)); m.add('root',s,'ffe3a4',glow=1.0,ao=0)

# ---- What the floor can do ---------------------------------------------------
# Drawn for a deck 3.2 wide whose top is at nought, and stretched to fit.
SQUARE=lambda a,y: (abs(cos(a))**7+abs(sin(a))**7)**(-1/7)
def slabby(rows,seg=56,wave=None): s=S(); s.lathe(rows,seg=seg,wave=lambda a,y: SQUARE(a,y)*(wave(a,y) if wave else 1)); return s
def loop(r,k,y=.0,n=56,wave=None):
    s=S(); s.tube([(cos(a)*r*SQUARE(a,0),y,sin(a)*r*SQUARE(a,0),k) for a in[tau*i/n for i in range(n+1)]],5); return s
def script(s,rr,x0,x1,z,h=.10):
    """Their writing. The words are different lengths and that is all anybody can say."""
    x=x0
    while x<x1-.05:
        w=min(x1-x,.06+.22*rr.random()); s.box((x+w/2,.012,z),(w,.02,h*(.35 if rr.random()<.6 else .7))); x+=w+.07
@piece
def Pan(m):
    """One half of a pair of scales, worn bright where people stood to be weighed."""
    inner=lambda p: clamp((1.46-max(abs(p.x),abs(p.z)))*14)*(p.y>-.03); wear=gilt('3a2c24','b08a5c')
    m.add('root',slabby([(0,-.44),(.8,-.41),(1.25,-.27),(1.56,-.05),(1.63,.10),(1.57,.13),(1.50,.03),(1.3,.0),(.9,.0),(.45,.0),(0,.0)]),lambda p,n: mix(wear(p,n),mix('94704a','4c3830',clamp((p.x*p.x+p.z*p.z)*.36+.5*nz((p.x,p.y,p.z),1.9,4))),inner(p)),kind='gloss')
    s=S(); s.torus((0,.008,0),1.12,.022,(0,0,0),40,5); s.torus((0,.008,0),.40,.018,(0,0,0),28,5); [s.box((cos(tau*i/24)*1.0,.010,sin(tau*i/24)*1.0),(.17 if i%6==0 else .08,.024,.024),(0,-tau*i/24,0)) for i in range(24)]
    for x in(-1,1):
        for z in(-1,1): s.torus((x*1.55,.13,z*1.12),.085,.026,(0,0,pi/2),14,6)
    [s.ball((cos(a)*1.6*SQUARE(a,0),.115,sin(a)*1.6*SQUARE(a,0)),.075,seg=6) for a in[tau*(i+.5)/20 for i in range(20)]]; m.add('root',s,gilt('6a4c30','e6c48a'),kind='metal')
@piece
def Yoke(m):
    """It has been holding the same argument apart for a long time."""
    column(m,3.15,.25,6,broken=False); s=S(); s.lathe([(.70,.02),(.74,-.14),(.58,-.55),(.34,-1.15),(.12,-1.75),(0,-1.95)],seg=28); m.add('root',rough(s,8,.11,1.4),lambda p,n: mix(L['rock2'],L['rock'],clamp(.4+.5*n.y+.5*nz((p.x,p.y,p.z),1.8,3))),kind='stone')
    lift(m,-2.2); s=S(); [s.plate([(-.17,1.30),(.17,1.30),(.13,1.62),(.19,1.86),(.07,1.94),(0,1.84),(-.07,1.94),(-.19,1.86),(-.13,1.62)],.06,(x*.17,0,0),(0,pi/2,0)) for x in(-1,1)]; s.tube([(-.30,1.72,0,.045),(.30,1.72,0,.045)],8); [s.ball((x*.31,1.72,0),.17,seg=10) for x in(-1,1)]; m.add('root',s,brass(),bevel=.012,kind='metal')
@piece
def Beam(m):
    s=S(); s.tube([(0,.10*sin(pi*(k+8)/16)-.02,k/8*2.42,.055+.06*(1-abs(k/8))) for k in range(-8,9)],8); s.ball((0,.08,0),(.26,.32,.44),seg=12)
    for z in(-1,1): s.torus((0,0,z*2.5),.10,.032,(0,0,pi/2),16,6); s.torus((0,.05,z*1.3),.10,.024,(0,0,0) if False else (pi/2,0,0),14,5); s.torus((0,.065,z*.5),.135,.022,(pi/2,0,0),14,5)
    m.add('root',s,brass(),kind='metal')
@piece
def Slat(m):
    """One stone of a road that has not stopped yet."""
    s=S(); s.box((0,-.05,0),(3.02,.14,1.10)); m.add('root',s,lambda p,n: mix('3b343f','8c8490',clamp(.42+.45*nz((p.x,p.y,p.z),1.9,2)+.2*n.y)),bevel=.035,kind='stone')
    s=S(); [s.box((x*.31,.022,.05),(.86,.02,.10),(0,-x*.62,0)) for x in(-1,1)]; [s.box((x*.24,.022,.31),(.60,.02,.05),(0,-x*.62,0)) for x in(-1,1)]; m.add('root',s,'d9a866',glow=.55,ao=0)
    s=S(); [s.ball((x*1.34,.02,z*.38),(.11,.06,.11),seg=7) for x in(-1,1) for z in(-1,1)]; m.add('root',s,brass(),kind='metal')
@piece
def Rail(m):
    s=S(); s.box((0,-.04,0),(.24,.46,3.2)); m.add('root',s,lambda p,n: mix('2b2631','6e6674',clamp(.45+.45*nz((p.x*2,p.y,p.z),1.9,5)+.25*n.y)),bevel=.04,kind='stone'); s=S(); s.box((0,.20,0),(.09,.03,3.2)); [s.ball((x*.12,-.04,-1.2+.8*i),(.07,.13,.13),seg=7) for i in range(4) for x in(-1,1)]; m.add('root',s,brass(),kind='metal')
@piece
def Sill(m):
    s=S(); s.lathe([(0,-1.5),(.17,-1.5),(.19,-1.44),(.15,-1.40)]+[q for i in range(7) for q in((.15,-1.30+.4*i),(.175,-1.24+.4*i),(.175,-1.16+.4*i),(.15,-1.10+.4*i))]+[(.15,1.40),(.19,1.44),(.17,1.5),(0,1.5)],(0,-.16,0),(0,0,pi/2),12); m.add('root',s,gilt('2e2824','8a7454'),kind='metal')
def leaf(m,ink,seed):
    r=lambda a,y: 1+.010*sin(a*23+seed)+.012*sin(a*9+2*seed); m.add('root',slabby([(0,-.12),(1.0,-.12),(1.53,-.12),(1.60,-.06),(1.57,.0),(1.40,.0),(1.1,.0),(.75,.0),(.4,.0),(0,.0)],wave=r),lambda p,n: mix(mix('b39c74','e6d8b4',clamp(.55+.6*nz((p.x,p.y,p.z),1.7,seed))),'5a4030',clamp((max(abs(p.x),abs(p.z))-1.30)*3.0+.3*nz((p.x,p.y,p.z),3.1,seed+1))),glow=.10,kind='paper')
    m.add('root',loop(1.36,.034,.004),ink,glow=.45,ao=0); m.add('root',loop(1.27,.014,.004),ink,glow=.45,ao=0); rr=random.Random(seed); s=S()
    for i in range(7): script(s,rr,-1.05 if i>2 else -.30,1.05-.5*(i==6),-.92+.30*i)
    m.add('root',s,mix(ink,'2a1a1c',.35),glow=.12,ao=0); mark(m,(-.72,.012,-.62),.32,(0,pi,0),seed%4,.5,ink)
@piece
def Leaf0(m): leaf(m,'b8432f',2)
@piece
def Leaf1(m): leaf(m,'3c78a8',5)
@piece
def Pane(m):
    """A square of the night, cut out while it was still going on."""
    m.add('root',slabby([(0,-.20),(1.2,-.19),(1.55,-.12),(1.60,-.03),(1.56,.0),(1.35,.0),(1.1,.0),(.85,.0),(.6,.0),(.3,.0),(0,.0)],48),lambda p,n: mix(mix('141636','353a7c',clamp(.40+.9*nz((p.x,p.y,p.z),1.1,6))),'8a6fc0',.55*clamp(nz((p.x,p.y,p.z),1.6,9)*2)),glow=.30,ao=.1,kind='gloss')
    m.add('root',loop(1.57,.026,.0),'d8dcff',glow=.9,ao=0); rr=random.Random(11); pts=[(-1.05,.72),(-.62,.18),(-.18,.36),(.20,-.12),(.72,.10),(1.08,-.42),(.52,-.86),(-.36,-.78)]; s=S()
    [s.ball((x,.012,z),(k*2,.03,k*2),seg=8) for (x,z),k in zip(pts,(.05,.07,.045,.085,.05,.06,.07,.05))]; [s.ball((rr.uniform(-1.3,1.3),.008,rr.uniform(-1.3,1.3)),(.042,.016,.042),seg=5) for _ in range(26)]
    [s.tube([(a[0],.010,a[1],.009),(b[0],.010,b[1],.009)],4) for a,b in((pts[0],pts[1]),(pts[1],pts[2]),(pts[2],pts[3]),(pts[3],pts[4]),(pts[4],pts[5]),(pts[5],pts[6]),(pts[6],pts[3]),(pts[6],pts[7]))]; m.add('root',s,'fff4d0',glow=1.0,ao=0)
@piece
def Half(m):
    """The edge of a deck that is only there every other moment."""
    s=S(); [s.box((x*1.57,.01,0),(.055,.06,3.2)) for x in(-1,1)]; [s.box((0,.01,z*1.57),(3.2,.06,.055)) for z in(-1,1)]
    for i in range(-3,4): [(s.box((x*1.47,.012,i*.44),(.18 if i==0 else .10,.03,.03)),s.box((i*.44,.012,x*1.47),(.03,.03,.18 if i==0 else .10))) for x in(-1,1)]
    [s.box((x*1.57,.02,z*1.57),(.17,.08,.17),(0,pi/4,0)) for x in(-1,1) for z in(-1,1)]; m.add('root',s,lambda p,n: mix('8a6a3c','f0d090',.5+.5*n.y),glow=.45,ao=0,kind='metal')
INKED=('e0582a','2f93bd','6f9a35','8a6fd0')
def nook(m,k):
    s=S()
    for x in(-1,1):
        for z in(-1,1): s.tube([(x*1.55,.0,z*.92,.012),(x*1.56,.0,z*1.40,.036),(x*1.52,.0,z*1.52,.040),(x*1.40,.0,z*1.56,.036),(x*.92,.0,z*1.55,.012)],6); s.ball((x*1.40,.0,z*1.40),(.12,.10,.12),seg=7)
    m.add('root',s,INKED[k],glow=.85,ao=0); mark(m,(0,.035,0),.46,(0,pi,0),k,.95,INKED[k])
@piece
def Nook0(m): nook(m,0)
@piece
def Nook1(m): nook(m,1)
@piece
def Nook2(m): nook(m,2)
@piece
def Nook3(m): nook(m,3)
def sign(m,k): mark(m,(0,0,0),.30,(pi/2,0,0),k,.95,INKED[k]); s=S(); s.torus((0,0,0),.36,.014,(pi/2,0,0),28,5); m.add('root',s,brass(),kind='metal')
@piece
def Sign0(m): sign(m,0)
@piece
def Sign1(m): sign(m,1)
@piece
def Sign2(m): sign(m,2)
@piece
def Sign3(m): sign(m,3)
def plate(paint,glow=0,wavy=None,n=26):
    s=S(); f=wavy or (lambda x,z:0); g=[-1.5+3.0*i/n for i in range(n+1)]; s.sheet([[(x,f(x,z),z) for x in g] for z in reversed(g)]); return s
@piece
def Hue0(m):
    s=S(); s.box((0,-.13,0),(3.0,.22,3.0)); m.add('root',s,'1c1418',bevel=.03,kind='stone'); crack=lambda p: clamp(1-abs(nz((p.x,0,p.z),1.25,3))*8.5)**1.5
    m.add('root',plate(None),lambda p,n: mix(mix('241a1c','4a322c',clamp(.5+.8*nz((p.x,0,p.z),2.4,7))),'ff8a3c',crack(p)),glow=lambda p,n:.95*crack(p),ao=0,kind='stone')
@piece
def Hue1(m):
    s=S(); s.box((0,-.13,0),(3.0,.22,3.0)); m.add('root',s,'124458',bevel=.03,kind='gloss'); d=lambda x,z: math.hypot(x-.4,z+.3)
    m.add('root',plate(None,wavy=lambda x,z:.012*sin(d(x,z)*11)),lambda p,n: mix('17607c','9fe4ee',clamp(.38+.42*sin(math.hypot(p.x-.4,p.z+.3)*11)*max(0,1-math.hypot(p.x-.4,p.z+.3)*.36)+.4*nz((p.x,0,p.z),1.4,2))),glow=.30,ao=0,kind='gloss')
@piece
def Hue2(m):
    s=S(); s.box((0,-.14,0),(3.0,.22,3.0)); m.add('root',s,lambda p,n: mix('1e2416','3e4a26',clamp(.5+nz((p.x,p.y,p.z),2,3))),bevel=.03,kind='stone'); rr=random.Random(4); s=S()
    for i in range(13):
        a=i%2; o=-1.35+2.7*(i//2)/6+rr.uniform(-.06,.06); q=[(-1.5+3.0*k/12,o+.16*sin(k*.9+i*1.7),.035+.028*sin(k*pi/2+i*pi)) for k in range(13)]; s.tube([((u,y-.05,v) if a else (v,y-.05,u))+(.052+.02*sin(k*.6+i),) for k,(u,v,y) in enumerate(q)],6)
    m.add('root',s,lambda p,n: mix(mix('4a3a26','8a7a4a',clamp(.5+.5*n.y)),'9cc04c',.7*clamp(nz((p.x,p.y,p.z),1.7,8)*2.4+.2)),kind='leaf',glow=.08); s=S()
    for i in range(26): x,z,b=rr.uniform(-1.35,1.35),rr.uniform(-1.35,1.35),rr.random()*tau; s.sheet([[(x,.05,z),(x+cos(b+.5)*.10,.085,z+sin(b+.5)*.10)],[(x+cos(b-.5)*.10,.085,z+sin(b-.5)*.10),(x+cos(b)*.21,.06,z+sin(b)*.21)]])
    m.add('root',s,'a9cc5c',glow=.25,ao=0,kind='leaf')
@piece
def Hue3(m):
    s=S(); s.box((0,-.13,0),(3.0,.22,3.0)); m.add('root',s,'4a4266',bevel=.03,kind='stone'); m.add('root',plate(None,n=18),lambda p,n: mix('5d527f','c9b8ec',clamp(.45+.75*nz((p.x*.6,0,p.z*1.9),1.1,5))),glow=.18,ao=0,kind='cloth'); s=S()
    for j,(cx,cz,r,w) in enumerate(((-.55,-.45,.62,1),(.62,.40,.55,-1),(.55,-.95,.30,1),(-.80,.80,.34,-1))): s.tube([(cx+cos(u*w*5.4+j)*r*(1-u*.86),.012,cz+sin(u*w*5.4+j)*r*(1-u*.86),.024*(1-.6*u)) for u in[k/22 for k in range(23)]],5)
    for j in range(5): z=-1.15+.56*j; s.tube([(-1.35+.5*(j%3)+1.4*u,.012,z+.10*sin(u*5+j),.018*sin(pi*(u*.96+.02))+.002) for u in[k/10 for k in range(11)]],5)
    m.add('root',s,'f4ecff',glow=.75,ao=0)

# What a blow leaves of them, and in how many pieces.
BREAK=dict(Crate=9,Rubble=9,Urn0=9,Urn1=8,Urn2=9)
if __name__=='__main__':
    from broken import shatter
    reset(); objs=[]; only=[a for a in sys.argv[1:] if a in[f.__name__ for f in made]]
    for fn in made:
        if only and fn.__name__ not in only: continue
        m=Model(fn.__name__); fn(m); m.bake(16,.55); m.join()
        if fn.__name__ in BREAK: shatter(m,os.path.join(OUT,'broken/%s.glb'%fn.__name__.lower()),into=BREAK[fn.__name__],hollow=fn.__name__.startswith('Urn'))
        o=[c for c in bpy.data.objects if c.parent==m.root and c.type=='MESH'][0]
        o.parent=None; bpy.data.objects.remove(m.root); o.name=fn.__name__; o.data.name='prop_'+o.name; objs.append(o)
    print('props',{o.name:sum(len(p.vertices)-2 for p in o.data.polygons) for o in objs})
    if not only: export(os.path.join(OUT,'props.glb'),objs)
