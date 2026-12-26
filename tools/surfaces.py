"""Paints the eight materials of The Missing Tuesday as tiling relief maps.

Red and green hold the slope of the surface, blue how light or dark the paint
runs there and alpha how polished it is. Writes one strip of eight squares, which
Godot imports as a stack of textures:
  python3 tools/surfaces.py art/surfaces.png
"""
import numpy as np, sys
from PIL import Image
N=512
rng=np.random.default_rng(12)
y,x=np.mgrid[0:N,0:N]/N
tau=2*np.pi
def cloud(f0,f1,power=1.0,stretch=(1,1)):
    # Noise that repeats exactly: a ring of frequencies, transformed back.
    fx=np.fft.fftfreq(N)*N*stretch[0]; fy=np.fft.fftfreq(N)*N*stretch[1]
    r=np.hypot(*np.meshgrid(fx,fy))
    k=np.where((r>=f0)&(r<=f1),1/np.maximum(r,1)**power,0)
    z=np.fft.ifft2(np.fft.fft2(rng.standard_normal((N,N)))*k).real
    return z/np.abs(z).max()
def cells(n,seed=0):
    # Distance to the nearest and next seed on a wrapped sheet, and whose it is.
    g=np.random.default_rng(seed); side=int(n**.5); a=[]
    for i in range(side):
        for j in range(side): a.append(((i+.5+g.uniform(-.38,.38))/side,(j+.5+g.uniform(-.38,.38))/side))
    d1=np.full((N,N),9.); d2=d1.copy(); who=np.zeros((N,N),int)
    for k,(px,py) in enumerate(a):
        dx=np.abs(x-px); dy=np.abs(y-py); d=np.hypot(np.minimum(dx,1-dx),np.minimum(dy,1-dy))
        near=d<d1; d2=np.where(near,d1,np.minimum(d2,d)); who=np.where(near,k,who); d1=np.where(near,d,d1)
    return d1*side,d2*side,who
def layer(h,tone,gloss,depth):
    gx=(np.roll(h,-1,1)-np.roll(h,1,1))*N/2*depth; gy=(np.roll(h,-1,0)-np.roll(h,1,0))*N/2*depth
    return np.stack([np.clip(.5+gx/4,0,1),np.clip(.5+gy/4,0,1),np.clip(.5+tone,0,1),np.clip(gloss,0,1)],-1)
def smooth(a,b,v): t=np.clip((v-a)/(b-a),0,1); return t*t*(3-2*t)
out=[]
# Matte: modelling clay, with the thumb still in it.
h=.7*cloud(3,9)+.10*cloud(14,34)
out.append(layer(h,.09*cloud(3,12),.35+.15*cloud(3,9),.045))
# Metal: brushed, then dropped a few times.
s=cloud(4,70,.7,(.06,1)); d1,_,_=cells(36,3); dent=-smooth(.30,0,d1)*smooth(.0,.35,cloud(2,5))
out.append(layer(.16*s+.42*dent,.07*s+.04*dent,.74+.18*s,.028))
# Cloth: a close weave seen as one surface, with the weight of it in long folds.
T=64; u=x*T; v=y*T
over=.5+.5*np.sin(tau*(u+v)/4)
slub=cloud(3,26,.7,(1,.12)); hang=cloud(2,9,1.0,(1,.25))
h=.55*hang+.22*slub+.030*over
out.append(layer(h,.09*slub+.05*hang+.012*(over-.5),.24+.08*slub,.040))
# Skin: short soft fur lying one way over fine pores.
bend=.35*cloud(2,4)
f=cloud(18,70,.7,(1,.16))
h=.30*f+.5*cloud(3,8)
out.append(layer(h,.07*f+.07*cloud(2,7),.42+.12*cloud(4,12),.030))
# Gloss: glaze, with the faintest orange peel and a few hairline cracks.
d1,d2,_=cells(36,8); crack=1-smooth(.0,.03,d2-d1+.02*cloud(20,60))
crack*=smooth(-.1,.25,cloud(2,4))
out.append(layer(.12*cloud(5,14)-.30*crack,-.12*crack+.04*cloud(2,8),.95-.5*crack,.016))
# Paper: laid lines, long fibres and a little foxing.
fib=cloud(6,70,.7,(1,.22))+cloud(6,70,.7,(.22,1))
laid=np.sin(tau*x*32)
out.append(layer(.28*fib+.05*laid+.3*cloud(3,8),.06*fib+.010*laid-.10*smooth(.35,.7,cloud(4,14)),.15+.05*fib,.024))
# Stone: rubbed smooth, with a few long soft chips and a little lichen.
d1,d2,who=cells(36,11); g=np.random.default_rng(4); tint=g.uniform(-1,1,100)[who]
some=smooth(.10,.50,cloud(2,6)); edge=1-(1-smooth(0,.22,d2-d1+.10*cloud(6,18)))*some
pit=np.minimum(cloud(9,26,.8)+.30,0); lichen=smooth(.20,.55,cloud(4,12,.8))
h=.20*edge+.22*cloud(3,12)+.35*pit+.08*lichen
out.append(layer(h,.03*tint*some-.09*(1-edge)+.09*cloud(3,14)+.12*pit+.08*lichen,.27+.06*tint,.055))
# Leaf: overlapping blades, each with its own green.
h=np.full((N,N),-9.); tone=np.zeros((N,N))
g=np.random.default_rng(21)
for k in range(420):
    px,py=g.uniform(0,1,2); a=g.normal(0,.55); L=g.uniform(.07,.13); W=L*g.uniform(.16,.26); lift=g.uniform(0,1); t=g.uniform(-1,1)
    dx=(x-px+.5)%1-.5; dy=(y-py+.5)%1-.5
    q=dx*np.sin(a)+dy*np.cos(a); r=dx*np.cos(a)-dy*np.sin(a); w=W*np.clip(1-(q/L)**2,0,1)
    inside=(np.abs(q)<L)&(np.abs(r)<w)
    z=lift+.55*np.sqrt(np.clip(1-(r/np.maximum(w,1e-6))**2,0,1))+.5*q/L-.18*np.exp(-(r/(.10*W))**2)
    use=inside&(z>h); h=np.where(use,z,h); tone=np.where(use,.13*t+.10*q/L-.06*np.exp(-(r/(.12*W))**2),tone)
low=h<-5; h=np.where(low,-.2,h); tone=np.where(low,-.26,tone)
h=np.minimum(h,2.0)
out.append(layer(h*.35,tone,.35+0*h,.030))
im=(np.concatenate(out,1)*255+.5).astype(np.uint8)
Image.fromarray(im,'RGBA').save(sys.argv[1])
