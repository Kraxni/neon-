"""Ground, ruins and far landmarks for every hour. One GLB per hour.

python lands.py 0 1 2 ... [--shots DIR]
Pieces are modelled at real size with their base at y=0, except isles, which
have a walkable top of radius 1 at y=0 and are scaled by the game.
"""
import sys, os
import numpy as np
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from forge import *
from flora import Bed,foliage
HERE=os.path.dirname(os.path.abspath(__file__)); OUT=os.path.join(HERE,'../../art/story')
B='d9566b'; BOOKS=['c94f5f','3f8f9e','dd9a3a','7a559c','7f9f55','e8d9b8']
LOOK={
 'hub':dict(turf='535873',turf2='383c56',rock='44465f',rock2='222439',path='83859b',path2='5e6179',trim='4a4460',leaf=['6a6f8c','8f8798'],glow='ffcf8a'),
 '0':dict(turf='857478',turf2='5b4f58',rock='54474f',rock2='2a2430',path='a2918d',path2='73646a',trim='5a4a50',leaf=['9c6450','c98a5e'],glow='ff8a4a'),
 '1':dict(turf='549089',turf2='32646c',rock='43697a',rock2='1f3444',path='97b8ae',path2='648a8d',trim='3f5f66',leaf=['5fa89a','a8d0b8'],glow='9ff0e0'),
 '2':dict(turf='74854c',turf2='4a5e3c',rock='625c4c',rock2='302f30',path='a49b7e',path2='776f5a',trim='564d3e',leaf=['7d8a46','b0a052'],glow='e8f08a'),
 '3':dict(turf='687b92',turf2='455570',rock='4d5873',rock2='252b42',path='9dabbd',path2='707d94',trim='434c66',leaf=['7488a0','a8b4c8'],glow='d0c8ff'),
 '4':dict(turf='57586c',turf2='3a3a4c',rock='3f3e4e',rock2='1d1c28',path='807f92',path2='585769',trim='554b5a',leaf=['63637c','8d8296'],glow='ffe0a0'),
 '5':dict(turf='bdb9c4',turf2='8f8a9a',rock='9a95a4',rock2='4a4656',path='c3bfca',path2='9a94a4',trim='68627a',leaf=['dcd7dc','aaa4b2'],glow='d0e4ff'),
 '6':dict(turf='846156',turf2='5a4342',rock='563f47',rock2='271c28',path='b0917a',path2='80645a',trim='55302f',leaf=['b0784a','d8a860'],glow='ffbe6a')}
OLD_BRASS=('3a342c','a2926c')
PIECES={}; HOUR='0'; L=LOOK['0']; ONLY=os.environ.get('ONLY','').split(',') if os.environ.get('ONLY') else []
def piece(hour,*names):
    def wrap(fn): PIECES.setdefault(hour,[]).append((names or (fn.__name__,),fn)); return fn
    return wrap
def nz(p,s=1.0,seed=0): return noise.noise(Vector((p[0]*s+seed*7.3,p[1]*s+seed*3.1,p[2]*s-seed*5.7)))
def clamp(x): return max(0,min(1,x))
R=random.Random(4)
# What still grows along the path in each hour, and how often it is sown.
FLORA={
 '0':dict(spire=['c98256'],wheat=['8a6a5c'],n=(3,9)),
 '1':dict(spire=['b6d6ca','c0a8b0'],cap=['7fa8a2'],n=(7,4)),
 '2':dict(cap=['b8ac88','8c745c'],spire=['c8c684'],n=(6,5)),
 '3':dict(wheat=['a8b0be'],spire=['aeaec6'],n=(12,3)),
 '4':dict(spire=['b4bed2','cdbb90'],cap=['7a7ea4'],n=(8,3)),
 '6':dict(wheat=['c8965a'],spire=['cf9a58'],n=(14,2))}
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
    kinds=[k for k in ('spire','cap','wheat') if k in fl]
    if spots and not far:
        for i,num in enumerate(fl['n']):
            kind=kinds[min(i,len(kinds)-1)]
            for g in range(int(num*(size/6.2)*(1 if not arena else .8))):
                x,z=rr.choice(spots)
                for q in range(3 if kind!='wheat' else 5):
                    u=x+(rr.random()-.5)*.5/size; v=z+(rr.random()-.5)*.5/size; r=math.hypot(u,v)
                    if r>.985 or r<lo: continue
                    lot=kind+str(rr.randrange(len(fl[kind])))
                    if kind=='spire': bed.spire(u,v,.20+.18*rr.random(),lot)
                    elif kind=='cap': bed.cap(u,v,.1+.12*rr.random(),.15+.12*rr.random(),lot)
                    else: bed.wheat(u,v,.42+.22*rr.random(),lot)
    for i in range(0 if far else int(3.4*size)):
        a=rr.random()*tau; d=(lo if not arena else .95)+(.98-lo)*rr.random(); bed.pebble(cos(a)*d,sin(a)*d,.1+.13*rr.random())
    top=lambda p,n:mix(L['turf2'],mix(L['turf'],L['leaf'][1 if len(L['leaf'])>1 else 0],.45),clamp(p.y*size*3.1+.12))
    paints={'grass':(top,{}),'stem':(mix(L['turf2'],L['leaf'][0],.55),{}),'stalk':('b9ad98',dict(soft=False,kind='skin')),
        'pebble':(lambda p,n:mix(L['rock2'],L['path'],clamp(.35+.6*n.y)),dict(soft=False,kind='stone'))}
    for k in kinds:
        for i,c in enumerate(fl[k]):
            paints[k+str(i)]=((lambda p,n,c=c:mix(c,'fff8ee',.25*clamp(n.y))),dict(soft=False,kind='gloss',glow=.12 if HOUR=='4' else 0) if k=='cap' else {'glow':.30 if k=='spire' else 0})
    bed.plant(m,paints)
def relics(m,seed,size,D,lip,radius):
    """What the rock closed over: bells, drums of columns, the hands of clocks."""
    rr=random.Random(seed*7+1); k=1/size; count=max(3,int(.8*size)); a0=rr.random()*tau; brass=Sketch(); st=Sketch()
    for i in range(count):
        a=a0+tau*(i+.5*rr.random())/count; y=-lip*2-D*(.12+.34*rr.random()); r=radius(a,y); out=-a+pi/2; z=(.55+.4*rr.random())*k*min(1.5,size/4.2); roll=rr.uniform(-.7,.7)
        push=lambda d:(cos(a)*(r+d*k),y,sin(a)*(r+d*k))
        if i%3==0: brass.lathe([(z*.9,-z*.7),(z*.78,-z*.5),(z*.55,z*.2),(z*.3,z*.6),(0,z*.68)],push(-.28*z*size),(roll+.8,out,roll),seg=20)
        elif i%3==1: st.lathe([(z*.55,-z*.9),(z*.55,z*.9)],push(.1),(pi/2+roll*.4,out,roll*.5),seg=12,wave=lambda b,y:1+.05*cos(b*12))
        else: brass.plate([(-z*.09,-z*.6),(z*.09,-z*.6),(z*.2,z*1.0),(0,z*2.0),(-z*.2,z*1.0)],z*.1,push(.1),(rr.uniform(-.4,.4),out,roll+pi/2))
    m.add('root',brass,gilt(*OLD_BRASS),ao=.7,kind='metal')
    if len(st.bm.verts): m.add('root',st,lambda p,n:mix(L['path2'],L['path'],.4+.5*n.y),ao=.7)
