"""The people of the missing Tuesday, sculpted. Run with Blender's Python:
    python cast.py [names...] [--shots DIR]
Pivots: body, head, arm_l, arm_r, eye_l, eye_r, brow_l, brow_r and any extras.
Mouths are replacement pieces, as in stop-motion: one is shown at a time.
"""
import sys, os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from forge import *
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','art','story')
MOUTHS=['mouth_rest','mouth_open','mouth_round','mouth_grin','mouth_sad']
INK='2a1a38'

def eyes(m,head,p,r,iris,white='fffaf0',flat=.62,look=.0,oval=1.18,pupil=.5,glow=0):
    # Glossy eyes: ball, iris, pupil and two catch lights, all on the pivot.
    for s,n in ((-1,'eye_l'),(1,'eye_r')):
        c=Vector((p[0]*s,p[1],p[2])); m.pivot(n,head,m.pivots[head][1]+c); c=m.pivots[n][1]; m.kind='gloss'
        m.add(n,Sketch().ball(c,(2*r,2*r*oval,2*r*flat)),white,ao=.35)
        f=r*flat; k=.56
        m.add(n,Sketch().ball(c+Vector((-look*s*r,0,f*.42)),(2*r*.74,2*r*.82*oval,2*f*.72)),lambda q,n_,c=c: mix(iris,mix(iris,'ffffff',.45),max(0,min(1,(c.y-q.y)/r*.8+.35))),ao=0,glow=glow)
        m.add(n,Sketch().ball(c+Vector((-look*s*r,0,f*.66)),(2*r*pupil*.86,2*r*pupil*oval,2*f*.58)),INK,ao=0)
        m.add(n,Sketch().ball(c+Vector((-r*.2,r*.36,f*1.16)),(r*.42,r*.46,r*.16),seg=12).ball(c+Vector((r*.26,-r*.34,f*1.1)),(r*.2,r*.2,r*.12),seg=10),'ffffff',ao=0,glow=1)

def lanterns(m,head,p,w,h,glow_,lean=.12):
    # Spirits of the day have no whites to their eyes: a tall dark almond with
    # the hour burning low inside it.
    for s,n in ((-1,'eye_l'),(1,'eye_r')):
        c=Vector((p[0]*s,p[1],p[2])); m.pivot(n,head,m.pivots[head][1]+c); c=m.pivots[n][1]; m.kind='gloss'; r=(0,.3*s,lean*s)
        m.add(n,Sketch().ball(c,(2*w,2*h,.7*w),r,30),'120a20',ao=.2)
        m.add(n,Sketch().ball(c+Vector((.004*s,-h*.16,w*.22)),(2*w*.52,2*h*.56,w*.34),r),lambda q,n_,c=c: mix(glow_,'ffffff',max(0,min(1,(c.y-q.y)/h*1.1+.1))),ao=0,glow=.95)
        m.add(n,Sketch().ball(c+Vector((-w*.26,h*.42,w*.40)),(w*.52,h*.36,w*.16),r,14).ball(c+Vector((w*.30,-h*.42,w*.42)),(w*.24,h*.16,w*.12),r,10),'ffffff',ao=0,glow=1)

def lids(m,head,p,w,h,color,lash=INK,lean=.0,low=.0):
    # A heavy upper lid with its lashes: most of an expression lives here.
    m.kind='skin'
    for s,n in ((-1,'eye_l'),(1,'eye_r')):
        c=m.pivots[n][1]
        def arc(k,z): return [(c.x+w*1.12*k*(2*t-1),c.y+h*(.62-low)+h*.46*sin(pi*t)+lean*h*(2*t-1)*s,c.z+z-.35*w*abs(2*t-1)**2,0) for t in [i/12 for i in range(13)]]
        m.add(n,Sketch().tube([(x,y,z,w*.30*(.35+.65*sin(pi*i/12))) for i,(x,y,z,_) in enumerate(arc(1,w*.16))],10),color,ao=.2)
        m.add(n,Sketch().tube([(x,y-h*.13,z,w*.12*(.25+1.0*(i/12 if s>0 else 1-i/12))) for i,(x,y,z,_) in enumerate(arc(1.08,w*.42))],8),lash,ao=0)

def nose(sk,h,y,size,length,droop=0,z=.26):
    # Bridge, tip and two wings, fused into the face.
    sk.limb([(0,h.y+y+size*1.7,z-.01,size*.34),(0,h.y+y+size*.6,z+length*.55,size*.42),(0,h.y+y-droop,z+length,size*.55)],12)
    for s in(-1,1): sk.ball((size*.42*s,h.y+y-droop*.4-size*.12,z+length*.5),(size*.62,size*.55,size*.7))
    return sk

def ears(sk,h,x,y,size):
    for s in(-1,1): sk.ball((x*s,h.y+y,-.0),(size*.45,size*1.15,size*.8),(0,.35*s,.18*s))
    return sk

def brow(m,head,p,w,h,color,arch=.12,depth=.06,fat=1):
    m.kind='cloth'
    for s,n in ((-1,'brow_l'),(1,'brow_r')):
        c=m.pivots[head][1]+Vector((p[0]*s,p[1],p[2])); m.pivot(n,head,c)
        pts=[(c.x+w*(t-.5),c.y+arch*sin(pi*t)*w,c.z-depth*abs(t-.5)*1.6,h*(.35+.65*sin(pi*min(1,.18+.8*(t if s<0 else 1-t))))*fat) for t in [i/8 for i in range(9)]]
        m.add(n,Sketch().tube(pts,10),color,ao=.2)

def mouths(m,head,p,w,lip=INK,inside='5b1830',tongue='f0707c',teeth=False,tilt=-.05):
    """Five shapes around the same centre, slightly proud of the face."""
    c=m.pivots[head][1]+Vector(p); piv='mouth'; m.pivot(piv,head,c); m.kind='gloss'
    def curve(bend,wide,r,name):
        pts=[(c.x+w*wide*(t-.5),c.y+bend*w*((t-.5)**2*4-.5),c.z-abs(t-.5)**2*w*.5,r*(.5+.9*sin(pi*t))) for t in [i/12 for i in range(13)]]
        m.add(piv,Sketch().tube(pts,8),lip,name=name,ao=0)
    curve(.22,.8,w*.045,'mouth_rest'); curve(-.24,.66,w*.05,'mouth_sad')
    def hole(ow,oh,name,top=1.0,grin=False):
        def ring(k):
            out=[]
            for i in range(28):
                a=tau*i/28; y=sin(a)*oh*k
                if y>0: y*=top
                if grin: y+=((cos(a))**2)*oh*.42
                out.append((cos(a)*ow*k,y))
            return out
        m.add(piv,Sketch().plate(ring(1.12),w*.05,(c.x,c.y,c.z-.012),(tilt,0,0)),lip,name=name,ao=0)
        m.add(piv,Sketch().plate(ring(.98),w*.05,(c.x,c.y,c.z+.004),(tilt,0,0)),inside,name=name,ao=0)
        m.add(piv,Sketch().ball((c.x,c.y-oh*.52,c.z+.004),(ow*1.15,oh*.75,w*.13)),tongue,name=name,ao=0)
        if teeth: m.add(piv,Sketch().box((c.x,c.y+oh*top*.62+(oh*.12 if grin else 0),c.z+.022),(ow*1.15,oh*.3,w*.05)),'fffdf4',name=name,bevel=.01,ao=0)
    hole(w*.36,w*.27,'mouth_open',.45); hole(w*.2,w*.25,'mouth_round',1); hole(w*.46,w*.3,'mouth_grin',.12,True)

def base(name,head):
    m=Model(name); m.kind={'wick':'matte','bombazine':'cloth','nettle':'skin','tock':'gloss'}.get(name,'cloth'); m.pivot('body','root',(0,0,0)); m.pivot('head','body',head); return m

