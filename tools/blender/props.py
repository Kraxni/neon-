"""Things the hours leave lying about: python props.py [--shots folder]
A piece whose name ends in Dye is painted nearly white and tinted in the game."""
import os, sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from forge import *
from math import atan
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../art/story')
INKY='241a3e'; WOOD=lambda p,n: mix('6a3a34','b0704a',max(0,min(1,.45+.4*n.y+.12*sin(p.y*31+p.x*9))))
DARK=lambda p,n: mix('3c2340','74455c',.5+.5*n.y)
PALE=lambda p,n: mix('cfc6d8','ffffff',.5+.5*n.y)
made=[]
def piece(fn): made.append(fn); return fn
def S(): return Sketch()
def face(m,p,r,rot=(pi/2,0,0),hands=None):
    s=S(); s.lathe([(0,0),(r*.96,0),(r,.02),(r*.9,.045),(0,.045)],p,rot,44); m.add('root',s,'fff1cf',kind='paper',glow=.12)
    s=S(); s.torus(p,r*1.04,r*.11,rot,48,12); m.add('root',s,gilt()); q=Matrix.Translation(p)@turn(rot); at=lambda a,k,h: tuple(q@Vector((sin(a)*k,h,-cos(a)*k)))
    s=S()
    for i in range(12): a=tau*i/12; s.ball(at(a,r*.76,.05),r*(.13 if i%3==0 else .075),seg=10)
    m.add('root',s,'4a2c3e',kind='gloss')
def slat(m,p,size,paint,rot=(0,0,0),b=.03,**k): s=S(); s.box(p,size,rot); m.add('root',s,paint,bevel=b,**k)
@piece
def SeatDye(m):
    s=S(); s.ball((0,.42,.04),(1.12,.46,1.05)); s.ball((0,.95,-.36),(1.06,1.15,.42),(-.16,0,0))
    for x in(-.52,.52): s.limb([(x,.4,-.3,.15),(x,.74,-.2,.16),(x,.74,.36,.17),(x,.4,.4,.13)],14)
    m.add('root',s,PALE,fuse=.045,smooth=4,tris=1500,kind='cloth')
    s=S()
    for x in(-.22,.22):
        for y in(.85,1.15): s.ball((x,y,-.17-.05*(y-.85)),.075,seg=10)
    m.add('root',s,'8d8496',kind='gloss')
@piece
def SeatLegs(m):
    s=S()
    for x in(-.42,.42):
        for z in(-.32,.38): s.cone((x,.12,z),.26,.045,.08,seg=12)
    m.add('root',s,gilt())
@piece
def Tower(m):
    s=S(); s.lathe([(0,0),(.95,0),(1.0,.1),(.86,.22),(.72,.3),(.66,.48),(.42,.62),(.36,.8),(.33,1.7),(.36,2.62),(.44,2.8),(.62,2.94),(.68,3.08),(.56,3.2),(0,3.22)],seg=40,wave=lambda a,y:1+(.035*sin(a*12) if .8<y<2.65 else 0)); m.add('root',s,DARK,kind='gloss')
    for y,r in((.33,.72),(.7,.42),(2.74,.44),(3.02,.68)): s=S(); s.torus((0,y,0),r,.045); m.add('root',s,gilt())
    for i,(a,y,c) in enumerate(((.6,1.3,'e5806a'),(2.5,1.9,'74bfae'),(4.4,1.45,'f0c25e'),(5.5,2.2,'a98be0'))):
        q=(sin(a)*.4,y,cos(a)*.4); slat(m,q,(.3,.5,.03),c,(0,a,.18*(-1)**i),.012,kind='paper'); s=S(); s.torus((q[0],y+.27,q[2]),.06,.014,(pi/2,a,0),16,6); m.add('root',s,gilt())
@piece
def TowerHead(m):
    s=S(); s.box((0,0,0),(1.42,1.42,1.42)); m.add('root',s,DARK,bevel=.16,kind='gloss')
    for k in range(4): a=k*pi/2; face(m,(sin(a)*.72,0,cos(a)*.72),.62,(pi/2,0,-a) if False else tuple((Matrix.Rotation(a,3,'Y')@Matrix.Rotation(pi/2,3,'X')).to_euler('YXZ')))
    s=S(); s.lathe([(0,1.55),(.05,1.5),(.1,1.25),(.42,1.02),(.95,.86),(1.12,.72),(1.02,.68),(0,.7)],seg=4); m.add('root',s,'c2584f',bevel=.03,flat=True)
    s=S(); s.ball((0,1.62,0),.26); s.torus((0,.72,0),1.02,.05); s.torus((0,-.72,0),.72,.06); m.add('root',s,gilt())
    for x in(-1,1): 
        for z in(-1,1): s=S(); s.lathe([(.03,-.9),(.06,-.8),(.05,0),(.09,.7),(0,.78)],(.7*x,0,.7*z),seg=12); m.add('root',s,gilt())
