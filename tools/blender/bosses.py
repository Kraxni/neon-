"""The seven that keep the hours: python bosses.py [names]

Three of them are the hands that were pulled off the great clock. The other
four are what grew in the places where nothing was allowed to be over.
Joints are the ones game/champion.gd bends: body, head, hem, arm_l/r, foot_l/r,
wing_l/r, tip_l/r, jaw, hand, blade_a/b.
"""
import os, sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from husks import *
from husks import VOID
GAP=.78   # the same piece is missing from three rings

def ring_of(m,pv,c,R,t,tilt=-.10,gap=GAP,w=.30,paint=None): broken_ring(m,pv,c,R,t,(tilt,0,0),(gap-w,gap+w),paint)
def drape(m,pv,rows,paint,seg=10,thick=.018,**k):
    """A hanging cloth: rows of (left point, right point), top to bottom, the last ones torn."""
    s=Sketch(); g=[]; n=len(rows)
    for j,(a,b,bow) in enumerate(rows):
        t=j/(n-1); A,B=Vector(a),Vector(b); out=(B-A).cross(Vector((0,-1,0))).normalized(); ring=[]
        for u in range(seg+1):
            v=u/seg; p=A.lerp(B,v)+out*(bow*sin(pi*v)+.05*t*sin(u*2.3+j*.5)); p.y-=(.22*(u%3==1)+.12*(u%4==2)+.07*(u%2))*t**5; ring.append(s.bm.verts.new(TO@p))
        g.append(ring)
    for a,b in zip(g,g[1:]):
        for u in range(seg): s.bm.faces.new((a[u],b[u],b[u+1],a[u+1]))
    s.thick(thick); m.add(pv,s,paint,kind='cloth',ao=.8,**k)
def hand_blade(m,pv,p,length,width,rot,paint,ember=None,thick=.03,ring=True):
    """A clock hand, long enough to be used for something else."""
    L,w=length,width; out=[(-.5*w*.4,0),(.5*w*.4,0),(.5*w*.34,L*.50),(w*.62,L*.60),(w*.50,L*.68),(w*.22,L*.76),(0,L),(-w*.22,L*.76),(-w*.50,L*.68),(-w*.62,L*.60),(-.5*w*.34,L*.50)]
    m.add(pv,Sketch().plate(out,thick,p,rot),paint,bevel=thick*.3,kind='metal'); R=turn(rot).to_3x3(); P=Vector(p)
    if ring: m.add(pv,Sketch().torus(P+R@Vector((0,L*.40,0)),w*.52,w*.11,tuple(turn(rot).to_3x3().to_euler('YXZ')) if False else rot,squash=(1,1),seg=26) if False else Sketch().tube([(*(P+R@Vector((w*.52*sin(a),L*.38+w*.52*cos(a),0))),w*.10) for a in [tau*i/24 for i in range(25)]],7),paint,kind='metal')
    if ember: m.add(pv,Sketch().tube([(*(P+R@Vector((0,L*k,thick*.62))),w*.030*(1.2-k)) for k in (.50,.62,.76,.94)],5),ember,glow=.9); m.add(pv,Sketch().tube([(*(P+R@Vector((0,L*k,-thick*.62))),w*.030*(1.2-k)) for k in (.50,.62,.76,.94)],5),ember,glow=.9)
def lantern(m,pv,p,r,ac,hang=0):
    x,y,z=p; hang and chain(m,pv,(x,y+hang+r*1.3,z),(x,y+r*1.25,z),0,r*.20)
    m.add(pv,Sketch().lathe([(0,r*1.25),(r*.45,r*1.1),(r*1.0,r*.72),(r*.9,r*.62),(0,r*.62)],(x,y,z),seg=6),iron(),flat=True,kind='metal'); m.add(pv,Sketch().lathe([(0,r*.62),(r*.62,r*.60),(r*.72,0),(r*.50,-r*.55),(0,-r*.58)],(x,y,z),seg=6),ac,glow=.85); m.add(pv,Sketch().lathe([(0,-r*.52),(r*.68,-r*.56),(r*.5,-r*.78),(0,-r*1.0)],(x,y,z),seg=6),iron(),flat=True,kind='metal')
    for i in range(3): a=tau*i/3+.3; m.add(pv,Sketch().tube([(x+r*.85*cos(a),y+r*.66,z+r*.85*sin(a),r*.07),(x+r*.66*cos(a),y-r*.56,z+r*.66*sin(a),r*.07)],5),iron(),kind='metal')
def letter(m,pv,p,w,rot,paint=None,seal='8c2f35'):
    p=Vector(p); R=turn(rot).to_3x3(); P=paint or (lambda q,n: mix('8f8778','f0e7d6',clamp(.6+.35*n.y+.35*nz(q,6)))); h=w*.62
    m.add(pv,Sketch().box(p,(w,h,.014),rot),P,kind='paper'); m.add(pv,Sketch().tube([(*(p+R@Vector((-w*.5,h*.5,.010))),.006),(*(p+R@Vector((0,-h*.06,.010))),.006),(*(p+R@Vector((w*.5,h*.5,.010))),.006)],4),'6f675c',kind='paper'); seal and m.add(pv,Sketch().ball(p+R@Vector((0,-h*.06,.012)),(w*.17,w*.17,.02),rot,10),seal,kind='gloss')

