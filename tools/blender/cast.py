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

def eyes(m,head,p,r,iris,white='fffaf0',flat=.62,look=.0,oval=1.18,pupil=.5,glow=0,disc=1):
    # Glossy eyes: ball, iris, pupil and two catch lights, all on the pivot.
    for s,n in ((-1,'eye_l'),(1,'eye_r')):
        c=Vector((p[0]*s,p[1],p[2])); m.pivot(n,head,m.pivots[head][1]+c); c=m.pivots[n][1]; m.kind='gloss'
        m.add(n,Sketch().ball(c,(2*r,2*r*oval,2*r*flat)),white,ao=.35)
        f=r*flat; k=.56
        m.add(n,Sketch().ball(c+Vector((-look*s*r,0,f*.42)),(2*r*.86*disc,2*r*.90*(oval if disc==1 else disc),2*f*(.74 if disc==1 else .66))),lambda q,n_,c=c: mix(iris,mix(iris,'ffffff',.45),max(0,min(1,(c.y-q.y)/r*.8+.35))),ao=0,glow=glow)
        m.add(n,Sketch().ball(c+Vector((-look*s*r,0,f*.66)),(2*r*pupil*1.14,2*r*pupil*1.22*(oval if disc==1 else 1),2*f*(.60 if disc==1 else .54))),INK,ao=0)
        m.add(n,Sketch().ball(c+Vector((-r*.2,r*.36*min(1,oval),f*1.16)),(r*.50*disc,r*.54*disc,r*.16),seg=16).ball(c+Vector((r*.26,-r*.34,f*1.1)),(r*.2,r*.2,r*.12),seg=10),'ffffff',ao=0,glow=1)

def lanterns(m,head,p,w,h,glow_,lean=.0):
    # Spirits of the day have no whites to their eyes: one calm dark oval with
    # the hour burning low at the bottom of it.
    for s,n in ((-1,'eye_l'),(1,'eye_r')):
        c=Vector((p[0]*s,p[1],p[2])); m.pivot(n,head,m.pivots[head][1]+c); c=m.pivots[n][1]; m.kind='gloss'; r=(0,.34*s,lean*s)
        deep=lambda q,n_,c=c: mix('1d1638',glow_,max(0,min(.92,(c.y-h*.02-q.y)/h*1.15)))
        m.add(n,Sketch().ball(c,(2*w,2*h,.8*w),r,40),deep,ao=0,glow=lambda q,n_,c=c: max(0,min(.55,(c.y-h*.1-q.y)/h)))
        m.add(n,Sketch().ball(c+Vector((-w*.30,h*.42,w*.33)),(w*.56,h*.44,w*.16),r,18),'ffffff',ao=0,glow=1)

def visage(h,wide=.58,jaw=.46,chin=.17,deep=.60,drop=0,cheek=1,neck=.42):
    # A face with bones in it: brow, cheeks, jaw and chin, then a neck.
    s=Clay(.075).ball(h+Vector((0,.085,-.02)),(wide,.56,deep),seg=40).ball(h+Vector((0,-.06,.02)),(wide*.94,.40,deep*.90),seg=40)
    for sg in(-1,1): s.ball(h+Vector((.135*sg*wide/.58,-.075,.145)),(.22*cheek,.17*cheek,.17))
    s.ball(h+Vector((0,-.17-drop*.5,.05)),(jaw,.30+drop*.4,deep*.74)).ball(h+Vector((0,-.275-drop,.15)),(chin,.13,.15))
    return s.limb([(0,h.y-neck,-.02,.090),(0,h.y-.20,-.03,.095)])

def marks(*strokes):
    # Thumb marks: where, how wide, which way. A stroke at x also lands at -x.
    s=[]
    for c,r,o in strokes:
        for sg in((1,-1) if c[0] else (1,)): s.append(((c[0]*sg,c[1],c[2]),r,Vector((o[0]*sg,o[1],o[2]))))
    def f(p):
        q=Vector(p)
        for c,r,o in s:
            k=((p.x-c[0])/r[0])**2+((p.y-c[1])/r[1])**2+((p.z-c[2])/r[2])**2
            if k<9: q+=o*math.exp(-k)
        return q
    return f

def blush(m,h,x,y,z,color):
    for sg in(-1,1): m.add('head',Sketch().ball(h+Vector((x*sg,y,z)),(.105,.055,.022),(-.12,.68*sg,0),20),color,ao=0,kind='skin')

def nose(sk,h,y,size,length,droop=0,z=.26,wings=1,tip=.52):
    # Bridge, tip and two wings, fused into the face.
    sk.k=.06; sk.limb([(0,h.y+y+size*1.9,z-.02,size*.34),(0,h.y+y+size*.6,z+length*.55,size*.40),(0,h.y+y-droop,z+length,size*tip)],12)
    sk.k=.045
    for s in(-1,1): sk.ball((size*.42*s*wings,h.y+y-droop*.4-size*.12,z+length*.5),(size*.62*wings,size*.55,size*.7))
    return sk

def ears(sk,h,x,y,size):
    for s in(-1,1): sk.ball((x*s,h.y+y,-.0),(size*.45,size*1.15,size*.8),(0,.35*s,.18*s))
    return sk

def lids(m,w,h,deep,color,cover=.3,slant=0,turn_=0,line=None,low=0):
    # Upper lids ride on the eyes, so that they blink and widen with them. low adds a lower lid.
    for sg,n in((-1,'eye_l'),(1,'eye_r')):
        c=m.pivots[n][1]; M=turn((0,turn_*sg,0)); A,B,C=w*1.10,h*1.07,deep*1.16
        for part,cov,sl in((1,cover,slant*sg),(-1,low,-slant*sg*.35)):
            if cov<=0: continue
            e=Vector((cos(sl),sin(sl),0)); o=Vector((0,part*h*(1-2*cov),0)); down=Vector((sin(sl),-cos(sl),0))*part
            m.add(n,Sketch().ball(c,(2*A,2*B,2*C),(0,turn_*sg,0),36).cut(c+M@o,M@down),color,ao=.12,kind='skin')
            if line and part>0:
                pts=[]
                for i in range(19):
                    q=o+e*lerp(-1.3*w,1.3*w,i/18); z=1-(q.x/A)**2-(q.y/B)**2
                    if z>0: pts.append((*(c+M@Vector((q.x,q.y,C*z**.5))),.0075*(.45+.55*cos(pi*(i/18-.5)))))
                if len(pts)>2: m.add(n,Sketch().tube(pts,8),line,ao=0,kind='gloss')

def fingers(sk,x,y,z,s,k=1,curl=.32,n=4,fat=1,reach=1):
    """A hand at rest: palm to the hip, thumb forward, each finger bent a little more than the last."""
    sk.ball((x,y-.02*k,z),(.112*k*(.7+.3*fat),.185*k,.165*k)).limb([(x,y+.055*k,z-.004,.050*k),(x,y,z,.056*k)],14)
    for i in range(n):
        u=i/(n-1)-.5; a=curl*(.75+.5*(u+.5)); L=k*reach*(1.05-.62*(u+.1)**2); q=Vector((x+.004*s,y-.088*k+.030*k*abs(u),z-.128*k*u)); pts=[(*q,.032*k*fat)]; ang=.06
        for l,r in((.072,.031),(.058,.028),(.046,.021)): ang+=a; q=q+Vector((-s*sin(ang),-cos(ang),-u*.16))*l*L; pts.append((*q,r*k*fat))
        sk.limb(pts,12)
    sk.limb([(x-.022*s*k,y+.025*k,z+.058*k,.036*k*fat),(x-.046*s*k,y-.035*k,z+.108*k,.031*k*fat),(x-.062*s*k,y-.092*k*reach,z+.126*k,.023*k*fat)],12)
    return sk

def fist(sk,g,d,out,k=1,n=4,fat=1):
    # Fingers closed round a grip that runs through g along d; out is the back of the hand.
    g=Vector(g); d=Vector(d).normalized(); out=Vector(out); out=(out-d*out.dot(d)).normalized(); side=d.cross(out)
    a,b=g+out*.052*k-d*.062*k,g+out*.052*k+d*.062*k; sk.limb([(*a,.050*k),(*b,.054*k)],14)
    for i in range(n):
        t=(i/(n-1)-.5)*.158*k; pts=[]
        for j in range(8): th=lerp(.1,3.7,j/7); pts.append((*(g+d*t+(out*cos(th)+side*sin(th))*(.060*k-.004*k*j/7)),.030*k*fat*(1-.18*j/7)))
        sk.limb(pts,12)
    sk.limb([(*(g+d*.075*k+(out*cos(th)-side*sin(th))*.060*k),.031*k*fat*(1-.2*j/5)) for j,th in enumerate([lerp(.2,2.3,q/5) for q in range(6)])],12)
    return sk

def strands(sk,rows,sides=8):
    # Locks of hair: each row a list of (x,y,z,r).
    for r in rows: sk.tube(r,sides)
    return sk

def brow(m,head,p,w,h,color,arch=.12,depth=.06,fat=1):
    m.kind='cloth'
    for s,n in ((-1,'brow_l'),(1,'brow_r')):
        c=m.pivots[head][1]+Vector((p[0]*s,p[1],p[2])); m.pivot(n,head,c)
        pts=[(c.x+w*(t-.5),c.y+arch*sin(pi*t)*w,c.z-depth*abs(t-.5)*1.6,h*(.35+.65*sin(pi*min(1,.18+.8*(t if s<0 else 1-t))))*fat) for t in [i/8 for i in range(9)]]
        m.add(n,Sketch().tube(pts,10),color,ao=.2)

def mouths(m,head,p,w,lip=INK,inside='5b1830',tongue='f0707c',teeth=False,tilt=-.05,wrap=.5,smile=.22):
    """Five shapes around the same centre, slightly proud of the face."""
    c=m.pivots[head][1]+Vector(p); piv='mouth'; m.pivot(piv,head,c); m.kind='gloss'
    def curve(bend,wide,r,name):
        pts=[(c.x+w*wide*(t-.5),c.y+bend*w*((t-.5)**2*4-.5),c.z-abs(t-.5)**2*w*wrap,r*(.5+.9*sin(pi*t))) for t in [i/12 for i in range(13)]]
        m.add(piv,Sketch().tube(pts,8),lip,name=name,ao=0)
    curve(smile,.8,w*.045,'mouth_rest'); curve(-.24,.66,w*.05,'mouth_sad')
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

def ember(y):
    """What a flame is coloured at each height: blue where it is fed, red where it lets go."""
    stops=[(.47,'2f74ff'),(.53,'52b4ff'),(.585,'c4f1ff'),(.66,'fff6d8'),(.88,'ffe891'),(1.10,'ffc65a'),(1.34,'ff9a55'),(1.58,'ff7360'),(1.82,'ff5c90'),(2.02,'ffb0dc')]
    if y<=stops[0][0]: return rgb(stops[0][1])
    for (a,c),(b,d) in zip(stops,stops[1:]):
        if y<b: return mix(c,d,(y-a)/(b-a))
    return rgb(stops[-1][1])
