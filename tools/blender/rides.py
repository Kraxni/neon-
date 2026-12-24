"""Vehicles, pursuers and hazards of the big moments: python rides.py [--shots folder]
Everything rests on y=0 and faces -Z unless a note says otherwise."""
from props import *
made.clear()
CREAM=lambda p,n: mix('d9c3b4','fff8ec',.55+.45*n.y)
BRASSY=gilt('8a4f24','f3b45a')
def ring12(m,p,r,rot,paint='3b2440',big=.13,small=.07,piv='root'):
    q=Matrix.Translation(p)@turn(rot); s=S()
    for i in range(12): a=tau*i/12; s.ball(tuple(q@Vector((sin(a)*r,0,-cos(a)*r))),big if i%3==0 else small,seg=10)
    m.add(piv,s,paint,kind='gloss')
@piece
def Saucer(m):
    s=S(); s.lathe([(0,.1),(.5,.1),(.56,.02),(.66,.02),(.72,.12),(1.02,.3),(1.2,.46),(1.24,.5),(1.18,.53),(.98,.38),(.7,.22),(.4,.19),(0,.19)],seg=56,wave=lambda a,y: 1+.018*cos(12*a)*max(0,(y-.2)*3)); m.add('root',s,lambda p,n: mix('c9d6ec','fffdf6',.5+.5*n.y),kind='gloss')
    s=S(); s.torus((0,.505,0),1.21,.028,seg=56); s.torus((0,.26,0),.8,.014,seg=48,sides=6); m.add('root',s,gilt())
    s=S()
    for i in range(12): a=tau*i/12; s.ball((cos(a)*1.0,.425,sin(a)*1.0),(.16,.05,.16),(0,0,0),10)
    m.add('root',s,'3f6fc4',kind='gloss')
@piece
def Sugar(m):
    random.seed(3)
    for x,y,z,r,k in((-.42,.4,.1,.25,.8),(.44,.36,-.05,-.3,.72),(.02,1.05,.02,.7,.66)):
        s=S(); s.box((x,y,z),(k,k,k),(0,r,0)); m.add('root',s,lambda p,n: mix('8a4a2c','e0a062',.5+.5*n.y),bevel=.06,kind='stone')
        s=S(); [s.ball((x+random.uniform(-.3,.3)*k,y+k*.5,z+random.uniform(-.3,.3)*k),.05,seg=6) for _ in range(7)]; m.add('root',s,'ffe2b0',glow=.3)
@piece
def Spoon(m):
    # Lies across the way, four metres of it; the bowl is on the right.
    s=S(); s.tube([(-2.3,.3,0,.1),(-2.1,.32,0,.17),(-1.5,.3,0,.1),(0,.34,0,.09),(1.0,.4,0,.1),(1.35,.4,0,.16)],14); m.add('root',s,BRASSY); s=S(); s.ball((1.95,.38,0),(1.5,.34,1.0)); m.add('root',s,gilt())
    s=S(); s.ball((1.95,.5,0),(1.2,.2,.76)); m.add('root',s,'c9405a',kind='gloss'); s=S(); s.ball((-2.28,.33,0),(.3,.26,.3)); m.add('root',s,'c9405a',kind='gloss')