def wick():
    m=base('wick',(0,.95,0)); h=Vector((0,.95,0))
    def fire(p,n):
        t=(p.y-.55)/1.25
        c=mix('fff2b4','ffc545',min(1,max(0,t*2.6))) if t<.38 else mix('ffc545','ff6a2c',min(1,(t-.38)*2.1))
        return mix(c,'e8344e',max(0,min(.75,(t-.82)*2.6)))
    s=Sketch().ball(h+Vector((0,-.07,0)),(.84,.8,.78)).ball(h+Vector((0,.12,-.02)),(.7,.7,.66))
    s.limb([(0,1.2,-.02,.25),(-.05,1.42,-.06,.17),(.03,1.6,-.1,.1),(.15,1.74,-.1,.035)])
    s.limb([(-.24,1.0,-.1,.17),(-.38,1.2,-.14,.1),(-.37,1.36,-.14,.03)]); s.limb([(.25,.98,-.1,.17),(.4,1.14,-.14,.1),(.42,1.32,-.16,.03)])
    s.limb([(0,1.1,-.26,.17),(-.07,1.3,-.36,.09),(.0,1.46,-.4,.03)])
    m.add('head',s,fire,fuse=.028,smooth=7,tris=7000,glow=lambda p,n:.62-.25*max(0,n.z),ao=.5)
    for sg in(-1,1): m.add('head',Sketch().ball(h+Vector((.27*sg,-.17,.29)),(.17,.1,.1),(0,.5*sg,0)),'ff8f6b',glow=.4,ao=0)
    for sg,n in((-1,'arm_l'),(1,'arm_r')):
        a=Vector((.42*sg,.78,.12)); m.pivot(n,'body',a)
        m.add(n,Sketch().limb([(a.x,a.y,a.z,.055),(a.x+.1*sg,a.y-.12,a.z+.04,.075)]).ball(a+Vector((.12*sg,-.16,.05)),.19).ball(a+Vector((.05*sg,-.12,.11)),.09),lambda p,n:mix('ffb03c','ffe58c',.5+.5*n.y),fuse=.018,smooth=4,tris=900,glow=.5)
        w=Vector((.28*sg,.98,-.22)); m.pivot('wing_'+n[-1],'head',w)
        out=[]
        for i in range(26):
            t=i/25; a_=pi*1.15*t-.25; r=.62*(1+.13*abs(sin(a_*3.5))); out.append((w.x+0*sg,0))
        def lobe(cx,cy,rx,ry,tl):
            return [(sg*(cx+rx*cos(tau*i/28)*cos(tl)-ry*sin(tau*i/28)*sin(tl)),cy+rx*cos(tau*i/28)*sin(tl)+ry*sin(tau*i/28)*cos(tl)) for i in range(28)]
        wing=lambda p,n:mix('fff6cf','ffb04a',min(1,((p.x-w.x)**2+(p.y-w.y)**2)**.5*1.35))
        m.add('wing_'+n[-1],Sketch().plate(lobe(.3,.2,.34,.17,.6),.025,w,(0,.25*sg,0)).plate(lobe(.24,-.08,.24,.12,-.35),.025,w+Vector((0,0,-.02)),(0,.25*sg,0)),wing,glow=.55,bevel=.01,ao=0)
    # Thimble, worn at an angle, dimpled like the real thing.
    q=h+Vector((.1,.53,.03)); r=(.05,0,-.3)
    m.add('head',Sketch().lathe([(.215,-.15),(.2,-.03),(.175,.12),(.145,.2),(.08,.245),(.0,.25)],q,r),lambda p,n:mix('4a5fc4','8fa6f2',.5+.5*n.y),glow=0,kind='metal')
    m.add('head',Sketch().torus(q+Vector((-.045,-.145,0)),.225,.032,r),'ffd27a')
    d=Sketch(); M=turn(r)
    for k in range(3):
        for j in range(12):
            a=tau*(j+.5*k)/12; y=-.05+.085*k; d.ball(q+M@Vector(((.205-.022*k)*cos(a),y,(.205-.022*k)*sin(a))),.035,seg=8)
    m.add('head',d,'36469a',ao=0)
    eyes(m,'head',(.155,-.02,.335),.105,'6b2a3a',white='4a1f36',oval=1.32,pupil=.62)
    brow(m,'head',(.16,.2,.36),.2,.03,'b0402c',arch=.2)
    mouths(m,'head',(0,-.2,.385),.24,lip='8c2f33',inside='7a1f33',tongue='ff8a7a')
    m.bake(reach=.3,skip=MOUTHS); m.join(MOUTHS); return m

