"""Rebuild the original Bellwake score and effects with numpy, scipy and ffmpeg."""
from pathlib import Path
from subprocess import run
import numpy as np
from scipy.signal import butter, sosfilt

ROOT = Path(__file__).resolve().parents[1] / "audio"
SR = 32000
rng = np.random.default_rng(4723)
TAU = np.pi * 2

def clock(length):
    return np.arange(round(SR * length)) / SR

def noise(t, freq):
    s = butter(2, freq, fs=SR, output='sos')
    return sosfilt(s, rng.normal(size=t.size)) * np.sqrt(SR / (2 * freq))

def sweep(t, lo, hi):
    return np.sin(TAU * (lo*t + (hi-lo)*.5*t*t/t[-1]))

def note(n, length, style):
    t = clock(length)
    f = 440*2**((n-69)/12)
    p = t*f*TAU
    if style=='pad':
        a = np.sin(p)+.44*np.sin(p*1.006)+.28*np.cos(p*2.002)
        return a*np.sin(np.pi*t/length)**1.8
    if style=='pipe':
        a = np.sin(p+.26*np.sin(t*30))+.19*np.sin(p*2)+.06*noise(t,2300)
        return a*np.sin(np.pi*t/length)**.74
    if style=='harp':
        a = np.sin(p)+.49*np.sin(p*2.002)*np.exp(-t*9)+.21*np.sin(p*3)
        return a*np.exp(-4.8*t/length)*np.minimum(t*120,1)
    a = np.sin(p)+.42*np.sin(2.01*p)+.29*np.sin(3.99*p)*np.exp(-t*6)
    return a*np.exp(-5*t/length)*np.minimum(t*240,1)

def save(name,data):
    stereo = data.ndim == 2
    # Short fades prevent transients when effects end.
    if not stereo:
        data[-288:] *= np.linspace(1,0,288)
    samples = data * .85 / max(.001,np.max(np.abs(data)))
    run(['ffmpeg','-loglevel','error','-y','-f','f32le','-ar',str(SR),'-ac',str(2 if stereo else 1),
         '-i','-','-c:a','libvorbis','-q:a','4',str(ROOT/(name+'.ogg'))],
        input=samples.astype('<f4').tobytes(), check=True)

def music(boss):
    beat = .42 if boss else .68
    song = np.zeros((round(32*4*beat*SR),2))
    def put(when,part,vol,pan=0):
        start = int(when*beat*SR)
        s = part[:,None]*np.array([1-pan,1+pan])*vol
        ix = (np.arange(s.shape[0])+start)%song.shape[0]
        song[ix] += s
    # Eight measures in D, answered by a woodwind.
    chords = [(38,45,52,54),(35,42,50,54),(31,38,47,54),(33,40,47,52),
              (35,42,50,54),(30,37,45,52),(31,38,47,50),(33,40,50,52)]
    phrase = [[74,76,78,81],[78,76,74,71],[69,71,74,78],[76,0,69,0],
              [71,73,74,81],[78,0,76,73],[74,71,69,66],[64,69,73,0]]
    for bar in range(32):
        ch = chords[bar%8]
        b = bar*4
        for i,n in enumerate(ch):
            put(b-.9,note(n+12,beat*5.8,'pad'),.091,(i-2)*.19)
        put(b,note(ch[0],beat*4.5,'harp'),.32)
        pattern = [0,1,3,2,1,2,3,1] if bar%2==0 else [1,2,3,0,2,1,3,2]
        for j,i in enumerate(pattern):
            if j in (3,7) and not boss: continue
            put(b+j*.5,note(ch[i]+(24 if j%3==2 else 12),1.42,'harp'),.118,(-1)**j*.37)
        melody = phrase[bar%8]
        if bar//8!=2 or bar%2:
            for j,n in enumerate(melody):
                if not n: continue
                style = 'pipe' if bar//8 in (1,3) else 'bell'
                put(b+[0,1.42,2,3][j],note(n+(12 if bar//8==3 and j==2 else 0),beat*[1.75,.85,1.3,1.36][j],style),.141,.17)
        if boss:
            t = clock(.36)
            for j in (0,1.5,2,3.5):
                put(b+j,sweep(t,112,31)*np.exp(-t*12),.44)
            for j in (1,3):
                put(b+j,noise(t,1900)*np.exp(-t*18),.137,-.3)
    for delay,ratio in [(.332,.19),(.51,.126),(.8,.08)]:
        song += np.roll(song[:,::-1],int(delay*SR),axis=0)*ratio
    if not boss:
        for channel in range(2):
            t = clock(len(song)/SR)
            song[:,channel] += noise(t,450)*.023*(1+.25*np.sin(.5*t))*np.minimum(1,np.sin(np.pi*t/t[-1])*21)
    save('guardian' if boss else 'isles',song)

# The two themes are now performed by tools/story_score.py (isles, guardian).
import sys
if '--synth-themes' in sys.argv:
    music(False)
    music(True)
for key,lo,hi,duration,air in [('fire',330,92,.24,.48),('water',273,872,.29,.29),
    ('nature',176,358,.36,.33),('wind',550,170,.33,.92),('jump',268,548,.26,.37),
    ('dash',333,141,.28,.85),('hit',181,61,.18,.36),('ouch',184,42,.44,.17),
    ('warn',86,157,.61,.075),('foot',120,79,.097,.65),('fall',610,84,1.4,.28)]:
    t = clock(duration)
    a = sweep(t,lo,hi)*(1-air)+noise(t,1550)*air
    save(key,a*np.sin(np.pi*(t/duration)**.6)**2)
for key,notes in [('chime',[74,81,86]),('seed',[85,90]),('shift',[69,76]),('open',[62,69,74,78,86]),
                   ('win',[50,57,66,69,74,78,81,86])]:
    a = clock(len(notes)*.13+1.7)*0
    for i,n in enumerate(notes):
        j = round(i*(.13 if len(notes)>3 else .063)*SR)
        v = note(n,1.69 if key in ('chime','win','open') else .51,'bell')
        a[j:j+len(v)] += v
    save(key,a)