@piece
def Alarm(m):
    # Radius one, turning about X; the two faces look along X.
    s=S(); s.lathe([(0,-.42),(.86,-.42),(.97,-.36),(1.0,-.2),(1.0,.2),(.97,.36),(.86,.42),(0,.42)],(0,0,0),(0,0,pi/2),56); m.add('root',s,lambda p,n: mix('8f2438','f0664e',.5+.45*n.y),kind='gloss')
    for k in(-1,1):
        s=S(); s.lathe([(.8,0),(.8,.03),(.6,.03),(.4,.03),(.2,.03),(0,.03)],(k*.42,0,0),(0,0,-k*pi/2),48); m.add('root',s,'fff1cf',kind='paper',glow=.25,ao=.35)
        s=S(); s.torus((k*.43,0,0),.86,.06,(0,0,pi/2),56,12); m.add('root',s,gilt()); ring12(m,(k*.47,0,0),.68,(0,0,-k*pi/2))
        # A face that means it.
        for z in(-.27,.27):
            s=S(); s.ball((k*.46,.17,z),(.07,.3,.24)); m.add('root',s,'2a1734',kind='gloss'); s=S(); s.ball((k*.5,.24,z-.04),(.04,.1,.08)); m.add('root',s,'ffffff',glow=.8)
            s=S(); s.limb([(k*.48,.44,z*1.75,.035),(k*.48,.31,z*.45,.05)],8); m.add('root',s,'4a2236',kind='gloss')
        s=S(); s.ball((k*.46,-.27,0),(.07,.3,.5)); m.add('root',s,'5a1c36',kind='gloss')
        s=S(); [s.box((k*.49,-.16,-.16+.107*i),(.05,.09,.085)) for i in range(4)]; m.add('root',s,'fff8e8',bevel=.015,kind='gloss')
    s=S()
    for i in range(18): a=tau*i/18; s.box((0,cos(a)*1.01,sin(a)*1.01),(.7,.1,.14),(a,0,0))
    m.add('root',s,BRASSY,bevel=.02)
@piece
def Bell(m):
    s=S(); s.lathe([(0,.55),(.14,.53),(.36,.42),(.5,.2),(.54,0),(.58,-.03),(.5,-.05),(0,-.02)],seg=36); m.add('root',s,gilt()); s=S(); s.ball((0,.6,0),.18); s.limb([(0,-.02,0,.05),(0,-.42,0,.06)],10); m.add('root',s,BRASSY)
@piece
def Cart(m):
    # A wind-up tub: it holds one spirit and has opinions.
    s=S(); s.lathe([(0,.36),(.62,.36),(.78,.46),(.9,.8),(.96,1.02),(1.0,1.06),(.93,1.1),(.86,1.02),(.76,.6),(.6,.5),(0,.5)],seg=40,squash=1.22); m.add('root',s,lambda p,n: mix('1f6f78','5fd0c0',.5+.5*n.y),kind='gloss')
    s=S(); s.torus((0,1.06,0),.98,.05,seg=44,squash=(1,1.22)); [s.ball((.985*cos(tau*i/14),.78,1.2*sin(tau*i/14)*.95),.09,seg=8) for i in range(14)]; m.add('root',s,gilt())
    for z in(-.72,.72):
        s=S(); s.tube([(-.85,.27,z,.05),(.85,.27,z,.05)],8); m.add('root',s,DARK,kind='metal')
        for x in(-.8,.8):
            s=S(); s.torus((x,.27,z),.24,.055,(0,0,pi/2),24,8); s.ball((x,.27,z),(.14,.16,.16)); m.add('root',s,BRASSY); s=S(); [s.tube([(x,.27,z,.025),(x,.27+.23*cos(tau*k/5),z+.23*sin(tau*k/5),.025)],6) for k in range(5)]; m.add('root',s,gilt())
    s=S(); s.limb([(0,.75,1.12,.06),(0,.75,1.5,.06)],10); s.torus((-.2,.75,1.56),.18,.05,(0,0,0),22,8); s.torus((.2,.75,1.56),.18,.05,(0,0,0),22,8); m.add('root',s,gilt())
    s=S(); s.ball((0,.86,-1.16),(.36,.36,.2)); m.add('root',s,'fff0b4',glow=.95); s=S(); s.torus((0,.86,-1.18),.19,.035,(pi/2,0,0)); m.add('root',s,gilt())
@piece
def Buffer(m):
    for k in range(6): slat(m,(-.625+.25*k,.52,0),(.252,.3,.22),'d8473f' if k%2 else 'fff0d8',b=.012,kind='gloss')
    for x in(-.5,.5): slat(m,(x,.3,.02),(.16,.6,.2),DARK); s=S(); s.ball((x,.52,.2),(.26,.26,.16)); m.add('root',s,gilt())