# --- Hour one: the thin hand ---------------------------------------------------
def second():
    m=Model('second'); b=m.pivot; b('body','root',(0,1.0,0)); b('head','body',(0,1.86,.02)); b('hem','body',(0,1.12,0))
    two(lambda s,k:(b('arm_'+k,'body',(.25*s,1.70,.02)),b('foot_'+k,'root',(.13*s,1.02,0))))
    A='ff5a48'; body=ash('6a3a3a',.2,1.9); plate=iron('17171d','8a8690',s=2)
    # A cage of hoops with something small going very fast inside it.
    m.add('body',Sketch().limb([(0,1.02,0,.115),(0,1.20,-.01,.085),(0,1.42,-.03,.10),(0,1.66,-.05,.13),(0,1.80,-.03,.07)],16).limb([(-.23,1.70,-.03,.06),(0,1.73,-.07,.10),(.23,1.70,-.03,.06)],12),body,fuse=.018,smooth=3,tris=1500,kind='cloth')
    for i in range(5):
        y=1.24+.085*i; r=.150+.022*i; m.add('body',Sketch().tube([(r*sin(a),y-.05*cos(a),r*.86*cos(a)-.02,.013*(1-.35*abs(a)/2.6)) for a in [-2.6+5.2*j/22 for j in range(23)]],6),bone)
    m.add('body',Sketch().ball((0,1.44,.09),(.10,.13,.08),seg=14),A,glow=.95)
    # Twelve blades for a collar, less two.
    for i in range(13):
        if i in(8,9): continue
        a=lerp_(-1.75,1.75,i/12); l=.42 if i%3==0 else .30; p=Vector((.12*sin(a),1.80+.08*cos(a),-.10)); d=Vector((sin(a),cos(a)*.95,-.42)).normalized(); q=p+d*l; m.add('body',Sketch().tube([(*p,.018),(*(p+d*l*.45),.024),(*q,.002)],5),plate,kind='metal')
    # Two tails of a coat, all the way to the floor.
    for s_ in(-1,1): drape(m,'hem',[((.02*s_-.16*(s_<0),1.12,-.13 if s_<0 else -.13),(.02*s_+.16*(s_>0),1.12,-.13),.02),((-.24 if s_<0 else .01,.86,-.19),(-.01 if s_<0 else .24,.86,-.19),.05),((-.34 if s_<0 else .03,.52,-.32),(-.03 if s_<0 else .34,.52,-.32),.07),((-.40 if s_<0 else .08,.20,-.50),(-.08 if s_<0 else .40,.20,-.50),.06),((-.40 if s_<0 else .14,.02,-.68),(-.14 if s_<0 else .40,.02,-.68),.03)],lambda p,n: mix(body(p,n),A,clamp(.30-p.y)*2.2),8,glow=lambda p,n: .7*clamp(.16-p.y)*5)
    cloak(m,'hem',[(.125,1.16,0),(.17,1.04,0),(.215,.88,0),(.25,.70,-.01)],body,7,.22,40,squash=.86,seed=3,fold=.10,ember=A); m.add('hem',Sketch().torus((0,1.13,0),.135,.022,squash=(1,.86)),bronze())
    nar=lambda a:1+.22*clamp(sin(a))**4+.26*clamp(-sin(a))**5
    dial(m,'head',(0,2.05,.13),.130,.215,.08,A,-.06,2.6,nar,hole=.27,seed=41); cowl(m,'head',(0,2.05,.10),.130,.225,body,.20,(0,.10,-.40),.030,.016,1900); m.add('head',Sketch().tube([(.150*cos(a),2.055+.245*sin(a)*(1+.14*max(0,sin(a))**3+.18*max(0,-sin(a))**4),.145-.045*abs(cos(a)),.014) for a in [tau*i/30 for i in range(31)]],6),bronze())
    def side(s_,k):
        m.add('foot_'+k,Sketch().limb([(.12*s_,1.06,0,.085),(.14*s_,.62,.035,.055),(.14*s_,.56,.03,.060),(.14*s_,.16,-.05,.034)],12),plate,fuse=.014,smooth=2,tris=700,kind='metal'); m.add('foot_'+k,horn([(.14*s_,.20,-.06,.036),(.14*s_,.06,.02,.038),(.14*s_,.015,.26,.004)],8),plate,kind='metal'); m.add('foot_'+k,Sketch().plate([(-.05,0),(.05,0),(.035,.16),(0,.24),(-.035,.16)],.02,(.14*s_,.50,.095),(-.12,0,0)),bronze(),bevel=.005,kind='metal')
        m.add('arm_'+k,Sketch().lathe([(.01,.10),(.075,.07),(.10,.0),(.07,-.06),(.02,-.03)],(.26*s_,1.72,0),(0,0,-.5*s_),20),plate,kind='metal'); pts=[(.26*s_,1.68,0,.050),(.40*s_,1.42,-.02,.034),(.44*s_,1.38,-.01,.038),(.38*s_,1.12,.26,.026)] if s_<0 else [(.26*s_,1.68,0,.050),(.46*s_,1.44,-.08,.034),(.48*s_,1.40,-.08,.038),(.40*s_,1.10,.06,.026)]
        arm(m,k,pts,plate,None,s_=s_,hand=False); claws(m,'arm_'+k,Vector(pts[-1][:3])+Vector((0,-.02,.02)),s_,.95 if s_>0 else .7,4,bone,(0,-.22,.06) if s_>0 else (0,-.06,.08))
    two(side)
    # The hand itself: the thin one, with its counterweight.
    X,Y,Z=-.38,1.09,.33; m.add('arm_r',Sketch().tube([(X,Y-.02,Z-.52,.010),(X,Y,Z,.016),(X,Y+.02,Z+.62,.013),(X,Y+.05,Z+1.62,.002)],8),iron('2a2026','c0a8a4'),kind='metal'); m.add('arm_r',Sketch().tube([(X,Y+.012,Z+.10,.006),(X,Y+.038,Z+.62,.006),(X,Y+.060,Z+1.55,.002)],5),A,glow=.95)
    m.add('arm_r',Sketch().tube([(X+.11*sin(a),Y-.02+.11*cos(a),Z-.62,.016) for a in [tau*i/24 for i in range(25)]],7),bronze()); m.add('arm_r',Sketch().tube([(X+.11*sin(a),Y-.02,Z-.62+.11*cos(a),.014) for a in [tau*i/24 for i in range(25)]],7),bronze()); broken_ring(m,'arm_r',(X,Y+.01,Z+.12),.105,.014,(0,0,0),(2.6,3.7)); return m