def wick():
    """Wick. One living flame: a single skin from the foot to every tip, and a face that is drawn on it by art/flame.gdshader, so nothing is stuck on. The empty joints tell the game where that face is."""
    import sculpt as q
    m=base('wick',(0,.95,0)); h=Vector((0,.95,0)); m.name='wick'
    licks=[ # the crown, longest first: x,y,z and thickness
        [(.02,.98,-.05,.27),(-.03,1.27,-.11,.205),(-.135,1.52,-.17,.142),(-.165,1.74,-.21,.082),(-.075,1.92,-.22,.036),(.035,1.985,-.20,.004)],
        [(-.17,.96,-.04,.20),(-.345,1.13,-.06,.128),(-.455,1.305,-.08,.074),(-.455,1.46,-.10,.032),(-.395,1.545,-.10,.004)],
        [(.17,.98,-.10,.19),(.315,1.17,-.14,.122),(.405,1.345,-.17,.068),(.385,1.50,-.19,.028),(.315,1.565,-.19,.004)],
        [(.0,.92,-.17,.22),(.055,1.15,-.33,.140),(.02,1.355,-.44,.078),(-.075,1.50,-.48,.030),(-.135,1.53,-.48,.004)],
        [(-.05,1.10,.10,.13),(-.135,1.235,.185,.076),(-.135,1.345,.235,.044),(-.065,1.395,.262,.022),(-.015,1.365,.275,.004)],
        [(-.24,.82,-.14,.13),(-.375,.90,-.235,.076),(-.440,1.02,-.28,.036),(-.425,1.11,-.29,.004)],[(.24,.82,-.14,.13),(.375,.90,-.235,.076),(.440,1.02,-.28,.036),(.425,1.11,-.29,.004)]]
    ways=[q.curve(l,120) for l in licks]
    def body(p):
        x,y,z=p; ax=np.abs(x)
        d=q.smin(q.egg(p,(0,.875,0),(.375,.345,.345)),q.egg((ax,y,z),(.13,.775,.07),(.255,.215,.255)),.16)
        d=q.smin(d,q.chain(p,[(0,.68,-.01,.20),(0,.545,0,.082),(0,.475,0,.034)],.06),.13)
        for w in ways: d=q.smin(d,q.wire(p,w[:,:3],w[:,3]),.085)
        return d
    fire=lambda p,n: mix(ember(p.y),'fffbe6',max(0,min(1,n.z))*max(0,1-abs(p.y-.80)/.34)*.40)
    m.form('head',body,((-.62,.40,-.62),(.62,2.05,.42)),.0085,9500,fire,glow=.6,ao=0,even=30)
    for n in ('flame_c','flame_l','flame_r','flame_b'): m.pivot(n,'head',(0,1.2,-.1))
    for sg,n in((-1,'arm_l'),(1,'arm_r')):
        a=Vector((.30*sg,.80,.05)); m.pivot(n,'body',a); W=(.47,.605,.125)
        def arm(p,sg=sg):
            r=(p[0]*sg,p[1],p[2]); d=q.chain(r,[(.27,.815,.035,.066),(.39,.725,.065,.049),(W[0],W[1]+.012,W[2]-.004,.041)],.03)
            d=q.smin(d,q.egg(r,(W[0]+.012,W[1]-.050,W[2]+.010),(.047,.062,.058)),.03)
            for i in(-1,0,1): d=q.smin(d,q.chain(r,[(W[0]+.016,W[1]-.085,W[2]+.012+i*.036,.0265),(W[0]+.024,W[1]-.128,W[2]+.018+i*.043,.0250),(W[0]+.004,W[1]-.163,W[2]+.026+i*.045,.0225)],.012),.014)
            return q.smin(d,q.chain(r,[(W[0]-.006,W[1]-.035,W[2]+.045,.027),(W[0]-.022,W[1]-.066,W[2]+.092,.0235),(W[0]-.034,W[1]-.098,W[2]+.108,.0205)],.012),.02)
        lo,hi=(.17,.39,-.08),(.60,.92,.30)
        m.form(n,arm,((lo[0] if sg>0 else -hi[0],lo[1],lo[2]),(hi[0] if sg>0 else -lo[0],hi[1],hi[2])),.0052,2600,lambda p,n_:mix(mix('ffd558','fff4cc',max(0,min(1,(.80-p.y)*6))),'ffa03c',max(0,min(1,(.50-p.y)*9))),glow=.6,ao=0,even=8)
        # Wings: two pairs, clear as a firefly's. UV runs along each one for art/wing.gdshader.
        w=Vector((.24*sg,.98,-.23)); m.pivot('wing_'+n[-1],'head',w); V,T,U=[],[],[]
        for k,(rows,dip) in enumerate((([(0,0,0,.016),(.17,.13,-.05,.075),(.36,.29,-.09,.128),(.55,.42,-.13,.135),(.70,.475,-.16,.085),(.765,.485,-.17,.004)],.05),([(0,-.03,.01,.014),(.15,-.03,-.03,.060),(.31,-.055,-.06,.098),(.45,-.095,-.08,.092),(.55,-.135,-.10,.050),(.59,-.155,-.105,.003)],.05))):
            nn,mm=25,9; C=q.curve(rows,nn); pos=C[:,:3]; t=np.gradient(pos,axis=0); t/=np.linalg.norm(t,axis=1)[:,None]; f=np.array([.10,.05,-1.0]); N=f-t*(t@f)[:,None]; N/=np.linalg.norm(N,axis=1)[:,None]; S=np.cross(t,N); b=len(V)
            for i in range(nn):
                for j in range(mm): u=j/(mm-1)*2-1; hw=max(.001,C[i,3]); g=pos[i]+S[i]*u*hw+N[i]*(dip*u*u*hw*4-dip*hw*2); V.append((w.x+g[0]*sg,w.y+g[1],w.z+g[2])); U.append((j/(mm-1),1-i/(nn-1),(k+.5)/4))
            for i in range(nn-1):
                for j in range(mm-1): a_=b+i*mm+j; T+=[(a_,a_+1,a_+mm+1),(a_,a_+mm+1,a_+mm)]
        o=q.solid('wing',np.array(V,'float32'),np.array(T)); me=o.data; me.transform(Matrix.Translation(-globals()['V'](w))); c=np.empty(len(me.loops),'int32'); me.loops.foreach_get('vertex_index',c); U=np.array(U,'float32')
        me.uv_layers.new(name='UVMap').data.foreach_set('uv',U[c,:2].ravel()); me.uv_layers.new(name='Which').data.foreach_set('uv',np.stack([U[c,2],0*U[c,2]],-1).ravel()); o.parent=m.pivots['wing_'+n[-1]][0]; m.parts.append(dict(o=o,w=w,paint='ffffff',glow=1,ao=0,shade=None,pivot='wing_'+n[-1],name=None))
    # What he burns: an inch of plaited cotton with an ember at the end.
    cl=lambda x:max(0,min(1,x)); m.pivot('tail','body',(0,.52,0)); w=Sketch(); path=lambda t:Vector((.075*sin(t*4.6),.53-.44*t,-.055*sin(t*3.0)))
    for k in range(3): w.tube([(*(path(t)+Vector((.0165*cos(t*24+k*tau/3),0,.0165*sin(t*24+k*tau/3)))),.0205*(1-.30*t)) for t in[i/38 for i in range(39)]],9)
    m.add('tail',w,lambda p,n:mix(mix('6a3a4a','f3dfc4',cl(.5+.5*n.y)),'2a1630',cl((.24-p.y)*7)),kind='cloth',ao=.4); e=path(1.0); m.add('tail',Sketch().ball(e,(.060,.078,.060),seg=16),lambda p,n:mix('ff5a2a','ffe08a',.5+.5*n.y),glow=1,ao=0)
    # A thimble, worn at an angle: rolled at the rim, dented by its maker, a band of gold.
    c=h+Vector((.135,.415,.075)); r=(.13,0,-.34); m.pivot('hat','head',c+Vector((0,-.10,0))); M=turn(r); n,k=108,54
    prof=q.curve([(.196,-.150),(.216,-.158),(.226,-.146),(.219,-.131),(.203,-.127),(.196,-.105),(.189,-.03),(.176,.06),(.160,.13),(.136,.180),(.098,.209),(.050,.219),(.0,.221)],600); far=np.r_[0,np.cumsum(np.linalg.norm(np.diff(prof,axis=0),axis=1))]; prof=np.stack([np.interp(np.linspace(0,far[-1],k),far,prof[:,i]) for i in (0,1)],1)
    rows=[]; dents=[(tau*(j+.5*(i%2))/12,-.066+.052*i) for i in range(4) for j in range(12)]
    for R,y in prof:
        row=[]
        for j in range(n):
            a=tau*j/n; d=0
            for b,yy in dents:
                if abs(y-yy)<.03: x=((a-b+pi)%tau-pi)*R; g=(x*x+(y-yy)**2)/.0235**2; d+=max(0,1-g)*.0125
            row.append(c+M@Vector(((R-d)*cos(a),y,(R-d)*sin(a))))
        rows.append(row+row[:1])
    s=Sketch(); s.sheet(rows); bmesh.ops.remove_doubles(s.bm,verts=s.bm.verts[:],dist=1e-5)
    m.add('hat',s,lambda p,n_:(lambda y:mix('b06a28','ffe08c',.5+.5*n_.y) if y<-.124 or .150<y<.166 else mix('3f58c0','a9c6ff',.5+.5*n_.y))((M.inverted()@(p-c)).y),kind='gloss',ao=.5)
    m.add('hat',Sketch().lathe([(.182,-.150),(.182,-.10),(.10,-.06),(.0,-.05)],c,r,seg=40),'3a2a52',ao=0)
    for sg,n in((-1,'l'),(1,'r')): m.pivot('eye_'+n,'head',h+Vector((.15*sg,-.03,.31))); m.pivot('brow_'+n,'head',h+Vector((.155*sg,.13,.30)))
    m.bake(reach=.3); m.join(); return m