def bombazine():
    m=base('bombazine',(0,1.95,.1)); h=Vector((0,1.95,.1))
    coat=lambda p,n: mix(mix('1f4263','3f7ba3',max(0,min(1,p.y/1.9))),'5b9cc0',max(0,n.y)*.35)
    s=Sketch().ball((0,.95,0),(1.72,1.62,1.46)).ball((0,1.4,-.02),(1.42,1.0,1.2)).ball((0,.55,0),(1.62,.95,1.42))
    m.add('body',s,coat,fuse=.045,smooth=9,tris=7000)
    m.add('body',Sketch().ball((0,.88,.2),(1.22,1.38,1.24)).ball((0,1.35,.2),(.92,.72,1.0)),lambda p,n:mix('e5c48f','fff0cf',.5+.5*n.y),fuse=.045,smooth=8,tris=3500)
    # Coat fronts, lapels, belt, buttons and pockets.
    for sg in(-1,1):
        m.add('body',Sketch().tube([(.5*sg,1.62,.42,.07),(.6*sg,1.3,.6,.085),(.62*sg,.95,.68,.085),(.56*sg,.55,.68,.08),(.44*sg,.22,.58,.06)],12),'27506f',smooth=2)
        m.add('body',Sketch().plate([(0,0),(.3*sg,.1),(.34*sg,-.18),(.12*sg,-.42)],.06,(.28*sg,1.62,.55),(-.35,.35*sg,0)),'4f8db0',bevel=.025)
        m.add('body',Sketch().ball((.42*sg,.13,.22),(.62,.3,.86)).ball((.42*sg,.16,.0),(.5,.36,.5)),lambda p,n:mix('3b2433','6b4452',max(0,n.y)),fuse=.03,smooth=5,tris=1500)
        m.add('body',Sketch().box((.74*sg,.98,.36),(.06,.3,.36),(0,.35*sg,.12*sg)),'4f8db0',bevel=.03)
        a=Vector((.76*sg,1.38,.05)); n='arm_l' if sg<0 else 'arm_r'; m.pivot(n,'body',a)
        m.add(n,Sketch().ball(a,(.44,.46,.46)).limb([(a.x,a.y,a.z,.21),(a.x+.17*sg,a.y-.34,a.z+.06,.2),(a.x+.2*sg,a.y-.58,a.z+.16,.19)]),coat,fuse=.03,smooth=6,tris=2400)
        m.add(n,Sketch().torus((a.x+.2*sg,a.y-.6,a.z+.17),.19,.055,(.3,0,.1*sg)),'ffc85e')
        m.add(n,Sketch().ball((a.x+.21*sg,a.y-.78,a.z+.22),(.36,.42,.34)).ball((a.x+.06*sg,a.y-.74,a.z+.32),(.15,.24,.16)),lambda p,n:mix('80666f','b0949c',.5+.5*n.y),fuse=.025,smooth=5,tris=1000,kind='skin')
    m.add('body',Sketch().torus((0,.7,.0),.83,.075,seg=64,squash=(1,.88)),'7a4030')
    m.add('body',Sketch().torus((0,.7,.84),.15,.04,(pi/2,0,0),squash=(1.1,.9)),'ffc85e')
    b=Sketch()
    for i in range(3): b.ball((0,.98+.23*i,.83-.045*i),(.13,.13,.08))
    m.add('body',b,'ffc85e')
    # The satchel he would rather not discuss, with a letter peeking out.
    m.add('body',Sketch().box((-.86,.72,-.3),(.26,.56,.72),(0,.3,.06)),lambda p,n:mix('7d4527','b06a3c',p.y),bevel=.07,sub=1)
    m.add('body',Sketch().box((-.96,.86,-.32),(.1,.36,.78),(0,.3,.02)),'c98049',bevel=.05)
    m.add('body',Sketch().ball((-1.03,.72,-.35),.1),'ffc85e')
    m.add('body',Sketch().box((-.84,1.04,-.2),(.05,.2,.36),(.18,.3,.1)),'fff4dc',bevel=.01)
    m.add('body',Sketch().tube([(-.8,.95,-.25,.045),(-.62,1.42,.2,.045),(-.1,1.72,.42,.045),(.4,1.78,.2,.045),(.55,1.6,-.35,.045)],8),'7a4030')
    skin=lambda p,n: mix(mix('7f646d','a88b92',max(0,min(1,(p.y-1.5)/.9))),'c9aeb2',max(0,n.y)*.3)
    s=Sketch().ball(h,(1.24,1.0,1.08)).ball(h+Vector((0,-.22,.04)),(1.12,.72,1.02)).ball(h+Vector((0,-.05,.3)),(.8,.6,.62))
    m.add('head',s,skin,fuse=.035,smooth=8,tris=4500,kind='skin')
    s=Sketch()
    for sg in(-1,1): s.ball(h+Vector((.2*sg,-.17,.54)),(.46,.38,.38))
    m.add('head',s,lambda p,n:mix('a98a91','d6bcbf',.5+.5*n.y),fuse=.025,smooth=5,tris=2000,kind='skin')
    m.add('head',Sketch().ball(h+Vector((0,.02,.68)),(.27,.19,.2)),lambda p,n:mix('3f2734','7d5563',max(0,n.y)),kind='gloss')
    for sg in(-1,1):
        m.add('head',Sketch().tube([(.2*sg,1.68,.62,.075),(.23*sg,1.5,.68,.066),(.24*sg,1.32,.7,.045),(.235*sg,1.2,.69,.012)],12),lambda p,n:mix('fff4d6','e6cf9c',max(0,(1.7-p.y))))
        # A moustache with ambitions.
        for k,(l,dy,r) in enumerate([(.66,.13,.085),(.5,-.02,.075),(.34,-.13,.06)]):
            x0=.05*sg; y0=h.y-.12-.05*k
            m.add('head',Sketch().tube([(x0+sg*l*t,y0+dy*t*t-.09*sin(pi*t),h.z+.7-.34*t*t,r*(1-t)**.55+.006) for t in[i/9 for i in range(10)]],10),mix('fff6e4','e9d9bd',k*.4),ao=.6)
        m.add('head',Sketch().ball(h+Vector((.55*sg,-.16,.2)),(.2,.2,.2)),'c98d8f',ao=0) if False else None
    # Pith helmet with band, badge and goggles nobody asked about.
    hat=lambda p,n:mix('b98a4b','f0cd8a',.5+.5*n.y)
    m.add('head',Sketch().lathe([(.58,-.08),(.575,.06),(.52,.25),(.38,.41),(.18,.49),(0,.5)],h+Vector((0,.47,-.05)),(-.1,0,0),seg=48),hat)
    m.add('head',Sketch().lathe([(.52,.0),(.8,-.075),(.84,-.085),(.83,-.045),(.55,.05)],h+Vector((0,.44,-.03)),(-.1,0,0),seg=48),hat)
    m.add('head',Sketch().torus(h+Vector((0,.5,-.04)),.585,.05,(-.1,0,0)),'7a4030')
    m.add('head',Sketch().ball(h+Vector((0,.97,-.1)),.12),'ffc85e')
    for sg in(-1,1):
        m.add('head',Sketch().torus(h+Vector((.17*sg,.62,.54)),.13,.035,(pi/2-.3,0,0)),'ffc85e')
        m.add('head',Sketch().ball(h+Vector((.17*sg,.62,.53)),(.24,.24,.09),(-.3,0,0)),'8fe3f2',glow=.35,ao=0)
    eyes(m,'head',(.25,.15,.45),.135,'3f7f9f',look=.1)
    m.pivot('monocle','head',h+Vector((.25,.15,.57)))
    m.add('monocle',Sketch().torus(h+Vector((.25,.15,.57)),.165,.022,(pi/2,0,0)),'ffc85e',ao=0)
    m.add('monocle',Sketch().tube([(.41,2.0,.64,.01),(.52,1.8,.6,.01),(.5,1.6,.62,.01)],6),'ffc85e',ao=0)
    brow(m,'head',(.26,.35,.53),.34,.055,'fff4dd',arch=.16)
    mouths(m,'head',(0,-.4,.62),.3)
    m.bake(reach=.55,skip=MOUTHS); m.join(MOUTHS); return m