# --- Hour two: noon --------------------------------------------------------------
def gnomon():
    # The upright of a sundial. At noon it has no shadow; it has been noon for a long time.
    m=Model('gnomon'); b=m.pivot; b('body','root',(0,1.35,0)); b('head','body',(0,2.35,.1)); b('hand','body',(0,1.58,.86))
    two(lambda s,k:(b('arm_'+k,'body',(1.02*s,2.02,0)),b('foot_'+k,'root',(.46*s,.7,0))))
    A='5fd8e8'; weed='3f6a58'; ST=stone('39424a','a9b0ac',3,weed)
    def chip(p,d): x,y,z=p; return d+.030*np.sin(x*5.1+2*np.sin(y*3.7))*np.sin(z*5.3+1.7)*np.sin(y*4.4)+.012*np.sin(y*17+x*9)*np.sin(z*14)
    c=Clay(.10); c.box((0,1.62,-.05),(1.30,1.20,.92),(-.04,0,.03),r=.10); c.box((0,2.08,-.10),(1.72,.42,.80),(0,.04,-.04),r=.09); c.box((0,.98,-.02),(.98,.44,.74),(0,.10,.02),r=.08); c.op(chip); m.add('body',c,ST,kind='stone',step=.034,tris=5200,even=1)
    # The dial it was set up to serve, on its chest, still wet.
    m.add('body',Sketch().lathe([(0,-.06),(.60,-.06),(.68,-.02),(.68,.04),(.60,.08),(.55,.05),(0,.03)],(0,1.58,.42),(pi/2-.06,0,0),60),patina(8),kind='metal'); D=dial(m,'body',(0,1.58,.46),.53,.53,.10,A,-.06,2.45,hole=.12,seed=43,paint=lambda p,n: mix('75827f','e6e8dc',clamp(.55+.3*n.y+.45*nz(p,3)-.35*clamp((1.45-p.y)*1.4))))
    hand_blade(m,'hand',(0,1.44,.60),.60,.16,(0,0,-.5),patina(4,'4a6a62'),None,.022,False); m.add('hand',Sketch().ball((0,1.58,.60),(.12,.12,.08),seg=16),bronze())
    # The blade that throws the shadow, straight up out of its shoulders.
    s=Sketch().plate([(-.42,0),(.60,0),(.50,.34),(.16,1.10),(.02,1.52),(-.08,1.10),(-.30,.42)],.11,(0,2.18,-.18),(0,pi/2,0)); m.add('body',s,patina(9),bevel=.02,kind='metal')
    for i in range(4): m.add('body',Sketch().tube([(.062*k,2.46+.24*i,-.42+.05*i,.012) if False else (.066*k,2.44+.24*i,-.60+.10*i,.012) for k in(-1,1)],6),bronze()) if False else None
    dial(m,'head',(0,2.42,.50),.24,.27,.10,A,.02,.9,hole=.24,seed=45); c=Clay(.07); c.ball((0,2.44,.22),(.72,.78,.62)); c.box((0,2.74,.30),(.70,.14,.52),(.18,.05,.03),r=.05); c.op(chip); m.add('head',c,ST,kind='stone',step=.024,tris=1900,even=1)
    def side(s_,k):
        # Three stones to an arm, with nothing in between but the habit of being one.
        for p,z,r,t in(((1.22*s_,2.06,0),(.62,.46,.58),(.05,.1*s_,-.18*s_),1000),((1.40*s_,1.50,.06),(.40,.50,.42),(.08,0,-.10*s_),800),((1.44*s_,.90,.16),(.56,.62,.60),(.12,.10*s_,.06*s_),1200)): c=Clay(.05); c.box(p,z,r,r=.09); c.op(chip); m.add('arm_'+k,c,ST,kind='stone',step=.026,tris=t,even=1)
        for y,x,R in((1.79,1.32,.17),(1.22,1.43,.17)): m.add('arm_'+k,Sketch().torus((x*s_,y,.05+.04*(y<1.5)),R,.035,(0,0,-.1*s_)),patina(3)); m.add('arm_'+k,Sketch().ball((x*s_,y,.05),(.20,.15,.20),seg=14),A,glow=.8)
        for i in range(3): m.add('arm_'+k,Sketch().tube([((1.28+.16*i)*s_,.66,.42,.055),((1.28+.16*i)*s_,.52,.52,.060),((1.29+.155*i)*s_,.40,.44,.045)],8),ST,kind='stone')
        c=Clay(.05); c.box((.46*s_,.52,.0),(.42,.52,.46),(0,.1*s_,0),r=.07); c.box((.48*s_,.17,.10),(.56,.32,.74),(0,.12*s_,0),r=.07); c.op(chip); m.add('foot_'+k,c,ST,kind='stone',step=.028,tris=1300,even=1)
        chain(m,'arm_'+k,(1.18*s_,2.24,.26),(.62*s_,2.24,.40),.14,.060,paint=patina(6))
    two(side)
    # What the water left on it.
    strips(m,'body',[(-.66,1.98,.36),(-.50,1.92,.42),(.58,1.96,.40),(.72,1.98,.30),(.20,.98,.42),(-.28,.94,.40),(-.78,1.94,-.10),(.80,1.94,-.12)],.62,.045,lambda p,n: mix('22382f','5f8468',clamp(.5+.6*nz(p,7))),5)
    for i in range(16): a=i*2.4; m.add('body',Sketch().cone((.66*cos(a)*(.7+.3*(i%3)/2),1.10+.075*i,.40-.02*i if i%2 else -.52),.06,.045,.016,(1.4 if i%2 else -1.4,a*.2,0),7),stone('8a8f88','e0ddd0'),flat=True,kind='stone')
    return m

