"""Ground, furniture and far landmarks for every hour. One GLB per hour.

python lands.py 0 1 2 ... [--shots DIR]
Pieces are modelled at real size with their base at y=0, except isles, which
have a walkable top of radius 1 at y=0 and are scaled by the game.
"""
import sys, os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from forge import *
from flora import Bed,foliage
HERE=os.path.dirname(os.path.abspath(__file__)); OUT=os.path.join(HERE,'../../art/story')
B='d9566b'; BOOKS=['c94f5f','3f8f9e','dd9a3a','7a559c','7f9f55','e8d9b8']
LOOK={
 'hub':dict(turf='b9775f',turf2='8f5548',rock='6a4a72',rock2='3f2c50',path='e8c79c',path2='c99a78',trim='6b3f5c',leaf=['d98a5e','eab56c'],glow='ffd27a'),
 '0':dict(turf='86cf9f',turf2='4fa58a',rock='a07fb0',rock2='5f4a7c',path='eec9ae',path2='d0979a',trim='d78f8b',leaf=['74c795','a6e2ae','ffd0a6'],glow='ffe0a0'),
 '1':dict(turf='a6c653',turf2='6f9c42',rock='a8694c',rock2='6a3b38',path='d9b096',path2='b0745a',trim='c9713c',leaf=['93c247','c9d84e','e8b83c'],glow='fff0a0'),
 '2':dict(turf='86a468',turf2='557552',rock='7d5750',rock2='4a3340',path='d6b59c',path2='a07062',trim='8a4f3a',leaf=['b98b3e','8ba656','d8a94e'],glow='ffc870'),
 '3':dict(turf='5f9a90',turf2='3f7078',rock='4c5180',rock2='2c2f55',path='b4c2d6',path2='8392b4',trim='46507e',leaf=['5fa590','7f9fc8'],glow='ffe67a'),
 '4':dict(turf='6f6cba',turf2='4d4a98',rock='3a3270',rock2='201b48',path='9d8cd4',path2='6f60b0',trim='b8874f',leaf=['7a69cc','b076cc'],glow='ffd98a'),
 '5':dict(turf='cfc4e8',turf2='a094ca',rock='c0b4de',rock2='6d61a2',path='dcd2ef',path2='a99dd4',trim='4a4994',leaf=['fff4e2','c8b6f0'],glow='bfe0ff'),
 '6':dict(turf='c8a56a',turf2='94703f',rock='6d4a4a',rock2='3a2636',path='f2e2bd',path2='cfa566',trim='7c3040',leaf=['d9b464','a8733e'],glow='ffd98a')}
PIECES={}; HOUR='0'; L=LOOK['0']; ONLY=os.environ.get('ONLY','').split(',') if os.environ.get('ONLY') else []
def piece(hour,*names):
    def wrap(fn): PIECES.setdefault(hour,[]).append((names or (fn.__name__,),fn)); return fn
    return wrap
def nz(p,s=1.0,seed=0): return noise.noise(Vector((p[0]*s+seed*7.3,p[1]*s+seed*3.1,p[2]*s-seed*5.7)))
def clamp(x): return max(0,min(1,x))
R=random.Random(4)
# What grows along the path in each hour, and how often it is sown.
FLORA={
 '0':dict(daisy=['fff3ec','ffc2c9'],heart='ffd060',tulip=['ff8f86'],n=(10,5)),
 '1':dict(daisy=['ffe03c','fff6d0'],heart='e8742a',tulip=['ff6a3a'],n=(12,6)),
 '2':dict(daisy=['fff0cf'],heart='e0a040',cap=['d95a4a','c98a4a'],n=(6,8)),
 '3':dict(daisy=['bfe0ff','f4f8ff'],heart='ffe07a',tulip=['7f9cf0'],n=(9,6)),
 '4':dict(star=['cfe4ff','ffd9f6'],cap=['6f7cf0'],n=(10,5)),
 '6':dict(wheat=['f0c766'],tulip=['e0483a'],n=(16,6))}
def sow(m,size,seed,lim,arena,far):
    """Grass and flowers, thick in some places and absent in others."""
    if HOUR in ('5','hub'): return
    rr=random.Random(seed+90); bed=Bed(1/size,seed); area=size**1.25; fl=FLORA[HOUR]; dry=HOUR=='6'
    lo=.965 if arena else lim+.62/size; hi=.985
    spots=[]
    for i in range(int((13 if not arena else 7)*area*(.4 if far else 1))):
        a=rr.random()*tau; d=lo+(hi-lo)*rr.random()**(.45 if not arena else 1); x,z=cos(a)*d,sin(a)*d
        # Meadows gather: noise decides where.
        thick=nz((x*size*.42,0,z*size*.42),1.0,seed)
        rim=d>.9
        if thick<(-.05 if rim else .02): continue
        spots.append((x,z)); h=(.2+.24*clamp(thick*2.2)) if rim else .13+.12*rr.random()
        if dry: h*=1.15
        bed.tuft(x,z,h,6 if rim else 5,.042 if not dry else .03,.1)
    kinds=[k for k in ('daisy','tulip','star','cap','wheat') if k in fl]
    if spots and not far:
        for i,num in enumerate(fl['n']):
            kind=kinds[min(i,len(kinds)-1)]
            for g in range(int(num*(size/6.2)*(1 if not arena else .8))):
                x,z=rr.choice(spots)
                for q in range(3 if kind!='wheat' else 5):
                    u=x+(rr.random()-.5)*.5/size; v=z+(rr.random()-.5)*.5/size; r=math.hypot(u,v)
                    if r>.985 or r<lo: continue
                    lot=kind+str(rr.randrange(len(fl[kind])))
                    if kind=='daisy': bed.daisy(u,v,.17+.16*rr.random(),lot)
                    elif kind=='tulip': bed.tulip(u,v,.2+.14*rr.random(),lot)
                    elif kind=='star': bed.star(u,v,.18+.18*rr.random(),lot)
                    elif kind=='cap': bed.cap(u,v,.1+.12*rr.random(),.15+.12*rr.random(),lot)
                    else: bed.wheat(u,v,.42+.22*rr.random(),lot)
    for i in range(0 if far else int(3.4*size)):
        a=rr.random()*tau; d=(lo if not arena else .95)+(.98-lo)*rr.random(); bed.pebble(cos(a)*d,sin(a)*d,.1+.13*rr.random())
    top=lambda p,n:mix(L['turf2'],mix(L['turf'],L['leaf'][1 if len(L['leaf'])>1 else 0],.45),clamp(p.y*size*3.1+.12))
    paints={'grass':(top,{}),'stem':(mix(L['turf2'],L['leaf'][0],.55),{}),'heart':(fl.get('heart','ffd46a'),{'glow':.15}),'stalk':('fff2dc',dict(soft=False,kind='skin')),'spots':('fff8ea',dict(soft=False,kind='skin')),
        'pebble':(lambda p,n:mix(L['rock2'],L['path'],clamp(.35+.6*n.y)),dict(soft=False,kind='stone'))}
    for k in kinds:
        for i,c in enumerate(fl[k]):
            paints[k+str(i)]=((lambda p,n,c=c:mix(c,'fff8ee',.25*clamp(n.y))),dict(soft=False,kind='gloss',glow=.35 if HOUR=='4' else 0) if k=='cap' else {'glow':.62 if k=='star' else 0})
    bed.plant(m,paints)
def relics(m,seed,size,D,lip,radius):
    """Lost things the rock grew around, half in and half out."""
    rr=random.Random(seed*7+1); k=1/size; h=HOUR; count=max(4,int(1.0*size)); a0=rr.random()*tau
    lit=Sketch(); warm=Sketch(); cold=Sketch(); pale=Sketch()
    for i in range(count):
        a=a0+tau*(i+.5*rr.random())/count; y=-lip*2-D*(.10+.34*rr.random()); r=radius(a,y)
        c=(cos(a)*r,y,sin(a)*r); out=(0,-a+pi/2,0); z=(.75+.5*rr.random())*k*min(1.5,size/4.2); roll=rr.uniform(-.7,.7)
        push=lambda d:(cos(a)*(r+d*k),y,sin(a)*(r+d*k))
        if h=='1' or h=='6' and i%2: gear(warm if i%2 else cold,push(.02),z*.72,z*.3,9+i%3*2,(rr.uniform(-.3,.3),out[1],roll)); lit.ball(push(.12),(z*.3,z*.3,z*.3),seg=8)
        elif h=='2' or h=='6':
            q=Matrix.Rotation(0,4,'X'); w,t,d=z*1.5,z*.42,z*1.1; rot=(rr.uniform(-.25,.25),out[1],roll*.6)
            (warm if i%2 else cold).box(push(.05),(w,t,d),rot); pale.box(push(.09),(w*.92,t*.7,d*.98),rot)
        elif h=='0':
            if i%2: warm.lathe([(z*.3,-z*.5),(z*.55,-z*.25),(z*.66,z*.35),(z*.56,z*.35),(z*.4,-z*.15),(0,-z*.2)],push(.1),(roll+.9,out[1],roll),seg=16); warm.torus(push(.22),z*.24,z*.06,(pi/2,out[1],roll),seg=12,sides=5)
            else: cold.tube([(*push(-.1),z*.07),(*[q+w for q,w in zip(push(.45),(0,z*.5,0))],z*.06)],6); cold.ball([q+w for q,w in zip(push(.6),(0,z*.7,0))],(z*.5,z*.6,z*.2),(0,out[1],0),seg=10)
        elif h=='3':
            if i%2: cold.box(push(.05),(z*1.4,z*.9,z*.6),(rr.uniform(-.2,.2),out[1],roll*.5)); warm.box(push(.05),(z*.2,z*.95,z*.66),(0,out[1],roll*.5)); warm.box(push(.05),(z*1.0,z*.12,z*.7),(0,out[1],roll*.5))
            else: warm.tube([(*push(-.1),z*.06),(*push(.55),z*.05)],6); lit.ball(push(.62),(z*.5,z*.62,z*.5),seg=8); warm.torus(push(.62),z*.27,z*.05,(0,out[1],0),seg=12,sides=5)
        elif h=='4':
            for j in range(4): b=roll+j*1.5; lit.cone([q+w for q,w in zip(push(.12),(0,.0,0))],z*(1.25-.2*j),z*.17,.0,(.9+.35*sin(b),out[1]+.5*cos(b),.6*sin(b*2)),seg=5)
        elif h=='5': 
            for j in range(3): pale.box(push(.02+.04*j),(z*1.1,z*1.4,z*.03),(rr.uniform(-.5,.5),out[1]+rr.uniform(-.4,.4),roll+j*.5))
            if i%2: warm.cone(push(.2),z*2.0,z*.17,z*.17,(1.1,out[1],roll),seg=6)
        else:
            cold.box(push(.05),(z*1.4,z*.9,z*.6),(rr.uniform(-.2,.2),out[1],roll*.5)); warm.box(push(.05),(z*.2,z*.95,z*.66),(0,out[1],roll*.5))
    tint={'0':('f7ded2','e8bd6a'),'1':None,'2':(BOOKS[0],BOOKS[1]),'3':('f0cf9a','8a5a4a'),'4':('8a5530','8a5530'),'5':('ffb93e','7a86b8'),'6':(BOOKS[0],'c98a4a'),'hub':('f0cf9a','4f7f9a')}[h]
    if len(warm.bm.verts): m.add('root',warm,gilt() if h=='1' else tint[0],bevel=0,ao=.6,kind='metal' if h in '1' else ('gloss' if h=='0' else 'cloth'))
    if len(cold.bm.verts): m.add('root',cold,gilt('8a4b2a','e8935a') if h=='1' else tint[1],ao=.6,kind='metal' if h in '106' else 'cloth')
    if len(pale.bm.verts): m.add('root',pale,lambda p,n:mix('d8bf98','fff3d8',.5+.5*sin(p.y*size*60)),ao=.5,kind='paper')
    if len(lit.bm.verts): m.add('root',lit,{'1':'ffb04a','3':'fff0a0','4':'a9c4ff','6':'ffd27a'}.get(h,L['glow']),glow=.75,ao=0,kind='gloss')
