"""Ground, furniture and far landmarks for every hour. One GLB per hour.

python lands.py 0 1 2 ... [--shots DIR]
Pieces are modelled at real size with their base at y=0, except isles, which
have a walkable top of radius 1 at y=0 and are scaled by the game.
"""
import sys, os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from forge import *
HERE=os.path.dirname(os.path.abspath(__file__)); OUT=os.path.join(HERE,'../../art/story')
B='d9566b'; BOOKS=['c94f5f','3f8f9e','dd9a3a','7a559c','7f9f55','e8d9b8']
LOOK={
 'hub':dict(turf='b9775f',turf2='8f5548',rock='6a4a72',rock2='3f2c50',path='e8c79c',path2='c99a78',trim='6b3f5c',leaf=['d98a5e','eab56c'],glow='ffd27a'),
 '0':dict(turf='86cf9f',turf2='4fa58a',rock='a07fb0',rock2='5f4a7c',path='eec9ae',path2='d0979a',trim='d78f8b',leaf=['74c795','a6e2ae','ffd0a6'],glow='ffe0a0'),
 '1':dict(turf='b4cf4a',turf2='7da33a',rock='a8694c',rock2='6a3b38',path='d9b096',path2='b0745a',trim='c9713c',leaf=['93c247','c9d84e','e8b83c'],glow='fff0a0'),
 '2':dict(turf='86a468',turf2='557552',rock='7d5750',rock2='4a3340',path='d6b59c',path2='a07062',trim='8a4f3a',leaf=['b98b3e','8ba656','d8a94e'],glow='ffc870'),
 '3':dict(turf='5f9a90',turf2='3f7078',rock='4c5180',rock2='2c2f55',path='b4c2d6',path2='8392b4',trim='46507e',leaf=['5fa590','7f9fc8'],glow='ffe67a'),
 '4':dict(turf='54549c',turf2='3a377c',rock='3a3270',rock2='201b48',path='9d8cd4',path2='6f60b0',trim='b8874f',leaf=['7a69cc','b076cc'],glow='ffd98a'),
 '5':dict(turf='cfc4e8',turf2='a094ca',rock='c0b4de',rock2='6d61a2',path='dcd2ef',path2='a99dd4',trim='4a4994',leaf=['fff4e2','c8b6f0'],glow='bfe0ff'),
 '6':dict(turf='c8a56a',turf2='94703f',rock='6d4a4a',rock2='3a2636',path='f2e2bd',path2='cfa566',trim='7c3040',leaf=['d9b464','a8733e'],glow='ffd98a')}
PIECES={}; HOUR='0'; L=LOOK['0']
def piece(hour,*names):
    def wrap(fn): PIECES.setdefault(hour,[]).append((names or (fn.__name__,),fn)); return fn
    return wrap
def nz(p,s=1.0,seed=0): return noise.noise(Vector((p[0]*s+seed*7.3,p[1]*s+seed*3.1,p[2]*s-seed*5.7)))
def clamp(x): return max(0,min(1,x))
R=random.Random(4)
def isle(name,seed,arena=False,size=1.0):
    """size: how large the finished isle is, so details keep their scale."""
    m=Model(name); m.kind='stone'; seg=108; sk=Sketch(); bm=sk.bm; L_=L; h=HOUR
    D=1.05 if not arena else .8; prof=[]
    lip=.05/size**.3
    top=[0,.2,.4,.55,.7,.82,.92,.985]
    rings=[]
    for r in top: rings.append((r,0.0,0))
    rings+=[(1.012,-.012*2/size**.5,1),(1.02,-lip*.6,1),(1.0,-lip*1.5,2)]
    N=22
    for i in range(1,N+1): rings.append((None,-lip*1.5-(D-lip*1.5)*(i/N)**1.12,3))
    vr=[]; freq=2.1*size**.45
    for k,(r,y,t) in enumerate(rings):
        row=[]
        for j in range(seg):
            a=tau*j/seg; d=(cos(a),sin(a))
            if t==3:
                u=(-y)/D
                base=(1-u**1.7)*.93+.02
                # Stepped strata and chunky vertical buttresses.
                p=Vector((d[0]*freq,y*freq*1.6,d[1]*freq))
                v=noise.voronoi(p+Vector((seed*3.7,0,0)))[0]; chunk=min(1,(v[1]-v[0])*2.2)
                step=.5+.5*sin(u*17+3*nz((d[0],0,d[1]),1.4,seed))
                rr=base*(1+.16*nz((d[0]*1.3,y*.8,d[1]*1.3),1.3,seed)+.075*chunk+.04*step*(1-u)-.05)
                yy=y+.05*nz((d[0],y,d[1]),2.4,seed+3)
                if h=='5': rr=base*(1+.02*sin(u*60))
            elif t==0: rr=r; yy=0
            else:
                drip=.7+.9*abs(nz((d[0]*2.4*size**.4,0,d[1]*2.4*size**.4),1.6,seed+9))
                rr=r+(.012*nz((d[0],0,d[1]),6,seed)); yy=y*(drip if t==2 else 1)*(1.6 if t==2 else 1)
            row.append(bm.verts.new(V((rr*d[0],yy,rr*d[1]))))
        vr.append(row)
    for A,Bq in zip(vr,vr[1:]):
        for j in range(seg):
            if A is vr[0]:
                continue
            bm.faces.new((A[j],A[(j+1)%seg],Bq[(j+1)%seg],Bq[j]))
    bm.faces.new(vr[1][::-1]); 
    for v in vr[0]: bm.verts.remove(v)
    bm.faces.new(vr[-1])
    def paint(p,n):
        r=math.hypot(p.x,p.z)
        if p.y>-lip*1.25 or (r>.985 and p.y>-lip*2.6 and n.y>-.2):
            t=.5+.55*nz((p.x,0,p.z),3.2*size**.4,seed)+.25*nz((p.x,0,p.z),11,seed)
            c=mix(L_['turf2'],L_['turf'],clamp(t+.25))
            return mix(c,L_['turf2'],clamp(-p.y/lip*.5))
        u=clamp(-p.y/D); band=.5+.5*sin(p.y*46/D+5*nz((p.x,p.y,p.z),2,seed))
        c=mix(L_['rock'],L_['rock2'],clamp(u*1.05+.2*nz((p.x,p.y,p.z),3,seed)))
        c=mix(c,L_['path2'],.22*band*(1-u)); return mix(c,L_['turf'],clamp(n.y-.35)*.5*(1-u))
    if h=='5':
        def paint(p,n):
            if p.y>-lip: 
                rule=1 if abs((p.z*size*2.1)%1-.5)<.035 else 0
                return mix(mix(L_['turf'],L_['turf2'],.12+.3*nz((p.x,0,p.z),3,seed)),'9db7e2',rule*.6)
            return mix('fffdf6',L_['rock2'],clamp(-p.y/D*.9+(.35 if (p.y*70/D)%1<.35 else 0)))
    o=m.add('root',sk,paint,ao=.9,kind='paper' if h=='5' else 'stone')
    if h!='5':
        # Rock below, turf wherever something could grow.
        me=o.data; uv=me.uv_layers['UVMap'].data; turf=(KINDS.index('leaf')+.5)/8
        for q in me.polygons:
            if q.normal.z>.45 and q.center.z>-lip*1.6:
                for k in q.loop_indices: uv[k].uv=(turf,.5)
    # Paving: fitted stones in rings, sunk into the turf.
    ps=[Sketch() for _ in range(3)]; rr=random.Random(seed); lim=.9 if arena else .47; w=.62/size; r0=.0; gap=.035/size; hh=.05/size
    ring=0
    while r0<lim:
        r1=min(r0+w*(1.25 if ring==0 else .92+.25*rr.random()),lim+w*.3); n=1 if ring==0 else max(6,int(tau*(r0+r1)/2/(w*1.35)))
        for j in range(n):
            if ring and not arena and r0>lim*.72 and rr.random()<.22: continue
            a0=tau*(j+.5*(ring%2))/n+gap/2/max(.05,r0); a1=tau*(j+1+.5*(ring%2))/n-gap/2/max(.05,r0)
            s=ps[rr.randrange(3)]; y=hh*(.55+.5*rr.random()); q=[]
            if ring==0: outline=[(r1*cos(tau*k/14),r1*sin(tau*k/14)) for k in range(14)]
            else:
                K=max(2,int(26/n)+1); outline=[((r0+gap/2)*cos(a0+(a1-a0)*k/K),(r0+gap/2)*sin(a0+(a1-a0)*k/K)) for k in range(K+1)]+[((r1-gap/2)*cos(a1-(a1-a0)*k/K),(r1-gap/2)*sin(a1-(a1-a0)*k/K)) for k in range(K+1)]
            cx=sum(p[0] for p in outline)/len(outline); cz=sum(p[1] for p in outline)/len(outline)
            lo=[s.bm.verts.new(V((x,-.01,z))) for x,z in outline]; mid=[s.bm.verts.new(V((x,y*.7,z))) for x,z in outline]
            hi=[s.bm.verts.new(V((cx+(x-cx)*(1-.09),y,cz+(z-cz)*(1-.09)))) for x,z in outline]; c=len(outline)
            for k in range(c):
                l=(k+1)%c
                s.bm.faces.new((lo[k],lo[l],mid[l],mid[k])); s.bm.faces.new((mid[k],mid[l],hi[l],hi[k]))
            s.bm.faces.new(hi)
        r0=r1; ring+=1
    for i,s in enumerate(ps):
        if len(s.bm.verts):
            base=mix(L_['path'],L_['path2'],[0,.35,.75][i]); m.add('root',s,lambda p,n,b=base:mix(b,L_['trim'],.10+.18*nz((p.x,0,p.z),5,seed)),ao=.8,kind='paper' if h=='5' else 'stone')
    # Clock hours inlaid in brass around the paving.
    s=Sketch(); br=lim+w*.45
    s.torus((0,.01/size,0),br,.07/size,seg=72,sides=6)
    for j in range(12):
        a=tau*j/12; big=j%3==0; l=(.5 if big else .28)/size; s.box((sin(a)*(br+l*.75),.03/size,-cos(a)*(br+l*.75)),((.2 if big else .11)/size,.08/size,l),(0,-a,0))
    m.add('root',s,gilt('9a5f2a','ffe08a') if h!='5' else '7a86b8',ao=.5)
    # Tufts at the rim.
    s=[Sketch(),Sketch()]
    for i in range(int(46*size**.8)):
        a=rr.random()*tau; d=(.80+.17*rr.random()) if not arena else (.95+.03*rr.random()); q=(cos(a)*d,0,sin(a)*d); k=s[i%2]
        for b in range(5):
            t=rr.random()*tau; hgt=(.34+.3*rr.random())/size; lean=.16/size; bw=.045/size
            v=[k.bm.verts.new(V(p)) for p in ((q[0]+bw*cos(t+1.57),0,q[2]+bw*sin(t+1.57)),(q[0]-bw*cos(t+1.57),0,q[2]-bw*sin(t+1.57)),(q[0]+lean*cos(t),hgt,q[2]+lean*sin(t)))]
            k.bm.faces.new(v)
    if h not in '56' and h!='hub':
        for i in range(2): m.add('root',s[i],lambda p,n,i=i:mix(L_['turf2'],L_['leaf'][i],clamp(p.y*size*3)),ao=0,kind='leaf')
    # Hanging pieces under the lip.
    s=Sketch()
    for i in range(int(7*size**.7)):
        a=rr.random()*tau; r=.93; ln=(.6+1.5*rr.random())/size; pts=[(cos(a+.03*sin(k*1.7))*(r+.02),-lip-ln*k/5,sin(a+.03*sin(k*1.7))*(r+.02),.05/size*(1-k/6)) for k in range(6)]
        if h in '01234': s.tube(pts,5)
    if len(s.bm.verts): m.add('root',s,lambda p,n:mix(L_['turf2'],L_['leaf'][0],.5+.5*n.y),ao=.4,kind='leaf')
    return m