def nettle():
    m=base('nettle',(0,1.42,.22)); h=Vector((0,1.42,.22))
    skin=lambda p,n:mix(mix('6f9148','a5c76e',max(0,min(1,p.y/1.6))),'cfe59a',max(0,n.y)*.4)
    # Shell: a domed back with raised plates and a gilt rim.
    c=Vector((0,.82,-.2)); R=turn((-1.15,0,0))
    m.add('body',Sketch().lathe([(.0,-.05),(.5,-.05),(.56,.02),(.53,.14),(.44,.28),(.28,.39),(.12,.43),(0,.435)],c,(-1.15,0,0),squash=1.18),lambda p,n:mix('35522e','5f8a45',.5+.5*n.y))
    pl=Sketch()
    for ring,cnt,rad,y in((0,1,0,.44),(1,6,.29,.34),(2,10,.47,.16)):
        for j in range(cnt):
            a=tau*j/cnt; L=Vector((rad*cos(a),y,rad*sin(a)*1.18)); up=Vector((cos(a)*rad*1.6,1-.9*rad,sin(a)*rad*1.6)).normalized()
            q=Vector((0,1,0)).rotation_difference(up).to_matrix().to_4x4()
            hexa=[(.135*cos(tau*k/6),.135*sin(tau*k/6)) for k in range(6)]
            mm=R@Matrix.Translation(L)@q@Matrix.Rotation(-pi/2,4,'X'); wp=c+mm.to_translation(); e=mm.to_euler('YXZ')
            pl.plate(hexa,.07,wp,(e.x,e.y,e.z))
    m.add('body',pl,lambda p,n:mix('6f9a4c','b7cf6c',max(0,n.y*.7+.3)),bevel=.03)
    m.add('body',Sketch().torus(c+R@Vector((0,.0,0)),.57,.06,(-1.15,0,0),seg=48,squash=(1,1.18)),'f1c069')
    m.add('body',Sketch().ball((0,.72,.12),(.82,.98,.66)).ball((0,.5,.1),(.84,.6,.72)),lambda p,n:mix('d9bd77','f7e9b5',.5+.5*n.y),fuse=.03,smooth=6,tris=2500)
    # Tabard, sash and a medal for every noon she can remember.
    m.add('body',Sketch().lathe([(.43,.56),(.46,.42),(.5,.2),(.52,.16),(.48,.16),(.41,.5)],(0,.08,.06),wave=lambda a,y:1+.035*sin(a*12)*(1 if y<.4 else 0),seg=72,squash=.92),lambda p,n:mix('6e2437','b04a55',max(0,min(1,(p.y-.2)*2.2))),kind='cloth')
    m.add('body',Sketch().torus((0,.63,.07),.44,.045,seg=48,squash=(1,.92)),'f1c069')
    m.add('body',Sketch().tube([(-.36,1.08,.24,.05),(-.05,.92,.47,.05),(.22,.72,.46,.05),(.36,.62,.33,.05)],8),'e8505b')
    md=Sketch()
    for k,(x,y,z) in enumerate([(-.17,.92,.47),(-.02,.82,.51),(.12,.72,.52)]): md.ball((x,y,z),(.11,.11,.05))
    m.add('body',md,'ffd766')
    for sg in(-1,1):
        m.add('body',Sketch().ball((.25*sg,.11,.16),(.36,.24,.5)).limb([(.24*sg,.34,.05,.15),(.25*sg,.13,.08,.16)]),skin,fuse=.022,smooth=5,tris=1200)
        t=Sketch()
        for k in(-1,0,1): t.ball((.25*sg+.09*k,.07,.4),(.08,.07,.09))
        m.add('body',t,'f3e6bd')
        a=Vector((.44*sg,1.0,.1)); n='arm_l' if sg<0 else 'arm_r'; m.pivot(n,'body',a)
        m.add(n,Sketch().limb([(a.x,a.y,a.z,.13),(a.x+.1*sg,a.y-.24,a.z+.06,.105),(a.x+.09*sg,a.y-.42,a.z+.2,.1)]).ball((a.x+.09*sg,a.y-.46,a.z+.26),(.23,.22,.24)),skin,fuse=.02,smooth=5,tris=1400)
        m.add(n,Sketch().lathe([(.24,-.1),(.225,.02),(.16,.12),(0,.16)],(a.x+.03*sg,a.y+.04,a.z),(0,0,-.35*sg)),gilt())
        m.add(n,Sketch().torus((a.x+.03*sg-.035*sg,a.y-.06,a.z),.235,.025,(0,0,-.35*sg)),'b04a55')
    # Her rapier: slim, bright, basket hilt.
    a=m.pivots['arm_r'][1]; g=a+Vector((.09,-.46,.32)); d=Vector((.1,.72,.62)).normalized()
    pt=lambda t,r:(*(g+d*t),r)
    m.add('arm_r',Sketch().tube([pt(.1,.03),pt(.6,.024),pt(1.1,.016),pt(1.32,.003)],6),'fff6da',glow=.2,ao=0,kind='metal')
    m.add('arm_r',Sketch().tube([pt(-.16,.035),pt(.08,.035)],8).ball(g-d*.18,.09),'7a2f3c')
    e=Vector((0,1,0)).rotation_difference(d).to_euler('YXZ')
    m.add('arm_r',Sketch().lathe([(.0,.02),(.07,.03),(.14,.0),(.17,-.06),(.155,-.06),(.12,-.01),(0,.0)],g+d*.1,(e.x,e.y,e.z)),'ffc85e')
    m.add('head',Sketch().limb([(0,1.02,.08,.17),(0,1.24,.15,.15)]),skin,smooth=2,fuse=.02,tris=700)
    s=Sketch().ball(h,(.68,.58,.68)).ball(h+Vector((0,-.1,.18)),(.5,.34,.44)).ball(h+Vector((0,-.03,.34)),(.3,.24,.22))
    m.add('head',s,lambda p,n:mix(skin(p,n),'d5e3a2',max(0,min(.7,(h.y-.04-p.y)*4))),fuse=.02,smooth=6,tris=3500)
    m.add('head',Sketch().ball(h+Vector((-.05,-.0,.445)),.03,seg=8).ball(h+Vector((.05,-.0,.445)),.03,seg=8),'4c6632',ao=0)
    # Laurelled helm with a plume.
    gold=gilt()
    m.add('head',Sketch().lathe([(.355,.0),(.35,.1),(.29,.23),(.16,.32),(0,.34)],h+Vector((0,.06,-.05)),(-.16,0,0),seg=40),gold)
    m.add('head',Sketch().torus(h+Vector((0,.08,-.05)),.36,.035,(-.16,0,0)),'b04a55')
    for j in range(7):
        t=j/6; a_=-.15-1.9*t
        m.add('head',Sketch().ball(h+Vector((0,.5-.16*t*t+.12*sin(pi*t),.12-.58*t)),(.12+.05*sin(pi*t),.34-.08*t,.24),(-.9*t-.1,0,0)),mix('ff6a6a','a82545',t),smooth=1)
    for sg in(-1,1):
        for k in range(4): m.add('head',Sketch().ball(h+Vector((.335*sg-.02*k*sg,.13+.05*k,.09-.12*k)),(.045,.09,.17),(.5,0,0)),'fff0b8',ao=.4)
    eyes(m,'head',(.17,.05,.27),.09,'7a5a1f',oval=1.0,pupil=.55)
    # Heavy lids: she has seen better.
    for sg,n in((-1,'eye_l'),(1,'eye_r')):
        q=m.pivots[n][1]; m.add(n,Sketch().ball(q+Vector((0,.052,.006)),(.2,.115,.15)),'8fb05a',ao=.2)
    brow(m,'head',(.2,.17,.33),.33,.05,'fdfdf2',arch=.1,depth=.14)
    mouths(m,'head',(0,-.15,.415),.24)
    m.bake(reach=.4,skip=MOUTHS); m.join(MOUTHS); return m