@piece
def Stopper(m):
    # Too tall to jump: a brass pillar with a red lamp.
    s=S(); s.lathe([(0,0),(.52,0),(.54,.12),(.34,.24),(.28,.5),(.28,1.7),(.36,1.84),(.44,1.9),(.44,2.0),(0,2.0)],seg=28); m.add('root',s,BRASSY); s=S(); s.torus((0,.9,0),.29,.05); s.torus((0,1.4,0),.29,.05); m.add('root',s,'c0473c',kind='gloss')
    s=S(); s.ball((0,2.2,0),(.56,.56,.56)); m.add('root',s,'ff5d48',glow=.8)
@piece
def Piston(m):
    # Hangs from y=0 downwards to -1; the rod goes on up.
    s=S(); s.lathe([(0,-.0),(1.0,0),(1.05,.08),(1.05,.7),(.95,.82),(.5,.95),(.34,1.05),(.34,1.3),(0,1.3)],seg=48); m.add('root',s,lambda p,n: mix('7c4632','e6a066',.5+.5*n.y),kind='metal'); s=S(); s.lathe([(0,1.2),(.24,1.2),(.24,7.0),(0,7.0)],seg=20); m.add('root',s,gilt('8e8aa0','f2eef8'))
    s=S(); [s.ball((.92*cos(tau*i/12),.86,.92*sin(tau*i/12)),.13,seg=8) for i in range(12)]; s.torus((0,.4,0),1.05,.05,seg=44); m.add('root',s,gilt()); s=S(); s.torus((0,.02,0),.96,.05,seg=44,sides=8); m.add('root',s,'ff6a3d',glow=.75)
@piece
def Tome(m):
    # A closed book lying flat, spine to the left.
    s=S(); s.box((0,.05,0),(2.0,.1,2.7)); s.box((0,.61,0),(2.0,.1,2.7)); s.box((-.98,.33,0),(.12,.62,2.7)); m.add('root',s,lambda p,n: mix('4f2a6e','a565c4',.5+.5*n.y),bevel=.03,kind='cloth')
    s=S(); s.box((.02,.33,0),(1.84,.48,2.54)); m.add('root',s,lambda p,n: 'fff3da' if int(p.y*46)%2 else 'dcc9ae',kind='paper'); s=S(); [s.box((-1.02,.33,z),(.09,.66,.09)) for z in(-.95,-.6,.6,.95)]; [s.box((x*.88,.665,z*1.22),(.2,.03,.24)) for x in(-1,1) for z in(-1,1)]; s.torus((0,.665,0),.42,.03,seg=32,sides=6); s.ball((0,.665,0),(.4,.05,.4)); m.add('root',s,gilt())
@piece
def Quill(m):
    # Points down -Y, three metres long, centred.
    s=S(); s.tube([(0,-1.6,0,.01),(0,-1.4,0,.05),(0,-.6,0,.06),(.06,.6,0,.045),(.22,1.7,0,.015)],8); m.add('root',s,'fff0d2',kind='gloss'); out=[(0,-.7)]+[(.42*sin(pi*(t/9)**.7)*(1+.12*(t%2))+.06*t/9,-.7+2.4*t/9) for t in range(1,10)]+[(.24,1.85)]+[(-.36*sin(pi*(t/9)**.7)*(1+.1*(t%2))+.06*t/9,-.7+2.4*t/9) for t in range(9,0,-1)]
    s=S(); s.plate(out,.05); m.add('root',s,lambda p,n: mix('5b3fa0','f39ac8',max(0,min(1,(p.y+.7)/2.4))),kind='leaf')
