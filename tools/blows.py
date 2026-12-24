"""The noises of a fight, made from scratch: python3 tools/blows.py

Writes audio/combat/<name>_<take>.wav. Needs NumPy only. Every blow is built
from three things that happen in a real one: a snap, a body and what is left
ringing. Three takes each, so that no two strokes in a row sound the same.
"""
import os, sys, wave
import numpy as np
SR=44100
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','audio','combat')
pi2=2*np.pi

def time(d): return np.arange(int(d*SR))/SR
def env(t,rise,fall): return np.minimum(1,t/max(rise,1e-4))*np.exp(-np.maximum(0,t-rise)/fall)
def noise(rng,n): return rng.standard_normal(n)

def sweep(rng,d,f0,f1,width,bow=.5):
    """Air moving past an edge: noise through a band that travels."""
    n=int(d*SR); x=noise(rng,n); out=np.zeros(n); win=1024; hop=256; w=np.hanning(win); fr=np.fft.rfftfreq(win,1/SR)
    for i in range(0,n-win+hop,hop):
        u=min(1,i/max(1,n-win)); c=f0+(f1-f0)*np.sin(np.pi*min(1,u/bow)/2) if u<bow else f1+(f0*.7-f1)*((u-bow)/(1-bow))
        m=np.exp(-(np.log2(np.maximum(fr,20)/max(40,c))/width)**2)
        seg=x[i:i+win]; k=len(seg); seg=np.pad(seg,(0,win-k)); y=np.fft.irfft(np.fft.rfft(seg*w)*m)*w; out[i:i+win]+=y[:len(out[i:i+win])]
    return out/max(1e-6,np.abs(out).max())

def band(rng,d,lo,hi):
    n=int(d*SR); X=np.fft.rfft(noise(rng,n)); f=np.fft.rfftfreq(n,1/SR); X*=1/(1+(lo/np.maximum(f,1))**6)/(1+(f/hi)**6); x=np.fft.irfft(X,n); return x/np.abs(x).max()

def modes(t,f,parts,rng=None,loose=0.0):
    """Struck things ring at a handful of pitches, high ones dying first."""
    y=np.zeros(len(t))
    for r,a,fall in parts:
        g=f*r*(1+(loose*rng.uniform(-1,1) if rng is not None else 0)); y+=a*np.sin(pi2*g*t+(rng.uniform(0,6) if rng is not None else 0))*np.exp(-t/fall)
    return y

def thump(t,f0,f1,drop,fall):
    f=f1+(f0-f1)*np.exp(-t/drop); return np.sin(pi2*np.cumsum(f)/SR)*np.exp(-t/fall)*np.minimum(1,t/.0015)

def snap(rng,t,lo,hi,fall): return band(rng,len(t)/SR,lo,hi)[:len(t)]*np.exp(-t/fall)
def lay(n,*bits):
    y=np.zeros(n)
    for at,x in bits:
        i=int(at*SR); k=min(len(x),n-i)
        if k>0: y[i:i+k]+=x[:k]
    return y
STEEL=[(1,.9,.32),(2.76,.7,.22),(5.4,.5,.14),(8.93,.35,.08),(13.3,.2,.05)]
BELL=[(.5,.35,.7),(1,.8,.6),(1.19,.45,.45),(1.5,.3,.4),(2,.55,.35),(2.74,.35,.22),(3.76,.2,.15),(4.07,.2,.12)]
WOOD=[(1,1,.06),(2.57,.5,.035),(4.2,.3,.02),(6.1,.15,.014)]

# --- What is swung --------------------------------------------------------
def swing_fire(r,k):
    d=.30; t=time(d); u=np.sin(np.pi*np.clip(t/d,0,1)**.7)**2
    return sweep(r,d,700,[3300,3000,3700][k],.8,.42)*u+.10*modes(t,[1240,1310,1180][k],BELL,r,.004)*np.minimum(1,t/.05)*u+.25*band(r,d,2500,9000)*u**3
def swing_water(r,k):
    d=.26; t=time(d); u=np.minimum(1,t/.03)*np.exp(-np.maximum(0,t-.05)/.055)
    return sweep(r,d,1300,[5200,4700,5600][k],.55,.25)*u+.3*thump(t,240,120,.03,.05)*u
