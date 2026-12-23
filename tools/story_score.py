"""The Missing Tuesday, played by an orchestra of arithmetic.

python3 tools/story_score.py [names]   writes audio/story/*.ogg and the voices.
Every hour has a tune, a colour and a second stem in the same bars that joins
when the fighting starts. Wick's five notes turn up in most of them.
"""
import os, subprocess, sys, wave
import numpy as np
SR=44100
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','audio','story')
rng=np.random.default_rng(7)
MODES={'major':[0,2,4,5,7,9,11],'minor':[0,2,3,5,7,8,10],'dorian':[0,2,3,5,7,9,10],'mixo':[0,2,4,5,7,9,10],'lydian':[0,2,4,6,7,9,11],'harm':[0,2,3,5,7,8,11]}

# --- Instruments: f in Hz, d in seconds, v 0..1 ----------------------------
def env(n,a,r,s=1.0,dec=0.0):
    t=np.arange(n)/SR; e=np.minimum(1,t/max(a,1e-4)); k=int(r*SR)
    if dec: e*=s+(1-s)*np.exp(-t/dec)
    if k and k<n: e[-k:]*=.5+.5*np.cos(np.linspace(0,np.pi,k))
    return e
def T(d): return np.arange(int(d*SR))/SR
def low(x,fc):
    # Gentle roll-off in one go; the notes are short enough to transform.
    X=np.fft.rfft(x); f=np.fft.rfftfreq(len(x),1/SR); return np.fft.irfft(X/(1+(f/fc)**2)**1.0,len(x))
def band(x,lo,hi):
    X=np.fft.rfft(x); f=np.fft.rfftfreq(len(x),1/SR); return np.fft.irfft(X*(1/(1+(f/hi)**4))*(1-1/(1+(f/lo)**4)),len(x))
def pluck(f,d,v,bright=.5,damp=.9965):
    N=max(2,int(SR/f)); n=int((d+.7)*SR); buf=low(np.pad(rng.uniform(-1,1,N),(0,64)),900+bright*6500)[:N]; buf-=buf.mean(); out=np.empty(n+N); i=0
    while i<n: out[i:i+N]=buf; buf=damp*(.5*buf+.5*np.roll(buf,1)); i+=N
    x=out[:n]; return v*1.6*x*env(n,.002,.25)
def harp(f,d,v): return pluck(f,d+1.1,v,.42,.9985)
def pizz(f,d,v): x=pluck(f,.28,v,.25,.985); return x*1.25
def bass(f,d,v):
    t=T(d+.15); x=np.sin(2*np.pi*f*t)+.45*np.sin(4*np.pi*f*t)*np.exp(-t*5)+.18*np.sin(6*np.pi*f*t)*np.exp(-t*9); return .8*v*x*env(len(t),.008,.12,.35,.35)
def bell(f,d,v):
    t=T(d+1.8); m=np.sin(2*np.pi*f*3.5*t)*np.exp(-t*7)*1.5; x=np.sin(2*np.pi*f*t+m)*np.exp(-t*2.6)+.28*np.sin(2*np.pi*f*4.01*t)*np.exp(-t*6); return .5*v*x*env(len(t),.002,.3)
def box(f,d,v):
    t=T(1.5); x=np.sin(2*np.pi*f*t)*np.exp(-t*3.4)+.35*np.sin(2*np.pi*f*2.76*t)*np.exp(-t*9)+.16*np.sin(2*np.pi*f*5.4*t)*np.exp(-t*16); return .55*v*x*env(len(t),.001,.2)
def piano(f,d,v):
    t=T(d+1.2); x=0
    for k in range(1,9): x=x+np.sin(2*np.pi*f*k*np.sqrt(1+.0004*k*k)*t+k)*np.exp(-t*(.9+.55*k))/k**1.35*(.6 if k%7==0 else 1)
    hit=low(rng.normal(0,1,len(t)),700)*np.exp(-t*70)*.5; return .5*v*(x+hit)*env(len(t),.003,.35)
def vib(f,t,depth=.006,rate=5.1,delay=.25): return 2*np.pi*np.cumsum(f*(1+depth*np.minimum(1,t/delay)**2*np.sin(2*np.pi*rate*t)))/SR
def flute(f,d,v):
    t=T(d+.08); p=vib(f,t); x=np.sin(p)+.32*np.sin(2*p)+.09*np.sin(3*p); air=band(rng.normal(0,1,len(t)),f*.9,f*3.2)*.13; return .42*v*(x+air*(1+2*np.exp(-t*22)))*env(len(t),.045,.09)