def isle(name,seed,arena=False,size=1.0,far=False):
    """size: how large the finished isle is, so details keep their scale."""
    m=Model(name); m.kind='stone'; seg=64 if far else 132; sk=Sketch(); bm=sk.bm; L_=L; h=HOUR
    D=1.05 if not arena else .8
    lip=.05/size**.3
    top=[.2,.4,.55,.7,.82,.92,.965] if h!='hub' else [.04+.0385*i for i in range(25)]
    if far: top=[.4,.75,.96]
    # A soft turf cushion rolls over the edge and hangs in rounded folds.
    rings=[(r,0.0,0) for r in top]+[(.995,-lip*.12,1),(1.014,-lip*.45,1),(1.02,-lip*.95,2),(1.008,-lip*1.45,2),(.982,-lip*1.62,2)]
    N=10 if far else 24
    for i in range(1,N+1): rings.append((None,-lip*1.5-(D-lip*1.5)*(i/N)**1.12,3))
    freq=2.1*size**.45
    def wall(a,y):
        d=(cos(a),sin(a)); u=(-y)/D; base=(1-u**1.7)*.93+.02
        p=Vector((d[0]*freq,y*freq*1.6,d[1]*freq))
        v=noise.voronoi(p+Vector((seed*3.7,0,0)))[0]; chunk=min(1,(v[1]-v[0])*2.2)
        step=.5+.5*sin(u*17+3*nz((d[0],0,d[1]),1.4,seed))
        rr=base*(1+.16*nz((d[0]*1.3,y*.8,d[1]*1.3),1.3,seed)+.085*chunk+.055*step*(1-u)-.05)
        return base*(1+.02*sin(u*60)) if h=='5' else rr
    fold=[]
    for j in range(seg):
        a=tau*j/seg; q=nz((cos(a)*2.4*size**.4,0,sin(a)*2.4*size**.4),1.6,seed+9); w=abs(sin(a*round(4.3*size)+4*q))
        fold.append(.55+1.5*max(0,q+.25)*w**.6+.35*w)
    vr=[]
    for r,y,t in rings:
        row=[]
        for j in range(seg):
            a=tau*j/seg; d=(cos(a),sin(a))
            if t==3: rr=wall(a,y); yy=y+.05*nz((d[0],y,d[1]),2.4,seed+3)
            elif t==0: rr,yy=r,0
            else: rr=r+.012*nz((d[0],0,d[1]),6,seed)+(.006*fold[j] if t==2 else 0); yy=y*(fold[j] if t==2 else 1)
            row.append(bm.verts.new(V((rr*d[0],yy,rr*d[1]))))
        vr.append(row)
    for A,Bq in zip(vr,vr[1:]):
        for j in range(seg): bm.faces.new((A[j],A[(j+1)%seg],Bq[(j+1)%seg],Bq[j]))
    bm.faces.new(vr[0][::-1]); bm.faces.new(vr[-1])
    def paint(p,n):
        r=math.hypot(p.x,p.z)
        if p.y>-lip*1.25 or (r>.985 and p.y>-lip*3.4 and n.y>-.75):
            t=.5+.55*nz((p.x,0,p.z),3.2*size**.4,seed)+.25*nz((p.x,0,p.z),11,seed)
            c=mix(L_['turf2'],L_['turf'],clamp(t+.25))
            # The fold that catches the light, and the shade under it.
            c=mix(c,L_['leaf'][0],.35*clamp((r-.93)*14)*clamp(1+p.y/lip*2))
            return mix(c,L_['turf2'],clamp(-p.y/lip*.42))
        u=clamp(-p.y/D); band=.5+.5*sin(p.y*46/D+5*nz((p.x,p.y,p.z),2,seed))
        c=mix(L_['rock'],L_['rock2'],clamp(u*1.05+.2*nz((p.x,p.y,p.z),3,seed)))
        c=mix(c,L_['path2'],.26*band*(1-u)); return mix(c,L_['turf'],clamp(n.y-.3)*.7*(1-u))
    if h=='5':
        def paint(p,n):
            if p.y>-lip: 
                rule=1 if abs((p.z*size*2.1)%1-.5)<.035 else 0
                return mix(mix(L_['turf'],L_['turf2'],.12+.3*nz((p.x,0,p.z),3,seed)),'9db7e2',rule*.6)
            return mix('fffdf6',L_['rock2'],clamp(-p.y/D*.9+(.35 if (p.y*70/D)%1<.35 else 0)))
    if h=='hub':
        rock=paint
        def paint(p,n):
            # The waiting room stands on one enormous rug.
            r=math.hypot(p.x,p.z); a=math.atan2(p.z,p.x)
            if p.y<-lip*1.25 and r<.985: return rock(p,n)
            wave=.5+.5*cos(a*24)
            if r<.10: c='e2c088'
            elif r<.17: c='6b3a58'
            elif r<.40: c=mix('a65a68','c4806c',.5+.5*cos(a*12)*(1 if r>.28 else -1))
            elif r<.45: c='e2c088'
            elif r<.66+.05*wave: c=mix('3a6f78','5a979a',.5+.5*sin(r*70))
            elif r<.76: c=mix('e6cfa6','d9b27c',wave)
            elif r<.82: c='4f3a68'
            else: c=mix('6f527e','84648e',.5+.5*cos(a*48))
            return mix(c,'4a2038',.10+.22*nz((p.x,p.y,p.z),9,seed))
    o=m.add('root',sk,paint,ao=.9,kind='paper' if h=='5' else 'stone')
    if h!='5':
        # Rock below, turf wherever something could grow.
        me=o.data; uv=me.uv_layers['UVMap'].data; turf=(KINDS.index('leaf' if h!='hub' else 'cloth')+.5)/8
        for q in me.polygons:
            r=math.hypot(q.center.x,q.center.y)
            if q.normal.z>.45 and q.center.z>-lip*1.6 or r>.985 and q.center.z>-lip*3.4:
                for k in q.loop_indices: uv[k].uv=(turf,.5)
    if far: sow(m,size,seed,.3,False,True); return m
    lim=.9 if arena else .47
    if h!='hub':
        # Paving: pillow stones fitted in rings, sunk into the turf.
        ps=[Sketch() for _ in range(5)]; rr=random.Random(seed); w=.62/size; r0=.0; gap=.045/size; hh=.055/size
        ring=0; marks=[]
        while r0<lim:
            r1=min(r0+w*(1.5 if ring==0 else .92+.25*rr.random()),lim+w*.3); n=1 if ring==0 else max(6,int(tau*(r0+r1)/2/(w*1.35)))
            for j in range(n):
                if ring and not arena and r0>lim*.72 and rr.random()<.22: continue
                a0=tau*(j+.5*(ring%2))/n+gap/2/max(.05,r0); a1=tau*(j+1+.5*(ring%2))/n-gap/2/max(.05,r0)
                s=ps[rr.randrange(5)]; y=hh*(.6+.45*rr.random())
                if ring==0: line=[(r1*cos(tau*k/24),r1*sin(tau*k/24)) for k in range(24)]
                else:
                    K=max(2,int(26/n)+1); c=.09/size; A=c/max(.05,r1)
                    # Corners are worn round.
                    line=[((r0+gap/2)*cos(a),(r0+gap/2)*sin(a)) for a in [a0+A+(a1-a0-2*A)*k/K for k in range(K+1)]]+[((r0+gap/2+c*.6)*cos(a1),(r0+gap/2+c*.6)*sin(a1)),((r1-gap/2-c)*cos(a1),(r1-gap/2-c)*sin(a1))]
                    line+=[((r1-gap/2)*cos(a),(r1-gap/2)*sin(a)) for a in [a1-A-(a1-a0-2*A)*k/K for k in range(K+1)]]+[((r1-gap/2-c)*cos(a0),(r1-gap/2-c)*sin(a0)),((r0+gap/2+c*.6)*cos(a0),(r0+gap/2+c*.6)*sin(a0))]
                cx=sum(p[0] for p in line)/len(line); cz=sum(p[1] for p in line)/len(line); far_=max(math.hypot(x-cx,z-cz) for x,z in line); loops=[]
                for inset,up in ((0,-.18),(0,.5),(.05/size,.9),(.13/size,1.0)):
                    f=1-inset/far_; loops.append([s.bm.verts.new(V((cx+(x-cx)*f,y*up,cz+(z-cz)*f))) for x,z in line])
                c=len(line)
                for A_,B_ in zip(loops,loops[1:]):
                    for k in range(c): l=(k+1)%c; s.bm.faces.new((A_[k],A_[l],B_[l],B_[k]))
                s.bm.faces.new(loops[-1])
            r0=r1; ring+=1; marks.append(r1)
        for i,s in enumerate(ps):
            if len(s.bm.verts):
                base=mix(L_['path'],L_['path2'],[0,.2,.4,.62,.85][i]); m.add('root',s,lambda p,n,b=base:mix(mix(b,L_['trim'],.10+.18*nz((p.x,0,p.z),5,seed)),'fff4dc',.16*clamp(p.y/hh-.62)),ao=.85,kind='paper' if h=='5' else 'stone')
        # The middle stone is a clock without hands: that is the whole trouble.
        s=Sketch(); R0=marks[0]*.8; y=hh*1.02
        s.torus((0,y,0),R0,.022/size,seg=40,sides=5)
        for j in range(12): a=tau*j/12; l=(.2 if j%3==0 else .1)/size; s.box((sin(a)*R0*.8,y,-cos(a)*R0*.8),((.05 if j%3==0 else .035)/size,.03/size,l),(0,-a,0))
        s.ball((0,y,0),(.13/size,.06/size,.13/size),seg=12); m.add('root',s,gilt('9a5f2a','ffe08a') if h!='5' else '7a86b8',ao=.3)
        # Clock hours inlaid in brass around the paving.
        s=Sketch(); br=lim+w*.45
        s.torus((0,.01/size,0),br,.07/size,seg=84,sides=7)
        for j in range(12):
            a=tau*j/12; big=j%3==0; l=(.5 if big else .28)/size; s.box((sin(a)*(br+l*.75),.03/size,-cos(a)*(br+l*.75)),((.2 if big else .11)/size,.08/size,l),(0,-a,0))
            if big: s.ball((sin(a)*(br+l*1.35),.03/size,-cos(a)*(br+l*1.35)),(.24/size,.12/size,.24/size),seg=10)
        m.add('root',s,gilt('9a5f2a','ffe08a') if h!='5' else '7a86b8',ao=.5,bevel=.012/size)
    else:
        s=Sketch()
        for j in range(96): a=tau*j/96; s.tube([(cos(a)*.99,-.005,sin(a)*.99,.012),(cos(a)*1.03,-lip*.9,sin(a)*1.03,.013),(cos(a)*1.035,-lip*2.6,sin(a)*1.035,.017)],5)
        m.add('root',s,lambda p,n:mix('d99a4a','ffe2a0',.5+.5*n.y),kind='cloth',ao=.4)
        s=Sketch(); s.torus((0,.004,0),.985,.014,seg=96,sides=6); m.add('root',s,'f2c878',kind='cloth',ao=.3)
    sow(m,size,seed,lim,arena,far); relics(m,seed,size,D,lip,wall)
    # Hanging pieces under the lip.
    rr=random.Random(seed+5); s=Sketch(); lv=Sketch()
    if h in '012346':
        for i in range(int(8*size**.7)):
            a=rr.random()*tau; r=.965; ln=(.7+1.7*rr.random())/size; pts=[(cos(a+.03*sin(k*1.7))*(r+.02),-lip*.8-ln*k/5,sin(a+.03*sin(k*1.7))*(r+.02),.04/size*(1-k/6.5)) for k in range(6)]
            s.tube(pts,5)
            for k in range(1,6):
                x,y,z,_=pts[k]; b=a+(1 if k%2 else -1)*.9; q=.17/size*(1.15-k*.12)
                lv.sheet([[(x,y,z)],[(x+cos(b)*q*.5-sin(b)*q*.3,y-q*.25,z+sin(b)*q*.5+cos(b)*q*.3),(x+cos(b)*q*.5+sin(b)*q*.3,y-q*.25,z+sin(b)*q*.5-cos(b)*q*.3)],[(x+cos(b)*q,y-q*.8,z+sin(b)*q)]])
        m.add('root',s,lambda p,n:mix(L_['turf2'],L_['leaf'][0],.4+.5*n.y),ao=.4,kind='stone'); m.add('root',lv,lambda p,n:mix(L_['turf2'],L_['leaf'][0],.75),ao=.15,kind='stone')
    return m