def slab(name,kind='',seed=0):
    """3.2 x 3.2 stepping block, top at y=0."""
    m=Model(name); m.kind='stone'; rr=random.Random(seed); s=[Sketch(),Sketch()]; W=1.6
    wood=HOUR in ('hub','2'); paper=HOUR=='5'; n=4
    if kind=='crack': n=3
    for i in range(n):
        x0=-W+.09+(2*W-.18)*i/n; x1=-W+.09+(2*W-.18)*(i+1)/n
        cuts=[-W+.09,(rr.random()-.5)*1.4,W-.09]
        for z0,z1 in zip(cuts,cuts[1:]):
            jit=.0 if kind!='crack' else (rr.random()-.5)*.09
            s[rr.randrange(2)].box(((x0+x1)/2,-.09-abs(jit)*.6,(z0+z1)/2),(x1-x0-.035,.18,z1-z0-.035),(jit,0,jit))
    base=L['path'] if not wood else 'b87a4c'
    if kind=='crack': base=mix(base,L['rock'],.42)
    k_='paper' if paper else ('matte' if wood else 'stone')
    for i in range(2): m.add('root',s[i],lambda p,n,i=i:mix(mix(base,L['path2'],.3+.45*i),L['trim'],.12+.2*nz((p.x*(4 if wood else 1),0,p.z),1.7,seed)),bevel=.03,kind=k_)
    f=Sketch()
    for sx in(-1,1):
        f.box((sx*(W-.045),-.13,0),(.12,.3,2*W)); f.box((0,-.13,sx*(W-.045)),(2*W-.2,.3,.12))
    m.add('root',f,L['trim'] if not paper else '9aa0c4',bevel=.03,kind='matte')
    g=Sketch()
    for sx in(-1,1):
        for sz in(-1,1): g.ball((sx*(W-.06),.04,sz*(W-.06)),.22,seg=14)
    m.add('root',g,L['glow'],glow=.55,kind='gloss')
    u=Sketch()
    if kind=='move':
        u.lathe([(.3,-.35),(1.0,-.4),(1.05,-.62),(.5,-.72),(.42,-1.0),(.0,-1.15)],seg=28)
        for j in range(10): a=tau*j/10; u.box((cos(a)*1.08,-.51,sin(a)*1.08),(.26,.2,.24),(0,-a,0))
        m.add('root',u,gilt('8a5530','f3b968'),bevel=.02)
    elif kind=='crack':
        for j in range(5): a=tau*j/5; u.cone((cos(a)*.7,-.55,sin(a)*.7),.7,.0,.42,seg=6)
        m.add('root',u,lambda p,n:mix(L['rock'],L['rock2'],clamp(-p.y)),flat=True)
        c=Sketch()
        for j in range(4): a=tau*j/4+.5; c.tube([(0+.1*j,.012,0,.028),(cos(a)*.5,.012,sin(a)*.6,.024),(cos(a+.35)*1.05,.012,sin(a+.35)*1.1,.012)],4)
        m.add('root',c,'34213f',ao=0)
    else:
        u.lathe([(1.45,-.28),(1.2,-.55),(.95,-.72),(.72,-1.05),(.3,-1.45),(.0,-1.62)],seg=9,wave=lambda a,y:1+.12*sin(a*3+y*4+seed)); m.add('root',u,lambda p,n:mix(L['rock'],L['rock2'],clamp(-p.y*.62)),flat=True)
    return m
def solo(name,kind='matte'):
    m=Model(name); m.kind=kind; return m
def canopy(m,c,blobs,seed,lo,hi,fuse=.09,tris=2200,bump=.09):
    s=Sketch()
    for (x,y,z,d) in blobs: s.ball((x,y,z),d,seg=20)
    for v in s.bm.verts:
        n=noise.noise(v.co*2.6+Vector((seed*5,0,0)))+.5*noise.noise(v.co*6.5); v.co+=v.normal*n*bump*2 if v.normal.length>0 else Vector()
    m.add('root',s,lambda p,n:mix(mix(lo,hi,clamp(.5+.6*n.y)),'fff6d8',.22*clamp(nz((p.x,p.y,p.z),7,seed))),fuse=fuse,smooth=2,tris=tris,kind='leaf')
    lv=Sketch(); rr=random.Random(seed)
    for i in range(130):
        x,y,z,d=rr.choice(blobs); a=rr.random()*tau; b=rr.random()*2-.7; b=max(-1,min(1,b)); q=math.sqrt(max(0,1-b*b)); n=Vector((cos(a)*q,b,sin(a)*q)); p=Vector((x,y,z))+n*d*.52
        t=n.orthogonal().normalized(); w=n.cross(t); h=.13; 
        lv.bm.faces.new([lv.bm.verts.new(V(v)) for v in (p-t*.07,p+n*h*.6+w*.05,p+t*.07+n*h)])
    m.add('root',lv,lambda p,n:mix(lo,hi,.6+.4*rr.random()),ao=.2,kind='leaf')
def trunk(m,h,r=.2,color=('5f3b46','a9735c'),bend=.15,seed=1,roots=5):
    s=Sketch(); s.tube([(bend*sin(k*.9+seed)*k/6,h*k/6,bend*cos(k*.7+seed)*k/6,r*(1.25-.12*k) if k else r*1.6) for k in range(7)],12)
    for j in range(roots): a=tau*j/roots+seed; s.tube([(cos(a)*r*.6,.28,sin(a)*r*.6,r*.5),(cos(a)*r*1.9,.08,sin(a)*r*1.9,r*.34),(cos(a)*r*3,-.03,sin(a)*r*3,r*.1)],7)
    m.add('root',s,lambda p,n:mix(color[0],color[1],clamp(.45+.5*nz((p.x*5,p.y*.8,p.z*5),2.2,seed)+.25*n.y)),fuse=.045,smooth=2,tris=700,kind='stone')
def gear(s,p,r,t,teeth,rot=(0,0,0),hole=.35,tooth=.16):
    out=[]
    for j in range(teeth):
        for u,k in((-.32,1),(-.2,1+tooth),(.2,1+tooth),(.32,1)): a=tau*(j+u)/teeth; out.append((r*k*cos(a),r*k*sin(a)))
    s.plate(out,t,p,rot)
def book(m,p,size,rot,color,seed=0):
    w,h,d=size; q=turn(rot)
    def at(x,y,z): v=Matrix.Translation(p)@q@Vector((x,y,z)); return tuple(v)
    c=Sketch(); c.box(at(0,h/2-.03*1,0),(w,.05,d),rot); c.box(at(0,-h/2+.03,0),(w,.05,d),rot); c.box(at(-w/2+.03,0,0),(.06,h,d),rot)
    m.add('root',c,lambda a,n:mix(color,'2a1830',.12+.2*nz((a.x,a.y,a.z),3,seed)),bevel=.015,kind='cloth')
    g=Sketch(); g.box(at(.02,0,0),(w-.12,h-.1,d-.1),rot); m.add('root',g,lambda a,n:mix('f6e6c4','cfae86',.5+.5*sin(a.y*150)),kind='paper')
    r=Sketch(); r.box(at(-w/2+.01,0,d*.3),(.05,h*1.02,.05),rot); r.box(at(-w/2+.01,0,-d*.3),(.05,h*1.02,.05),rot); m.add('root',r,'ffd27a')
def dial(m,p,r,rot,hands=(.0,.25),rim=.09,face='fff3d8'):
    q=turn(rot); at=lambda x,y,z:tuple(Matrix.Translation(p)@q@Vector((x,y,z)))
    f=Sketch(); f.cone(p,r*.14,r,r,(rot[0]+pi/2,rot[1],rot[2]) if rot[0]==0 and rot[2]==0 else rot,seg=40)
    # Faces look along local +Z.
    f.bm.clear(); f.plate([(r*cos(tau*k/40),r*sin(tau*k/40)) for k in range(40)],r*.12,p,rot); m.add('root',f,lambda a,n:face,ao=.4,kind='gloss',glow=.12)
    t=Sketch()
    for k in range(40): pass
    ring=Sketch(); mm=TO@Matrix.Translation(p)@q@Matrix.Rotation(pi/2,4,'X')
    before=len(ring.bm.verts); ring.torus((0,0,0),r,r*rim,seg=40,sides=8); inv=mm@TO.inverted(); ring.bm.verts.ensure_lookup_table()
    for v in ring.bm.verts: v.co=inv@v.co
    m.add('root',ring,gilt())
    for j in range(12):
        a=tau*j/12; l=r*(.2 if j%3==0 else .1); t.plate([(-r*.025,-l/2),(r*.025,-l/2),(r*.025,l/2),(-r*.025,l/2)],r*.03,at(sin(a)*r*.8,cos(a)*r*.8,r*.075),(rot[0],rot[1],rot[2]) if rot[0] else rot)
    m.add('root',t,'3b2348',ao=0)
    hnd=Sketch()
    for turnv,l,w in((hands[0],.5,.06),(hands[1],.72,.04)):
        a=turnv*tau; d=(sin(a),cos(a)); s_=(cos(a),-sin(a)); pts=[(-d[0]*.1*r-s_[0]*w*r,-d[1]*.1*r-s_[1]*w*r),(-d[0]*.1*r+s_[0]*w*r,-d[1]*.1*r+s_[1]*w*r),(d[0]*l*r,d[1]*l*r)]
        hnd.plate(pts,r*.03,at(0,0,r*.1),rot)
    m.add('root',hnd,'3b2348',ao=0)
def rocks(m,seed,n=5,spread=.6,size=.4):
    rr=random.Random(seed); s=Sketch()
    for i in range(n):
        a=rr.random()*tau; d=spread*rr.random(); z=size*(.5+rr.random()); s.ball((cos(a)*d,z*.25,sin(a)*d),(z*1.3,z,z*1.1),(rr.random(),rr.random()*6,0),seg=9)
    m.add('root',s,lambda p,n:mix(L['rock2'],L['rock'],clamp(.4+.6*n.y)),flat=True,kind='stone')