# --- Hour three: the quiet ---------------------------------------------------------
def hush():
    # It comes to anything that is said aloud, and folds it up.
    m=Model('hush'); b=m.pivot; b('body','root',(0,1.5,0)); b('head','body',(0,2.35,.15)); b('hem','body',(0,1.35,0))
    two(lambda s,k:(b('wing_'+k,'body',(.30*s,2.05,-.25)),b('tip_'+k,'body',(.26*s,1.62,-.25)),b('arm_'+k,'body',(.36*s,1.95,.12))))
    A='b8e07a'; pale=lambda p,n: mix('57524c','e6dfcc',clamp(.46+.42*n.y+.45*nz(p,6))); body=ash('5a6a40',.2,2.2,top='8a8478')
    cloak(m,'body',[(.18,2.20,0),(.36,2.04,-.02),(.42,1.80,-.02),(.34,1.52,0),(.30,1.34,0)],body,8,0,squash=.80,fold=.07); cloak(m,'hem',[(.29,1.46,0),(.40,1.20,-.03),(.54,.84,-.09),(.72,.46,-.17),(.90,.14,-.26)],body,13,.30,squash=.9,seed=6,fold=.14,ember=A)
    # Pages by the dozen, sewn on like scales; every one of them blank where the words were.
    random.seed(7)
    for j in range(5):
        for i in range(9+j*2):
            a=tau*i/(9+j*2)+j*.3; y=1.28-.21*j; r=.40+.10*j; m.add('hem',Sketch().plate([(-.07,.04),(.07,.04),(.075,-.13),(.02,-.19),(-.065,-.15)],.010,(r*cos(a),y,-.03-.045*j+r*.88*sin(a)),(.30,pi/2-a,random.uniform(-.2,.2))),pale,kind='paper')
    # A ruff of long pale fur.
    for i in range(46):
        a=tau*i/46; l=.30+.10*sin(i*2.7); p=Vector((.20*cos(a),2.14+.02*(i%3),.02+.17*sin(a))); d=Vector((cos(a),-.55-.25*(i%2),sin(a))).normalized(); m.add('body',Sketch().tube([(*p,.030),(*(p+d*l*.5+Vector((0,.05,0))),.036),(*(p+d*l+Vector((0,-.05,0))),.003)],5),pale,kind='leaf')
    dial(m,'head',(0,2.50,.34),.25,.27,.10,A,0,None,lambda a:1+.10*clamp(-sin(a))**3,hole=.21,seed=47); cowl(m,'head',(0,2.50,.30),.25,.27,lambda p,n: mix(body(p,n),'c9c1ae',.35),.27,(0,.12,-.20),.05)
    def side(s_,k):
        # Feelers, combed.
        P=curve((.10*s_,2.76,.28),(.30*s_,3.30,.44),(.78*s_,3.52,.24),.022,.006,14); m.add('head',Sketch().tube(P,7),bone)
        for i in range(2,14): p=Vector(P[i][:3]); m.add('head',Sketch().tube([(*p,.008),(*(p+Vector((.05*s_,-.20*sin(pi*i/14)-.04,.03))),.002)],4),bone); m.add('head',Sketch().tube([(*p,.008),(*(p+Vector((.04*s_,.13*sin(pi*i/14)+.02,-.02))),.002)],4),bone)
        def wing(pv,root,pts,eye,seed_):
            s=Sketch(); O=Vector(root); bones=pts; pts=[]; R=20; g=[]
            for i in range(len(bones)-1):
                p0,p1,p2,p3=(Vector(bones[max(0,min(len(bones)-1,i+q))]) for q in(-1,0,1,2))
                for u in range(5): f=u/5; pts.append(tuple(.5*(2*p1+(p2-p0)*f+(2*p0-5*p1+4*p2-p3)*f*f+(3*p1-p0-3*p2+p3)*f**3)))
            pts.append(bones[-1]); n=len(pts); wavy=lambda i,t: -.05*sin(i*.26)*t
            for r in range(1,R+1):
                t=r/R; ring=[]
                for i,(x,y) in enumerate(pts): f=1-(.10*clamp(nz((i*.21,seed_,0),1.0)*2.2)+.05*(abs((i/5)%1-.5)*2)**2)*t**8; ring.append(s.bm.verts.new(TO@Vector((O.x+x*s_*t*f,O.y+y*t*f,O.z-.16*sin(t*1.8)*t+wavy(i,t)-.012*abs(sin(i*pi/5))*t))))
                g.append(ring)
            c=s.bm.verts.new(TO@O); [s.bm.faces.new((c,g[0][i],g[0][i+1])) for i in range(n-1)]
            for a_,b_ in zip(g,g[1:]):
                for i in range(n-1): s.bm.faces.new((a_[i],b_[i],b_[i+1],a_[i+1]))
            s.thick(.022); E=O+Vector((eye[0]*s_,eye[1],0)); from mathutils.bvhtree import BVHTree; skin=BVHTree.FromBMesh(s.bm)
            def dye(p,n_,near=False):
                d=(Vector((p.x,p.y,0))-Vector((E.x,E.y,0))).length/eye[2]; q=(Vector((p.x,p.y,0))-Vector((O.x,O.y,0))).length; c_=mix('6a6358','ece4cf',clamp(.52+.45*nz(p,2.6,seed_)+.20*sin(q*15+2*nz(p,2))+.25*nz(p,19)))
                if near:
                    # A hole with a ring alight at the bottom of it, feathered at the rim.
                    a=math.atan2(p.y-E.y,p.x-E.x); rag=.07*sin(a*17+seed_)+.04*sin(a*29); soft=lambda e,w: clamp((e-d)/w+.5)
                    c_=mix(c_,'2b2824',.80*soft(1.36+rag*.5,.06)*(1-soft(1.24,.06))+.85*soft(1.10+rag,.08)*(1-soft(.96,.10))); c_=mix(c_,'141217',.95*soft(.84+rag,.10)); c_=mix(c_,A,.95*soft(.40,.03)*(1-soft(.22,.04)))
                return mix(c_,'2e2a28',.8*clamp(q*1.5-1.9+.35*sin(math.atan2(p.y-O.y,p.x-O.x)*9)))
            m.add(pv,s,dye,kind='leaf',ao=.6)
            for way in(1,-1):
                s=Sketch(); prev=None; N=32
                for r in(.0,.12,.21,.24,.30,.38,.42,.60,.76,.86,.95,1.02,1.12,1.22,1.29,1.36,1.46):
                    ring=[]
                    for i in range(N if r else 1):
                        x,y=E.x+r*eye[2]*cos(tau*i/N),E.y+r*eye[2]*sin(tau*i/N); hit=skin.ray_cast(TO@Vector((x,y,9*way)),TO.to_3x3()@Vector((0,0,-way)))[0]
                        z=(TO.inverted()@hit).z if hit else E.z-.12; ring.append(s.bm.verts.new(TO@Vector((x,y,z+way*(.006 if r<1.4 else -.004)))))
                    if prev and len(prev)==1: [s.bm.faces.new((prev[0],ring[i],ring[(i+1)%N])) for i in range(N)]
                    elif prev: [s.bm.faces.new((prev[i],ring[i],ring[(i+1)%N],prev[(i+1)%N])) for i in range(N)]
                    prev=ring
                s.bm.normal_update(); face=TO.to_3x3()@Vector((0,0,way))
                keep=[f_ for f_ in s.bm.faces if f_.normal.dot(face)<0]; keep and bmesh.ops.reverse_faces(s.bm,faces=keep)
                m.add(pv,s,lambda p,n_: dye(p,n_,True),kind='leaf',ao=.5,turned=True,glow=lambda p,n_: .9*(.22<(Vector((p.x,p.y,0))-Vector((E.x,E.y,0))).length/eye[2]<.41))
            for i in range(0,n,10): x,y=pts[i]; m.add(pv,Sketch().tube([(O.x+x*s_*t,O.y+y*t,O.z-.16*sin(t*1.8)*t+wavy(i,t)+.016,.020*(1-t)+.006) for t in [q/6 for q in range(7)]],5),bone)
        up=[(.42,1.42),(.80,1.66),(1.24,1.70),(1.62,1.52),(1.86,1.22),(1.92,.86),(1.80,.54),(1.58,.28),(1.30,.10),(.96,-.02),(.60,-.10),(.26,-.14)]
        lo=[(.55,.02),(.92,.05),(1.22,-.06),(1.40,-.28),(1.42,-.54),(1.28,-.80),(1.10,-1.10),(1.02,-1.44),(.84,-1.30),(.62,-1.02),(.40,-.76),(.22,-.50)]
        wing('wing_'+k,(.26*s_,2.06,-.24),up,(1.14,.94,.30),3); wing('tip_'+k,(.22*s_,1.64,-.28),lo,(.92,-.42,.22),8)
        arm(m,k,[(.34*s_,2.00,.08,.075),(.62*s_,1.66,.22,.045),(.52*s_,1.34,.56,.034)],body,s_=s_,grip=1.3,down=(0,-.20,.08))
    two(side)
    # A crook with a bell on it that has been packed with wool.
    m.add('arm_r',Sketch().tube([(-.53,.30,.50,.022),(-.53,1.30,.62,.026),(-.53,2.60,.70,.022),(-.48,2.92,.78,.022),(-.36,3.02,.92,.020),(-.28,2.90,1.04,.016)],8),iron(s=4),kind='metal'); bell(m,'arm_r',(-.28,2.86,1.04),.15,(0,0,0),patina(2)); m.add('arm_r',Sketch().ball((-.28,2.67,1.04),(.24,.14,.24)),pale,kind='leaf'); strips(m,'arm_r',[(-.50,2.70,.72),(-.55,2.64,.70)],.55,.032,'b8b09c',2); return m