@piece
def Brolly(m):
    # Handle at the origin, canopy two metres up.
    s=S(); s.lathe([(0,2.62),(.5,2.52),(1.0,2.22),(1.34,1.82),(1.3,1.8),(.95,2.14),(.48,2.42),(0,2.5)],seg=64,wave=lambda a,y: 1-.07*abs(sin(4*a))*max(0,(2.5-y)*1.3)); m.add('root',s,lambda p,n: (mix('b8322f','ff6a4e',.5+.5*n.y) if int(math.floor((math.atan2(p.z,p.x)/tau+1)*8))%2 else mix('d8b486','fff2d4',.5+.5*n.y)),kind='cloth')
    s=S(); s.tube([(0,.12,0,.035),(0,2.8,0,.03)],10); s.ball((0,2.8,0),.13); [s.tube([(0,2.42,0,.014),(1.3*cos(tau*i/8+tau/16)*.93,1.84,1.3*sin(tau*i/8+tau/16)*.93,.014)],6) for i in range(8)]; m.add('root',s,gilt())
    s=S(); s.tube([(0,.2,0,.055),(0,.02,0,.06),(.05,-.12,0,.06),(.17,-.16,0,.06),(.26,-.06,0,.055),(.27,.02,0,.04)],10); m.add('root',s,WOOD,kind='gloss')
@piece
def Thunder(m):
    random.seed(9); s=S()
    for i in range(13): a=tau*i/13; s.ball((cos(a)*1.0,.1+.25*sin(i*2.1),sin(a)*.7),random.uniform(.8,1.15),seg=16)
    s.ball((0,.3,0),(2.0,1.3,1.4)); m.add('root',s,lambda p,n: mix('2c3058','8f9acb',.5+.5*n.y),fuse=.07,smooth=5,tris=2600)
    for x in(-.4,.35): s=S(); s.plate([(0,0),(.22,0),(.1,-.42),(.3,-.42),(-.12,-1.1),(.02,-.56),(-.16,-.56)],.09,(x,-.32,.25*x)); m.add('root',s,'fff07a',glow=.95)
    for x in(-.32,.32): s=S(); s.ball((x,.32,.74),(.26,.32,.14)); m.add('root',s,'fff6d8',glow=.7); s=S(); s.ball((x*.86,.29,.82),(.11,.15,.08)); m.add('root',s,'1b1838',kind='gloss')
    for k in(-1,1): s=S(); s.limb([(k*.52,.62,.74,.045),(k*.18,.5,.8,.06)],8); m.add('root',s,'1f2148')
@piece
def Turntable(m):
    # Radius one: a tram roof, a compass and a carousel, in one round deck.
    s=S(); s.lathe([(0,-.12),(.7,-.12),(.95,-.07),(1.0,-.045),(1.0,-.004),(.985,0),(0,0)],seg=96); m.add('root',s,lambda p,n: mix('6a2c33','c0473c',.5+.5*n.y),kind='gloss')
    for i in range(19):
        z=-.9+.1*i; w=math.sqrt(max(0,.93**2-z*z)); slat(m,(0,-.002,z),(2*w,.014,.094),['c79a68','b5834f','d8b07c','a9764a'][i*7%4],b=.004,kind='matte')
    s=S(); s.torus((0,.004,0),.94,.012,seg=96,sides=8); s.torus((0,.007,0),.5,.008,seg=72,sides=6); s.torus((0,-.05,0),1.0,.014,seg=96,sides=8); [s.ball((cos(tau*i/32)*1.005,-.028,sin(tau*i/32)*1.005),.024,seg=8) for i in range(32)]; m.add('root',s,gilt())
    s=S(); [s.plate([(0,0),(.05,.13),(0,.46),(-.05,.13)],.008,(0,.009,0),(-pi/2,tau*i/8,0)) for i in range(8)]; m.add('root',s,'7886b0',kind='gloss')
    s=S(); s.lathe([(0,-.5),(.1,-.48),(.2,-.34),(.34,-.22),(.62,-.13),(0,-.1)],seg=48); m.add('root',s,DARK,kind='metal'); s=S(); s.ball((0,-.56,0),(.16,.2,.16)); m.add('root',s,'ffe67a',glow=.9)