def reed(f,d,v):
    t=T(d+.06); p=vib(f,t,.004,4.7,.4); x=sum(a*np.sin(k*p) for k,a in((1,1),(3,.42),(5,.2),(7,.11),(2,.07),(9,.05))); return .36*v*x*env(len(t),.03,.07)
def bassoon(f,d,v):
    t=T(d+.05); p=vib(f,t,.004,4.9,.4); x=sum(a*np.sin(k*p+k) for k,a in((1,.55),(2,1),(3,.75),(4,.42),(5,.26),(6,.16),(8,.07))); return .34*v*x*env(len(t),.025,.06,.8,.2)
def accord(f,d,v):
    t=T(d+.09); x=0
    for det in(-.0035,.0,.0042):
        for k in range(1,11):
            if f*k<9000: x=x+np.sin(2*np.pi*f*(1+det)*k*t+k*det*900)/(k**1.05)*(1 if k%2 else .6)
    return .13*v*low(x,2600)*env(len(t),.05,.09)*(1+.08*np.sin(2*np.pi*5.3*t))
def strings(f,d,v,cut=2300,a=.16):
    t=T(d+.28); x=0
    for det,ph in((-.005,0),(-.0018,1.7),(.0021,3.1),(.0052,4.4)):
        p=2*np.pi*np.cumsum(f*(1+det)*(1+.0032*np.sin(2*np.pi*(4.8+det*90)*t+ph)))/SR
        for k in range(1,min(14,int(8000/f)+2)): x=x+np.sin(k*p+ph*k)/k
    return .105*v*low(x,cut)*env(len(t),a,.3)
def stab(f,d,v): return strings(f,min(d,.16),v*1.5,3600,.012)
def cello(f,d,v): return strings(f,d,v*1.7,1500,.09)
def glass(f,d,v):
    t=T(d+1.2); x=np.sin(vib(f,t,.003,3.1,.5))+.22*np.sin(2*np.pi*f*2.005*t)+.1*np.sin(2*np.pi*f*3.99*t); return .4*v*x*env(len(t),.22,1.0)
def horn(f,d,v):
    t=T(d+.12); p=vib(f,t,.003,4.6,.5); sw=np.minimum(1,t/.09); x=sum(np.sin(k*p)*sw**(k*.6)/k**1.15 for k in range(1,9)); return .36*v*low(x,1900)*env(len(t),.05,.12)
# --- Percussion ------------------------------------------------------------
def kick(v): t=T(.38); return v*1.1*np.sin(2*np.pi*(46*t+9.5*(1-np.exp(-t*26))))*np.exp(-t*9)
def tom(v,f=95): t=T(.42); return v*(np.sin(2*np.pi*(f*t+5*(1-np.exp(-t*18))))+.12*low(rng.normal(0,1,len(t)),1800)*np.exp(-t*30))*np.exp(-t*8)
def snare(v): t=T(.2); return v*(.42*band(rng.normal(0,1,len(t)),900,7500)*np.exp(-t*21)+.4*np.sin(2*np.pi*190*t)*np.exp(-t*28))
def shaker(v): t=T(.09); return v*.22*band(rng.normal(0,1,len(t)),4500,12000)*np.sin(np.pi*t/.09)**1.5
def tick(v,hi=True): t=T(.06); f=2350 if hi else 1650; return v*.5*(np.sin(2*np.pi*f*t)+.5*np.sin(2*np.pi*f*2.7*t))*np.exp(-t*95)
def wood(v,f=820): t=T(.1); return v*.55*np.sin(2*np.pi*f*t)*np.exp(-t*48)
def clap(v): t=T(.18); return v*.45*band(rng.normal(0,1,len(t)),800,4200)*(np.exp(-t*24)+.7*np.exp(-np.abs(t-.012)*200)+.6*np.exp(-np.abs(t-.024)*200))
def cym(v,d=1.6): t=T(d); return v*.3*band(rng.normal(0,1,len(t)),4800,14000)*np.exp(-t*3)
def chime(v): t=T(2.6); return v*.35*sum(a*np.sin(2*np.pi*f*t)*np.exp(-t*k) for f,a,k in((392,1,1.5),(784*1.19,.6,2.2),(392*2.76,.4,3),(196,.6,1.2)))
KIT={'k':kick,'t':tom,'T':lambda v:tom(v,70),'s':snare,'h':shaker,'i':tick,'o':lambda v:tick(v,False),'w':wood,'W':lambda v:wood(v,610),'c':clap,'x':cym,'B':chime}