# --- Hour four: what was already on its way ------------------------------------------
def procession():
    # Four of them carry it. Nobody has looked to see whether there is anyone inside.
    m=Model('procession'); b=m.pivot; b('body','root',(0,1.3,0)); b('head','body',(0,2.1,.55)); b('jaw','head',(0,1.95,.75))
    two(lambda s,k:(b('arm_'+k,'body',(1.0*s,1.55,.35)),b('foot_'+k,'root',(.86*s,1.0,0))))
    A='ffc46a'; W=lambda p,n: mix('1d1a1f','6c6064',clamp(.34+.42*n.y+.4*nz(p,5)+.12*sin(p.y*38+4*nz(p,2)))); cl=ash('6e6246',0,2.4,top='77706e')
    # A narrow house on poles.
    m.add('body',Sketch().box((0,1.86,-.10),(1.16,1.06,1.30)),W,bevel=.03,kind='stone'); m.add('body',Sketch().box((0,1.30,-.10),(1.46,.12,1.62)),W,bevel=.03,kind='stone'); m.add('body',Sketch().box((0,2.42,-.10),(1.40,.10,1.54)),W,bevel=.03,kind='stone')
    for s_ in(-1,1):
        m.add('body',Sketch().tube([(.88*s_,1.24,-1.30,.045),(.88*s_,1.22,0,.055),(.88*s_,1.24,1.36,.045)],10),W,kind='stone')
        for z in(-1.30,1.36): m.add('body',Sketch().ball((.88*s_,1.24,z),(.15,.15,.12),seg=14),bronze())
        for z in(-.46,.02,.42 if False else .0): pass
        for z in(-.44,.02): m.add('body',Sketch().plate([(-.13,-.32),(.13,-.32),(.13,.10),(.085,.24),(0,.33),(-.085,.24),(-.13,.10)],.03,(.585*s_,1.88,z),(0,pi/2,0)),A,glow=.8); m.add('body',Sketch().tube([(.60*s_,1.54,z-.15,.022),(.60*s_,1.98,z-.15,.022),(.60*s_,2.14,z-.09,.022),(.60*s_,2.25,z,.022),(.60*s_,2.14,z+.09,.022),(.60*s_,1.98,z+.15,.022),(.60*s_,1.54,z+.15,.022)],7),bronze()); [m.add('body',Sketch().tube([(.60*s_,1.56,z+q,.012),(.60*s_,2.20-.06*abs(q)*10,z+q,.012)],5),iron(),kind='metal') for q in(-.05,.05)]; m.add('body',Sketch().limb([(.592*s_,1.60,z+.02,.050),(.592*s_,1.86,z+.02,.040),(.592*s_,1.96,z+.02,.052)],8),VOID)
    # Roof upon roof, and a bell too small for it.
    for y,w,h in((2.46,.80,.34),(2.80,.56,.34),(3.14,.34,.44)):
        # Eight hips, each swept up at the hem, over one smooth fall of copper.
        s=Sketch(); g=[]; N=96
        def at(i,t):
            a=tau*i/N; hip=(.5+.5*cos(8*a))**3; r=lerp_(w,w*.42,t**.62)*(1+.075*hip*(1-t)**2)+.016*hip
            return s.bm.verts.new(TO@Vector((r*cos(a)*1.12,y+h*t-.03*(1-t)+.12*hip*(1-t)**3,-.10+r*sin(a)*1.18)))
        for t in(0,.04,.12,.24,.38,.54,.70,.86,1): g.append([at(i,t) for i in range(N)])
        for a_,b_ in zip(g,g[1:]):
            for i in range(N): s.bm.faces.new((a_[i],b_[i],b_[(i+1)%N],a_[(i+1)%N]))
        s.bm.faces.new(g[0]); s.bm.faces.new(g[-1]); m.add('body',s,patina(int(y*3),'53706a'),kind='metal')
    m.add('body',Sketch().tube([(0,3.56,-.10,.030),(0,3.86,-.10,.006)],8),bronze()); broken_ring(m,'body',(0,3.98,-.10),.19,.020,(0,0,0),(GAP-.3,GAP+.3))
    for i in range(8): a=tau*i/8+tau/16; bell(m,'body',(.80*cos(a)*1.12,2.44,-.10+.80*sin(a)*1.18),.060,(0,0,0),bronze(),None,False)
    # Its face, hung on the front door between two curtains.
    dial(m,'head',(0,1.94,.62),.36,.38,.11,A,-.05,2.5,seed=51,hole=.18); m.add('head',Sketch().torus((0,1.94,.60),.42,.045,(pi/2-.05,0,0),seg=44),bronze())
    for s_ in(-1,1): drape(m,'head',[((.12*s_ if s_>0 else -.60,2.40,.60),(.60 if s_>0 else -.12,2.40,.60),.03),((.26 if s_>0 else -.62,2.10,.64),(.62 if s_>0 else -.26,2.10,.64),.05),((.42 if s_>0 else -.64,1.70,.62),(.64 if s_>0 else -.42,1.70,.62),.05),((.44 if s_>0 else -.66,1.34,.64),(.66 if s_>0 else -.44,1.34,.64),.04)],cl,7)
    strips(m,'jaw',[(-.20,1.58,.70),(-.07,1.56,.72),(.07,1.56,.72),(.20,1.58,.70)],.44,.050,lambda p,n: mix('5b5044','cbbf9f',clamp(.5+.6*nz(p,6))),6)
    # Hands out of the side doors, each with a light for the road.
    def side(s_,k):
        arm(m,k,[(.94*s_,1.60,.34,.10),(1.30*s_,1.52,.62,.062),(1.28*s_,1.52,1.02,.046)],cl,s_=s_,grip=1.3,down=(0,-.10,.16)); lantern(m,'arm_'+k,(1.28*s_,1.00,1.12),.17,A,.18)
        # The bearers: hooded, bowed, and all in step.
        for z in(.86,-.86):
            x=.88*s_; cloak(m,'foot_'+k,[(.13,1.10,0),(.23,.98,-.01),(.26,.74,-.02),(.29,.46,-.03),(.35,.12,-.04)],cl,8,.16,40,(x,z),seed=int(z*3+s_*2),fold=.09,ember=A); m.add('foot_'+k,Sketch().limb([(x,1.02,z-.08,.13),(x+.13*s_,1.24,z+.08,.145),(x+.15*s_,1.30,z+.20,.135)],14),cl,fuse=.020,smooth=3,tris=700,kind='cloth'); m.add('foot_'+k,Sketch().ball((x+.155*s_,1.27,z+.305),(.18,.21,.07),seg=16),VOID); m.add('foot_'+k,Sketch().ball((x+.155*s_,1.27,z+.340),(.045,.055,.03),seg=10),A,glow=.95)
            for q in(-1,1): m.add('foot_'+k,Sketch().limb([(x+.10*q,.16,z-.02,.045),(x+.10*q,.05,z+.08,.040)],8),'17161c')
    two(side); return m