def flowers(m,seed,cols,n=9,spread=.55):
    rr=random.Random(seed); st=Sketch(); pet=[Sketch() for _ in cols]; c=Sketch()
    for i in range(n):
        a=rr.random()*tau; d=spread*math.sqrt(rr.random()); h=.25+.35*rr.random(); x,z=cos(a)*d,sin(a)*d; st.tube([(x,0,z,.018),(x*1.15,h,z*1.15,.012)],5)
        k=pet[i%len(cols)]; x*=1.15; z*=1.15
        for j in range(5): b=tau*j/5+i; k.ball((x+.075*cos(b),h+.02,z+.075*sin(b)),(.11,.04,.08),(0,-b,.3),seg=8)
        c.ball((x,h+.035,z),.07,seg=8)
        for sgn in(-1,1): st.ball((x+.07*sgn,h*.4,z),(.15,.03,.07),(0,rr.random()*3,.5*sgn),seg=6)
    m.add('root',st,lambda p,n:mix(L['turf2'],L['leaf'][0],.6),ao=.3,kind='leaf')
    for k,col in zip(pet,cols): m.add('root',k,lambda p,n,col=col:mix(col,'fff6e8',.3*clamp(n.y)),ao=.3,kind='leaf')
    m.add('root',c,'ffd46a',ao=0,glow=.2)

# ---- Six in the morning: an enormous breakfast -----------------------------
@piece('0','Decor0')
def blossom():
    m=solo('Decor0'); trunk(m,1.7,.17,('6b4350','b98573'),.22,2); canopy(m,0,[(0,2.3,0,1.5),(.62,2.05,.2,1.0),(-.6,2.15,-.1,1.1),(.1,2.0,.62,1.0),(-.1,2.85,-.1,1.0),(.2,2.1,-.6,.9)],3,'e07f9c','ffd3d2'); flowers(m,2,['ffe3ea','ffb3c4'],6,.8); return m
@piece('0','Decor1')
def teacup():
    m=solo('Decor1','gloss'); s=Sketch(); s.lathe([(.02,.05),(.55,.04),(.95,.13),(1.0,.18),(.92,.17),(.55,.09),(.05,.09)],seg=48); s.lathe([(.32,.1),(.36,.16),(.52,.3),(.72,.62),(.8,1.05),(.84,1.12),(.78,1.12),(.7,.8),(.5,.4),(.02,.32)],seg=48)
    s.tube([(.72+.0,.92,0,.055),(.98,1.0,0,.055),(1.14,.82,0,.055),(1.08,.58,0,.055),(.82,.45,0,.05),(.62,.46,0,.05)],10)
    m.add('root',s,lambda p,n:mix('f7e3da','fffaf2',.5+.5*n.y),ao=.8)
    g=Sketch(); g.torus((0,1.12,0),.81,.028,seg=48); g.torus((0,.175,0),.97,.022,seg=48); m.add('root',g,gilt())
    d=Sketch()
    for j in range(9): a=tau*j/9; d.ball((cos(a)*.735,.78,sin(a)*.735),(.05,.17,.17),(0,-a,0),seg=10); d.ball((cos(a+.35)*.6,.5,sin(a+.35)*.6),(.05,.08,.08),(0,-a-.35,0),seg=8)
    m.add('root',d,'ff8f86',ao=.3); t=Sketch(); t.cone((0,.98,0),.03,.74,.74,seg=40); m.add('root',t,lambda p,n:mix('8a4a2e','c98350',.4+.6*nz((p.x,0,p.z),3)),kind='gloss',ao=.3)
    f=Sketch(); f.ball((.2,1.03,.15),(.3,.05,.3),seg=12); f.ball((-.25,1.03,-.1),(.2,.04,.2),seg=12); m.add('root',f,'fff0dc',ao=0)
    p=Sketch(); p.tube([(.35,1.0,-.3,.035),(.75,1.45,-.75,.03),(.85,1.55,-.86,.05)],8); m.add('root',p,'f1c069'); return m
@piece('0','Decor2')
def toast():
    m=solo('Decor2'); 
    out=[(-.52,0),(.52,0),(.52,.62),(.6,.78),(.56,.95),(.38,1.05),(0,1.08),(-.38,1.05),(-.56,.95),(-.6,.78),(-.52,.62)]
    for i,(z,t) in enumerate([(-.42,.05),(0,-.03),(.44,.1)]):
        s=Sketch(); s.plate(out,.2,(0,.14,z),(t,0,0)); m.add('root',s,'a8622f',bevel=.05,kind='cloth')
        c=Sketch(); c.plate([(x*.86,.05+y*.88) for x,y in out],.23,(0,.14,z),(t,0,0)); m.add('root',c,lambda p,n:mix('eeb56b','ffdf9e',.5+.9*nz((p.x,p.y,p.z),5)),bevel=.02,kind='cloth')
    r=Sketch(); 
    for z in(-.62,-.2,.22,.66): r.tube([(-.62,.08,z,.03),(-.62,.95,z,.03),(0,1.02,z,.03),(.62,.95,z,.03),(.62,.08,z,.03)],7)
    for x in(-.62,.62): r.tube([(x,.08,-.7,.035),(x,.08,.75,.035)],7); [r.ball((x,.05,z),.12,seg=10) for z in(-.7,.75)]
    m.add('root',r,gilt()); b=Sketch(); b.box((.1,1.12,.44),(.42,.12,.26),(.1,.2,.05)); m.add('root',b,'fff0a0',bevel=.04,kind='gloss'); return m
@piece('0','Decor3')
def dewflower():
    m=solo('Decor3'); rocks(m,7,4,.6,.34); flowers(m,5,['ff9d8a','ffe08a','fff3f0'],14,.75)
    g=Sketch(); g.ball((.3,.85,-.2),.34,seg=20); g.ball((-.35,.6,.25),.24,seg=16); m.add('root',g,'bdefff',kind='gloss',glow=.25,ao=0)
    s=Sketch(); s.tube([(.3,0,-.2,.03),(.36,.4,-.25,.03),(.3,.72,-.2,.05)],6); s.tube([(-.35,0,.25,.025),(-.3,.3,.3,.02),(-.35,.5,.25,.04)],6); m.add('root',s,'5fb487',kind='leaf'); return m
@piece('0','Far0')
def teapot():
    m=solo('Far0','gloss'); s=Sketch(); s.lathe([(1.2,0),(1.3,.12),(1.7,.6),(2.15,1.5),(2.1,2.4),(1.5,3.15),(1.1,3.35),(1.0,3.3)],seg=56); m.add('root',s,lambda p,n:mix('d9707a','ffb3a6',clamp(p.y/3.6+.15*n.y)),ao=.8)
    l=Sketch(); l.lathe([(0,3.95),(.12,3.93),(.6,3.75),(1.1,3.42),(1.16,3.32),(0,3.32)],seg=48); l.ball((0,4.12,0),.44,seg=20); m.add('root',l,'ffd9c4')
    h=Sketch(); h.tube([(-1.75,2.6,0,.17),(-2.7,2.85,0,.17),(-3.15,2.1,0,.17),(-2.8,1.2,0,.17),(-1.95,.95,0,.17)],12); h.tube([(1.8,1.0,0,.42),(2.6,1.5,0,.3),(3.0,2.5,0,.22),(3.4,3.0,0,.2)],14); m.add('root',h,'ffd9c4',sub=1)
    g=Sketch(); 
    for y,r in((.12,1.32),(3.32,1.16),(1.5,2.17)): g.torus((0,y,0),r,.06,seg=56)
    m.add('root',g,gilt()); d=Sketch()
    for j in range(10): a=tau*j/10; d.ball((cos(a)*2.1,2.05,sin(a)*2.1),(.12,.5,.5),(0,-a,0),seg=12)
    m.add('root',d,'fff0e4',ao=.2)
    # A house lives in it: door, windows, chimney.
    w=Sketch(); 
    for x in(-.62,.62): w.ball((x,1.95,2.02),(.46,.6,.24),seg=16)
    m.add('root',w,'ffe08a',glow=.8,ao=0); q=Sketch(); q.ball((0,.75,1.95),(.8,1.5,.3),seg=20); m.add('root',q,'7a4458')
    st=Sketch(); st.ball((3.55,3.6,0),.6,seg=14); st.ball((3.85,4.3,.1),.85,seg=14); st.ball((3.6,5.2,0),1.1,seg=14); m.add('root',st,'fff4ee',fuse=.12,smooth=4,tris=700,glow=.35,ao=.2); return m
@piece('0','Far1')
def eggs():
    m=solo('Far1','gloss'); s=Sketch(); s.lathe([(.7,0),(.95,.1),(.6,.5),(.55,.9),(1.1,1.5),(1.35,2.2),(1.25,2.25),(1.0,1.7),(.0,1.5)],seg=40); m.add('root',s,'8fb7e8'); e=Sketch(); e.lathe([(0,1.5),(.9,1.7),(1.2,2.4),(1.12,3.1),(.95,3.45)],seg=48,wave=lambda a,y:1); m.add('root',e,lambda p,n:mix('f7d9bd','fff3e2',.5+.5*n.y),ao=.5)
    y=Sketch(); y.ball((0,3.42,0),(1.8,.62,1.8),seg=24); m.add('root',y,'ffb02e'); w=Sketch(); w.lathe([(.93,3.45),(1.02,3.62),(.8,3.52)],seg=22,wave=lambda a,y:1+.06*sin(a*7)); m.add('root',w,'fffaf0')
    sp=Sketch(); sp.tube([(1.5,.2,.8,.09),(1.9,2.4,.6,.07),(2.1,3.4,.5,.09)],8); sp.ball((2.2,3.95,.45),(.8,1.1,.2),(0,0,-.2),seg=18); m.add('root',sp,'f1c069'); return m
@piece('0','Far2')
def toasthill():
    m=solo('Far2'); out=[(-1.7,0),(1.7,0),(1.7,2.0),(1.95,2.5),(1.8,3.1),(1.2,3.45),(0,3.55),(-1.2,3.45),(-1.8,3.1),(-1.95,2.5),(-1.7,2.0)]
    s=Sketch(); s.plate(out,.7,(0,0,0),(-.12,.2,.06)); m.add('root',s,'b06a35',bevel=.14); c=Sketch(); c.plate([(x*.86,.18+y*.88) for x,y in out],.8,(0,0,0),(-.12,.2,.06)); m.add('root',c,lambda p,n:mix('f0bb72','ffe3a6',.5+.9*nz((p.x,p.y,p.z),2)),bevel=.06)
    j=Sketch(); j.ball((0,2.2,.55),(2.2,2.0,.4),seg=20); j.ball((-.6,1.1,.6),(.7,1.3,.35),seg=16); j.ball((.7,1.3,.55),(.5,1.0,.35),seg=16); m.add('root',j,'e0455e',fuse=.09,smooth=4,tris=900,kind='gloss'); return m