def tock():
    m=base('tock',(0,1.46,.04)); h=Vector((0,1.46,.04))
    wood=lambda p,n:mix(mix('8c4a2c','c9804a',.5+.5*sin(p.y*17+2.2*sin(p.x*5+p.z*3))*.35+.2),'eeb074',max(0,n.y)*.4)
    m.add('body',Sketch().lathe([(0,.14),(.24,.16),(.44,.32),(.52,.58),(.5,.84),(.38,1.08),(.22,1.2),(0,1.24)],squash=.92,seg=48),wood)
    m.add('body',Sketch().torus((0,.3,0),.45,.035,squash=(1,.92)).torus((0,1.06,0),.4,.035,squash=(1,.92)),'ffc85e')
    m.add('body',Sketch().lathe([(0,0),(.34,0),(.34,.05),(0,.06)],(0,.7,.42),(pi/2,0,0)),'fff6df',ao=.4)
    m.add('body',Sketch().torus((0,.7,.45),.35,.045,(pi/2,0,0)),gilt())
    t=Sketch()
    for j in range(12):
        a=tau*j/12; t.box((.27*sin(a),.7+.27*cos(a),.485),(.022,.065 if j%3 else .1,.02),(0,0,-a))
    m.add('body',t,'5b3045',ao=0)
    for n,l,w in(('hand_h',.17,.05),('hand_m',.25,.034)):
        m.pivot(n,'body',(0,.7,.5)); m.add(n,Sketch().plate([(-w,0),(0,-.04),(w,0),(w*.5,l*.6),(0,l),(-w*.5,l*.6)],.02,(0,.7,.5)),'3b2348',ao=0)
    m.add('body',Sketch().ball((0,.7,.515),.06,seg=10),'e8505b',ao=0)
    m.pivot('key','body',(0,.8,-.5))
    k=Sketch().tube([(0,.8,-.42,.06),(0,.8,-.72,.055)],10)
    for sg in(-1,1): k.torus((.17*sg,.8,-.76),.14,.045,(pi/2,0,0))
    m.add('key',k,gilt())
    for sg in(-1,1):
        f=Sketch().tube([(.2*sg,.24,.05,.045),(.21*sg,.06,.07,.04)],8)
        for d in(-1,0,1): f.limb([(.21*sg,.05,.08,.04),(.21*sg+.11*d,.035,.27-.03*abs(d),.028)],10)
        m.add('body',f,'ffb23e',fuse=.018,smooth=3,tris=700)
        a=Vector((.47*sg,1.0,.0)); n='arm_l' if sg<0 else 'arm_r'; m.pivot(n,'body',a)
        for j in range(4):
            L=[.62,.56,.46,.34][j]; q=a+Vector((.035*sg*(3-j)*.5,-.03-.02*j,-.16+.11*j))
            m.add(n,Sketch().ball(q+Vector((.05*sg,-L*.5,.02*j)),(.1,L,.2),(-.12+.1*j,0,.16*sg)),mix('5f2a40','c0665a',j/3),ao=.8)
        m.add(n,Sketch().ball(a+Vector((.02*sg,-.03,0)),(.18,.26,.42)),'8f4550')
    s=Sketch().ball(h,(.86,.76,.78)).ball(h+Vector((0,-.18,.0)),(.7,.5,.66))
    m.add('head',s,lambda p,n:mix(mix('b5623a','e79a5c',max(0,min(1,(p.y-1.1)/.7))),'ffd9a0',max(0,min(1,(n.z-.55)*1.6))),fuse=.026,smooth=6,tris=3500)
    # The cuckoo-house roof he left home in, shingled.
    for sg in(-1,1):
        for r in range(4):
            for c_ in range(5):
                q=h+Vector((sg*(.09+.13*r),.545-.105*r,-.36+.18*c_+(.09 if r%2 else 0)-.045))
                m.add('head',Sketch().box(q,(.19,.045,.19),(0,0,-.69*sg)),mix('6b2f49','a84c5c',(r*3+c_*5)%4/3),bevel=.014,ao=.7)
    m.add('head',Sketch().tube([(0,h.y+.6,-.42,.045),(0,h.y+.6,.42,.045)],8).ball((0,h.y+.6,.44),.12).ball((0,h.y+.6,-.44),.12),'ffc85e')
    m.add('head',Sketch().box(h+Vector((.26,.6,-.12)),(.13,.28,.13)),'8a5548',bevel=.02)
    for sg in(-1,1):
        m.add('head',Sketch().torus(h+Vector((.21*sg,.03,.36)),.2,.036,(pi/2,.12*sg,0)),gilt())
    m.add('head',Sketch().tube([(-.05,h.y+.07,.44,.022),(.05,h.y+.07,.44,.022)],8),'ffc85e')
    eyes(m,'head',(.21,.03,.32),.165,'e8783a',oval=1.0,pupil=.5,look=.18,flat=.5)
    brow(m,'head',(.23,.27,.36),.24,.03,'6b2f49',arch=.14)
    m.add('head',Sketch().tube([(0,h.y-.08,.36,.1),(0,h.y-.11,.5,.075),(0,h.y-.17,.61,.022)],12),lambda p,n:mix('e8862c','ffcf63',.5+.5*n.y))
    m.pivot('jaw','head',h+Vector((0,-.18,.36)))
    m.add('jaw',Sketch().tube([(0,h.y-.19,.34,.075),(0,h.y-.22,.45,.055),(0,h.y-.23,.53,.018)],12),'d9742a')
    m.add('head',Sketch().ball(h+Vector((.33,-.13,.26)),(.16,.09,.08),(0,.6,0)).ball(h+Vector((-.33,-.13,.26)),(.16,.09,.08),(0,-.6,0)),'ff9c7a',ao=0)
    m.bake(reach=.4); m.join(); return m

def person(name,skin_,p):
    """The tall ones share a neck, a long face and hands."""
    m=base(name,(0,2.28,0)); return m,Vector((0,2.28,0))

def hand(sk,x,y,z,s):
    sk.ball((x,y,z),(.15,.19,.13))
    for k in range(4): sk.limb([(x+(k-1.5)*.036,y-.06,z+.01,.024),(x+(k-1.5)*.044,y-.2+.015*abs(k-1.5),z+.05,.017)],10)
    sk.limb([(x-.06*s,y,z+.04,.026),(x-.1*s,y-.09,z+.09,.02)],10)
    return sk