def swing_nature(r,k):
    d=.46; t=time(d); u=np.sin(np.pi*np.clip(t/d,0,1)**.85)**2
    return sweep(r,d,190,[850,760,930][k],1.0,.5)*u+.45*band(r,d,60,260)*u*(1+.4*np.sin(pi2*17*t))
def swing_wind(r,k):
    d=.15; t=time(d); u=np.sin(np.pi*np.clip(t/d,0,1)**.6)**2; a=sweep(r,d,1800,[6200,6800,5700][k],.5,.35)*u; b=sweep(r,d,2300,[7400,6700,7900][k],.5,.35)*u
    return lay(int(.24*SR),(0,a),(.062,.8*b))

# --- What it meets --------------------------------------------------------
def hit_fire(r,k):
    t=time(.42); return .95*snap(r,t,1800,12000,.012)+.8*thump(t,310,95,.018,.07)+.5*snap(r,t,500,3200,.045)+.24*modes(t,[1244,1318,1175][k],BELL,r,.004)
def hit_water(r,k):
    t=time(.36); drop=np.sin(pi2*np.cumsum(500+[1500,1800,1300][k]*np.clip((t-.05)/.07,0,1))/SR)*np.exp(-np.maximum(0,t-.05)/.03)*(t>.05)
    return .9*snap(r,t,2600,13000,.008)+.9*thump(t,420,140,.012,.05)+.5*snap(r,t,700,2600,.05)+.30*drop
def hit_nature(r,k):
    t=time(.55); return 1.1*thump(t,[190,175,205][k],48,.035,.16)+.7*modes(t,[210,190,232][k],WOOD,r,.02)+.7*snap(r,t,300,2600,.03)+.35*snap(r,t,2500,9000,.007)+.3*snap(r,t,90,420,.12)
def hit_wind(r,k):
    a=time(.16); one=lambda g:.9*snap(r,a,3000,14000,.007)+.55*thump(a,520*g,190*g,.01,.035)+.35*snap(r,a,900,4200,.022)+.16*modes(a,2350*g,STEEL,r,.01)
    return lay(int(.3*SR),(0,one([1,1.06,.95][k])),(.055,.85*one([1.18,1.12,1.22][k])))
def heavy(r,k):
    """The last word of a phrase."""
    t=time(.8); return 1.2*thump(t,150,38,.05,.24)+.9*snap(r,t,1400,11000,.014)+.6*snap(r,t,200,1700,.07)+.25*modes(t,[440,466,415][k],BELL,r,.004)*np.minimum(1,t/.004)+.25*snap(r,t,2000,7000,.16)*np.minimum(1,t/.03)

# --- What stops it --------------------------------------------------------
def parry(r,k):
    t=time(1.2); f=[1480,1568,1397][k]; return snap(r,t,3000,15000,.006)+.55*modes(t,f,STEEL,r,.006)+.42*modes(t,f*1.004,BELL,r,.002)+.35*thump(t,260,130,.02,.06)+.12*sweep(r,1.2,2500,8000,.6,.1)*np.exp(-t/.16)
def block(r,k):
    t=time(.34); return .9*snap(r,t,1100,7000,.012)+.65*modes(t,[520,560,490][k],[(1,1,.06),(1.72,.8,.05),(2.9,.6,.035),(4.6,.35,.02)],r,.01)+.6*thump(t,200,110,.02,.05)
def crack(r,k):
    """A guard, or a clock face, giving way."""
    n=int(.75*SR); t=time(.75); y=.9*thump(t,170,55,.03,.14)+snap(r,t,1500,12000,.02)
    for i in range(16):
        a=.02+.42*r.random()**1.7; s=time(.12); y+=lay(n,(a,(.42*(1-a))*modes(s,r.uniform(2100,6200),[(1,1,.028),(2.3,.5,.015)],r,.02)))
    return y
def slip(r,k):
    """A blow that ought to have landed."""
    t=time(.75); y=np.zeros(len(t))
    for i,f in enumerate([1175,1568,1976,2349]): y+=lay(len(t),(.035*i,.5*modes(time(.6),f,[(1,1,.16),(2.01,.3,.09),(3.9,.12,.05)])))
    return .6*y+.45*sweep(r,.75,900,6500,.5,.2)*np.exp(-t/.09)