def pillow(s,line,y0,y1,soft=.05):
    """One worn stone or plank: straight sides, a round shoulder, a flat top."""
    cx=sum(p[0] for p in line)/len(line); cz=sum(p[1] for p in line)/len(line); loops=[]; rx=max(abs(x-cx) for x,z in line); rz=max(abs(z-cz) for x,z in line)
    for inset,up in ((0,0),(0,.62),(soft*.35,.9),(soft,1.0)):
        loops.append([s.bm.verts.new(V((cx+(x-cx)*(1-inset/rx),y0+(y1-y0)*up,cz+(z-cz)*(1-inset/rz)))) for x,z in line])
    c=len(line)
    for A,B_ in zip(loops,loops[1:]):
        for k in range(c): l=(k+1)%c; s.bm.faces.new((A[k],A[l],B_[l],B_[k]))
    s.bm.faces.new(loops[-1]); s.bm.faces.new(loops[0][::-1])
def tablet(x0,x1,z0,z1,c=.09,tilt=0):
    out=[(x0+c,z0),(x1-c,z0),(x1-c*.3,z0+c*.3),(x1,z0+c),(x1,z1-c),(x1-c*.3,z1-c*.3),(x1-c,z1),(x0+c,z1),(x0+c*.3,z1-c*.3),(x0,z1-c),(x0,z0+c),(x0+c*.3,z0+c*.3)]
    if not tilt: return out
    cx,cz=(x0+x1)/2,(z0+z1)/2; return [(cx+(x-cx)*cos(tilt)-(z-cz)*sin(tilt),cz+(x-cx)*sin(tilt)+(z-cz)*cos(tilt)) for x,z in out]
def slab(name,kind='',seed=0):
    """3.2 x 3.2 stepping block, top at y=0."""
    m=Model(name); m.kind='stone'; rr=random.Random(seed); W=1.6; E=W-.13
    wood=HOUR in ('hub','2'); paper=HOUR=='5'; crack=kind=='crack'; s=[Sketch() for _ in range(4)]
    base='fffdf6' if paper else (L['path'] if not wood else 'b87a4c')
    if crack: base=mix(base,L['rock'],.35)
    k_='paper' if paper else ('matte' if wood else 'stone')
    if paper:
        # A step is a few loose leaves of an exercise book.
        for i in range(4): s[i%4].box((0,-.02-.045*i,0),(2*E+.1*(i%2),.035,2*E+.1*((i+1)%2)),(0,(rr.random()-.5)*.09*i,0))
        r=Sketch()
        for j in range(9): r.box((0,.002,-E+.3+j*.32),(2*E-.1,.006,.022))
        m.add('root',r,'9db7e2',ao=0,kind='paper'); r=Sketch(); r.box((-E+.42,.003,0),(.024,.006,2*E-.1)); m.add('root',r,'e8909c',ao=0,kind='paper')
    elif wood:
        n=6
        for i in range(n):
            x0=-E+2*E*i/n; x1=-E+2*E*(i+1)/n; cuts=[-E,(rr.random()-.5)*1.6,E] if i%2 else [-E,E]
            for z0,z1 in zip(cuts,cuts[1:]):
                pillow(s[rr.randrange(4)],tablet(x0+.012,x1-.012,z0+.012,z1-.012,.04,(rr.random()-.5)*.05 if crack else 0),-.2,-.012*rr.random()-(.05*rr.random() if crack else 0),.035)
    else:
        zs=[-E,-E*.34+(rr.random()-.5)*.2,E*.36+(rr.random()-.5)*.2,E]
        for z0,z1 in zip(zs,zs[1:]):
            n=2+rr.randrange(2); off=[0]+sorted((i+.5*(rr.random()-.5))/n for i in range(1,n))+[1]
            for u0,u1 in zip(off,off[1:]):
                pillow(s[rr.randrange(4)],tablet(-E+2*E*u0+.022,-E+2*E*u1-.022,z0+.022,z1-.022,.12,(rr.random()-.5)*.07 if crack else 0),-.22,-.02*rr.random()-(.06*rr.random() if crack else 0),.09)
    for i in range(4):
        if len(s[i].bm.verts): m.add('root',s[i],lambda p,n,i=i:mix(mix(base,L['path2'] if not paper else 'e6ddf0',.05+.25*i),L['trim'] if not paper else 'c9c2dc',.08+.2*nz((p.x*(5 if wood else 1),0,p.z*(.8 if wood else 1)),1.7,seed)),kind=k_,ao=.35 if paper else 1)
    # A frame of rounded beams, pinned at the corners.
    f=Sketch(); g=Sketch(); b=Sketch()
    if not paper:
        q=Sketch(); q.box((0,-.24,0),(2*W-.1,.16,2*W-.1)); m.add('root',q,lambda p,n:mix(L['trim'],L['rock2'],.55),kind='matte')
        for sx in(-1,1):
            f.tube([(sx*(W-.05),-.09,-W+.02,.1),(sx*(W-.05),-.09,W-.02,.1)],8); f.tube([(-W+.02,-.09,sx*(W-.05),.1),(W-.02,-.09,sx*(W-.05),.1)],8)
            for z in(-.55,.55): b.torus((sx*(W-.05),-.09,z*1.0),.105,.026,(pi/2,0,0),seg=10,sides=5); b.torus((z*1.0,-.09,sx*(W-.05)),.105,.026,(0,0,pi/2),seg=10,sides=5)
        m.add('root',f,lambda p,n:mix(L['trim'],'fff0d8',.12+.14*n.y),kind='matte'); m.add('root',b,gilt())
    for sx in(-1,1):
        for sz in(-1,1): g.ball((sx*(W-.06),.03,sz*(W-.06)),(.25,.2,.25),seg=14)
    m.add('root',g,L['glow'],glow=.55,kind='gloss')
    u=Sketch()
    if kind=='move':
        u.lathe([(.3,-.32),(1.0,-.4),(1.05,-.62),(.5,-.72),(.42,-1.0),(.0,-1.15)],seg=28)
        for j in range(12): a=tau*j/12; u.box((cos(a)*1.08,-.51,sin(a)*1.08),(.24,.2,.22),(0,-a,0))
        m.add('root',u,gilt('8a5530','f3b968'),bevel=.02); u=Sketch(); u.torus((0,-.51,0),.62,.05,seg=24,sides=6); u.ball((0,-1.12,0),.34,seg=14); m.add('root',u,L['glow'],glow=.6,ao=0,kind='gloss')
    elif crack:
        for j in range(5): a=tau*j/5; u.cone((cos(a)*.7,-.55,sin(a)*.7),.7,.0,.42,seg=6)
        m.add('root',u,lambda p,n:mix(L['rock'],L['rock2'],clamp(-p.y)),flat=True)
        c=Sketch()
        for j in range(5): a=tau*j/5+.5; c.tube([(0+.1*j-.2,.012,.05*j,.034),(cos(a)*.5,.012,sin(a)*.6,.028),(cos(a+.35)*.9,.012,sin(a+.35)*.9,.02),(cos(a+.2)*1.3,.012,sin(a+.2)*1.3,.008)],4)
        m.add('root',c,'34213f',ao=0)
    else:
        u.lathe([(1.45,-.28),(1.32,-.5),(1.05,-.66),(.86,-.98),(.5,-1.2),(.36,-1.5),(.0,-1.72)],seg=11,wave=lambda a,y:1+.13*sin(a*3+y*4+seed)+.05*sin(a*7+seed)); m.add('root',u,lambda p,n:mix(mix(L['rock'],L['path2'],.2*(.5+.5*sin(p.y*22))),L['rock2'],clamp(-p.y*.6)),flat=True)
        if HOUR in '012346':
            v=Sketch()
            for j in range(5): a=rr.random()*tau; r=1.25; l=.35+.6*rr.random(); v.tube([(cos(a)*r,-.3,sin(a)*r,.03),(cos(a+.1)*r,-.3-l*.5,sin(a+.1)*r,.024),(cos(a)*r*.98,-.3-l,sin(a)*r*.98,.008)],5)
            m.add('root',v,lambda p,n:mix(L['turf2'],L['leaf'][0],.5),ao=.3)
    return m