def bombazine():
    """Bombazine. An explorer's greatcoat with everything on his back he has ever refused to leave behind."""
    m=base('bombazine',(0,1.95,.1)); h=Vector((0,1.95,.1)); cl=lambda x:max(0,min(1,x))
    coat=lambda p,n:mix(mix('1d4468','3f80ad',cl(p.y/1.9)),'66a8cc',max(0,n.y)*.35)
    leather=lambda p,n:mix('6a3820','b8743f',.5+.5*n.y)
    fur=lambda p,n:mix('80666f','b0949c',.5+.5*n.y)
    # Trousers and belly first; everything else is worn over them.
    egg=[((0,.95,0),(1.62,1.56,1.38)),((0,1.4,-.02),(1.34,.96,1.12)),((0,.55,0),(1.52,.92,1.32))]
    s=Clay(.10)
    for c_,z_ in egg: s.ball(c_,z_)
    m.add('body',s,lambda p,n:mix(mix('4a3a3a','8a6a55',.5+.5*n.y),'2b5273',cl((p.y-.60)*30)),step=.024,tris=5200)
    m.add('body',Clay(.10).ball((0,.88,.2),(1.22,1.38,1.24)).ball((0,1.35,.2),(.92,.72,1.0)),lambda p,n:mix('e5c48f','fff0cf',.5+.5*n.y),step=.020,tris=5000)
    def girth(y):
        a=b=.30
        for c_,z_ in egg:
            k=1-((y-c_[1])/(z_[1]/2))**2
            if k>0: a=max(a,z_[0]/2*k**.5); b=max(b,z_[2]/2*k**.5)
        return a,b
    # The coat: open in front, pleated behind, and flared at the hem.
    def cloth(u,v,off=0):
        y=lerp(1.74,.285,v); a,b=girth(max(y,.62)); gap=np.interp(v,[0,.25,.62,1],[.52,.62,.60,.80]); th=lerp(gap,tau-gap,u); low=cl((v-.58)/.42); back=cl(-cos(th))
        fl=.055+off+.105*low**1.5+(.030*sin(th*12)*low**1.3*(.35+.65*back)); y+=.035*sin(th*12)*low**3*.35
        return Vector(((a+fl)*sin(th),y,(b+fl)*cos(th)-.02))
    N,K=60,18
    for off,col,ao in((0,coat,.9),(-.040,lambda p,n:mix('b9702f','f0b464',.5+.5*n.z),.7)):
        m.add('body',Sketch().sheet([[cloth(i/N,j/K,off) for i in range(N+1)] for j in range(K+1)]),col,shade='cloth',ao=ao)
    trim=Sketch()
    for u in(0,1): trim.tube([(*(cloth(u,j/30,-.018)),.030) for j in range(31)],10)
    trim.tube([(*(cloth(i/96,1,-.018)),.026) for i in range(97)],8); m.add('body',trim,'6fb0d0',ao=.4)
    b=Sketch()
    for j in range(4): b.ball(cloth(.020,.20+.105*j,.030),(.10,.10,.075),(0,.6,0),16)
    m.add('body',b,gilt())
    # Shoulder cape, scalloped, with its own piping.
    def mantle(u,v,off=0):
        th=lerp(.62,tau-.62,u); y=lerp(1.80,1.485,v)-.028*abs(sin(th*7))*v**3; rx=lerp(.50,.885,v**.72)+off; rz=lerp(.46,.735,v**.72)+off; return Vector((rx*sin(th),y,rz*cos(th)-.02))
    for off,col in((0,lambda p,n:mix('2a5a82','5b9cc6',.5+.5*n.y)),(-.030,'e0a058')): m.add('body',Sketch().sheet([[mantle(i/84,j/9,off) for i in range(85)] for j in range(10)]),col,shade='cloth',ao=.6)
    m.add('body',Sketch().tube([(*mantle(i/126,1,-.014),.020) for i in range(127)],8),'ffd27a',ao=.3)
    # Collar turned up against the weather, and lapels.
    m.add('body',Sketch().sheet([[Vector((r*sin(a),y,r*.93*cos(a)-.02)) for a in[lerp(.72,tau-.72,i/30) for i in range(31)]] for r,y in((.50,1.78),(.575,1.88),(.640,1.935),(.665,1.915),(.625,1.83),(.60,1.76))]),coat,shade='cloth',ao=.6)
    for sg in(-1,1): m.add('body',Sketch().plate([(0,.02),(.24*sg,.10),(.31*sg,-.12),(.20*sg,-.20),(.24*sg,-.28),(.06*sg,-.52)],.05,(.27*sg,1.66,.575),(-.30,.36*sg,0)),'4f8db0',bevel=.022)
    for sg in(-1,1):
        # Boots that have been resoled more often than most countries.
        m.add('body',Clay(.09).ball((.42*sg,.15,.24),(.58,.30,.80)).ball((.42*sg,.22,.02),(.50,.44,.50)),lambda p,n:mix('4a2a2a','8d5a48',max(0,n.y)),step=.016,tris=2600,kind='gloss')
        m.add('body',Sketch().ball((.42*sg,.045,.22),(.62,.10,.86)),'2c1a22',ao=.4); m.add('body',Sketch().torus((.42*sg,.36,.0),.225,.055,(.05,0,0),seg=30),leather)
        for k in range(3): m.add('body',Sketch().tube([(.42*sg-.10,.275-.045*k,.36+.085*k,.013),(.42*sg,.300-.045*k,.39+.085*k,.013),(.42*sg+.10,.275-.045*k,.36+.085*k,.013)],6),'ffe6b0',ao=0)
        # Pockets that bulge.
        q=cloth(.17 if sg>0 else .83,.60,.035); r=(-.02,(1.05)*sg,0)
        m.add('body',Clay(.03).ball(q,(.36,.30,.12),r).box(q+Vector((0,-.01,0)),(.30,.24,.08),r,.03),coat,step=.012,tris=1200); m.add('body',Sketch().box(q+turn(r)@Vector((0,.125,.030)),(.38,.10,.075),(r[0]-.20,r[1],0)),'6fb0d0',bevel=.028); m.add('body',Sketch().ball(q+turn(r)@Vector((0,.095,.085)),(.065,.065,.045),r,14),gilt())
        a=Vector((.76*sg,1.38,.05)); n='arm_l' if sg<0 else 'arm_r'; m.pivot(n,'body',a)
        m.add(n,Clay(.08).ball(a,(.44,.46,.46)).limb([(a.x,a.y,a.z,.21),(a.x+.15*sg,a.y-.30,a.z+.05,.195),(a.x+.20*sg,a.y-.55,a.z+.15,.180)]).op(lambda p,d,a=a,sg=sg:d+.010*np.maximum(0,np.sin((p[1]-a.y+.35*(p[0]*sg-a.x*sg))*34))**2*np.exp(-((p[1]-a.y+.30)/.13)**2)),coat,step=.0125,tris=4200,even=6)
        # Elbow patches, deep cuffs and a glint of button.
        m.add(n,Sketch().ball((a.x+.255*sg,a.y-.30,a.z-.045),(.20,.27,.22),(0,0,.25*sg)),leather,ao=.4)
        w=Vector((a.x+.205*sg,a.y-.60,a.z+.175)); r=(.30,0,.08*sg)
        m.add(n,Sketch().lathe([(.165,-.10),(.225,-.095),(.243,.085),(.225,.115),(.17,.10)],w,r,seg=40),lambda p,n_:mix('4f8db0','8cc6e0',.5+.5*n_.y)); m.add(n,Sketch().torus(w+turn(r)@Vector((0,-.085,0)),.226,.017,r,seg=40,sides=8),gilt())
        for k in(-1,1): m.add(n,Sketch().ball(w+Vector((.238*sg,.045*k,.03)),(.05,.055,.055),seg=12),gilt())
        m.add(n,fingers(Clay(.035),a.x+.215*sg,a.y-.765,a.z+.235,sg,1.80,.34,3,1.46,.80),fur,step=.0095,tris=3400,kind='skin',even=8)
    # Belt, buckle, waistcoat buttons.
    m.add('body',Sketch().torus((0,.80,.0),.845,.070,seg=72,squash=(1.035,.875)),leather); m.add('body',Sketch().torus((0,.80,-.0),.862,.018,seg=72,sides=8,squash=(1.035,.875)),'e6b06a',ao=0)
    m.add('body',Sketch().torus((0,.80,.80),.135,.036,(pi/2,0,0),squash=(1.15,.95)),gilt()); m.add('body',Sketch().box((.02,.80,.81),(.17,.035,.035)),gilt(),bevel=.01)
    b=Sketch()
    for i in range(3): b.ball((0,1.01+.215*i,.84-.052*i),(.125,.125,.08))
    m.add('body',b,gilt())
    # On his back: a pack, a bedroll, a rolled map, a kettle, and a lantern for places the kettle won't go.
    P=Vector((0,1.10,-.93)); lean=(.10,0,0)
    m.add('body',Clay(.06).box(P,(.86,.74,.34),lean,.09).ball(P+Vector((0,-.10,-.10)),(.80,.62,.40)),leather,step=.017,tris=3600,kind='skin'); m.add('body',Sketch().box(P+Vector((0,.24,-.185)),(.80,.30,.10),(.24,0,0)),lambda p,n:mix('8a4c28','d08d50',.5+.5*n.y),bevel=.045,sub=1,kind='skin')
    for sg in(-1,1):
        m.add('body',Sketch().box(P+Vector((.24*sg,.02,-.265)),(.075,.62,.03),(.10,0,0)),'5a2f1c',bevel=.010); m.add('body',Sketch().torus(P+Vector((.24*sg,.03,-.287)),.050,.013,(pi/2+.1,0,0),seg=20,sides=7),gilt())
        m.add('body',Sketch().ball(P+Vector((.47*sg,-.14,-.02)),(.24,.36,.28)),leather,kind='skin')
        # Straps over the shoulders.
        m.add('body',Sketch().tube([(.33*sg,1.52,-.84,.045),(.40*sg,1.70,-.62,.045),(.47*sg,1.79,-.25,.045),(.49*sg,1.765,.10,.045),(.50*sg,1.60,.44,.045),(.56*sg,1.36,.66,.042)],8),'5a2f1c',ao=.4)
    roll=P+Vector((0,.52,.02))
    m.add('body',Sketch().tube([(-.56,roll.y,roll.z,.165),(-.53,roll.y,roll.z,.180),(.53,roll.y,roll.z,.180),(.56,roll.y,roll.z,.165)],26),lambda p,n:mix(mix('b03a48','e8685a',.5+.5*n.y),'ffe2b0',.75 if abs((p.x*5.2)%1-.5)<.10 else 0))
    for sg in(-1,1):
        m.add('body',Sketch().torus((.30*sg,roll.y,roll.z),.184,.022,(0,0,pi/2),seg=30,sides=8),'5a2f1c'); sp=[(.568*sg,roll.y+.020*k**1.0*sin(k*1.15),roll.z+.020*k*cos(k*1.15),.011) for k in[q/3 for q in range(23)]]; m.add('body',Sketch().tube(sp,6),'7d2436',ao=0)
    mp=[Vector((-.52,.74,-1.00)),Vector((-.70,1.92,-.86))]; m.add('body',Sketch().tube([(*mp[0],.075),(*mp[1],.075)],18),'fff0cc',kind='paper'); m.add('body',Sketch().tube([(*(mp[1]+Vector((-.001,.006,0))),.050),(*(mp[1]+Vector((-.002,.012,0))),.050)],16),'b89a70',ao=0)
    for t in(.30,.78): m.add('body',Sketch().torus(mp[0].lerp(mp[1],t),.079,.012,(-.12,0,.15),seg=20,sides=7),'c9434f')
    k_=P+Vector((.52,-.42,-.10)); m.add('body',Clay(.05).ball(k_,(.27,.24,.27)).ball(k_+Vector((0,-.08,0)),(.29,.12,.29)),lambda p,n:mix('6a7690','c4d0e4',.5+.5*n.y),step=.010,tris=1400,kind='metal'); m.add('body',Sketch().tube([(k_.x+.11,k_.y,k_.z,.030),(k_.x+.19,k_.y+.05,k_.z,.022),(k_.x+.215,k_.y+.12,k_.z,.016)],10),'8f9cb6',kind='metal')
    m.add('body',Sketch().torus(k_+Vector((0,.13,0)),.095,.012,(pi/2,0,0),seg=22,sides=7),gilt()); m.add('body',Sketch().ball(k_+Vector((0,.125,0)),.05,seg=12),gilt())
    q=P+Vector((-.44,-.52,-.14)); m.add('body',Sketch().lathe([(0,-.12),(.085,-.12),(.10,-.09),(.10,.06),(.07,.10),(0,.10)],q,seg=22),'ffd98a',glow=.9,ao=0); m.add('body',Sketch().lathe([(.05,.09),(.115,.09),(.07,.16),(.02,.19),(0,.19)],q,seg=22).torus(q+Vector((0,-.115,0)),.098,.018,seg=22,sides=8),gilt())
    for k in range(4): m.add('body',Sketch().tube([(q.x+.102*cos(k*pi/2+.4),q.y-.11,q.z+.102*sin(k*pi/2+.4),.009),(q.x+.102*cos(k*pi/2+.4),q.y+.09,q.z+.102*sin(k*pi/2+.4),.009)],6),'8a5a2a',ao=0)
    # The satchel he would rather not discuss, with a letter peeking out.
    m.add('body',Sketch().box((-.99,.66,-.12),(.22,.46,.60),(0,.12,.06)),leather,bevel=.07,sub=1,kind='skin'); m.add('body',Sketch().box((-1.085,.77,-.12),(.075,.30,.64),(0,.12,.05)),lambda p,n:mix('8a4c28','d08d50',.5+.5*n.y),bevel=.035,kind='skin')
    m.add('body',Sketch().ball((-1.135,.66,-.12),(.06,.10,.10)),gilt()); m.add('body',Sketch().box((-.97,.92,-.05),(.03,.20,.32),(.18,.12,.10)),'fff4dc',bevel=.006,kind='paper')
    # Head.
    skin=lambda p,n: mix(mix('8a6876','b8949e',max(0,min(1,(p.y-1.5)/.9))),'dcbcc2',max(0,n.y)*.3)
    import sculpt as q
    def head(p):
        x,y,z=(p[i]-h[i] for i in range(3)); o=(np.abs(x),y,z); u=(x,y,z)
        d=q.smin(q.egg(u,(0,0,0),(.62,.50,.54)),q.egg(u,(0,-.22,.04),(.57,.37,.51)),.16); d=q.smin(d,q.egg(o,(.40,-.13,.30),(.19,.18,.19)),.12)
        d=q.smin(d,q.egg(o,(.185,-.155,.50),(.215,.180,.205)),.06); d=q.smin(d,q.egg(o,(.25,.150,.435),(.150,.160,.110)),.07)
        d=q.smin(d,q.egg(o,(.605,.06,-.06),(.062,.135,.125)),.045); return q.smax(d,-q.egg(o,(.665,.055,-.02),(.035,.075,.070)),.03)
    pad=lambda p:max(0,1-((abs(p.x)-.19)**2/.055+(p.y-h.y+.165)**2/.042))
    m.form('head',head,((-.75,1.28,-.52),(.75,2.52,.95)),.0145,9500,lambda p,n:mix(mix(skin(p,n),'e9cfd0',cl(pad(p)*1.6)*cl((p.z-.42)*6)),'e79a9c',cl(1-((p.y-h.y-.055)**2+(p.z-.085)**2)/.0075)*cl((abs(p.x)-.60)*40)*.7),kind='skin',ao=.6,drawn=True); faced(m,(.25,.150,.45))
    m.add('head',Sketch().ball(h+Vector((0,.035,.685)),(.285,.200,.21),seg=44),lambda p,n:mix('3f2734','7d5563',max(0,n.y)),kind='gloss')
    for sg in(-1,1):
        m.add('head',Sketch().tube([(.2*sg,1.68,.62,.078),(.215*sg,1.58,.66,.074),(.23*sg,1.47,.685,.065),(.24*sg,1.34,.70,.050),(.24*sg,1.24,.70,.030),(.237*sg,1.19,.69,.010)],18),lambda p,n:mix('fff4d6','e6cf9c',max(0,(1.7-p.y))),kind='gloss')
        # A moustache with ambitions.
        mo=Clay(.030)
        for k,(l,dy,r) in enumerate([(.74,.17,.104),(.58,.02,.088),(.42,-.10,.070)]):
            x0=.040*sg; y0=h.y-.110-.052*k; mo.tube([(x0+sg*l*t,y0+dy*t*t+.05*t**5-.09*sin(pi*t),h.z+.705-.36*t*t,r*(1-t)**.55*(1 if t>.02 else .85)+.010) for t in[i/12 for i in range(13)]])
        mo.op(lambda p,d:d+.0065*q.crease((p[1]-h.y+.30*np.abs(p[0]))*62,2)*q.ramp(.06,.16,np.abs(p[0])))
        m.add('head',mo,lambda p,n:mix('dccbb2','fffaf0',.5+.5*n.y),step=.0088,tris=5200,ao=.5,even=3,kind='matte')
    # Pith helmet with band, badge and goggles nobody asked about.
    hat=lambda p,n:mix('b98a4b','f0cd8a',.5+.5*n.y); r=(-.1,0,0); T=turn(r); H=h+Vector((0,.47,-.05))
    m.add('head',Sketch().lathe([(.58,-.08),(.575,.06),(.52,.25),(.38,.41),(.18,.49),(0,.5)],H,r,seg=96),hat)
    m.add('head',Sketch().lathe([(.52,.0),(.80,-.085),(.845,-.095),(.835,-.050),(.55,.05)],h+Vector((0,.44,-.03)),r,seg=96,wave=lambda a,y:1+(.05*max(0,-sin(a)) if y<-.04 else 0)),hat)
    for k in range(6): a=tau*k/6+.52; m.add('head',Sketch().tube([(*(H+T@Vector((R_*cos(a)*1.012,y_+.006,R_*sin(a)*1.012))),.0085) for R_,y_ in((.575,.06),(.555,.15),(.52,.25),(.455,.335),(.38,.41),(.18,.49))],6),'a87a3c',ao=0)
    m.add('head',Sketch().lathe([(.582,-.015),(.602,.0),(.592,.110),(.570,.120)],H,r,seg=56),'7a4030'); m.add('head',Sketch().ball(H+T@Vector((0,.51,0)),(.13,.09,.13)),gilt())
    m.add('head',Sketch().tube([(.50,h.y+.60,-.22,.012),(.66,h.y+.78,-.32,.030),(.74,h.y+.96,-.40,.034),(.74,h.y+1.10,-.46,.004)],10),lambda p,n:mix('e8505b','ffb35a',cl((p.y-h.y-.62)*2.2)),ao=.2)
    for sg in(-1,1):
        m.add('head',Sketch().torus(h+Vector((.17*sg,.62,.54)),.13,.035,(pi/2-.3,0,0)),gilt())
        m.add('head',Sketch().ball(h+Vector((.17*sg,.62,.53)),(.24,.24,.09),(-.3,0,0)),'8fe3f2',glow=.35,ao=0,kind='gloss')
    m.pivot('monocle','head',h+Vector((.25,.15,.57)))
    m.add('monocle',Sketch().torus(h+Vector((.25,.15,.57)),.165,.022,(pi/2,0,0)),gilt(),ao=0)
    m.add('monocle',Sketch().tube([(.41,2.0,.64,.01),(.52,1.8,.6,.01),(.5,1.6,.62,.01)],6),'ffc85e',ao=0)
    for sg,n in((-1,'brow_l'),(1,'brow_r')):
        o=h+Vector((.265*sg,.325,.520)); b=Clay(.026)
        for lift,far,fat in((0,.17,.050),(.034,.225,.042),(.060,.150,.036)): b.tube([(o.x+sg*lerp(-.155,far,t),o.y+lift*t+.055*sin(pi*t*.95),o.z+.02-.17*t*t,fat*(.60+.6*sin(pi*min(1,t*1.10)))*(1-.72*t**3)) for t in[k/8 for k in range(9)]])
        m.pivots[n][0].location=V(o-h); m.pivots[n]=(m.pivots[n][0],o); m.add(n,b,lambda p,n_:mix('e2cfae','fffaf0',.5+.5*n_.y),tris=1800,step=.0068,ao=.15,kind='matte',even=6)
    m.bake(reach=.55); m.join(); return m