# ---- Noon: an orchard of machinery -----------------------------------------
@piece('1','Decor0')
def orange():
    m=solo('Decor0'); trunk(m,1.6,.18,('6a4030','b07a48'),.2,5); canopy(m,0,[(0,2.2,0,1.6),(.7,2.0,.1,1.0),(-.65,2.05,.2,1.05),(0,2.0,-.65,1.0),(.1,2.75,.1,1.1)],6,'5f8f2f','c6dc58')
    f=Sketch(); 
    for i in range(9): a=i*2.4; r=.92+.1*(i%2); f.ball((cos(a)*r,1.85+.13*(i%5),sin(a)*r),.27,seg=14)
    m.add('root',f,lambda p,n:mix('e9791c','ffbe45',.5+.5*n.y),kind='gloss',ao=.4); return m
@piece('1','Decor1')
def cogs():
    m=solo('Decor1','metal'); a=Sketch(); gear(a,(0,1.0,0),.8,.2,14,(0,.3,0)); a2=Sketch(); gear(a2,(.95,1.95,.12),.5,.18,10,(0,.3,.2)); b=Sketch(); b.torus((0,1.0,0),.0001,.0001)
    m.add('root',a,gilt('8a4b2a','f2a860'),bevel=.02); m.add('root',a2,gilt(),bevel=.02); h=Sketch()
    for p,r in(((0,1.0,0),.3),((.95,1.95,.12),.18)): h.ball(p,(r*2,r*2,.45),(0,.3,0),seg=18)
    m.add('root',h,'a83f35',kind='gloss'); s=Sketch(); s.tube([(0,0,-.12,.13),(0,1.0,-.12,.09)],10); s.tube([(.5,0,-.1,.1),(.9,1.95,0,.07)],10); s.box((.3,.08,-.1),(1.7,.16,.7)); m.add('root',s,'7a4a52',bevel=.03,kind='matte'); return m
@piece('1','Decor2')
def sundial():
    m=solo('Decor2','stone'); s=Sketch(); s.lathe([(.62,0),(.62,.12),(.46,.2),(.34,.34),(.28,.7),(.4,.86),(.82,.95),(.86,1.02),(.8,1.08),(0,1.08)],seg=24); m.add('root',s,lambda p,n:mix('b98b62','f6e2b6',clamp(p.y)),bevel=.01)
    g=Sketch(); g.plate([(-.5,0),(.42,0),(-.42,.62)],.05,(.05,1.08,0),(0,.6,0)); g.torus((0,1.09,0),.7,.03,seg=36); m.add('root',g,gilt())
    t=Sketch(); 
    for j in range(12): a=tau*j/12; t.box((cos(a)*.56,1.09,sin(a)*.56),(.16,.03,.05),(0,-a,0))
    m.add('root',t,'7a3f2f',ao=0); flowers(m,8,['ffd23e','ff8a3a'],8,.95); return m
@piece('1','Decor3')
def boiler():
    m=solo('Decor3','metal'); s=Sketch(); s.lathe([(.5,.1),(.58,.2),(.58,1.25),(.42,1.55),(.16,1.68),(.14,2.0),(.24,2.08),(0,2.08)],seg=32); m.add('root',s,gilt('8d3f2c','e88b58')); g=Sketch()
    for y in(.3,1.2): g.torus((0,y,0),.59,.045,seg=36)
    g.tube([(.55,.7,0,.09),(1.0,.72,0,.09),(1.05,.4,0,.09),(1.05,0,0,.1)],10); g.torus((0,.8,.62),.24,.04,(pi/2,0,0),seg=24); m.add('root',g,gilt()); f=Sketch(); f.ball((0,.8,.58),(.44,.44,.1),seg=18); m.add('root',f,'fff6de',glow=.2,kind='gloss'); n=Sketch(); n.box((.05,.85,.65),(.03,.2,.02),(0,0,-.7)); m.add('root',n,'c02a3a',ao=0); b=Sketch(); b.box((0,.06,0),(1.4,.14,1.2)); m.add('root',b,'5a3646',bevel=.03,kind='matte'); return m
@piece('1','Far0')
def bigcog():
    m=solo('Far0','metal'); a=Sketch(); out=[]; T=20; r=3.0
    gear(a,(0,3.4,0),r,.5,T,(0,.0,0),tooth=.13); m.add('root',a,gilt('8a4b2a','eba765'),bevel=.05); 
    s=Sketch(); s.plate([(2.45*cos(tau*k/40),2.45*sin(tau*k/40)) for k in range(40)],.62,(0,3.4,0)); m.add('root',s,'b7522f',kind='matte'); sp=Sketch()
    for k in range(6): sp.box((1.25*cos(tau*k/6),3.4+1.25*sin(tau*k/6),0),(2.3,.34,.74),(0,0,tau*k/6)); 
    sp.ball((0,3.4,0),(1.3,1.3,1.2),seg=24); m.add('root',sp,gilt(),bevel=.04); st=Sketch(); st.box((-.0,1.2,-.6),(.7,3.6,.5)); st.box((0,.25,-.4),(4,.5,2)); m.add('root',st,'6b4152',bevel=.06,kind='matte'); return m
@piece('1','Far1')
def suntower():
    m=solo('Far1','stone'); s=Sketch(); s.lathe([(1.5,0),(1.45,.5),(1.05,.8),(.9,3.6),(1.2,3.9),(1.25,4.2),(.95,4.3)],seg=24); m.add('root',s,lambda p,n:mix('b5774a','f7dfa6',clamp(p.y/5+.2*nz((p.x,p.y,p.z),1.5)))); r=Sketch(); r.cone((0,5.0,0),1.6,1.35,.05,seg=24); m.add('root',r,lambda p,n:mix('b43c2e','f2714a',.5+.5*n.y),kind='matte'); dial(m,(0,3.0,.98),.72,(0,0,0),(0,.0)); dial(m,(0,3.0,-.98),.72,(0,pi,0),(0,.0)); w=Sketch(); w.ball((0,1.4,1.0),(.7,1.3,.3),seg=16); m.add('root',w,'5a3340',kind='matte'); g=Sketch(); g.ball((0,5.95,0),.35,seg=14)
    for j in range(8): a=tau*j/8; g.cone((cos(a)*.42,5.95+sin(a)*.42,0),.35,.07,0,(0,0,a-pi/2),seg=6)
    m.add('root',g,gilt()); return m
@piece('1','Far2')
def grove():
    m=solo('Far2')
    for (x,z,s,k) in((-1.4,0,1.2,1),(1.3,.4,1.0,2),(.1,-1.1,1.4,3)):
        t=Sketch(); t.tube([(x,0,z,.22*s),(x+.1,1.6*s,z,.15*s)],9); m.add('root',t,'8c5a40',kind='stone'); canopy(m,0,[(x,2.2*s,z,1.6*s),(x+.6*s,1.9*s,z+.2,1.1*s),(x-.6*s,1.95*s,z,1.1*s),(x,2.8*s,z,1.0*s)],k+10,'6a982f','cfe05a',.13,900)
    return m

# ---- Half past three: a library that dozed off -------------------------------
@piece('2','Decor0')
def bookpile():
    m=solo('Decor0'); y=0; rr=random.Random(3)
    for k in range(6):
        h=.24+.08*rr.random(); book(m,(.05*rr.random(),y+h/2,.05*rr.random()),(1.3-.09*k,h,1.0-.04*k),(0,rr.random()*1.0-.5+(.8 if k%2 else 0),0),BOOKS[k%5],k); y+=h
    s=Sketch(); s.lathe([(.16,y),(.2,y+.03),(.13,y+.08),(.13,y+.42),(0,y+.44)],(.1,0,.05),seg=14); m.add('root',s,'fff0d6'); f=Sketch(); f.ball((.1,y+.58,.05),(.11,.24,.11),seg=10); m.add('root',f,'ffc65a',glow=1,ao=0); return m
@piece('2','Decor1')
def lamp_():
    m=solo('Decor1','metal'); s=Sketch(); s.lathe([(.42,0),(.4,.08),(.12,.14),(.06,.3),(.05,1.0),(.09,1.06),(.05,1.12),(.05,1.95),(0,1.95)],seg=20); m.add('root',s,gilt()); sh=Sketch(); sh.lathe([(.32,2.55),(.62,1.92),(.6,1.9),(.3,2.52)],seg=32,wave=lambda a,y:1+.025*sin(a*16)); m.add('root',sh,lambda p,n:mix('ffb35e','fff0b8',clamp((2.5-p.y)*1.5)),glow=.62,kind='cloth',ao=.2); t=Sketch(); 
    for j in range(20): a=tau*j/20; t.tube([(cos(a)*.61,1.9,sin(a)*.61,.014),(cos(a)*.62,1.78,sin(a)*.62,.02)],4)
    m.add('root',t,'d9566b',kind='cloth',ao=0); c=Sketch(); c.tube([(.2,1.95,0,.008),(.22,1.6,0,.008)],4); c.ball((.22,1.57,0),.05,seg=8); m.add('root',c,'ffd27a'); return m
@piece('2','Decor2')
def armchair():
    m=solo('Decor2','cloth'); s=Sketch(); s.ball((0,.45,.05),(1.35,.5,1.2)); s.ball((0,1.0,-.48),(1.35,1.5,.5),(-.14,0,0)); s.ball((0,1.62,-.58),(1.0,.5,.42)); 
    for x in(-.66,.66): s.limb([(x,.35,-.4,.2),(x,.72,-.3,.2),(x,.72,.45,.21),(x,.3,.5,.18)])
    m.add('root',s,lambda p,n:mix('57397a','9a76bd',clamp(.5+.5*n.y)),fuse=.05,smooth=5,tris=2600); c=Sketch(); c.ball((0,.72,.12),(1.0,.3,1.0)); m.add('root',c,'b08bd0',sub=0)
    b=Sketch(); b.ball((.32,.86,.3),(.95,.24,.95),(0,.3,.12)); b.ball((.62,.7,.62),(.55,.7,.4)); m.add('root',b,lambda p,n:mix('d8803f','ffd98f',1 if (p.x*3+p.z*3)%1>.5 else .2),fuse=.05,smooth=3,tris=900); d=Sketch(); 
    for i in range(3): 
        for j in range(3): d.ball((-.34+.34*i,.85+.3*j,-.235-.045*j),.06,seg=8)
    m.add('root',d,'ffd27a'); f=Sketch(); 
    for x in(-.5,.5): 
        for z in(-.4,.5): f.cone((x,.08,z),.18,.05,.08,seg=10)
    m.add('root',f,'5a3a30'); return m