def solo(name,kind='matte'):
    m=Model(name); m.kind=kind; return m
def canopy(m,c,blobs,seed,lo,hi,fuse=.09,tris=2200,bump=.09,leaf=.24,count=430):
    foliage(m,blobs,seed,lo,hi,leaf,count)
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
        t=Sketch(); t.tube([(x,0,z,.22*s),(x+.1,1.6*s,z,.15*s)],9); m.add('root',t,'8c5a40',kind='stone'); canopy(m,0,[(x,2.2*s,z,1.6*s),(x+.6*s,1.9*s,z+.2,1.1*s),(x-.6*s,1.95*s,z,1.1*s),(x,2.8*s,z,1.0*s)],k+10,'6a982f','cfe05a',leaf=.42*s,count=230)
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
    m.add('root',s,lambda p,n:mix('8f7cc4','f6ecff',clamp(p.y*.8+.1)),kind='skin'); m.add('root',g,'e9dcff',kind='skin',fuse=.03,smooth=2,tris=1500); m.add('root',f,'ffc65a',glow=1,ao=0); m.add('root',d,'2a1c3a'); return m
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

# ---- What else people lose ------------------------------------------------------------------
def cup_of(s,rows,p=(0,0,0),rot=(0,0,0),seg=32): s.lathe(rows,p,rot,seg=seg); return s
@piece('hub','Decor4')
def hatstand():
    m=solo('Decor4'); s=Sketch(); s.lathe([(.4,0),(.4,.05),(.14,.14),(.06,.3),(.055,1.0),(.09,1.05),(.05,1.12),(.045,2.0),(.1,2.06),(0,2.16)],seg=16)
    for j in range(5): a=tau*j/5; s.tube([(0,1.78,0,.035),(cos(a)*.26,1.72,sin(a)*.26,.032),(cos(a)*.36,1.9,sin(a)*.36,.028),(cos(a)*.35,1.98,sin(a)*.35,.045)],8)
    m.add('root',s,gilt('7a4a2c','e2a060'),kind='gloss')
    c=Sketch(); c.lathe([(.05,1.78),(.17,1.66),(.24,1.2),(.33,.62),(.29,.6),(.2,1.2),(.1,1.6)],(.32,0,.1),(0,0,.05),seg=22,squash=.62,wave=lambda a,y:1+.1*sin(a*5)*(1.8-y)*.7); m.add('root',c,lambda p,n:mix('2f5a6c','5f9aa8',.5+.5*n.y+.2*n.x),kind='cloth')
    h=Sketch(); h.lathe([(.27,0),(.28,.03),(.15,.05),(.14,.2),(.1,.24),(0,.24)],(-.33,1.96,.12),(.15,0,.2),seg=22); m.add('root',h,'7c2f4a',kind='cloth'); h=Sketch(); h.torus((-.335,2.03,.115),.145,.02,(.15,0,.2),seg=20,sides=5); m.add('root',h,'f2c878'); f=Sketch(); f.limb([(.05,1.72,-.36,.06),(.08,1.35,-.42,.07),(.05,1.0,-.4,.075)],seg=10); m.add('root',f,lambda p,n:mix('f2c878','d9566b',1 if (p.y*7)%1>.5 else 0),kind='cloth'); return m
@piece('hub','Decor5')
def longclock():
    m=solo('Decor5'); s=Sketch(); s.box((0,.16,0),(.86,.32,.56)); s.box((0,.95,0),(.62,1.3,.42)); s.box((0,1.95,0),(.84,.78,.54)); s.box((0,2.38,0),(.96,.1,.64)); m.add('root',s,lambda p,n:mix('6a3340','b86a56',clamp(.35+.5*n.y+.35*nz((p.x*4,p.y*.5,p.z),2))),bevel=.05,kind='gloss')
    t=Sketch(); t.plate([(-.4,0),(.4,0),(.32,.2),(.12,.26),(0,.42),(-.12,.26),(-.32,.2)],.4,(0,2.42,0)); m.add('root',t,'8a4a4a',bevel=.03,kind='gloss'); dial(m,(0,1.97,.28),.29,(0,0,0),(.0,.02)); w=Sketch(); w.box((0,.98,.215),(.36,.98,.02)); m.add('root',w,'2a1c38',ao=0,kind='gloss'); g=Sketch(); g.tube([(0,1.42,.235,.012),(.05,.86,.235,.012)],5); g.ball((.055,.76,.24),(.22,.22,.05),seg=16)
    for x in(-.12,.13): g.lathe([(.035,0),(.035,.2),(0,.21)],(x,.95-.1*x,.24),seg=8)
    for x in(-.4,.4): g.ball((x,2.5,0),.12,seg=12)
    for x in(-.19,.19): g.tube([(x,.48,.225,.012),(x,1.48,.225,.012)],5)
    m.add('root',g,gilt()); return m
@piece('hub','Far3')
def pocketwatch():
    m=solo('Far3','metal'); dial(m,(0,2.4,0),1.9,(-.12,0,.12),(.62,.98),.11); s=Sketch(); s.ball((-.1,2.4,-.3),(4.0,4.0,1.0),(-.12,0,.12),seg=36); m.add('root',s,gilt()); c=Sketch(); c.lathe([(.2,0),(.2,.3),(.34,.34),(.34,.6),(.2,.66),(0,.68)],(-.24,4.3,.02),(0,0,.12),seg=16); c.torus((-.34,5.25,0),.42,.08,(pi/2,0,0),seg=24)
    for k in range(9): a=.4*k; c.torus((-.34-1.1*sin(a*.6)-.12*k,5.9+.36*k*.9,.0),.22,.055,(pi/2,(k%2)*pi/2,.5),seg=14,sides=6)
    m.add('root',c,gilt('8a5530','f3b968')); return m
@piece('0','Decor4')
def jamjar():
    m=solo('Decor4','gloss'); s=Sketch(); s.lathe([(.4,.02),(.5,.08),(.54,.3),(.54,.78),(.46,.95),(.38,1.0)],seg=32); m.add('root',s,lambda p,n:mix('b32a4a','ff6a78',clamp(.35+.5*n.y+.5*p.y)),glow=.1); l=Sketch(); l.lathe([(.62,.92),(.6,.98),(.45,1.12),(.44,1.24),(0,1.27)],seg=36,wave=lambda a,y:1+(.09*abs(sin(a*9)) if y<1 else 0)); m.add('root',l,lambda p,n:mix('fff4e6','e8707a',1 if (int(p.x*9+90)+int(p.z*9+90))%2 else 0),kind='cloth'); t=Sketch(); t.torus((0,1.1,0),.46,.03,seg=32,sides=6); m.add('root',t,gilt()); q=Sketch(); q.plate([(-.26,-.17),(.26,-.17),(.3,0),(.26,.17),(-.26,.17),(-.3,0)],.05,(0,.5,.53)); m.add('root',q,'fff4dc',kind='paper',bevel=.01); b=Sketch(); b.ball((-.07,.5,.565),(.15,.17,.05),seg=10); b.ball((.08,.47,.565),(.13,.15,.05),seg=10); m.add('root',b,'c02a4a',ao=0)
    for i,(x,z) in enumerate(((.8,.35),(.95,-.05),(-.72,.5))): r=Sketch(); r.ball((x,.13,z),(.28,.3,.28),seg=14); m.add('root',r,'e0405a'); bd=Bed(1,i); bd.fern(x,z,.12,'grass',5); [setattr(v,'co',v.co+V((0,.25,0))) for v in bd.lots['grass'].bm.verts]; bd.plant(m,{'grass':('6fbf7a',{})})
    return m
