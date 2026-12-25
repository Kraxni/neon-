"""Small growing things, light enough to be sown by the hundred.

A Bed collects them by paint, in real metres, and is planted into a model in
one go. `k` is the size of a metre in the model, so the same flower can stand
on an isle that the game will scale up and on a prop that it will not.
"""
from forge import *

class Bed:
    def __init__(self,k=1.0,seed=0,floor=None):
        self.k=k; self.rr=random.Random(seed); self.lots={}; self.floor=floor or (lambda x,z:0)
    def lot(self,name): return self.lots.setdefault(name,Sketch())
    def at(self,x,z,p):
        k=self.k; return (x+p[0]*k,self.floor(x,z)+p[1]*k,z+p[2]*k)
    def blade(self,x,z,a,h,lean,w,lot='grass'):
        # A soft tongue that bends over, never a spike.
        ca,sa=cos(a),sin(a); rows=[]
        for t,b in ((0,.8),(.45,1),(.8,.62),(1,0)):
            o=lean*t**1.7; y=h*t*(1-.12*t*lean/max(h,.01)); c=(ca*o,y,sa*o)
            rows.append([self.at(x,z,c)] if b==0 else [self.at(x,z,(c[0]+s*w*b*sa,c[1],c[2]-s*w*b*ca)) for s in (-1,1)])
        self.lot(lot).sheet(rows)
    def tuft(self,x,z,h=.34,n=7,w=.05,spread=.09):
        for i in range(n):
            a=tau*(i+self.rr.random()*.6)/n; r=spread*self.rr.random()
            up=h*(.55+.5*self.rr.random()); self.blade(x+cos(a)*r*self.k,z+sin(a)*r*self.k,a,up,up*(.35+.5*self.rr.random()),w*(.8+.4*self.rr.random()))
    def petal(self,x,z,c,a,l,w,tip,lot):
        ca,sa=cos(a),sin(a); rows=[]
        for t,b in ((0,.3),(.55,1),(.9,.7),(1.05,0)):
            y=c[1]+tip*l*t*t; p=(c[0]+ca*l*t,y,c[2]+sa*l*t)
            rows.append([self.at(x,z,p)] if b==0 else [self.at(x,z,(p[0]+s*w*b*sa,p[1]+.12*w*0,p[2]-s*w*b*ca)) for s in (-1,1)])
        self.lot(lot).sheet(rows)
    def stem(self,x,z,h,lean=(0,0),r=.014,lot='stem'):
        k=self.k; top=(lean[0],h,lean[1])
        self.lot(lot).tube([(*self.at(x,z,(0,-.02,0)),r*k),(*self.at(x,z,(lean[0]*.4,h*.55,lean[1]*.4)),r*k),(*self.at(x,z,top),r*k*.8)],4,cap=False); return top
    def dot(self,x,z,c,d,lot,seg=7,flat=.7):
        k=self.k; self.lot(lot).ball(self.at(x,z,c),(d*k,d*k*flat,d*k),seg=seg)
    def daisy(self,x,z,h,lot,petals=6,l=.1,w=.045,tip=.25,heart='heart'):
        a=self.rr.random()*tau; c=self.stem(x,z,h,(.06*cos(a),.06*sin(a)))
        for j in range(petals): self.petal(x,z,c,a+tau*j/petals,l,w,tip,lot)
        self.dot(x,z,(c[0],c[1]+.012,c[2]),.075,heart)
        for s in (0,2.6): self.blade(x,z,a+s,h*.5,h*.35,.03,'stem')
    def tulip(self,x,z,h,lot,l=.13):
        a=self.rr.random()*tau; c=self.stem(x,z,h,(.03*cos(a),.03*sin(a)))
        for j in range(5): self.petal(x,z,(c[0],c[1]-.02,c[2]),a+tau*j/5,l*.42,.055,2.6,lot)
        for s in (0,3.1): self.blade(x,z,a+s,h*.8,h*.4,.04,'stem')
    def cap(self,x,z,h,d,lot,spots='spots'):
        # A mushroom.
        k=self.k; y=self.floor(x,z); a=self.rr.random()*tau
        self.lot('stalk').lathe([(d*.2*k,-.02*k),(d*.15*k,h*.5*k),(d*.17*k,h*k)],(x,y,z),seg=7)
        self.lot(lot).lathe([(d*.12*k,h*.92*k),(d*.5*k,h*.94*k),(d*.47*k,(h+d*.2)*k),(d*.28*k,(h+d*.38)*k),(0,(h+d*.44)*k)],(x,y,z),seg=10)
        for j in range(4): self.lot(spots).ball((x+cos(a+j*1.7)*d*.33*k,y+(h+d*.33)*k,z+sin(a+j*1.7)*d*.33*k),(d*.15*k,d*.07*k,d*.15*k),seg=6)
    def wheat(self,x,z,h,lot='ear'):
        a=self.rr.random()*tau; l=h*.22; c=self.stem(x,z,h,(l*cos(a),l*sin(a)),.011)
        for j in range(4): self.lot(lot).ball(self.at(x,z,(c[0]*(1+.12*j),c[1]-.02+.055*j,c[2]*(1+.12*j))),(.055*self.k,.08*self.k,.055*self.k),(0,0,0),seg=5)
    def fern(self,x,z,h,lot='grass',n=5):
        for i in range(n):
            a=tau*i/n+self.rr.random()*.5; self.blade(x,z,a,h*(.7+.4*self.rr.random()),h*.9,.09,lot)
    def star(self,x,z,h,lot='star',d=.11):
        a=self.rr.random()*tau; c=self.stem(x,z,h,(.07*cos(a),.07*sin(a)))
        for j in range(5): self.petal(x,z,c,a+tau*j/5,d,.035,.45,lot)
    def pebble(self,x,z,d,lot='pebble'):
        self.lot(lot).ball(self.at(x,z,(0,d*.12,0)),(d*1.3*self.k,d*.75*self.k,d*self.k),(0,self.rr.random()*6,0),seg=7)
    def plant(self,m,paints):
        # paints: lot name -> (paint, options)
        up=lambda c,q:(q.x*.0,1,q.z*.0)
        for name,sk in self.lots.items():
            paint,opt=paints[name]; opt=dict(opt); soft=opt.pop('soft',True)
            if soft: opt.setdefault('kind','leaf'); opt['face']=lambda q:(0,1,0)
            m.add('root',sk,paint,ao=opt.pop('ao',0),**opt)