@piece('2','Decor3')
def cat():
    m=solo('Decor3','cloth'); book(m,(0,.17,0),(1.5,.32,1.15),(0,.3,0),BOOKS[1],1); book(m,(.05,.47,0),(1.3,.28,1.0),(0,-.1,0),BOOKS[0],2); s=Sketch(); s.ball((0,.86,0),(1.05,.6,.8)); s.ball((.42,.86,.22),(.5,.44,.44)); s.limb([(-.42,.76,.1,.11),(-.2,.72,.4,.1),(.2,.7,.48,.09),(.36,.7,.46,.08)]); 
    for x in(.3,.52): s.cone((x,1.1,.2),.2,.09,.01,seg=8)
    m.add('root',s,lambda p,n:mix('c9743a','ffc27e',clamp(.45+.6*n.y+(.35 if (p.x*5)%1<.3 else 0))),fuse=.032,smooth=5,tris=2600); e=Sketch(); 
    for x in(.33,.51): e.tube([(x-.05,.88,.43,.012),(x,.865,.445,.014),(x+.05,.88,.43,.012)],5)
    m.add('root',e,'3b2030',ao=0); n=Sketch(); n.ball((.42,.83,.455),(.05,.035,.03),seg=8); m.add('root',n,'e0707f',ao=0); return m
@piece('2','Far0')
def openbook():
    m=solo('Far0','paper'); s=Sketch(); 
    for sgn in(-1,1):
        N=12; g=[]
        for i in range(N+1):
            u=i/N; x=sgn*(.05+3.1*u); y=.5+.55*sin(u*pi*.95)**.8+.15*u; g.append((x,y))
        a=[[s.bm.verts.new(V((x,y,z))) for x,y in g] for z in(-2.1,2.1)]; b=[[s.bm.verts.new(V((x,.15,z))) for x,y in g] for z in(-2.1,2.1)]
        for i in range(N): s.bm.faces.new((a[0][i],a[1][i],a[1][i+1],a[0][i+1])); s.bm.faces.new((a[1][i],b[1][i],b[1][i+1],a[1][i+1])); s.bm.faces.new((a[0][i],a[0][i+1],b[0][i+1],b[0][i]))
        s.bm.faces.new((a[0][N],a[1][N],b[1][N],b[0][N]))
    m.add('root',s,lambda p,n:mix('fff3d6','e2c69a',(.6 if n.y<.3 and (p.y*16)%1<.4 else .05+.1*(abs(p.x)<.2)))); c=Sketch(); c.box((0,.07,0),(6.8,.16,4.6)); m.add('root',c,BOOKS[0],bevel=.05,kind='cloth')
    t=Sketch(); 
    for sgn in(-1,1):
        for l in range(8):
            u=.5; 
            for w in range(5):
                x=sgn*(.55+.48*w); uu=(abs(x)-.05)/3.1; y=.52+.55*sin(uu*pi*.95)**.8+.15*uu; t.box((x,y+.012,-1.6+.44*l),(.4,.02,.1),(0,0,sgn*(.25-.6*uu)))
    m.add('root',t,'8a6a5a',ao=0); r=Sketch(); r.box((0,.35,2.4),(.3,.04,1.0),(.5,0,0)); m.add('root',r,'d9566b',kind='cloth'); return m
@piece('2','Far1')
def booktower():
    m=solo('Far1'); y=0; rr=random.Random(9)
    for k in range(7):
        h=.6+.2*rr.random(); book(m,(0,y+h/2,0),(3.0-.22*k,h,2.2-.12*k),(0,rr.random()*.9-.45,0),BOOKS[(k*2+1)%5],k); y+=h
    w=Sketch(); 
    for k,(a,b) in enumerate([(-.5,1.0),(.5,2.4),(-.3,3.6)]): w.ball((a,b,1.18-.05*k),(.34,.46,.3),seg=12)
    m.add('root',w,'ffd98a',glow=.9,ao=0); r=Sketch(); r.cone((0,y+.5,0),1.1,1.2,.0,seg=4); m.add('root',r,'8a4f3a'); return m
@piece('2','Far2')
def nightcap():
    m=solo('Far2','cloth'); s=Sketch(); s.ball((0,.9,0),(4.2,1.6,2.8)); s.ball((-1.4,1.5,0),(1.5,.9,2.2)); m.add('root',s,'f3e7d2',fuse=.14,smooth=4,tris=900); q=Sketch(); q.ball((.7,1.2,0),(3.2,1.5,3.0)); 
    m.add('root',q,lambda p,n:mix('4f6fa8','8fb0dd',1 if (int(p.x*1.3+20)+int(p.z*1.3+20))%2 else 0),fuse=.13,smooth=3,tris=1300); f=Sketch(); 
    for x,h in((-2.2,2.6),(2.3,1.7)): 
        f.box((x,h/2,0),(.25,h,3.0)); [f.ball((x,h+.2,z),.45,seg=14) for z in(-1.4,1.4)]
    m.add('root',f,'9a5a3a',bevel=.05,kind='matte'); return m

# ---- The five o'clock storm: everyone's luggage --------------------------------
@piece('3','Decor0')
def umbrella():
    m=solo('Decor0','cloth'); s=Sketch(); N=8; rows=[]
    for i in range(7):
        u=i/6; rows.append([s.bm.verts.new(V((1.15*sin(u*1.35)*cos(tau*j/32)*(1-.055*(abs(((j/4)%1)-.5)<.01)*0),1.55+.75*cos(u*1.35)-.09*u**4*(1-abs(sin(tau*j/32*4))),1.15*sin(u*1.35)*sin(tau*j/32)))) for j in range(32)])
    for a,b in zip(rows,rows[1:]):
        for j in range(32): s.bm.faces.new((a[j],a[(j+1)%32],b[(j+1)%32],b[j]))
    m.add('root',s,lambda p,n:mix('e0566c','ffd98a',1 if int((math.atan2(p.z,p.x)/tau+1)*8)%2 else 0),ao=.5); h=Sketch(); h.tube([(0,0,0,.035),(0,2.45,0,.035)],8); h.tube([(0,2.45,0,.035),(0,2.6,0,.012)],8); m.add('root',h,gilt()); rocks(m,3,4,.35,.3); return m
@piece('3','Decor1')
def luggage():
    m=solo('Decor1','cloth')
    for k,(y,s,c,r) in enumerate([(.3,(1.35,.56,.75),'b8693f',.2),(.83,(1.1,.48,.62),'4f7f9a',-.25),(1.27,(.8,.38,.5),'d9566b',.35)]):
        b=Sketch(); b.box((0,y,0),s,(0,r,0)); m.add('root',b,lambda p,n,c=c:mix(c,'2a1a30',.1+.2*nz((p.x,p.y,p.z),4)),bevel=.07)
        t=Sketch(); 
        for x in(-.3,.3): t.box((x*s[0]*cos(r),y,-x*s[0]*sin(r)),(.1,s[1]+.03,s[2]+.03),(0,r,0))
        m.add('root',t,'f0cf9a',bevel=.015); h=Sketch(); q=(sin(r)*(s[2]/2+.03),y,cos(r)*(s[2]/2+.03)); h.tube([(q[0]-.14*cos(r),y+.03,q[2]+.14*sin(r),.03),(q[0]-.1*cos(r)+.08*sin(r),y+.05,q[2]+.1*sin(r)+.08*cos(r),.03),(q[0]+.1*cos(r)+.08*sin(r),y+.05,q[2]-.1*sin(r)+.08*cos(r),.03),(q[0]+.14*cos(r),y+.03,q[2]-.14*sin(r),.03)],7); m.add('root',h,gilt())
    l=Sketch(); l.plate([(-.13,-.09),(.13,-.09),(.13,.09),(-.13,.09)],.02,(.25,.36,.42),(0,.2,.2)); m.add('root',l,'fff3d6',kind='paper'); return m
@piece('3','Decor2')
def lamppost():
    m=solo('Decor2','metal'); s=Sketch(); s.lathe([(.3,0),(.3,.12),(.18,.2),(.12,.5),(.075,.7),(.065,2.1),(.12,2.18),(.06,2.26),(0,2.26)],seg=16); s.tube([(-.32,2.1,0,.03),(.32,2.1,0,.03)],7); m.add('root',s,gilt('262b52','6876ad')); g=Sketch(); g.lathe([(.12,2.28),(.27,2.72),(.2,2.86),(0,2.86)],seg=6); m.add('root',g,'fff0a0',glow=1,ao=0,flat=True); r=Sketch(); r.lathe([(.34,2.8),(.22,2.98),(.06,3.1),(.05,3.2),(0,3.22)],seg=6); 
    for j in range(6): a=tau*j/6; r.tube([(cos(a)*.13,2.28,sin(a)*.13,.02),(cos(a)*.28,2.74,sin(a)*.28,.02)],5)
    m.add('root',r,gilt('262b52','6876ad')); return m
@piece('3','Decor3')
def signpost():
    m=solo('Decor3'); s=Sketch(); s.tube([(0,0,0,.09),(.05,1.2,0,.08),(-.03,2.4,0,.07)],10); m.add('root',s,'7a5a52',kind='stone')
    for k,(y,r,c) in enumerate([(2.1,.3,'ffb347'),(1.65,-2.6,'7fd0e0'),(1.2,.9,'e8667a')]):
        b=Sketch(); b.plate([(-.15,-.17),(.75,-.17),(.98,0),(.75,.17),(-.15,.17)],.09,(0,y,0),(0,r,.08-.07*k)); m.add('root',b,c,bevel=.02); t=Sketch(); t.plate([(.05,-.03),(.62,-.03),(.62,.03),(.05,.03)],.12,(0,y,0),(0,r,.08-.07*k)); m.add('root',t,'33284f',ao=0)
    rocks(m,9,5,.4,.32); return m
@piece('3','Far0')
def station():
    m=solo('Far0'); s=Sketch(); s.box((0,1.2,0),(4.4,2.4,2.4)); m.add('root',s,lambda p,n:mix('6d5a7e','c49a94',clamp(p.y/2.6+.3*nz((p.x,p.y,p.z),2))),bevel=.06,kind='stone'); r=Sketch(); r.plate([(-2.6,0),(2.6,0),(1.5,1.1),(-1.5,1.1)],2.8,(0,2.4,0)); m.add('root',r,'3f4a80',bevel=.06); t=Sketch(); t.box((0,3.6,.4),(1.4,3.0,1.4)); m.add('root',t,'a57f8c',bevel=.06,kind='stone'); c=Sketch(); c.cone((0,5.8,.4),1.5,1.15,0,(0,pi/4,0),seg=4); m.add('root',c,'3f4a80'); dial(m,(0,4.3,1.14),.52,(0,0,0),(.42,0)); w=Sketch(); 
    for x in(-1.5,-.5,.5,1.5): w.ball((x,1.1,1.2),(.6,1.1,.12),seg=14)
    m.add('root',w,'ffe28a',glow=.9,ao=0); return m
