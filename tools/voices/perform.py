"""Casts, performs and packs the spoken lines of The Missing Tuesday.

    godot --headless --path . -s tools/voices/lines.gd -- lines.json
    python3 tools/voices/perform.py act  lines.json takes/ [part/parts] [who]
    python3 tools/voices/perform.py again lines.json takes/ [part/parts]
    python3 tools/voices/perform.py pack lines.json takes/

act   reads each line with Kokoro (Apache 2.0), shapes it into a character
      with Praat, listens back with Whisper and keeps the clearest of its takes.
again has another go at the lines Whisper still could not follow.
pack  gathers takes/<lang>_<key>.wav into audio/voices/<lang>_<who>.bank.

An actor's recordings go the same way: save them under the same names, 24 kHz
or more, one channel, and pack. Needs kokoro-onnx, sherpa-onnx, soundfile,
scipy, num2words, praat-parselmouth and ffmpeg; MODELS is a folder with kokoro.onnx,
voices.bin and asr/ (sherpa-onnx's whisper small).
"""
import hashlib,json,os,re,struct,subprocess,sys,unicodedata
import numpy as np
import soundfile as sf
from scipy.signal import butter,sosfilt,fftconvolve,resample_poly
SR=24000
HOME=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..')
MODELS=os.environ.get('MODELS','.')

# voice, size of the head (formants), pitch, how much the tune moves, pace
CAST={
 'wick':     ('af_heart',  1.04,222,1.02, .90),
 'bombazine':('bm_fable',  .86,112,1.55, .97),
 'nettle':   ('bf_emma',   .93,162,1.15, .96),
 'tock':     ('am_puck',  1.13,205,1.20,1.04),
 'vesper':   ('bm_george', .94, 94, .95, .88),
 'almanac':  ('bf_isabella',1.05,232,1.25,.97),
 'morning':  ('af_bella', 1.00,200,1.05, .92),
 'shadow':   ('am_onyx',   .90, 80, .60, .84)}
# pace, pitch, how much the tune moves, loudness in dB
MOOD={'':(1,1,1,0),'sly':(.95,.97,1.15,-.5),'happy':(1.05,1.06,1.25,1),'scared':(1.08,1.10,1.2,.5),'shock':(1.05,1.09,1.4,1.5),
 'sad':(.88,.95,.78,-2),'proud':(.97,1.01,1.3,1),'soft':(.90,.98,.85,-3),'angry':(1.03,.98,1.35,2)}
# The French reader lends her tune to everyone, and a little of her mouth.
FRENCH='ff_siwis'
LENT={'wick':(.9,.85),'tock':(.7,.5)}
# Wick talks more than all the others together, so nothing about that voice may
# tire: it moves this much of what a mood asks for, and never gets shrill.
CALM={'wick':.5}
def mooded(who,mood): k=CALM.get(who,1); a,b,c,db=MOOD[mood]; return 1+(a-1)*k,1+(b-1)*k,1+(c-1)*k,db*k-(1.5 if k<1 else 0)

# --- Words -----------------------------------------------------------------
SAID={'fr':[(r'\bWick\b','Ouique'),(r'\bTock\b','Toque'),(r'\bDally\b','Dalli'),(r'\bMlle\b','Mademoiselle'),(r'\bAlmanach\b','Almana'),(r'\bN° ?','numéro '),(r'\bHm+\b','Hum')],'en':[(r'\bEn garde\b','On guard')]}
def spoken(text,lang):
    t=text.replace('’',"'").replace('\u00a0',' ').replace('\u202f',' ')
    t=re.sub(r'[“”«»()]','',t).replace('…','...')
    # Capitals are for the eye. Read aloud they would be spelt out.
    t=re.sub(r"[^\W\d_]{2,}(?:'[^\W\d_]+)?",lambda m:m[0].lower() if m[0].split("'")[0].isupper() else m[0],t)
    t=re.sub(r"\b([^\W\d_])'([A-Z])\b",lambda m:m[1]+"'"+m[2].lower(),t) # I'M
    for a,b in SAID[lang]: t=re.sub(a,b,t)
    t=re.sub(r'\s+',' ',t).strip(' .') + ('.' if t.rstrip()[-1:]=='.' else '')
    return t[:1].upper()+t[1:]
def norm(t):
    t=unicodedata.normalize('NFD',t.lower().replace('œ','oe')); t=''.join(c for c in t if unicodedata.category(c)!='Mn')
    return re.sub(r'[^a-z0-9]+','',t)
