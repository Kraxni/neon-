"""Creatures left over from an unfiled day: python foes.py [--shots folder]"""
import os, sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from forge import *
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../art/story')
INKY='241a3e'
def lined(lo='e9dcc0',hi='fffaf0',step=9,ink='9db4d8'):
    # Ruled notepaper: the lines wrap around whatever it was folded into.
    return lambda p,n: mix(mix(lo,hi,.5+.5*n.y),ink,.75 if (p.y*step)%1<.13 else 0)
def eye(m,pv,p,r,look=(0,0),glow='ffc24a',lid=0):
    s=Sketch(); s.ball(p,(r*2.3,r*2.3,r*1.2)); m.add(pv,s,INKY,kind='gloss')
    s=Sketch(); s.ball((p[0]+look[0],p[1]+look[1],p[2]+r*.42),(r*1.7,r*1.7,r*.7)); m.add(pv,s,glow,glow=.85)
    s=Sketch(); s.ball((p[0]+look[0]*1.6,p[1]+look[1]*1.6,p[2]+r*.74),(r*.55,r*1.05,r*.25)); m.add(pv,s,INKY,kind='gloss')
def fold(m,pv,tris,paint,thick=.03):
    # Origami: stiff faceted sheets given a little thickness.
    s=Sketch()
    for t in tris:
        a,b,c=[Vector(q) for q in t]; n=(b-a).cross(c-a).normalized()*thick/2
        top=[s.bm.verts.new(TO@(q+n)) for q in (a,b,c)]; low=[s.bm.verts.new(TO@(q-n)) for q in (a,b,c)]
        s.bm.faces.new(top); s.bm.faces.new(low[::-1])
        for i in range(3): s.bm.faces.new((top[i],low[i],low[(i+1)%3],top[(i+1)%3]))
    m.add(pv,s,paint,bevel=thick*.3,kind='paper')

def crane():
    # A letter that was never sent and has been furious about it since.
    m=Model('crane'); b=m.pivot; b('body','root',(0,1.0,0)); b('head','body',(0,1.22,.42))
    for s,k in((-1,'r'),(1,'l')): b('wing_'+k,'body',(.12*s,1.12,.02)); b('tip_'+k,'wing_'+k,(.86*s,1.28,-.05))
    pa=lambda p,n: mix('dfe8ff' if n.y<0 else 'fffdf6','f07f8f',max(0,min(1,(abs(p.x)-.95)*1.8)) )
    keel=(0,.62,.05); chest=(0,1.0,.5); back=(0,1.02,-.45); top=(0,1.28,.04)
    for s in(-1,1): 
        side=(.24*s,1.05,.02); fold(m,'body',[(keel,chest,side),(keel,side,back),(chest,top,side),(side,top,back)],lined(),.035)
        fold(m,'body',[((0,1.02,-.3),(.1*s,1.04,-.55),(0,1.62,-1.15)),((0,.98,-.4),(.13*s,1.0,-.6),(0,1.2,-1.25))],pa,.03)
        fold(m,'head',[((0,1.0,.3),(.11*s,1.12,.42),(0,1.78,.68)),((.11*s,1.12,.42),(0,1.2,.52),(0,1.78,.68))],lined(),.03)
        fold(m,'head',[((0,1.86,.58),(.13*s,1.7,.68),(0,1.62,1.12)),((0,1.86,.58),(.13*s,1.7,.68),(0,1.62,.6))],lambda p,n: mix('fffdf6','f2a13c',max(0,min(1,(p.z-.78)*6))),.03)
        eye(m,'head',(.095*s,1.72,.76),.052,(0,0),'ff5a4a')
        k='r' if s<0 else 'l'
        fold(m,'wing_'+k,[((.05*s,1.12,.34),(.9*s,1.32,.2),(.05*s,1.12,-.3)),((.9*s,1.32,.2),(.86*s,1.24,-.42),(.05*s,1.12,-.3))],pa,.03)
        fold(m,'tip_'+k,[((.88*s,1.31,.2),(1.75*s,1.5,-.12),(.86*s,1.25,-.42)),((.86*s,1.25,-.42),(1.75*s,1.5,-.12),(1.3*s,1.2,-.62))],pa,.028)
    # Airmail edging down both wings.
    for s in(-1,1):
        for part,A,B in(('wing',(.12,1.135,.33),(.9,1.335,.2)),('tip',(.92,1.335,.19),(1.66,1.485,-.08))):
            A,B=Vector(A),Vector(B); n=5
            for i in range(n):
                a,b=A.lerp(B,(i+.1)/n),A.lerp(B,(i+.75)/n); d=Vector((.09,-.0,-.17)); q=lambda v:(v.x*s,v.y+.012,v.z)
                fold(m,part+('_r' if s<0 else '_l'),[(q(a),q(b),q(b+d)),(q(a),q(b+d),q(a+d))],'d8384e' if i%2 else '3f74c8',.03)
    # Red wax seal over the heart, already broken.
    s=Sketch(); s.lathe([(0,-.03),(.13,-.03),(.15,0),(.13,.04),(.09,.05),(.08,.03),(0,.03)],(0,.93,.5),(1.35,0,0),30,wave=lambda a,y:1+.06*sin(a*5)); m.add('body',s,'c9304a',kind='gloss'); return m

