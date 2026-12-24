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
h=.7*cloud(3,9)+.18*cloud(20,60)+.10*cloud(80,200,.4)
out.append(layer(h,.10*cloud(3,12)+.05*cloud(60,200,.3),.35+.15*cloud(3,9),.055))
# Metal: brushed, then dropped a few times.
s=cloud(4,240,.55,(.06,1)); d1,_,_=cells(64,3); dent=-smooth(.22,0,d1)*(cloud(2,5)>.1)
out.append(layer(.20*s+.5*dent,.09*s+.05*dent,.72+.25*s,.030))
# Cloth: a twill, each thread rounded, with slubs.
T=32; u=x*T; v=y*T
over=((np.floor(u)+np.floor(v))%4)<2
tu=np.abs(np.sin(np.pi*u)); tv=np.abs(np.sin(np.pi*v))
h=np.where(over,.55+.45*tu,.25+.45*tv)*np.where(over,.72+.28*tv,.72+.28*tu)
slub=cloud(3,20,.6,(1,.2))
out.append(layer(h*.5+.10*slub,.26*(h-.62)+.06*slub,.22+.1*h,.034))
# Skin: short soft fur lying one way over fine pores.
bend=.35*cloud(2,4)
f=cloud(30,200,.35,(1,.16)); d1,d2,_=cells(400,5)
h=.55*f+.25*smooth(0,.5,d2-d1)+.5*cloud(3,8)
out.append(layer(h,.11*f+.07*cloud(2,7),.42+.12*cloud(4,12),.030))
# Gloss: glaze, with the faintest orange peel and a few hairline cracks.
d1,d2,_=cells(36,8); crack=1-smooth(.0,.03,d2-d1+.02*cloud(20,60))
crack*=smooth(-.1,.25,cloud(2,4))
out.append(layer(.25*cloud(10,30)-.35*crack,-.16*crack+.04*cloud(2,8),.95-.5*crack,.016))
# Paper: laid lines, long fibres and a little foxing.
fib=cloud(8,220,.5,(1,.22))+cloud(8,220,.5,(.22,1))
laid=np.sin(tau*x*48)
out.append(layer(.35*fib+.12*laid+.3*cloud(3,8),.07*fib+.025*laid-.10*smooth(.35,.7,cloud(4,14)),.15+.05*fib,.024))
# Stone: weathered, chipped here and there, pitted, with a little lichen.
d1,d2,who=cells(81,11); g=np.random.default_rng(4); tint=g.uniform(-1,1,100)[who]
some=smooth(.05,.45,cloud(2,6)); edge=1-(1-smooth(0,.12,d2-d1+.05*cloud(10,40)))*some
pit=np.minimum(cloud(30,120,.3)+.12,0); lichen=smooth(.25,.45,cloud(5,18,.6))
h=.22*edge+.16*cloud(3,14)+.30*pit+.10*cloud(80,220,.2)+.10*lichen
out.append(layer(h,.05*tint*some-.13*(1-edge)+.08*cloud(3,16)+.14*pit+.10*lichen,.25+.08*tint,.060))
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