def dome(R,H,y=0,n=9,lip=0):
    # The profile of a hat, a pauldron or a shell: a quarter of a round.
    return ([(R-lip,y)] if lip else [])+[(R*cos(pi/2*i/n),y+H*sin(pi/2*i/n)) for i in range(n)]+[(0,y+H)]

def faced(m,at):
    # Empty joints where art/face.gdshaderinc draws the eyes and the brows.
    h=m.pivots['head'][1]
    for sg,n in((-1,'l'),(1,'r')): m.pivot('eye_'+n,'head',h+Vector((at[0]*sg,at[1],at[2]))); m.pivot('brow_'+n,'head',h+Vector((at[0]*sg,at[1]+.12,at[2])))

def nettle():
    """Dame Nettle. Forty summers of noon: a champion's head, a shell with a story in every plate."""
    import sculpt as q
    m=base('nettle',(0,1.44,.22)); h=Vector((0,1.44,.22)); cl=lambda x:max(0,min(1,x))
    skin=lambda p,n:mix(mix('6f9e3e','b2d86c',cl(p.y/1.6)),'d9f0a2',max(0,n.y)*.35)
    ax=lambda p:(np.abs(p[0]),p[1],p[2])
    # Shell: one dome whose plates are pressed into it, and a gilt rim.
    c=Vector((0,.84,-.2)); tip=(-1.15,0,0); R=np.array(turn(tip).to_3x3()); wide=1.18
    seeds=np.array([(0,0)]+[(.275*cos(tau*k/6),.275*sin(tau*k/6)) for k in range(6)]+[(.545*cos(tau*(k+.5)/12),.545*sin(tau*(k+.5)/12)) for k in range(12)])
    inner=lambda p:tuple(sum(R[i,j]*(p[i]-c[i]) for i in range(3)) for j in range(3))
    def plates(u,w): d=np.sqrt((u[...,None]-seeds[:,0])**2+(w[...,None]-seeds[:,1])**2); o=np.sort(d,-1); return (o[...,1]-o[...,0])*.5,d.argmin(-1)
    def shell(p):
        x,y,z=inner(p); e,_=plates(x,z/wide); d=q.egg((x,y,z),(0,-.05,0),(.585,.50,.585*wide)); return q.smax(d-.030*q.ramp(.0,.040,e)-.014*q.ramp(.055,.085,e)+.010*q.ramp(.10,.15,e),-.04-y,.03)
    def scutes(p,n):
        x,y,z=inner(p); e,k=plates(np.array([x]),np.array([z/wide])); e=float(e[0]); t=((int(k[0])*5)%7)/6
        return mix('213d22',mix(mix(mix('4c8040','74a848',t),'a8cf62',cl((e-.05)/.05)),'d8e88c',.35*max(0,n.y)),cl((e-.004)/.022))
    m.form('body',shell,((-.75,.02,-1.0),(.75,1.75,.35)),.0125,9000,scutes,kind='gloss',ao=.7,even=3)
    m.add('body',Sketch().torus(c+Vector(R@np.array((0,-.03,0))),.585,.060,tip,seg=72,sides=12,squash=(1,wide)),gilt())
    trunk=lambda p:q.smin(q.egg(p,(0,.74,.11),(.420,.52,.350)),q.egg(p,(0,.50,.10),(.445,.33,.375)),.10)
    m.form('body',lambda p:trunk(p)+.0075*q.crease((p[1]-.02)*pi/.165,5)*(p[2]>.1),((-.56,.1,-.36),(.56,1.36,.60)),.0105,5200,lambda p,n:mix(mix('dcb86c','fff2c4',.5+.5*n.y),'c79a55',.30*max(0,-sin((p.y-.02)*tau/.165+1.2))**5),kind='skin',ao=.6)
    # Her colours, wrapped from the shoulder to the hip and following her all the way round.
    way=(.74,.67); band=lambda p,w=0:q.smax(q.smax(np.abs(trunk(p)-.013)-.0125,np.abs((p[0])*way[0]+(p[1]-.825)*way[1])-.058-w,.008),q.smax(p[1]-1.16,.665-p[1],.01),.004)
    m.form('body',band,((-.62,.42,-.42),(.62,1.28,.66)),.0085,4200,lambda p,n:mix('b32940','ff6a68',.5+.5*n.y),kind='cloth',ao=.5,even=4)
    pleat=lambda a,y:1+.045*cos(a*14)*cl((.47-y)*3.2)
    rows=[(.425,.59),(.445,.52),(.465,.42),(.490,.31),(.518,.20),(.532,.135),(.515,.130),(.470,.31),(.41,.52)]
    m.add('body',Sketch().lathe(rows,(0,.08,.06),wave=pleat,seg=168,squash=.92),lambda p,n:mix('7a1f38','d9485a',cl((p.y-.18)*2.4)),kind='cloth')
    m.add('body',Sketch().tube([(.531*pleat(tau*i/168,.135)*cos(tau*i/168),.212,.06+.531*.92*pleat(tau*i/168,.135)*sin(tau*i/168),.0145) for i in range(169)],8,False),gilt(),ao=.3)
    m.add('body',Sketch().torus((0,.655,.075),.445,.043,seg=72,sides=12,squash=(1,.90)),gilt())
    m.add('body',Sketch().ball((0,.655,.478),(.215,.185,.080),seg=36),gilt()); m.add('body',Sketch().ball((0,.655,.516),(.105,.090,.052),seg=26),'ff5964',kind='gloss')
    for x in(-.155,.0,.150):
        o=Vector([float(v) for v in q.settle(lambda p:trunk(p)-.030,np.array([[x,.825-x*way[0]/way[1],.47]],'float32'),24)[0]]); m.add('body',Sketch().torus(o,.047,.0135,(pi/2-.12,x*1.4,0),seg=30,sides=9),gilt()); m.add('body',Sketch().ball(o,(.088,.088,.045),(0,x*1.4,0),seg=22),'ffe27a',kind='metal')
    for sg in(-1,1):
        m.add('body',Clay(.07).ball((.255*sg,.115,.17),(.37,.25,.50)).limb([(.24*sg,.38,.05,.155),(.255*sg,.15,.08,.165)]).op(lambda p,d:q.smax(d,.004-p[1],.02)),skin,tris=2600,kind='skin')
        for k in(-1,0,1): m.add('body',Sketch().ball((.255*sg+.098*k,.072,.392-.022*abs(k)),(.082,.080,.085),(-.25,.35*k,0),seg=20),lambda p,n:mix('d9c08a','fff8dc',.5+.5*n.y),kind='gloss')
        a=Vector((.45*sg,1.02,.1)); n='arm_l' if sg<0 else 'arm_r'; m.pivot(n,'body',a)
        m.add(n,Clay(.05).limb([(a.x,a.y,a.z,.135),(a.x+.1*sg,a.y-.24,a.z+.06,.112),(a.x+.09*sg,a.y-.42,a.z+.2,.100)]),skin,tris=2000,kind='skin')
        if sg<0: m.add(n,fingers(Clay(.022),a.x+.09*sg,a.y-.475,a.z+.235,sg,1.26,.34,3,1.56,.84),skin,tris=3000,step=.0065,kind='skin',even=8)
        # Two plates to a shoulder, the lower one lined with her colours.
        for k,(rad,hi,dy,tilt) in enumerate(((.225,.15,-.120,-.62),(.258,.245,-.075,-.30))):
            at=(a.x+.035*sg,a.y+.04+dy,a.z); m.add(n,Sketch().lathe(dome(rad,hi,0,16,.03),at,(0,0,tilt*sg),seg=60),gilt('b06a24','ffe795') if k else gilt('96501f','f2bd58'))
            m.add(n,Sketch().torus(at,rad,.021,(0,0,tilt*sg),seg=60,sides=10),'e0505e' if k else '9c3348')
        m.add(n,Sketch().ball((a.x+.035*sg+.078*sg,a.y+.205,a.z),.062,seg=22),'ffe27a',kind='metal')
        m.add(n,Sketch().lathe([(.108,-.075),(.130,-.055),(.136,.0),(.148,.055),(.132,.072),(.1,.055)],(a.x+.095*sg,a.y-.35,a.z+.16),(.75,0,.05*sg),seg=44),gilt())
    # Her rapier: slim, bright, basket hilt. It turns in the fist, so that she can lower it.
    a=m.pivots['arm_r'][1]; g=a+Vector((.09,-.46,.32)); d=Vector((.46,.62,.60)).normalized(); m.pivot('rapier','arm_r',g)
    pt=lambda t,r:(*(g+d*t),r)
    m.add('rapier',Sketch().tube([pt(.1,.030),pt(.6,.024),pt(1.1,.016),pt(1.32,.003)],14),'fff6da',glow=.2,ao=0,kind='metal')
    m.add('arm_r',fist(Clay(.022).limb([(a.x+.09,a.y-.40,a.z+.19,.098),(*(g+Vector((.055,.0,-.045))),.084)]),g-d*.055,d,(.8,.35,-.45),1.20,3,1.48),skin,tris=3200,step=.0065,kind='skin',even=8)
    m.add('rapier',Sketch().tube([pt(-.16,.035),pt(.08,.035)],14).ball(g-d*.18,.09,seg=22),'7a2f3c')
    e=Vector((0,1,0)).rotation_difference(d).to_euler('YXZ')
    m.add('rapier',Sketch().lathe([(.0,.02),(.07,.03),(.14,.0),(.165,-.03),(.17,-.06),(.155,-.06),(.12,-.01),(0,.0)],g+d*.1,(e.x,e.y,e.z),seg=48),gilt())
    # Head and neck are one skin, with a blunt beak and two brows' worth of eye.
    def head(p):
        x,y,z=p; o=ax(p); d=q.smin(q.egg(p,(0,1.485,.165),(.380,.340,.355)),q.egg(p,(0,1.345,.350),(.285,.185,.285)),.15); d=q.smin(d,q.egg(o,(.185,1.355,.265),(.175,.165,.200)),.11)
        d=q.smin(d,q.egg(o,(.172,1.515,.405),(.118,.118,.100)),.055); d=q.smin(d,q.chain(p,[(0,.98,.03,.185),(0,1.18,.10,.165),(0,1.34,.16,.17)],.05),.09)
        # The upper beak rests on the lower one.
        return d-.011*np.exp(-((y-1.352)/.030)**2)*q.ramp(.30,.46,z)+.006*q.crease((y-1.05)*26,3)*q.ramp(1.24,1.16,y)
    m.form('head',head,((-.50,.80,-.26),(.50,1.90,.72)),.0095,9500,lambda p,n:mix(skin(p,n),'eaf5b8',.80*cl((1.40-p.y)*5)*cl((p.z-.05)*4)),kind='skin',ao=.45,even=14,drawn=True); faced(m,(.172,.072,.31))
    # Laurelled helm, pushed back so that her forehead shows, with a plume.
    lean=(-.36,0,0); H=h+Vector((0,.150,-.085)); T=turn(lean); M=np.array(T.to_3x3())
    m.add('head',Sketch().lathe(dome(.402,.335,0,22,.04),H,lean,seg=80),gilt('b8741f','ffeaa0'))
    m.add('head',Sketch().torus(H,.404,.036,lean,seg=80,sides=12),'d8475a',kind='cloth')
    m.add('head',Sketch().tube([(*(H+T@Vector((0,.02+.32*sin(t)+.022,.402*cos(t)))),.030) for t in[pi*k/36+.01 for k in range(36)]],14),gilt('a5641c','ffd76a'))
    def plume(p):
        x,y,z=(sum(M[i,j]*(p[i]-H[i]) for i in range(3)) for j in range(3)); y=y-.03; a_=np.arctan2(y,z); r=np.hypot(y,z); t=q.sat((a_-.50)/2.45); up=np.maximum(0,np.sin(pi*t))
        f=np.abs(np.cos((a_-.50)*pi/2.45*9.5)); out_=.395+.265*up**.75+.022*f**.7+.05*t; d=q.smax(np.abs(x)-(.030+.052*up**.6)*(1-.35*q.ramp(.42,.66,r))+.012*(1-f)**1.5,q.smax(r-out_,.33-r,.02),.045)
        return q.smax(d,q.smax(.50-a_,a_-2.98,.05)*r,.03)
    lo,hi=np.array(H)-(.16,.12,.80),np.array(H)+(.16,.82,.62)
    m.form('head',plume,(lo,hi),.0095,5200,lambda p,n:mix(mix('a81e3c','ff5a55',cl((p.y-H.y-.22)*2.2)),'ffa07c',.40*max(0,n.y)),kind='cloth',ao=.55,even=4)
    for sg in(-1,1):
        for k in range(5):
            # Each leaf lies back along the helm and lifts a little at the tip.
            b=lerp(.62,2.0,k/4); out=Vector((sin(b)*sg,.24,cos(b))).normalized(); back=Vector((cos(b)*sg,.42,-sin(b))).normalized(); side=out.cross(back)
            root=H+T@(Vector((sin(b)*sg*.388,.090,cos(b)*.388))); lf=Sketch()
            for face_ in(1,-1):
                rows=[]
                for u in range(13):
                    t=u/12; w=.052*sin(pi*min(1,t*.95+.05))**.8; mid=root+T@(back*(.235*t-.03)+out*(.012+.040*t*t))
                    rows.append([mid+T@(side*w*v+out*(.017*face_*(1-v*v)**.5)) for v in(-1,-.8,-.45,0,.45,.8,1)])
                lf.sheet(rows)
            bmesh.ops.remove_doubles(lf.bm,verts=lf.bm.verts,dist=.0004)
            m.add('head',lf,'fff0b0' if k%2 else 'ffe08a',ao=.35,kind='metal')
    # Eyebrows that arrive in a room before she does.
    for sg,n in((-1,'brow_l'),(1,'brow_r')):
        o=h+Vector((.19*sg,.200,.292)); b=Clay(.018)
        for lift,far,fat in((0,.185,.043),(.030,.262,.037),(.066,.225,.028)):
            b.tube([(o.x+sg*lerp(-.118,far,t),o.y+lift*t+.050*sin(pi*t*.9)+.05*t*t,o.z+.045-.22*t*t-.02*t,fat*(.62+.6*sin(pi*min(1,t*1.15)))*(1-.80*t*t)) for t in[k/8 for k in range(9)]])
        m.pivots[n][0].location=V(o-h); m.pivots[n]=(m.pivots[n][0],o)
        m.add(n,b,lambda p,n_:mix('d5d8ec','ffffff',.5+.5*n_.y),tris=2000,step=.0055,ao=.15,kind='matte',even=6)
    m.bake(reach=.4); m.join(); return m