def knight():
    # A duellist cut from the page with the rules on it.
    m=Model('knight'); b=m.pivot; b('body','root',(0,.62,0)); b('head','body',(0,1.36,0))
    for s,k in((-1,'r'),(1,'l')): b('arm_'+k,'body',(.4*s,1.2,0)); b('foot_'+k,'root',(.17*s,.5,0))
    s=Sketch(); s.lathe([(0,.52),(.2,.5),(.36,.55),(.33,.78),(.29,.92),(.38,1.14),(.33,1.28),(.16,1.36),(0,1.37)],seg=44); m.add('body',s,lined(step=8),kind='paper')
    s=Sketch(); s.lathe([(.36,.94),(.33,.88),(.35,.82),(.335,.86)],seg=44); s.torus((0,.87,0),.315,.045); m.add('body',s,'7c4a2c',kind='cloth')
    s=Sketch(); s.box((0,.87,.33),(.16,.14,.05)); m.add('body',s,gilt(),bevel=.02)
    # Pleated tabard skirt.
    s=Sketch(); s.lathe([(.32,.84),(.42,.62),(.5,.42),(.47,.42),(.3,.82)],seg=72,wave=lambda a,y:1+.07*(1-(y-.42)*2)*(1 if int(a/tau*18)%2 else -1)); m.add('body',s,lambda p,n: mix('3f5fa8','89a8e0',max(0,min(1,(p.y-.4)*2.4))),kind='paper')
    # Folded paper helm with a tall crest and one long nib of a nose guard.
    s=Sketch(); s.lathe([(0,1.32),(.2,1.32),(.29,1.4),(.31,1.58),(.27,1.76),(.13,1.94),(0,2.0)],seg=8); m.add('head',s,lambda p,n: mix('d8dff0','ffffff',.5+.5*n.y),kind='paper',bevel=.02,flat=True)
    s=Sketch(); s.box((0,1.6,.255),(.42,.13,.12)); m.add('head',s,INKY,bevel=.02)
    for x in(-.1,.1): s=Sketch(); s.ball((x,1.6,.32),(.105,.06,.05),(0,0,.32 if x<0 else -.32)); m.add('head',s,'ff4d5e',glow=.95)
    s=Sketch(); s.plate([(0,-.32),(.055,-.05),(.04,.22),(-.04,.22),(-.055,-.05)],.05,(0,1.56,.345),(-.1,0,0)); m.add('head',s,gilt(),bevel=.012)
    for k in range(6):
        a=.95-k*.38; fold(m,'head',[((0,1.82+.1*cos(a),-.08),(.05,1.86+.32*cos(a),-.1-.34*sin(a)+.02),(0,1.95+.46*cos(a),-.16-.5*sin(a)))],lambda p,n: mix('d23a52','ff8a8a',max(0,min(1,(p.y-1.8)*2))),.035)
    for s_,k in((-1,'r'),(1,'l')):
        s=Sketch(); s.ball((.41*s_,1.22,0),(.34,.28,.36)); m.add('arm_'+k,s,lambda p,n: mix('d8dff0','ffffff',.5+.5*n.y),kind='paper')
        s=Sketch(); s.torus((.45*s_,1.12,0),.14,.028,(0,0,.4*s_)); m.add('arm_'+k,s,gilt())
        s=Sketch(); s.limb([(.44*s_,1.14,0,.09),(.52*s_,.9,.05,.08),(.5*s_,.76,.16,.085)],14); m.add('arm_'+k,s,'7c4a2c',fuse=.03,smooth=3,tris=900,kind='cloth')
        s=Sketch(); s.ball((.5*s_,.73,.2),(.21,.2,.22)); m.add('arm_'+k,s,'fff4dc',kind='paper')
        s=Sketch(); s.limb([(.17*s_,.52,0,.095),(.18*s_,.2,.0,.085)],14); m.add('foot_'+k,s,'7c4a2c',kind='cloth'); s=Sketch(); s.ball((.18*s_,.09,.07),(.26,.2,.38)); m.add('foot_'+k,s,lambda p,n: mix('b8c4e0','ffffff',.5+.5*n.y),kind='paper')
    # A letter opener, for letters that put up a fight.
    s=Sketch(); s.plate([(-.045,0),(-.075,.5),(-.05,1.0),(0,1.3),(.05,1.0),(.075,.5),(.045,0)],.035,(-.5,.78,.24),(1.15,0,0)); m.add('arm_r',s,lambda p,n: mix('cfd8ea','ffffff',.5+.5*n.x),bevel=.01,kind='metal')
    s=Sketch(); s.ball((-.5,.76,.24),(.34,.07,.09)); s.limb([(-.5,.74,.2,.04),(-.5,.66,.04,.05)],10); m.add('arm_r',s,gilt())
    # An envelope makes a respectable shield.
    s=Sketch(); s.box((.6,.88,.36),(.78,.62,.07),(0,.32,0)); m.add('arm_l',s,lambda p,n: 'fff1d2',bevel=.03,kind='paper')
    q=Matrix.Translation((.6,.88,.36))@turn((0,.32,0))
    def tri(*pts): return tuple(tuple(q@Vector((x,y,z))) for x,y,z in pts)
    fold(m,'arm_l',[tri((-.38,.3,.05),(0,-.03,.075),(.38,.3,.05))],'f2d6a2',.03)
    s=Sketch(); s.lathe([(0,0),(.1,0),(.11,.03),(.07,.05),(0,.045)],tuple(q@Vector((0,-.02,.07))),(pi/2,.32,0),26,wave=lambda a,y:1+.06*sin(a*5)); m.add('arm_l',s,'c9304a',kind='gloss'); return m