def misheard(a,b,lang):
    from num2words import num2words
    a,b=(norm(re.sub(r'\d+',lambda m:num2words(int(m[0]),lang=lang) if len(m[0])<7 else m[0],q)) for q in(a,b)); p=list(range(len(b)+1))
    for i,x in enumerate(a,1):
        q=[i]
        for j,y in enumerate(b,1): q.append(min(q[-1]+1,p[j]+1,p[j-1]+(x!=y)))
        p=q
    return p[-1]/max(1,len(a))

# --- Voices ----------------------------------------------------------------
def models():
    import onnxruntime as ort,sherpa_onnx
    from kokoro_onnx import Kokoro
    o=ort.SessionOptions(); o.intra_op_num_threads=1; o.inter_op_num_threads=1
    k=Kokoro.from_session(ort.InferenceSession(MODELS+'/kokoro.onnx',o,providers=['CPUExecutionProvider']),MODELS+'/voices.bin')
    d=MODELS+'/asr/sherpa-onnx-whisper-small/small-'; ears={}
    for lang in('en','fr'): ears[lang]=sherpa_onnx.OfflineRecognizer.from_whisper(d+'encoder.int8.onnx',d+'decoder.int8.onnx',d+'tokens.txt',language=lang,task='transcribe',num_threads=1)
    def hear(x,lang):
        s=ears[lang].create_stream(); s.accept_waveform(SR,np.pad(x,SR//3).astype('float32')); ears[lang].decode_stream(s); return s.result.text
    return k,hear
def style(k,name,lang,tune=.5,mouth=.2):
    a=k.get_voice_style(name)
    if lang=='en': return a
    b=k.get_voice_style(FRENCH); o=a.copy()
    o[...,128:]=(1-tune)*a[...,128:]+tune*b[...,128:]; o[...,:128]=(1-mouth)*a[...,:128]+mouth*b[...,:128]; return o
def band(x,lo,hi): return sosfilt(butter(2,[lo,hi],'band',fs=SR,output='sos'),x)
def room(x,seconds,wet,seed=3):
    n=int(seconds*SR); x=np.asarray(x,'float64'); r=np.random.default_rng(seed).normal(0,1,n)*np.exp(-np.arange(n)/n*6.5); r=band(r,250,4200); r/=np.sqrt((r**2).sum())
    y=np.concatenate([x,np.zeros(n)]); z=fftconvolve(x,r); y[:len(z)]+=wet*z; return y
def breathe(x,more=0):
    # The reader hurries from one sentence into the next. A joke needs the gap,
    # and the last gap needs a little more.
    spots=[]; h=SR//100; e=np.sqrt((x[:len(x)//h*h].reshape(-1,h)**2).mean(1)); quiet=e<.04*np.percentile(e,95); out=[]; at=i=0
    while i<len(quiet):
        j=i
        while j<len(quiet) and quiet[j]: j+=1
        if j-i>=14 and i>0 and j<len(quiet): mid=(i+j)//2*h; out+=[x[at:mid],np.zeros(int(min(.32,(j-i)/100*.55)*SR),x.dtype)]; at=mid; spots.append(len(out)-1)
        i=max(j,i+1)
    if spots and more: out[spots[-1]]=np.zeros(len(out[spots[-1]])+int(more*SR),x.dtype)
    return np.concatenate(out+[x[at:]])
# Seconds of nothing after each kind of ending, and a little more before the last word.
GAP={'.':.26,'!':.20,'?':.36,'…':.52}
def phrases(text,least):
    # Each sentence is thought of separately, but the reader mumbles when he is
    # given only a word or two: short ones are read together with a neighbour.
    out=[]
    for q in re.split(r'(?<=[.!?…])\s+',text.strip()):
        if out and (len(out[-1].split())<least or len(q.split())<least): out[-1]+=' '+q
        else: out.append(q)
    return out
def deliver(k,text,lang,manner,pace,accent,least=6):
    # Reads a line a thought at a time, and leaves the joke room to land.
    if least==0:
        # One word on its own comes out as a grunt. Said twice, the second is clear.
        said=spoken(text,lang); x,_=k.create(said+' '+said,voice=manner,speed=pace,lang=accent,trim=False); on=np.flatnonzero(np.abs(x)>.012*np.abs(x).max()); x=x[on[0]:on[-1]+SR//14]
        h=SR//50; e=np.sqrt((x[:len(x)//h*h].reshape(-1,h)**2).mean(1)); e=np.convolve(e,np.ones(5)/5,'same'); a,b=len(e)*3//10,len(e)*7//10; return x[(a+int(e[a:b].argmin()))*h:].copy()
    parts=phrases(text,least); out=[]
    for i,q in enumerate(parts):
        end=i==len(parts)-1; loud=sum(c.isupper() for c in q)>.6*max(1,sum(c.isalpha() for c in q)) and len(q)>3
        x,_=k.create(spoken(q,lang),voice=manner,speed=pace*(.96 if loud or i and end else 1),lang=accent,trim=False)
        on=np.flatnonzero(np.abs(x)>.012*np.abs(x).max()); x=x[max(0,on[0]-SR//18):on[-1]+SR//14].copy(); n=min(len(x)//2,SR//80)
        x[:n]*=np.linspace(0,1,n,dtype=x.dtype); x[-n:]*=np.linspace(1,0,n,dtype=x.dtype)
        out.append(breathe(x,.14 if end and len(re.findall(r'[.!?…]\s',q)) else 0)*(1.3 if loud else 1))
        if not end:
            last='…' if q.rstrip('”"’» )').endswith(('…','...')) else q.rstrip('”"’» )')[-1:]
            out.append(np.zeros(int((GAP.get(last,.26)+.12*(i==len(parts)-2))/pace*SR),x.dtype))
    return np.concatenate(out)
def shape(x,who,mood):
    import parselmouth
    from parselmouth.praat import call
    _,size,hz,move,_=CAST[who]; _,p,lively,db=mooded(who,mood)
    # Playing it faster makes the head smaller; the length and the tune are
    # then put back by hand. Praat's own "Change gender" bends the tune in
    # hertz, which can fall below nothing, and then it never returns.
    raw=parselmouth.Sound(x.astype('float64'),SR*size); m=call(raw,'To Manipulation',.01,60,650); tier=call(m,'Extract pitch tier')
    n=int(call(tier,'Get number of points'))
    if n>0:
        at=[call(tier,'Get time from index',i+1) for i in range(n)]; f=np.array([call(tier,'Get value at index',i+1) for i in range(n)])
        f=hz*p*np.clip((f/np.median(f))**(move*lively),.5,2.2); call(tier,'Remove points between',0,raw.duration)
        for q,v in zip(at,f): call(tier,'Add point',q,float(v))
        call([tier,m],'Replace pitch tier')
    slow=call(m,'Extract duration tier'); call(slow,'Add point',0,size); call([slow,m],'Replace duration tier')
    y=call(m,'Get resynthesis (overlap-add)')
    y=np.array(call(y,'Resample',SR,40).values[0]); t=np.arange(len(y))/SR
    if who=='wick': y=y+.22*band(y,160,420)-.30*band(y,5200,9800) # close and warm, with soft s's
    if who=='bombazine': y=y+.45*band(y,90,260); y=room(y,.22,.10)
    if who=='nettle': y=y*(1+.13*np.sin(2*np.pi*(27+4*np.sin(2*np.pi*1.7*t))*t)) # forty years of shouting at pupils
    if who=='tock':
        for ms,g in((3.1,.32),(5.3,.18)): d=int(ms/1000*SR); y=y+g*np.concatenate([np.zeros(d),y[:-d]]) # there is a case around him
        y=y+.08*y*np.sign(np.sin(2*np.pi*100*t))
    if who=='vesper': y=room(y+.25*band(y,80,220),.9,.16)
    if who=='almanac': y=y+.35*band(y,2500,5500)
    if who=='morning': y=room(y+.2*band(y,4000,9000),1.1,.20)
    if who=='shadow': y=room(y*.7+.5*np.concatenate([np.zeros(500),y[:-500]]),1.3,.5)
    y=np.asarray(y,'float64'); loud=np.abs(y)>.012*np.abs(y).max(); i=np.flatnonzero(loud); y=y[max(0,i[0]-900):i[-1]+1400]
    y[:240]*=np.linspace(0,1,240); y[-900:]*=np.linspace(1,0,900)
    w=y[:len(y)//480*480].reshape(-1,480); e=np.sqrt((w**2).mean(1)); e=e[e>.15*e.max()]
    y=y/np.sqrt((e**2).mean())*10**((-19+db)/20)
    return .97*np.tanh(y/.97*1.0) # rounds off the few peaks above the ceiling
# slower, more of the French mouth, and the fewest words read on their own
TAKES=((1,0,6),(.97,0,99),(.92,.15,4),(.86,.3,99))
def perform(k,hear,row,lang,takes=TAKES):
    who,text=row['who'],row[lang]; name,_,_,_,pace=CAST[who]; best=None
    tune,mouth=LENT.get(who,(.5,.3))
    for take,(bend,more,least) in enumerate(takes):
        x=deliver(k,text,lang,style(k,name,lang,min(1,tune+more),min(1,mouth+more)),pace*(.94 if lang=='fr' else 1)*mooded(who,row['mood'])[0]*bend,'fr-fr' if lang=='fr' else ('en-gb' if name[0]=='b' else 'en-us'),least)
        y=shape(x,who,row['mood']); heard=hear(y,lang); bad=misheard(spoken(text,lang),heard,lang)
        if best is None or bad<best[1]: best=(y,bad,heard,take)
        if bad<.12: break
    return best
def again(lines,out,part,only):
    # Another nine tries at whatever is still hard to follow.
    i,n=part; k,hear=models(); poor=[]
    for r in lines:
        for l in('fr','en'):
            was=json.load(open(f"{out}/{l}_{r['key']}.txt"))
            if was[1]>.12 or was[3]!=r[l]: poor.append((r,l,was[1] if was[3]==r[l] else 9))
    for row,lang,was in poor[i::n]:
        twice=[(b,m,0) for m in(0,.3) for b in(.95,.82)] if len(row[lang].split())<4 else []
        y,bad,heard,take=perform(k,hear,row,lang,twice+[(b,m,n) for m,n in((0,99),(.15,5),(.3,99)) for b in(.97,.88,.8)]); print(row['who'],lang,was,'->',round(bad,2),'|',row[lang],'|',heard,flush=True)
        if bad<was: save(out,row,lang,y,bad,heard,take)
def save(out,row,lang,y,bad,heard,take):
    path=f"{out}/{lang}_{row['key']}"; sf.write(path+'.wav',y,SR,subtype='PCM_16')
    open(path+'.txt','w').write(json.dumps([row['who'],round(bad,3),take,row[lang],heard],ensure_ascii=False))
def act(lines,out,part,only):
    i,n=part; k,hear=models(); os.makedirs(out,exist_ok=True)
    jobs=[(r,l) for l in('fr','en') for r in lines if not only or r['who'] in only][i::n]
    for row,lang in jobs:
        path=f"{out}/{lang}_{row['key']}"
        if os.path.exists(path+'.txt'): continue
        y,bad,heard,take=perform(k,hear,row,lang); save(out,row,lang,y,bad,heard,take); print(row['who'],lang,round(bad,2),flush=True)

# --- Banks -----------------------------------------------------------------
def mark(text): return hashlib.md5(text.encode()).hexdigest()[:6] # which words were read, so that a rewrite shows
def outline(y):
    # One letter every twentieth of a second: shut, a grin, round, wide open.
    h=SR//20; n=max(1,len(y)//h); w=y[:n*h].reshape(n,h); e=np.sqrt((w**2).mean(1)); top=np.percentile(e,90)+1e-9
    f=np.abs(np.fft.rfft(w*np.hanning(h),axis=1)); hz=np.fft.rfftfreq(h,1/SR); lo=f[:,(hz>200)&(hz<900)].sum(1); hi=f[:,(hz>1700)&(hz<4500)].sum(1)
    tilt=hi/(lo+hi+1e-9); a,b=np.quantile(tilt[e>.2*top],(.35,.75)) if (e>.2*top).any() else(0,1)
    return ''.join('0' if q<.16*top else '1' if s>b else '2' if s<a else '3' for q,s in zip(e,tilt))
def pack(lines,takes):
    dest=os.path.join(HOME,'audio','voices'); os.makedirs(dest,exist_ok=True); total=0
    for lang in('en','fr'):
        for who in CAST:
            book,blob={},b''
            for row in lines:
                if row['who']!=who: continue
                path=f"{takes}/{lang}_{row['key']}.wav"; y,sr=sf.read(path)
                if y.ndim>1: y=y.mean(1)
                if sr!=SR: g=np.gcd(sr,SR); y=resample_poly(y,SR//g,sr//g)
                # The noise generator behind Ogg serials is quiet when told to be exact.
                ogg=subprocess.run(['ffmpeg','-loglevel','error','-f','f32le','-ar',str(SR),'-ac','1','-i','-','-c:a','libvorbis','-q:a','1','-fflags','+bitexact','-flags:a','+bitexact','-f','ogg','-'],input=y.astype('<f4').tobytes(),stdout=subprocess.PIPE,check=True).stdout
                book[row['key']]=[len(blob),len(ogg),round(len(y)/SR,3),outline(y),mark(row[lang])]; blob+=ogg
            head=json.dumps(book,separators=(',',':')).encode(); open(f'{dest}/{lang}_{who}.bank','wb').write(struct.pack('<I',len(head))+head+blob); total+=len(head)+len(blob)
            print(lang,who,len(book),round((len(head)+len(blob))/1e6,2),'MB')
    print(round(total/1e6,1),'MB')

if __name__=='__main__':
    lines=json.load(open(sys.argv[2],encoding='utf-8'))
    if sys.argv[1]=='pack': pack(lines,sys.argv[3])
    else:
        part=tuple(int(q) for q in sys.argv[4].split('/')) if len(sys.argv)>4 else(0,1); {'act':act,'again':again}[sys.argv[1]](lines,sys.argv[3],part,sys.argv[5].split(',') if len(sys.argv)>5 else None)