def tock():
    m=base('tock',(0,1.46,.04)); h=Vector((0,1.46,.04))
    wood=lambda p,n:mix(mix('8c4a2c','c9804a',.5+.5*sin(p.y*17+2.2*sin(p.x*5+p.z*3))*.35+.2),'eeb074',max(0,n.y)*.4)
    import sculpt as q
    m.add('body',Sketch().lathe([(max(0,float(a_)),float(b_)) for a_,b_ in q.curve([(0,.14),(.24,.16),(.44,.32),(.52,.58),(.5,.84),(.38,1.08),(.22,1.2),(0,1.24)],44)],squash=.92,seg=80),wood)
    m.add('body',Sketch().torus((0,.3,0),.45,.035,squash=(1,.92)).torus((0,1.06,0),.4,.035,squash=(1,.92)),'ffc85e')
    m.add('body',Sketch().lathe([(0,0),(.34,0),(.34,.05),(0,.06)],(0,.7,.44),(pi/2,0,0),seg=48),'fff6df',ao=.4)
    m.add('body',Sketch().torus((0,.7,.462),.35,.045,(pi/2,0,0),seg=48),gilt())
    t=Sketch()
    for j in range(12):
        a=tau*j/12; t.box((.27*sin(a),.7+.27*cos(a),.503),(.022,.065 if j%3 else .1,.02),(0,0,-a))
    m.add('body',t,'5b3045',ao=0)
    for n,l,w in(('hand_h',.17,.05),('hand_m',.25,.034)):
        m.pivot(n,'body',(0,.7,.516)); m.add(n,Sketch().plate([(-w,0),(0,-.04),(w,0),(w*.5,l*.6),(0,l),(-w*.5,l*.6)],.02,(0,.7,.516)),'3b2348',ao=0)
    m.add('body',Sketch().ball((0,.7,.53),.06,seg=14),'e8505b',ao=0)
    m.pivot('key','body',(0,.8,-.5))
    k=Sketch().tube([(0,.8,-.42,.06),(0,.8,-.72,.055)],10)
    for sg in(-1,1): k.torus((.17*sg,.8,-.76),.14,.045,(pi/2,0,0))
    m.add('key',k,gilt())
    for sg in(-1,1):
        f=Clay(.035).limb([(.2*sg,.24,.05,.045),(.21*sg,.06,.07,.04)])
        for d in(-1,0,1): f.limb([(.21*sg,.05,.08,.04),(.21*sg+.11*d,.035,.27-.03*abs(d),.028)],10)
        m.add('body',f,lambda p,n:mix('e88a24','ffc85a',.5+.5*n.y),step=.009,tris=1500,even=6)
        a=Vector((.47*sg,1.0,.0)); n='arm_l' if sg<0 else 'arm_r'; m.pivot(n,'body',a)
        def feather(base,ang,ln,wd,lift,col,tip,k=0):
            # A vane with a quill down the middle, bowed round the barrel.
            d=Vector((sg*.10,-cos(ang),sin(ang))).normalized(); u=Vector((0,sin(ang),cos(ang))); o=Vector((sg,0,0)); rows=[]; qu=[]
            for q in range(13):
                t=q/12; hw=wd*(.42+.58*sin(pi*min(1,t*1.12)*.5)) if t<.80 else wd*max(.02,1-((t-.80)/.20)**2.2)**.5; c=base+d*ln*t+o*(lift+.055*sin(pi*t)); rows.append([c+u*hw*e+o*(.030*(1-e*e)) for e in(-1,-.6,-.2,.2,.6,1)]); qu.append((*(c+o*.031),.009*(1-t)+.002))
            shade=lambda p,n_:mix(col,tip,max(0,min(1,(((p-base).length/ln)-.35)*1.5)))
            m.add(n,Sketch().sheet(rows),shade,shade='cloth',ao=.55,kind='cloth'); m.add(n,Sketch().sheet([[p-o*.022 for p in r_] for r_ in rows]),mix(col,'2a1430',.45),shade='cloth',ao=.3,kind='cloth'); m.add(n,Sketch().tube(qu,5),mix(col,tip,.80),ao=0)
        b_=a+Vector((.050*sg,-.05,0))
        for j in range(6): t=j/5; feather(b_+Vector((.004*sg*j,-.10,-.13+.045*j)),lerp(-.30,.42,t),lerp(.60,.40,t**1.4),.094,.004+.009*j,mix('4a2038','7a2f48',t),mix('b34a58','ff9a5c',t))
        for j in range(5): t=j/4; feather(b_+Vector((.02*sg,-.02,-.12+.055*j)),lerp(-.22,.34,t),lerp(.34,.26,t),.084,.032+.007*j,'7a2f48',mix('d8645c','ffb066',t))
        feather(b_+Vector((.03*sg,-.06,.12)),.95,.26,.050,.050,'8f3a4c','ffc878')
        m.add(n,Clay(.06).ball(a+Vector((.030*sg,-.03,0)),(.22,.28,.42)).ball(a+Vector((.045*sg,-.10,.02)),(.17,.22,.38)),lambda p,n_:mix('6a2a42','c25a58',.5+.5*n_.y),step=.010,tris=1800)
    def head(p):
        x,y,z=(p[i]-h[i] for i in range(3)); u=(x,y,z); o=(np.abs(x),y,z); d=q.smin(q.egg(u,(0,0,0),(.440,.390,.395)),q.egg(u,(0,-.18,0),(.365,.265,.345)),.14)
        # The two dished rounds an owl looks out of, and a ball of an eye in each.
        d=q.smin(d,q.egg(o,(.205,.020,.285),(.235,.235,.105)),.05); return q.smin(d,q.egg(o,(.210,.030,.330),(.165,.165,.098)),.025)
    dish=lambda p:min(1,max(0,1.25-((abs(p.x)-.205)**2+(p.y-h.y-.02)**2)**.5/.235)*5)
    m.form('head',head,((-.52,.96,-.44),(.52,1.92,.56)),.0115,8200,lambda p,n:mix(mix(mix('a5502f','d98a4e',max(0,min(1,(p.y-1.1)/.7))),'ffdca6',dish(p)*max(0,min(1,(p.z-.18)*6))*.85),'ffe9c4',max(0,n.y)*.15),kind='skin',ao=.55,drawn=True); faced(m,(.21,.030,.36))
    # The cuckoo-house roof he left home in, shingled.
    for sg in(-1,1):
        for r in range(4):
            for c_ in range(5):
                q=h+Vector((sg*(.09+.13*r),.545-.105*r,-.36+.18*c_+(.09 if r%2 else 0)-.045))
                m.add('head',Sketch().box(q,(.19,.06,.19),(0,0,-.69*sg)),mix('7d2f4c','c4566a',(r*3+c_*5)%4/3),bevel=.018,ao=.7)
    m.add('head',Sketch().tube([(0,h.y+.6,-.42,.045),(0,h.y+.6,.42,.045)],8).ball((0,h.y+.6,.44),.12,seg=16).ball((0,h.y+.6,-.44),.12,seg=16),'ffc85e')
    # A proper gable under it: planks, a trimmed edge and a small lit window.
    for k in range(7):
        x0,x1=-.46+k*.92/7+.004,-.46+(k+1)*.92/7-.004; top=lambda x:.53-abs(x)*.34/.46
        pts=[(x0,.17),(x1,.17),(x1,max(.18,top(x1)))]+([(0,.53)] if x0<0<x1 else [])+[(x0,max(.18,top(x0)))]
        m.add('head',Sketch().plate(pts,.64,h+Vector((0,0,.01))),mix('9a5429','c67f47',(k*3)%5/4),bevel=.007,kind='matte',ao=.6)
    for sg in(-1,1): m.add('head',Sketch().tube([(0,h.y+.565,.40,.034),(.27*sg,h.y+.345,.40,.034),(.55*sg,h.y+.118,.40,.032)],10),'f6c56b')
    m.add('head',Sketch().ball(h+Vector((0,.395,.335)),(.115,.115,.03),seg=20),'ffe9a0',glow=.75,ao=0); m.add('head',Sketch().torus(h+Vector((0,.395,.335)),.062,.016,(pi/2,0,0),seg=24,sides=8),gilt())
    m.add('head',Sketch().box(h+Vector((.27,.50,-.12)),(.14,.40,.14)),'9c5a48',bevel=.02); m.add('head',Sketch().box(h+Vector((.27,.71,-.12)),(.18,.05,.18)),'c4776a',bevel=.018)
    for sg in(-1,1):
        m.add('head',Sketch().torus(h+Vector((.21*sg,.03,.362)),.192,.034,(pi/2,.12*sg,0),seg=64,sides=14),gilt())
    m.add('head',Sketch().tube([(-.05,h.y+.07,.44,.022),(.05,h.y+.07,.44,.022)],8),'ffc85e')
    # Two tufts that rise and fall with every number he worries about.
    for sg,n in((-1,'brow_l'),(1,'brow_r')):
        o=h+Vector((.225*sg,.262,.420)); b=Clay(.018)
        for lift,far,fat in((-.050,.120,.034),(-.022,.160,.030),(.010,.125,.023)): b.tube([(o.x+sg*lerp(-.115,far,t),o.y+lift*t+.045*sin(pi*t*.9),o.z+.035-.12*t*t,fat*(.55+.65*sin(pi*min(1,t*1.12)))*(1-.80*t*t)) for t in[k/8 for k in range(9)]])
        m.pivots[n][0].location=V(o-h); m.pivots[n]=(m.pivots[n][0],o); m.add(n,b,lambda p,n_:mix('4c1f38','a34a5c',.5+.5*n_.y),tris=1500,step=.0055,ao=.15,kind='matte',even=6)
    bill=lambda y0,y1,z0,z1,r0,hook:[(0,lerp(y0,y1,t)+hook*sin(pi*t),lerp(z0,z1,t),r0*(1-t**2.1)**.75+.008) for t in[i/19 for i in range(20)]]
    m.add('head',Sketch().tube(bill(h.y-.085,h.y-.185,.33,.625,.108,.028),28),lambda p,n:mix('e8862c','ffcf63',.5+.5*n.y),kind='gloss')
    m.pivot('jaw','head',h+Vector((0,-.18,.36)))
    m.add('jaw',Sketch().tube(bill(h.y-.19,h.y-.225,.32,.535,.080,-.016),26),'d9742a',kind='gloss')
    m.bake(reach=.4); m.join(); return m

def person(name,tall=2.28):
    """The tall ones share a neck, a long face and hands."""
    return base(name,(0,tall,0)),Vector((0,tall,0))