# --- Hour five: the long hand --------------------------------------------------------
def minute():
    # It keeps sixty small lights, and lets one go at a time.
    m=Model('minute'); b=m.pivot; b('body','root',(0,1.3,0)); b('head','body',(0,2.35,.03)); b('hem','body',(0,1.42,0))
    two(lambda s,k:(b('arm_'+k,'body',(.33*s,2.12,.02)),b('wing_'+k,'body',(.24*s,2.14,-.14))))
    A='b48cff'; body=ash('4a3c78',.1,2.4); 
    cloak(m,'body',[(.13,2.34,0),(.29,2.20,-.02),(.33,1.96,-.02),(.24,1.64,0),(.215,1.42,0)],body,8,0,squash=.80,fold=.06); cloak(m,'hem',[(.21,1.52,0),(.29,1.24,0),(.40,.86,-.03),(.56,.46,-.08),(.74,.10,-.14)],body,13,.30,squash=.92,seed=8,fold=.13,ember=A)
    m.add('body',Sketch().torus((0,1.50,0),.232,.030,squash=(1,.84)),bronze())
    for i,x in enumerate((-.16,-.06,.05,.15)): lantern(m,'hem',(x*1.25,1.20-.09*(i%2),.24),.055,A,.10+.09*(i%2))
    # Ribs of a clock case standing up round its neck.
    for i in range(9): a=lerp_(-1.5,1.5,i/8); m.add('body',Sketch().plate([(-.05,0),(.05,0),(.065,.30),(0,.52-.10*abs(i-4)/4),(-.065,.30)],.018,(.25*sin(a),2.12,-.04-.22*cos(a)),(-.42*cos(a),-a if False else 0,-.55*sin(a))),lambda p,n: mix(iron(s=2)(p,n),A,.28*clamp((p.y-2.2)*1.6)),bevel=.005,kind='metal')
    nar=lambda a:1+.10*clamp(-sin(a))**4
    dial(m,'head',(0,2.56,.15),.175,.255,.09,A,-.03,2.2,nar,hole=.25,seed=53); m.add('head',Sketch().ball((0,2.57,-.03),(.40,.58,.40)),body,kind='cloth'); m.add('head',Sketch().limb([(0,2.30,-.02,.09),(0,2.44,-.02,.10)],12),body,kind='cloth')
    # The rim it wears: a whole hour, level, a light hung from every fifth notch.
    C=Vector((0,2.90,-.02)); T=(-.10,0,.05); R=turn(T).to_3x3(); m.add('head',Sketch().lathe([(.16,.24),(.19,.10),(.24,.035),(.60,.018),(.86,.030),(.90,.0),(.86,-.028),(.60,-.010),(.22,.0),(.14,.03)],C,T,72),patina(12,'565a78'),kind='metal'); m.add('head',Sketch().lathe([(0,.40),(.10,.36),(.17,.24),(.17,.10),(0,.10)],C,T,28),patina(13,'565a78'),kind='metal')
    for i in range(60):
        a=tau*i/60
        if abs((a-GAP+pi)%tau-pi)<.16: continue
        l=.13 if i%5==0 else .06; m.add('head',Sketch().tube([(*(C+R@Vector(((.84-l)*sin(a),.034,(.84-l)*cos(a)))),.010),(*(C+R@Vector((.84*sin(a),.036,.84*cos(a)))),.010)],4),A if i%5==0 else 'cfc4a4',glow=.5 if i%5==0 else 0)
    for i in range(12):
        a=tau*i/12+.0
        if i in(1,5,8): continue
        p=C+R@Vector((.84*sin(a),-.03,.84*cos(a))); h=.10+.07*((i*5)%3); lantern(m,'head',(p.x,p.y-h-.10,p.z),.060,A if i%4 else 'ffd9a0',h-.0)
    def side(s_,k):
        # The cape, one half to a shoulder.
        drape(m,'wing_'+k,[((.04*s_ if s_>0 else -.40,2.24,-.24),(.40 if s_>0 else -.04,2.24,-.24),.04),((.02 if s_>0 else -.62,1.80,-.36),(.62 if s_>0 else -.02,1.80,-.36),.10),((.02 if s_>0 else -.82,1.20,-.50),(.82 if s_>0 else -.02,1.20,-.50),.14),((.04 if s_>0 else -1.00,.62,-.66),(1.00 if s_>0 else -.04,.62,-.66),.14),((.10 if s_>0 else -1.08,.14,-.84),(1.08 if s_>0 else -.10,.14,-.84),.10)],lambda p,n: mix(body(p,n),A,.35*clamp(.9-p.y)+.30*clamp(n.z)),12,glow=lambda p,n: .5*clamp(.22-p.y)*3)
        m.add('arm_'+k,Sketch().lathe([(.01,.13),(.12,.10),(.17,.0),(.13,-.10),(.04,-.06)],(.34*s_,2.16,-.01),(0,0,-.45*s_),24),iron(s=5),kind='metal'); arm(m,k,[(.33*s_,2.10,0,.066),(.52*s_,1.74,.04,.044),(.46*s_,1.40,.36,.034)],body,s_=s_,hand=False); claws(m,'arm_'+k,(.455*s_,1.37,.40),s_,1.15 if s_>0 else .8,4,bone,(0,.02,.20) if s_>0 else (0,-.06,.09))
    two(side); m.add('arm_l',Sketch().ball((.46,1.60,.60),(.11,.14,.11),seg=14),'f4e8ff',glow=1.0); m.add('arm_l',Sketch().tube([(.46+.13*sin(a),1.60,.60+.13*cos(a),.007) for a in [tau*i/20 for i in range(21)]],5),bronze())
    # The long hand, for a glaive.
    m.add('arm_r',Sketch().tube([(-.46,.30,.34,.020),(-.46,1.36,.42,.026),(-.46,2.30,.48,.022)],9),iron(s=6),kind='metal'); hand_blade(m,'arm_r',(-.46,1.98,.462),1.36,.30,(.06,.5,0),iron('23222e','a29eb0',s=8),A,.030); return m