@piece('3','Far1')
def balloon():
    m=solo('Far1','cloth'); s=Sketch(); s.lathe([(0,7.6),(1.0,7.4),(1.9,6.6),(2.2,5.5),(1.8,4.2),(1.0,3.1),(.5,2.6),(.4,2.6)],seg=40,wave=lambda a,y:1+.03*abs(sin(a*5))); m.add('root',s,lambda p,n:mix(['e8667a','ffd98a','7fd0e0'][int((math.atan2(p.z,p.x)/tau+1)*10)%3],'fff',0) if False else rgb(['e8667a','ffd98a','5fb0d0'][int((math.atan2(p.z,p.x)/tau+1)*9)%3])); b=Sketch(); b.lathe([(.45,.5),(.6,1.3),(.66,1.35),(.55,1.25),(.4,.6)],seg=20); m.add('root',b,lambda p,n:mix('8a5a38','d9a467',.5+.5*sin(p.y*40)*sin(math.atan2(p.z,p.x)*20))); r=Sketch(); 
    for j in range(6): a=tau*j/6; r.tube([(cos(a)*.6,1.3,sin(a)*.6,.03),(cos(a)*.48,2.7,sin(a)*.48,.03)],5)
    m.add('root',r,'5a4668'); return m
@piece('3','Far2')
def mast():
    m=solo('Far2','metal'); s=Sketch(); 
    for a in range(4): t=tau*a/4+pi/4; s.tube([(cos(t)*1.1,0,sin(t)*1.1,.12),(cos(t)*.25,5,sin(t)*.25,.08)],7)
    for k in range(5): 
        y=.8+k*.95; w=1.1-.17*y
        for a in range(4): t=tau*a/4+pi/4; u=t+pi/2; s.tube([(cos(t)*w,y,sin(t)*w,.05),(cos(u)*w,y,sin(u)*w,.05)],5)
    m.add('root',s,gilt('2c3160','7f8fc8')); g=Sketch(); g.ball((0,5.5,0),.7,seg=18); m.add('root',g,'fff2a0',glow=1,ao=0); c=Sketch(); c.torus((0,5.5,0),.55,.05); c.tube([(0,5.8,0,.05),(0,7,0,.01)],6); m.add('root',c,gilt()); return m

# ---- One minute to midnight: an observatory for the last light --------------------
@piece('4','Decor0')
def candles():
    m=solo('Decor0'); s=Sketch(); f=Sketch(); g=Sketch(); d=Sketch()
    for i,(x,z,h,r) in enumerate([(0,0,1.7,.2),(.42,.1,1.15,.17),(-.36,.25,1.3,.16),(.1,-.42,.9,.18),(-.2,.55,.6,.15),(.5,.5,.5,.14)]):
        s.lathe([(r*1.15,0),(r,.1),(r*.96,h),(r*.7,h-.04),(0,h-.05)],(x,0,z),seg=14); f.ball((x,h+.2,z),(.14,.32,.14),seg=10); d.tube([(x,h-.05,z,.012),(x,h+.07,z,.012)],4)
        for j in range(4): a=j*1.9+i; l=.15+.12*((i+j)%3); g.limb([(x+cos(a)*r,h-.02,z+sin(a)*r,.04),(x+cos(a)*r,h-l,z+sin(a)*r,.05)],seg=8)
    m.add('root',s,lambda p,n:mix('8f7cc4','f6ecff',clamp(p.y*.8+.1)),kind='skin'); m.add('root',g,'e9dcff',kind='skin'); m.add('root',f,'ffc65a',glow=1,ao=0); m.add('root',d,'2a1c3a'); return m
@piece('4','Decor1')
def startree():
    m=solo('Decor1'); trunk(m,1.7,.17,('2c2350','6b569e'),.3,4); canopy(m,0,[(0,2.3,0,1.5),(.7,2.1,.2,1.0),(-.65,2.2,-.1,1.05),(.05,2.05,.65,.95),(0,2.85,-.1,.95)],8,'4a3c9c','a184ea'); s=Sketch()
    for i in range(10): 
        a=i*2.4; r=.98+.12*(i%3); p=(cos(a)*r,1.8+.14*(i%7),sin(a)*r); s.plate([((.13 if k%2==0 else .055)*sin(tau*k/10),(.13 if k%2==0 else .055)*cos(tau*k/10)) for k in range(10)],.05,p,(0,pi/2-a,0))
    m.add('root',s,'fff0a0',glow=1,ao=0); return m
@piece('4','Decor2')
def telescope():
    m=solo('Decor2','metal'); s=Sketch(); 
    for j in range(3): a=tau*j/3; s.tube([(cos(a)*.6,0,sin(a)*.6,.05),(0,1.15,0,.05)],8)
    s.ball((0,1.2,0),.26,seg=14); m.add('root',s,gilt()); t=Sketch(); d=Vector((0,.62,-.78)); q=Vector((0,1.35,0)); rot=(pi/2-.67+pi,0,0)
    P=lambda k:tuple(q+d*k); t.tube([(*P(-.75),.11),(*P(-.3),.11),(*P(-.3),.15),(*P(.35),.16),(*P(.35),.2),(*P(1.0),.22)],16); m.add('root',t,gilt('2b2360','6f62b8')); g=Sketch(); 
    for k,r in((-.75,.13),(-.3,.17),(.35,.22),(1.0,.25)): g.tube([(*P(k-.03),r),(*P(k+.04),r)],16)
    m.add('root',g,gilt()); l=Sketch(); l.tube([(*P(1.03),.19),(*P(1.05),.12)],16); m.add('root',l,'bfe6ff',glow=.6,kind='gloss'); return m
@piece('4','Decor3')
def hourglass():
    m=solo('Decor3','gloss'); g=Sketch(); g.lathe([(.42,.2),(.46,.5),(.3,.85),(.07,1.02),(.3,1.2),(.46,1.55),(.42,1.85)],seg=28); m.add('root',g,lambda p,n:mix('8fa8e8','dff0ff',.5+.5*n.y),glow=.12); s=Sketch(); s.lathe([(.0,.75),(.25,.5),(.4,.22),(0,.22)],seg=20); m.add('root',s,'ffcf6b',glow=.5,kind='matte'); w=Sketch(); 
    for y in(.1,1.95): w.lathe([(.6,y-.08),(.62,y),(.6,y+.08),(0,y+.08)],seg=24); w.cone((0,y-.08,0),.02,.6,.6)
    m.add('root',w,gilt()); 
    p=Sketch(); 
    for j in range(4): a=tau*j/4+.4; p.tube([(cos(a)*.53,.1,sin(a)*.53,.045),(cos(a)*.53,1.95,sin(a)*.53,.045)],8)
    m.add('root',p,'5a3f8c',kind='matte'); return m
@piece('4','Far0')
def observatory():
    m=solo('Far0'); s=Sketch(); s.lathe([(2.3,0),(2.2,.3),(2.0,.4),(2.0,2.4),(2.25,2.6),(2.25,2.8)],seg=32); m.add('root',s,lambda p,n:mix('392e70','7f70bc',clamp(p.y/3)),kind='stone'); d=Sketch(); d.lathe([(2.1,2.8),(2.05,3.5),(1.6,4.3),(.9,4.8),(0,4.95)],seg=36); m.add('root',d,gilt('4a3d92','a99bea')); sl=Sketch(); sl.tube([(0,3.4,1.4,.42),(0,4.6,2.9,.5)],18); m.add('root',sl,gilt()); l=Sketch(); l.tube([(0,4.6,2.88,.4),(0,4.63,2.93,.1)],18); m.add('root',l,'cdeeff',glow=.9,ao=0); w=Sketch(); 
    for j in range(8): a=tau*j/8+.2; w.ball((cos(a)*2.0,1.4,sin(a)*2.0),(.2,.9,.5),(0,-a,0),seg=12)
    m.add('root',w,'ffd98a',glow=.95,ao=0); g=Sketch(); g.torus((0,2.7,0),2.27,.08,seg=48); m.add('root',g,gilt()); return m
@piece('4','Far1')
def moon():
    m=solo('Far1','stone'); s=Sketch(); out=[]; 
    for k in range(25): a=pi*.5+pi*2*.7*(k/24-.5)+pi/2; out.append((2.1*cos(a),2.9+2.1*sin(a)))
    for k in range(25): a=pi*.5-pi*2*.62*(k/24-.5)+pi/2; out.append((.75+1.72*cos(a),2.9+1.72*sin(a)))
    s.plate(out,.7,(0,0,0),(0,-.3,0)); m.add('root',s,lambda p,n:mix('d8b46a','fff2c0',.6+.8*nz((p.x,p.y,p.z),1.8)),bevel=.12,glow=.55); w=Sketch(); w.ball((-1.2,2.6,.62),(.3,.42,.1),seg=10); m.add('root',w,'ff9f5a',glow=1,ao=0); l=Sketch(); 
    for k in range(9): l.box((1.0,.2+k*.28,.2),(.5,.05,.05))
    l.tube([(.76,0,.2,.035),(.76,2.6,.2,.035)],6); l.tube([(1.24,0,.2,.035),(1.24,2.6,.2,.035)],6); m.add('root',l,'8a6a9c'); return m
@piece('4','Far2')
def candletower():
    m=solo('Far2'); s=Sketch(); s.lathe([(1.5,0),(1.2,.5),(1.15,4.2),(.9,4.1),(0,4.0)],seg=28); m.add('root',s,lambda p,n:mix('6a58ac','efe4ff',clamp(p.y/4.5)),kind='skin'); g=Sketch(); 
    for j in range(11): a=j*tau/11; l=.6+1.3*((j*5)%4)/3; g.limb([(cos(a)*1.14,4.2,sin(a)*1.14,.2),(cos(a)*1.18,4.2-l,sin(a)*1.18,.24)],seg=10)
    m.add('root',g,'f3eaff',fuse=.08,smooth=3,tris=1200,kind='skin'); f=Sketch(); f.ball((0,5.1,0),(.8,1.7,.8),seg=18); m.add('root',f,lambda p,n:mix('fff4c0','ff9a3e',clamp((p.y-4.6)*.8)),glow=1,ao=0); w=Sketch(); 
    for k in range(3): w.ball((.35*(-1)**k,1+k*.95,1.12),(.36,.55,.2),seg=12)
    m.add('root',w,'ffd98a',glow=.95,ao=0); return m

# ---- Thirteen o'clock: whatever the calendar left out ----------------------------------
@piece('5','Decor0')
def papertree():
    m=solo('Decor0','paper'); s=Sketch(); s.tube([(0,0,0,.12),(.04,1.0,0,.08)],5); m.add('root',s,'c9c2d6',flat=True); c=Sketch(); 
    for k in range(4): c.lathe([(1.05-.22*k,.75+.5*k),(.02,1.6+.5*k)],seg=16,wave=lambda a,y:1 if int(a/(tau/16)+.5)%2 else .72)
    m.add('root',c,lambda p,n:mix('b9b6d4','fffef8',clamp(.45+.6*n.x+.4*n.y)),flat=True,ao=.7); return m