@piece('0','Decor5')
def honeypot():
    m=solo('Decor5','gloss'); s=Sketch(); s.lathe([(.3,0),(.42,.06),(.56,.3),(.6,.58),(.5,.86),(.4,.94),(.44,1.02),(.36,1.03),(.32,.9)],seg=36,wave=lambda a,y:1+.018*sin(y*46)); m.add('root',s,lambda p,n:mix('d98a3a','ffd48a',clamp(.4+.5*n.y+.25*p.y))); h=Sketch(); h.lathe([(.33,.94),(.0,.99)],seg=24); [h.limb([(cos(a)*.4,1.0,sin(a)*.4,.05),(cos(a)*.5,.84,sin(a)*.5,.055),(cos(a)*.6,.84-l,sin(a)*.6,.07)],seg=10) for a,l in ((.6,.3),(1.4,.16),(2.7,.36),(4.6,.22))]; m.add('root',h,'ffb52e',glow=.22,ao=.2,fuse=.03,smooth=2,tris=1200); d=Sketch(); d.tube([(.02,.9,0,.035),(.42,1.75,-.25,.03)],8); [d.lathe([(.05,-.03),(.13,0),(.05,.03)],(.02+.045*k,.92+.095*k,-.03*k),(-.28,0,-.42),seg=14) for k in range(4)]; m.add('root',d,'b5743c',kind='matte')
    b=Sketch(); b.ball((.72,1.25,.3),(.24,.17,.17),(0,.4,.2),seg=12); m.add('root',b,lambda p,n:mix('ffcf46','4a2c38',1 if ((p.x-.6)*13)%1>.55 else 0),kind='cloth'); w=Sketch(); w.ball((.7,1.38,.36),(.12,.14,.03),(.5,.3,.3),seg=8); w.ball((.7,1.38,.22),(.12,.14,.03),(-.5,.3,.3),seg=8); m.add('root',w,'eef8ff',glow=.3,ao=0); return m
@piece('0','Far3')
def pancakes():
    m=solo('Far3','cloth'); rr=random.Random(4); a=Sketch(); b=Sketch(); y=.35
    for k in range(6): x,z=(rr.random()-.5)*.35,(rr.random()-.5)*.35; r=2.1-.09*k; a.lathe([(r*.9,y),(r,y+.12),(r*1.01,y+.24),(r*.94,y+.36),(0,y+.38)],(x,0,z),seg=36,wave=lambda q,yy,k=k:1+.03*sin(q*5+k)); b.lathe([(r*.86,y+.372),(r*.7,y+.4),(0,y+.41)],(x,0,z),seg=32); y+=.4
    m.add('root',a,lambda p,n:mix('e8b068','ffe2a4',.5+.5*sin(p.y*16))); m.add('root',b,lambda p,n:mix('b06a30','d9924a',clamp(math.hypot(p.x,p.z)/2.0))); s=Sketch(); s.lathe([(1.35,y),(1.2,y+.08),(0,y+.1)],seg=30,wave=lambda q,yy:1+.18*sin(q*4+1)); [s.limb([(cos(q)*1.4,y-.02,sin(q)*1.4,.17),(cos(q)*2.0,y-.12,sin(q)*2.0,.16),(cos(q)*2.12,y-l,sin(q)*2.12,.2)],seg=12) for q,l in ((.5,.9),(1.5,1.5),(2.6,.7),(3.9,1.2),(5.2,1.0))]; m.add('root',s,'c0602a',kind='gloss',glow=.12,fuse=.07,smooth=3,tris=1800); t=Sketch(); t.box((.1,y+.32,0),(.95,.4,.85),(0,.5,0)); m.add('root',t,'fff2a8',bevel=.12,kind='gloss'); g=Sketch(); [g.ball((cos(q)*.95,y+.3,sin(q)*.95),.46,seg=14) for q in (.4,2.1,4.4)]; m.add('root',g,'5a5ac8',kind='gloss'); p=Sketch(); p.lathe([(1.4,0),(2.4,.1),(2.9,.3),(2.95,.36),(2.4,.26),(0,.3)],seg=48); m.add('root',p,'dcefff',kind='gloss'); e=Sketch(); e.torus((0,.35,0),2.92,.05,seg=56,sides=6); m.add('root',e,gilt()); return m
@piece('1','Decor4')
def sunflower():
    m=solo('Decor4','leaf'); 
    for i,(x,z,h,r,yaw) in enumerate(((0,0,1.95,.34,.1),(.62,.22,1.35,.26,-.3),(-.55,.3,1.1,.22,.5))):
        s=Sketch(); s.tube([(x,0,z,.07),(x+.06,h*.5,z-.05,.055),(x,h,z,.05)],8); m.add('root',s,'6f9a3a'); g=Sketch(); g.ball((x,h+.05,z+.09),(r*1.25,r*1.25,.16),(-.15,yaw,0),seg=18); m.add('root',g,'7a4632',kind='matte'); q=Sketch(); gear(q,(x,h+.05,z+.15),r*.42,.06,8,(-.15,yaw,0)); m.add('root',q,gilt()); M=Matrix.Translation((x,h+.05,z+.05))@turn((-.15,yaw,0)); ps=[Sketch(),Sketch()]
        for j in range(16):
            a=tau*j/16; d=Vector((cos(a),sin(a),0)); w=Vector((-sin(a),cos(a),0)); f=.02*(j%2); ps[j%2].sheet([[tuple(M@(d*r*.5+w*k*.05+Vector((0,0,f)))) for k in(-1,1)],[tuple(M@(d*r*1.05+w*k*.085+Vector((0,0,f+.03)))) for k in(-1,1)],[tuple(M@(d*r*1.5+Vector((0,0,f-.05))))]])
        m.add('root',ps[0],'ffc52e',face=lambda q,yaw=yaw:(sin(yaw),.25,cos(yaw))); m.add('root',ps[1],'ff9e24',face=lambda q,yaw=yaw:(sin(yaw),.1,cos(yaw))); lv=Sketch()
        for j in range(3): a=j*2.3+i; o=h*(.3+.17*j); lv.sheet([[(x,o,z)],[(x+cos(a)*.2-sin(a)*.1,o+.12,z+sin(a)*.2+cos(a)*.1),(x+cos(a)*.2+sin(a)*.1,o+.12,z+sin(a)*.2-cos(a)*.1)],[(x+cos(a)*.42,o,z+sin(a)*.42)]])
        m.add('root',lv,'8fc046',face=lambda q:(0,1,0))
    return m
@piece('1','Decor5')
def pump():
    m=solo('Decor5','metal'); s=Sketch(); s.lathe([(.32,0),(.32,.08),(.2,.14),(.17,.9),(.24,.98),(.24,1.3),(.16,1.4),(.1,1.6),(0,1.64)],seg=22); m.add('root',s,gilt('8a2f2c','f07a58')); g=Sketch(); g.tube([(.1,1.12,0,.08),(.5,1.14,0,.075),(.62,1.0,0,.075),(.62,.86,0,.085)],10); g.torus((0,.98,0),.24,.035,seg=24,sides=6); g.torus((0,1.32,0),.24,.03,seg=24,sides=6); g.tube([(0,1.5,0,.035),(-.35,1.66,0,.032),(-.75,1.3,0,.03),(-.82,1.05,0,.045)],8); m.add('root',g,gilt()); b=Sketch(); b.lathe([(.26,.02),(.34,.42),(.36,.42),(.3,.36),(.22,.08)],(.66,0,.02),seg=20); m.add('root',b,lambda p,n:mix('8a5a3a','c98d5a',.5+.5*sin(math.atan2(p.z-.02,p.x-.66)*14)),kind='matte'); h=Sketch(); h.torus((.66,.14,.02),.285,.02,seg=20,sides=5); h.torus((.66,.33,.02),.33,.02,seg=20,sides=5); m.add('root',h,gilt('6a6a80','c8cce0')); w=Sketch(); w.lathe([(.33,.36),(0,.37)],(.66,0,.02),seg=18); w.tube([(.62,.88,0,.045),(.64,.4,.01,.03)],7); m.add('root',w,'8fdcff',glow=.35,ao=0,kind='gloss'); return m
@piece('1','Far3')
def windmill():
    m=solo('Far3','stone'); s=Sketch(); s.lathe([(1.55,0),(1.45,.4),(1.2,.6),(.85,3.9),(1.0,4.05),(1.0,4.25)],seg=20); m.add('root',s,lambda p,n:mix('d99a62','fff0c8',clamp(p.y/4.5+.25*nz((p.x,p.y,p.z),1.6)))); r=Sketch(); r.lathe([(1.12,4.2),(.95,4.75),(.5,5.25),(0,5.45)],seg=24); m.add('root',r,lambda p,n:mix('a83a30','f0785a',.5+.5*n.y),kind='matte'); h=Sketch(); h.ball((0,4.55,1.12),(.5,.5,.5),seg=16); h.tube([(0,4.55,.6,.12),(0,4.55,1.2,.12)],10); m.add('root',h,gilt()); b=Sketch(); c=Sketch()
    for j in range(4):
        a=tau*j/4+.35; d=Vector((cos(a),sin(a),0)); w=Vector((-sin(a),cos(a),0)); o=Vector((0,4.55,1.2)); b.tube([(*o,.07),(*(o+d*3.1),.045)],7)
        for k in range(5): b.tube([(*(o+d*(.9+.52*k)),.028),(*(o+d*(.9+.52*k)+w*.78),.028)],5)
        c.sheet([[tuple(o+d*.85+w*.06),tuple(o+d*.85+w*.8+Vector((0,0,-.1)))],[tuple(o+d*2.0+w*.06+Vector((0,0,.12))),tuple(o+d*2.0+w*.8)],[tuple(o+d*3.05+w*.06),tuple(o+d*3.05+w*.8+Vector((0,0,-.1)))]])
    m.add('root',b,'8a5a40',kind='matte'); m.add('root',c,lambda p,n:mix('fff4da','f2b84e',1 if int(math.hypot(p.x,p.y-4.55)*2.2)%2 else 0),kind='cloth',ao=.2,face=lambda q:(0,.2,1)); w=Sketch(); w.ball((0,.75,1.32),(.8,1.6,.35),seg=16); m.add('root',w,'5a3340',kind='matte'); w=Sketch(); [w.ball((x,y,z),(.36,.5,.25),seg=12) for x,y,z in((.4,2.2,1.0),(-.35,3.1,.86))]; m.add('root',w,'fff0a0',glow=.85,ao=0); return m