class Song:
    def __init__(self,key,mode,bpm,bars,meter):
        self.key,self.scale,self.beat,self.bars,self.meter=key,MODES[mode],60/bpm,bars,meter
        self.n=int(bars*meter*self.beat*SR); self.stems={}
    def hz(self,deg,octave=0,flat=0):
        o,i=divmod(deg-1,7); return 440*2**((self.key+self.scale[i]+12*(o+octave)+flat-69)/12)
    def put(self,stem,x,at,pan=0.0,wet=.25):
        buf=self.stems.setdefault(stem,np.zeros((3,self.n+SR*6))); i=int(at*self.beat*SR); i=max(0,i); m=min(len(x),buf.shape[1]-i); a=(pan+1)*np.pi/4
        buf[0,i:i+m]+=x[:m]*np.cos(a); buf[1,i:i+m]+=x[:m]*np.sin(a); buf[2,i:i+m]+=x[:m]*wet
    def tune(self,stem,ins,text,octave=0,v=.6,pan=0.0,wet=.3,at=0.0,late=.006):
        # "5,:1/2 1:1 0:2" is degree, octave marks, beats; bars are only for reading.
        t=at*self.meter
        for w in text.replace('|',' ').split():
            d,b=w.split(':'); b=eval(b); 
            if d.rstrip("',b#")!='0':
                o=d.count("'")-d.count(','); f=self.hz(int(d.rstrip("',b#")),octave+o,d.count('#')-d.count('b'))
                self.put(stem,ins(f,b*self.beat*.96,v*(1.08 if (t%self.meter)<.01 else .92)*rng.uniform(.93,1.05)),t+rng.normal(0,late)/self.beat,pan,wet)
            t+=b
        return t/self.meter
    def chord(self,name):
        # "1" "6" "5/7" "4m" "b7": a diatonic triad, optional bass degree.
        root,_,low_=name.partition('/'); r=int(root.strip('mb7M') or root); ds=[r,r+2,r+4]+([r+6] if 'M' in root else [])
        return ds,int(low_) if low_ else r
    def chords(self,stem,names,fn):
        for i,n in enumerate(names):
            if n!='-': fn(i*self.meter,*self.chord(n))
    def beatbox(self,stem,pattern,v=.5,step=.25,bars=None,wet=.12,pan=.0):
        # One bar per string, or a list of layered strings.
        for b in (bars if bars is not None else range(self.bars)):
            for k,line in enumerate(pattern if isinstance(pattern,list) else [pattern]):
                line=line.replace(' ','')
                for i,c in enumerate(line):
                    if c in KIT: self.put(stem,KIT[c](v*(1.0 if i%4==0 else .78)*rng.uniform(.88,1.05)),b*self.meter+i*step+rng.normal(0,.003)/self.beat,pan+(-.25 if c in 'hio' else .1*k),wet)
    def master(self,stem,size=1.9,wet=.5,gain=.72):
        b=self.stems[stem]; m=b.shape[1]; k=int(size*SR); t=np.arange(k)/SR
        L=1
        while L<m+k: L*=2
        S=np.fft.rfft(b[2],L); out=np.zeros((2,m))
        for c in(0,1):
            ir=rng.normal(0,1,k)*np.exp(-t*6.2/size)*np.minimum(1,t/.012); ir=low(ir,4200); ir/=np.sqrt((ir**2).sum()); out[c]=b[c]+wet*np.fft.irfft(S*np.fft.rfft(ir,L),L)[:m]
        # What rings past the last bar belongs to the first.
        x=out[:,:self.n].copy(); tail=out[:,self.n:self.n*2]; x[:,:tail.shape[1]]+=tail
        X=np.fft.rfft(x,axis=1); f=np.fft.rfftfreq(self.n,1/SR); X*=1-1/(1+(f/32)**4); x=np.fft.irfft(X,self.n,axis=1); self.level=getattr(self,'level',None) or np.sqrt((x**2).mean())*1.0
        return np.tanh(x/np.abs(x).max()*1.25)*gain if True else x
def arp(song,stem,ins,shape,step,octave=0,v=.3,pan=.2,wet=.35):
    def f(at,ds,lo):
        for i,k in enumerate(shape):
            if k is None: continue
            o,j=divmod(k,len(ds)); song.put(stem,ins(song.hz(ds[j],octave+o),step*song.beat*.95,v*rng.uniform(.85,1.05)),at+i*step+rng.normal(0,.005)/song.beat,pan*np.sin(i*1.9),wet)
    return f
def pad(song,stem,ins,octave=-1,v=.3,wet=.45,hold=.98):
    return lambda at,ds,lo:[song.put(stem,ins(song.hz(d,octave),song.meter*song.beat*hold,v),at,p,wet) for d,p in zip(ds,(-.45,.1,.5,.3))]
