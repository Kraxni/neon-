"""The Missing Tuesday, played by a small orchestra.

python3 tools/story_score.py [names]   writes audio/story/*.ogg and the voices.
Needs NumPy, FFmpeg, FluidSynth and the MIT-licensed MuseScore General
SoundFont (Debian: fluidsynth musescore-general-soundfont; or set SOUNDFONT).
Every hour has a tune, a colour and a second stem in the same bars that joins
when the fighting starts. Wick's five notes turn up in most of them.
"""
import os, struct, subprocess, sys, tempfile, wave
import numpy as np
SR=44100
FONT=os.environ.get('SOUNDFONT') or next((f for f in('/usr/share/sounds/sf3/MuseScore_General_Full.sf3','/usr/share/sounds/sf3/MuseScore_General.sf3') if os.path.exists(f)),'')
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','audio','story')
rng=np.random.default_rng(7)
MODES={'major':[0,2,4,5,7,9,11],'minor':[0,2,3,5,7,8,10],'dorian':[0,2,3,5,7,9,10],'mixo':[0,2,4,5,7,9,10],'lydian':[0,2,4,6,7,9,11],'harm':[0,2,3,5,7,8,11]}

# --- The band: an instrument turns pitch, length and weight into a note -----
class Player:
    # bank, program, level, lowest and highest note it is happy to play,
    # how much of the written length it holds, and whether phrases swell.
    def __init__(self,bank,prog,level,lo,hi,hold=1.0,swell=False,least=0.0): self.__dict__.update(bank=bank,prog=prog,level=level,lo=lo,hi=hi,hold=hold,swell=swell,least=least)
    def __call__(self,f,d,v):
        n=int(round(69+12*np.log2(f/440)))
        while n<self.lo: n+=12
        while n>self.hi: n-=12
        return (self,n,max(self.least,d*self.hold),v)
flute=Player(0,73,96,60,93,1.03,True); piccolo=Player(0,72,64,74,103,1.0,True); oboe=Player(0,68,86,58,86,1.03,True); clarinet=Player(0,71,96,50,88,1.03,True); bassoon=Player(0,70,100,34,70,.9); cor=Player(0,69,88,52,79,1.03,True)
horn=Player(0,60,104,41,77,1.0,True); trumpet=Player(0,56,78,55,84,.95,True); trombone=Player(0,57,84,40,70,.95,True); tuba=Player(0,58,92,28,55,.9)
violins=Player(20,49,92,55,96,1.05,True); quick=Player(20,48,90,55,96,1.0,True); strings=Player(0,49,80,36,88,1.05,True); stab=Player(0,48,92,36,90,.8); pizz=Player(0,45,104,36,88,1.0,least=.3); tremolo=Player(0,44,74,40,88,1.0,True)
cello=Player(0,42,112,36,72,1.04,True); violin=Player(0,40,96,55,96,1.04,True); lows=Player(50,49,96,26,55,1.0,True); plucked=Player(50,45,116,26,55,1.0,least=.4); bass=Player(0,32,110,26,55,1.0); fiddle=Player(0,110,90,55,90,.98,True)
harp=Player(0,46,104,28,100,2.6); piano=Player(0,0,100,24,100,1.3); celesta=Player(0,8,104,55,103,2.0); glock=Player(0,9,66,72,103,2.0); musicbox=Player(0,10,100,55,98,2.0); vibes=Player(0,11,92,50,86,2.0); marimba=Player(0,12,100,45,90,1.0,least=.25); dulcimer=Player(0,15,84,48,88,1.6); tubular=Player(0,14,76,55,77,3.0); timpani=Player(0,47,116,36,57,1.0,least=.6)
accord=Player(0,21,80,48,88,.98,True); guitar=Player(0,24,98,40,83,1.4); choir=Player(0,52,82,43,84,1.05,True); oohs=Player(0,53,82,48,84,1.05,True); whistle=Player(0,78,60,67,96,1.0,True); glass=Player(0,92,70,48,91,1.1,True); warm=Player(0,89,62,40,84,1.05,True)
taiko=Player(0,116,120,30,60,1.0,least=.5); KITS=Player(128,48,112,0,127,1.0,least=.2); DRUM=Player(128,0,86,0,127,1.0,least=.12); SIDE=Player(128,56,64,0,127,1.0,least=.12)
def hit(player,note,gain=1.0): return lambda v:(player,note,max(.12,player.least),v*gain)
KIT={'k':hit(KITS,36,1.25),'t':hit(taiko,52),'T':hit(taiko,43,1.1),'s':hit(KITS,38,.95),'h':hit(DRUM,82,.8),'H':hit(DRUM,42,.55),'i':hit(DRUM,76,.6),'o':hit(DRUM,77,.6),'w':hit(DRUM,76,.9),'W':hit(DRUM,77,.9),'c':hit(DRUM,39,.8),'x':hit(KITS,49,.85),'g':hit(DRUM,54,.6),'y':hit(DRUM,81,.55),'B':hit(tubular,67),'r':hit(DRUM,51,.6)}

def number(n):
    out=[n&127]; n>>=7
    while n: out.insert(0,n&127|128); n>>=7
    return bytes(out)