@piece('2','Decor4')
def globe():
    m=solo('Decor4','gloss'); s=Sketch(); s.lathe([(.36,0),(.36,.06),(.12,.14),(.07,.3),(.1,.5),(.05,.58),(0,.6)],seg=20); m.add('root',s,gilt('6a3a2c','c98550'),kind='gloss'); g=Sketch(); g.ball((0,1.2,0),1.05,(0,0,.4),seg=40)
    def sea(p,n): v=nz((n.x*1.2,n.y*1.2,n.z*1.2),1.35,4); return mix('4f9ab8','2f6f92',clamp(.5-.5*n.y)) if v<.06 else mix('e8c46a','8fb05a',clamp(.5+2*v-.3))
    m.add('root',g,sea,ao=.5); r=Sketch(); r.torus((0,1.2,0),.6,.032,(pi/2,0,.4),seg=40,sides=8); r.tube([(-.24,.62,0,.04),(.0,.58,0,.04)],7); r.ball((-.235,1.755,0),.1,seg=10); r.ball((.235,.645,0),.1,seg=10); r.torus((0,1.2,0),.535,.012,(0,0,.4),seg=40,sides=5); m.add('root',r,gilt()); book(m,(.62,.09,.35),(.6,.17,.45),(0,.5,0),BOOKS[2],3); book(m,(.6,.25,.33),(.52,.14,.4),(0,.1,0),BOOKS[3],4); return m
@piece('2','Decor5')
def gramophone():
    m=solo('Decor5','matte'); s=Sketch(); s.box((0,.42,0),(.95,.5,.85)); s.box((0,.14,0),(1.05,.1,.95)); s.box((0,.7,0),(1.02,.07,.92)); m.add('root',s,lambda p,n:mix('6a3a2c','b87248',clamp(.45+.4*n.y+.4*nz((p.x*.6,p.y*4,p.z),2))),bevel=.035,kind='gloss'); d=Sketch(); d.cone((0,.76,.08),.04,.38,.38,seg=32); m.add('root',d,'2c1f36',kind='gloss'); l=Sketch(); l.cone((0,.785,.08),.02,.12,.12,seg=20); m.add('root',l,'e0566c',ao=0); h=Sketch(); rows=[]
    for k in range(9):
        t=k/8; r=.05+.62*t**2.3; c=Vector((-.1+.05*t,1.0+.75*t-.12*t*t,-.34+.62*t**1.6)); ax=Vector((.05,.75-.24*t,.62*1.6*max(t,.05)**.6)).normalized(); u=Vector((1,0,0)); u=(u-ax*u.dot(ax)).normalized(); w=ax.cross(u); rows.append([tuple(c+(u*cos(tau*j/20)+w*sin(tau*j/20))*r*(1+.09*abs(sin(tau*j/20*4))*t**3)) for j in range(21)])
    h.sheet(rows); m.add('root',h,lambda p,n:mix('b5702c','ffd98a',clamp((p.y-1.0)*1.1+.1)),kind='metal',ao=.3); g=Sketch(); g.tube([(-.1,.72,-.36,.05),(-.1,1.02,-.34,.05)],8); g.tube([(-.1,.92,-.3,.025),(.18,.9,-.1,.025),(.12,.82,.12,.03)],7); g.tube([(.48,.42,0,.03),(.68,.42,0,.03),(.68,.28,0,.03),(.78,.28,0,.045)],7); m.add('root',g,gilt()); return m
@piece('2','Far3')
def sleepingclock():
    m=solo('Far3','matte'); s=Sketch(); s.box((0,.35,0),(2.3,.7,1.4)); s.box((0,2.3,0),(1.7,3.4,1.05)); s.box((0,4.75,0),(2.3,1.9,1.35)); m.add('root',s,lambda p,n:mix('5f3a34','b5764c',clamp(.35+.4*n.y+.4*nz((p.x*2,p.y*.3,p.z),2))),bevel=.12,kind='gloss'); dial(m,(0,4.75,.72),.76,(0,0,0),(.29,.5)); c=Sketch(); c.limb([(0,5.75,0,1.0),(.25,6.4,0,.78),(.8,6.95,0,.46),(1.4,6.8,.1,.22),(1.6,6.35,.15,.12)],seg=20); m.add('root',c,lambda p,n:mix('4f6fa8','a9c8ee',1 if (p.y*1.6+p.x*.5)%1>.5 else 0),kind='cloth',fuse=.1,smooth=3,tris=1500); t=Sketch(); t.ball((1.64,6.05,.16),.62,seg=16); t.torus((0,5.72,0),1.1,.22,seg=36,sides=10,squash=(1,.74)); m.add('root',t,'fff6e6',kind='cloth'); w=Sketch(); w.box((0,2.4,.53),(1.0,2.6,.04)); m.add('root',w,'2e2038',ao=0,kind='gloss'); g=Sketch(); g.tube([(0,3.6,.58,.04),(-.22,1.9,.58,.04)],6); g.ball((-.24,1.7,.6),(.62,.62,.14),seg=20); [g.ball((x,5.75,.5),.24,seg=12) for x in(-1.05,1.05)]; m.add('root',g,gilt()); e=Sketch(); [e.tube([(x-.16,4.86,.86,.035),(x,4.78,.88,.04),(x+.16,4.86,.86,.035)],6) for x in(-.32,.32)]; m.add('root',e,'3b2348',ao=0); return m
@piece('3','Decor4')
def postbox():
    m=solo('Decor4','gloss'); s=Sketch(); s.lathe([(.42,0),(.42,.14),(.36,.18),(.35,1.5),(.44,1.56),(.46,1.66),(.38,1.78),(.16,1.88),(0,1.9)],seg=32); m.add('root',s,lambda p,n:mix('a8283c','f2606a',clamp(.45+.4*n.y+.35*n.z))); d=Sketch(); d.lathe([(.43,-.01),(.43,.13),(0,.13)],seg=28); m.add('root',d,'2c2a48'); q=Sketch(); q.box((0,1.36,.34),(.4,.08,.08)); m.add('root',q,'241c34',ao=0); g=Sketch(); g.box((0,1.44,.35),(.48,.05,.1)); g.torus((0,1.55,0),.42,.022,seg=32,sides=6); g.ball((0,1.93,0),.12,seg=10); m.add('root',g,gilt()); p=Sketch(); p.box((0,.92,.345),(.36,.4,.03)); m.add('root',p,'fff4dc',kind='paper',bevel=.01); t=Sketch(); [t.box((0,1.02-.09*k,.365),(.26-.05*(k%2),.03,.01)) for k in range(4)]; m.add('root',t,'4a3a5a',ao=0); e=Sketch(); e.box((.06,1.42,.46),(.32,.02,.24),(.5,.1,.1)); e.box((.55,.03,.35),(.34,.03,.24),(0,.6,0)); e.box((-.5,.03,.45),(.34,.03,.24),(0,-.4,0)); e.box((.72,.05,.02),(.34,.03,.24),(.1,1.6,.1)); m.add('root',e,'fff8ea',kind='paper'); w=Sketch(); [w.ball(c,.06,seg=8) for c in((.55,.05,.35),(-.5,.05,.45))]; m.add('root',w,'d9405a',ao=0); return m
@piece('3','Decor5')
def bench():
    m=solo('Decor5','matte'); s=Sketch(); [s.box((0,.52,z),(1.9,.07,.15)) for z in(-.18,.0,.18)]; [s.box((0,y,-.33-.06*(y-.7)),(1.9,.15,.06),(-.15,0,0)) for y in(.78,1.0)]; m.add('root',s,lambda p,n:mix('7a4a4a','c98a6a',clamp(.5+.4*n.y+.4*nz((p.x*.5,p.y*3,p.z*3),2))),bevel=.025); f=Sketch()
    for x in(-.8,.8): f.tube([(x,.0,.32,.05),(x,.5,.26,.045),(x,.5,-.28,.045),(x,1.12,-.42,.04)],8); f.tube([(x,.0,-.42,.05),(x,.5,-.26,.045)],8); f.tube([(x,.5,.26,.04),(x,.8,.3,.04),(x,.82,-.3,.04)],8); f.ball((x,.82,.31),.12,seg=10)
    m.add('root',f,gilt('262b52','6876ad')); h=Sketch(); h.lathe([(.27,0),(.28,.025),(.16,.05),(.17,.16),(.12,.22),(0,.2)],(.52,.56,.02),(0,.3,.06),seg=24); m.add('root',h,'5f6a9a',kind='cloth'); b=Sketch(); b.torus((.52,.63,.02),.165,.022,seg=20,sides=5); m.add('root',b,'ffcf6b',kind='cloth'); n=Sketch(); n.sheet([[(-.62,.575,-.2),(-.62,.575,.2)],[(-.4,.62,-.2),(-.4,.62,.2)],[(-.16,.575,-.2),(-.16,.575,.2)],[(.0,.56,-.18),(.0,.56,.22)]]); m.add('root',n,'f4eeff',kind='paper',ao=.2); u=Sketch(); u.limb([(-.98,.06,.38,.03),(-.86,.5,.3,.075),(-.8,.86,.24,.035)],seg=10); m.add('root',u,'e0566c',kind='cloth',fuse=.03,smooth=2,tris=400); u=Sketch(); u.tube([(-.8,.86,.24,.02),(-.77,1.02,.22,.02),(-.7,1.08,.2,.02),(-.65,1.0,.18,.02)],6); m.add('root',u,gilt()); return m