@piece
def Liftdeck(m):
    # Radius one: a clock face that has been put to work.
    s=S(); s.lathe([(0,-.1),(.8,-.1),(.97,-.06),(1.0,-.03),(.99,0),(.93,0),(.92,.001),(.62,.001),(.6,.001),(.34,.001),(.32,.001),(0,.001)],seg=96); m.add('root',s,lambda p,n: (mix('c48f8c','fff0dc',.55 if .33<math.hypot(p.x,p.z)<.61 else 1) if n.y>.5 and math.hypot(p.x,p.z)<.925 else mix('4a1d33','9a3d58',.5+.5*n.y)),kind='stone')
    s=S(); s.torus((0,.003,0),.92,.014,seg=96,sides=8); s.torus((0,.002,0),.6,.007,seg=72,sides=6)
    for i in range(12):
        a=tau*i/12; s.box((sin(a)*.78,.002,-cos(a)*.78),(.028 if i%3 else .05,.012,.15 if i%3 else .22),(0,-a,0))
    m.add('root',s,gilt()); s=S(); [s.box((cos(tau*i/24)*.985,-.045,sin(tau*i/24)*.985),(.07,.07,.09),(0,-tau*i/24,0)) for i in range(24)]; m.add('root',s,BRASSY,bevel=.01)
    for i in range(4):
        a=tau*i/4+tau/8; s=S(); s.torus((cos(a)*.99,.02,sin(a)*.99),.035,.012,(0,-a,0),18,8); m.add('root',s,gilt('8e8aa0','f2eef8'))
    s=S(); s.ball((0,-.12,0),(.5,.2,.5)); m.add('root',s,DARK,kind='metal')
@piece
def Barrier(m):
    # A crossing pole along X, one metre long, stretched in the game.
    for k in range(10): s=S(); s.lathe([(0,-.05),(.11,-.05),(.11,.05),(0,.05)],(-.45+.1*k,0,0),(0,0,pi/2),18); m.add('root',s,'d8473f' if k%2 else 'fff0d8',kind='gloss')
@piece
def Lamppost(m):
    s=S(); s.lathe([(0,-4),(.3,-4),(.22,-3.4),(.1,-3),(.08,3.2),(.14,3.4),(0,3.4)],seg=18); m.add('root',s,DARK,kind='metal'); s=S(); s.lathe([(0,3.4),(.26,3.5),(.34,4.05),(.1,4.35),(0,4.5)],seg=16); m.add('root',s,'ffe6a0',glow=.9); s=S(); s.torus((0,3.48,0),.27,.04); s.torus((0,4.06,0),.34,.04); m.add('root',s,gilt())
    s=S(); s.box((.75,1.9,0),(1.3,.56,.1)); m.add('root',s,'2f5fa8',bevel=.03,kind='gloss'); s=S(); s.box((.7,1.98,.06),(.9,.09,.03)); s.box((.6,1.8,.06),(.7,.08,.03)); m.add('root',s,'fff2d4')
@piece
def Taper(m):
    # A candle on a star.
    s=S(); s.lathe([(0,.16),(.32,.16),(.33,.3),(.3,1.5),(.33,1.62),(.2,1.58),(0,1.5)],seg=26,wave=lambda a,y: 1+.05*sin(3*a+y*6)); m.add('root',s,lambda p,n: mix('b9a5e0','fff2dc',max(0,min(1,p.y/1.5))),kind='skin',glow=.12); s=S(); s.lathe([(0,1.6),(.12,1.7),(.17,1.9),(.08,2.15),(0,2.35)],seg=16); m.add('root',s,'ffd98a',glow=.98)
    s=S(); s.plate([(sin(tau*i/10)*(.78 if i%2==0 else .4),cos(tau*i/10)*(.78 if i%2==0 else .4)) for i in range(10)],.16,(0,.1,0),(-pi/2,0,0)); m.add('root',s,gilt(),bevel=.03)