def vesper():
    """The Evening. A long tired face, night at the shoulders and sunset at the hem."""
    m,h=person('vesper')
    dusk=lambda p,n:mix(mix('ff9a6b','8a4a94',max(0,min(1,p.y/.55))),mix('56359a','31246a',max(0,min(1,(p.y-.9)/.9))),max(0,min(1,(p.y-.2)/.75)))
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
    # A loosely tied cravat.
    m.add('body',Clay(.022).ball((0,1.835,.30),(.10,.085,.075)).ball((-.075,1.83,.285),(.15,.10,.06),(0,-.3,.25)).ball((.075,1.83,.285),(.15,.10,.06),(0,.3,-.25)).ball((-.03,1.74,.315),(.075,.17,.035),(0,0,-.12)).ball((.035,1.73,.31),(.075,.15,.035),(0,0,.16)),lambda p,n:mix('e8703f','ffc58a',.5+.5*n.y),step=.0058,tris=2200,even=5)
    for sg in(-1,1):
        m.add('body',Sketch().plate([(0,.12),(.2*sg,.17),(.27*sg,-.05),(.16*sg,-.12),(.2*sg,-.22),(.03*sg,-.62)],.045,(.09*sg,1.78,.27),(-.12,.3*sg,0)),'7346a8',bevel=.016)
        a=Vector((.33*sg,1.76,0)); n='arm_l' if sg<0 else 'arm_r'; m.pivot(n,'body',a)
        sleeve=lambda p,n_:mix('7346a8','3b2a72',max(0,min(1,(p.y-1.0)/.8)))
        m.add(n,Clay(.05).ball(a,(.28,.28,.29)).limb([(a.x,a.y,a.z,.135),(a.x+.13*sg,a.y-.4,a.z+.02,.112),(a.x+.12*sg,a.y-.70,a.z+.15,.118)]),sleeve,step=.0095,tris=2800)
        # Turned-back cuffs with the sunset inside.
        w=Vector((a.x+.12*sg,a.y-.735,a.z+.165))
        m.add(n,Sketch().lathe([(.10,-.075),(.150,-.070),(.158,.035),(.150,.055),(.128,.05),(.10,-.02)],w,(.35,0,.02*sg),seg=36),lambda p,n_:mix('ff9a6b','ffd09a',.5+.5*n_.y))
        m.add(n,Sketch().ball(w+Vector((.150*sg,.0,.0)),(.04,.05,.05)),'fff0b0',glow=.6,ao=0)
        m.add(n,fingers(Clay(.018),a.x+.12*sg,a.y-.87,a.z+.215,sg,1.14,.30,4,.98,1.06),lambda p,n_:mix('9c86c6','d6c6ee',.5+.5*n_.y),step=.0056,tris=3200,kind='skin',even=6)
        # Cape halves: night at the shoulders, embers at the hem, sunset within.
        c=Vector((.2*sg,1.84,-.2)); pn='cape_'+n[-1]; m.pivot(pn,'body',c)
        def cloth(u,v,z=0):
            w_=.12+.95*v
            return Vector((c.x-.2*sg-.05*sg+sg*(u*w_*1.0),c.y+.05-1.74*v-.10*abs(sin(u*pi*2.5))*v,c.z-.12-.34*v+.085*sin(u*9)*v+.16*u*u+z))
        night=lambda p,n_:mix(mix('ff9f72','8a4a9c',max(0,min(1,(p.y-.12)/.42))),mix('5a3ca4','2f2470',max(0,min(1,(p.y-.75)/.9))),max(0,min(1,(p.y-.3)/.6)))
        for z,col in((-.02,night),(.03,lambda p,n_:mix('ffc27c','ff7a5c',max(0,min(1,(p.y-.2)/1.6))))):
            sk=Sketch(); g=[[sk.bm.verts.new(V(cloth(i/14,j/14,z))) for j in range(15)] for i in range(15)]
            for i in range(14):
                for j in range(14): sk.bm.faces.new((g[i][j],g[i+1][j],g[i+1][j+1],g[i][j+1]))
            m.add(pn,sk,col,ao=.45,shade='cloth',glow=(lambda p,n_:max(0,.35-p.y*.8)))
        # A constellation nobody has named, stitched across the back.
        chart=[(.12,.30),(.34,.24),(.52,.36),(.40,.52),(.66,.60),(.22,.66)]; lines=[(0,1),(1,2),(2,3),(3,4),(3,5)] if sg>0 else [(0,1),(1,2),(2,3),(3,5),(5,4)]
        if sg<0: chart=[(.20,.26),(.44,.34),(.30,.48),(.58,.52),(.16,.70),(.50,.74)]
        th=Sketch(); sp=Sketch()
        for i,j in lines:
            th.tube([(*cloth(lerp(chart[i][0],chart[j][0],t/8),lerp(chart[i][1],chart[j][1],t/8),-.030),.0055) for t in range(9)],6)
        for u,v in chart: sp.ball(cloth(u,v,-.034),.052,seg=10)
        for i in range(20): sp.ball(cloth(random.random()*.95,.12+.8*random.random(),-.028),random.uniform(.012,.026),seg=6)
        m.add(pn,th,'cdb8ff',glow=.7,ao=0); m.add(pn,sp,'fff3c0',glow=1,ao=0)
    # The cape is pinned at either shoulder.
    for sg in(-1,1): m.add('body',Sketch().ball((.255*sg,1.84,.19),(.085,.085,.05),(0,.7*sg,0)),gilt())
    # A jar at the hip with the last of today in it.
    q=Vector((-.40,1.02,.22))
    m.add('body',Sketch().tube([(-.31,1.30,.16,.010),(-.36,1.22,.20,.010),(q.x,q.y+.15,q.z,.010)],6),'ffc85e',ao=0)
    m.add('body',Sketch().lathe([(0,-.10),(.075,-.10),(.092,-.07),(.092,.035),(.07,.075),(0,.08)],q,seg=28),lambda p,n:mix('ff7a4a','ffe39a',max(0,min(1,(p.y-q.y+.10)/.16))),glow=.85,ao=0,kind='gloss')
    m.add('body',Sketch().lathe([(0,.07),(.078,.07),(.082,.095),(.05,.125),(0,.13)],q,seg=24).torus(q+Vector((0,-.098,0)),.082,.014,seg=24,sides=8),gilt())
    # High collar, lined with the last light.
    for off,col in((0,('3b2a72','6a48b0')),(-.022,('ff9a6b','ffc58a'))):
        rows=[]
        for r,y in((.20,1.80),(.29,1.885),(.385,1.97),(.43,2.03)): rows.append([((r+off)*cos(a),y+.05*cos((i/20-.5)*pi*1.0),(r+off)*sin(a)) for i,a in enumerate([lerp(-2.2,2.2,q_/20)-pi/2 for q_ in range(21)])])
        m.add('body',Sketch().sheet(rows),lambda p,n_,col=col:mix(col[0],col[1],max(0,min(1,(p.y-1.85)*4))),shade='cloth')
    # The face: long, with a nose, and shadows it has earned.
    skin=lambda p,n:mix('8a76b8','c4b2e4',max(0,min(1,(p.y-1.84)/.5+.18*n.z)))
    s=visage(h,.57,.42,.17,.60,.035,.98); nose(s,h,-.080,.080,.066,.014,.262,1.0)
    for sg in(-1,1): s.ball(h+Vector((.130*sg,.006,.222)),(.170,.235,.105),k=.05)
    m.form('head',s,None,.0082,9000,skin,kind='skin',ao=.30,drawn=True); faced(m,(.130,.006,.224))
    hair=lambda p,n:mix(mix('2b1e60','6e50b8',max(0,min(1,.35+.65*n.y))),'a884e0',max(0,min(.7,(1.98-p.y)*1.3)))
    # Hair: parted under the hat, waved past the ears and long down the back.
    s=Clay(.026).ball(h+Vector((0,.11,-.075)),(.66,.58,.56)).ball(h+Vector((0,-.12,-.17)),(.58,.66,.36)).ball(h+Vector((0,-.40,-.215)),(.46,.50,.22))
    rows=[]
    for k in range(17):
        a=lerp(-1.95,1.95,k/16); row=[]; long_=.70-.16*abs(a)/1.95+.05*(k%3)
        for q_ in range(15):
            t=q_/14; R=.27+.09*sin(pi*min(.5,t*1.6))-.05*t*t; wv=.030*sin(t*7.5+k*.9)*t
            row.append((R*sin(a)*(1-.22*t)+wv,h.y+.26-(long_+.12)*t,-.075-(R-.03)*cos(a)-.035*t+.03*sin(t*5+k)*t*(1 if k%2 else -1)*.6,(.058+.008*(k%2))*(1-t**4)**.7*min(1,.45+t*4)+.012))
        rows.append(row)
    for sg in(-1,1):
        for k in range(3):
            rows.append([((.17+.13*min(1,t*2.2)-.01*t+.040*k+.035*sin(t*6.2+k)*t)*sg,h.y+.29-.02*k-(.66-.05*k)*t,.215-.095*k-.09*t+.03*sin(t*6.2+k)*t,(.050+.006*k)*(1-t**3)**.6*min(1,.4+t*4)+.012) for t in[i/14 for i in range(15)]])
    m.add('head',strands(s,rows,10),hair,step=.0098,tris=10500,ao=.7,even=3)
    for sg in(-1,1):
        # A moustache that droops in proportion to the evening.
        mo=Clay(.012)
        for k,(l,dr,up,r) in enumerate(((.240,.105,.080,.034),(.175,.125,.03,.026))): mo.tube([(.004*sg+sg*l*t,h.y-.150-.018*k-.010*sin(pi*t)-dr*t*t+up*t**5,.326-.010*k-.100*t*t,r*(1-t)**.55+.006) for t in[i/11 for i in range(12)]])
        m.add('head',mo,hair,step=.0052,tris=1800,ao=.3,even=5)
    m.add('head',Clay(.025).ball(h+Vector((0,-.335,.200)),(.080,.10,.07)).ball(h+Vector((0,-.390,.200)),(.045,.10,.045)),hair,step=.006,tris=900,ao=.3)
    # Hat brim like a horizon; the first star of night pinned to the band.
    H=h+Vector((0,.275,-.03)); r=(-.10,0,.07)
    m.add('head',Sketch().lathe([(.28,.02),(.46,-.012),(.58,.02),(.645,.072),(.625,.088),(.50,.034),(.28,.06)],H,r,seg=72),hair and (lambda p,n:mix('2b1e60','6e50b8',max(0,n.y)*.8)))
    m.add('head',Sketch().lathe([(.29,.0),(.275,.2),(.285,.42),(.325,.60),(.315,.635),(.27,.64),(.16,.605),(0,.59)],H,r,seg=84),lambda p,n:mix('31246a','5f43b4',max(0,min(1,(p.y-2.6)*1.6))))
    m.add('head',Sketch().lathe([(.298,.03),(.315,.045),(.305,.145),(.288,.155)],H,r,seg=56),'ff9a6b',glow=.35)
    q=H+Vector((.15,.22,.325)); star=[((.13 if i%2==0 else .052)*sin(tau*i/10),(.13 if i%2==0 else .052)*cos(tau*i/10)) for i in range(10)]
    m.add('head',Sketch().plate(star,.05,q,(0,.45,.2)),'fff6cc',glow=1,ao=0,bevel=.01)
    grow(m,1.32); m.bake(reach=.45); m.join(); return m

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
    """Miss Almanac. Paper outside, drawers down the back, and other people's days inside them."""
    m,h=person('almanac',2.44); paper=lambda lo,hi:(lambda p,n:mix(lo,hi,.5+.5*n.y))
    cl=lambda x:max(0,min(1,x))
    # A skirt of calendar pages, longer behind, dipped in ink at the hem.
    m.add('body',Sketch().lathe([(0,.03),(.44,.03),(.4,.4),(.27,.95),(.16,1.2),(0,1.22)],squash=.9),paper('1c1433','3a2c5c'))
    trail=lambda th,k:1+.34*max(0,-sin(th))**1.4*k*k
    dip=lambda p:cl((.60+.07*sin(p.x*17)+.05*sin(p.z*23+1)+.05*sin(p.x*41+p.z*37)-p.y)/.20)
    for r in range(5):
        y0=1.24-.2*r; y1=y0-.42; R0=.17+.072*r; R1=.258+.088*r; cnt=[7,9,10,12,13][r]
        sk=Sketch(); hot=Sketch(); cross=Sketch()
        for j in range(cnt):
            a=tau*(j+.5*(r%2))/cnt+pi/2; w=tau/cnt*.62; tgt=hot if (j*5+r*3)%11==0 and r<4 else sk; g=[]
            def at(u,v,lift=0):
                # u across the leaf, v down it; the free edge flares and curls
                th=a+(2*u-1)*w*(1-.12*(1-v)); rr=(R0+(R1-R0)*v**1.25+.03*(1-(2*u-1)**2)*v+.05*v**6+lift+.012*(j%2))*trail(th,(r+v)/5)
                return Vector((rr*cos(th),y0+(y1-y0)*v+.02*v**5,rr*.92*sin(th)))
            for iu in range(7): g.append([tgt.bm.verts.new(V(at(iu/6,iv/7))) for iv in range(8)])
            for iu in range(6):
                for iv in range(7): tgt.bm.faces.new((g[iu][iv],g[iu+1][iv],g[iu+1][iv+1],g[iu][iv+1]))
            if tgt is sk and r in(1,2) and j%2==0:
                # Days already dealt with are crossed out.
                for d in(1,-1):
                    e=[]
                    for q in range(5):
                        t=q/4; u=.28+.44*t; v=(.50+.34*t) if d>0 else (.84-.34*t); e.append((at(u-.035,v,.013),at(u+.035,v,.013)))
                    for (p0,p1),(p2,p3) in zip(e,e[1:]): cross.bm.faces.new([cross.bm.verts.new(V(p)) for p in(p0,p1,p3,p2)])
        leafy=lambda p,n,y0=y0,y1=y1:mix(mix('b9a9c6','fff9f2',cl((y0-p.y)/(y0-y1)*1.15)),mix('140d2b','5a478e',cl((y0-p.y)/(y0-y1)*1.1-.1)**1.6),dip(p))
        m.add('body',sk,leafy,shade='cloth',kind='paper',ao=.75)
        m.add('body',hot,lambda p,n,y0=y0,y1=y1:mix(mix('7d1734','e0405a',cl((y0-p.y)/(y0-y1))),'2a1233',dip(p)),shade='cloth',kind='paper',ao=.7)
        m.add('body',cross,'c22c48',ao=0,kind='paper')
    suit=lambda p,n:mix('1f1738','54427e',.5+.5*n.y)
    m.add('body',Sketch().lathe([(.15,1.18),(.160,1.26),(.208,1.42),(.250,1.60),(.258,1.73),(.215,1.86),(.115,1.96),(.095,2.06),(0,2.07)],squash=.78,seg=40),suit)
    # Peplum: a pleated frill of the same black.
    m.add('body',Sketch().lathe([(.165,1.245),(.20,1.20),(.275,1.10),(.285,1.085),(.262,1.10),(.16,1.20)],wave=lambda a,y:1+(.07*sin(a*14) if y<1.19 else 0),squash=.9,seg=112),suit,kind='cloth')
    m.add('body',Sketch().torus((0,1.245,0),.172,.034,squash=(1,.85)),'b3263f')
    m.add('body',Sketch().box((0,1.245,.165),(.10,.085,.03)),gilt())
    b=Sketch()
    for i in range(6): y=1.33+.062*i; b.ball((0,y,.78*np.interp(y,[1.18,1.26,1.42,1.58,1.7],[.15,.165,.215,.255,.262])+.006),(.034,.034,.024),seg=12)
    m.add('body',b,'d8324c',kind='gloss',ao=0)
    for sg in(-1,1): m.add('body',Sketch().tube([(sg*(.055+.05*t),1.30+.42*t,.78*np.interp(1.30+.42*t,[1.18,1.26,1.42,1.58,1.7],[.15,.165,.215,.255,.262])-.004-.02*t,.0075) for t in[i/8 for i in range(9)]],6),'8a2f4a',ao=0)
    # A jabot of folded receipts.
    for k in range(4): m.add('body',Sketch().plate([(-.05-.018*k,.05),(.05+.018*k,.05),(.075+.012*k,-.05),(.03,-.085),(0,-.05),(-.03,-.085),(-.075-.012*k,-.05)],.016,(0,1.885-.056*k,.215+.007*(3-k)),(-.16,0,0)),mix('fffaf2','d9cadd',k*.18),bevel=.005,kind='paper')
    m.add('body',Sketch().ball((0,1.915,.225),(.07,.07,.045)),'d8324c',kind='gloss')
    # Her collar: a fan of pleated pages that stands up behind the head.
    for off,lo,hi in((0,'a592b6','fff8f0'),(-.016,'6d2340','d23a55')):
        rows=[[] for _ in range(6)]
        for i in range(57):
            a=lerp(-2.05,2.05,i/56); up=cos(a*.62)**1.3; fold_=1 if i%2 else -1
            for v in range(6):
                t=v/5; R=.205+(.20+.29*up)*t**.62+fold_*.021*(.35+t)+off*(1 if t>.1 else 0); y=1.86+(.10+.78*up)*t**.95+(.020*fold_*t if v==5 else 0)
                rows[v].append((R*sin(a),y,-R*cos(a)*.92+.02))
        m.add('body',Sketch().sheet(rows),lambda p,n,lo=lo,hi=hi:mix(lo,hi,cl((p.y-1.88)*1.6+.25)),shade='cloth',kind='paper',ao=.55)
    # Down her spine, the drawers. The third one never quite shuts.
    m.add('body',Sketch().box((0,1.485,-.180),(.30,.64,.12),(-.02,0,0)),lambda p,n:mix('5a1c33','8f3450',.5+.5*n.y),bevel=.022,sub=1,kind='gloss')
    for i in range(4):
        y=1.715-.150*i; out=.085 if i==2 else 0
        m.add('body',Sketch().box((0,y,-.246-out*.5),(.250,.124,.05+out)),lambda p,n:mix('74253f','b4475f',.5+.5*n.y),bevel=.010,kind='gloss')
        m.add('body',Sketch().box((0,y+.022,-.274-out),(.125,.042,.008)),'fff4dc',bevel=.003,kind='paper',ao=0); m.add('body',Sketch().torus((0,y-.024,-.278-out),.024,.0075,(pi/2,0,0),seg=18,sides=6),'ffc85e')
        if out:
            for k in range(4): m.add('body',Sketch().box((-.06+.040*k,y+.072+.012*(k%2),-.270),(.075,.09,.006),(.1*(k-1.5),0,.12*(k-1.5))),mix('9fdcff','fff6cc',k/3),glow=.85,ao=0,kind='paper')
    # Keys to all of it.
    m.add('body',Sketch().torus((-.205,1.10,.10),.062,.0085,(.2,.6,pi/2-.2),seg=26,sides=7),gilt())
    for k in range(4):
        q=Vector((-.215-.012*k,1.04-.004*k,.055+.034*k)); m.add('body',Sketch().tube([(*q,.011),(q.x-.012,q.y-.13,q.z+.004,.010)],7).torus(q,.022,.008,(0,.5,pi/2),seg=14,sides=6).box((q.x-.012,q.y-.118,q.z+.022),(.012,.030,.034)),gilt() if k%2 else mix('9aa3c9','f2f6ff',.4),kind='metal')
    # Two long tapes trailing from the belt.
    for sg in(-1,1):
        rows=[]
        for i in range(12):
            t=i/11; y=1.23-1.02*t; k=(1.24-y)/1.0; th=-pi/2+sg*(.10+.12*t); rr=(.20+.60*k**1.1)*trail(th,min(1,k*1.0))+.035; w=.036+.018*t
            c=Vector((rr*cos(th),y,rr*.92*sin(th))); rows.append([c+Vector((-w,0,0)),c+Vector((w,0,-.004))])
        m.add('body',Sketch().sheet(rows),lambda p,n:mix('8f1f3c','e0405a',cl(p.y)),shade='cloth',kind='cloth',ao=.3)
    for sg in(-1,1):
        a=Vector((.27*sg,1.80,0)); n='arm_l' if sg<0 else 'arm_r'; m.pivot(n,'body',a)
        # Leg-of-mutton sleeves, tight from the elbow down.
        puff=Clay(.012).ball(a+Vector((.035*sg,-.005,0)),(.30,.31,.31)); rows=[]
        for j in range(9):
            t_=tau*j/9; rows.append([(a.x+.035*sg+(.045+.125*sin(pi*t))*cos(t_)*1.0,a.y+.155-.36*t,a.z+(.045+.125*sin(pi*t))*sin(t_),.034*sin(pi*(.12+.76*t))) for t in[i/9 for i in range(10)]])
        m.add(n,strands(puff,rows),suit,step=.0076,tris=4200,even=4)
        m.add(n,Clay(.03).limb([(a.x+.03*sg,a.y-.12,a.z,.110),(a.x+.14*sg,a.y-.42,a.z+.0,.092),(a.x+.1*sg,a.y-.76,a.z+.205,.078)],18),suit,step=.0085,tris=2000)
        m.add(n,Sketch().torus((a.x+.062*sg,a.y-.185,a.z+.0),.112,.018,(0,0,.32*sg),seg=30,sides=8),'b3263f')
        # Cuffs of paper, cut like teeth.
        w=Vector((a.x+.108*sg,a.y-.745,a.z+.193)); m.add(n,Sketch().lathe([(.070,-.055),(.112,.045),(.128,.105),(.116,.100),(.090,.03),(.062,-.04)],w,(.5,0,.1*sg),seg=36,wave=lambda a_,y:1+(.10*(1 if sin(a_*9)>0 else -1) if y>.09 else 0)),'fff8f0',kind='paper')
        hand_=lambda p,n_,y0=a.y-1.02:mix(mix('b7a4c0','f4e8f0',.5+.5*n_.y),'2a1d4a',cl((y0-p.y)/.06))
        if sg<0: m.add(n,fingers(Clay(.014),a.x+.1*sg,a.y-.885,a.z+.262,sg,1.10,.26,4,.86,1.26),hand_,step=.0050,tris=3400,kind='skin',even=5)
    # The shears, always open by a day.
    a=m.pivots['arm_r'][1]+Vector((.1,-.96,.34)); m.pivot('blade_a','arm_r',a); m.pivot('blade_b','arm_r',a); T=turn((.9,0,0)); d_=T@Vector((0,1,0))
    m.add('arm_r',fist(Clay(.014),a-d_*.115+Vector((.0,.03,-.012)),d_,(.9,.35,-.1),1.02,4,.80),lambda p,n_:mix('b7a4c0','f4e8f0',.5+.5*n_.y),step=.0050,tris=3000,kind='skin',even=5)
    m.add('arm_r',Sketch().limb([(a.x,a.y+.17,a.z-.125,.052),(a.x+.045,a.y-.03,a.z-.08,.050)],14),'cbbad2',kind='skin')
    for s_,n in((-1,'blade_a'),(1,'blade_b')):
        d=.15*s_; r=(.9,0,d); M=turn(r)
        rim=[(-.030,-.09),(.030,-.09),(.052,.04),(.050,.34),(.030,.72),(.004,1.02),(-.020,.72),(-.034,.34),(-.036,.04)] if s_>0 else [(.030,-.09),(-.030,-.09),(-.052,.04),(-.050,.34),(-.030,.72),(-.004,1.02),(.020,.72),(.034,.34),(.036,.04)]
        m.add(n,Sketch().plate(rim,.020,a+M@Vector((0,0,.012*s_)),r),lambda p,n_:mix('7f88b4','f6f9ff',.5+.5*n_.y),bevel=.0075,kind='metal')
        m.add(n,Sketch().tube([(*(a+M@Vector((.022*s_*t,-.08-.10*t,0))),.024) for t in(0,.5,1)],8).torus(a+M@Vector((.085*s_,-.235,0)),.078,.021,(.9+pi/2,0,d),seg=28,sides=8,squash=(1,1.25)),'b3263f',kind='gloss')
    m.add('arm_r',Sketch().ball(a+T@Vector((0,0,.03)),(.066,.066,.05)),gilt())
    # The face: powder, cheekbones and a very fine nose, on rather more neck than usual.
    skin=lambda p,n:mix('9a84ac','e6d2dc',cl((p.y-2.02)/.42+.20*n.z))
    s=visage(h,.53,.36,.115,.58,.060,.95,.50); nose(s,h,-.080,.060,.076,.014,.262,.72,.34); ears(s,h,.262,-.015,.080)
    for sg in(-1,1): s.ball(h+Vector((.122*sg,.004,.222)),(.165,.150,.100),k=.045)
    m.form('head',s,None,.0078,9000,skin,kind='skin',ao=.32,drawn=True); faced(m,(.122,.004,.226))
    for sg in(-1,1): m.add('head',Sketch().ball(h+Vector((.268*sg,-.085,.012)),(.038,.038,.038),seg=14).tube([(.268*sg,h.y-.095,.012,.006),(.268*sg,h.y-.15,.012,.012),(.268*sg,h.y-.185,.012,.002)],7),'d8324c',kind='gloss',ao=0)
    # Half-moon spectacles, worn low so she can look over them.
    g=Sketch()
    for sg in(-1,1):
        c=h+Vector((.108*sg,-.092,.312)); arc=[(c.x+.076*cos(t),c.y+.062*sin(t),c.z-.045*abs((c.x+.076*cos(t))/.2)**2,.0070) for t in[lerp(-pi,0,i/16) for i in range(17)]]
        g.tube(arc+[arc[0]],7).tube([(.184*sg,c.y,c.z-.042,.0060),(.250*sg,c.y+.05,.13,.0060),(.272*sg,c.y+.075,.0,.0060)],7)
    g.tube([(-.032,h.y-.090,.330,.0070),(0,h.y-.078,.346,.0070),(.032,h.y-.090,.330,.0070)],7)
    m.add('head',g,'ffc85e',ao=0)
    # Hair scraped back until it holds the face up, with one white lock.
    m.kind='matte'; crown=h.y+.385
    hair=lambda p,n:mix(mix('3a0f2a','93294a',cl(.30+.70*n.y)),'f4e6ec',cl(1-abs(p.x-.120+.07*cl((p.y-h.y-.2)*5))/.026)*cl((p.z-.0)*14))
    cap=lambda a,y,k=1:Vector((.288*k*sin(a)*max(0,1-((y-h.y-.095)/.300)**2)**.5,y,-.045+.300*k*cos(a)*max(0,1-((y-h.y-.095)/.300)**2)**.5))
    line=lambda a:h.y+np.interp(abs(a),[0,.55,1.05,1.45,1.75,2.3,pi],[.232,.215,.130,.060,-.020,-.170,-.215])
    s=Clay(.011).ball(h+Vector((0,.115,-.085)),(.560,.53,.50)).ball(h+Vector((0,-.03,-.100)),(.49,.46,.36)); rows=[]
    for k in range(30):
        a=tau*(k+.5)/30-pi; y0=line(a); rows.append([(*(cap(a*(1-.0*t),lerp(y0,crown,t**.8),1.0)+Vector((0,.012*sin(pi*t),-.05*t*t))),.0275*(1-.35*t)*min(1,.5+t*5)) for t in[i/11 for i in range(12)]])
    rows.append([(*(cap(a,line(a))+Vector((0,.012,0))),.024) for a in[lerp(-pi,pi,i/72) for i in range(73)]])
    m.add('head',strands(s,rows),hair,step=.0074,tris=10500,ao=.6,even=3)
    # A bun of confiscated days, tied like a parcel.
    B=h+Vector((0,.385,-.10)); y=0
    m.add('head',Sketch().lathe([(.17,-.03),(.185,.0),(.16,.03),(0,.03)],B,seg=30),hair)
    for k in range(17):
        hgt=.026; a_=.55*sin(k*2.4)*(.30 if k%4 else .8); w=.375-.006*abs(k-6)
        m.add('head',Sketch().box(B+Vector((.012*sin(k*1.7),.035+y,.012*cos(k*2.3))),(w,hgt*.80,w*.80),(.03*sin(k*3.1),a_,.035*cos(k*1.9))),['fff9f0','e2d3e4','fffdf6','cdbcd8'][k%4] if k not in(5,12) else 'c22c48',bevel=.0045,kind='paper',ao=.85); y+=hgt
    top=B+Vector((0,.035+y,0))
    m.add('head',Sketch().box(B+Vector((0,.03+y*.5,0)),(.062,y+.035,.345)).box(B+Vector((0,.03+y*.5,0)),(.415,y+.035,.052)),'b3263f',bevel=.008,kind='cloth',ao=.3)
    m.add('head',Sketch().lathe([(0,-.01),(.072,-.01),(.080,.012),(.066,.026),(.05,.020),(0,.020)],top,seg=26,wave=lambda a_,y_:1+.06*sin(a_*5)),'d8324c',kind='gloss')
    m.pivot('ribbon','head',B+Vector((-.05,.10,-.17)))
    for x,ln,k in((-.055,.50,0),(.045,.40,1)):
        rows=[]
        for i in range(12):
            t=i/11; w=.030+.012*t; c=Vector((x-.06*sin(t*4+k)*t,B.y+.10-ln*t,-.275-.085*sin(t*2.6)-.025*sin(t*9+k)*t)); rows.append([c+Vector((-w,(-.03 if i==11 else 0),0)),c+Vector((0,(.02 if i==11 else 0),-.006)),c+Vector((w,(-.03 if i==11 else 0),0))])
        m.add('ribbon',Sketch().sheet(rows),lambda p,n:mix('8f1f3c','e0405a',.5+.5*n.y),shade='cloth',kind='cloth',ao=.2)
    # A raven's quill, run through the lot.
    q=B+Vector((.02,.20,.0)); d=Vector((.86,.42,.12)).normalized(); up=Vector((-.42,.86,.1)); up=(up-d*up.dot(d)).normalized(); rows=[]
    m.add('head',Sketch().tube([(*(q-d*.36),.003),(*(q-d*.27),.013),(*(q+d*.30),.012),(*(q+d*.80),.004)],7),'e9dcc6',ao=0)
    for i in range(15): t=i/14; c=q+d*(.26+.58*t)+up*(.10*t*t); w=.080*sin(pi*(t*.86+.10))**.7*(.80 if i%4==3 else 1); rows.append([c+up*w*.75-d*w*.5,c,c-up*w-d*w*.5])
    m.add('head',Sketch().sheet(rows),lambda p,n:mix('2a1f52','6f5cc0',.5+.5*n.y),shade='cloth',kind='cloth',ao=0)
    grow(m,1.32); m.bake(reach=.4); m.join(); return m