@piece('5','Decor1')
def pencil():
    m=solo('Decor1','gloss'); s=Sketch(); s.cone((0,1.55,0),2.2,.26,.26,(.0,0,.16),seg=6); m.add('root',s,lambda p,n:mix('e8a42a','ffd964',.5+.5*n.x),flat=True); c=Sketch(); q=(-.16*1.35,0,0); c.cone((.235,.3,0),.62,.03,.26,(0,0,.16),seg=12); m.add('root',c,lambda p,n:mix('2c2440','f0cf9a',1 if p.y>.17 else 0),kind='matte'); e=Sketch(); e.cone((-.2,2.75,0),.28,.27,.27,(0,0,.16),seg=18); m.add('root',e,gilt('8a90a8','e8eefc')); r=Sketch(); r.ball((-.24,2.98,0),(.52,.44,.52),(0,0,.16),seg=16); m.add('root',r,'ff9aa4',kind='matte'); l=Sketch(); 
    l.tube([(-.6,.01,.5,.03),(-.1,.012,.6,.035),(.25,.01,.1,.03),(.7,.01,.3,.03),(1.0,.01,.0,.02)],5); m.add('root',l,'3a3560',ao=0); return m
@piece('5','Decor2')
def inkwell():
    m=solo('Decor2','gloss'); s=Sketch(); s.lathe([(.62,0),(.7,.1),(.7,.62),(.5,.86),(.28,.92),(.28,1.1),(.36,1.14),(.36,1.22),(.2,1.22)],seg=8); m.add('root',s,lambda p,n:mix('1d2050','6d7fd0',clamp(.3+.6*n.y+.3*n.x)),flat=True); q=Sketch(); N=14; 
    q.tube([(.05,1.0,0,.03),(.5,2.0,.1,.025),(.9,3.0,.3,.015)],6); m.add('root',q,'f3ead8'); f=Sketch(); pts=[(0,0),(.22,.3),(.26,.8),(.12,1.35),(0,1.6),(-.16,1.2),(-.26,.7),(-.18,.25)]; f.plate(pts,.03,(.42,1.75,.06),(.1,.3,-.42)); m.add('root',f,lambda p,n:mix('c9d2f2','ffffff',.5+.5*sin(p.y*30)),kind='paper'); b=Sketch(); 
    for a,d,r in((0,.95,.42),(1.2,1.1,.26),(2.6,.9,.32),(4.4,1.0,.2)): b.ball((cos(a)*d,0,sin(a)*d),(r*2,.05,r*1.6),seg=14)
    m.add('root',b,'23265c',ao=0); return m
@piece('5','Decor3')
def crumple():
    m=solo('Decor3','paper'); rr=random.Random(5); s=Sketch()
    for x,y,z,d in((0,.5,0,1.1),(.85,.28,.35,.6),(-.7,.24,.5,.5)):
        k=len(s.bm.verts); s.ball((x,y,z),d,seg=11); s.bm.verts.ensure_lookup_table()
        for v in list(s.bm.verts)[k:]: c=V((x,y,z)); v.co=c+(v.co-c)*(1+.45*(rr.random()-.5))
    m.add('root',s,lambda p,n:mix('b4aecb','fffdf4',clamp(.45+.7*n.y+.3*n.x)),flat=True); return m
@piece('5','Far0')
def crane():
    m=solo('Far0','paper'); s=Sketch(); T=lambda *p:s.bm.faces.new([s.bm.verts.new(V(q)) for q in p])
    for z in(-1,1):
        T((0,2.0,0),(1.6,2.6,0),(.2,5.4,3.4*z)); T((0,2.0,0),(.2,5.4,3.4*z),(-1.4,2.5,0)); T((0,1.2,0),(1.6,2.6,0),(.0,2.3,.75*z)); T((0,1.2,0),(0,2.3,.75*z),(-1.4,2.5,0)); T((1.3,2.3,.16*z),(3.4,4.8,0),(1.6,2.7,0)); T((3.4,4.8,0),(3.2,4.4,.12*z),(4.3,4.1,0)); T((-1.2,2.3,.16*z),(-1.4,2.6,0),(-3.8,4.6,0))
    for f in s.bm.faces: pass
    m.add('root',s,lambda p,n:mix('aab4e0','ffffff',clamp(.5+.55*n.y+.35*n.x)),flat=True,ao=.5); return m
@piece('5','Far1')
def paperhill():
    m=solo('Far1','paper'); s=Sketch(); 
    for x,z,h,r in((0,0,5.2,2.4),(1.9,.6,3.4,1.7),(-1.8,.5,3.0,1.6)): s.lathe([(r,0),(0,h)],(x,0,z),seg=14,wave=lambda a,y:1 if int(a/(tau/14)+.5)%2 else .66)
    m.add('root',s,lambda p,n:mix('a9a6cc','fffef8',clamp(.4+.55*n.x+.35*n.z+p.y*.05)),flat=True); return m
@piece('5','Far2')
def feb30():
    # The leaf no calendar kept.
    m=solo('Far2','paper'); s=Sketch(); s.plate([(-1.9,0),(1.9,0),(1.9,4.6),(-1.9,4.6)],.16,(0,.3,0),(-.1,0,.04),bow=.02); m.add('root',s,lambda p,n:mix('fffdf4','ded6e2',.2+.4*nz((p.x,p.y,0),1)),bevel=.03); h=Sketch(); h.plate([(-1.9,3.7),(1.9,3.7),(1.9,4.62),(-1.9,4.62)],.22,(0,.3,0),(-.1,0,.04)); m.add('root',h,'e8556c'); t=Sketch()
    seg={'3':['a','b','g','c','d'],'0':['a','b','c','d','e','f']}; bar={'a':(0,1.0,1),'g':(0,0,1),'d':(0,-1.0,1),'b':(.5,.5,0),'c':(.5,-.5,0),'e':(-.5,-.5,0),'f':(-.5,.5,0)}
    for x,n in((-.8,'3'),(.75,'0')):
        for q in seg[n]: a,b,hz=bar[q]; t.plate([(-.5,-.09),(.5,-.09),(.5,.09),(-.5,.09)] if hz else [(-.09,-.55),(.09,-.55),(.09,.55),(-.09,.55)],.9,(x+a+.02,2.15+b,.0+.0),(-.1,0,.04)) 
    for v in t.bm.verts: pass
    m.add('root',t,'3a3560',ao=0); r=Sketch(); 
    for x in(-1.2,0,1.2): r.torus((x-.2,4.85,0),.3,.06,(0,0,pi/2),seg=18,sides=6)
    m.add('root',r,'8a90a8',kind='metal'); return m

# ---- The last minute: inside the calendar tower --------------------------------------------
@piece('6','Decor0')
def cabinet():
    m=solo('Decor0'); s=Sketch(); s.box((0,1.1,0),(1.2,2.2,.8)); m.add('root',s,lambda p,n:mix('5a2a38','93505a',clamp(.4+.5*n.y+.3*nz((p.x*3,p.y*.4,p.z),2))),bevel=.03); d=Sketch(); k=Sketch(); l=Sketch(); pp=Sketch()
    for r in range(5):
        for c in range(2):
            o=.0 if (r*2+c)%4 else .22; x=-.29+.58*c; y=.26+.42*r; d.box((x,y,.4+o*.5),(.53,.37,.08+o)); k.ball((x,y-.06,.46+o),.08,seg=10); l.box((x,y+.07,.445+o),(.24,.1,.02))
            if o: pp.box((x,y+.2,.45),(.4,.2,.14),(.2,0,.1))
    m.add('root',d,'b06a58',bevel=.02); m.add('root',k,'ffd27a'); m.add('root',l,'fff3d6',kind='paper'); m.add('root',pp,'fffaf0',kind='paper'); t=Sketch(); t.box((0,2.26,0),(1.34,.12,.94)); m.add('root',t,gilt(),bevel=.02); f=Sketch(); 
    for i in range(6): f.box((.1*sin(i*2),2.35+.05*i,.05*cos(i)),(.6,.045,.42),(0,i*.5,0))
    m.add('root',f,'fff6e2',kind='paper'); return m
@piece('6','Decor1')
def pendulum():
    m=solo('Decor1','metal'); s=Sketch(); 
    for x in(-.62,.62): s.lathe([(.18,0),(.18,.12),(.09,.2),(.08,2.6),(.15,2.7),(0,2.85)],(x,0,0),seg=14)
    s.box((0,2.62,0),(1.5,.16,.3)); m.add('root',s,gilt('5a2a38','b0626a'),bevel=.02); p=Sketch(); p.tube([(0,2.55,0,.03),(.28,1.0,0,.03)],7); p.ball((.32,.8,0),(.62,.62,.2),seg=24); m.add('root',p,gilt()); return m
@piece('6','Decor2')
def bellpost():
    m=solo('Decor2','metal'); b=Sketch(); b.lathe([(.62,1.0),(.6,1.1),(.42,1.35),(.36,1.75),(.2,1.95),(0,2.0)],seg=32); m.add('root',b,gilt('9a5a26','ffd982')); c=Sketch(); c.ball((0,.98,0),.2,seg=12); m.add('root',c,'7a3f2c'); f=Sketch(); 
    for x in(-.8,.8): f.box((x,1.2,0),(.18,2.4,.26)); f.box((x,.08,0),(.4,.16,.8))
    f.box((0,2.4,0),(2.0,.2,.34)); m.add('root',f,'6b3340',bevel=.03,kind='matte'); r=Sketch(); r.tube([(0,2.3,0,.05),(0,1.95,0,.05)],8); r.torus((0,1.12,0),.6,.03,seg=36); m.add('root',r,gilt()); return m
@piece('6','Decor3')
def forms():
    m=solo('Decor3','paper'); rr=random.Random(2); s=[Sketch(),Sketch()]
    for k,(x,z,h) in enumerate([(0,0,26),(.62,.2,15),(-.55,.35,19),(.1,-.6,10)]):
        for i in range(h): s[i%2].box((x+.02*rr.random(),.035+.062*i,z),(.52,.055,.7),(0,.25*(rr.random()-.5)+k,0))
    m.add('root',s[0],'fffaee'); m.add('root',s[1],'e2d3c4'); q=Sketch(); q.lathe([(.12,1.65),(.14,1.72),(.06,1.8),(.06,1.95),(.1,2.02),(0,2.08)],seg=14); m.add('root',q,'c02a44',kind='gloss'); return m
@piece('6','Far0')
def clockface():
    m=solo('Far0'); dial(m,(0,3.2,0),2.6,(0,0,0),(.98,.0),.07); s=Sketch(); s.box((0,.4,-.4),(3.4,.8,1.4)); s.box((-1.3,1.4,-.5),(.5,2.6,.6)); s.box((1.3,1.4,-.5),(.5,2.6,.6)); m.add('root',s,'6b3340',bevel=.06); g=Sketch(); gear(g,(0,3.2,-.6),2.2,.3,22); m.add('root',g,gilt('7a4a30','d99a5a'),bevel=.02); return m