def isle(name,seed,arena=False,size=1.0,far=False):
    """size: how large the finished isle is, so details keep their scale."""
    m=Model(name); m.kind='stone'; seg=112 if far else 160; sk=Sketch(); bm=sk.bm; L_=L; h=HOUR
    D=1.05 if not arena else .8
    lip=.05/size**.3
    top=[.2,.4,.55,.7,.82,.92,.965] 
    if far: top=[.4,.75,.96]
    # A soft turf cushion rolls over the edge and hangs in rounded folds.
    rings=[(r,0.0,0) for r in top]+[(.995,-lip*.12,1),(1.014,-lip*.45,1),(1.02,-lip*.95,2),(1.008,-lip*1.45,2),(.982,-lip*1.62,2)]
    N=18 if far else 26
    for i in range(1,N+1): rings.append((None,-lip*1.5-(D-lip*1.5)*(i/N)**1.12,3))
    freq=2.1*size**.45
    def wall(a,y):
        d=(cos(a),sin(a)); u=(-y)/D; base=(1-u**1.55)*.95+.015
        p=Vector((d[0]*freq,y*freq*.9,d[1]*freq))
        v=noise.voronoi(p+Vector((seed*3.7,0,0)))[0]; q=clamp((v[1]-v[0])*1.5); round_=q*q*(3-2*q)
        # Long folds, as if it had once been poured, over boulders with their edges gone.
        run=abs(sin(a*(3+round(size**.5))+2.2*nz((d[0],y*.35,d[1]),1.5,seed)))**.7
        rr=base*(1+.13*nz((d[0]*1.3,y*.7,d[1]*1.3),1.1,seed)+.07*round_+.085*run*(.35+.65*u)-.07)
        return rr
    fold=[]
    for j in range(seg):
        a=tau*j/seg; q=nz((cos(a)*2.4*size**.4,0,sin(a)*2.4*size**.4),1.6,seed+9); w=abs(sin(a*round(4.3*size)+4*q))
        fold.append(.55+1.5*max(0,q+.25)*w**.6+.35*w)
    vr=[]
    for r,y,t in rings:
        row=[]
        for j in range(seg):
            a=tau*j/seg; d=(cos(a),sin(a))
            if t==3: rr=wall(a,y); yy=y+.035*nz((d[0],y,d[1]),1.6,seed+3)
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
        u=clamp(-p.y/D); band=.5+.5*sin(p.y*17/D+4*nz((p.x,p.y,p.z),1.3,seed))
        c=mix(L_['rock'],L_['rock2'],clamp(u*1.05+.2*nz((p.x,p.y,p.z),3,seed)))
        c=mix(c,L_['path2'],.26*band*(1-u)); return mix(c,L_['turf'],clamp(n.y-.3)*.7*(1-u))
    o=m.add('root',sk,paint,ao=.9,kind='stone')
    # Drops, where it ran furthest before it set.
    rr=random.Random(seed+31); dr=Sketch(); n=7 if far else 11
    for j in range(n):
        a=tau*(j+.6*rr.random())/n; y=-D*(.34+.42*rr.random()); q=wall(a,y)*.80; l=D*(.20+.30*rr.random())*(1.25-.5*q); k=(.105+.05*rr.random())*(.55+.6*(1+y/D))
        x,z=cos(a)*q,sin(a)*q; dr.tube([(x*(1-.10*t),y+l*(.30-1.35*t),z*(1-.10*t),max(.004,k*((1-t)**.62)*(1+.10*sin(t*9+j)))) for t in [i/7 for i in range(8)]],12 if far else 14)
    m.add('root',dr,paint,ao=.9,kind='stone')
    if h!='5':
        # Rock below, turf wherever something could grow.
        me=o.data; uv=me.uv_layers['UVMap'].data; turf=(KINDS.index('leaf' if h!='hub' else 'stone')+.5)/8
        for q in me.polygons:
            r=math.hypot(q.center.x,q.center.y)
            if q.normal.z>.45 and q.center.z>-lip*1.6 or r>.985 and q.center.z>-lip*3.4:
                for k in q.loop_indices: uv[k].uv=(turf,.5)
    if far: sow(m,size,seed,.3,False,True); return m
    lim=.9 if arena else .47
    if True:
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
                    K=max(2,int(26/n)+1); c=.15/size; A=c/max(.05,r1)
                    # Corners are worn round.
                    line=[((r0+gap/2)*cos(a),(r0+gap/2)*sin(a)) for a in [a0+A+(a1-a0-2*A)*k/K for k in range(K+1)]]+[((r0+gap/2+c*.6)*cos(a1),(r0+gap/2+c*.6)*sin(a1)),((r1-gap/2-c)*cos(a1),(r1-gap/2-c)*sin(a1))]
                    line+=[((r1-gap/2-c*.28)*cos(a1-A*.28),(r1-gap/2-c*.28)*sin(a1-A*.28))]+[((r1-gap/2)*cos(a),(r1-gap/2)*sin(a)) for a in [a1-A-(a1-a0-2*A)*k/K for k in range(K+1)]]+[((r1-gap/2-c*.28)*cos(a0+A*.28),(r1-gap/2-c*.28)*sin(a0+A*.28))]+[((r1-gap/2-c)*cos(a0),(r1-gap/2-c)*sin(a0)),((r0+gap/2+c*.6)*cos(a0),(r0+gap/2+c*.6)*sin(a0))]
                cx=sum(p[0] for p in line)/len(line); cz=sum(p[1] for p in line)/len(line); far_=max(math.hypot(x-cx,z-cz) for x,z in line); loops=[]
                for inset,up in ((0,-.18),(.004/size,.42),(.035/size,.74),(.09/size,.93),(.20/size,1.0)):
                    f=1-inset/far_; loops.append([s.bm.verts.new(V((cx+(x-cx)*f,y*up,cz+(z-cz)*f))) for x,z in line])
                c=len(line)
                for A_,B_ in zip(loops,loops[1:]):
                    for k in range(c): l=(k+1)%c; s.bm.faces.new((A_[k],A_[l],B_[l],B_[k]))
                s.bm.faces.new(loops[-1])
            r0=r1; ring+=1; marks.append(r1)
        for i,s in enumerate(ps):
            if len(s.bm.verts):
                base=mix(L_['path'],L_['path2'],[0,.2,.4,.62,.85][i]); m.add('root',s,lambda p,n,b=base:mix(mix(b,L_['trim'],.10+.18*nz((p.x,0,p.z),5,seed)),'fff4dc',.16*clamp(p.y/hh-.62)),ao=.85,kind='stone')
        # The middle stone is a clock without hands: that is the whole trouble.
        s=Sketch(); R0=marks[0]*.8; y=hh*1.02
        s.torus((0,y,0),R0,.022/size,seg=40,sides=5)
        for j in range(12): a=tau*j/12; l=(.2 if j%3==0 else .1)/size; s.box((sin(a)*R0*.8,y,-cos(a)*R0*.8),((.05 if j%3==0 else .035)/size,.03/size,l),(0,-a,0))
        s.ball((0,y,0),(.13/size,.06/size,.13/size),seg=12); m.add('root',s,gilt(*OLD_BRASS) if h!='5' else '4a4656',ao=.3)
        # Clock hours inlaid in brass around the paving.
        s=Sketch(); br=lim+w*.45
        s.torus((0,.01/size,0),br,.07/size,seg=84,sides=7)
        for j in range(12):
            a=tau*j/12; big=j%3==0; l=(.5 if big else .28)/size; s.box((sin(a)*(br+l*.75),.03/size,-cos(a)*(br+l*.75)),((.2 if big else .11)/size,.08/size,l),(0,-a,0))
            if big: s.ball((sin(a)*(br+l*1.35),.03/size,-cos(a)*(br+l*1.35)),(.24/size,.12/size,.24/size),seg=10)
        m.add('root',s,gilt(*OLD_BRASS) if h!='5' else '4a4656',ao=.5,bevel=.012/size)
    sow(m,size,seed,lim,arena,far); relics(m,seed,size,D,lip,wall)
    # Hanging pieces under the lip.
    rr=random.Random(seed+5); s=Sketch(); lv=Sketch()
    if h in '12':
        for i in range(int(8*size**.7)):
            a=rr.random()*tau; r=.965; ln=(.7+1.7*rr.random())/size; pts=[(cos(a+.03*sin(k*1.7))*(r+.02),-lip*.8-ln*k/5,sin(a+.03*sin(k*1.7))*(r+.02),.04/size*(1-k/6.5)) for k in range(6)]
            s.tube(pts,5)
            for k in range(1,6):
                x,y,z,_=pts[k]; b=a+(1 if k%2 else -1)*.9; q=.17/size*(1.15-k*.12)
                frond(lv,(x,y,z),b,q*1.15)
        m.add('root',s,lambda p,n:mix(L_['turf2'],L_['leaf'][0],.4+.5*n.y),ao=.4,kind='stone'); m.add('root',lv,lambda p,n:mix(L_['turf2'],L_['leaf'][0],.75),ao=.15,kind='stone')
    return m
def pillow(s,line,y0,y1,soft=.05):
    """One worn stone or plank: straight sides, a round shoulder, a flat top."""
    cx=sum(p[0] for p in line)/len(line); cz=sum(p[1] for p in line)/len(line); loops=[]; rx=max(abs(x-cx) for x,z in line); rz=max(abs(z-cz) for x,z in line)
    for inset,up in ((0,0),(0,.55),(soft*.12,.76),(soft*.45,.93),(soft*1.1,1.0)):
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
    """3.2 x 3.2 stepping stone, top at y=0: one old slab, worn round, with a dull line let into it."""
    m=Model(name); m.kind='stone'; rr=random.Random(seed); W=1.6; crack=kind=='crack'; s=[Sketch() for _ in range(3)]
    base=mix(L['path'],L['rock'],.45) if crack else L['path']; E=W-.02
    # Two or three great flags to a step, never quite level with each other.
    zs=[-E,E*(.1+.3*(rr.random()-.5)),E]
    for z0,z1 in zip(zs,zs[1:]):
        cuts=[-E,E*(rr.random()-.5)*.8,E]
        for x0,x1 in zip(cuts,cuts[1:]):
            line=[]
            for (ax,az),(bx,bz) in zip([(x0,z0),(x1,z0),(x1,z1),(x0,z1)],[(x1,z0),(x1,z1),(x0,z1),(x0,z0)]):
                for t in (.07,.3,.52,.75,.93):
                    k=.035*nz((ax+t*(bx-ax),0,az+t*(bz-az)),3.1,seed); line.append((ax+t*(bx-ax)+k,az+t*(bz-az)-k))
            cx,cz=(x0+x1)/2,(z0+z1)/2; g=.024/max(.4,min(x1-x0,z1-z0)); line=[(cx+(x-cx)*(1-g*2),cz+(z-cz)*(1-g*2)) for x,z in line]
            pillow(s[rr.randrange(3)],line,-.42,-.03*rr.random()-(.07*rr.random() if crack else 0),.1)
    for i in range(3):
        if len(s[i].bm.verts): m.add('root',s[i],lambda p,n,i=i:mix(mix(mix(base,L['path2'],.08+.26*i),L['turf'],.45*clamp(n.y)*clamp(.2+1.3*nz((p.x,0,p.z),1.1,seed+3))),L['rock2'],clamp(-p.y*1.2)),ao=1)
    if not crack:
        g=Sketch(); g.torus((0,-.004,0),1.02,.028,seg=48,sides=5)
        for j in range(12): a=tau*j/12; g.box((sin(a)*.88,-.004,-cos(a)*.88),(.03,.04,.2 if j%3==0 else .1),(0,-a,0))
        m.add('root',g,gilt(*OLD_BRASS) if HOUR!='5' else '4a4656',ao=.3)
    u=Sketch()
    if kind=='move':
        # What lifts it: a dark bell hung upside down, still warm inside.
        u.lathe([(1.12,-.36),(1.0,-.55),(.72,-.95),(.42,-1.35),(.2,-1.5),(0,-1.55)],seg=28); m.add('root',u,gilt('2a2622','827454'),bevel=.0)
        u=Sketch(); u.torus((0,-.46,0),1.08,.05,seg=36,sides=6); u.ball((0,-1.62,0),.2,seg=12); m.add('root',u,L['glow'],glow=.7,ao=0,kind='gloss')
    else:
        u.lathe([(1.4,-.36),(1.34,-.50),(1.22,-.66),(1.05,-.84),(.88,-1.04),(.73,-1.27),(.58,-1.52),(.44,-1.80),(.31,-2.08),(.20,-2.34),(.10,-2.54),(.0,-2.64)] if not crack else [(1.3,-.36),(1.18,-.48),(1.0,-.62),(.76,-.78),(.48,-.93),(.2,-1.03),(0,-1.07)],seg=40,wave=lambda a,y:1+.13*sin(a*3+y*2.4+seed)+.05*sin(a*7+y*3+seed)); m.add('root',u,lambda p,n:mix(mix(L['rock'],L['path2'],.2*(.5+.5*sin(p.y*7))),L['rock2'],clamp(-p.y*.5)))
        if crack:
            c=Sketch()
            for j in range(6): a=tau*j/6+.5; c.tube([(.1*j-.25,-.02,.05*j,.03),(cos(a)*.5,-.02,sin(a)*.6,.03),(cos(a+.35)*.95,-.02,sin(a+.35)*.95,.024),(cos(a+.2)*1.45,-.03,sin(a+.2)*1.45,.01)],4)
            m.add('root',c,mix(L['rock2'],'0c0a14',.5),ao=0)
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
        a=rr.random()*tau; d=spread*rr.random(); z=size*(.5+rr.random()); s.ball((cos(a)*d,z*.25,sin(a)*d),(z*1.3,z,z*1.1),(rr.random(),rr.random()*6,0),seg=18)
    m.add('root',rough(s,seed,.10*size,2.2/size),lambda p,n:mix(L['rock2'],L['rock'],clamp(.4+.6*n.y)),kind='stone')

# ---- What is left standing -------------------------------------------------
def worn(seed=0,dust=.75,deep=.9):
    """Old stone: darker at the foot, stained in long runs, and whatever fell on the hour lies on top of it."""
    def f(p,n):
        c=mix(L['path2'],L['path'],clamp(.42+.5*nz((p.x,p.y*.35,p.z),1.7,seed)+.18*n.y)); c=mix(c,L['rock2'],deep*clamp(.55-p.y*.42)*.7)
        c=mix(c,L['rock2'],.42*clamp(nz((p.x*3.2,p.y*.25,p.z*3.2),1.5,seed+4)*2.2-.15)); return mix(c,mix(L['turf'],L['leaf'][1],.25),dust*clamp((n.y-.35)*1.7)*clamp(.6+1.2*nz((p.x,p.y,p.z),2.1,seed)))
    return f
def brass(): return gilt(*OLD_BRASS)
def rough(s,seed,k=.035,f=2.3):
    """Nothing here is straight any more."""
    for v in s.bm.verts:
        p=(v.co.x,v.co.z,-v.co.y); v.co+=Vector((nz(p,f,seed),nz(p,f,seed+2),nz(p,f,seed+5)*.5))*k
    return s
def drum(s,x,z,y0,y1,r,flutes=14,lean=(0,0),seg=28,top=None):
    s.lathe([(r*1.02,y0),(r,y0+.04),(r*.97,(y0+y1)/2),(r*.94 if top is None else top,y1)],(x+lean[0],0,z+lean[1]),seg=seg,wave=lambda a,y:1-.045*abs(sin(a*flutes/2)))