@piece('3','Far3')
def tram():
    m=solo('Far3','gloss'); s=Sketch(); s.box((0,1.15,0),(5.2,1.1,1.9)); m.add('root',s,lambda p,n:mix('a8283c','ea5a64',clamp(.4+.5*n.y+.3*n.z)),bevel=.18); s=Sketch(); s.box((0,2.15,0),(5.0,1.0,1.8)); m.add('root',s,'fff0d0',bevel=.14); s=Sketch(); s.box((0,2.85,0),(5.5,.34,2.1)); m.add('root',s,'39456f',bevel=.16); w=Sketch(); [w.box((x,2.18,0),(.68,.66,1.88)) for x in(-1.95,-1.17,-.39,.39,1.17,1.95)]; w.box((0,2.18,0),(5.06,.6,1.2)); m.add('root',w,'ffe28a',glow=.85,ao=0); g=Sketch(); g.box((0,1.66,0),(5.3,.09,1.98)); g.box((0,.66,0),(5.3,.09,1.98)); [g.ball((sx*2.62,1.15,sz*.55),.34,seg=14) for sx in(-1,1) for sz in(-1,1)]; g.tube([(0,3.0,0,.06),(.9,3.7,0,.05),(0,4.3,0,.05)],7); g.box((0,4.34,0),(.2,.08,1.7)); m.add('root',g,gilt()); k=Sketch(); [k.cone((x,.36,z),.2,.36,.36,(pi/2,0,0),seg=20) for x in(-1.7,-.9,.9,1.7) for z in(-.8,.8)]; k.box((0,.5,0),(4.4,.24,1.3)); m.add('root',k,gilt('2a2c4c','7f8ab8')); d=Sketch(); d.box((0,3.12,1.0),(1.5,.3,.08)); m.add('root',d,'241c34',ao=0); d=Sketch(); [d.box((-.5+.2*i,3.12,1.05),(.1,.16,.02)) for i in range(6)]; m.add('root',d,'ffd27a',glow=.9,ao=0); return m
@piece('4','Decor4')
def orrery():
    m=solo('Decor4','metal'); s=Sketch(); s.lathe([(.44,0),(.44,.06),(.16,.16),(.07,.34),(.1,.6),(.05,.7),(.05,1.18),(0,1.2)],seg=22); [s.tube([(0,1.0+.08*k,0,.02),(cos(a)*r,1.0+.08*k,sin(a)*r,.02),(cos(a)*r,1.2+.04*k,sin(a)*r,.016)],6) for k,(a,r) in enumerate(((.5,.42),(2.5,.68),(4.4,.95)))]; m.add('root',s,gilt()); r=Sketch(); [r.torus((0,1.05+.07*k,0),q,.012,seg=48,sides=5) for k,q in enumerate((.42,.68,.95))]; m.add('root',r,gilt('6a5aa8','c9b8ff')); o=Sketch(); o.ball((0,1.35,0),.36,seg=22); m.add('root',o,'ffd36a',glow=.95,ao=0); p=Sketch(); p.ball((cos(.5)*.42,1.24,sin(.5)*.42),.15,seg=14); m.add('root',p,'ff8f7a',kind='gloss'); p=Sketch(); p.ball((cos(2.5)*.68,1.3,sin(2.5)*.68),.24,seg=18); m.add('root',p,lambda q,n:mix('4f8fd8','bfe6ff',.5+.5*sin(q.y*40)),kind='gloss'); p=Sketch(); p.ball((cos(4.4)*.95,1.36,sin(4.4)*.95),.2,seg=16); m.add('root',p,'d9b8ff',kind='gloss'); p=Sketch(); p.torus((cos(4.4)*.95,1.36,sin(4.4)*.95),.17,.022,(.4,0,.3),seg=24,sides=5); m.add('root',p,gilt()); return m
@piece('4','Decor5')
def moonlamp():
    m=solo('Decor5','metal'); s=Sketch(); s.lathe([(.32,0),(.32,.08),(.12,.16),(.07,.4),(.06,.8),(0,.82)],seg=16); s.tube([(0,.7,0,.055),(-.05,1.4,0,.05),(.05,2.05,0,.045),(.35,2.4,0,.04),(.72,2.36,0,.036),(.84,2.12,0,.03),(.72,1.98,0,.022)],9); s.tube([(.7,2.36,0,.012),(.7,1.86,0,.012)],5); m.add('root',s,gilt('3a3080','8f80da')); c=Sketch(); out=[]
    for k in range(17): a=pi*.5+pi*1.45*(k/16-.5)+pi/2; out.append((.34*cos(a),.34*sin(a)))
    for k in range(17): a=pi*.5-pi*1.2*(k/16-.5)+pi/2; out.append((.12+.27*cos(a),.27*sin(a)))
    c.plate(out,.16,(.74,1.54,0),(0,0,-.2)); m.add('root',c,'fff0b0',glow=.95,ao=0,bevel=.035); t=Sketch(); [t.plate([((.075 if k%2==0 else .032)*sin(tau*k/10),(.075 if k%2==0 else .032)*cos(tau*k/10)) for k in range(10)],.035,p,(0,.3*i,0)) for i,p in enumerate(((.42,1.95,.02),(.95,1.75,.02),(.5,1.2,.02)))]; m.add('root',t,'fff0a0',glow=1,ao=0); bd=Bed(1,3); [bd.star(cos(q)*.45,sin(q)*.45,.24+.05*(i%3),'star0') for i,q in enumerate((.2,1.1,2.3,3.4,4.6,5.5))]; bd.plant(m,{'star0':('cfe4ff',{'glow':.6}),'stem':('4a5aa8',{})}); return m
@piece('4','Far3')
def beacon():
    m=solo('Far3','stone'); s=Sketch(); s.lathe([(1.5,0),(1.4,.4),(1.1,.7),(.78,4.4),(1.05,4.6),(1.05,4.8)],seg=26); m.add('root',s,lambda p,n:mix('3f3480','d8c8ff',1 if int(p.y*1.05+.35)%2 else .12),kind='stone'); g=Sketch(); g.torus((0,4.82,0),1.08,.06,seg=36,sides=6); [g.tube([(cos(tau*j/8)*1.02,4.8,sin(tau*j/8)*1.02,.03),(cos(tau*j/8)*1.02,5.15,sin(tau*j/8)*1.02,.03)],5) for j in range(8)]; g.torus((0,5.15,0),1.02,.035,seg=36,sides=5); m.add('root',g,gilt()); l=Sketch(); l.lathe([(.55,4.8),(.6,5.3),(.55,5.8)],seg=12); m.add('root',l,'fff0a0',glow=1,ao=0); r=Sketch(); r.lathe([(.85,5.75),(.6,6.15),(.2,6.5),(0,6.6)],seg=24); m.add('root',r,gilt('4a3d92','a99bea')); t=Sketch(); t.plate([((.5 if k%2==0 else .21)*sin(tau*k/10),(.5 if k%2==0 else .21)*cos(tau*k/10)) for k in range(10)],.16,(0,7.05,0)); m.add('root',t,'ffe27a',glow=.95,ao=0,bevel=.04); w=Sketch(); [w.ball((.25*(-1)**k,1.5+k*1.1,1.02-.12*k),(.3,.46,.2),seg=12) for k in range(3)]; m.add('root',w,'ffd98a',glow=.95,ao=0); d=Sketch(); d.ball((0,.62,1.25),(.7,1.3,.3),seg=16); m.add('root',d,'2a2058',kind='matte'); return m
@piece('5','Decor4')
def pinwheel():
    m=solo('Decor4','paper'); s=Sketch(); s.tube([(0,0,0,.045),(0,1.75,0,.04)],6); m.add('root',s,lambda p,n:mix('e8556c','fffaf0',1 if (p.y*4)%1>.5 else 0),flat=True)
    for i,c in enumerate(('8fb0f0','f2a0b8','ffd98a','a9d8c0')):
        a=tau*i/4+.3; d=Vector((cos(a),sin(a),0)); w=Vector((-sin(a),cos(a),0)); o=Vector((0,1.75,.09)); f=Sketch(); f.sheet([[tuple(o)],[tuple(o+d*.42+w*.0),tuple(o+d*.36+w*.32+Vector((0,0,.13)))],[tuple(o+d*.78-w*.02),tuple(o+d*.55+w*.42+Vector((0,0,.05)))]]); f.sheet([[tuple(o+Vector((0,0,.05)))],[tuple(o+d*.36+w*.32+Vector((0,0,.13))),tuple(o+d*.2+w*.36+Vector((0,0,.1)))]]); m.add('root',f,lambda p,n,c=c:mix(c,'ffffff',.35*clamp(math.hypot(p.x,p.y-1.75))),flat=True,ao=.2)
    h=Sketch(); h.ball((0,1.75,.16),.13,seg=10); m.add('root',h,'5a5aa0',kind='gloss'); b=Sketch(); [b.box((x,.12+.02*k,z),(.5,.04,.4),(0,k*.5,0)) for k,(x,z) in enumerate(((0,0),(.05,.03),(-.03,.05),(.02,-.03)))]; m.add('root',b,'fffdf6'); return m