def glass():
    # The hourglass turns everybody else over. It would rather you left.
    m=Model('glass'); b=m.pivot; b('body','root',(0,1.05,0)); b('head','body',(0,1.35,0)); b('sand','body',(0,1.05,0))
    for s,k in((-1,'r'),(1,'l')): b('arm_'+k,'body',(.4*s,1.28,0)); b('foot_'+k,'root',(.18*s,.35,0))
    s=Sketch(); s.lathe([(.2,.5),(.33,.56),(.35,.72),(.25,.9),(.09,1.03),(.09,1.07),(.25,1.2),(.35,1.38),(.33,1.54),(.2,1.6)],seg=48); m.add('body',s,lambda p,n: mix('4aa08f','c8fff0',max(0,min(1,.25+.75*abs(n.x)))),kind='gloss',glow=lambda p,n:.18+.2*abs(n.x))
    s=Sketch(); s.lathe([(0,.52),(.3,.56),(.32,.68),(.13,.78),(0,.86)],seg=36); m.add('sand',s,lambda p,n: mix('e0913a','ffd97a',.5+.5*n.y),glow=.35)
    for y,sg in((.42,1),(1.68,-1)):
        s=Sketch(); s.lathe([(0,y-.08),(.42,y-.08),(.47,y-.04),(.47,y+.04),(.42,y+.08),(0,y+.08)],seg=48); m.add('body',s,lambda p,n: mix('5c2f52','9a5a86',.5+.5*n.y),kind='gloss'); s=Sketch(); s.torus((0,y+.09*sg,0),.4,.03); m.add('body',s,gilt())
    for k in range(3):
        a=tau*k/3+pi/2; s=Sketch(); s.lathe([(.035,.5),(.06,.62),(.035,.8),(.07,1.05),(.035,1.3),(.06,1.48),(.035,1.6)],(.42*cos(a),0,-.42*sin(a)),seg=14); m.add('body',s,gilt())
    for x in(-.13,.13): eye(m,'head',(x,1.4,.3),.075,(-x*.12,-.012),'ffe07a')
    s=Sketch(); s.tube([(-.06+.012*i,1.24-.02*sin(i*pi/10),.27,.013) for i in range(11)],8); m.add('head',s,INKY,kind='gloss')
    for x in(-1,1): s=Sketch(); s.limb([(x*.06,1.5,.33,.018),(x*.2,1.55,.29,.026)],10); m.add('head',s,'5c2f52')
    # Nurse's cap and a small lamp.
    s=Sketch(); s.lathe([(0,1.76),(.24,1.76),(.27,1.86),(.21,1.98),(0,2.0)],seg=40,wave=lambda a,y:1+.05*sin(a*8)*(y>1.84)); m.add('body',s,'fff6ea',kind='cloth')
    s=Sketch(); s.box((0,1.88,.262),(.05,.12,.02)); s.box((0,1.88,.262),(.12,.05,.02)); m.add('body',s,'7be08f',glow=.7)
    for s_,k in((-1,'r'),(1,'l')):
        s=Sketch(); s.limb([(.36*s_,1.3,.02,.055),(.56*s_,1.14,.1,.05),(.62*s_,1.0,.24,.055)],12); m.add('arm_'+k,s,'5c2f52',fuse=.025,smooth=3,tris=700,kind='cloth'); s=Sketch(); s.ball((.63*s_,.97,.28),(.17,.16,.17)); m.add('arm_'+k,s,'fff6ea',kind='cloth')
        s=Sketch(); s.limb([(.18*s_,.36,0,.06),(.19*s_,.14,0,.055)],10); m.add('foot_'+k,s,gilt()); s=Sketch(); s.ball((.19*s_,.07,.05),(.22,.15,.3)); m.add('foot_'+k,s,'5c2f52',kind='gloss')
    s=Sketch(); s.lathe([(.02,.66),(.1,.68),(.12,.8),(.08,.9),(.02,.92)],(.63,0,.3),seg=20); m.add('arm_l',s,'a6ffb8',glow=.9); s=Sketch(); s.torus((.63,.67,.3),.1,.02); s.torus((.63,.92,.3),.06,.018); m.add('arm_l',s,gilt()); return m

if __name__=='__main__':
    shots=sys.argv[sys.argv.index('--shots')+1] if '--shots' in sys.argv else None
    want=[a for a in sys.argv[1:] if a in('crane','knight','glass')] or ['crane','knight','glass']
    for name in want:
        reset(); m={'crane':crane,'knight':knight,'glass':glass}[name](); m.bake(28,.45,skip=()); m.join()
        print(name,sum(len(p.vertices)-2 for o in bpy.data.objects if o.type=='MESH' for p in o.data.polygons),'triangles')
        export(os.path.join(OUT,'foe_%s.glb'%name),[m.root])
        if shots: lamp('SUN',(-6,9,7),3.4,'fff0d8',.12,(0,0,0)); lamp('AREA',(5,3,5),120,'ffb8d0',4); shoot(os.path.join(shots,'foe_%s.png'%name),(2.3,1.9,5.4),(0,1.05,0),55,(640,600),20)