def column(m,h,r=.3,seed=1,broken=True,x=0,z=0,cap=True):
    rr=random.Random(seed); s=Sketch(); s.box((x,.09,z),(r*3.0,.2,r*3.0)); s.lathe([(r*1.42,.19),(r*1.42,.27),(r*1.18,.34),(r*1.22,.40),(r*1.0,.46)],(x,0,z),seg=24); n=max(1,int(h/.8)); y=.46; off=[0,0]
    for i in range(n):
        d=(h-.46)/n; drum(s,x,z,y,y+d-.015,r,14,tuple(off)); y+=d; off=[off[0]+(rr.random()-.5)*.07*r/.3,off[1]+(rr.random()-.5)*.07*r/.3]
    if broken: s.cut((x,h*.93,z),(.5*(rr.random()-.5),1,.75*(rr.random()-.5))); bmesh.ops.holes_fill(s.bm,edges=[e for e in s.bm.edges if e.is_boundary],sides=0)
    elif cap: s.lathe([(r*.96,h),(r*1.1,h+.08),(r*1.45,h+.2),(r*1.5,h+.24)],(x+off[0],0,z+off[1]),seg=24); s.box((x+off[0],h+.31,z+off[1]),(r*3.1,.16,r*3.1))
    m.add('root',rough(s,seed),worn(seed),bevel=.02); return m