def morning():
    """The Morning. The other half of the correspondence: round, freckled and wide awake."""
    m,h=person('morning')
    cl=lambda x:max(0,min(1,x))
    dawn=lambda p,n:mix(mix('6fb8ff','ffb99a',cl(p.y/.7)),mix('ffb08e','fff0cc',cl((p.y-1.0)/.8)),cl((p.y-.4)/.8))
    fold=lambda a,y:1+(.06*sin(a*11))*cl(1.2-y)
    m.add('body',Sketch().lathe([(0,.05),(.6,.05),(.74,.03),(.66,.28),(.46,.72),(.27,1.12),(.235,1.28),(.30,1.52),(.29,1.70),(.22,1.80),(.13,1.90),(0,1.92)],wave=fold,seg=96,squash=.92),dawn,glow=lambda p,n:max(0,.35-p.y*.4))
    # Hem: a horizon, a line of light, and gulls.
    for k in range(3): m.add('body',Sketch().torus((0,.24+.24*k,0),.685-.115*k,.016,seg=64,squash=(1,.92)),'fff7de',glow=.7,ao=0)
    b=Sketch()
    for i in range(9):
        a=tau*i/9+.3; y=.36+.10*sin(i*2.1); r=.655*fold(a,y)
        for sg in(-1,1): b.tube([(r*cos(a+sg*u*.11),y+.040*sin(pi*u*.9)+.012,r*sin(a+sg*u*.11)*.92,.012*(1-u)+.002) for u in[q/5 for q in range(6)]],6)
    m.add('body',b,'ffffff',glow=.35,ao=0)
    m.add('body',Sketch().lathe([(.236,1.215),(.262,1.225),(.258,1.325),(.236,1.335)],squash=.92,seg=48),'ff9a5c')
    # An apron knot at the back, and a letter in the belt.
    for sg in(-1,1):
        m.add('body',Sketch().ball((.105*sg,1.30,-.265),(.20,.125,.06),(0,0,.35*sg)),'ff9a5c',ao=.4)
        rows=[]
        for i in range(8): t=i/7; c=Vector((sg*(.03+.11*t),1.26-.52*t,-.262-.17*t)); w=.035+.03*t; rows.append([c+Vector((-w,0,0)),c+Vector((0,-.012,-.014)),c+Vector((w,0,0))])
        m.add('body',Sketch().sheet(rows),lambda p,n:mix('ff8250','ffc08a',cl(p.y-.5)),shade='cloth',ao=.3)
    m.add('body',Sketch().ball((0,1.285,-.285),(.075,.085,.06)),'ffb27a')
    m.add('body',Sketch().box((.135,1.33,.215),(.175,.125,.014),(-.12,.45,-.16)),'fffaf0',bevel=.004,kind='paper',ao=0); m.add('body',Sketch().ball((.138,1.335,.228),(.036,.036,.014),(-.12,.45,0),14),'d8324c',kind='gloss',ao=0)
    # Collar like two petals.
    for sg in(-1,1): m.add('body',Sketch().ball((.095*sg,1.835,.165),(.21,.115,.045),(-.50,.42*sg,-.42*sg)),'fffaf0',ao=.4)
    m.add('body',Sketch().ball((0,1.80,.232),(.07,.07,.045)),gilt())
    skin=lambda p,n:mix('8e4a34','de9c72',cl((p.y-1.84)/.6+.1*n.z))
    for sg in(-1,1):
        a=Vector((.29*sg,1.71,0)); n='arm_l' if sg<0 else 'arm_r'; m.pivot(n,'body',a)
        m.add(n,Clay(.03).limb([(a.x,a.y,a.z,.095),(a.x+.14*sg,a.y-.38,a.z+.02,.080),(a.x+.1*sg,a.y-.74,a.z+.2,.066)],18),lambda p,n_:mix('8e4a34','cf8a62',.5+.5*n_.y),step=.0085,tris=1800,kind='skin')
        # Sleeves pushed up to the elbow: she has been awake for hours.
        puff=Clay(.05).ball(a+Vector((.03*sg,-.03,0)),(.31,.33,.31)).limb([(a.x+.05*sg,a.y-.12,a.z,.130),(a.x+.115*sg,a.y-.30,a.z+.012,.112)],16)
        m.add(n,puff,lambda p,n_:mix('ffc7a4','fff3dc',.5+.5*n_.y),step=.0098,tris=2600)
        for k in range(2): m.add(n,Sketch().torus((a.x+(.118+.012*k)*sg,a.y-.31-.034*k,a.z+.014),.104-.004*k,.022,(.05,0,.30*sg),seg=30,sides=8),'fff6e4')
        m.add(n,fingers(Clay(.018),a.x+.1*sg,a.y-.84,a.z+.242,sg,1.10,.30,4,1.04,1.0),lambda p,n_:mix('8e4a34','dc9a72',.5+.5*n_.y),step=.0056,tris=3200,kind='skin',even=6)
        # Rays for a cape: broad, soft and lit from inside.
        pn='cape_'+n[-1]; c=Vector((.12*sg,1.76,-.16)); m.pivot(pn,'body',c)
        for k in range(6):
            rows=[]; far=.10+.155*k; ln=1.50-.10*k
            for i in range(11):
                t=i/10; w=(.050+.060*sin(pi*min(1,t*1.02))**.8)*(1 if t<.97 else .25); q=Vector((c.x+sg*(.05*k+far*t),c.y+.02-ln*t,c.z-.045-.012*k-.36*sin(t*1.45)+.05*k*t)); rows.append([q+Vector((-w,0,.020*t)),q+Vector((0,0,-.020)),q+Vector((w,0,.020*t))])
            m.add(pn,Sketch().sheet(rows),lambda p,n_,k=k:mix(mix('ff8f7a','ffd27a',cl(p.y/1.0)),'fff3cc',cl((p.y-.9)/.8)),glow=lambda p,n_:.28+.25*cl(1-p.y),ao=.35,shade='cloth')
    # A round face with a short wide nose and the whole summer across it.
    s=visage(h,.61,.53,.20,.60,-.022,1.12); nose(s,h,-.080,.084,.042,-.006,.272,1.20,.56); ears(s,h,.300,-.03,.090)
    for sg in(-1,1): s.ball(h+Vector((.135*sg,.014,.222)),(.205,.230,.110),k=.05)
    m.form('head',s,None,.0085,9000,skin,kind='skin',ao=.28,drawn=True); faced(m,(.135,.014,.224)); m.kind='matte'
    # Ears with a small sun in each.
    for sg in(-1,1):
        q=h+Vector((.318*sg,-.115,.035)); e=Sketch().ball(q,(.055,.055,.030),seg=16)
        for k in range(8): a=tau*k/8; e.tube([(q.x+.030*cos(a),q.y+.030*sin(a),q.z,.009),(q.x+.056*cos(a),q.y+.056*sin(a),q.z,.002)],6)
        m.add('head',e,gilt())
    hair=lambda p,n:mix(mix('ff7f8e','ffb14e',cl((p.y-1.74)*2.2)),'ffe9a0',cl((p.y-2.16)*1.5+.45*n.y))
    # Hair like the first clouds: a parting, then ringlets that go pink where
    # the light has not reached them yet.
    s=Clay(.030).ball(h+Vector((0,.125,-.075)),(.69,.60,.62)).ball(h+Vector((0,-.10,-.17)),(.62,.58,.40))
    for sg in(-1,1):
        for k,(x,y,z,d) in enumerate(((.075,.300,.185,.17),(.18,.275,.175,.185),(.27,.200,.135,.19),(.325,.105,.075,.18))): s.ball(h+Vector((x*sg,y,z)),d)
    m.add('head',s,hair,step=.0105,tris=5200,glow=.14,ao=.6)
    curls=Sketch(); n_=21
    for k in range(n_):
        a=lerp(-2.05,2.05,k/(n_-1)); ln=(.64-.13*abs(a)/2.05+.05*(k%3)); R=.335+.025*(k%2); fat=.052+.008*((k*7)%3)/2
        row=[]
        for i in range(40):
            t=i/39; w=.034*min(1,t*4)*(1-.35*t); turn__=t*ln*24+k*1.7
            row.append(((R+.06*t)*sin(a)*(1-.10*t)+w*cos(turn__),h.y+.125-ln*t,-.07-(R-.02+.05*t)*cos(a)+w*sin(turn__),fat*(1-t**5)**.5*min(1,.55+t*3)*(1-.22*t)+.004))
        curls.tube(row,8)
    m.add('head',curls,hair,glow=.14,ao=.75,smooth=1)
    # A straw hat, pushed well back, with the sunrise woven into the brim.
    H=h+Vector((0,.315,-.115)); r=(-.36,0,-.05); T=turn(r)
    straw=lambda p,n:mix(mix('e98a3c','ffe39a',.5+.5*sin((p-H).length*64)*.35),'fff0c0',.35+.35*n.y)
    m.add('head',Sketch().lathe([(.31,.0),(.56,-.035),(.70,-.015),(.715,.010),(.56,-.005),(.31,.035)],H,r,seg=72,wave=lambda a,y:1+.012*sin(a*18)),straw,ao=.35)
    m.add('head',Sketch().lathe([(.325,.0),(.318,.10),(.29,.19),(.20,.245),(0,.262)],H,r,seg=56),straw,ao=.3)
    m.add('head',Sketch().lathe([(.328,.015),(.340,.025),(.334,.092),(.318,.100)],H,r,seg=56),'ff6f6a')
    ry=Sketch()
    for k in range(22):
        a=tau*k/22; f=.14+.07*(k%2); ry.plate([(-.040,.0),(.040,.0),(0,f)],.018,H+T@Vector((.725*cos(a),-.004,.725*sin(a))),tuple((T@Matrix.Rotation(-a+pi/2,4,'Y')@Matrix.Rotation(pi/2,4,'X')).to_euler('YXZ')))
    m.add('head',ry,'ffd766',glow=.55,ao=0,bevel=.005,kind='matte')
    # Three daisies, still wet.
    for a,z,k in((.55,.10,1.0),(.92,.085,.8),(.20,.075,.72)):
        q=H+T@Vector((.345*sin(a+.35),.06,.345*cos(a+.35))); o=(T@Vector((sin(a+.35),.12,cos(a+.35)))).normalized(); x_=o.cross(Vector((0,1,0))).normalized(); y_=x_.cross(o); fl=Sketch()
        for j in range(8): b_=tau*j/8; c=q+(x_*cos(b_)+y_*sin(b_))*.050*k+o*.012; fl.ball(c,(.055*k,.055*k,.026*k),seg=10)
        m.add('head',fl,'fffdf4',ao=.2); m.add('head',Sketch().ball(q+o*.022,.048*k,seg=12),'ffb02e',ao=0)
    grow(m,1.32); m.bake(reach=.45); m.join(); return m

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