def low_line(song,stem,ins,beats,octave=-2,v=.6,alt=False):
    return lambda at,ds,lo:[song.put(stem,ins(song.hz(lo if not(alt and i%2) else ds[2]-7,octave),.8*song.beat*(beats[i+1]-b if i+1<len(beats) else song.meter-b),v),at+b,0,.1) for i,b in enumerate(beats)]

WICK="5,:.5 1:.5 2:.5 3:1.5 2:.5 1:.5 | 6,:1 1:.5 3:1.5 2:1 | 4:1 3:.5 2:.5 1:1 6,:1 | 2:2.5 5,:.5 7,:.5 2:.5 | 5,:.5 1:.5 2:.5 3:1.5 5:1 | 6:1.5 5:.5 3:1 1:1 | 4:1 3:.5 2:.5 4:1 2:.5 7,:.5 | 1:3 0:1"
WICK_B="6:1.5 5:.5 4:1 6:1 | 5:1.5 3:.5 1:2 | 4:1 4:.5 3:.5 2:1 4:1 | 5:3 0:1 | 6:1 1':1 7:.5 6:.5 5:1 | 5:1.5 3:.5 7,:1 3:1 | 2:1 3:.5 4:.5 5:1 7,:1 | 1:3 0:1"
WC=['1','6','4','5','1','6','2','1']; WCB=['4','1','2','5','4','3','2','1']

def hub():
    s=Song(65,'major',104,32,3); A="3:1 5:1 5:1 | 6:2 5:1 | 4:1 2:1 4:1 | 3:3 | 3:1 5:1 1':1 | 7:2 6:1 | 5:1 4:1 2:1 | 1:3"; B="6:1.5 7:.5 1':1 | 6:2 4:1 | 5:1.5 6:.5 5:1 | 3:3 | 4:1 4:1 6:1 | 5:1 3:1 1:1 | 2:1 3:1 4:1 | 5:3"
    ca=['1','4','5','1','1','3','5','1']; cb=['4','4','1','6','2','1','2','5']; ch=ca+ca+cb+ca
    s.tune('a',accord,A,0,.62,-.15); s.tune('a',reed,A,0,.5,.25,at=8); s.tune('a',flute,A,1,.22,.35,at=8); s.tune('a',accord,B,0,.55,-.15,at=16); s.tune('a',box,B,1,.3,.4,at=16); s.tune('a',accord,A,0,.55,-.15,at=24); s.tune('a',box,A,1,.35,.35,at=24)
    s.chords('a',ch,low_line(s,'a',bass,[0],-2,.62)); s.chords('a',ch,lambda at,ds,lo:[s.put('a',pizz(s.hz(d,-1),.3,.42),at+b,.3*k-.3,.25) for b in(1,2) for k,d in enumerate(ds)]); s.beatbox('a','i.o.i.',.26,.5); return s
def morning():
    s=Song(67,'major',88,32,4); A="3:1.5 5:.5 6:1 5:1 | 3:1 2:.5 1:.5 2:2 | 1:1.5 2:.5 4:1 6:1 | 5:4 | 3:1.5 5:.5 1':1 7:1 | 6:1 5:.5 4:.5 6:2 | 5:1 3:.5 4:.5 2:1 5,:1 | 1:3 0:1"
    ca=['1','5/7','4','1','1','4','5','1']; ch=ca+WC+WCB+ca
    s.tune('a',flute,A,0,.5,.1); s.tune('a',bell,WICK,0,.52,-.2,at=8); s.tune('a',flute,WICK_B,0,.5,.1,at=16); s.tune('a',bell,WICK_B,1,.2,-.3,at=16); s.tune('a',flute,A,0,.46,.1,at=24); s.tune('a',box,A,1,.3,-.3,at=24)
    s.chords('a',ch,arp(s,'a',harp,[0,1,2,3,4,3,2,1],.5,-1,.34)); s.chords('a',ch,pad(s,'a',strings,-1,.22)); s.chords('a',ch,low_line(s,'a',bass,[0,2.5],-2,.42))
    s.beatbox('a','..h...h...h...h.',.3,bars=range(8,32)); return s