# --- Hour six: what was left out --------------------------------------------------------
def omission():
    # Everything nobody mentioned, wearing one another.
    m=Model('omission'); b=m.pivot; b('body','root',(0,1.4,0)); b('head','body',(0,2.55,.1)); b('hem','body',(0,1.15,0))
    two(lambda s,k: b('arm_'+k,'body',(.62*s,2.25,.05)))
    INK='121016'; A='ff5a6a'; page=lambda p,n: mix(mix('77727a','f4f0ea',clamp(.60+.36*n.y+.30*nz(p,4))),INK,clamp((.62-p.y)*1.5+.9*nz(p,3,2)))
    core=lambda p,n: mix(INK,'3c3842',clamp(.25+.5*n.y+.4*nz(p,5)))
    m.add('body',Sketch().limb([(0,1.0,-.05,.62),(0,1.6,-.08,.62),(0,2.1,-.10,.56),(0,2.42,-.04,.28)],20).limb([(-.62,2.26,-.06,.24),(0,2.36,-.16,.34),(.62,2.26,-.06,.24)],16),core,fuse=.045,smooth=5,tris=1800,kind='cloth')
    cloak(m,'hem',[(.62,1.30,-.05),(.82,.92,-.07),(1.08,.52,-.10),(1.40,.12,-.14)],core,15,.26,96,seed=4,fold=.10)
    # Row on row of envelopes, not one of them with a name on it.
    random.seed(5)
    for j in range(9):
        t=j/8; y=2.26-1.98*t; r=.56+.10*t+.70*t**2.1; n=11+int(9*t); pv='body' if y>1.22 else 'hem'
        for i in range(n):
            a=tau*(i+.5*(j%2))/n; w=.30+.12*t; k=random.uniform(-.14,.14); front=abs((a-pi/2+pi)%tau-pi)<.20 and j<6
            if front: continue
            slope=.16+.62*t**1.4; letter(m,pv,(r*cos(a)*1.02,y+.03*sin(i*2.1),-.08+r*sin(a)*.96),w,(-slope,pi/2-a,k),page,None if (i*3+j)%7 else A)
    # A seam up the front where they do not quite meet.
    m.add('body',Sketch().tube([(0,2.20,.44,.05),(.03,1.86,.56,.085),(-.02,1.50,.60,.07),(.02,1.20,.62,.03)],8),A,glow=.9); m.add('body',Sketch().tube([(0,2.24,.40,.09),(.03,1.86,.51,.13),(-.02,1.48,.55,.12),(.02,1.12,.58,.06)],10),VOID)
    blank=lambda p,n: mix('aaa4a8','fbf8f4',clamp(.66+.3*n.y+.25*nz(p,4)))
    M=Mask((0,2.66,.42),.30,.40,.12); s=Sketch().ball((0,2.66,.40),(.62,.82,.22)); m.add('head',s,blank,kind='stone'); M=Mask((0,2.66,.40),.31,.41,.11)
    # Its face has no numbers and no hole, only the place where the crack begins.
    m.add('head',Sketch().tube([(*M.at(x,y,.004),r) for x,y,r in((.03,.36,.016),(-.02,.24,.018),(.05,.12,.014),(-.01,.0,.016),(.04,-.12,.010),(.02,-.22,.003))],5),INK,ao=0); m.add('head',Sketch().tube([(*M.at(x,y,.004),r) for x,y,r in((.05,.12,.010),(.14,.06,.007),(.21,.08,.002))],5),INK,ao=0); m.add('head',Sketch().tube([(*M.at(x,y,.012),r) for x,y,r in((.01,.18,.010),(.05,.12,.013),(-.01,.0,.012),(.03,-.09,.004))],5),A,glow=.95,ao=0)
    cowl(m,'head',(0,2.66,.34),.31,.41,core,.34,(0,.10,-.30),.06,.030,2400)
    # Branches of spilled ink.
    for s_ in(-1,1):
        P=[(.16*s_,3.02,.16),(.42*s_,3.34,.10),(.52*s_,3.70,.02),(.86*s_,3.98,.06)]; m.add('head',Sketch().tube([(*p,r) for p,r in zip(P,(.055,.044,.032,.004))],8),core)
        for a_,b_,c_ in(((.42,3.34,.10),(.74,3.40,.14),(.94,3.62,.18)),((.50,3.62,.04),(.34,3.86,.0),(.36,4.10,-.04)),((.66,3.40,.13),(.80,3.30,.22),(1.02,3.36,.28))): m.add('head',Sketch().tube([(a_[0]*s_,a_[1],a_[2],.030),(b_[0]*s_,b_[1],b_[2],.022),(c_[0]*s_,c_[1],c_[2],.003)],7),core)
        for x,y,z,l in((.74,3.40,.14,.22),(.52,3.70,.02,.30),(.86,3.96,.06,.16)): m.add('head',Sketch().tube([(x*s_,y,z,.012),(x*s_,y-l*.7,z,.007),(x*s_,y-l,z,.016),(x*s_,y-l-.03,z,.002)],6),core,kind='gloss')
    def side(s_,k):
        arm(m,k,[(.60*s_,2.28,.02,.15),(1.06*s_,1.86,.16,.080),(1.10*s_,1.78,.20,.086),(1.00*s_,1.20,.66,.050)],core,None,s_=s_,hand=False,fuse=.024); claws(m,'arm_'+k,(1.0*s_,1.18,.68),s_,2.1,5,core,(0,-.19,.07),.052)
        for i in range(4): letter(m,'arm_'+k,((.72+.11*i)*s_,2.32-.14*i,.02+.05*i),.30,(-.9,.5*s_,-.5*s_),page,None)
    two(side); return m