@piece
def Door(m):
    # A frame with somewhere to be.
    for x in(-1.08,1.08):
        s=S(); s.lathe([(0,0),(.27,0),(.29,.12),(.2,.24),(.15,.36),(.14,2.1),(.2,2.24),(.25,2.36),(0,2.4)],(x,0,0),seg=20); m.add('root',s,DARK,kind='gloss'); s=S(); s.torus((x,.3,0),.2,.035); s.torus((x,2.2,0),.19,.035); m.add('root',s,gilt())
    s=S(); n=16
    for i in range(n+1): a=pi*i/n; s.ball((1.08*cos(a),2.4+.82*sin(a),0),(.34,.34,.42),(0,0,a),12)
    m.add('root',s,DARK,fuse=.05,smooth=2,tris=1500,kind='gloss'); s=S(); s.tube([(.92*cos(pi*i/n),2.4+.68*sin(pi*i/n),.17,.03) for i in range(n+1)],8); m.add('root',s,gilt())
    slat(m,(0,.05,.1),(2.5,.12,1.0),WOOD); slat(m,(0,.02,.66),(2.9,.08,.5),WOOD)
    slat(m,(0,1.5,-.12),(1.95,2.9,.05),INKY)
    face(m,(0,3.72,.1),.46); s=S(); s.lathe([(0,-.12),(.52,-.1),(.56,0),(.52,.1),(0,.1)],(0,3.72,.02),(pi/2,0,0),40); s.box((0,3.2,0),(.5,.2,.32)); m.add('root',s,DARK,kind='gloss')
    s=S()
    for x in(-.34,.34): s.ball((x,4.24,.02),(.34,.28,.28),(0,0,-x))
    s.tube([(0,4.14,.02,.03),(0,4.46,.02,.03)],8); s.ball((0,4.46,.02),.12); m.add('root',s,gilt())
@piece
def DoorDye(m):
    n=14; pts=[(-.88,.1),(.88,.1),(.88,2.35)]+[(.88*cos(pi*i/n),2.35+.66*sin(pi*i/n)) for i in range(1,n)]+[(-.88,2.35)]
    s=S(); s.plate(pts,.13,(0,0,0)); m.add('root',s,lambda p,n: mix('b9b0c4','ffffff',max(0,min(1,.55+.45*n.y+.1*sin(p.x*18)))),bevel=.02,kind='gloss')
    for x in(-.42,.42):
        for y,h in((.72,.9),(1.85,1.0)): slat(m,(x,y,.08),(.62,h,.07),'efe8f4',b=.03,kind='gloss'); slat(m,(x,y,.12),(.42,h-.22,.04),'d5cbe0',b=.018,kind='gloss')
@piece
def DoorKnob(m):
    s=S(); s.ball((.68,1.28,.2),.17); s.lathe([(0,0),(.13,0),(.13,.03),(0,.04)],(.68,1.28,.1),(pi/2,0,0),18)
    for y in(.5,2.2): s.box((-.74,y,.09),(.36,.1,.05))
    m.add('root',s,gilt()); s=S(); s.box((0,2.45,.12),(.7,.2,.03)); m.add('root',s,'fff1cf',bevel=.012,kind='paper')