def noon():
    s=Song(62,'mixo',126,32,4); A="1:.5 3:.5 5:.5 3:.5 6:.5 5:.5 3:1 | 4:.5 4:.5 6:.5 4:.5 5:1.5 0:.5 | 7:.5 6:.5 5:.5 4:.5 6:.5 5:.5 3:1 | 2:.5 3:.5 4:.5 2:.5 5:1 0:1 | 1:.5 3:.5 5:.5 3:.5 6:.5 5:.5 1':1 | 7:.5 7:.5 6:.5 4:.5 6:1.5 0:.5 | 5:.5 4:.5 3:.5 2:.5 4:.5 3:.5 2:.5 7,:.5 | 1:1 5,:.5 5,:.5 1:1 0:1"
    B="6:1 6:.5 5:.5 4:1 0:1 | 5:1 5:.5 4:.5 3:1 0:1 | 4:.5 5:.5 6:.5 7:.5 1':1 6:1 | 5:1 0:.5 5:.5 6:.5 7:.5 5:1 | 6:1 6:.5 5:.5 4:1 6:1 | 5:1 5:.5 3:.5 1:1 3:1 | 2:.5 3:.5 4:.5 5:.5 4:.5 3:.5 2:.5 4:.5 | 5:1 5:.5 5:.5 5:1 0:1"
    ca=['1','4','7','5','1','7','5','1']; cb=['4','1','4','5','4','1','2','5']; ch=ca+ca+cb+ca
    s.tune('a',reed,A,0,.55,-.2); s.tune('a',reed,A,0,.5,-.2,at=8); s.tune('a',pizz,A,1,.5,.35,at=8); s.tune('a',bassoon,B,-1,.6,-.1,at=16); s.tune('a',box,B,1,.3,.4,at=16); s.tune('a',reed,A,0,.5,-.2,at=24); s.tune('a',flute,A,1,.3,.3,at=24)
    s.chords('a',ch,low_line(s,'a',bassoon,[0,2],-2,.5,True)); s.chords('a',ch,lambda at,ds,lo:[s.put('a',pizz(s.hz(d,-1),.2,.4),at+b,.35,.2) for b in(1,3) for d in ds])
    s.beatbox('a',['i.o.i.o.i.o.i.o.','w.......W...w.w.'],.3); return s
def afternoon():
    s=Song(63,'major',92,24,6); A="3:2 1:1 5,:3 | 2:2 3:1 4:3 | 3:2 5:1 6:2 5:1 | 2:6 | 3:2 1:1 5,:3 | 4:2 5:1 6:3 | 5:2 4:1 2:2 7,:1 | 1:6"; B="6:3 5:2 4:1 | 5:3 3:3 | 4:2 3:1 2:2 4:1 | 3:6 | 6:3 1':2 6:1 | 5:3 3:2 1:1 | 2:2 3:1 4:2 2:1 | 5:6"
    ca=['1','4','6','5','1','4','5','1']; cb=['4','1','2','6','4','1','2','5']; ch=ca+cb+ca
    s.tune('a',box,A,0,.72,-.1); s.tune('a',cello,B,-1,.5,.15,at=8); s.tune('a',box,B,1,.3,-.35,at=8); s.tune('a',box,A,0,.6,-.1,at=16); s.tune('a',flute,A,0,.26,.3,at=16)
    s.chords('a',ch,arp(s,'a',harp,[0,1,2,3,2,1],1,-1,.36)); s.chords('a',ch,pad(s,'a',strings,-1,.26)); s.chords('a',ch,low_line(s,'a',bass,[0],-2,.42)); return s
def storm():
    s=Song(57,'dorian',138,32,4); A="1:1 5:1 4:.5 3:.5 4:1 | 5:1.5 4:.5 3:1 1:1 | 7,:1 2:1 4:.5 3:.5 2:1 | 1:3 0:1 | 1:1 5:1 7:.5 6:.5 5:1 | 6:1.5 5:.5 4:1 6:1 | 5:1 4:.5 3:.5 2:1 7,:1 | 1:3 0:1"; B="1':1.5 7:.5 6:1 5:1 | 6:1.5 5:.5 4:2 | 5:1 6:.5 5:.5 4:1 3:1 | 2:3 0:1 | 1':1.5 7:.5 6:1 1':1 | 7:1 6:.5 5:.5 6:1 4:1 | 5:1 3:.5 4:.5 5:1 7:1 | 5:4"
    ca=['1','1','7','1','1','4','5','1']; cb=['4','4','1','5','4','7','1','5']; ch=ca+ca+cb+ca
    s.tune('a',accord,A,1,.7,-.1); s.tune('a',reed,A,1,.45,.3,at=8); s.tune('a',accord,A,1,.45,-.1,at=8); s.tune('a',horn,B,0,.6,.1,at=16); s.tune('a',strings,B,1,.45,-.2,at=16); s.tune('a',accord,A,1,.6,-.1,at=24); s.tune('a',flute,A,2,.24,.35,at=24)
    s.chords('a',ch,arp(s,'a',pizz,[0,2,1,2,3,2,1,2],.5,0,.42)); s.chords('a',ch,low_line(s,'a',bass,[0,1.5,3],-1,.6)); s.chords('a',ch,pad(s,'a',strings,0,.16)); s.beatbox('a',['h.hhh.hhh.hhh.hh','T.....t.T...t...'],.36); return s