def boulder(s,p,size,rot=(0,0,0),seed=0,seg=20,square=.42):
    """A block that has been rained on until only the idea of its corners is left."""
    M=TO@Matrix.Translation(p)@turn(rot); made_=bmesh.ops.create_uvsphere(s.bm,u_segments=seg,v_segments=max(8,seg*2//3),radius=1)['verts']; e=1-square
    for v in made_:
        q=[math.copysign(abs(c)**e,c) for c in v.co]; k=1+.13*nz(q,1.1,seed)+.05*nz(q,2.4,seed+3); v.co=M@Vector([c*k*t*.5*.94 for c,t in zip(q,size)])
def rubble(m,seed,n=5,spread=.8,size=.3):
    rr=random.Random(seed); s=Sketch()
    for i in range(n): a=rr.random()*tau; d=spread*(.55+.45*rr.random()); z=size*(.5+rr.random()); boulder(s,(cos(a)*d,z*.24,sin(a)*d),(z*1.25,z*.78,z*.98),(rr.random()*.7,rr.random()*6,rr.random()*.5),seed+i)
    m.add('root',s,worn(seed+3))
def twig(s,p,d,l,r,depth,rr,kink=.55,lift=.25,ends=None,shrink=.7):
    pts=[]; q=Vector(p); d=Vector(d).normalized(); n=5
    for i in range(n+1): pts.append((q.x,q.y,q.z,r*(1-.42*i/n))); d=(d+Vector((rr.random()-.5,(rr.random()-.5)*.6+lift*.25,rr.random()-.5))*kink*.6).normalized(); q=q+d*l/n
    s.tube(pts,max(5,min(9,int(4+r*30)))); tip=pts[-1]
    if depth<=0:
        if ends is not None: ends.append((tip[0],tip[1],tip[2],d))
        return
    for j in range(2 if depth>1 or rr.random()<.7 else 3):
        a=rr.random()*tau; side=Vector((cos(a),lift+.35*rr.random(),sin(a))); twig(s,tip[:3],(d*.75+side*.75),l*shrink*(.8+.4*rr.random()),tip[3]*.86,depth-1,rr,kink,lift,ends,shrink)
def bare(m,h,seed,r=.2,depth=3,bend=(0,0),col=None,vein=None,kink=.55,lift=.25,ends=None):
    """A tree nobody told that it was over."""
    rr=random.Random(seed); s=Sketch(); base=[]; q=Vector((0,-.05,0)); d=Vector((bend[0]*.35,1,bend[1]*.35)).normalized(); n=7
    for i in range(n+1): base.append((q.x,q.y,q.z,r*(1.35 if i==0 else 1.0)*(1-.055*i))); d=(d+Vector(((rr.random()-.5)*.35+bend[0]*.12,.05,(rr.random()-.5)*.35+bend[1]*.12))).normalized(); q=q+d*h*.55/n
    s.tube(base,12); tip=base[-1]
    for j in range(5): a=tau*j/5+seed; s.tube([(cos(a)*r*.5,.3,sin(a)*r*.5,r*.5),(cos(a)*r*1.9,.07,sin(a)*r*1.9,r*.32),(cos(a+.3)*r*3.6,-.05,sin(a+.3)*r*3.6,r*.08)],6)
    for j in range(3): a=tau*j/3+seed*1.7; twig(s,tip[:3],(cos(a)*.9+bend[0],.75,sin(a)*.9+bend[1]),h*.3,tip[3]*.78,depth-1,rr,kink,lift,ends)
    lo,hi=col or (L['rock2'],mix(L['rock'],L['path2'],.4)); m.add('root',s,lambda p,n:mix(lo,hi,clamp(.35+.6*nz((p.x*6,p.y*.9,p.z*6),2.2,seed)+.3*n.y)),kind='stone',ao=.8)
    if vein:
        v=Sketch()
        for j in range(4): a=tau*j/4+seed*.6; v.tube([(b[0]+cos(a+.16*i)*b[3]*.93,b[1],b[2]+sin(a+.16*i)*b[3]*.93,.022*(1-.1*i)*(r/.2)) for i,b in enumerate(base[1:7])],5)
        m.add('root',v,vein,glow=.95,ao=0,kind='gloss')
    return base
def flame(m,p,h=.3,w=.12,glow=.95,col=None):
    s=Sketch(); s.lathe([(0,-.02),(w*.8,h*.12),(w,h*.3),(w*.55,h*.68),(0,h)],p,seg=10); m.add('root',s,col or L['glow'],glow=glow,ao=0,kind='gloss')
def wax(m,spots,seed=1,lit=.6,col=('8a7f7a','d8cbb8')):
    rr=random.Random(seed); s=Sketch(); f=Sketch()
    for x,y,z,h,r in spots:
        s.lathe([(r*1.7,y-.01),(r*1.25,y+.05),(r*1.02,y+.12),(r,y+h*.8),(r*1.12,y+h),(r*.7,y+h-.03),(0,y+h-.03)],(x,0,z),seg=12,wave=lambda a,q:1+.07*sin(a*3+x*9))
        if rr.random()<lit: f.lathe([(0,0),(r*.42,.05),(r*.5,.1),(r*.25,.2),(0,.3)],(x,y+h-.02,z),seg=8)
    m.add('root',s,lambda p,n:mix(col[0],col[1],clamp(.35+.6*n.y+p.y*.2)),kind='skin',ao=.8)
    if len(f.bm.verts): m.add('root',f,L['glow'],glow=.95,ao=0,kind='gloss')
def hand(m,h,seed=1,lean=(.12,0,.22),p=(0,0,0),sink=.18):
    """The hand of some enormous clock, fallen point first."""
    s=Sketch(); w=h*.055; o=[(0,-h*sink),(w*.9,h*.02),(w*1.05,h*.42),(w*.55,h*.5),(w*2.1,h*.62),(w*1.0,h*.70),(w*.45,h*.74),(w*.45,h*.88),(w*1.3,h*.95),(0,h*1.02)]
    s.plate(o+[(-x,y) for x,y in o[-2:0:-1]],w*.55,p,lean); m.add('root',s,brass(),bevel=.018,kind='metal')
    q=turn(lean); r=Sketch(); c=Matrix.Translation(p)@q@Vector((0,h*.62,0)); r.torus(tuple(c),w*1.35,w*.28,(lean[0]+pi/2,lean[1],lean[2]),seg=20,sides=6); m.add('root',r,brass(),kind='metal')
def veil(m,h,seed=1,pose='stand',head=True,k=None,paint=None,face=True):
    """A figure somebody covered. Nobody has carved what is underneath."""
    s=Clay(.09*h/2); u=h/2.0; bow={'stand':(.0,.0),'kneel':(.10,.24),'mourn':(.0,.20),'haul':(-.10,-.22)}[pose]; low=pose=='kneel'
    top=1.30 if low else 1.82; f=bow[1]
    s.limb([(0,.02*u,-.05*u,.42*u),(0,.45*u,0,.33*u),(0,(top-.55)*u,f*.4*u,.26*u)]); s.ball((0,(top-.42)*u,f*.6*u),(.66*u,.34*u,.44*u))
    if low: s.limb([(-.18*u,.12*u,.1*u,.24*u),(-.17*u,.22*u,.52*u,.18*u)]); s.limb([(.18*u,.12*u,.1*u,.24*u),(.17*u,.22*u,.52*u,.18*u)])
    if head: s.ball((0,(top-.05)*u,(f+.03)*u),(.36*u,.46*u,.40*u),(f*.9,0,0)); s.limb([(0,(top-.32)*u,f*.7*u,.15*u),(0,(top-.1)*u,f*u,.15*u)])
    if pose=='haul': s.limb([(-.28*u,(top-.42)*u,f*u,.10*u),(-.22*u,(top-.1)*u,.38*u,.08*u),(-.06*u,(top+.28)*u,.46*u,.06*u)]); s.limb([(.28*u,(top-.42)*u,f*u,.10*u),(.22*u,(top-.3)*u,.42*u,.08*u),(.05*u,(top-.02)*u,.50*u,.06*u)])
    elif pose=='mourn': s.limb([(-.30*u,(top-.44)*u,f*.5*u,.11*u),(-.24*u,(top-.62)*u,.34*u,.09*u),(-.05*u,(top-.28)*u,.40*u,.07*u)]); s.limb([(.30*u,(top-.44)*u,f*.5*u,.11*u),(.24*u,(top-.62)*u,.34*u,.09*u),(.05*u,(top-.28)*u,.40*u,.07*u)])
    else: s.limb([(-.30*u,(top-.44)*u,f*.5*u,.11*u),(-.26*u,(top-.82)*u,.22*u,.09*u),(-.04*u,(top-.86)*u,.34*u,.07*u)]); s.limb([(.30*u,(top-.44)*u,f*.5*u,.11*u),(.26*u,(top-.82)*u,.22*u,.09*u),(.04*u,(top-.86)*u,.34*u,.07*u)])
    def folds(p,d):
        a=np.arctan2(p[0],p[2]); w=np.clip(1.15-p[1]/(top*u),0,1); return d-.030*u*w*(np.abs(np.sin(a*6.5+1.3*np.sin(p[1]*2.2/u+seed)+seed))-.4)-.008*u*np.sin(p[1]*9/u+a*2)*np.clip(p[1]/u-.3,0,1)
    s.op(folds); m.form('root',s,None,.028*u,max(900,int(1500*min(1.6,u))),paint or worn(seed,.55,.7),0,'stone',1.0,even=3)
def plinth(m,w,h,seed=1):
    s=Sketch(); s.box((0,h*.14,0),(w*1.25,h*.28,w*1.25)); s.box((0,h*.6,0),(w,h*.8,w)); s.box((0,h*.97,0),(w*1.14,h*.14,w*1.14)); m.add('root',rough(s,seed,.02),worn(seed),bevel=.03)
def lift(m,y):
    """Everything made so far goes up by y."""
    for q in m.parts: q['o'].data.transform(Matrix.Translation((0,0,y)))
def bell(m,p,r,rot=(0,0,0),tongue=False,crack=True):
    s=Sketch(); s.lathe([(r*.86,0),(r*1.0,.02*r),(r*.98,.12*r),(r*.80,.40*r),(r*.66,.85*r),(r*.60,1.25*r),(r*.46,1.48*r),(r*.16,1.60*r),(r*.14,1.74*r),(0,1.76*r)],p,rot,seg=36); s.lathe([(r*.86,.0),(r*.70,.36*r),(r*.55,1.2*r),(0,1.35*r)],p,rot,seg=28); m.add('root',s,brass(),kind='metal')
    q=Matrix.Translation(p)@turn(rot); b=Sketch()
    for y,k in ((.16,.965),(.46,.79),(1.2,.625)): c=q@Vector((0,y*r,0)); b.torus(tuple(c),r*k,r*.028,rot,seg=36,sides=5)
    m.add('root',b,gilt('5a4e38','cbb888'),kind='metal')
def gallows(m,w,h,t=.16,seed=1):
    s=Sketch()
    for x in(-w/2,w/2): s.box((x,h/2,0),(t,h,t)); s.box((x,.09,0),(t*2.4,.18,t*3.4)); s.box((x*.78,h-.26*h/2,0),(t*.6,h*.32,t*.6),(0,0,.8*(1 if x<0 else -1)))
    s.box((0,h,0),(w+t*3.4,t*1.2,t*1.3)); m.add('root',rough(s,seed,.02),lambda p,n:mix(mix(L['rock2'],L['trim'],.55),L['path2'],clamp(.25+.5*nz((p.x*2,p.y*.6,p.z*2),3,seed)+.25*n.y)),bevel=.02,kind='stone')
def chainlet(s,a,b,sag=.3,r=.06,n=0):
    # Long links, each through the last and a quarter turn round from it.
    A,B=Vector(a),Vector(b); n=n or max(3,round((B-A).length*(1+sag*sag*2)/(r*1.86))); pts=[A.lerp(B,i/n)-Vector((0,sag*4*(i/n)*(1-i/n),0)) for i in range(n+1)]
    for i in range(n):
        d=(pts[i+1]-pts[i]).normalized(); c=(pts[i]+pts[i+1])/2; side=d.cross(Vector((0,0,1)) if abs(d.z)<.8 else Vector((1,0,0))).normalized(); up=side if i%2 else d.cross(side).normalized(); w=d.cross(up)
        M=Matrix((d,up,w)).transposed(); s.torus(tuple(c),r*.74,r*.21,tuple(M.to_euler('YXZ')),seg=16,sides=6,squash=(1.58,1))
def ring(m,R,t,gap=(.9,1.7),seed=1,at=(0,0,0),rot=(0,0,0),teeth=True,sink=.12,glyph=True):
    """The face of a clock that was once a gate. Part of it is missing."""
    s=Sketch(); n=30; M=Matrix.Translation(at)@turn(rot); mid=R*(1-sink)
    for i in range(n):
        a=tau*i/n; 
        if gap and gap[0]<a<gap[1]: continue
        c=M@Vector((sin(a)*R,mid+cos(a)*R,0)); s.box(tuple(c),(tau*R/n*.97,t*1.15,t),(rot[0],rot[1],rot[2]-a))
    m.add('root',rough(s,seed,.03*R/2),worn(seed),bevel=.03*t)
    b=Sketch()
    for j in range(12):
        a=tau*j/12
        if gap and gap[0]-.05<a<gap[1]+.05: continue
        c=M@Vector((sin(a)*(R-t*.62),mid+cos(a)*(R-t*.62),t*.02)); l=t*(1.1 if j%3==0 else .6); b.box(tuple(c),(t*.22,l,t*.5),(rot[0],rot[1],rot[2]-a))
    m.add('root',b,brass(),kind='metal')
def arch(m,w,h,t=.5,seed=1,broken=0,x=0):
    s=Sketch()
    for sx in(-1,1):
        n=max(3,int(h*.62/.5))
        for i in range(n): s.box((x+sx*w/2,h*.62*(i+.5)/n,0),(t*(1.06 if i==0 else 1),h*.62/n*.97,t*1.1),(0,.04*sin(i*3+seed),0))
        s.box((x+sx*w/2,h*.64,0),(t*1.35,t*.3,t*1.4))
    k=11
    for i in range(k):
        a=pi*(i+.5)/k
        if broken and i in range(k-broken,k): continue
        s.box((x+cos(a)*w/2,h*.67+sin(a)*w/2,0),(t*.96,pi*w/2/k*1.02,t*1.0),(0,0,a))
    m.add('root',rough(s,seed,.04),worn(seed),bevel=.035)
def obelisk(m,h,w,seed=1,rune=True,lean=(0,0,0),p=(0,0,0),broken=False):
    s=Sketch(); s.box((p[0],.1,p[2]),(w*1.9,.24,w*1.9)); T=Matrix.Translation(p)@turn(lean); rows=[]
    for y,k in ((0,1.0),(h*.86,.72),(h,.04 if not broken else .7)): rows.append([tuple(T@Vector((sx*w*.5*k,y,sz*w*.5*k))) for sx,sz in((-1,-1),(1,-1),(1,1),(-1,1),(-1,-1))])
    s.sheet(rows); bmesh.ops.remove_doubles(s.bm,verts=s.bm.verts[:],dist=.0005); m.add('root',rough(s,seed,.03),worn(seed),bevel=.02)
    if rune:
        g=Sketch(); rr=random.Random(seed)
        for i in range(int(h/.42)-1):
            y=.5+i*.4; k=1-.28*y/(h*.86)
            if rr.random()<.2: continue
            c=T@Vector((0,y,w*.5*k+.004)); kind_=rr.randrange(4)
            if kind_==0: g.torus(tuple(c),w*.15,w*.022,(pi/2+lean[0],lean[1],lean[2]),seg=14,sides=4)
            elif kind_==1: g.box(tuple(c),(w*.34,w*.05,.02),lean); g.box(tuple(T@Vector((0,y+w*.12,w*.5*k+.004))),(w*.05,w*.26,.02),lean)
            elif kind_==2: g.box(tuple(c),(w*.05,w*.36,.02),(lean[0],lean[1],lean[2]+.5)); g.box(tuple(c),(w*.05,w*.36,.02),(lean[0],lean[1],lean[2]-.5))
            else: [g.box(tuple(T@Vector((0,y+q*w*.13,w*.5*k+.004))),(w*(.34-.1*abs(q)),w*.045,.02),lean) for q in(-1,0,1)]
        m.add('root',g,L['glow'],glow=.72,ao=0,kind='gloss')
def cairn(m,seed,n=6,r=.5,light=True):
    rr=random.Random(seed); s=Sketch(); y=0
    for i in range(n): k=r*(1-.115*i)*(.88+.2*rr.random()); h=k*(.42+.16*rr.random()); s.ball(((rr.random()-.5)*.12,y+h*.45,(rr.random()-.5)*.12),(k*2,h,k*1.7),((rr.random()-.5)*.16,rr.random()*6,(rr.random()-.5)*.16),seg=14); y+=h*.82
    m.add('root',rough(s,seed,.05,2),worn(seed),kind='stone'); 
    if light: flame(m,(0,y-.02,0),.34,.1)
def bowl(m,p,r,h,fill=None,seed=1):
    s=Sketch(); s.lathe([(r*.62,p[1]),(r*.66,p[1]+.06),(r*.3,p[1]+h*.18),(r*.24,p[1]+h*.45),(r*.42,p[1]+h*.6),(r*.92,p[1]+h*.82),(r,p[1]+h),(r*.9,p[1]+h),(r*.78,p[1]+h*.86),(0,p[1]+h*.8)],(p[0],0,p[2]),seg=32); m.add('root',rough(s,seed,.025),worn(seed))
    if fill: q=Sketch(); q.lathe([(r*.88,p[1]+h*.93),(0,p[1]+h*.945)],(p[0],0,p[2]),seg=28); m.add('root',q,fill[0],glow=fill[1],ao=0,kind='gloss')
def cloth(m,x0,x1,y0,y1,z,seed,col,torn=.35,wind=.25):
    rr=random.Random(seed); n=9; k=8; rows=[]; cut=[torn*rr.random() for _ in range(n+1)]
    for i in range(k+1):
        t=i/k; row=[]
        for j in range(n+1): u=j/n; f=t*(1-cut[j]); row.append((x0+(x1-x0)*u+wind*t*t*.5,y1+(y0-y1)*f,z+wind*(.3*sin(u*7+t*4+seed)*t+.55*t*t)))
        rows.append(row)
    a=Sketch(); a.sheet(rows); a.sheet([[(p[0],p[1],p[2]-.02) for p in r[::-1]] for r in rows]); m.add('root',a,lambda p,n:mix(col[0],col[1],clamp((p.y-y0)/(y1-y0))),kind='cloth',ao=.5)
def hourglass(m,h,seed=1,sand=.8,tilt=(0,0,0)):
    s=Sketch(); r=h*.3
    for y in(.0,h*.94): s.lathe([(r*1.1,y),(r*1.14,y+h*.03),(r*1.02,y+h*.07)],seg=28)
    m.add('root',rough(s,seed,.02),worn(seed)); p=Sketch()
    for j in range(4): a=tau*j/4+.4; p.lathe([(.05*h,h*.06),(.026*h,h*.2),(.03*h,h*.5),(.026*h,h*.8),(.05*h,h*.95)],(cos(a)*r*.9,0,sin(a)*r*.9),seg=8)
    m.add('root',p,brass(),kind='metal'); g=Sketch(); g.lathe([(r*.72,h*.08),(r*.78,h*.2),(r*.5,h*.4),(r*.08,h*.49),(r*.08,h*.51),(r*.5,h*.6),(r*.78,h*.8),(r*.72,h*.93)],seg=28); m.add('root',g,mix(L['turf'],L['glow'],.35),glow=.12,kind='gloss')
    q=Sketch(); q.lathe([(r*.80,h*.09),(r*.82,h*.17),(0,h*.09+h*.22*sand)],seg=24); m.add('root',q,L['glow'],glow=.6,ao=0,kind='gloss')
def sphere_rings(m,c,R,seed=1,core=True):
    s=Sketch()
    for i,(rx,rz) in enumerate(((0,.4),(pi/2,.2),(1.1,1.2),(.5,-.9))): s.torus(c,R*(1-.045*i),R*.022,(rx,.6*i,rz),seg=48,sides=6)
    s.tube([(c[0]-R*.62,c[1]-R*.98,c[2],R*.018),(c[0]+R*.62,c[1]+R*.98,c[2],R*.018)],6); m.add('root',s,brass(),kind='metal')
    if core: b=Sketch(); b.ball(c,R*.36,seg=18); m.add('root',b,L['glow'],glow=.7,ao=0,kind='gloss')
def door(m,w,h,seed=1,ajar=.6,light=True):
    s=Sketch(); t=w*.16
    for x in(-1,1): s.box((x*(w/2+t/2),h/2,0),(t,h,t*1.5))
    s.box((0,h+t*.5,0),(w+t*3,t,t*1.7)); s.box((0,.05,.1),(w+t*4,.12,t*3.4)); m.add('root',rough(s,seed,.02),worn(seed),bevel=.02)
    d=Sketch(); M=Matrix.Translation((-w/2,0,0))@turn((0,-ajar,0)); d.box(tuple(M@Vector((w/2,h/2,0))),(w*.98,h*.98,.07),(0,-ajar,0)); m.add('root',d,lambda p,n:mix(L['rock2'],L['trim'],.55+.3*nz((p.x*6,p.y*.5,p.z*6),1.5,seed)),bevel=.015,kind='stone')
    if light: g=Sketch(); g.box((0,h/2,-.05),(w*.97,h*.98,.02)); m.add('root',g,lambda p,n:mix(L['glow'],L['turf'],clamp(p.y/h)*.6),glow=.62,ao=0,kind='gloss')
def stairs(m,n,w=1.2,seed=1,rise=.24,run=.34,spiral=0,r=.0,y0=0):
    s=Sketch()
    for i in range(n):
        if spiral: a=i*spiral; s.box((cos(a)*r,y0+rise*(i+.5),sin(a)*r),(w,rise*.96,run*1.5),(0,-a,0))
        else: s.box((0,(y0+rise*(i+1))/2,-run*i+run*n/2),(w,y0+rise*(i+1),run*.98))
    m.add('root',rough(s,seed,.02),worn(seed),bevel=.02)
def shards(m,seed,n,lo,hi,size,paint=None,glow=0):
    rr=random.Random(seed); s=Sketch()
    for i in range(n): a=rr.random()*tau; d=(.2+.8*rr.random())*lo; z=size*(.4+rr.random()); boulder(s,(cos(a)*d,hi[0]+(hi[1]-hi[0])*rr.random(),sin(a)*d),(z*1.1,z*.8,z*.9),(rr.random()*6,rr.random()*6,rr.random()*6),seed+i,18)
    m.add('root',s,paint or worn(seed),glow=glow)
def fulgur(m,seed,n,h):
    """Lightning that came down and never went out."""
    rr=random.Random(seed); s=Sketch()
    for i in range(n):
        a=tau*i/n+rr.random(); x,z=cos(a)*.3,sin(a)*.3; q=[(x,-.05,z,.07)]
        for k in range(1,7): x+=(rr.random()-.5)*.34+cos(a)*.05; z+=(rr.random()-.5)*.34+sin(a)*.05; q.append((x,h*(.6+.4*rr.random())*k/6,z,.07*(1-k/6.4)))
        s.tube(q,5)
    m.add('root',s,L['glow'],glow=.8,ao=0,kind='gloss')
def vines(m,seed,n,R,y0,y1,r=.03,leafy=True):
    rr=random.Random(seed); s=Sketch(); lv=Sketch()
    for i in range(n):
        a=rr.random()*tau; pts=[]
        for k in range(7): t=k/6; b=a+1.1*sin(t*3+i); q=R(t) if callable(R) else R; pts.append((cos(b)*q,y0+(y1-y0)*t*(.7+.3*((i*7)%5)/4),sin(b)*q,r*(1.1-.7*t)))
        s.tube(pts,5)
        for k in range(1,7):
            x,y,z,_=pts[k]; b=math.atan2(z,x)+(rr.random()-.5); w=r*5
            if leafy: frond(lv,(x,y,z),b,w*1.35,.35)
    m.add('root',s,lambda p,n:mix(L['rock2'],L['leaf'][0],.45+.3*n.y),ao=.6)
    if leafy: m.add('root',lv,lambda p,n:mix(L['turf2'],L['leaf'][0],.4+.5*nz((p.x,p.y,p.z),2,seed)),ao=.3)
def frond(s,p,b,q,drop=.55,wide=.36):
    # A leaf on a stalk: narrow, full at a third, drawn out to a point that hangs.
    ca,sa=cos(b),sin(b); L_=[]; R_=[]; rows=[]
    for k in range(7):
        t=k/6; w=q*wide*sin(pi*min(1,t*1.02)**.72)*(1-.35*t); r=q*(t-.10*t*t); y=q*(.16*sin(t*2.2)-drop*t*t); c=(p[0]+ca*r,p[1]+y,p[2]+sa*r)
        rows.append([c] if k in(0,6) else [(c[0]-sa*w,c[1]-w*.22,c[2]+ca*w),(c[0],c[1]+w*.10,c[2]),(c[0]+sa*w,c[1]-w*.22,c[2]-ca*w)])
    s.sheet(rows)
def moss(m,seed,blobs):
    # Long threads of it, each one falling from a branch and thinning to nothing.
    s=Sketch(); tops=[]
    for x,y,z,w,l in blobs:
        rr=random.Random(seed+int(x*50)+int(z*90))
        for i in range(30):
            a=rr.random()*tau; d=w*rr.random()**.6; b=rr.random()*tau; fall=l*(.45+.75*rr.random())*(1.1-.5*d/w); wide=.011+.012*rr.random(); lean=.10*rr.random()
            ox,oz=x+cos(a)*d*.7,z+sin(a)*d*.7; rows=[]
            for k in range(7):
                t=k/6; px=ox+cos(a)*(d*.45*sin(t*1.4)+lean*t)+.018*sin(t*5+i); pz=oz+sin(a)*(d*.45*sin(t*1.4)+lean*t)+.018*cos(t*4+i); py=y+.05*(1-d/w)-fall*t; q=wide*(.55+1.1*t*(1-t)*2-.55*t**3)
                rows.append([(px,py,pz)] if k==6 else [(px-cos(b)*q,py,pz-sin(b)*q),(px+cos(b)*q,py,pz+sin(b)*q)])
            s.sheet(rows)
        tops.append((y,l))
    y1=max(y for y,l in tops); y0=min(y-l for y,l in tops)
    m.add('root',s,lambda p,n:mix(mix(L['turf2'],'20281c',.35),L['leaf'][0],clamp((p.y-y0)/(y1-y0)*.8+.3*nz((p.x,p.y,p.z),2,seed))),ao=.15,kind='leaf',face=lambda q:(q.x*.4,1,q.z*.4))
def skull(m,R,seed,p=(0,0,0),rot=(0,0,0),paint=None,cover=0):
    """An enormous head of stone. It has the sea, or the moss, up to the lips."""
    s=Clay(.12*R); s.ball((0,R*.55,0),(R*1.5,R*2.2,R*1.75)); s.ball((0,R*1.25,R*.10),(R*1.55,R*1.4,R*1.7)); s.box((0,R*.72,R*.80),(R*.20,R*.62,R*.34),(-.18,0,0),r=.08*R); s.ball((0,R*.26,R*.76),(R*.52,R*.14,R*.22)); s.ball((0,R*.12,R*.74),(R*.42,R*.13,R*.2)); s.box((0,R*1.12,R*.74),(R*1.15,R*.12,R*.22),(0,0,0),r=.05*R)
    for x in(-1,1): s.ball((x*R*.80,R*.72,-.02*R),(R*.2,R*.5,R*.34))
    c,q=cos(rot[1]),sin(rot[1])
    def sockets(a,d):
        for x in(-1,1): e=np.sqrt(((a[0]-x*R*.33)/(R*.24))**2+((a[1]-R*.90)/(R*.13))**2+((a[2]-R*.86)/(R*.17))**2); d=np.maximum(d,-(e-1)*R*.13)
        return d
    s.op(sockets); o=m.form('root',s,None,.045*R,2600,paint or worn(seed,.8,.5),0,'stone',1.0,even=3); o.data.transform(TO@Matrix.Translation(p)@turn(rot)@TO.inverted())
def spiral_shell(m,R,seed=1,p=(0,0,0),yaw=.5):
    s=Sketch(); n=46; pts=[]
    for i in range(n+1): a=i/n*tau*2.6; k=R*math.exp(-.155*a); x=cos(a)*k*.62; y=sin(a)*k*.62; pts.append((p[0]+x*cos(yaw),p[1]+R*.72+y,p[2]+x*sin(yaw)+.0,k*.42))
    s.tube(pts,16); m.add('root',s,lambda q,n:mix(mix(L['path2'],L['path'],.5+.5*sin(math.atan2(q.y-p[1]-R*.72,math.hypot(q.x-p[0],q.z-p[2]))*16)),L['turf'],.3*clamp(n.y)),kind='gloss',ao=.9)
def ribs(m,n,span,h,seed=1,t=.16):
    s=Sketch()
    for i in range(n):
        z=(i-(n-1)/2)*span; k=1-.10*abs(i-(n-1)/2)
        for x in(-1,1): s.tube([(x*h*.50*k*sin(u*2.5+.15),h*k*(1-cos(u*2.2))*.62-.1 if u<1.2 else 0,z+.15*sin(u*3+i),t*(1.1-.75*u)) for u in [j/8 for j in range(9)]],8)
    m.add('root',s,lambda p,n:mix(L['path2'],mix(L['path'],'f0ece0',.5),clamp(.4+.5*n.y+.3*nz((p.x,p.y,p.z),1.3,seed))),kind='stone',ao=.8)
def lantern(m,h,seed=1):
    s=Sketch(); s.box((0,.08,0),(.62,.16,.62)); s.lathe([(.2,.16),(.13,.3),(.12,h*.55),(.2,h*.6)],seg=16); s.box((0,h*.63,0),(.56,.09,.56)); s.box((0,h*.92,0),(.72,.07,.72))
    s.lathe([(.5,h*.94),(.24,h*1.06),(.07,h*1.12),(.09,h*1.2),(0,h*1.26)],seg=4,rot=(0,pi/4,0)); [s.box((x*.2,h*.775,z*.2),(.06,h*.26,.06)) for x in(-1,1) for z in(-1,1)]; m.add('root',rough(s,seed,.018),worn(seed),bevel=.015); flame(m,(0,h*.68,0),.26,.09)

# ---- The hour of ash: whatever burns is over --------------------------------
@piece('0','Decor0')
def _(): m=solo('Decor0'); bare(m,2.7,4,.19,3,(.2,.0),('1e1a22','5f4f52'),'ff7a34'); return m
@piece('0','Decor1')
def _(): m=solo('Decor1'); column(m,1.9,.27,3); rubble(m,4,5,.85,.26); return m
@piece('0','Decor2')
def _(): m=solo('Decor2'); cairn(m,5); wax(m,[(.55,0,.35,.22,.06),(.68,0,.1,.14,.05),(-.55,0,.4,.3,.07)],2,.8); return m
@piece('0','Decor3')
def _(): m=solo('Decor3'); veil(m,2.0,3,'kneel'); wax(m,[(-.35,0,.95,.16,.05),(.1,0,1.05,.24,.06),(.42,0,.9,.12,.05)],5,.7); return m
@piece('0','Decor4')
def _(): m=solo('Decor4'); bowl(m,(0,0,0),.62,1.05,('3a3038',0),2); s=Sketch(); [s.ball((cos(i*2.4)*.24*(i%3)/1.4,.99,sin(i*2.4)*.24*(i%3)/1.4),(.2,.12,.17),(0,i,0),seg=8) for i in range(8)]; m.add('root',s,lambda p,n:mix('2a2028','ff7a3a',clamp(nz((p.x,p.y,p.z),7)*1.6)),glow=lambda p,n:.8*clamp(nz((p.x,p.y,p.z),7)*1.6),flat=True); return m
@piece('0','Decor5')
def _(): m=solo('Decor5'); hand(m,2.5,2); rubble(m,8,4,.5,.24); return m
@piece('0','Far0')
def _(): m=solo('Far0'); arch(m,2.6,3.6,.6,2); bell(m,(0,2.0,0),.72); s=Sketch(); chainlet(s,(0,3.35,0),(0,4.4,0),0,.12); m.add('root',s,brass(),kind='metal'); return m
@piece('0','Far1')
def _(): m=solo('Far1'); veil(m,5.4,4,'mourn'); lift(m,.6); plinth(m,2.4,.62,3); return m
@piece('0','Far2')
def _(): m=solo('Far2'); bare(m,6.0,9,.46,4,(-.15,.1),('1e1a22','5a4a4e'),'ff7a34'); return m
@piece('0','Far3')
def _(): m=solo('Far3'); ring(m,2.5,.5,(.7,1.9),3); rubble(m,3,6,2.0,.6); return m
# ---- Noon under water: whatever sinks comes back -----------------------------
def coral(m,h,seed,cols,r=.16,depth=3):
    ends=[]; bare(m,h,seed,r,depth,col=cols,kink=.42,lift=.75,ends=ends); s=Sketch(); [s.ball((x,y,z),.10,seg=8) for x,y,z,d in ends]; m.add('root',s,L['glow'],glow=.5,ao=0,kind='gloss')
def kelp(m,seed,n,h,w=.12):
    rr=random.Random(seed); s=Sketch()
    for i in range(n):
        a=rr.random()*tau; x,z=cos(a)*.42*rr.random(),sin(a)*.42*rr.random(); b=rr.random()*tau; l=h*(.55+.45*rr.random()); rows=[]
        for k in range(12): t=k/11; q=x+.22*sin(t*4+i)*t; v=z+.22*cos(t*3.3+i*2)*t; e=w*(sin(pi*min(1,t*1.02+.08))**.6)*(1+.3*sin(t*22)); rows.append([(q-cos(b)*e,l*t,v-sin(b)*e),(q+cos(b)*e,l*t,v+sin(b)*e)])
        s.sheet(rows)
    m.add('root',s,lambda p,n:mix(L['turf2'],L['leaf'][0],clamp(p.y/h)),ao=.2,kind='leaf')
@piece('1','Decor0')
def _(): m=solo('Decor0'); coral(m,2.3,6,(mix('c98a94',L['rock'],.55),mix('e8b8b0',L['path'],.3))); return m
@piece('1','Decor1')
def _(): m=solo('Decor1'); column(m,2.1,.28,5); kelp(m,4,6,1.5,.07); return m
@piece('1','Decor2')
def _(): m=solo('Decor2'); spiral_shell(m,.95,2); rubble(m,6,4,.9,.26); return m
@piece('1','Decor3')
def _(): m=solo('Decor3'); bowl(m,(0,0,0),.74,.95,('8fe8dc',.7),4); return m
@piece('1','Decor4')
def _(): m=solo('Decor4'); veil(m,2.2,6,'stand'); s=Sketch(); s.lathe([(.05,.98),(.16,1.02),(.24,1.16),(.2,1.32),(.1,1.38),(.14,1.46)],(0,0,.38),seg=18); m.add('root',s,brass(),kind='metal'); w=Sketch(); w.tube([(0,1.02,.52,.05),(0,.6,.62,.04),(0,.05,.64,.06)],6); m.add('root',w,'a8f0e4',glow=.6,ao=0,kind='gloss'); return m
@piece('1','Decor5')
def _(): m=solo('Decor5'); kelp(m,9,11,2.6,.13); return m
@piece('1','Far0')
def _():
    m=solo('Far0'); s=Sketch()
    for i in range(6): s.box((0,.42+.8*i,0),(2.0-.12*i,.78,2.0-.12*i),(0,.03*sin(i*4),0))
    m.add('root',rough(s,4,.05),worn(4),bevel=.05); [obelisk(m,1.2,.3,i,False,p=(x*.75,4.8,z*.75)) for i,(x,z) in enumerate(((-1,-1),(1,-1),(1,1),(-1,1)))]; bell(m,(0,4.9,0),.62)
    for q in m.parts: q['o'].data.transform(TO@Matrix.Translation((0,-.3,0))@turn((.05,0,.13))@TO.inverted())
    return m
@piece('1','Far1')
def _():
    m=solo('Far1'); s=Clay(.16); s.limb([(0,-.4,0,.62),(0,1.4,0,.5),(.05,2.2,0,.56)]); s.box((.05,2.9,0),(1.25,1.35,.5),r=.2)
    for i,(x,l,b) in enumerate(((-.48,1.25,-.12),(-.16,1.5,-.03),(.18,1.42,.05),(.5,1.1,.14))): s.limb([(x,3.4,0,.19),(x+b,3.4+l*.6,.12,.17),(x+b*1.5,3.4+l*.93,.42,.13)])
    s.limb([(.62,2.6,.1,.22),(1.05,3.05,.35,.19),(1.0,3.6,.62,.15)]); m.form('root',s,None,.05,2400,worn(7,.6,.5),0,'stone',1,even=3); d=Sketch(); d.torus((.1,4.7,.55),.8,.09,(pi/2-.25,0,0),seg=36,sides=8); m.add('root',d,L['glow'],glow=.55,ao=0,kind='gloss'); return m
@piece('1','Far2')
def _(): m=solo('Far2'); ribs(m,6,.95,5.4,2,.2); return m
@piece('1','Far3')
def _(): m=solo('Far3'); spiral_shell(m,2.7,5); rubble(m,4,6,2.2,.6); return m
# ---- The long afternoon: whatever is buried is on its way --------------------
def pods(m,seed,n,h):
    rr=random.Random(seed); s=Sketch(); g=Sketch(); c=Sketch()
    for i in range(n):
        a=tau*i/n+rr.random(); l=h*(.55+.45*rr.random()); x,z=cos(a),sin(a); s.tube([(x*.05,-.03,z*.05,.05),(x*.18,l*.6,z*.18,.04),(x*.42,l,z*.42,.025),(x*.55,l*.9,z*.55,.02)],6); q=(x*.57,l*.78,z*.57); g.ball(q,(.26,.36,.26),seg=12)
        for j in range(4): b=tau*j/4; c.sheet([[(q[0]+cos(b)*.05,q[1]+.24,q[2]+sin(b)*.05)],[(q[0]+cos(b-.5)*.17,q[1]+.02,q[2]+sin(b-.5)*.17),(q[0]+cos(b+.5)*.17,q[1]+.02,q[2]+sin(b+.5)*.17)],[(q[0]+cos(b)*.2,q[1]-.2,q[2]+sin(b)*.2)]])
    m.add('root',s,lambda p,n:mix(L['turf2'],L['leaf'][0],.4+.4*n.y),ao=.5); m.add('root',g,L['glow'],glow=.62,ao=0,kind='gloss'); m.add('root',c,lambda p,n:mix(L['turf2'],L['leaf'][0],.7),ao=.2,kind='leaf')
@piece('2','Decor0')
def _(): m=solo('Decor0'); e=[]; bare(m,2.7,12,.24,3,(.15,.15),(mix('3a3028',L['rock2'],.3),'7f7258'),kink=.8,ends=e); moss(m,3,[(x,y,z,.22,.75) for x,y,z,d in e]); return m
@piece('2','Decor1')
def _():
    m=solo('Decor1'); s=Sketch()
    for i in range(4): k=.8+.14*i; s.tube([(-k,-.1,.2*sin(i*2)),(-k*1.02,.7,.25*sin(i*3)),(-k*.45,1.75-.1*i,.2*cos(i)),(k*.4,1.8-.08*i,.2*sin(i)),(k*1.0,.8,.2*cos(i*2)),(k*.95,-.1,.25*sin(i))] and [(-k,-.1,.2*sin(i*2),.15),(-k*1.02,.7,.25*sin(i*3),.13),(-k*.45,1.75-.1*i,.2*cos(i),.11),(k*.4,1.8-.08*i,.2*sin(i),.11),(k*1.0,.8,.2*cos(i*2),.13),(k*.95,-.1,.25*sin(i),.16)],8)
    m.add('root',s,lambda p,n:mix(mix('3a3028',L['rock2'],.3),'8a7c5e',clamp(.35+.5*n.y+.4*nz((p.x,p.y,p.z),3))),sub=1,ao=.9); moss(m,5,[(-.3,1.68,.1,.3,.7),(.4,1.7,0,.3,.55)]); return m
@piece('2','Decor2')
def _(): m=solo('Decor2'); column(m,2.0,.3,7); vines(m,4,5,.36,.1,1.9); return m
@piece('2','Decor3')
def _(): m=solo('Decor3'); pods(m,5,5,1.7); return m
@piece('2','Decor4')
def _(): m=solo('Decor4'); veil(m,2.2,8,'mourn'); vines(m,6,5,lambda t:.62-.25*t,0,1.5); return m
@piece('2','Decor5')
def _():
    m=solo('Decor5'); rubble(m,5,4,.5,.5); b=Bed(1,3); [b.fern(cos(i*2.1)*.55*(.4+.6*(i%3)/2),sin(i*2.1)*.55*(.4+.6*(i%3)/2),.75,'grass',6) for i in range(7)]; [b.cap(cos(i*2.5+1)*.7,sin(i*2.5+1)*.7,.3+.1*(i%3),.34,'cap') for i in range(5)]
    b.plant(m,{'grass':(lambda p,n:mix(L['turf2'],L['leaf'][0],clamp(p.y*1.4)),{}),'cap':('d8cfa8',dict(soft=False,kind='gloss')),'stalk':('e6dfc8',dict(soft=False,kind='skin')),'spots':('fff8ea',dict(soft=False,kind='skin'))}); return m
@piece('2','Far0')
def _(): m=solo('Far0'); e=[]; bare(m,6.4,21,.72,4,(.1,.1),(mix('3a3028',L['rock2'],.3),'7a6e56'),kink=.7,ends=e); foliage(m,[(x,y+.1,z,.95) for x,y,z,d in e[::2]],3,mix(L['turf2'],L['leaf'][0],.35),L['leaf'][0],.42,360); return m
@piece('2','Far1')
def _(): m=solo('Far1'); arch(m,2.9,4.4,.75,5,3); vines(m,8,6,1.6,0,4.2,.06); return m
@piece('2','Far2')
def _(): m=solo('Far2'); skull(m,1.9,6,(0,-.55,0),(-.14,.2,.16)); vines(m,3,7,lambda t:1.75-.7*t*t,0,3.6,.07); return m
@piece('2','Far3')
def _(): m=solo('Far3'); stairs(m,17,1.5,4,.32,.36,.42,.75); s=Sketch(); s.lathe([(.36,0),(.3,2.5),(.28,5.2)],seg=14); m.add('root',rough(s,3,.05),worn(5)); vines(m,2,5,.42,0,4.8,.06); return m
# ---- The held storm: whatever moves is already elsewhere ---------------------
@piece('3','Decor0')
def _(): m=solo('Decor0'); bare(m,2.3,15,.2,3,(1.0,.1),(L['rock2'],'7a8296'),lift=.02); return m
@piece('3','Decor1')
def _(): m=solo('Decor1'); obelisk(m,2.4,.62,5,True,(.05,0,.07)); rubble(m,2,3,.7,.25); return m
@piece('3','Decor2')
def _():
    m=solo('Decor2'); s=Sketch(); s.tube([(0,-.1,0,.06),(.04,1.4,0,.05),(.0,2.9,0,.045)],8); s.tube([(-.06,2.7,0,.035),(.95,2.72,0,.03)],6); m.add('root',s,brass(),kind='metal'); cloth(m,.06,.92,1.0,2.7,0,4,(mix(L['trim'],'8a90b8',.35),mix('b8c0dc',L['path'],.4))); rubble(m,7,4,.35,.24); return m
@piece('3','Decor3')
def _():
    m=solo('Decor3'); s=Sketch(); s.lathe([(.3,0),(.2,.1),(.07,.25),(.055,1.9),(0,1.95)],seg=12); s.torus((0,2.0,0),.62,.035,(pi/2,0,0),seg=36,sides=6)
    for j in range(8): a=tau*j/8; s.plate([(0,0),(.16,.2),(.07,.6),(0,.62)],.02,(0,2.0,0),(0,0,-a))
    s.tube([(-.95,1.72,0,.03),(.95,1.72,0,.03)],6); s.plate([(0,0),(.45,.22),(.45,-.22)],.03,(-1.15,1.72,0),(0,0,0)); m.add('root',s,brass(),kind='metal'); return m
@piece('3','Decor4')
def _(): m=solo('Decor4'); fulgur(m,3,4,2.0); rubble(m,4,6,.6,.3); return m
@piece('3','Decor5')
def _(): m=solo('Decor5'); lantern(m,1.7,3); return m
@piece('3','Far0')
def _():
    m=solo('Far0'); rr=random.Random(5)
    for i in range(6):
        a=tau*i/6+.3; obelisk(m,3.0+1.2*rr.random(),.8,i+1,i%2==0,(.06*(rr.random()-.5),-a,.1*(rr.random()-.5)),(cos(a)*2.0,0,sin(a)*2.0),i==3)
    s=Sketch(); s.box((cos(.3)*2+.0,3.6,.9),(.8,.55,2.8),(0,.5,.05)); m.add('root',rough(s,5,.06),worn(3),bevel=.06); return m
@piece('3','Far1')
def _():
    m=solo('Far1'); arch(m,2.4,5.2,.5,8); s=Sketch(); [s.tube([(-.85+i*.28,1.0,0,.022),(-.85+i*.28,4.2+.5*cos((i-3)*.45),0,.022)],5) for i in range(7)]; m.add('root',s,L['glow'],glow=.4,ao=0,kind='gloss'); return m
@piece('3','Far2')
def _(): m=solo('Far2'); veil(m,5.4,11,'haul'); cloth(m,-.8,.6,1.2,4.3,-.6,6,(L['trim'],mix(L['path'],L['trim'],.4)),.3,-2.4); return m
@piece('3','Far3')
def _():
    m=solo('Far3'); arch(m,2.2,3.0,.55,3,0,-1.5); arch(m,2.2,3.0,.55,6,5,1.25); s=Sketch(); s.box((-.9,4.55,0),(4.4,.4,1.2),(0,0,.02)); m.add('root',rough(s,2,.05),worn(8),bevel=.05); shards(m,5,7,2.6,(3.2,5.4),.5); return m
# ---- Midnight without hands: whatever is counted -----------------------------
def vigil(m,seed,n=9,step=True):
    rr=random.Random(seed)
    if step: s=Sketch(); s.box((0,.12,0),(1.5,.24,1.1)); s.box((0,.36,-.14),(1.05,.24,.72)); m.add('root',rough(s,seed,.02),worn(seed),bevel=.03)
    wax(m,[((rr.random()-.5)*1.0,(.48 if i%2 else .24) if step else 0,(-.14 if i%2 else .36)+(rr.random()-.5)*.24,.2+.5*rr.random(),.05+.045*rr.random()) for i in range(n)],seed,.75)
@piece('4','Decor0')
def _(): m=solo('Decor0'); vigil(m,4,11); return m
@piece('4','Decor1')
def _():
    m=solo('Decor1'); e=[]; bare(m,2.6,18,.19,3,(0,.1),('1a1838','575090'),ends=e); s=Sketch()
    for x,y,z,d in e[::2]: s.tube([(x,y,z,.008),(x,y-.3,z,.008)],4,cap=False); s.ball((x,y-.36,z),.12,seg=9)
    m.add('root',s,L['glow'],glow=.95,ao=0,kind='gloss'); return m
@piece('4','Decor2')
def _(): m=solo('Decor2'); plinth(m,.7,.8,4); sphere_rings(m,(0,1.55,0),.72); return m
@piece('4','Decor3')
def _(): m=solo('Decor3'); hourglass(m,2.0,3); return m
@piece('4','Decor4')
def _(): m=solo('Decor4'); obelisk(m,2.7,.5,9); return m
@piece('4','Decor5')
def _(): m=solo('Decor5'); ring(m,.95,.2,(4.2,5.0),6,sink=.1); vigil(m,8,5,False); return m
@piece('4','Far0')
def _():
    m=solo('Far0'); s=Sketch(); s.lathe([(2.1,0),(2.1,.3),(1.9,.4),(1.85,2.4),(2.05,2.5),(2.05,2.7)],seg=32); m.add('root',rough(s,3,.04),worn(3)); d=Sketch(); d.lathe([(1.95,2.7),(1.9,3.4),(1.5,4.2),(.9,4.7),(.35,4.9),(0,4.92)],seg=30); d.cut((.5,0,.4),(1,.15,.9)); m.add('root',d,brass(),kind='metal'); p=Sketch(); [p.lathe([(.2,0),(.17,.1),(.15,2.5),(.2,2.6)],(cos(tau*i/9)*2.3,0,sin(tau*i/9)*2.3),seg=10) for i in range(9)]; m.add('root',rough(p,5,.03),worn(6))
    t=Sketch(); t.tube([(.1,3.0,.1,.34),(1.5,4.4,1.2,.26)],14); m.add('root',t,brass(),kind='metal'); g=Sketch(); g.ball((1.55,4.45,1.24),.44,seg=14); m.add('root',g,L['glow'],glow=.9,ao=0,kind='gloss'); return m
@piece('4','Far1')
def _():
    m=solo('Far1'); s=Sketch(); rows=[]
    for i in range(31): a=-2.25+4.5*i/30; k=cos(a*.70)**.8 if abs(a*.7)<1.57 else 0; rows.append((sin(a)*2.5,2.7+cos(a)*2.5,0,max(.03,.52*k)))
    s.tube([(-y+2.7,x+2.75,z,r) for x,y,z,r in rows],14); m.add('root',s,lambda p,n:mix(L['path'],L['glow'],.55+.3*nz((p.x,p.y,p.z),2)),glow=.28,ao=.5); plinth(m,1.5,.5,3); return m
@piece('4','Far2')
def _(): m=solo('Far2'); plinth(m,1.7,1.1,6); sphere_rings(m,(0,3.4,0),2.2,4); return m
@piece('4','Far3')
def _(): m=solo('Far3'); obelisk(m,6.2,1.0,4); obelisk(m,4.2,.8,7,True,(0,.3,.06),(1.6,0,.5)); obelisk(m,3.0,.7,8,True,(0,.7,-.1),(-1.4,0,.7),True); return m
# ---- The thirteenth: whatever never happened ---------------------------------
INKED=('26232f','4f4a5c')
@piece('5','Decor0')
def _(): m=solo('Decor0'); bare(m,2.7,23,.17,3,(.1,.05),('b8b2be','f6f3f2')); return m
@piece('5','Decor1')
def _(): m=solo('Decor1'); door(m,1.0,2.1,3,.7); return m
@piece('5','Decor2')
def _(): m=solo('Decor2'); stairs(m,6,1.1,5); return m
@piece('5','Decor3')
def _(): m=solo('Decor3'); column(m,.9,.3,6); shards(m,4,8,.4,(1.0,2.6),.26); return m
@piece('5','Decor4')
def _(): m=solo('Decor4'); veil(m,2.1,14,'stand'); return m
@piece('5','Decor5')
def _():
    m=solo('Decor5'); s=Sketch(); s.lathe([(.85,.015),(.8,.03),(0,.03)],seg=32,wave=lambda a,y:1+.12*sin(a*3+1)+.06*sin(a*7)); m.add('root',s,INKED[0],kind='gloss',ao=0); q=Sketch()
    for i in range(16): a=i*2.4; r=.25+.5*(i%5)/5; q.tube([(cos(a)*r,0,sin(a)*r,.022),(cos(a)*r*1.05,.7+.1*(i%4),sin(a)*r*1.05,.016),(cos(a)*r*1.3,1.1+.16*(i%5),sin(a)*r*1.3,.006)],4)
    m.add('root',q,lambda p,n:mix(INKED[0],'9a93a8',clamp(p.y-.2)),ao=.3); return m
@piece('5','Far0')
def _():
    m=solo('Far0'); s=Sketch(); s.plate([(2.5*cos(tau*k/64),2.5*sin(tau*k/64)) for k in range(64)],.4,(0,2.3,0),(-.12,0,.1)); m.add('root',rough(s,2,.04),worn(2,.3,.4),bevel=.08); q=Sketch(); q.torus((0,2.3,.0),2.45,.13,(pi/2-.12,0,.1),seg=64,sides=8); m.add('root',q,mix(INKED[0],INKED[1],.5)); return m
@piece('5','Far1')
def _(): m=solo('Far1'); stairs(m,20,1.3,6,.3,.34,.38,.9); shards(m,8,8,1.8,(4.5,6.6),.4); return m
@piece('5','Far2')
def _():
    m=solo('Far2')
    for i,x in enumerate((-2.1,0,2.1)):
        k=len(m.parts); door(m,1.15,2.5+.5*(i==1),i+2,.5+.4*i,i==1)
        for q in m.parts[k:]: q['o'].data.transform(TO@Matrix.Translation((x,.0,-.5*abs(i-1)))@TO.inverted())
    return m
@piece('5','Far3')
def _(): m=solo('Far3'); veil(m,5.6,17,'stand'); shards(m,3,6,1.3,(4.6,6.0),.42); return m
# ---- The last: whatever was kept ---------------------------------------------
@piece('6','Decor0')
def _(): m=solo('Decor0'); gallows(m,1.35,2.1,.14,3); bell(m,(0,.95,0),.44); s=Sketch(); chainlet(s,(0,1.68,0),(0,2.05,0),0,.055); m.add('root',s,brass(),kind='metal'); return m
def cog(m,r,p,rot,teeth=16,t=.22):
    s=Sketch(); gear(s,p,r,t,teeth,rot,tooth=.13); m.add('root',s,brass(),bevel=.015,kind='metal'); q=turn(rot); h=Sketch(); c=Vector(p)
    for j in range(6): a=tau*j/6; v=c+q@Vector((cos(a)*r*.55,sin(a)*r*.55,t*.42)); h.ball(tuple(v),(r*.34,r*.34,r*.34*.4),rot,seg=12)
    m.add('root',h,mix(OLD_BRASS[0],'120e14',.6),ao=0,kind='matte'); b=Sketch(); b.ball(tuple(c+q@Vector((0,0,t*.5))),(r*.4,r*.4,r*.16),rot,seg=16); m.add('root',b,gilt('5a4e38','cbb888'),kind='metal')
@piece('6','Decor1')
def _(): m=solo('Decor1'); cog(m,.95,(0,.55,0),(-.25,.2,.1)); rubble(m,4,5,.8,.3); return m
@piece('6','Decor2')
def _():
    m=solo('Decor2'); s=Sketch(); c=Sketch()
    for x,z in((-.7,.1),(.7,-.1)): s.lathe([(.26,0),(.2,.1),(.13,.24),(.12,1.35),(.2,1.45),(.16,1.6),(0,1.72)],(x,0,z),seg=16)
    m.add('root',rough(s,3,.03),worn(3)); chainlet(c,(-.7,1.4,.1),(.7,1.4,-.1),.55,.085); m.add('root',c,brass(),kind='metal'); return m
@piece('6','Decor3')
def _(): m=solo('Decor3'); veil(m,2.1,19,'haul'); s=Sketch(); s.tube([(-.04,2.7,.52,.028),(-.02,1.9,.50,.028),(.05,.9,.56,.028),(.3,.03,.7,.028),(.7,.03,.4,.028)],6); m.add('root',s,'c8a878',kind='cloth'); return m
@piece('6','Decor4')
def _():
    m=solo('Decor4'); gallows(m,1.2,2.5,.13,6); s=Sketch(); s.tube([(0,2.45,0,.03),(.28,.95,.02,.03)],6); s.ball((.33,.72,.02),(.62,.62,.2),seg=22); m.add('root',s,gilt('5a4e38','cbb888'),kind='metal'); return m
@piece('6','Decor5')
def _(): m=solo('Decor5'); hand(m,2.9,6,(-.1,.3,-.2)); hand(m,1.8,7,(.15,-.4,.35),(.5,0,.3)); return m
@piece('6','Far0')
def _(): m=solo('Far0'); bell(m,(0,.2,0),2.3,(.10,.4,.20)); rubble(m,5,6,2.3,.7); return m
@piece('6','Far1')
def _(): m=solo('Far1'); cog(m,2.6,(0,1.7,0),(-.1,.15,.0),24,.5); cog(m,1.5,(2.6,.9,.5),(-.2,-.2,.1),16,.4); return m
@piece('6','Far2')
def _():
    m=solo('Far2'); s=Sketch(); y=0
    for i in range(5): w=2.3-.24*i; s.box((0,y+.6,0),(w,1.16,w)); s.box((0,y+1.18,0),(w*1.12,.12,w*1.12)); y+=1.24
    m.add('root',rough(s,4,.04),worn(4),bevel=.05); [obelisk(m,1.5,.24,i,False,p=(x*.5,y-.05,z*.5)) for i,(x,z) in enumerate(((-1,-1),(1,-1),(1,1),(-1,1)))]; r=Sketch(); r.lathe([(1.0,y+1.3),(.7,y+1.8),(.2,y+2.8),(0,y+3.2)],seg=4,rot=(0,pi/4,0)); m.add('root',r,brass(),kind='metal'); bell(m,(0,y+.2,0),.42)
    g=Sketch(); [g.box((0,.9+1.24*i,1.16-.12*i),(.24,.6,.05)) for i in range(4)]; m.add('root',g,L['glow'],glow=.85,ao=0,kind='gloss'); return m
@piece('6','Far3')
def _(): m=solo('Far3'); ring(m,2.7,.55,(3.6,4.9),7,rot=(0,.2,.1)); hand(m,3.6,3,(-.05,.2,.5),(-.2,1.6,.2),.3); return m
@piece('6','Elder')
def _():
    # What came of one seed. y=0 is the height of the two slabs that it holds; they lie at x=-2.2 and 2.2, z=3.4.
    m=solo('Elder'); rr=random.Random(11); s=Clay(.17); tops=[]
    for j in range(5):
        a=tau*j/5+.3*sin(j*2); pts=[]
        for i in range(11):
            t=i/10; b=a+3.6*t+.35*sin(t*7+j); q=1.30-1.0*t+.65*max(0,t-.62); y=-3.2+13.4*t; pts.append((cos(b)*q+.9*sin(t*3.4),y,sin(b)*q-.4*sin(t*4),(.58-.24*t)*(1+.12*sin(t*9+j*2))))
        s.tube(pts); tops.append((pts[-1],b))
        # Below, every strand lets go and feels about for a floor.
        d=[]; e=a-.5
        for i in range(7): t=i/6; q=1.1+1.5*t*(1-.35*t)+.3*sin(t*5+j); d.append((cos(e+.9*t)*q,-3.0-(5.2+1.7*(j%3))*t,sin(e+.9*t)*q,.60*(1-t)**.8+.035))
        s.tube(d)
    for x in (-1,1):
        s.tube([(x*.4,-3.0,.3,.62),(x*1.5,-2.5,1.7,.50),(x*2.2,-1.75,3.3,.42),(x*2.7,-1.15,4.9,.26),(x*2.5,-.15,5.35,.10)])
        s.tube([(x*.4,-2.6,-.2,.62),(x*2.6,-2.3,-.5,.48),(x*4.6,-1.75,.4,.38),(x*6.4,-1.7,1.6,.26),(x*7.6,-2.1,2.2,.12)])
        s.tube([(x*1.4,-2.6,-.6,.34),(x*3.4,-3.2,-1.5,.24),(x*5.0,-3.0,-1.2,.17),(x*6.2,-3.5,-.6,.07)])
    # A hollow in it, as deep as an hour.
    s.op(lambda q,d:np.maximum(d,-(np.sqrt((q[0]/.42)**2+((q[1]-3.3)/1.05)**2+((q[2]-1.25)/.75)**2)-1)*.42))
    dark,pale=mix('2c2628',L['rock2'],.35),'9a8a76'; h=Sketch()
    for i in range(26):
        a=i*2.4; q=.9+1.5*rr.random(); y=-3.2-1.6*rr.random(); l=1.5+4.2*rr.random(); h.tube([(cos(a)*q*.7,y+.5,sin(a)*q*.7,.09),(cos(a)*q,y-l*.35,sin(a)*q,.055),(cos(a+.3)*q*1.15,y-l*.7,sin(a+.3)*q*1.15,.03),(cos(a)*q*1.1,y-l,sin(a)*q*1.1,.006)],5)
    bark=lambda p,n:mix(mix(dark,pale,clamp(.40+.75*nz((p.x*5,p.y*.7,p.z*5),1.5,3)+.30*n.y)),mix(L['turf2'],'5f6a4c',.75),.75*clamp(n.y*1.3-.35)*clamp(.5+1.5*nz((p.x,p.y,p.z),1.3,8)))
    m.form('root',s,None,.13,5200,bark,0,'stone',1.0,even=3)
    m.add('root',h,bark,kind='stone',ao=.6)
    w=Sketch(); ends=[]
    for (x,y,z,r),b in tops:
        for k,(o,u) in enumerate(((.0,.55),(.9,.28))): twig(w,(x,y-.25,z),(cos(b+.5+o),u,sin(b+.5+o)),5.0-1.1*k,r*(1.0-.22*k),2,rr,.62,.16,ends,.66)
    m.add('root',w,bark,kind='stone',ao=.8)
    blobs=[]
    for x,y,z,d in ends:
        if all((Vector((x,y,z))-Vector(q[:3])).length>.95 for q in blobs): blobs.append((x,y+.1,z,1.5+1.1*rr.random()))
    # Leaves lie in drifts, thin at the rim, and trail where nothing has cut them back.
    lots=[Sketch() for _ in range(3)]; low=Sketch()
    for x,y,z,k in blobs:
        for i in range(int(66*k)):
            a=rr.random()*tau; q=k*math.sqrt(rr.random()); h=.42*k*(1-(q/k)**2)*(rr.random()**.6)-.10*q; d=Vector((cos(a+rr.uniform(-.8,.8)),-.25-.55*rr.random(),sin(a+rr.uniform(-.8,.8)))).normalized(); w=d.cross(Vector((0,1,0))).normalized(); l=rr.uniform(.34,.62); c=Vector((x+cos(a)*q,y+h,z+sin(a)*q))
            lots[i%3].sheet([[tuple(c-d*l*.5)],[tuple(c-w*l*.21),tuple(c+w*l*.21)],[tuple(c+d*l*.25-w*l*.17),tuple(c+d*l*.25+w*l*.17)],[tuple(c+d*l*.62)]])
        for i in range(int(3*k)):
            a=rr.random()*tau; q=k*(.45+.5*rr.random()); l=1.2+2.6*rr.random()**2; o=Vector((x+cos(a)*q,y-.05,z+sin(a)*q)); low.tube([(o.x,o.y,o.z,.018),(o.x+.06,o.y-l*.5,o.z,.014),(o.x,o.y-l,o.z+.05,.006)],3,cap=False)
            for n in range(int(l/.17)):
                b=n*2.4+a; u=o-Vector((0,.17*n+.1,0)); d=Vector((cos(b)*.6,-.8,sin(b)*.6)); w=Vector((-sin(b),0,cos(b))); low.sheet([[tuple(u)],[tuple(u+d*.13-w*.045),tuple(u+d*.13+w*.045)],[tuple(u+d*.30)]])
    mid=Vector((0,10.5,0)); up=lambda q:tuple(((q-mid).normalized()*.5+Vector((0,.75,0))).normalized())
    for i,k in enumerate(lots): m.add('root',k,lambda p,n,i=i:mix(mix('2b3a36','59664c',.25+.3*i),'b4b086',clamp((p.y-9.5)/7.5)*(.35+.3*i)),kind='leaf',ao=.45,face=up)
    m.add('root',low,lambda p,n:mix('35463e','8f9870',clamp((p.y-7)/6)),kind='leaf',ao=.2,face=up)
    g=Sketch(); c=Sketch()
    for i,q in enumerate(blobs):
        if i%2: continue
        l=.9+1.5*rr.random(); a=(q[0]+.3,q[1]-q[3]*.25,q[2]+.2); c.tube([(*a,.022),(a[0],a[1]-l,a[2],.016)],4); g.ball((a[0],a[1]-l-.16,a[2]),(.22,.36,.22),seg=9)
    m.add('root',c,dark,ao=0); m.add('root',g,'f0e6a8',glow=.8,ao=0,kind='gloss'); return m
# ---- The landing --------------------------------------------------------------
@piece('hub','Decor0')
def _(): m=solo('Decor0'); vigil(m,12,12); return m
@piece('hub','Decor1')
def _(): m=solo('Decor1'); column(m,2.3,.3,11); rubble(m,2,3,.8,.24); return m
@piece('hub','Decor2')
def _(): m=solo('Decor2'); veil(m,2.1,21,'kneel'); return m
@piece('hub','Decor3')
def _(): m=solo('Decor3'); column(m,2.6,.3,12,False); return m
@piece('hub','Decor4')
def _(): m=solo('Decor4'); gallows(m,1.35,2.2,.14,5); s=Sketch(); chainlet(s,(0,1.2,0),(0,2.15,0),0,.055); m.add('root',s,brass(),kind='metal'); return m
@piece('hub','Decor5')
def _(): m=solo('Decor5'); lantern(m,1.7,6); return m
@piece('hub','Far0')
def _(): m=solo('Far0'); door(m,2.0,4.6,5,.55); return m
@piece('hub','Far1')
def _(): m=solo('Far1'); veil(m,5.6,24,'mourn'); lift(m,.6); plinth(m,2.4,.62,3); return m
@piece('hub','Far2')
def _(): m=solo('Far2'); arch(m,2.8,4.0,.7,9,4); rubble(m,6,6,1.8,.5); return m
@piece('hub','Far3')
def _(): m=solo('Far3'); ring(m,2.6,.5,(.5,1.5),12); return m

def build(hour,shots=None):
    global HOUR,L
    from broken import shatter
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
        if name=='SlabCrack': shatter(m,os.path.join(OUT,'broken/slab_%s.glb'%hour),into=13,light=L['glow'],room=2600)
        w=o.matrix_world.copy(); o.parent=None; o.name=name; o.data.name='land%s_%s'%(hour,name); bpy.data.objects.remove(m.root); made.append((name,o))
    print('land',hour,'triangles',sum(len(p.vertices)-2 for _,o in made for p in o.data.polygons),{n:sum(len(p.vertices)-2 for p in o.data.polygons) for n,o in made})
    if not ONLY: export(os.path.join(OUT,'land_%s.glb'%hour),[o for _,o in made])
    if shots:
        spots={'IsleM':(0,0,0,4.6),'IsleS':(-11,-1,-6,3.4),'Slab':(-5.6,.6,5,1),'SlabMove':(5.6,.6,5,1),'SlabCrack':(9.4,.9,3.4,1)}
        far={'Far0':(-14,-1,-16,1.3),'Far1':(-4,0,-19,1.3),'Far2':(6,0,-19,1.3),'Far3':(15,-1,-16,1.3)}
        for name,o in made:
            if name in spots: x,y,z,k=spots[name]
            elif name in far: x,y,z,k=far[name]
            elif name=='Elder': x,y,z,k=0,2,-9,.62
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