# --- The last: the short hand ---------------------------------------------------------------
def hour():
    # The same coat. The same ring, with the same piece gone. A great deal more of everything else.
    m=Model('hour'); b=m.pivot; b('body','root',(0,1.25,0)); b('head','body',(0,2.42,.03)); b('hem','body',(0,1.36,0))
    two(lambda s,k:(b('arm_'+k,'body',(.36*s,2.14,.02)),b('wing_'+k,'body',(.22*s,1.44,-.10))))
    b('blade_a','arm_r',(-.50,1.42,.52)); b('blade_b','arm_r',(-.50,1.42,.52))
    A='ffe2a0'; pale=lambda p,n: mix(mix('57525a','ddd4c4',clamp(.42+.40*n.y+.45*nz(p,3.6)+.20*nz(p,15))),'2e2a33',.65*clamp((.70-p.y)*1.1+.5*nz(p,5,2))); dark=ash('3c3440',.2,2.2,top='5c5666')
    cloak(m,'body',[(.14,2.36,0),(.33,2.20,-.02),(.38,1.94,-.02),(.28,1.62,0),(.245,1.38,0)],pale,8,0,squash=.80,fold=.05); cloak(m,'hem',[(.235,1.48,0),(.31,1.20,0),(.42,.84,-.02),(.56,.46,-.06),(.70,.12,-.10)],dark,12,.24,squash=.92,seed=9,fold=.12,ember=A)
    # The long coat over it, open down the front, slit, worn to threads.
    for s_ in(-1,1):
        k='l' if s_>0 else 'r'
        drape(m,'wing_'+k,[((.02 if s_>0 else -.27,1.50,-.20),(.27 if s_>0 else -.02,1.50,-.20),.02),((.02 if s_>0 else -.44,1.06,-.32),(.44 if s_>0 else -.02,1.06,-.32),.09),((.03 if s_>0 else -.62,.58,-.50),(.62 if s_>0 else -.03,.58,-.50),.12),((.06 if s_>0 else -.74,.10,-.72),(.74 if s_>0 else -.06,.10,-.72),.10)],pale,10,.022)
        drape(m,'wing_'+k,[((.14*s_,1.50,.215) if s_>0 else (-.29,1.50,.02),(.29,1.50,.02) if s_>0 else (-.14,1.50,.215),.03),((.24,1.06,.32) if s_>0 else (-.48,1.06,.02),(.48,1.06,.02) if s_>0 else (-.24,1.06,.32),.06),((.36,.58,.40) if s_>0 else (-.68,.58,.0),(.68,.58,.0) if s_>0 else (-.36,.58,.40),.08),((.44,.14,.46) if s_>0 else (-.82,.14,-.04),(.82,.14,-.04) if s_>0 else (-.44,.14,.46),.06)],pale,8,.022)
        m.add('wing_'+k,Sketch().tube([(.145*s_,1.50,.225,.013),(.245*s_,1.06,.335,.013),(.365*s_,.58,.42,.012),(.445*s_,.20,.475,.006)],6),bronze())
    # Twenty-eight letters, every one returned.
    random.seed(28)
    for i in range(14):
        s_=-1 if i%2 else 1; t=(i//2)/6; letter(m,'body' if t<.34 else 'wing_'+('l' if s_>0 else 'r'),((.15+.07*t+.03*sin(i))*s_*(1+1.0*t),2.04-1.30*t+.04*sin(i*3),.29+.13*t),.150,(-.10-.10*t,.35*s_,random.uniform(-.35,.35)))
    for y,p_ in((1.46,0),(1.38,.25)): m.add('body',Sketch().torus((0,y,0),.262,.024,(0,0,p_*.25),squash=(1,.86)),'3a2a24',kind='cloth')
    broken_ring(m,'body',(0,1.42,.245),.085,.016,(0,0,0),(2.8,3.5),ticks=False)   # where something used to hang
    cloak(m,'body',[(.16,2.34,0),(.40,2.18,-.02),(.50,1.96,-.04)],pale,10,.18,squash=.80,seed=11,fold=.07); m.add('body',Sketch().tube([(-.16,2.12,.30,.018),(0,2.00,.37,.018),(.16,2.12,.30,.018)],6),bronze())
    # The hood with two points, and under it no numbers, only the two hands, nearly closed.
    H=Vector((0,2.60,.14)); glass=lambda p,n: mix('07070c','26263a',clamp(.25+.5*n.y+.4*n.x)); m.add('head',Sketch().ball(H+Vector((0,0,-.06)),(.44,.54,.30)),glass,kind='gloss'); M=Mask(H+Vector((0,0,-.05)),.22,.27,.14)
    for i in range(12): a=tau*i/12; e=M.edge(a); m.add('head',Sketch().tube([(*M.at(e.x*(.72 if i%3==0 else .80),e.y*(.72 if i%3==0 else .80),.004),.006),(*M.at(e.x*.90,e.y*.90,.002),.006)],4),'cfc2a2',glow=.35,ao=0)
    for a,l in((pi/2+.42,.60),(pi/2-.42,.60)): m.add('head',Sketch().tube([(*M.at(.22*q*cos(a)*l,.27*q*sin(a)*l-.045,.014),r) for q,r in((0,.013),(.5,.018),(1.0,.003))],6),A,glow=1.0,ao=0)
    m.add('head',Sketch().ball(M.at(0,-.045,.012),(.034,.034,.02),seg=10),A,glow=1.0); m.add('head',Sketch().tube([(*M.at(x,y,.003),.005) for x,y in((-.16,.20),(-.09,.08),(-.11,-.02),(-.04,-.14),(-.06,-.24))],4),'a8a0b8',ao=0)
    c=H; s=Sketch(); s.ball(c+Vector((0,.02,-.26)),(.56,.66,.52)); P=[]
    for i in range(33): a=tau*i/32; up=max(0,sin(a)); P.append((*(c+Vector((.245*cos(a)*(1-.10*up),.305*(1.05+.08*up**3)*sin(a),.03+.06*up-.03*abs(cos(a))))),.050*(1+.3*up)))
    s.limb(P,10); s.limb([(0,2.40,-.10,.22),(0,2.24,-.10,.26)],14)
    for s_ in(-1,1): s.limb([(.12*s_,2.82,-.10,.17),(.22*s_,3.00,-.30,.115),(.30*s_,3.10,-.56,.060),(.33*s_,3.08,-.80,.012)],12)
    m.add('head',s,pale,fuse=.024,smooth=4,tris=3000,kind='cloth')
    ring_of(m,'head',(0,2.66,-.40),.70,.040,-.12); broken_ring(m,'head',(0,2.66,-.46),.92,.016,(-.12,0,0),(3.6,5.4))
    def side(s_,k):
        m.add('arm_'+k,Sketch().limb([(.36*s_,2.14,0,.13),(.58*s_,1.82,.04,.10),(.60*s_,1.66,.14,.13)],14),pale,fuse=.024,smooth=4,tris=900,kind='cloth'); cloak(m,'arm_'+k,[(.10,1.80,-.04),(.14,1.62,.06),(.20,1.36,.14)],pale,7,.24,34,(.57*s_,.10),seed=12,fold=.08)
        burnt=lambda p,n: mix('0d0b0d','3a3032',clamp(.4+.5*n.y+.4*nz(p,12)))
        arm(m,k,[(.58*s_,1.80,.04,.06),(.60*s_,1.66,.18,.046),(.50*s_,1.44,.46,.036)],dark if s_<0 else burnt,'b5aa98' if s_<0 else None,s_=s_,hand=False); claws(m,'arm_'+k,(.50*s_,1.42,.50),s_,1.25 if s_>0 else .8,4,bone if s_<0 else burnt,(0,-.05,.20) if s_>0 else (0,-.06,.08))
        if s_>0: m.add('arm_l',horn([(.40,1.42,.48,.030),(.33,1.46,.58,.026),(.34,1.50,.70,.006)],8),burnt); m.add('arm_l',Sketch().tube([(.56,1.62,.24,.005),(.51,1.50,.42,.007),(.40,1.45,.52,.007),(.34,1.485,.64,.006)],5),'ff7a3a',glow=.9)
    two(side)
    # The two hands of the clock, crossed and riveted: shears.
    for n_,z,rz,L,w in(('blade_a',.50,.17,2.05,.27),('blade_b',.55,-.17,1.60,.34)): hand_blade(m,n_,(-.50,1.42,z),L,w,(1.30,rz,0),iron('2c2a30','c8c0b4',s=9),A,.032,True); m.add(n_,Sketch().tube([(-.50+(.10 if rz<0 else -.10)+.13*sin(a),1.42-.02,z-.26+.17*cos(a),.022) for a in [tau*i/22 for i in range(23)]],7),bronze()); m.add(n_,Sketch().tube([(-.50,1.42,z,.026),(-.50+(.10 if rz<0 else -.10)*.8,1.41,z-.12,.022)],7),bronze())
    m.add('arm_r',Sketch().ball((-.50,1.44,.52),(.10,.08,.10),seg=14),bronze()); return m
ALL={f.__name__:f for f in(second,gnomon,hush,procession,minute,omission,hour)}
if __name__=='__main__':
    from broken import shatter
    Sketch.soft=True
    for name in [a for a in sys.argv[1:] if a in ALL] or list(ALL):
        reset(); m=ALL[name](); m.bake(28,.6,skip=()); m.join()
        print(name,sum(len(p.vertices)-2 for o in bpy.data.objects if o.type=='MESH' for p in o.data.polygons),'triangles')
        export(os.path.join(OUT,'boss_%s.glb'%name),[m.root]); shatter(m,os.path.join(OUT,'broken/boss_%s.glb'%name),big=True)