def midnight():
    s=Song(61,'minor',76,20,4); A="5:1.5 4:.5 3:1 1:1 | 2:1.5 3:.5 5,:2 | 6,:1 1:1 4:1.5 3:.5 | 2:4 | 5:1.5 4:.5 3:1 5:1 | 6:1.5 5:.5 3:2 | 4:1 3:.5 2:.5 1:1 7,#:1 | 1:4"; B="3:1 5:1 1':2 | 7:1.5 6:.5 5:2 | 6:1 5:.5 4:.5 3:1 4:1 | 5:4"
    ca=['1','5','4','5','1','6','4','1']; ch=ca+['3','7','4','5']+ca
    s.tune('a',bell,A,1,.6,-.15); s.tune('a',cello,B,0,.55,.1,at=8); s.tune('a',cello,A,0,.5,.1,at=12); s.tune('a',bell,A,1,.34,-.3,at=12)
    s.chords('a',ch,pad(s,'a',strings,-1,.3)); s.chords('a',ch,arp(s,'a',box,[None,2,None,4,None,3,None,5],.5,0,.17,.5)); s.chords('a',ch,low_line(s,'a',bass,[0,2],-2,.4)); s.beatbox('a','i.......o.......',.2); return s
def thirteen():
    # Thirteen quavers to the bar. Of course there are.
    s=Song(64,'lydian',118,16,6.5); A="5:1 3:.5 2:1 1:1 2:1 3:2 | 4#:1 3:.5 2:1 7,:1 2:1 5:2 | 6:1 5:.5 3:1 2:1 3:1 1:2 | 2:3.5 5,:1 7,:1 2:1 | 5:1 3:.5 2:1 1:1 5:1 7:2 | 6:1 5:.5 3:1 5:1 4:1 2:2 | 3:1 2:.5 1:1 6,:1 7,:1 2:2 | 1:4.5 0:2"
    A=A.replace('4#','4'); ch=['1','2','6','5','1','2','4','1']*2
    s.tune('a',glass,A,0,.55,-.2,.6); s.tune('a',bell,A,0,.42,.2,.5,at=8); s.tune('a',flute,A,1,.2,-.3,.5,at=8)
    s.chords('a',ch,arp(s,'a',harp,[0,2,1,3,2,0,2,1,4,3,2,1,3],.5,-1,.32,.5)); s.chords('a',ch,pad(s,'a',glass,-1,.16)); s.chords('a',ch,low_line(s,'a',bass,[0,3.5],-2,.4)); s.beatbox('a','i.oi.oi.oi.oo',.2,.5); return s
def minute():
    s=Song(62,'minor',144,32,4); A="1:1 5:1.5 4:.5 3:1 | 2:1.5 3:.5 1:2 | 6,:1 4:1.5 3:.5 2:1 | 5:4 | 1:1 5:1.5 6:.5 7:1 | 1':1.5 7:.5 6:1 5:1 | 4:1 3:1 2:1 7,#:1 | 1:4"; W=WICK.replace('3:','3:')
    ca=['1','1','4','5','1','6','4','1']; cw=['3','1','6','7','3','1','4','3']; ch=ca+ca+cw+ca
    s.tune('a',horn,A,0,.62,.1); s.tune('a',strings,A,1,.6,-.2,at=8); s.tune('a',horn,A,0,.4,.1,at=8)
    # Wick's tune in the relative major: a little light in the engine room.
    r=Song(65,'major',144,32,4); r.stems=s.stems; r.tune('a',bell,WICK,0,.6,-.1,at=16); r.tune('a',strings,WICK,0,.4,.2,at=16)
    s.tune('a',strings,A,1,.6,-.2,at=24); s.tune('a',horn,A,0,.6,.1,at=24); s.tune('a',bell,A,1,.25,.35,at=24)
    s.chords('a',ch,arp(s,'a',stab,[0,2,1,2,0,2,1,2],.5,-1,.32,.3)); s.chords('a',ch,low_line(s,'a',bass,[0,1.5,2.5],-2,.62)); s.beatbox('a',['iioiiioiiioiiioi','T.......T.....t.'],.3); return s
def sad():
    s=Song(60,'major',66,16,4); s.tune('a',piano,WICK,0,.7,0,.5); s.tune('a',piano,WICK_B,0,.62,0,.5,at=8); s.tune('a',cello,WICK_B,-1,.34,.3,.5,at=8); ch=WC+WCB
    s.chords('a',ch,arp(s,'a',piano,[0,None,2,None,1,None,2,None],.5,-1,.3,.2)); s.chords('a',ch[8:],lambda at,ds,lo:pad(s,'a',strings,-1,.2)(at+32,ds,lo)); s.chords('a',ch,low_line(s,'a',piano,[0],-2,.4)); return s