@piece('6','Far1')
def wheels():
    m=solo('Far1','metal'); a=Sketch(); gear(a,(-.7,2.2,0),1.9,.36,18); b=Sketch(); gear(b,(1.75,4.1,.1),1.15,.34,12); c=Sketch(); gear(c,(1.7,1.3,.15),1.0,.3,10); m.add('root',a,gilt(),bevel=.03); m.add('root',b,gilt('7c3040','d9707a'),bevel=.03); m.add('root',c,gilt('8a5530','f3b968'),bevel=.03); h=Sketch(); 
    for p,r in(((-.7,2.2,0),.6),((1.75,4.1,.1),.4),((1.7,1.3,.15),.35)): h.ball(p,(r*2,r*2,.8),seg=18)
    m.add('root',h,'4a2438',kind='gloss'); s=Sketch(); s.box((0,2.2,-.45),(.5,4.6,.4)); s.box((.3,.15,-.2),(4.4,.3,1.6)); m.add('root',s,'5a2a38',bevel=.05,kind='matte'); return m
@piece('6','Far2')
def tower():
    m=solo('Far2'); s=Sketch(); s.lathe([(1.7,0),(1.6,.4),(1.2,.7),(1.1,4.6),(1.5,4.9),(1.5,5.3)],seg=12); m.add('root',s,lambda p,n:mix('6b4038','e0be86',clamp(p.y/6+.2*nz((p.x,p.y,p.z),1.4))),kind='stone',flat=True); r=Sketch(); r.lathe([(1.7,5.3),(1.0,6.4),(.25,7.6),(0,8.2)],seg=12); m.add('root',r,'7c3040',flat=True); w=Sketch(); 
    for k in range(5): 
        for j in range(3): a=tau*j/3+k*.5; w.ball((cos(a)*1.12,1.2+.72*k,sin(a)*1.12),(.2,.5,.32),(0,-a,0),seg=10)
    m.add('root',w,'ffd98a',glow=.95,ao=0); g=Sketch(); g.torus((0,4.95,0),1.52,.07,seg=36); g.ball((0,8.2,0),.3,seg=12); m.add('root',g,gilt()); return m

# ---- The Waiting Room ------------------------------------------------------------------------
@piece('hub','Decor0')
def palm():
    m=solo('Decor0','leaf'); p=Sketch(); p.lathe([(.3,0),(.42,.5),(.48,.56),(.4,.58),(.36,.5),(0,.5)],seg=20); m.add('root',p,'c9603f',kind='gloss'); s=Sketch()
    for j in range(11):
        a=j*2.4; ln=1.1+.35*(j%3); up=1.9-.15*(j%4); row=[]
        for k in range(8):
            t=k/7; x=ln*t; y=.5+up*sin(t*2.0)*.75; w=.17*sin(pi*min(1,t*.95+.05))+.01; d=(cos(a),sin(a)); row.append([s.bm.verts.new(V((d[0]*x-d[1]*w*g,y-.05*abs(g),d[1]*x+d[0]*w*g))) for g in(-1,0,1)])
        for A,Bq in zip(row,row[1:]):
            for g in(0,1): s.bm.faces.new((A[g],A[g+1],Bq[g+1],Bq[g]))
    m.add('root',s,lambda p,n:mix('3f7a4a','a8d06a',clamp((p.y-.5)*.6)),ao=.6); return m
@piece('hub','Decor1')
def ticket():
    m=solo('Decor1','gloss'); s=Sketch(); s.box((0,.9,0),(.8,1.5,.6)); m.add('root',s,'c9484f',bevel=.08); s=Sketch(); s.ball((0,1.68,0),(.8,.6,.6)); s.lathe([(.36,0),(.36,.1),(.1,.18),(.1,.3)],seg=16); m.add('root',s,'8a3040'); dial(m,(0,1.55,.32),.24,(0,0,0),(.6,.1)); t=Sketch(); t.box((0,.9,.32),(.4,.06,.04)); m.add('root',t,'2a1830'); p=Sketch(); p.box((0,.72,.4),(.3,.34,.015),(.25,0,.1)); m.add('root',p,'fff6dc',kind='paper'); g=Sketch(); g.torus((0,.18,0),.42,.04); m.add('root',g,gilt()); return m
@piece('hub','Decor2')
def sofa():
    m=solo('Decor2','cloth'); s=Sketch(); s.ball((0,.45,.05),(2.0,.5,1.1)); s.ball((0,.95,-.45),(2.0,1.2,.5),(-.14,0,0))
    for x in(-.98,.98): s.limb([(x,.3,-.35,.2),(x,.72,-.25,.21),(x,.72,.4,.22),(x,.3,.45,.18)])
    m.add('root',s,lambda p,n:mix('a2384c','e8707a',clamp(.5+.5*n.y)),fuse=.055,smooth=5,tris=2600); c=Sketch(); c.ball((-.45,.7,.12),(.95,.28,.95)); c.ball((.45,.7,.12),(.95,.28,.95)); m.add('root',c,'ef8a8a'); f=Sketch(); 
    for x in(-.8,.8): 
        for z in(-.35,.45): f.cone((x,.08,z),.18,.05,.08,seg=10)
    m.add('root',f,'ffd27a'); q=Sketch(); q.ball((.6,.98,-.1),(.55,.5,.22),(-.3,0,.3)); m.add('root',q,'ffcf6b',kind='cloth'); return m
@piece('hub','Decor3')
def _(): m=luggage(); return m
@piece('hub','Far0')
def fardoor():
    m=solo('Far0'); s=Sketch(); s.box((-1.15,2.2,0),(.35,4.4,.5)); s.box((1.15,2.2,0),(.35,4.4,.5)); s.box((0,4.5,0),(2.9,.5,.7)); m.add('root',s,'7a4458',bevel=.05); d=Sketch(); d.box((.5,2.1,.5),(1.9,4.0,.16),(0,-.7,0)); m.add('root',d,'5fa0b0',bevel=.04); l=Sketch(); l.box((0,2.15,-.05),(1.95,4.1,.05)); m.add('root',l,lambda p,n:mix('fff3c0','ffb37a',clamp(p.y/4.4)),glow=1,ao=0); dial(m,(0,5.3,0),.6,(0,0,0),(.3,.6)); return m
@piece('hub','Far1')
def _(): m=solo('Far1'); dial(m,(0,2.6,0),2.0,(0,0,0),(.42,.16)); s=Sketch(); s.box((0,.4,-.2),(2,.9,1)); m.add('root',s,'7a4458',bevel=.06); b=Sketch(); [b.ball((x,4.9,0),(1.1,.9,.9),seg=20) for x in(-.9,.9)]; b.tube([(0,4.6,0,.08),(0,5.6,0,.08)],8); m.add('root',b,gilt()); return m
@piece('hub','Far2')
def _(): 
    m=solo('Far2','cloth'); y=0
    for k,(s,c,r) in enumerate([((3.2,1.3,1.8),'b8693f',.2),((2.6,1.1,1.5),'4f7f9a',-.25),((1.9,.9,1.2),'d9a04f',.35)]):
        b=Sketch(); b.box((0,y+s[1]/2,0),s,(0,r,0)); m.add('root',b,c,bevel=.14); t=Sketch(); 
        for x in(-.3,.3): t.box((x*s[0]*cos(r),y+s[1]/2,-x*s[0]*sin(r)),(.22,s[1]+.05,s[2]+.05),(0,r,0))
        m.add('root',t,'f0cf9a',bevel=.03); y+=s[1]
    return m

def build(hour,shots=None):
    global HOUR,L
    HOUR=hour; L=LOOK[hour]; reset(); made=[]
    n=1+(['hub']+list('0123456')).index(hour)
    jobs=[('IsleS',lambda:isle('IsleS',n,size=4.0)),('IsleM',lambda:isle('IsleM',n+20,size=6.2)),('Ring',lambda:isle('Ring',n+40,True,9.4)),('Slab',lambda:slab('Slab',seed=n)),('SlabMove',lambda:slab('SlabMove','move',n+3)),('SlabCrack',lambda:slab('SlabCrack','crack',n+5))]
    jobs+=[(names[0],fn) for names,fn in PIECES.get(hour,[])]
    x=0
    for name,fn in jobs:
        m=fn(); big=name.startswith('Isle') or name=='Ring'
        m.bake(20,.5 if big else (.8 if not name.startswith('Far') else 1.6),ground=name.startswith('Decor'))
        m.join(); o=[c for c in bpy.data.objects if c.parent==m.root and c.type=='MESH'][0]
        w=o.matrix_world.copy(); o.parent=None; o.name=name; o.data.name='land%s_%s'%(hour,name); bpy.data.objects.remove(m.root); made.append((name,o))
    print('land',hour,'triangles',sum(len(p.vertices)-2 for _,o in made for p in o.data.polygons),{n:sum(len(p.vertices)-2 for p in o.data.polygons) for n,o in made})
    export(os.path.join(OUT,'land_%s.glb'%hour),[o for _,o in made])
    if shots:
        spots={'IsleM':(0,0,0,4.6),'IsleS':(-11,-1,-6,3.4),'Slab':(-5.6,.6,5,1),'SlabMove':(5.6,.6,5,1),'SlabCrack':(9.4,.9,3.4,1)}
        far={'Far0':(-9,-1,-15,1.3),'Far1':(1,0,-18,1.3),'Far2':(10,-1,-15,1.3)}
        for name,o in made:
            if name in spots: x,y,z,k=spots[name]
            elif name in far: x,y,z,k=far[name]
            elif name.startswith('Decor'): i=int(name[-1]); x,y,z,k=(-3.1+2.05*i,0,-1.7-.5*(i in(1,2)),1)
            else: o.hide_render=True; continue
            o.location=V((x,y,z)); o.scale=(k,k,k)
        lamp('SUN',(-6,9,7),3.6,'fff0d8',.12,(0,0,0)); lamp('AREA',(8,6,8),300,'ffb8a0',5)
        sky={'hub':('5b4a9c','ffcf9c'),'0':('7d86d8','ffc3b4'),'1':('2f8fe0','fff0c2'),'2':('b0713f','ffc98f'),'3':('39406f','8f9bc4'),'4':('2a2060','7a5fa8'),'5':('cfd6f0','fff8f0'),'6':('5a2a40','ffb27a')}[hour]
        shoot(os.path.join(shots,'land_%s.png'%hour),(0,5.6,15),(0,.6,-1.5),38,(960,540),20,sky=sky)
if __name__=='__main__':
    a=sys.argv[1:]; shots=None
    if '--shots' in a: i=a.index('--shots'); shots=a[i+1]; a=a[:i]
    for h in a: build(h,shots)