def perform(notes,length,hall):
    # Fifteen chairs to a room. A bigger band plays in two rooms and is added up.
    who=[]; [who.append(id(e[1][0])) for e in notes if id(e[1][0]) not in who]
    if len(who)>15: a=perform([e for e in notes if id(e[1][0]) in who[:15]],length,hall); b=perform([e for e in notes if id(e[1][0]) in who[15:]],length,hall); m=min(a.shape[1],b.shape[1]); return a[:,:m]+b[:,:m]
    # Ten thousand ticks to the second: no tempo to round, so stems stay locked.
    # Played twice over; the second time round already has the first one's echo.
    seats={}; events=[]
    for at,(who,n,d,v),pan,wet in notes: seats.setdefault(id(who),[who,[],[]]); seats[id(who)][1].append(pan); seats[id(who)][2].append(wet)
    free=[c for c in range(16) if c!=9]; assert len(seats)<=15,len(seats)
    for k,seat in seats.items():
        c=seat.append(free.pop(0)) or seat[3]; who=seat[0]
        for cc,x in((0,who.bank>>7),(32,who.bank&127),(7,who.level),(10,int(64+58*np.clip(np.mean(seat[1]),-1,1))),(91,int(np.clip(np.mean(seat[2])*150,0,127))),(93,0),(11,112)): events.append((0,0,bytes((0xB0|c,cc,x))))
        events.append((0,1,bytes((0xC0|c,who.prog))))
        if who.swell:
            for k in range(int(2*length/.12)):
                t=k*.12; events.append((int(t*1e4)+5,0,bytes((0xB0|c,11,int(100+16*np.sin(2*np.pi*(t%length)/length*max(1,round(length/9.0))-1.2+c))))))
    for turn in(0,1):
        for at,(who,n,d,v),pan,wet in notes:
            c=seats[id(who)][3]; t=max(0.0,at+turn*length); vel=int(np.clip(26+112*v**.8,14,124))
            events.append((int((t+.02)*1e4),3,bytes((0x90|c,n,vel)))); events.append((int((t+.02+d)*1e4),2,bytes((0x80|c,n,0))))
    events.sort(key=lambda e:(e[0],e[1])); body=b'\0\xff\x51\x03'+(1000000).to_bytes(3,'big'); last=0
    for t,_,m in events: body+=number(t-last)+m; last=t
    body+=b'\0\xff\x2f\0'
    with tempfile.TemporaryDirectory() as room:
        mid,wav=os.path.join(room,'a.mid'),os.path.join(room,'a.wav')
        open(mid,'wb').write(b'MThd'+struct.pack('>IHHH',6,0,1,10000)+b'MTrk'+struct.pack('>I',len(body))+body)
        subprocess.run(['fluidsynth','-ni','-q','-r',str(SR),'-g','.45','-o','synth.midi-bank-select=mma','-o','synth.chorus.active=0','-o','synth.polyphony=512','-o','synth.reverb.room-size=%.2f'%hall,'-o','synth.reverb.damp=.35','-o','synth.reverb.width=1','-o','synth.reverb.level=.9','-T','wav','-O','s24','-F',wav,FONT,mid],check=True,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        raw=subprocess.run(['ffmpeg','-loglevel','error','-i',wav,'-f','f32le','-ac','2','-'],check=True,capture_output=True).stdout
    x=np.frombuffer(raw,'<f4').reshape(-1,2).T.astype(float); return x

# --- Still needed for the voices ---------------------------------------------
def T(d): return np.arange(int(d*SR))/SR
def low(x,fc): X=np.fft.rfft(x); f=np.fft.rfftfreq(len(x),1/SR); return np.fft.irfft(X/(1+(f/fc)**2)**1.0,len(x))
def band(x,lo,hi): X=np.fft.rfft(x); f=np.fft.rfftfreq(len(x),1/SR); return np.fft.irfft(X*(1/(1+(f/hi)**4))*(1-1/(1+(f/lo)**4)),len(x))

class Song:
    def __init__(self,key,mode,bpm,bars,meter,turns=2):
        self.key,self.scale,self.beat,self.bars,self.meter,self.turns=key,MODES[mode],60/bpm,bars*turns,meter,turns
        self.half=int(bars*meter*self.beat*SR); self.n=self.half*turns; self.stems={}
    def hz(self,deg,octave=0,flat=0):
        o,i=divmod(deg-1,7); return 440*2**((self.key+self.scale[i]+12*(o+octave)+flat-69)/12)
    def put(self,stem,note,at,pan=0.0,wet=.25): self.stems.setdefault(stem,[]).append((at*self.beat,note,pan,wet))
    def tune(self,stem,ins,text,octave=0,v=.6,pan=0.0,wet=.3,at=0.0,late=.006,snap=.96):
        # "5,:1/2 1:1 0:2" is degree, octave marks, beats; bars are only for reading.
        t=at*self.meter
        for w in text.replace('|',' ').split():
            d,b=w.split(':'); b=eval(b)
            if d.rstrip("',b#")!='0':
                o=d.count("'")-d.count(','); f=self.hz(int(d.rstrip("',b#")),octave+o,d.count('#')-d.count('b'))
                shape=1.10 if (t%self.meter)<.01 else(1.0 if b>=1 else .90)
                self.put(stem,ins(f,b*self.beat*snap,v*shape*rng.uniform(.94,1.05)),t+rng.normal(0,late)/self.beat,pan,wet)
            t+=b
        return t/self.meter
    def chord(self,name):
        # "1" "6" "5/7" "4m" "b7": a diatonic triad, optional bass degree.
        root,_,low_=name.partition('/'); r=int(root.strip('mb7M') or root); ds=[r,r+2,r+4]+([r+6] if 'M' in root else [])
        return ds,int(low_) if low_ else r
    def chords(self,stem,names,fn,at=0):
        for i,n in enumerate(names):
            if n!='-': fn((i+at)*self.meter,*self.chord(n))
    def beatbox(self,stem,pattern,v=.5,step=.25,bars=None,wet=.12,pan=.0):
        for b in (bars if bars is not None else range(self.bars)):
            for k,line in enumerate(pattern if isinstance(pattern,list) else [pattern]):
                for i,c in enumerate(line.replace(' ','')):
                    if c in KIT: self.put(stem,KIT[c](v*(1.0 if i%4==0 else .74)*rng.uniform(.86,1.06)),b*self.meter+i*step+rng.normal(0,.003)/self.beat,pan,wet)
    # Things an arranger adds once the tune works.
    def sweep(self,stem,bar,v=.4,up=True,ins=None,beats=1.5):
        # A harp glissando that lands on the bar line.
        ds=list(range(1,16)); ds=ds if up else ds[::-1]
        for i,d in enumerate(ds): self.put(stem,(ins or harp)(self.hz(d,-1),.3,v*(.5+.5*i/14)),bar*self.meter-beats+beats*i/15,.3,.4)
    def roll(self,stem,bar,deg=1,beats=2.0,v=.6):
        for i in range(int(beats*8)): self.put(stem,timpani(self.hz(deg,-2),.12,v*(.25+.75*i/(beats*8))),bar*self.meter-beats+i/8,-.2,.35)
        self.put(stem,timpani(self.hz(deg,-2),.8,v*1.15),bar*self.meter,-.2,.35)
    def crash(self,stem,bar,v=.55): self.put(stem,KIT['x'](v),bar*self.meter,.25,.4)
    def master(self,stem,hall=.6,loud=-19.0,part=1):
        n=self.n//part; notes=[e for e in self.stems[stem] if e[0]<n/SR-.02]; x=perform(notes,n/SR,hall)
        # What rings past the last bar belongs to the first.
        k=int(.03*SR); x=np.pad(x,((0,0),(0,max(0,n*2-x.shape[1])))); w=np.sin(np.linspace(0,np.pi/2,k))**2; seam=x[:,n-k:n]*w+x[:,n*2-k:n*2]*(1-w)
        x=x[:,n:n*2].copy(); x[:,-k:]=seam
        X=np.fft.rfft(x,axis=1); f=np.fft.rfftfreq(n,1/SR); X*=(1-1/(1+(f/34)**4))*(1+1.1/(1+(3200/np.maximum(f,1))**2))*(1-(.42 if stem=='b' else .22)/(1+(f/170)**2)); x=np.fft.irfft(X,n,axis=1)
        # The loudest quarter sets the level, so that a hushed opening stays hushed.
        k=SR//2; e=np.sort(np.sqrt((x[:,:n//k*k]**2).mean(0).reshape(-1,k).mean(1))); x*=10**(loud/20)/e[-max(1,len(e)//4):].mean()
        return limit(x)
def limit(x,top=.89):
    # Look-ahead peak limiter: the drums keep their front edge.
    k=int(.004*SR); peak=np.abs(x).max(0); m=int(np.ceil(len(peak)/k)); p=np.pad(peak,(0,m*k-len(peak))).reshape(m,k).max(1)
    p=np.maximum(np.maximum(p,np.roll(p,1)),np.roll(p,-1)); g=np.minimum(1,top/np.maximum(p,1e-9)); rel=np.empty(m); now=1.0
    for turn in(0,1):
        for i in range(m): now=min(g[i],now+(1-now)*.035); rel[i]=now
    return x*np.interp(np.arange(x.shape[1]),np.arange(m)*k+k/2,rel)
def arp(song,stem,ins,shape,step,octave=0,v=.3,pan=.2,wet=.35):
    def f(at,ds,lo):
        for i,k in enumerate(shape):
            if k is None: continue
            o,j=divmod(k,len(ds)); song.put(stem,ins(song.hz(ds[j],octave+o),step*song.beat*.95,v*(1.12 if i==0 else 1)*rng.uniform(.85,1.05)),at+i*step+rng.normal(0,.005)/song.beat,pan,wet)
    return f
def pad(song,stem,ins,octave=-1,v=.3,wet=.45,hold=.98,pan=.1):
    return lambda at,ds,lo:[song.put(stem,ins(song.hz(d,octave),song.meter*song.beat*hold,v),at,pan,wet) for d in ds]
def off(song,stem,ins,beats,octave=-1,v=.4,d=.25,pan=.2,wet=.25): return lambda at,ds,lo:[song.put(stem,ins(song.hz(k,octave),d,v),at+b,pan,wet) for b in beats for k in ds]
def low_line(song,stem,ins,beats,octave=-2,v=.6,alt=False):
    return lambda at,ds,lo:[song.put(stem,ins(song.hz(lo if not(alt and i%2) else ds[2]-7,octave),.9*song.beat*(beats[i+1]-b if i+1<len(beats) else song.meter-b),v),at+b,0,.15) for i,b in enumerate(beats)]
def answer(song,stem,ins,names,at=0,octave=0,v=.35,pan=-.3,wet=.4):
    # An inner voice in half bars that always takes the shortest road home.
    now=5; m=song.meter
    for i,name in enumerate(names):
        ds,_=song.chord(name); pool=[d+7*o for d in ds for o in(-1,0,1)]
        for h in(0,1):
            step=min(pool,key=lambda d:(abs(d-now)+(3 if d==now else 0)+.3*abs(d-5),d)); now=step
            song.put(stem,ins(song.hz(step,octave),m/2*song.beat,v),(at+i)*m+h*m/2,pan,wet)

WICK="5,:.5 1:.5 2:.5 3:1.5 2:.5 1:.5 | 6,:1 1:.5 3:1.5 2:1 | 4:1 3:.5 2:.5 1:1 6,:1 | 2:2.5 5,:.5 7,:.5 2:.5 | 5,:.5 1:.5 2:.5 3:1.5 5:1 | 6:1.5 5:.5 3:1 1:1 | 4:1 3:.5 2:.5 4:1 2:.5 7,:.5 | 1:3 0:1"
WICK_B="6:1.5 5:.5 4:1 6:1 | 5:1.5 3:.5 1:2 | 4:1 4:.5 3:.5 2:1 4:1 | 5:3 0:1 | 6:1 1':1 7:.5 6:.5 5:1 | 5:1.5 3:.5 7,:1 3:1 | 2:1 3:.5 4:.5 5:1 7,:1 | 1:3 0:1"
WC=['1','6','4','5','1','6','2','1']; WCB=['4','1','2','5','4','3','2','1']


def hub():
    # A waiting room waltz: accordion, a clock, and someone humming.
    s=Song(65,'major',108,32,3); A="3:1 5:1 5:1 | 6:2 5:1 | 4:1 2:1 4:1 | 3:3 | 3:1 5:1 1':1 | 7:2 6:1 | 5:1 4:1 2:1 | 1:3"; B="6:1.5 7:.5 1':1 | 6:2 4:1 | 5:1.5 6:.5 5:1 | 3:3 | 4:1 4:1 6:1 | 5:1 3:1 1:1 | 2:1 3:1 4:1 | 5:3"
    ca=['1','4','5','1','1','3','5','1']; cb=['4','4','1','6','2','1','2','5']; ch=ca+ca+cb+ca
    for r in(0,1):
        o=32*r; one,two,three=((accord,clarinet,musicbox),(violin,accord,flute))[r]
        s.tune('a',one,A,0,.55,-.15,at=o); s.tune('a',two,A,0,.5,.25,at=o+8); s.tune('a',flute,A,1,.3,.35,at=o+8); s.tune('a',(accord,cello)[r],B,-r,.55,-.15,at=o+16); s.tune('a',three,B,1,.4,.4,at=o+16); s.tune('a',violins,A,0,.5,-.2,at=o+24); s.tune('a',musicbox,A,1,.45,.35,at=o+24); s.tune('a',accord,A,0,.4,-.1,at=o+24)
        s.chords('a',ch,low_line(s,'a',plucked,[0],-2,.66),o); s.chords('a',ch,off(s,'a',(pizz,guitar)[r],(1,2),-1,.36),o); answer(s,'a',strings,ch[8:],o+8,-1,.26); s.sweep('a',o+16,.32); s.sweep('a',o+24,.36)
    s.beatbox('a','i.o.i.',.3,.5); s.beatbox('a','y.....',.3,.5,bars=range(16,64,2)); return s
def morning():
    s=Song(67,'major',92,32,4); A="3:1.5 5:.5 6:1 5:1 | 3:1 2:.5 1:.5 2:2 | 1:1.5 2:.5 4:1 6:1 | 5:4 | 3:1.5 5:.5 1':1 7:1 | 6:1 5:.5 4:.5 6:2 | 5:1 3:.5 4:.5 2:1 5,:1 | 1:3 0:1"
    ca=['1','5/7','4','1','1','4','5','1']; ch=ca+WC+WCB+ca
    for r in(0,1):
        o=32*r; one,two=((flute,oboe),(oboe,violins))[r]
        s.tune('a',one,A,0,.55,.1,at=o); s.tune('a',two,WICK,0,.55,-.2,at=o+8); s.tune('a',celesta,WICK,1,.36,-.3,at=o+8); s.tune('a',violins,WICK_B,0,.55,-.1,at=o+16); s.tune('a',flute,WICK_B,1,.36,.2,at=o+16); s.tune('a',violins,A,0,.5,-.1,at=o+24); s.tune('a',(flute,horn)[r],A,1-2*r,.42,.25,at=o+24); s.tune('a',glock,A,1,.3,.3,at=o+24)
        s.chords('a',ch,arp(s,'a',harp,[0,1,2,3,4,3,2,1],.5,-1,.38),o); s.chords('a',ch[4*(1-r):],pad(s,'a',strings,-1,.26),o+4*(1-r)); answer(s,'a',(clarinet,cor)[r],ch[8:],o+8,-1,.34,.2); s.chords('a',ch[8:],low_line(s,'a',lows,[0],-2,.42),o+8); s.chords('a',ch,low_line(s,'a',plucked,[0,2.5],-2,.5),o)
        s.sweep('a',o+16,.36); s.sweep('a',o+24,.34); s.roll('a',o+16,5,2,.34)
        s.beatbox('a','..h...h...h...h.',.32,bars=range(o+8,o+32)); s.beatbox('a','y.......',.3,.5,bars=range(o+16,o+32))
    return s
def noon():
    # Lunch hour as a brisk march for things that go round.
    s=Song(62,'mixo',126,32,4); A="1:.5 3:.5 5:.5 3:.5 6:.5 5:.5 3:1 | 4:.5 4:.5 6:.5 4:.5 5:1.5 0:.5 | 7:.5 6:.5 5:.5 4:.5 6:.5 5:.5 3:1 | 2:.5 3:.5 4:.5 2:.5 5:1 0:1 | 1:.5 3:.5 5:.5 3:.5 6:.5 5:.5 1':1 | 7:.5 7:.5 6:.5 4:.5 6:1.5 0:.5 | 5:.5 4:.5 3:.5 2:.5 4:.5 3:.5 2:.5 7,:.5 | 1:1 5,:.5 5,:.5 1:1 0:1"
    B="6:1 6:.5 5:.5 4:1 0:1 | 5:1 5:.5 4:.5 3:1 0:1 | 4:.5 5:.5 6:.5 7:.5 1':1 6:1 | 5:1 0:.5 5:.5 6:.5 7:.5 5:1 | 6:1 6:.5 5:.5 4:1 6:1 | 5:1 5:.5 3:.5 1:1 3:1 | 2:.5 3:.5 4:.5 5:.5 4:.5 3:.5 2:.5 4:.5 | 5:1 5:.5 5:.5 5:1 0:1"
    ca=['1','4','7','5','1','7','5','1']; cb=['4','1','4','5','4','1','2','5']; ch=ca+ca+cb+ca
    for r in(0,1):
        o=32*r; one,two=((clarinet,oboe),(fiddle,trumpet))[r]
        s.tune('a',one,A,0,.6,-.2,at=o); s.tune('a',two,A,0,.52,.2,at=o+8); s.tune('a',pizz,A,1,.5,.35,at=o+8); s.tune('a',bassoon,B,-1,.7,-.1,at=o+16); s.tune('a',(xylo,piccolo)[r],B,1,.4,.4,at=o+16); s.tune('a',quick,A,0,.6,-.2,at=o+24); s.tune('a',piccolo,A,1,.42,.3,at=o+24); s.tune('a',horn,B,-1,.34,.3,at=o+16)
        s.chords('a',ch,low_line(s,'a',tuba,[0,2],-2,.55,True),o); s.chords('a',ch,low_line(s,'a',plucked,[0,2],-2,.6,True),o); s.chords('a',ch,off(s,'a',pizz,(1,3),-1,.42),o); answer(s,'a',horn,ca,o+24,-1,.4,.25); s.sweep('a',o+24,.34); s.crash('a',o+24,.3)
        s.beatbox('a','s.s.sss.s.s.sss.',.18,bars=range(o+24,o+32))
    s.beatbox('a',['i.o.i.o.i.o.i.o.','w.......W...w.w.'],.34); return s
def afternoon():
    s=Song(63,'major',96,24,6); A="3:2 1:1 5,:3 | 2:2 3:1 4:3 | 3:2 5:1 6:2 5:1 | 2:6 | 3:2 1:1 5,:3 | 4:2 5:1 6:3 | 5:2 4:1 2:2 7,:1 | 1:6"; B="6:3 5:2 4:1 | 5:3 3:3 | 4:2 3:1 2:2 4:1 | 3:6 | 6:3 1':2 6:1 | 5:3 3:2 1:1 | 2:2 3:1 4:2 2:1 | 5:6"
    ca=['1','4','6','5','1','4','5','1']; cb=['4','1','2','6','4','1','2','5']; ch=ca+cb+ca
    for r in(0,1):
        o=24*r; s.tune('a',(musicbox,clarinet)[r],A,0,.62,-.1,at=o); s.tune('a',cello,B,-1,.6,.15,at=o+8); s.tune('a',(celesta,oboe)[r],B,1-r,.34,-.35,at=o+8); s.tune('a',(oohs,violins)[r],A,0,.5,-.1,at=o+16); s.tune('a',musicbox,A,1,.4,.1,at=o+16); s.tune('a',flute,A,0,.34,.3,at=o+16)
        s.chords('a',ch,arp(s,'a',(guitar,harp)[r],[0,1,2,3,2,1],1,-1,.42),o); s.chords('a',ch,pad(s,'a',strings,-1,.26),o); s.chords('a',ch,low_line(s,'a',plucked,[0],-2,.5),o); answer(s,'a',cor,ca,o+16,-1,.34,.3); s.sweep('a',o+8,.3); s.sweep('a',o+16,.3)
    s.beatbox('a','..h..h',.22,1,bars=range(8,48)); return s
def storm():
    # A sea shanty for people running for the last tram.
    s=Song(57,'dorian',138,32,4); A="1:1 5:1 4:.5 3:.5 4:1 | 5:1.5 4:.5 3:1 1:1 | 7,:1 2:1 4:.5 3:.5 2:1 | 1:3 0:1 | 1:1 5:1 7:.5 6:.5 5:1 | 6:1.5 5:.5 4:1 6:1 | 5:1 4:.5 3:.5 2:1 7,:1 | 1:3 0:1"; B="1':1.5 7:.5 6:1 5:1 | 6:1.5 5:.5 4:2 | 5:1 6:.5 5:.5 4:1 3:1 | 2:3 0:1 | 1':1.5 7:.5 6:1 1':1 | 7:1 6:.5 5:.5 6:1 4:1 | 5:1 3:.5 4:.5 5:1 7:1 | 5:4"
    ca=['1','1','7','1','1','4','5','1']; cb=['4','4','1','5','4','7','1','5']; ch=ca+ca+cb+ca
    for r in(0,1):
        o=32*r; s.tune('a',(fiddle,whistle)[r],A,1,.62,-.1,at=o); s.tune('a',accord,A,1,.5,.1,at=o+8); s.tune('a',(oboe,fiddle)[r],A,1,.46,.3,at=o+8); s.tune('a',horn,B,0,.66,.15,at=o+16); s.tune('a',violins,B,1,.58,-.2,at=o+16); s.tune('a',violins,A,1,.6,-.2,at=o+24); s.tune('a',fiddle,A,1,.5,-.1,at=o+24); s.tune('a',piccolo,A,2,.34,.35,at=o+24)
        s.chords('a',ch,arp(s,'a',(pizz,dulcimer)[r],[0,2,1,2,3,2,1,2],.5,0,.42),o); s.chords('a',ch,low_line(s,'a',plucked,[0,1.5,3],-1,.62),o); s.chords('a',ch,pad(s,'a',(strings,tremolo)[r],0,.24),o); s.chords('a',cb+ca,low_line(s,'a',lows,[0],-2,.45),o+16); answer(s,'a',trombone,cb+ca,o+16,-1,.32,.3)
        s.roll('a',o+16,1,2,.5); s.crash('a',o+16,.45); s.roll('a',o+24,5,2,.5); s.crash('a',o+24,.45); s.sweep('a',o+8,.34)
    s.beatbox('a',['h.hhh.hhh.hhh.hh','T.....t.T...t...'],.38); return s
def midnight():
    s=Song(61,'minor',80,20,4); A="5:1.5 4:.5 3:1 1:1 | 2:1.5 3:.5 5,:2 | 6,:1 1:1 4:1.5 3:.5 | 2:4 | 5:1.5 4:.5 3:1 5:1 | 6:1.5 5:.5 3:2 | 4:1 3:.5 2:.5 1:1 7,#:1 | 1:4"; B="3:1 5:1 1':2 | 7:1.5 6:.5 5:2 | 6:1 5:.5 4:.5 3:1 4:1 | 5:4"
    ca=['1','5','4','5','1','6','4','1']; ch=ca+['3','7','4','5']+ca
    for r in(0,1):
        o=20*r; s.tune('a',(celesta,cor)[r],A,(1,0)[r],.55,-.15,.5,at=o); s.tune('a',cello,B,0,.6,.1,.4,at=o+8); s.tune('a',oohs,B,0,.42,-.2,.6,at=o+8); s.tune('a',(violin,violins)[r],A,0,.56,.1,.45,at=o+12); s.tune('a',celesta,A,1,.36,-.3,.5,at=o+12)
        s.chords('a',ch,pad(s,'a',strings,-1,.3),o); s.chords('a',ch,arp(s,'a',vibes,[None,2,None,4,None,3,None,5],.5,0,.24,.5),o); s.chords('a',ch,low_line(s,'a',plucked,[0,2],-2,.45),o); s.chords('a',ch[8:],pad(s,'a',choir,-1,.26,.6),o+8); s.sweep('a',o+12,.3); s.put('a',KIT['B'](.4),(o)*4,0,.7); s.put('a',KIT['B'](.4),(o+12)*4,0,.7)
    s.beatbox('a','i.......o.......',.26); return s
def thirteen():
    # Thirteen quavers to the bar. Of course there are.
    s=Song(64,'lydian',118,16,6.5); A="5:1 3:.5 2:1 1:1 2:1 3:2 | 4:1 3:.5 2:1 7,:1 2:1 5:2 | 6:1 5:.5 3:1 2:1 3:1 1:2 | 2:3.5 5,:1 7,:1 2:1 | 5:1 3:.5 2:1 1:1 5:1 7:2 | 6:1 5:.5 3:1 5:1 4:1 2:2 | 3:1 2:.5 1:1 6,:1 7,:1 2:2 | 1:4.5 0:2"
    ca=['1','2','6','5','1','2','4','1']; ch=ca*2
    for r in(0,1):
        o=16*r; s.tune('a',(glass,oohs)[r],A,0,.55,-.2,.6,at=o); s.tune('a',vibes,A,0,.36,.2,.5,at=o); s.tune('a',(celesta,violins)[r],A,(1,0)[r],.5,.2,.5,at=o+8); s.tune('a',flute,A,1,.34,-.3,.5,at=o+8)
        s.chords('a',ch,arp(s,'a',(harp,marimba)[r],[0,2,1,3,2,0,2,1,4,3,2,1,3],.5,-1,.36,.4),o); s.chords('a',ch,pad(s,'a',warm,-1,.3),o); s.chords('a',ch,low_line(s,'a',plucked,[0,3.5],-2,.46),o); answer(s,'a',clarinet,ca,o+8,-1,.34,.3); s.chords('a',ca,pad(s,'a',strings,-1,.22),o+8); s.sweep('a',o+8,.28)
    s.beatbox('a','i.oi.oi.oi.oo',.24,.5); return s
def minute():
    s=Song(62,'minor',144,32,4); A="1:1 5:1.5 4:.5 3:1 | 2:1.5 3:.5 1:2 | 6,:1 4:1.5 3:.5 2:1 | 5:4 | 1:1 5:1.5 6:.5 7:1 | 1':1.5 7:.5 6:1 5:1 | 4:1 3:1 2:1 7,#:1 | 1:4"
    ca=['1','1','4','5','1','6','4','1']; cw=['3','1','6','7','3','1','4','3']; ch=ca+ca+cw+ca
    r_=Song(65,'major',144,32,4); r_.stems=s.stems
    for r in(0,1):
        o=32*r; s.tune('a',(horn,cello)[r],A,-r,.66,.1,at=o); s.tune('a',violins,A,1,.6,-.2,at=o+8); s.tune('a',(horn,trumpet)[r],A,0,.5,.1,at=o+8)
        # Wick's tune in the relative major: a little light in the engine room.
        r_.tune('a',(celesta,oboe)[r],WICK,1-r,.6,-.1,at=o+16); r_.tune('a',violins,WICK,0,.5,.2,at=o+16); r_.tune('a',oohs,WICK,0,.42,-.2,at=o+16)
        s.tune('a',violins,A,1,.66,-.2,at=o+24); s.tune('a',trumpet,A,0,.6,.1,at=o+24); s.tune('a',horn,A,0,.6,.2,at=o+24)
        s.chords('a',ch,arp(s,'a',stab,[0,2,1,2,0,2,1,2],.5,-1,.4,-.2),o); s.chords('a',ch,low_line(s,'a',plucked,[0,1.5,2.5],-2,.62),o); s.chords('a',ca+cw+ca,low_line(s,'a',lows,[0],-2,.5),o+8); s.chords('a',ca,pad(s,'a',choir,0,.4,.5),o+24); answer(s,'a',trombone,ca,o+24,-1,.42,.3)
        s.roll('a',o+8,1,2,.45); s.roll('a',o+24,5,4,.6); s.crash('a',o+24,.55); s.sweep('a',o+16,.4)
    s.beatbox('a',['iioiiioiiioiiioi','T.......T.....t.'],.34); return s
def sad():
    s=Song(60,'major',66,16,4,1); s.tune('a',piano,WICK,0,.55,0,.5); s.tune('a',piano,WICK_B,0,.5,0,.5,at=8); s.tune('a',cello,WICK_B,-1,.46,.3,.5,at=8); ch=WC+WCB
    s.chords('a',ch,arp(s,'a',piano,[0,None,2,None,1,None,2,None],.5,-1,.3,0)); s.chords('a',ch[8:],pad(s,'a',strings,-1,.22),8); s.chords('a',ch,low_line(s,'a',piano,[0],-2,.36)); answer(s,'a',violin,WCB,8,0,.24,-.3); return s
def champion():
    s=Song(60,'harm',152,32,4); A="1:.5 1:.5 5:1 4:.5 3:.5 2:1 | 3:.5 2:.5 1:1 7,:1 5,:1 | 1:.5 1:.5 5:1 6:.5 5:.5 4:1 | 5:3 0:1 | 6:1 6:.5 5:.5 4:1 6:1 | 5:1 5:.5 4:.5 3:1 1:1 | 4:.5 3:.5 2:.5 1:.5 7,:1 2:1 | 1:3 0:1"; B="1':1 7:.5 6:.5 5:2 | 6:1 5:.5 4:.5 3:2 | 4:1 3:.5 2:.5 1:1 3:1 | 2:1 5:1 7:1 2':1 | 1':1 7:.5 6:.5 5:1 1':1 | 6:1 5:.5 4:.5 6:2 | 5:.5 4:.5 3:.5 2:.5 4:1 7,:1 | 1:2 5,:1 1:1"
    ca=['1','5','1','5','4','1','5','1']; cb=['1','4','4','5','1','4','5','1']; ch=ca+ca+cb+ca
    for r in(0,1):
        o=32*r; s.tune('a',horn,A,0,.78,.1,at=o); s.tune('a',trombone,A,-1,.6,.3,at=o); s.tune('a',quick,A,1,.72,-.2,at=o+8); s.tune('a',trumpet,A,0,.66,.1,at=o+8); s.tune('a',violins,B,0,.75,-.1,at=o+16); s.tune('a',(horn,choir)[r],B,(-1,0)[r],.62,.3,at=o+16); s.tune('a',trumpet,A,0,.74,.1,at=o+24); s.tune('a',horn,A,0,.72,.2,at=o+24); s.tune('a',quick,A,1,.72,-.2,at=o+24); s.tune('a',piccolo,A,2,.4,.4,at=o+24)
        s.chords('a',ch,arp(s,'a',stab,[0,0,1,0,2,0,1,0],.5,-1,.52,-.1),o); s.chords('a',ch,low_line(s,'a',lows,[0,.5,1.5,2,3],-2,.7),o); s.chords('a',ch,low_line(s,'a',tuba,[0,2],-2,.55),o); s.chords('a',ch[8:],pad(s,'a',choir,0,.42,.5),o+8)
        for b in range(0,32,8): s.roll('a',o+b,1 if b%16==0 else 5,2,.7); s.crash('a',o+b,.7)
    s.beatbox('a',['k..kk...k..kk.k.','....s.......s..s','T.t.T.t.T.t.T.tt'],.6); return s
def almanac():
    # A waltz that has been marked for neatness. Then the pen slips.
    s=Song(59,'harm',178,48,3); A="5:1 1':1 7:1 | 1':2 5:1 | 6:1 5:1 4:1 | 5:3 | 4:1 6:1 5:1 | 4:2 3:1 | 2:1 3:1 4:1 | 5:3 | 5:1 1':1 7:1 | 1':2 3':1 | 2':1 1':1 6:1 | 5:3 | 4:1 5:1 6:1 | 5:1 4:1 3:1 | 2:1 5:1 7,:1 | 1:3"; ch=(['1','1','4','1','4','1','5','5','1','1','4','5','4','1','5','1'])*3
    for r in(0,1):
        o=48*r; s.tune('a',(clarinet,harpsi)[r],A,0,.62,-.2,at=o); s.tune('a',musicbox,A,1,.42,.3,at=o); s.tune('a',violins,A,1,.7,-.1,at=o+16); s.tune('a',horn,A,0,.55,.2,at=o+16); s.tune('a',violins,A,1,.78,-.1,at=o+32); s.tune('a',trumpet,A,0,.66,.2,at=o+32); s.tune('a',glock,A,1,.42,.4,at=o+32); s.tune('a',choir,A,0,.6,0,.5,at=o+32)
        s.chords('a',ch,low_line(s,'a',plucked,[0],-1,.75),o); s.chords('a',ch,off(s,'a',stab,(1,2),0,.45,.14),o); s.chords('a',ch[16:],low_line(s,'a',lows,[0],-2,.6),o+16); s.chords('a',ch[32:],low_line(s,'a',tuba,[0],-2,.6),o+32); answer(s,'a',trombone,ch[32:],o+32,-1,.45,.3)
        for b in(0,16,32): s.roll('a',o+b,5,3,.6); s.crash('a',o+b,.6)
        s.beatbox('a',['x...........'],.4,bars=range(o+32,o+48,4)); s.sweep('a',o+16,.4)
    s.beatbox('a',['k...........','....c...c...','i.i.i.i.i.i.'],.5); return s
def title():
    # The overture. One small tune walks in alone and the whole town joins it.
    s=Song(65,'major',84,40,4,1); ch=['1','1','4','1']+WC+WCB+WC+WCB+['4','5','6','4']
    s.tune('a',musicbox,"5,:.5 1:.5 2:.5 3:2.5 | 0:4 | 5,:.5 1:.5 2:.5 5:2.5 | 0:4",1,.85,0,.6); s.chords('a',ch[:4],arp(s,'a',harp,[0,2,4,2],1,-1,.5),0); s.chords('a',ch[:12],pad(s,'a',warm,-1,.5),0); s.tune('a',oohs,"0:4 | 3:1 2:.5 1:.5 5,:2 | 0:4 | 4:1 3:.5 2:.5 5:2",0,.6,-.1,.6)
    s.tune('a',flute,WICK,0,.56,.1,.4,at=4); s.tune('a',violin,WICK_B,0,.56,-.1,.4,at=12); s.tune('a',violins,WICK,0,.62,-.2,.4,at=20); s.tune('a',horn,WICK,-1,.6,.2,.4,at=20); s.tune('a',violins,WICK_B,0,.74,-.2,.4,at=28); s.tune('a',trumpet,WICK_B,0,.56,.15,.4,at=28); s.tune('a',oohs,WICK_B,0,.5,0,.6,at=28); s.tune('a',glock,WICK_B,1,.34,.3,.5,at=28)
    s.tune('a',celesta,"6:1.5 5:.5 4:2 | 5:1 3:.5 2:.5 3:2 | 1:2 3:1 5:1 | 4:4",0,.45,0,.6,at=36)
    s.chords('a',ch[4:],arp(s,'a',harp,[0,1,2,3,4,3,2,1],.5,-1,.36),4); s.chords('a',ch[12:],pad(s,'a',strings,-1,.3),12); s.chords('a',ch[12:],low_line(s,'a',lows,[0],-2,.5),12); s.chords('a',ch[4:],low_line(s,'a',plucked,[0,2],-2,.45),4); s.chords('a',ch[28:36],pad(s,'a',choir,0,.36,.6),28)
    answer(s,'a',clarinet,WC,4,-1,.34,.3); answer(s,'a',cello,WCB+WC+WCB,12,-1,.45,.25); answer(s,'a',trombone,WCB,28,-1,.4,.3)
    for b,v in((12,.36),(20,.44),(28,.5)): s.sweep('a',b,v)
    s.roll('a',20,5,3,.5); s.crash('a',20,.4); s.roll('a',28,5,4,.7); s.crash('a',28,.7); s.beatbox('a','i...o...i...o...',.24,bars=range(0,36)); s.beatbox('a','T.......T...t...',.36,bars=range(20,36)); s.beatbox('a','s..ss.s.s..ss.ss',.16,bars=range(28,36)); return s
xylo=Player(0,13,92,55,100,1.0,least=.2); harpsi=Player(0,6,88,40,88,1.2)

def journey(boss):
    # The first game's own tune, in its own tempo, so the regional layers still fit.
    s=Song(62,'major',60/(.42 if boss else .68),32,4,1); m=lambda n:440*2**((n-69)/12)
    chords=[(38,45,52,54),(35,42,50,54),(31,38,47,54),(33,40,47,52),(35,42,50,54),(30,37,45,52),(31,38,47,50),(33,40,50,52)]
    phrase=[[74,76,78,81],[78,76,74,71],[69,71,74,78],[76,0,69,0],[71,73,74,81],[78,0,76,73],[74,71,69,66],[64,69,73,0]]
    lead=((trumpet,horn),(violins,horn),(choir,flute),(violins,trumpet)) if boss else ((celesta,harp),(flute,celesta),(oboe,vibes),(violins,flute))
    for bar in range(32):
        ch=chords[bar%8]; b=bar*4; part=bar//8
        for n in ch: s.put('a',strings(m(n+12),4.1*s.beat,.3 if boss else .26),b,-.1,.45)
        s.put('a',(lows if boss else plucked)(m(ch[0]),3.6*s.beat,.62 if boss else .5),b,0,.2)
        for j,i in enumerate([0,1,3,2,1,2,3,1] if bar%2==0 else [1,2,3,0,2,1,3,2]):
            if j in(3,7) and not boss: continue
            s.put('a',(stab if boss else harp)(m(ch[i]+(24 if j%3==2 else 12)),.45*s.beat,.44 if boss else .4),b+j*.5,.25,.35)
        if part!=2 or bar%2 or not boss:
            for j,n in enumerate(phrase[bar%8]):
                if n:
                    for k,who in enumerate(lead[part]): s.put('a',who(m(n+(12 if part==3 and j==2 else 0)),s.beat*[1.45,.62,1.0,1.0][j],(.66 if boss else .54)*(1-.25*k)),b+[0,1.42,2,3][j],-.15+.35*k,.4)
        if boss:
            for j in(0,1.5,2,3.5): s.put('a',KIT['k'](.6),b+j,0,.15); s.put('a',KIT['T'](.55),b+j,.1,.25)
            for j in(1,3): s.put('a',KIT['s'](.5),b+j,-.2,.25)
        if part and bar%8==0: s.sweep('a',bar,.36); (s.crash('a',bar,.55),s.roll('a',bar,1,2,.6)) if boss else None
    return s
def isles(): return journey(False)
def guardian(): return journey(True)

def fight(s,ch,name):
    # The second stem: same bars, same harmony, rolled-up sleeves.
    m=s.meter; q=int(m*4); full=len(ch)
    k=''.join('k' if i%8==0 or i%16==10 else '.' for i in range(q)); n=''.join('s' if i%8==4 else ('t' if i%16 in(14,15) else '.') for i in range(q)); h=''.join('T' if i%8==0 else('t' if i%4==2 else '.') for i in range(q))
    if m==3: k,n,h='k.......k...','....s...s...','T...t.t.t.t.'
    if m==6: k,n,h='k.....k...k.k.......k...','......s.....t.....s...t.','T..t..T..t..T..t..T..t.t'
    if m==6.5: k,n,h='k.....k...k...k.....k.....','....s.....t.....s.....s.t.','T..t..T..t..T..t..T..t..tt'
    bars=range(full); s.beatbox('b',[k,n,h],.66,bars=bars); s.beatbox('b','r.'*(q//2),.3,bars=bars)
    shape=[0,0,2,0,1,0,2,1] if m==4 else ([0,2,1]*4)[:int(m*2)] if m!=6.5 else [0,0,2,0,1,0,2,0,1,0,2,1,2]
    s.chords('b',ch,arp(s,'b',stab,shape,.5,-1,.62,-.25,.25)); s.chords('b',ch,low_line(s,'b',lows,[x for x in(0,1.5,2.5,3,4.5,5.5) if x<m],-2,.72)); s.chords('b',ch,low_line(s,'b',tuba,[0],-2,.6))
    # Brass calls across the bar, answered higher each time.
    for i,c in enumerate(ch):
        ds,_=s.chord(c); at=i*m
        if i%4 in(0,2): [s.put('b',horn(s.hz(d,-1),.6*s.beat,.62),at+b,.25,.35) for d in ds for b in(0,.75,1.5)]
        if i%4==1: [s.put('b',trumpet(s.hz(ds[j],0),.4*s.beat,.52),at+b,.1,.35) for j,b in((0,0),(1,.5),(2,1.0),(2,1.5))]
        if i%4==3: [s.put('b',trombone(s.hz(d,-1),(m-1)*s.beat,.5),at,.3,.4) for d in ds]
    for b in range(0,full,8): s.crash('b',b,.62); s.roll('b',b,1,2,.6)
def capture(fn):
    # Each piece hands its chord list to fight() through the longest call.
    got=[]; old=Song.chords
    def spy(self,stem,names,f,at=0): got.append(names); return old(self,stem,names,f,at)
    Song.chords=spy; s=fn(); Song.chords=old; return s,max(got,key=len)
def write(path,x,q='3'):
    raw=(np.clip(x,-1,1)*32767).astype('<i2').T.tobytes()
    subprocess.run(['ffmpeg','-y','-loglevel','error','-f','s16le','-ar',str(SR),'-ac','2','-i','-','-c:a','libvorbis','-q:a',q,path],input=raw,check=True)

# --- Flourishes: short, in F, and retuned to the hour by the game ------------
def jingle(name):
    s=Song(65,'major',132,4,4,1)
    if name=='clear':
        for ins,o,v in((trumpet,0,.72),(horn,-1,.66),(violins,1,.6),(glock,1,.5)): s.tune('a',ins,"5,:.5 1:.5 2:.5 3:1 5:1.5",o,v,.1,.4)
        s.chords('a',['1'],off(s,'a',strings,(2.5,),-1,.5,1.6)); s.put('a',timpani(s.hz(1,-2),1,.8),2.5); s.put('a',KIT['x'](.5),2.5,.2,.4)
    if name=='gift':
        s.sweep('a',.5,.5); s.tune('a',violins,"3:.5 5:.5 1':2.5",1,.62,-.1,.5,at=.5); s.tune('a',celesta,"3:.5 5:.5 1':.5 3':.5 5':1",1,.6,.2,.5,at=.5); s.tune('a',horn,"1:.5 3:.5 5:2.5",0,.62,.2,.5,at=.5); s.chords('a',['1'],off(s,'a',choir,(3,),0,.5,1.6)); s.put('a',KIT['x'](.35),3,.2,.4)
    if name=='triumph':
        s=Song(65,'major',116,4,4,1)
        for ins,o,v in((trumpet,0,.8),(horn,-1,.74),(violins,1,.7),(trombone,-1,.7)): s.tune('a',ins,"5,:.33 5,:.33 5,:.34 1:1 5,:.5 1:.5 3:1 | 2:.5 3:.5 5:3",o,v,.1,.4)
        s.chords('a',['1','5','1'],lambda at,ds,lo:None); [s.put('a',choir(s.hz(d,0),2.0,.62),5,0,.6) for d in(1,3,5)]; s.roll('a',1.25,1,2,.8); s.put('a',KIT['x'](.8),5,.2,.5); s.sweep('a',1.25,.5); s.put('a',lows(s.hz(1,-2),2,.7),5)
    x=perform(s.stems['a'],7.0,.6)[:,:int(5.6*SR)]; k=int(1.2*SR); x[:,-k:]*=np.linspace(1,0,k)**2; e=np.sqrt((x[:,:3*SR]**2).mean()); return limit(x*10**(-17/20)/e)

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

HOURS={f.__name__:f for f in(hub,morning,noon,afternoon,storm,midnight,thirteen,minute)}; SOLO={f.__name__:f for f in(sad,champion,almanac,title)}; JOURNEY={'isles':isles,'guardian':guardian}; JINGLE=('clear','gift','triumph')
if __name__=='__main__':
    os.makedirs(OUT,exist_ok=True); want=sys.argv[1:] or list(HOURS)+list(SOLO)+list(JOURNEY)+list(JINGLE)+['voices']
    for n in want:
        if n=='voices': [voice(c) for c in CAST]; continue
        if n in JINGLE: write(os.path.join(OUT,n+'.ogg'),jingle(n),'4'); continue
        if n in JOURNEY: write(os.path.join(OUT,'..',n+'.ogg'),JOURNEY[n]().master('a',.75 if n=='isles' else .6,-17.5)); continue
        s,ch=capture((HOURS|SOLO)[n])
        write(os.path.join(OUT,n+'.ogg'),s.master('a',.85 if n in('sad','midnight','thirteen','title') else .62,-20.0 if n=='sad' else(-16.5 if n=='title' else -17.5) if n in SOLO else -19.0))
        # The fight is written once and fits both halves of the tune.
        if n in HOURS: fight(s,ch,n); write(os.path.join(OUT,n+'_fight.ogg'),s.master('b',.5,-18.0,2))
        print(n,round(s.n/SR,1),'s')