def vesper():
    m,h=person('vesper',None,None)
    dusk=lambda p,n:mix(mix('ff9a6b','8a4a94',max(0,min(1,p.y/.55))),mix('4a2d7a','241a4d',max(0,min(1,(p.y-.9)/.9))),max(0,min(1,(p.y-.2)/.75)))
    fold=lambda a,y:1+(.075*sin(a*9+.6*sin(a*2)))*max(0,min(1,(1.1-y)))
    m.add('body',Sketch().lathe([(.0,.08),(.55,.06),(.66,.04),(.62,.3),(.47,.75),(.33,1.15),(.29,1.35),(.34,1.62),(.31,1.8),(.16,1.93),(0,1.95)],wave=fold,seg=96,squash=.88),dusk,glow=lambda p,n:max(0,.55-p.y*1.6))
    # Stars sewn along the coat, thick at the hem.
    random.seed(8); st=Sketch()
    for i in range(70):
        a=random.uniform(-2.7,2.7)+pi/2; y=.12+1.2*random.random()**1.8; r=np.interp(y,[.04,.3,.75,1.15,1.35],[.665,.63,.48,.34,.3])*fold(a,y)
        st.ball((r*cos(a),y,r*sin(a)*.88),random.uniform(.018,.045),seg=6)
    m.add('body',st,'fff3c0',glow=1,ao=0)
    m.add('body',Sketch().plate([(-.13,.0),(.13,0),(.1,-.3),(0,-.62),(-.1,-.3)],.05,(0,1.8,.29),(-.06,0,0)),lambda p,n:mix('ff8a5c','ffd9a0',(p.y-1.2)*1.7),bevel=.015)
    b=Sketch()
    for i in range(3): b.ball((0,1.6-.17*i,.345),(.06,.06,.04))
    m.add('body',b,'fff0b0',glow=.8,ao=0)
    for sg in(-1,1):
        m.add('body',Sketch().plate([(0,.12),(.2*sg,.17),(.27*sg,-.05),(.16*sg,-.12),(.2*sg,-.22),(.03*sg,-.62)],.045,(.09*sg,1.78,.27),(-.12,.3*sg,0)),'6a3f9a',bevel=.016)
        a=Vector((.33*sg,1.76,0)); n='arm_l' if sg<0 else 'arm_r'; m.pivot(n,'body',a)
        m.add(n,Sketch().ball(a,(.26,.26,.27)).limb([(a.x,a.y,a.z,.125),(a.x+.13*sg,a.y-.4,a.z+.02,.1),(a.x+.12*sg,a.y-.74,a.z+.16,.115)]),lambda p,n_:mix('6a3f9a','33225f',max(0,min(1,(p.y-1.0)/.8))),fuse=.022,smooth=5,tris=2000)
        m.add(n,Sketch().torus((a.x+.12*sg,a.y-.77,a.z+.17),.115,.035,(.3,0,0)),'ffb27c')
        m.add(n,hand(Sketch(),a.x+.12*sg,a.y-.9,a.z+.21,sg),lambda p,n_:mix('c9a3cf','f6e3ef',.5+.5*n_.y),fuse=.012,smooth=3,tris=1500,kind='skin')
        # Cape halves lined with the last of the sunset.
        c=Vector((.2*sg,1.84,-.2)); pn='cape_'+n[-1]; m.pivot(pn,'body',c)
        for z,col in((-.02,('22174a','4a2d7a')),(.03,('ff7a5c','ffc27c'))):
            sk=Sketch(); g=[]
            for i in range(13):
                row=[]
                for j in range(13):
                    u,v=i/12,j/12; w_=.12+.95*v
                    x=c.x-.2*sg+sg*(u*w_*.95); y=c.y+.05-1.72*v-.14*abs(sin(u*pi*2.5))*v; zz=c.z-.12-.34*v+.1*sin(u*9)*v+.16*u*u+z
                    row.append(sk.bm.verts.new(V((x,y,zz))))
                g.append(row)
            for i in range(12):
                for j in range(12): sk.bm.faces.new((g[i][j],g[i+1][j],g[i+1][j+1],g[i][j+1]))
            m.add(pn,sk,lambda p,n_,col=col:mix(col[1],col[0],max(0,min(1,(p.y-.2)/1.6))),ao=.5,shade='cloth')
    # High collar framing a long, tired, kindly face.
    sk=Sketch(); g=[]
    for i in range(17):
        a=lerp(-2.35,2.35,i/16)-pi/2; row=[]
        for v,(r,y) in enumerate(((.19,1.8),(.3,1.92),(.42,2.04)) ): row.append(sk.bm.verts.new(V((r*cos(a),y,r*sin(a)))))
        g.append(row)
    for a,b_ in zip(g,g[1:]):
        for k in range(2): sk.bm.faces.new((a[k],b_[k],b_[k+1],a[k+1]))
    m.add('body',sk,lambda p,n_:mix('4a2d7a','ff9a6b',max(0,min(1,(p.y-1.95)*2.4))),shade='cloth')
    face=lambda p,n:mix(mix('a99cc8','f6f0fb',max(0,min(1,(p.y-1.86)/.5+.25*n.z))),'ffb9a0',max(0,min(.5,(abs(p.x)-.13)*3))*max(0,min(1,(2.3-p.y)*4)))
    s=Sketch().ball(h+Vector((0,.07,0)),(.58,.62,.54)).ball(h+Vector((0,-.14,.06)),(.42,.46,.4)).ball(h+Vector((.15,-.07,.17)),(.2,.16,.16)).ball(h+Vector((-.15,-.07,.17)),(.2,.16,.16)).limb([(0,h.y-.26,.12,.12),(0,h.y-.35,.15,.075)]).limb([(0,1.86,0,.1),(0,2.06,0,.1)])
    nose(s,h,-.055,.085,.115,.03)
    m.add('head',s,face,fuse=.017,smooth=9,tris=3800,kind='skin',ao=.45)
    hair=lambda p,n:mix('1f1644','5b3f96',max(0,n.y)*.8)
    for sg in(-1,1):
        # Long waves that turn up at the tips, each lock its own shade.
        for k in range(6):
            pts=[]
            for q_ in range(13):
                t_=q_/12; wv=sin(t_*pi*2.1+k*.55)*.045*t_
                pts.append(((.25+.10*sin(pi*min(1,t_*1.2))+.10*t_*t_+.012*k)*sg+wv*sg,h.y+.24-.02*k-(.66+.05*(k%3))*t_+.10*max(0,t_-.8)*5*(k%2),.15-.085*k+.05*sin(t_*3+k),(.062-.004*k)*(1-t_**3)**.7+.006))
            m.add('head',Sketch().tube(pts,10),(lambda k:lambda p,n:mix(mix('1f1644','35246e',k%3/2),mix('6b4db0','a07ad0',k%2),max(0,n.y)*.7+max(0,min(.5,(2.05-p.y)*.9))))(k),ao=.6)
        # A moustache that droops in proportion to the evening.
        m.add('head',Sketch().tube([(.012*sg+sg*.33*t,h.y-.125-.02*sin(pi*t)-.17*t*t+.10*t**6,.325-.13*t*t,.026*(1-t)**.6+.003) for t in[i/9 for i in range(10)]],10),hair,ao=.3)
    # Hat brim like a horizon; the first star of night pinned to the band.
    H=h+Vector((0,.3,-.02)); r=(-.1,0,.07)
    m.add('head',Sketch().lathe([(.3,.02),(.5,-.01),(.6,.03),(.64,.075),(.61,.085),(.5,.035),(.3,.06)],H,r,seg=56),hair)
    m.add('head',Sketch().lathe([(.3,.0),(.285,.2),(.3,.42),(.335,.62),(.3,.65),(.16,.6),(0,.585)],H,r,seg=48),lambda p,n:mix('241a4d','4a3490',max(0,min(1,(p.y-2.6)*1.6))))
    m.add('head',Sketch().torus(H+Vector((0,.09,0)),.305,.045,r),'ff9a6b',glow=.45)
    q=H+Vector((.17,.16,.29)); star=[((.15 if i%2==0 else .055)*sin(tau*i/10),(.15 if i%2==0 else .055)*cos(tau*i/10)) for i in range(10)]
    m.add('head',Sketch().plate(star,.05,q,(0,.45,.2)),'fff6cc',glow=1,ao=0,bevel=.01)
    lanterns(m,'head',(.125,.045,.235),.058,.105,'b48cff',-.16)
    lids(m,'head',(.125,.045,.235),.058,.105,'d9c8e6',lean=-.18,low=.12)
    brow(m,'head',(.135,.215,.265),.15,.022,'2c1f57',arch=.1)
    mouths(m,'head',(0,-.235,.32),.16,lip='5b2f63')
    grow(m,1.32); m.bake(reach=.45,skip=MOUTHS); m.join(MOUTHS); return m

def grow(m,k):
    # Tall people keep storybook proportions.
    m.pivots['head'][0].scale=(k,)*3

def lerp(a,b,t): return a+(b-a)*t

def page(sk,p,w,h_,rot,curl=.12,n=7):
    M=turn(rot); P=Vector(p); g=[]
    for i in range(n):
        row=[]
        for j in range(4):
            u,v=i/(n-1)-.5,j/3-.5; row.append(sk.bm.verts.new(V(P+M@Vector((v*w,-u*h_,curl*(u*u*4)-.03*v)))))
        g.append(row)
    for i in range(n-1):
        for j in range(3): sk.bm.faces.new((g[i][j],g[i][j+1],g[i+1][j+1],g[i+1][j]))