def foliage(m,blobs,seed,lo,hi,leaf=.2,count=420,core=.82,kind='leaf',droop=.25):
    """A crown of overlapping leaves over a dark heart, lit as one round mass."""
    rr=random.Random(seed); s=Sketch()
    for x,y,z,d in blobs: s.ball((x,y,z),d*core,seg=12)
    m.add('root',s,lambda p,n:mix(mix(lo,'2a2350',.25),lo,clamp01(.5+.6*n.y)),kind=kind,ao=.6)
    def inside(p,own):
        return any(q is not own and (p-Vector(q[:3])).length<q[3]*.46 for q in blobs)
    def nearest(p):
        b=min(blobs,key=lambda q:(p-Vector(q[:3])).length/q[3]); mid=sum((Vector(q[:3]) for q in blobs),Vector())/len(blobs)
        a=(p-Vector(b[:3])).normalized(); c=(p-mid).normalized(); return a*.62+c*.38
    y0=min(q[1]-q[3]*.5 for q in blobs); y1=max(q[1]+q[3]*.5 for q in blobs)
    lots=[Sketch(),Sketch(),Sketch()]; made=0; weights=[q[3]**2 for q in blobs]
    while made<count:
        b=rr.choices(blobs,weights)[0]; u=rr.random()*2-1; a=rr.random()*tau; q=math.sqrt(1-u*u); n=Vector((cos(a)*q,u,sin(a)*q))
        if u<-.75: made+=1; continue
        p=Vector(b[:3])+n*b[3]*.48
        if inside(p,b): made+=.34; continue
        made+=1
        # Leaves hang outwards and down, like shingles.
        down=(Vector((0,-1,0))-n*(-n.y)); down=down.normalized() if down.length>.05 else Vector((cos(a),0,sin(a)))
        side=n.cross(down).normalized(); tilt=rr.uniform(-.7,.7); d=(down*cos(tilt)+side*sin(tilt)).normalized(); w=n.cross(d).normalized(); l=leaf*rr.uniform(.75,1.25)
        rows=[]
        for t,k in ((-.45,.0),(-.1,.5),(.35,.46),(.75,.0)):
            c=p+d*l*t+n*(l*(.20-.55*droop*(t+.45)**2+.10)); rows.append([tuple(c)] if k==0 else [tuple(c-w*l*k),tuple(c+w*l*k)])
        lots[rr.randrange(3)].sheet(rows)
    for i,k in enumerate(lots):
        tone=(.0,.12,.24)[i]
        m.add('root',k,lambda p,n,tone=tone:mix(lo,hi,clamp01((p.y-y0)/(y1-y0)*.75+tone)),kind=kind,ao=.25,face=nearest)

def clamp01(x): return max(0,min(1,x))