def champion():
    s=Song(60,'harm',152,32,4); A="1:.5 1:.5 5:1 4:.5 3:.5 2:1 | 3:.5 2:.5 1:1 7,:1 5,:1 | 1:.5 1:.5 5:1 6:.5 5:.5 4:1 | 5:3 0:1 | 6:1 6:.5 5:.5 4:1 6:1 | 5:1 5:.5 4:.5 3:1 1:1 | 4:.5 3:.5 2:.5 1:.5 7,:1 2:1 | 1:3 0:1"; B="1':1 7:.5 6:.5 5:2 | 6:1 5:.5 4:.5 3:2 | 4:1 3:.5 2:.5 1:1 3:1 | 2:1 5:1 7:1 2':1 | 1':1 7:.5 6:.5 5:1 1':1 | 6:1 5:.5 4:.5 6:2 | 5:.5 4:.5 3:.5 2:.5 4:1 7,:1 | 1:2 5,:1 1:1"
    ca=['1','5','1','5','4','1','5','1']; cb=['1','4','4','5','1','4','5','1']; ch=ca+ca+cb+ca
    s.tune('a',horn,A,0,.72,.1); s.tune('a',stab,A,1,.62,-.2,at=8); s.tune('a',horn,A,0,.6,.1,at=8); s.tune('a',strings,B,0,.75,-.1,at=16); s.tune('a',bassoon,B,-1,.45,.3,at=16); s.tune('a',horn,A,0,.72,.1,at=24); s.tune('a',strings,A,1,.55,-.2,at=24); s.tune('a',box,A,2,.18,.4,at=24)
    s.chords('a',ch,arp(s,'a',stab,[0,0,1,0,2,0,1,0],.5,-1,.4,.3)); s.chords('a',ch,low_line(s,'a',bass,[0,.5,1.5,2,3],-2,.72)); s.beatbox('a',['k..kk...k..kk.k.','....s.......s..s','h.h.h.h.h.h.h.h.'],.55); s.beatbox('a','x...............',.5,bars=range(0,32,8)); return s
def almanac():
    # A waltz that has been marked for neatness. Then the pen slips.
    s=Song(59,'harm',178,48,3); A="5:1 1':1 7:1 | 1':2 5:1 | 6:1 5:1 4:1 | 5:3 | 4:1 6:1 5:1 | 4:2 3:1 | 2:1 3:1 4:1 | 5:3 | 5:1 1':1 7:1 | 1':2 3':1 | 2':1 1':1 6:1 | 5:3 | 4:1 5:1 6:1 | 5:1 4:1 3:1 | 2:1 5:1 7,:1 | 1:3"; ch=(['1','1','4','1','4','1','5','5','1','1','4','5','4','1','5','1'])*3
    s.tune('a',reed,A,0,.6,-.2); s.tune('a',box,A,1,.36,.3); s.tune('a',strings,A,1,.66,-.1,at=16); s.tune('a',horn,A,0,.45,.2,at=16); s.tune('a',strings,A,1,.7,-.1,at=32); s.tune('a',horn,A,0,.6,.2,at=32); s.tune('a',bell,A,2,.2,.4,at=32)
    s.chords('a',ch,low_line(s,'a',bass,[0],-1,.72)); s.chords('a',ch,lambda at,ds,lo:[s.put('a',stab(s.hz(d,0),.12,.36),at+b,.3*k-.3,.25) for b in(1,2) for k,d in enumerate(ds)]); s.beatbox('a',['k...........','....c...c...','i.i.i.i.i.i.'],.5); s.beatbox('a',['k.....k.k...','x...........'],.35,bars=range(32,48,4)); return s

def fight(s,ch,name):
    # The second stem: same bars, same harmony, rolled-up sleeves.
    m=s.meter; q=int(m*4); slow=s.beat>.6; step=.25
    k=''.join('k' if i%8==0 or i%16==10 else '.' for i in range(q)); n=''.join('s' if i%8==4 else ('t' if i%16==15 else '.') for i in range(q)); h=''.join('h' if i%2==0 else '.' for i in range(q))
    if m==3: k,n,h='k.......k...','....s...s...','h.h.h.h.h.h.'
    if m==6: k,n,h='k.....k...k.k.......k...','......s.....t.....s...t.','h.h.h.h.h.h.h.h.h.h.h.h.'
    if m==6.5: k,n,h='k.....k...k...k.....k.....','....s.....t.....s.....s.t.','h.h.h.h.h.h.h.h.h.h.h.h.h.'
    s.beatbox('b',[k,n,h],.62); s.beatbox('b','x'+'.'*(q-1),.5,bars=range(0,s.bars,8))
    shape=[0,0,2,0,1,0,2,1] if m==4 else ([0,2,1]*4)[:int(m*2)] if m!=6.5 else [0,0,2,0,1,0,2,0,1,0,2,1,2]
    s.chords('b',ch,arp(s,'b',stab,shape,.5,-1,.5,.35,.25)); s.chords('b',ch,low_line(s,'b',bass,[x for x in(0,1.5,2.5,3,4.5,5.5) if x<m],-2,.75))
    s.chords('b',ch,lambda at,ds,lo:[s.put('b',horn(s.hz(d,-1),.7*s.beat,.34),at,.2,.3) for d in ds])