def almanac():
    """Miss Almanac. Everything about her has a crease in it."""
    m,h=person('almanac',None,None); paper=lambda lo,hi:(lambda p,n:mix(lo,hi,.5+.5*n.y))
    # A skirt of calendar pages, one row for each month she has tidied.
    m.add('body',Sketch().lathe([(0,.03),(.44,.03),(.4,.4),(.27,.95),(.16,1.2),(0,1.22)],squash=.9),paper('8d8199','d6cadb'))
    for r in range(5):
        y0=1.24-.2*r; y1=y0-.42; R0=.17+.075*r; R1=.27+.108*r; cnt=[7,9,10,12,13][r]
        ink=Sketch(); red=Sketch(); sk=Sketch(); hot=Sketch()
        for j in range(cnt):
            a=tau*(j+.5*(r%2))/cnt+pi/2; w=tau/cnt*.62; tgt=hot if (j*5+r*3)%7==0 else sk; g=[]
            def at(u,v,lift=0):
                # u across the leaf, v down it; the free edge flares and curls
                rr=R0+(R1-R0)*v**1.25+.03*(1-(2*u-1)**2)*v+.05*v**6+lift+.012*(j%2); th=a+(2*u-1)*w*(1-.12*(1-v))
                return Vector((rr*cos(th),y0+(y1-y0)*v+.02*v**5,rr*.92*sin(th)))
            for iu in range(7): g.append([tgt.bm.verts.new(V(at(iu/6,iv/7))) for iv in range(8)])
            for iu in range(6):
                for iv in range(7): tgt.bm.faces.new((g[iu][iv],g[iu+1][iv],g[iu+1][iv+1],g[iu][iv+1]))
            if tgt is sk:
                # Day boxes: a header bar, then a grid with one ring round Tuesday.
                for u0,u1,v0,v1,t in [(.14,.86,.52,.6,red)]+[(.16+.15*c,.25+.15*c,.66+.095*l,.72+.095*l,ink) for l in range(3) for c in range(5)]:
                    q=[at(u,v,.012) for u,v in((u0,v0),(u1,v0),(u1,v1),(u0,v1))]; t.bm.faces.new([t.bm.verts.new(V(p)) for p in q])
        leafy=lambda p,n,y0=y0,y1=y1:mix('cbbdd6','fffaf0',max(0,min(1,(y0-p.y)/(y0-y1)*1.15)))
        m.add('body',sk,leafy,shade='cloth',kind='paper',ao=.75); m.add('body',hot,lambda p,n,y0=y0,y1=y1:mix('8f1f3c','ff5f72',max(0,min(1,(y0-p.y)/(y0-y1)))),shade='cloth',kind='paper',ao=.7)
        m.add('body',ink,'7d6a90',ao=0,kind='paper'); m.add('body',red,'e24a63',ao=0,kind='paper')
    suit=lambda p,n:mix('2b2140','5b4778',.5+.5*n.y)
    m.add('body',Sketch().lathe([(.15,1.18),(.165,1.26),(.235,1.5),(.25,1.68),(.2,1.82),(.08,1.93),(0,1.95)],squash=.78,seg=32),suit)
    m.add('body',Sketch().torus((0,1.21,0),.165,.04,squash=(1,.85)),'e24a63')
    m.add('body',Sketch().plate([(-.07,0),(.07,0),(.1,-.16),(0,-.44),(-.1,-.16)],.03,(0,1.84,.185),(-.12,0,0)),'fffdf6',bevel=.008)
    m.add('body',Sketch().ball((0,1.8,.21),(.09,.09,.05)),'e24a63')
    # Folded shoulders: open books worn as epaulettes.
    for sg in(-1,1):
        a=Vector((.25*sg,1.77,0)); n='arm_l' if sg<0 else 'arm_r'; m.pivot(n,'body',a)
        for k in range(5): m.add(n,Sketch().plate([(0,-.17),(.34*sg,-.13),(.36*sg,.13),(0,.17)],.018,a+Vector((0,.05+.028*k,0)),(pi/2,0,(.45-.17*k)*-sg)),'fffaf0' if k%2 else 'dccfe0',bevel=.004)
        m.add(n,Sketch().plate([(0,-.19),(.38*sg,-.15),(.4*sg,.15),(0,.19)],.03,a+Vector((0,.03,0)),(pi/2,0,-.58*sg)),'e24a63',bevel=.006)
        m.add(n,Sketch().limb([(a.x,a.y,a.z,.075),(a.x+.17*sg,a.y-.42,a.z+.0,.055),(a.x+.1*sg,a.y-.8,a.z+.22,.05)],14),suit,fuse=.018,smooth=4,tris=1400)
        m.add(n,Sketch().lathe([(.055,-.06),(.1,.07),(.09,.075),(.045,-.04)],(a.x+.11*sg,a.y-.76,a.z+.2),(.5,0,.1*sg)),'fffdf6')
        m.add(n,hand(Sketch(),a.x+.1*sg,a.y-.9,a.z+.27,sg),lambda p,n_:mix('cfc3da','fbf4fb',.5+.5*n_.y),fuse=.011,smooth=3,tris=1500,kind='skin')
    # Scissors in one hand, always open by a day.
    a=m.pivots['arm_r'][1]+Vector((.1,-.96,.34)); m.pivot('blade_a','arm_r',a); m.pivot('blade_b','arm_r',a)
    for s_,n in((-1,'blade_a'),(1,'blade_b')):
        d=.16*s_
        m.add(n,Sketch().plate([(-.035,-.06),(.035,-.06),(.045,.3),(.012*s_,.86),(-.045,.3)],.022,a+Vector((0,0,.012*s_)),(.9,0,d)),lambda p,n_:mix('9aa3c9','f2f6ff',.5+.5*n_.y),bevel=.006,kind='metal')
        q=a+turn((.9,0,d))@Vector((.09*s_,-.2,0)); m.add(n,Sketch().torus(q,.085,.026,(.9+pi/2,0,d)),'e24a63')
    m.add('arm_r',Sketch().ball(a,.06),'ffc85e')
    face=lambda p,n:mix(mix('d8c8de','fff6f8',max(0,min(1,(p.y-1.95)/.45))),'ff9fa8',max(0,min(.7,(abs(p.x)-.13)*4.2))*max(0,min(1,(2.24-p.y)*7))*max(0,n.z))
    s=Sketch().ball(h+Vector((0,.05,0)),(.54,.6,.52)).ball(h+Vector((0,-.15,.05)),(.38,.36,.38)).ball(h+Vector((.15,-.05,.17)),(.17,.12,.13)).ball(h+Vector((-.15,-.05,.17)),(.17,.12,.13)).ball(h+Vector((0,-.285,.13)),(.17,.12,.14)).limb([(0,1.86,0,.07),(0,2.08,0,.075)])
    nose(s,h,-.06,.06,.15,-.015,.235)
    m.add('head',s,face,fuse=.016,smooth=7,tris=3800,kind='skin',ao=.45)
    # Hair: a bun of stacked pages with a ribbon bookmark and a quill through it.
    hair=lambda p,n:mix('4a1730','a83652',max(0,n.y)*.9)
    s=Sketch().ball(h+Vector((0,.13,-.06)),(.64,.6,.6)).ball(h+Vector((-.13,.27,.17)),(.4,.2,.26),(0,0,.35)).ball(h+Vector((.14,.27,.17)),(.4,.2,.26),(0,0,-.35))
    m.add('head',s,hair,fuse=.02,smooth=5,tris=2600)
    for sg in(-1,1): m.add('head',Sketch().tube([(.27*sg,h.y+.2,.12,.06),(.31*sg,h.y+.0,.13,.05),(.27*sg,h.y-.16,.17,.03),(.32*sg,h.y-.24,.2,.006)],10),hair)
    for k in range(9):
        a_=k*.7; m.add('head',Sketch().lathe([(0,-.018),(.235-.014*abs(k-3),-.018),(.24-.014*abs(k-3),.012),(0,.018)],h+Vector((.02*sin(a_),.42+.045*k,-.1+.015*cos(a_))),(.06*sin(a_*2),0,.07*cos(a_*3))),'fff8ea' if k%2 else 'd9c8d6',ao=.8)
    m.add('head',Sketch().lathe([(0,-.02),(.22,-.02),(.21,.03),(0,.05)],h+Vector((0,.85,-.1)),(0,0,.05)),'e24a63')
    m.pivot('ribbon','head',h+Vector((-.12,.6,-.28)))
    m.add('ribbon',Sketch().tube([(-.12,h.y+.6,-.28,.035),(-.2,h.y+.3,-.42,.04),(-.13,h.y-.05,-.46,.04),(-.22,h.y-.42,-.5,.045),(-.2,h.y-.5,-.5,.004)],4),'e24a63')
    q=h+Vector((.05,.62,-.05)); d=Vector((.8,.45,.1)).normalized()
    m.add('head',Sketch().tube([(*(q-d*.4),.006),(*(q-d*.3),.014),(*(q+d*.45),.014)],6),'ffc85e')
    fe=[(0,0),(.07,.12),(.09,.3),(.05,.5),(0,.62),(-.05,.46),(-.08,.28),(-.05,.1)]
    m.add('head',Sketch().plate(fe,.02,q+d*.35,(0,0,-1.06)),lambda p,n:mix('8fa8f0','f2f6ff',max(0,min(1,(p.x-.25)*1.6))),bevel=.006)
    # Half-moon spectacles on a chain.
    for sg in(-1,1): m.add('head',Sketch().torus(h+Vector((.125*sg,-.02,.315)),.1,.012,(pi/2,.1*sg,0)),'ffc85e',ao=0)
    m.add('head',Sketch().tube([(-.03,h.y-.01,.34,.01),(.03,h.y-.01,.34,.01)],6),'ffc85e',ao=0)
    lanterns(m,'head',(.125,.02,.225),.056,.09,'ff5a72',.2)
    lids(m,'head',(.125,.02,.225),.056,.09,'e9b7c9',lean=.34,low=.02)
    brow(m,'head',(.13,.175,.29),.17,.014,'7a2340',arch=.28)
    mouths(m,'head',(0,-.2,.285),.15,lip='c2304c',inside='5b1830',teeth=True)
    grow(m,1.32); m.bake(reach=.4,skip=MOUTHS); m.join(MOUTHS); return m