@piece('5','Decor5')
def eraser():
    m=solo('Decor5','matte'); s=Sketch(); s.box((.1,.36,0),(.62,.62,.72),(0,.3,.12)); m.add('root',s,'ff9fb4',bevel=.1); b=Sketch(); b.box((-.42,.31,.16),(.62,.68,.78),(0,.3,.12)); m.add('root',b,lambda p,n:mix('4a5ab0','8fa8f0',clamp(.5+.5*n.y)),bevel=.03,kind='paper'); b=Sketch(); b.box((-.42,.31,.16),(.2,.69,.79),(0,.3,.12)); m.add('root',b,'fffaf0',bevel=.02,kind='paper'); d=Sketch(); rr=random.Random(3); [d.tube([(x:=(.5+.7*rr.random()),.03,z:=(rr.random()-.5)*1.2,.03),(x+.1,.05,z+.06,.035),(x+.18,.03,z+.02,.02)],5) for _ in range(8)]; m.add('root',d,'e8a0b8',ao=.2); c=Sketch(); P=[(-.1,.02),(-.1,1.25),(.0,1.4),(.12,1.25),(.12,.3),(.03,.2),(-.03,.3),(-.03,1.05)]; c.tube([(-.75+x*1.5,y+.02,-.55,.035) for x,y in P],7); m.add('root',c,gilt('7a88b8','eaf0ff')); return m
@piece('5','Far3')
def paperboat():
    m=solo('Far3','paper'); s=Sketch(); A=(-3.0,1.9,0); B_=(3.0,1.9,0)
    for z in(-1,1): s.sheet([[A,B_],[(-1.6,.2,.12*z),(1.6,.2,.12*z)]]); s.sheet([[A],[(-1.5,1.35,1.05*z),(-1.6,.2,.12*z)]]); s.sheet([[(-1.5,1.35,1.05*z),(1.5,1.35,1.05*z)],[(-1.6,.2,.12*z),(1.6,.2,.12*z)]]); s.sheet([[B_],[(1.5,1.35,1.05*z),(1.6,.2,.12*z)]]); s.sheet([[(0,4.2,0)],[(-1.5,1.35,.9*z),(1.5,1.35,.9*z)]]); s.sheet([[(0,4.2,0)],[(1.5,1.35,.9*z),(1.55,1.35,0)]]); s.sheet([[(0,4.2,0)],[(-1.5,1.35,.9*z),(-1.55,1.35,0)]])
    m.add('root',s,lambda p,n:mix('a9b4e0','ffffff',clamp(.55+.45*n.y+.35*n.x)),flat=True,ao=.4); f=Sketch(); f.tube([(0,4.1,0,.05),(0,5.2,0,.04)],6); m.add('root',f,'e8a42a'); f=Sketch(); f.sheet([[(0,5.2,0),(0,4.6,0)],[(.5,5.1,.12),(.5,4.62,.12)],[(1.0,4.88,0)]]); m.add('root',f,'e8556c',kind='cloth',ao=0); w=Sketch(); w.torus((0,.25,0),2.6,.07,seg=48,sides=6,squash=(1,.5)); w.torus((0,.2,0),3.4,.05,seg=48,sides=6,squash=(1,.5)); m.add('root',w,'8fb0f0',ao=0); return m
@piece('6','Decor4')
def windup():
    m=solo('Decor4','metal'); s=Sketch(); N=90; s.tube([(cos(tau*5*k/N)*(.42-.1*k/N),.14+1.25*k/N,sin(tau*5*k/N)*(.42-.1*k/N),.05) for k in range(N+1)],7); m.add('root',s,gilt('8a5a4a','f0c0a0')); b=Sketch(); b.lathe([(.6,0),(.6,.1),(.5,.14),(0,.15)],seg=26); b.lathe([(.4,1.38),(.42,1.5),(.1,1.54),(.08,1.75),(0,1.75)],seg=22); m.add('root',b,'7c3040',kind='gloss'); k=Sketch(); [k.torus((x,2.0,0),.24,.065,(pi/2,0,0),seg=24,sides=8) for x in(-.27,.27)]; k.ball((0,2.0,0),.2,seg=12); k.tube([(0,1.6,0,.06),(0,2.0,0,.06)],8); m.add('root',k,gilt()); return m
@piece('6','Decor5')
def stamp():
    m=solo('Decor5','gloss'); p=Sketch(); p.box((.12,.09,.1),(1.35,.16,.95),(0,.2,0)); m.add('root',p,gilt('5a5a78','c9cfe8'),bevel=.03); p=Sketch(); p.box((.12,.18,.1),(1.15,.05,.75),(0,.2,0)); m.add('root',p,'a8283c',bevel=.02,kind='cloth'); s=Sketch(); s.box((.05,.32,.08),(.8,.2,.5),(0,.25,.1)); m.add('root',s,'5a2a38',bevel=.04); h=Sketch(); h.lathe([(.12,.4),(.1,.6),(.16,.72),(.13,.86),(.24,1.12),(.26,1.3),(.16,1.44),(0,1.48)],(.03,0,.08),(0,0,.1),seg=24); m.add('root',h,lambda q,n:mix('7a3a30','d98a5a',clamp(.5+.5*n.y))); f=Sketch(); [f.box((-.8+.05*i,.02+.03*i,.45-.05*i),(.62,.02,.82),(0,.3+.25*i,0)) for i in range(4)]; m.add('root',f,'fffaf0',kind='paper'); r=Sketch(); r.torus((-.66,.125,.3),.17,.022,seg=22,sides=5); r.box((-.66,.13,.3),(.26,.015,.05),(0,.9,0)); m.add('root',r,'d9304a',ao=0,kind='paper'); return m
@piece('6','Far3')
def lastsand():
    m=solo('Far3','gloss'); g=Sketch(); g.lathe([(1.35,.6),(1.5,1.3),(1.1,2.3),(.25,3.0),(.25,3.15),(1.1,3.85),(1.5,4.85),(1.35,5.5)],seg=36); m.add('root',g,lambda p,n:mix('e8a98a','fff0dc',.5+.5*n.y),glow=.18); s=Sketch(); s.lathe([(0,2.35),(.5,1.75),(1.25,1.05),(1.33,.62),(0,.6)],seg=28); m.add('root',s,'ffb93e',glow=.55,kind='matte'); s=Sketch(); s.lathe([(.05,3.0),(.05,2.3)],seg=6); s.lathe([(.2,3.2),(.42,3.4),(0,3.36)],seg=16); m.add('root',s,'ffd66a',glow=.7,ao=0); w=Sketch(); [w.lathe([(1.85,y-.25),(1.95,y),(1.85,y+.25),(0,y+.25)],seg=36) for y in(.3,5.8)]; w.lathe([(0,.05),(1.85,.05)],seg=36); m.add('root',w,gilt()); p=Sketch(); 
    for j in range(5): a=tau*j/5+.2; p.lathe([(.1,.5),(.17,1.2),(.1,1.9),(.19,3.05),(.1,4.2),(.17,4.9),(.1,5.6)],(cos(a)*1.65,0,sin(a)*1.65),seg=10)
    m.add('root',p,'7c3040'); return m

def build(hour,shots=None):
    global HOUR,L
    HOUR=hour; L=LOOK[hour]; reset(); made=[]
    n=1+(['hub']+list('0123456')).index(hour)
    jobs=[('IsleS',lambda:isle('IsleS',n,size=4.0)),('IsleF',lambda:isle('IsleF',n+20,size=6.2,far=True)),('IsleM',lambda:isle('IsleM',n+20,size=6.2)),('Ring',lambda:isle('Ring',n+40,True,9.4)),('Slab',lambda:slab('Slab',seed=n)),('SlabMove',lambda:slab('SlabMove','move',n+3)),('SlabCrack',lambda:slab('SlabCrack','crack',n+5))]
    jobs+=[(names[0],fn) for names,fn in PIECES.get(hour,[])]
    if ONLY: jobs=[j for j in jobs if j[0] in ONLY or j[0]=='IsleM']
    x=0
    for name,fn in jobs:
        m=fn(); big=name.startswith('Isle') or name=='Ring'; print(name,flush=True)
        m.bake(20,.5 if big else (.8 if not name.startswith('Far') else 1.6),ground=name.startswith('Decor'))
        m.join(); o=[c for c in bpy.data.objects if c.parent==m.root and c.type=='MESH'][0]
        w=o.matrix_world.copy(); o.parent=None; o.name=name; o.data.name='land%s_%s'%(hour,name); bpy.data.objects.remove(m.root); made.append((name,o))
    print('land',hour,'triangles',sum(len(p.vertices)-2 for _,o in made for p in o.data.polygons),{n:sum(len(p.vertices)-2 for p in o.data.polygons) for n,o in made})
    if not ONLY: export(os.path.join(OUT,'land_%s.glb'%hour),[o for _,o in made])
    if shots:
        spots={'IsleM':(0,0,0,4.6),'IsleS':(-11,-1,-6,3.4),'Slab':(-5.6,.6,5,1),'SlabMove':(5.6,.6,5,1),'SlabCrack':(9.4,.9,3.4,1)}
        far={'Far0':(-14,-1,-16,1.3),'Far1':(-4,0,-19,1.3),'Far2':(6,0,-19,1.3),'Far3':(15,-1,-16,1.3)}
        for name,o in made:
            if name in spots: x,y,z,k=spots[name]
            elif name in far: x,y,z,k=far[name]
            elif name.startswith('Decor'): i=int(name[-1]); x,y,z,k=(-4.6+1.85*i,0,-1.6-1.0*(i in(1,2,3,4)),1)
            else: o.hide_render=True; continue
            o.location=V((x,y,z)); o.scale=(k,k,k)
        lamp('SUN',(-6,9,7),3.6,'fff0d8',.12,(0,0,0)); lamp('AREA',(8,6,8),300,'ffb8a0',5)
        sky={'hub':('5b4a9c','ffcf9c'),'0':('7d86d8','ffc3b4'),'1':('2f8fe0','fff0c2'),'2':('b0713f','ffc98f'),'3':('39406f','8f9bc4'),'4':('2a2060','7a5fa8'),'5':('cfd6f0','fff8f0'),'6':('5a2a40','ffb27a')}[hour]
        shoot(os.path.join(shots,'land_%s.png'%hour),(0,5.6,15),(0,.6,-1.5),38,(960,540),20,sky=sky)
if __name__=='__main__':
    a=sys.argv[1:]; shots=None
    if '--shots' in a: i=a.index('--shots'); shots=a[i+1]; a=a[:i]
    for h in a: build(h,shots)