HARMONY={}
def capture(fn):
    # Each piece hands its chord list to fight() through the first call.
    got=[]; old=Song.chords
    def spy(self,stem,names,f): got.append(names); return old(self,stem,names,f)
    Song.chords=spy; s=fn(); Song.chords=old; return s,max(got,key=len)
def write(path,x,q='3'):
    raw=(np.clip(x,-1,1)*32767).astype('<i2').T.tobytes()
    subprocess.run(['ffmpeg','-y','-loglevel','error','-f','s16le','-ar',str(SR),'-ac','2','-i','-','-c:a','libvorbis','-q:a',q,path],input=raw,check=True)

# --- Voices ----------------------------------------------------------------
VOWEL={'a':(760,1250,2600),'e':(520,1850,2550),'i':(300,2250,3000),'o':(480,880,2500),'u':(330,780,2300)}
CAST={ # pitch, formant shift, breath, roughness, length, vowels
 'wick':(430,1.45,.10,.0,.085,'ieaiea'),'bombazine':(112,.80,.12,.35,.13,'ouaoua'),'nettle':(196,1.02,.10,.22,.10,'aeoeia'),'tock':(340,1.25,.04,.06,.07,'uiueoi'),
 'vesper':(124,.92,.30,.03,.14,'ouoaeo'),'almanac':(268,1.18,.05,.0,.078,'ieiaei'),'morning':(250,1.10,.22,.0,.13,'aeoaia'),'shadow':(92,.75,.5,.4,.15,'uouoau')}
def voice(name):
    f0,shift,breath,rough,d,vs=CAST[name]
    for i,vw in enumerate(vs):
        t=T(d*1.6); glide=[1.12,.94,1.05,.88,1.2,1.0][i]; f=f0*(1+(glide-1)*(1-t/t[-1]))*(1+.02*np.sin(2*np.pi*6*t)); 
        if rough: f=f*(1+rough*.06*np.sign(np.sin(2*np.pi*27*t)))
        p=2*np.pi*np.cumsum(f)/SR; x=np.zeros(len(t))
        for k in range(1,int(5200/f0)):
            h=k*f0*glide**.5; a=sum(g*np.exp(-((h-F*shift)/(90+F*.09))**2) for F,g in zip(VOWEL[vw],(1,.62,.3))); x+=(a+.02/k)*np.sin(k*p+k*k*.3)
        x/=np.abs(x).max(); n=band(rng.normal(0,1,len(t)),600*shift,3800*shift); x+=breath*n/np.abs(n).max()*(1+3*np.exp(-t*60)); x*=np.sin(np.pi*np.minimum(1,t/t[-1])**.55)**.8
        if name=='tock': x[:int(.006*SR)]+=np.linspace(1,0,int(.006*SR))*.7
        y=low(x,5200)[::2]; y=(y/np.abs(y).max()*.7*32767).astype('<i2')
        with wave.open(os.path.join(OUT,'voice_%s_%d.wav'%(name,i)),'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR//2); w.writeframes(y.tobytes())

HOURS={f.__name__:f for f in(hub,morning,noon,afternoon,storm,midnight,thirteen,minute)}; SOLO={f.__name__:f for f in(sad,champion,almanac)}
if __name__=='__main__':
    os.makedirs(OUT,exist_ok=True); want=sys.argv[1:] or list(HOURS)+list(SOLO)+['voices']
    for n in want:
        if n=='voices': [voice(c) for c in CAST]; continue
        s,ch=capture((HOURS|SOLO)[n])
        write(os.path.join(OUT,n+'.ogg'),s.master('a',2.6 if n in('sad','midnight','thirteen') else 1.8,.6 if n in('sad','midnight','thirteen') else .42))
        if n in HOURS: fight(s,ch,n); write(os.path.join(OUT,n+'_fight.ogg'),s.master('b',1.2,.3))
        print(n,round(s.n/SR,1),'s')