@piece
def Starbar(m):
    # A low garland across one rail: hop it.
    s=S(); s.tube([(-.85,.75,0,.03),(-.4,.55,0,.03),(0,.5,0,.03),(.4,.55,0,.03),(.85,.75,0,.03)],8); [s.lathe([(0,0),(.12,0),(.06,.1),(.05,.8),(0,.8)],(x,0,0),(0,0,0),12) for x in(-.85,.85)]; m.add('root',s,gilt())
    for x,y in((-.42,.46),(0,.4),(.42,.46)): s=S(); s.plate([(sin(tau*i/10)*(.24 if i%2==0 else .11),cos(tau*i/10)*(.24 if i%2==0 else .11)) for i in range(10)],.09,(x,y,0)); m.add('root',s,'ffe39a',glow=.85)
@piece
def Pencil(m):
    # Lies along Z, tip forward; a spirit rides it like a plank.
    s=S(); s.lathe([(0,-1.5),(.27,-1.5),(.27,1.0),(0,1.0)],(0,.3,0),(-pi/2,0,0),6); m.add('root',s,lambda p,n: mix('c9772a','ffd05c',.5+.5*n.y),bevel=.02,kind='gloss'); s=S(); s.lathe([(.26,0),(.09,.52),(0,.52),(0,0)],(0,.3,-1.0),(-pi/2,0,0),18); m.add('root',s,'f2d2a4',kind='matte'); s=S(); s.cone((0,.3,-1.62),.26,.095,.0,(-pi/2,0,0),16); m.add('root',s,'33284a',kind='gloss')
    s=S(); s.lathe([(0,0),(.285,0),(.285,.24),(0,.24)],(0,.3,1.72),(-pi/2,0,0),24); m.add('root',s,gilt('8e8aa0','f2eef8')); s=S(); s.ball((0,.3,1.86),(.52,.52,.5)); m.add('root',s,'ef7f9c')
@piece
def Blot(m):
    s=S(); s.ball((0,.34,0),(1.3,.95,1.2)); s.ball((.55,.16,.2),(.7,.4,.6)); s.ball((-.55,.2,-.2),(.7,.46,.7)); s.ball((.1,.16,.6),(.6,.36,.5)); s.limb([(.1,.7,0,.2),(.18,1.1,.02,.1),(.32,1.3,.02,.05)],12); m.add('root',s,lambda p,n: mix('0e0b22','4a3f86',max(0,n.y)),fuse=.05,smooth=5,tris=1800,kind='gloss')
    for x in(-.22,.24): s=S(); s.ball((x,.5,.5),(.2,.26,.12)); m.add('root',s,'fff6e8',glow=.6); s=S(); s.ball((x+.02,.48,.56),(.09,.13,.06)); m.add('root',s,'0e0b22',kind='gloss')
@piece
def Clip(m):
    # A paper clip standing across the line: hop it.
    s=S(); s.tube([(-.8,.12,0,.05),(.55,.12,0,.05),(.78,.3,0,.05),(.55,.62,0,.05),(-.62,.62,0,.05),(-.78,.48,0,.05),(-.62,.32,0,.05),(.4,.32,0,.05)],10); m.add('root',s,gilt('5a68b0','c4d0ff'))
@piece
def Rubber(m):
    # The eraser: two wide, one tall, one and a half deep, in a paper sleeve.
    s=S(); s.box((0,.5,-.18),(1.9,.94,1.1)); m.add('root',s,lambda p,n: mix('c95f80','ffb3c2',.5+.5*n.y),bevel=.13); [slat(m,(-.8+.4*k,.5,.36),(.401,1.04,.8),'3f59b8' if k%2==0 else 'fff2dc',b=.015,kind='paper') for k in range(5)]
    for x in(-.42,.42): s=S(); s.ball((x,.62,-.74),(.34,.4,.1)); m.add('root',s,'fffaf0',glow=.4); s=S(); s.ball((x*.86,.58,-.8),(.15,.2,.06)); m.add('root',s,'2a1734',kind='gloss'); s=S(); s.limb([(x*1.5,.9,-.76,.035),(x*.5,.8,-.79,.05)],8); m.add('root',s,'8a2f50')
    s=S(); s.ball((0,.3,-.74),(.7,.12,.08)); m.add('root',s,'7a2444',kind='gloss')