@piece
def Counter(m):
    s=S(); s.box((0,.5,0),(2.5,.94,.92)); m.add('root',s,WOOD,bevel=.05)
    for z in(-.47,.47):
        for i in range(4): slat(m,(-.92+.613*i,.5,z),(.5,.62,.05),'8a4a56',b=.03); 
        s=S(); [s.ball((-.92+.613*i,.5,z*1.07),.09,seg=10) for i in range(4)]; m.add('root',s,gilt())
    slat(m,(0,1.03,0),(2.86,.13,1.24),lambda p,n: mix('a8623e','e9ab6a',max(0,min(1,.6+.3*n.y+.12*sin(p.z*26+sin(p.x*3)*2)))),b=.04); s=S(); s.box((0,.05,0),(2.66,.12,1.06)); m.add('root',s,gilt(),bevel=.03)
    # Awning in stripes on turned posts.
    for x in(-1.28,1.28): s=S(); s.lathe([(.05,1.05),(.075,1.2),(.04,1.4),(.04,2.6),(.07,2.72),(0,2.76)],(x,0,-.38),seg=12); m.add('root',s,gilt())
    for i in range(9):
        x=-1.36+.34*i; s=S(); w=.345
        P=[(-.62,2.92),(-.2,2.98),(.3,2.84),(.72,2.56),(.76,2.34)]
        for (z0,y0),(z1,y1) in zip(P,P[1:]): a=math.atan2(y1-y0,z1-z0); l=math.hypot(y1-y0,z1-z0); s.box((x,(y0+y1)/2,(z0+z1)/2),(w,.05,l+.03),(-a,0,0))
        s.lathe([(0,0),(w/2,0),(w/2,.045),(0,.045)],(x,2.34,.74),(pi/2,0,0),16); m.add('root',s,'d9515e' if i%2 else 'fff0dc',kind='cloth')
    # Scale, jars of saved seconds and a brass register.
    s=S(); s.box((-.78,1.32,-.05),(.62,.42,.52)); s.box((-.78,1.6,-.16),(.5,.24,.2)); m.add('root',s,gilt(),bevel=.05); s=S(); [s.lathe([(0,0),(.045,0),(.045,.04),(0,.05)],(-.96+.12*(i%4),1.36+.1*(i//4),.22),(pi/2,0,0),12) for i in range(8)]; m.add('root',s,'fff1cf',kind='paper'); slat(m,(-.78,1.62,-.04),(.4,.15,.03),'243a4e',b=.01)
    for x,c,h in((.06,'78d8ea',.44),(.4,'ffb25e',.34),(.72,'c79af4',.5)):
        s=S(); s.lathe([(0,0),(.15,0),(.17,.05),(.17,h-.1),(.11,h),(0,h)],(x,1.1,.02),seg=22); m.add('root',s,c,glow=.35,kind='gloss'); s=S(); s.lathe([(0,0),(.12,0),(.12,.06),(0,.09)],(x,1.1+h,.02),seg=18); m.add('root',s,WOOD)
    s=S(); s.lathe([(0,.16),(.03,.15),(.07,.09),(.15,.02),(.15,0),(0,0)],(1.12,1.1,.12),seg=24); m.add('root',s,gilt())
@piece
def Crate(m):
    s=S(); s.box((0,.52,0),(1.0,.98,1.0)); m.add('root',s,lambda p,n: mix('a4683f','dca468',max(0,min(1,.5+.35*n.y+.14*sin(p.y*22)))),bevel=.03)
    for y in(.09,.95):
        for r in(0,pi/2): s=S(); s.box((0,y,0),(1.12,.15,1.12)); 
        m.add('root',s,WOOD,bevel=.03)
    s=S()
    for x in(-.5,.5):
        for z in(-.5,.5): s.box((x,.52,z),(.14,.98,.14))
    m.add('root',s,WOOD,bevel=.03)
    for k in range(4):
        a=k*pi/2; q=Matrix.Rotation(a,4,'Y'); at=lambda x,y,z: tuple(q@Vector((x,y,z)))
        s=S(); s.box(at(-.06,.55,.515),(.42,.5,.02),(0,a,.12)); m.add('root',s,'fff2d8',kind='paper'); s=S(); s.box(at(-.05,.58,.53),(.28,.3,.02),(0,a,.12)); m.add('root',s,['e5605a','4f9fc0','e8b040','6cab6a'][k],kind='paper'); s=S(); s.ball(at(-.05,.58,.545),(.13,.17,.03) if k%2==0 else (.03,.17,.13)); m.add('root',s,'fff2d8',kind='paper')
    s=S(); s.tube([(-.58,1.045,0,.026),(.58,1.045,0,.026)],7); s.tube([(0,1.05,-.58,.026),(0,1.05,.58,.026)],7); s.torus((.1,1.09,0),.1,.024,(.3,0,.4),16,7); s.torus((-.1,1.09,0),.1,.024,(-.3,0,-.4),16,7); m.add('root',s,'d9484f',kind='cloth')
@piece
def LampPost(m):
    s=S(); s.lathe([(0,0),(.5,0),(.52,.08),(.38,.2),(.2,.3),(.13,.45),(.12,.85),(.2,.96),(.3,1.02),(.3,1.1),(0,1.1)],seg=26); m.add('root',s,DARK,kind='gloss'); s=S(); s.torus((0,.22,0),.37,.035); s.torus((0,1.06,0),.3,.04); m.add('root',s,gilt())
    for k in range(3): a=tau*k/3; s=S(); s.tube([(.3*cos(a),1.08,.3*sin(a),.022),(.4*cos(a),1.5,.4*sin(a),.022),(.24*cos(a),1.94,.24*sin(a),.022),(0,2.06,0,.022)],7); m.add('root',s,gilt())
    s=S(); s.lathe([(0,2.24),(.05,2.18),(.12,2.08),(.33,1.98),(.34,1.92),(0,1.95)],seg=24); m.add('root',s,'c2584f',kind='gloss'); s=S(); s.torus((0,2.3,0),.08,.02,(pi/2,0,0),18,6); m.add('root',s,gilt())
@piece
def Glass(m): s=S(); s.lathe([(0,-.42),(.2,-.4),(.3,-.2),(.33,.05),(.24,.3),(.14,.38),(0,.4)],seg=24); m.add('root',s,'6d779c',kind='gloss')
@piece
def GlassLit(m): s=S(); s.lathe([(0,-.42),(.2,-.4),(.3,-.2),(.33,.05),(.24,.3),(.14,.38),(0,.4)],seg=24); m.add('root',s,lambda p,n: mix('ff9a3a','fff0a0',.5+.5*n.y),glow=1,ao=0)
@piece
def Pole(m):
    s=S(); s.lathe([(0,0),(.2,0),(.2,.07),(.07,.16),(.05,.3),(.045,2.45),(.08,2.5),(0,2.52)],seg=12); s.ball((0,2.62,0),.2); s.tube([(-.03,2.36,0,.032),(.98,2.36,0,.032)],8); s.ball((1.0,2.36,0),.1); m.add('root',s,gilt())
@piece
def FlagDye(m):
    # Cloth hanging in folds, cut in two tails.
    s=S(); nx,ny=9,10; g=[]
    for j in range(ny+1):
        r=[]
        for i in range(nx+1):
            u,v=i/nx,j/ny; cut=.26*(1-abs(u*2-1)) if v>.99 else 0; x=.07+.84*u; y=2.33-1.35*v*(1-.0*u)+cut; z=.09*sin(u*9+v*1.6)*(.25+v)
            r.append(s.bm.verts.new(TO@Vector((x,y,z))))
        g.append(r)
    for a,b in zip(g,g[1:]):
        for i in range(nx): s.bm.faces.new((a[i],b[i],b[i+1],a[i+1]))
    m.add('root',s,lambda p,n: mix('b3a8bc','ffffff',max(0,min(1,.72+.3*sin((p.x-.07)/.84*9+1.2)))),kind='leaf',ao=.25)
    s=S(); s.lathe([(0,-.02),(.17,-.02),(.17,.02),(0,.02)],(.49,1.72,.05),(pi/2,0,0),20); s.box((.49,1.76,.08),(.03,.17,.02)); s.box((.53,1.7,.08),(.1,.03,.02)); m.add('root',s,'fff3d0',kind='leaf')
@piece
def Claw(m):
    s=S(); s.lathe([(0,-1.2),(.52,-1.2),(.54,-1.1),(.36,-1.0),(.22,-.92),(.2,-.78),(.34,-.68),(0,-.64)],seg=24); m.add('root',s,DARK,kind='gloss')
    for k in range(4): a=tau*k/4+pi/4; s=S(); s.tube([(.2*cos(a),-.72,.2*sin(a),.05),(.5*cos(a),-.6,.5*sin(a),.045),(.56*cos(a),-.3,.56*sin(a),.035),(.42*cos(a),-.1,.42*sin(a),.015)],8); m.add('root',s,gilt())
@piece
def GemDye(m):
    for i,(x,z,h,r,t) in enumerate(((0,0,1.5,.34,0),(.24,.1,.95,.2,-.32),(-.22,.14,.85,.18,.35),(.02,-.24,.8,.17,.05))):
        s=S(); s.lathe([(0,-h*.42),(r*.6,-h*.3),(r,.0),(r*.86,h*.32),(0,h*.58)],(x,-.05,z),(.22*(z>0) if i else 0,i,t),6); m.add('root',s,lambda p,n: mix('a8a2c8','ffffff',max(0,min(1,.5+.6*n.y+.3*n.x))),flat=True,kind='gloss',bevel=.012,glow=.18)
@piece
def BellPost(m):
    s=S(); s.lathe([(0,0),(.55,0),(.57,.1),(.4,.2),(.3,.26),(0,.28)],seg=26); m.add('root',s,DARK,kind='gloss')
    for x in(-.62,.62): s=S(); s.tube([(x*.5,.2,0,.06),(x*1.05,.6,0,.055),(x*1.05,1.35,0,.05),(x*.6,1.78,0,.05),(0,1.92,0,.06)],10); m.add('root',s,WOOD)
    s=S(); s.ball((0,1.98,0),.2); s.torus((0,.22,0),.4,.035); m.add('root',s,gilt())
@piece
def BellDye(m):
    s=S(); s.lathe([(0,.42),(.12,.4),(.24,.3),(.3,.1),(.34,-.2),(.5,-.42),(.52,-.5),(.46,-.5),(.3,-.24),(.2,.1),(0,.2)],seg=32); m.add('root',s,lambda p,n: mix('b4aac0','ffffff',max(0,min(1,.55+.5*n.x+.2*n.y))),kind='metal'); s=S(); s.torus((0,-.1,0),.33,.025); s.torus((0,.24,0),.27,.02); s.ball((0,-.5,0),.2); s.torus((0,.48,0),.09,.03,(pi/2,0,0),16,8); m.add('root',s,'fff0c0',kind='metal')
@piece
def Ringer(m):
    # The bell off Tock's counter: a wooden handle and a good loud skirt.
    s=S(); s.lathe([(0,.10),(.05,.095),(.10,.05),(.125,-.03),(.15,-.12),(.19,-.17),(.185,-.19),(.16,-.17),(.12,-.08),(.09,0),(0,.04)],seg=28); m.add('root',s,gilt(),kind='metal')
    s=S(); s.torus((0,-.155,0),.168,.012); s.torus((0,.04,0),.108,.010); s.ball((0,-.18,0),.05); m.add('root',s,'fff0c0',kind='metal')
    s=S(); s.lathe([(0,.40),(.045,.39),(.058,.34),(.04,.26),(.032,.18),(.045,.11),(.03,.09),(0,.09)],seg=18); m.add('root',s,'8a4a2c',kind='gloss')
@piece
def Trunk(m):
    # A steamer trunk on casters. Push it and it goes until something says no.
    s=S(); s.box((0,.62,0),(1.26,1.06,1.26)); m.add('root',s,lambda p,n: mix('2f5f92','6fb0dc',.5+.5*n.y),bevel=.07,kind='cloth')
    s=S(); [s.box((0,y,0),(1.36,.13,1.36)) for y in(.14,.76,1.13)]; m.add('root',s,gilt(),bevel=.03)
    s=S(); [s.ball((x,y,z),.2,seg=12) for x in(-.62,.62) for z in(-.62,.62) for y in(.14,1.12)]; m.add('root',s,gilt())
    for k in range(4):
        a=k*pi/2; q=Matrix.Rotation(a,4,'Y'); s=S(); s.plate([(0,.2),(.2,-.04),(.07,-.04),(.07,-.2),(-.07,-.2),(-.07,-.04),(-.2,-.04)],.05,tuple(q@Vector((0,.45,.65))),(0,a,0)); m.add('root',s,'b8fbff',glow=.9)
@piece
def WallDye(m):
    s=S(); s.box((0,.39,0),(1.0,.78,1.0)); m.add('root',s,PALE,bevel=.06,kind='stone'); s=S(); s.box((0,.8,0),(1.06,.14,1.06)); m.add('root',s,'fff2da',bevel=.04,kind='stone')
@piece
def Tile(m): s=S(); s.box((0,0,0),(1,.08,1)); m.add('root',s,'ffffff',bevel=.022,kind='stone'); s=S(); s.box((0,.035,0),(.8,.02,.8)); m.add('root',s,'d9d0de',bevel=.008,kind='stone')
@piece
def Plate(m):
    s=S(); s.torus((0,.05,0),.62,.07); m.add('root',s,gilt()); s=S(); s.lathe([(0,.0),(.58,0),(.58,.05),(0,.05)],seg=36); m.add('root',s,'1c3557',kind='gloss')
    s=S(); s.torus((0,.06,0),.44,.03); s.plate([(0,.25),(.25,0),(0,-.25),(-.25,0)],.04,(0,.07,0),(-pi/2,0,0)); m.add('root',s,'6ff5da',glow=1,ao=0)
@piece
def Mirror(m):
    s=S(); s.lathe([(0,-.05),(.7,-.05),(.74,0),(.7,.05),(0,.05)],(0,0,0),(pi/2,0,0),36,.68); m.add('root',s,'d8fbff',kind='metal',glow=.35); s=S(); s.torus((0,0,0),.7,.07,(pi/2,0,0),40,10,(1,1)); 
    m.add('root',s,gilt()); s=S(); s.ball((0,.76,0),.2); s.tube([(0,-.72,0,.06),(0,-.95,0,.08)],10); m.add('root',s,gilt())
@piece
def Stand(m): s=S(); s.lathe([(0,0),(.5,0),(.52,.1),(.36,.2),(.2,.3),(.16,.5),(.26,.66),(.34,.74),(0,.78)],seg=26); m.add('root',s,DARK,kind='gloss'); s=S(); s.torus((0,.2,0),.36,.035); s.torus((0,.7,0),.32,.035); m.add('root',s,gilt())
@piece
def Projector(m):
    s=S(); s.box((-.06,1.2,0),(.72,.56,.56)); m.add('root',s,'a84a55',bevel=.09,kind='gloss'); s=S(); s.lathe([(.12,0),(.16,.1),(.24,.34),(.2,.34),(0,.12)],(.26,1.2,0),(0,0,-pi/2),26); s.torus((-.06,1.52,0),.2,.05,(pi/2,0,0)); s.torus((-.3,1.6,0),.14,.04,(pi/2,0,0)); m.add('root',s,gilt()); s=S(); s.ball((.5,1.2,0),(.16,.34,.34)); m.add('root',s,'fff6b0',glow=1,ao=0)
@piece
def Envelope(m):
    s=S(); s.box((0,0,0),(.96,.62,.06)); m.add('root',s,'fff3da',bevel=.02,kind='paper',glow=.25)
    for a,b,c in(((-.47,.3),(.47,.3),(0,-.06)),((-.47,-.3),(0,.03),(.47,-.3))):
        for z in(.036,-.036): s=S(); s.plate([a,c,b] if z>0 else [a,b,c],.012,(0,0,z)); m.add('root',s,'f3d9ad' if a[1]>0 else 'fbe8c6',kind='paper',glow=.2)
    for z in(.05,-.05): s=S(); s.lathe([(0,-.02),(.12,-.02),(.13,.0),(.1,.02),(.07,.012),(0,.02)],(0,-.05,z),(pi/2,0,0),24,wave=lambda a,y:1+.07*sin(a*5)); m.add('root',s,'ea3f52',kind='gloss',glow=.3)
    s=S(); [s.box((-.42+.105*i,.29,0),(.055,.05,.07),(0,0,.5)) for i in range(9)]; m.add('root',s,'e5606a',kind='paper')
@piece
def Pouffe(m):
    s=S(); s.lathe([(0,.02),(.62,.02),(.8,.12),(.9,.3),(.78,.5),(.4,.6),(0,.58)],seg=48,wave=lambda a,y:1+.05*abs(sin(a*6))*(.1<y<.55)); m.add('root',s,lambda p,n: mix('c83d72','ff9fc0',.5+.5*n.y),kind='cloth'); s=S(); s.torus((0,.12,0),.8,.05); s.ball((0,.6,0),(.24,.12,.24)); m.add('root',s,gilt())
    s=S(); s.torus((0,.56,0),.42,.035); m.add('root',s,'fff0b0',glow=.9)
@piece
def Gate(m):
    # A pocket watch big enough to walk through. Centre at the origin.
    s=S(); s.torus((0,0,0),1.42,.17,(pi/2,0,0),64,16); m.add('root',s,gilt()); s=S(); s.torus((0,0,.04),1.2,.05,(pi/2,0,0),64,10); m.add('root',s,'fff0a8',glow=1,ao=0)
    for i in range(12): a=tau*i/12; slat(m,(1.42*sin(a),1.42*cos(a),.16),(.09,.28 if i%3==0 else .16,.06),'5a2c44',(0,0,-a),.015,kind='gloss')
    s=S(); s.lathe([(0,0),(.16,0),(.16,.12),(.24,.16),(.27,.3),(.22,.42),(0,.44)],(0,1.56,0),seg=20,wave=lambda a,y:1+.04*sin(a*10)); s.torus((0,2.22,0),.26,.05,(pi/2,0,0)); m.add('root',s,gilt())
@piece
def GateFoot(m):
    s=S(); s.box((0,.09,0),(3.4,.18,1.7)); s.box((0,.24,0),(2.7,.16,1.3)); m.add('root',s,DARK,bevel=.05,kind='gloss')
    for x in(-1.28,1.28): s=S(); s.limb([(x*1.2,.3,0,.2),(x*1.08,.8,0,.14),(x*.92,1.15,0,.12)],14); m.add('root',s,gilt())
@piece
def Hand(m):
    # One unit of clock hand, stretched along X in the game.
    s=S(); s.plate([(0,.05),(.34,.05),(.46,.13),(.6,.05),(.86,.12),(1.0,0),(.86,-.12),(.6,-.05),(.46,-.13),(.34,-.05),(0,-.05)],.2,(0,0,0),(-pi/2,0,0)); m.add('root',s,'b02848',bevel=.02,kind='gloss'); s=S(); s.plate([(.36,.03),(.46,.08),(.58,.03),(.84,.07),(.95,0),(.84,-.07),(.58,-.03),(.46,-.08),(.36,-.03)],.24,(0,0,0),(-pi/2,0,0)); m.add('root',s,'ff6a62',glow=.85)
@piece
def Hub(m): s=S(); s.lathe([(0,-.5),(.55,-.5),(.58,-.4),(.36,-.28),(.26,-.1),(.3,.12),(.2,.24),(0,.28)],seg=26); m.add('root',s,gilt())
@piece
def Barrel(m):
    s=S(); s.lathe([(0,-.7),(.45,-.66),(.62,-.4),(.6,.2),(.52,.9),(.55,1.2),(.7,1.3),(.7,1.42),(.5,1.42),(.42,1.1),(.4,0),(0,0)],seg=36); m.add('root',s,lambda p,n: mix('a13a46','f0765e',.5+.5*n.x),kind='gloss'); s=S(); [s.torus((0,y,0),r,.05) for y,r in((-.4,.62),(.3,.6),(.95,.53),(1.36,.7))]; m.add('root',s,gilt()); slat(m,(0,.62,.57),(.5,.3,.05),'fff1cf',(.05,0,0),.015,kind='paper')
@piece
def Wheel(m):
    s=S(); s.torus((0,0,0),.48,.07,(0,0,pi/2),36,10); m.add('root',s,WOOD); s=S(); s.ball((0,0,0),(.24,.24,.24)); s.torus((0,0,0),.42,.025,(0,0,pi/2),36,8); [s.tube([(0,0,0,.035),(0,.45*sin(tau*k/6),.45*cos(tau*k/6),.03)],7) for k in range(6)]; m.add('root',s,gilt())
@piece
def Burner(m):
    s=S(); s.lathe([(0,0),(1.0,0),(1.04,.08),(.9,.16),(.74,.1),(0,.06)],seg=40); m.add('root',s,DARK,kind='metal'); s=S(); s.torus((0,.12,0),.9,.05); [s.ball((.9*cos(tau*k/8),.16,.9*sin(tau*k/8)),.12,seg=10) for k in range(8)]; m.add('root',s,gilt()); s=S(); s.torus((0,.09,0),.5,.05); m.add('root',s,'ff8a3a',glow=1,ao=0)
@piece
def Shelf(m):
    # Faces +X; books lean every which way.
    random.seed(4); s=S(); s.box((-.28,1.6,0),(.14,3.2,2.4)); s.box((0,1.6,-1.17),(.7,3.2,.12)); s.box((0,1.6,1.17),(.7,3.2,.12)); s.box((0,3.24,0),(.84,.16,2.6)); s.box((0,.08,0),(.84,.16,2.6)); [s.box((0,.16+k*.76,0),(.66,.08,2.3)) for k in range(1,5)]; m.add('root',s,WOOD,bevel=.025)
    for k in range(4):
        z=-1.05
        while z<1.0:
            w=random.uniform(.09,.2); h=random.uniform(.42,.62); t=random.uniform(-.1,.1); c=random.choice(['c9505c','3f8d9c','dca03f','7a58a0','7f9f56','e8dcc4','46588f']); s=S(); s.box((.04,.2+k*.76+h/2,z+w/2),(.46,h,w*.9),(t,0,0)); m.add('root',s,c,bevel=.012,kind='cloth'); s=S(); s.box((.275,.2+k*.76+h*.72,z+w/2),(.015,.05,w*.86),(t,0,0)); m.add('root',s,gilt()); z+=w+.012
@piece
def Lectern(m):
    s=S(); s.lathe([(0,0),(.46,0),(.48,.1),(.3,.2),(.13,.34),(.12,.8),(.26,.98),(0,1.0)],seg=24); m.add('root',s,DARK,kind='gloss'); slat(m,(0,1.1,0),(1.1,.09,.8),WOOD,(.25,0,0))
    for x in(-1,1): 
        s=S(); s.ball((.27*x,1.2,0),(.56,.2,.7),(.25,0,.12*x)); m.add('root',s,lambda p,n: mix('dcc698','fffaf0',.5+.5*n.y),kind='paper'); s=S(); [s.box((.27*x,1.305+.055*k,.16-.13*k),(.34,.006,.02),(.25,0,.05*x)) for k in range(4)]; m.add('root',s,'8a7a90',kind='paper')
@piece
def Board(m):
    # Cork, a little roof, and more paper than cork.
    for x in(-1.62,1.62):
        s=S(); s.lathe([(0,0),(.3,0),(.32,.12),(.19,.26),(.12,.42),(.11,2.7),(.17,2.84),(.12,2.98),(0,3.0)],(x,0,0),seg=20); m.add('root',s,DARK,kind='gloss'); s=S(); s.torus((x,.34,0),.17,.035); s.torus((x,2.8,0),.16,.035); s.ball((x,3.1,0),.24); m.add('root',s,gilt())
    slat(m,(0,1.72,-.02),(3.1,1.92,.1),lambda p,n: mix('9a6238','d9a468',max(0,min(1,.55+.25*sin(p.x*31+sin(p.y*17)*2)*sin(p.y*29)))),b=.02,kind='cloth')
    for y in(.76,2.68): slat(m,(0,y,.02),(3.3,.16,.22),WOOD,b=.04)
    for x in(-1.52,1.52): slat(m,(x,1.72,.02),(.16,1.9,.22),WOOD,b=.04)
    for sx in(-1,1): slat(m,(.92*sx,3.06,.1),(2.0,.12,.95),'c2584f',(.18,0,-.2*sx),.04)
    s=S(); s.lathe([(0,-.1),(.4,-.08),(.43,0),(.4,.08),(0,.08)],(0,3.02,.52),(pi/2,0,0),36); m.add('root',s,DARK,kind='gloss'); face(m,(0,3.02,.6),.35)
    random.seed(11); C=['fff1d6','ffe2b8','f7e8ff','e2f4ee','ffd9d0','fff6e6']
    for i in range(15):
        x=-1.2+.6*(i%5)+random.uniform(-.09,.09); y=2.3-.58*(i//5)+random.uniform(-.06,.06); t=random.uniform(-.16,.16); w=random.uniform(.4,.52); h=random.uniform(.42,.56); z=.055+.012*(i%3)
        slat(m,(x,y,z),(w,h,.016),C[i%6],(random.uniform(-.09,0),0,t),.005,kind='paper')
        s=S(); [s.box((x-.02*k,y+.08-.09*k,z+.016),(w*(.66-.12*k),.026,.008),(-.04,0,t)) for k in range(3)]; m.add('root',s,'7d6a88',kind='paper')
        s=S(); s.ball((x,y+h*.42,z+.035),.075,seg=10); m.add('root',s,['e2566c','55b0bf','f0b048','8a6fd0'][i%4],kind='gloss')
    s=S(); s.lathe([(0,.0),(.09,0),(.13,.05),(.12,.2),(.05,.32),(0,.33)],(1.95,1.5,.12),seg=16); m.add('root',s,'ffcf66',glow=.8,kind='gloss'); s=S(); s.tube([(1.62,2.1,.02,.03),(1.8,2.16,.06,.028),(1.95,2.05,.12,.025),(1.95,1.84,.12,.022)],8); m.add('root',s,gilt())

# Small things that people hand to each other. Centred on the grip, about as big as a hand.
def sheet(m,w,h,c,bend=.10,kind='paper',glow=.12):
    n=12; s=S()
    for i in range(n): y=-h/2+h*(i+.5)/n; s.box((0,y,bend*(y/h*2)**2),(w,h/n*1.10,.022),(atan(8*bend*y/h/h),0,0))
    m.add('root',s,c,kind=kind,glow=glow)
def lines(m,rows,c='6a5a86',z=.022,thick=.022,bend=.10,h=.8):
    s=S(); [s.box((x,y,z+bend*(y/h*2)**2),(w,thick,.012),(atan(8*bend*y/h/h),0,0)) for x,y,w in rows]; m.add('root',s,c,kind='paper')
@piece
def Form(m):
    # Sixty seconds, payable to the Calendar. Sign here.
    sheet(m,.62,.84,'fff6e2'); lines(m,[(-.04,.30,.36)],'c33a55',thick=.05); lines(m,[(-.02+.03*(i%2),.19-.075*i,.44-.06*(i%2)) for i in range(5)]); lines(m,[(-.08,-.30,.34)],'2a2344',thick=.014)
    s=S(); s.lathe([(0,0),(.075,0),(.082,.016),(.06,.03),(0,.024)],(.2,-.28,.045),(pi/2,0,0),20,wave=lambda a,y:1+.09*sin(a*5)); m.add('root',s,'d92f49',kind='gloss',glow=.2)
@piece
def Cloth(m):
    # A clean strip of linen, folded over once.
    for i,(x,t) in enumerate(((-.05,.12),(.06,-.10))):
        s=S(); s.box((x,.10-.20*i,.03*i),(.16,.62-.12*i,.035),(.12-.24*i,0,t)); m.add('root',s,['fffdf6','f1e8f4'][i],bevel=.014,kind='cloth',glow=.15)
    s=S(); s.torus((0,.36,.01),.10,.035,(0,0,0)); m.add('root',s,'fffaf0',kind='cloth')
@piece
def Crayon(m):
    # Thirty years old, drawn with the tongue out. One square is still white.
    random.seed(3); sheet(m,.86,.74,'fff3d2',.05); C=['ff8a9a','8fd0ff','ffd36a','a8e08a','d3a8ff','ffb27a']
    for r in range(4):
        for c in range(6):
            s=S(); s.box((-.33+.132*c,.12-.135*r,.024+.05*((.12-.135*r)/.37)**2),(.112,.112,.014),(0,0,random.uniform(-.06,.06))); m.add('root',s,'fffdf8' if (r,c)==(2,2) else C[(r*5+c*2)%6],kind='paper',glow=.1)
    s=S(); s.torus((-.066,-.15,.045),.088,.014,(pi/2,0,0),26,8); m.add('root',s,'e02f45',glow=.3)
    lines(m,[(-.05,.27,.5)],'e02f45',thick=.06,bend=.05,h=.74)
@piece
def Page(m):
    # Cut out along the dotted line, very neatly.
    sheet(m,.60,.82,'fff7e4',.14); lines(m,[(-.10,.29,.26)],'c98a2a',thick=.05,bend=.14); lines(m,[(-.17,.14-.16*i,.07) for i in range(3)],'c98a2a',thick=.06,bend=.14); lines(m,[(.05,.14-.16*i,.28-.05*i) for i in range(3)],bend=.14)
    s=S(); [s.box((.29,-.36+.09*i,.02),(.012,.05,.02)) for i in range(9)]; m.add('root',s,'8a7a9c',kind='paper')
@piece
def Glove(m):
    s=S(); s.lathe([(0,-.30),(.13,-.30),(.15,-.27),(.12,-.12),(.13,-.02),(0,.0)],seg=22); s.ball((0,.05,0),(.30,.32,.17))
    for i,(x,h,t) in enumerate(((-.11,.20,.22),(-.035,.26,.06),(.045,.25,-.08),(.115,.19,-.24))): s.tube([(x,.12,0,.05),(x*1.25,.12+h*.6,0,.048),(x*1.4,.12+h,0,.034)],10)
    s.tube([(.12,-.02,0,.05),(.21,.07,.03,.046),(.24,.16,.05,.034)],10); m.add('root',s,'c9854a',kind='cloth')
    s=S(); s.torus((0,-.29,0),.145,.028); m.add('root',s,'8a4f2c',kind='cloth'); s=S(); s.box((0,.05,.09),(.022,.20,.012)); s.box((0,.0,.09),(.10,.022,.014)); m.add('root',s,'fff0b8',glow=.4)
@piece
def Cog(m):
    s=S(); s.lathe([(.07,-.05),(.24,-.05),(.25,0),(.24,.05),(.07,.05),(.06,0),(.07,-.05)],(0,0,0),(pi/2,0,0),40); [s.box((.28*sin(tau*i/10),.28*cos(tau*i/10),0),(.085,.10,.09),(0,0,-tau*i/10)) for i in range(10)]; m.add('root',s,gilt(),kind='metal')
    s=S(); s.ball((-.075,.125,.052),.03); s.ball((.075,.125,.052),.03); [s.ball((.15*sin(a),-.0-.15*cos(a),.052),.022) for a in[-.9+.2*i for i in range(10)]]; m.add('root',s,'6a3a1c',kind='gloss')
@piece
def Marker(m):
    # A bookmark, by somebody who stopped at page nine.
    s=S(); s.box((0,.04,0),(.17,.62,.022)); m.add('root',s,'b83a5c',bevel=.008,kind='cloth'); s=S(); s.torus((0,.0,.016),.055,.014,(pi/2,0,0),20,8); s.box((0,.20,.014),(.10,.02,.012)); s.box((0,-.16,.014),(.10,.02,.012)); m.add('root',s,gilt())
    s=S(); [s.tube([(0,.35,0,.012),(-.03+.02*i,.44,.01*i,.012),(-.06+.04*i,.52,0,.008)],6) for i in range(4)]; m.add('root',s,'ffd98a',kind='cloth')
@piece
def Chart(m):
    # One road, one house.
    sheet(m,.80,.60,'f3dfb0',.06); s=S(); [s.ball((-.28+.075*i,-.14+.05*i+.05*sin(i*1.4),.035),.026) for i in range(7)]; m.add('root',s,'c4553a',kind='paper'); s=S(); s.box((.26,.13,.04),(.10,.08,.02)); m.add('root',s,'5b88c4',kind='paper'); s=S(); s.box((.26,.19,.04),(.075,.075,.02),(0,0,pi/4)); m.add('root',s,'d9503f',kind='paper')
    for y in(-.31,.31): s=S(); s.lathe([(0,-.45),(.03,-.45),(.034,0),(.03,.45),(0,.45)],(0,y,.06),(0,0,pi/2),12); m.add('root',s,'dcb877',kind='paper')
@piece
def Button(m):
    s=S(); s.lathe([(0,-.03),(.20,-.03),(.235,.0),(.225,.045),(.18,.03),(0,.02)],(0,0,0),(pi/2,0,0),40); m.add('root',s,lambda p,n: mix('4a2a8c','ff9a5a',.5+p.y*2.2),kind='gloss',glow=.25); s=S(); [s.ball((x,y,.024),.034) for x in(-.05,.05) for y in(-.05,.05)]; m.add('root',s,'2a1748')
@piece
def Stub(m):
    # A red crayon, worn right down and bitten.
    s=S(); s.lathe([(0,-.20),(.075,-.20),(.08,-.17),(.08,.10),(.055,.13),(.03,.22),(0,.235)],seg=20); m.add('root',s,'e5394c',kind='gloss'); s=S(); s.lathe([(.082,-.12),(.084,-.12),(.084,.05),(.082,.05)],seg=20); m.add('root',s,'fff0d0',kind='paper'); s=S(); s.torus((0,-.08,0),.082,.009); s.torus((0,.02,0),.082,.009); m.add('root',s,'2d2247')
@piece
def Candle(m):
    s=S(); s.lathe([(0,-.28),(.05,-.28),(.05,.20),(.035,.225),(0,.22)],seg=18); m.add('root',s,'fff6ec',kind='gloss'); s=S(); [s.torus((0,-.22+.095*i,0),.050,.017,(.35,0,0),20,8) for i in range(5)]; m.add('root',s,'ff7fa0',kind='gloss'); s=S(); s.tube([(0,.21,0,.009),(.005,.25,0,.009),(.015,.29,0,.007)],6); m.add('root',s,'4a3040')
@piece
def Cup(m):
    s=S(); s.lathe([(0,-.10),(.09,-.10),(.10,-.07),(.17,.0),(.20,.12),(.185,.12),(.155,.01),(0,-.05)],seg=30); s.torus((.21,.03,0),.065,.02,(pi/2,0,0),18,8); m.add('root',s,'fff5ea',kind='gloss'); s=S(); s.lathe([(0,.06),(.174,.06),(.174,.075),(0,.078)],seg=24); m.add('root',s,'a8602f',kind='gloss'); s=S(); s.torus((0,.12,0),.193,.011); m.add('root',s,gilt())

if __name__=='__main__':
    reset(); objs=[]
    for fn in made:
        m=Model(fn.__name__); fn(m); m.bake(16,.5); m.join(); o=[c for c in bpy.data.objects if c.parent==m.root and c.type=='MESH'][0]
        o.parent=None; bpy.data.objects.remove(m.root); o.name=fn.__name__; o.data.name='prop_'+o.name; objs.append(o)
    print('props',{o.name:sum(len(p.vertices)-2 for p in o.data.polygons) for o in objs})
    export(os.path.join(OUT,'props.glb'),objs)
    if '--shots' in sys.argv:
        for i,o in enumerate(objs): o.location=V(((i%9-4)*3.4,3.6*(3-i//9)-1.0+(1.5 if o.name in('Gate','GemDye','Claw','TowerHead','Mirror','Hub','Barrel','Wheel','Envelope','BellDye') else 0),0)); o.rotation_euler=(0,0,.35)
        lamp('SUN',(-6,9,7),3.4,'fff0d8',.12,(0,0,0)); shoot(os.path.join(sys.argv[-1],'props.png'),(0,9,40),(0,5.8,0),42,(1500,760),10)