# --- What it costs --------------------------------------------------------
def hurt(r,k):
    t=time(.5); return 1.1*thump(t,[230,215,246][k],62,.05,.12)+.6*snap(r,t,250,1900,.04)+.35*snap(r,t,2500,8000,.01)+.32*modes(t,[311,294,330][k],[(1,1,.12),(1.06,.9,.12),(2.1,.4,.07)],r,.004)
def pop(r,k):
    """Stolen seconds getting out: paper, a tick and three small glad notes."""
    n=int(.72*SR); t=time(.72); y=.8*thump(t,330,90,.02,.07)+.7*sweep(r,.72,700,3800,.9,.15)*np.exp(-t/.07)
    for i in range(9): y+=lay(n,(.004+.011*i+.004*r.random(),.35*(1-i/10)*snap(r,time(.02),2500,11000,.003)))
    for i,f in enumerate([[1047,1319,1568],[1175,1397,1760],[988,1319,1661]][k]): y+=lay(n,(.05+.055*i,.26*modes(time(.5),f,[(1,1,.17),(3.0,.25,.06),(5.1,.1,.03)])))
    return y
def slam(r,k):
    t=time(.95); return 1.3*thump(t,120,32,.06,.3)+.8*snap(r,t,120,900,.12)+.7*snap(r,t,900,7000,.022)+.35*snap(r,t,1500,6000,.2)*np.minimum(1,t/.05)*(.4+.6*(band(r,.95,8,30)>0))
def rise(r,k):
    d=.42; t=time(d); f=280+620*(t/d)**1.4; return .75*sweep(r,d,500,4200,.7,.85)*np.sin(np.pi*np.clip(t/d,0,1))**1.2+.3*np.sin(pi2*np.cumsum(f)/SR)*np.sin(np.pi*np.clip(t/d,0,1))**2
def tell(r,k):
    """Two wooden ticks and a held breath: somebody is about to do something."""
    n=int(.34*SR); return lay(n,(0,.7*modes(time(.16),880,WOOD)),(.085,modes(time(.2),1174.7,WOOD)),(.0,.16*sweep(r,.34,600,2600,.4,.95)*np.linspace(0,1,n)**2*np.exp(-np.maximum(0,time(.34)-.26)/.02)))
def back(r,k):
    """A heart won back."""
    n=int(.9*SR); y=np.zeros(n)
    for i,f in enumerate([784,988,1175,1568]): y+=lay(n,(.06*i,.5*modes(time(.6),f,[(1,1,.22),(2,.3,.12),(3.01,.18,.08)])))
    return y+.25*thump(time(.9),130,65,.04,.12)

PEAK={'swing_fire':.42,'swing_water':.42,'swing_nature':.5,'swing_wind':.40,'tell':.6,'slip':.6,'back':.55}
ALL={f.__name__:f for f in [swing_fire,swing_water,swing_nature,swing_wind,hit_fire,hit_water,hit_nature,hit_wind,heavy,parry,block,crack,slip,hurt,pop,slam,rise,tell,back]}
ONCE={'tell','slip','rise','back'}
if __name__=='__main__':
    os.makedirs(OUT,exist_ok=True); want=sys.argv[1:] or list(ALL)
    for name in want:
        for k in range(1 if name in ONCE else 3):
            r=np.random.default_rng(sum(map(ord,name))*10+k); y=ALL[name](r,k); y=y-np.mean(y)
            y=np.tanh(1.5*y/np.abs(y).max())            # a little weight
            n=int(.012*SR); y[-n:]*=np.linspace(1,0,n); y[:22]*=np.linspace(0,1,22)
            y*=PEAK.get(name,.88)/np.abs(y).max()
            with wave.open(os.path.join(OUT,f'{name}_{k}.wav'),'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((y*32767).astype('<i2').tobytes())
            e=np.sqrt(np.mean(y**2)); F=np.abs(np.fft.rfft(y))**2; c=(F*np.fft.rfftfreq(len(y),1/SR)).sum()/F.sum()
            print(f'{name}_{k}  {len(y)/SR:.2f}s  rms {20*np.log10(e):6.1f} dB  centre {c:5.0f} Hz')