def morning():
    """The other half of the correspondence."""
    m,h=person('morning',None,None)
    dawn=lambda p,n:mix(mix('8fd8ff','ffd6b8',max(0,min(1,p.y/.7))),mix('ffc2a0','fff2d0',max(0,min(1,(p.y-1.0)/.8))),max(0,min(1,(p.y-.4)/.8)))
    fold=lambda a,y:1+(.06*sin(a*11))*max(0,min(1,(1.2-y)))
    m.add('body',Sketch().lathe([(0,.05),(.6,.05),(.74,.03),(.66,.28),(.46,.72),(.26,1.12),(.22,1.28),(.29,1.55),(.27,1.75),(.12,1.9),(0,1.92)],wave=fold,seg=96,squash=.92),dawn,glow=lambda p,n:max(0,.35-p.y*.4))
    m.add('body',Sketch().torus((0,1.25,0),.23,.04,squash=(1,.9)),'ffcf6b',glow=.3)
    for k in range(3): m.add('body',Sketch().torus((0,.3+.24*k,0),.655-.115*k,.018,seg=64,squash=(1,.92)),'fff7de',glow=.7,ao=0)
    for sg in(-1,1):
        a=Vector((.28*sg,1.72,0)); n='arm_l' if sg<0 else 'arm_r'; m.pivot(n,'body',a)
        m.add(n,Sketch().ball(a+Vector((.02*sg,-.02,0)),(.34,.32,.32)),dawn,smooth=1)
        m.add(n,Sketch().limb([(a.x,a.y,a.z,.075),(a.x+.15*sg,a.y-.38,a.z+.02,.055),(a.x+.1*sg,a.y-.74,a.z+.2,.05)],14),'c98262',fuse=.018,smooth=4,tris=1200)
        m.add(n,hand(Sketch(),a.x+.1*sg,a.y-.84,a.z+.24,sg),lambda p,n_:mix('b56f52','e6a681',.5+.5*n_.y),fuse=.011,smooth=3,tris=1500,kind='skin')
        sk=Sketch()
        for k in range(5): sk.tube([(.1*sg+.09*k*sg*.3,1.8,-.16,.05),(.2*sg+.1*k*sg,1.3,-.34-.03*k,.07),(.24*sg+.15*k*sg,.7,-.42,.06),(.3*sg+.17*k*sg,.35,-.5,.01)],6)
        pn='cape_'+n[-1]; m.pivot(pn,'body',(.12*sg,1.8,-.16)); m.add(pn,sk,lambda p,n_:mix('ffb0a0','fff0c8',max(0,min(1,p.y/1.6))),glow=.35,ao=.4)
    skin=lambda p,n:mix(mix('a8603f','f2bd92',max(0,min(1,(p.y-1.95)/.5))),'ff8f7a',max(0,min(.6,(abs(p.x)-.13)*3.5))*max(0,min(1,(2.26-p.y)*6)))
    s=Sketch().ball(h+Vector((0,.05,0)),(.58,.6,.56)).ball(h+Vector((0,-.16,.03)),(.42,.4,.40)).ball(h+Vector((0,-.31,.06)),(.18,.14,.2)).ball(h+Vector((.15,-.08,.15)),(.19,.15,.15)).ball(h+Vector((-.15,-.08,.15)),(.19,.15,.15)).limb([(0,1.84,0,.08),(0,2.06,0,.085)])
    nose(s,h,-.07,.075,.07,-.02,.255)
    m.add('head',s,skin,fuse=.017,smooth=7,tris=3600,kind='skin',ao=.45)
    hair=lambda p,n:mix('ff9a5a','ffe9a8',max(0,min(1,(p.y-1.9)*1.1+.25*n.y)))
    s=Sketch().ball(h+Vector((0,.14,-.08)),(.68,.62,.62)); random.seed(3)
    for k in range(16):
        a=lerp(-.35,pi+.35,k/15); s.ball(h+Vector((.31*cos(a),.12+.24*sin(a),.1+.08*sin(k*2.1))),.2+.05*sin(k*3))
    for k in range(18): a=random.uniform(0,tau); s.ball(h+Vector((.36*cos(a),-.12-.3*random.random(),-.2+.1*sin(a))),.22)
    m.add('head',s,hair,fuse=.022,smooth=5,tris=4200,glow=.25)
    # A sunrise for a hat.
    H=h+Vector((0,.36,-.16)); r=(-.45,0,0); m.add('head',Sketch().lathe([(0,0),(.78,-.01),(.8,.02),(.4,.04),(0,.05)],H,r,seg=64),lambda p,n:mix('ffb36b','fff3c8',min(1,(p-H).length*1.2)),glow=.5,ao=.2)
    ry=Sketch()
    for k in range(17):
        a=lerp(0,tau,k/17); M=turn(r); q=H+M@Vector((.88*cos(a),.01,.88*sin(a))); q2=H+M@Vector(((1.02+.1*(k%2))*cos(a),.01,(1.02+.1*(k%2))*sin(a))); ry.tube([(*q,.035),(*q2,.004)],6)
    m.add('head',ry,'fff0a8',glow=1,ao=0)
    lanterns(m,'head',(.13,.02,.232),.06,.1,'8fe6ff',.05)
    lids(m,'head',(.13,.02,.232),.06,.1,'f0a87c',lash='6b2f2a',lean=.1,low=-.06)
    brow(m,'head',(.14,.175,.285),.17,.018,'c96a3c',arch=.2)
    mouths(m,'head',(0,-.2,.262),.19,lip='a8423f')
    grow(m,1.32); m.bake(reach=.45,skip=MOUTHS); m.join(MOUTHS); return m

ALL=dict(wick=wick,bombazine=bombazine,nettle=nettle,tock=tock,vesper=vesper,almanac=almanac,morning=morning)
def show(m,mouth='mouth_rest'):
    for o in bpy.data.objects:
        n=o.name.split('.')[0]
        if n in MOUTHS: o.hide_render=n!=mouth
if __name__=='__main__':
    os.makedirs(OUT,exist_ok=True); args=[a for a in sys.argv[1:]]; shots=None
    if '--shots' in args: i=args.index('--shots'); shots=args[i+1]; del args[i:i+2]
    for n in args or ALL:
        reset(); m=ALL[n]()
        export(os.path.join(OUT,n+'.glb'),[m.pivots['root'][0]])
        t=sum(len(p.vertices)-2 for o in bpy.data.objects if o.type=='MESH' for p in o.data.polygons); print(n,'triangles',t,flush=True)
        if shots:
            show(m); tall={'wick':1.9,'nettle':2.1,'tock':2.2,'bombazine':2.9}.get(n,3.3); mid=tall*.5+(.2 if n=='wick' else 0)
            lamp('AREA',(3,4.5,4),420,'fff0dc',2,(0,mid,0)); lamp('AREA',(-4,2.5,2),130,'9fb4ff',3,(0,mid,0)); lamp('AREA',(-1.5,4,-4),420,'ffb48c',2,(0,mid,0))
            shoot(os.path.join(shots,n+'.png'),(tall*.5,mid+.25,tall*2.0),(0,mid,0),lens=60,size=(560,640),samples=16)