@piece
def Cog(m):
    # Radius one, thin along Y.
    s=S(); out=[]
    for i in range(16):
        a=tau*i/16; [out.append((cos(a+d)*r,sin(a+d)*r)) for d,r in((-.10,.84),(-.075,1.0),(.075,1.0),(.10,.84))]
    s.plate(out,.16,(0,0,0),(pi/2,0,0)); m.add('root',s,BRASSY,bevel=.015); s=S(); s.torus((0,.08,0),.66,.03,seg=48,sides=8); s.torus((0,-.08,0),.66,.03,seg=48,sides=8); s.ball((0,0,0),(.42,.34,.42)); m.add('root',s,gilt()); s=S(); [s.ball((cos(tau*i/6)*.42,0,sin(tau*i/6)*.42),(.2,.19,.2),seg=14) for i in range(6)]; m.add('root',s,DARK,kind='metal')
@piece
def Weight(m):
    s=S(); s.lathe([(0,0),(.7,0),(.8,.1),(.8,1.5),(.7,1.62),(.3,1.7),(.14,1.9),(0,1.9)],seg=36); m.add('root',s,BRASSY); s=S(); s.torus((0,.2,0),.8,.05); s.torus((0,1.4,0),.8,.05); s.torus((0,2.05,0),.18,.05,(pi/2,0,0)); m.add('root',s,gilt()); face(m,(0,.8,.79),.42,(pi/2,0,0))
@piece
def Hoop(m):
    # Radius one, facing Z.
    s=S(); s.torus((0,0,0),1.0,.045,(pi/2,0,0),64,10); m.add('root',s,gilt()); s=S(); s.torus((0,0,0),.93,.02,(pi/2,0,0),64,8); m.add('root',s,'fff2b8',glow=.98)
    s=S(); [s.ball((cos(tau*i/8),sin(tau*i/8),0),.15,seg=10) for i in range(8)]; m.add('root',s,'c0473c',kind='gloss')
@piece
def Chevron(m):
    s=S(); [s.plate([(-.8,-.2),(0,.4),(.8,-.2),(.8,-.55),(0,.05),(-.8,-.55)],.05,(0,.04,.75*k),(-pi/2,0,0)) for k in(-1,0,1)]; m.add('root',s,'ffe27a',glow=.95)

if __name__=='__main__':
    reset(); objs=[]
    for fn in made:
        m=Model(fn.__name__); fn(m); m.bake(16,.6); m.join(); o=[c for c in bpy.data.objects if c.parent==m.root and c.type=='MESH'][0]
        o.parent=None; bpy.data.objects.remove(m.root); o.name=fn.__name__; o.data.name='ride_'+o.name; objs.append(o)
    print('rides',{o.name:sum(len(p.vertices)-2 for p in o.data.polygons) for o in objs})
    export(os.path.join(OUT,'rides.glb'),objs)
    if '--shots' in sys.argv:
        for i,o in enumerate(objs): 
            o.location=V(((i%8-3.5)*4.6,5.2*(3-i//8)-2.0,0)); o.rotation_euler=(0,0,.5)
            if o.name in('Cog','Turntable','Liftdeck'): o.rotation_euler=(.9,0,0); o.scale=(1.8,1.8,1.8)
            if o.name=='Alarm': o.rotation_euler=(0,0,-1.1); o.scale=(1.5,1.5,1.5)
            if o.name in('Piston','Lamppost'): o.scale=(.5,.5,.5)
        lamp('SUN',(-6,9,7),3.4,'fff0d8',.12,(0,0,0)); shoot(os.path.join(sys.argv[-1],'rides.png'),(0,13,46),(0,6.4,0),42,(1700,1000),12)
