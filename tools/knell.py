"""One stroke of the largest bell there is: python3 tools/knell.py
Needs NumPy and FFmpeg. Writes audio/story/knell.ogg."""
import os, subprocess, wave
import numpy as np
SR=44100; T=9.5; n=int(SR*T); t=np.arange(n)/SR; rng=np.random.default_rng(13)
# A founder's partials: hum, prime, tierce, quint, nominal and what is over them.
# Every one of them is two notes a hair apart, which is why a bell seems to breathe.
PRIME=82.4; rows=[(.5,.95,5.2,.31),(1,.80,3.6,.43),(1.19,.55,3.0,.57),(1.5,.30,2.2,.71),(2,.62,2.4,.90),(2.52,.24,1.5,1.3),(3.01,.26,1.25,1.7),(4.03,.20,.85,2.3),(5.3,.11,.55,3.1),(6.7,.08,.38,4.0),(8.4,.05,.25,5.0)]
L=np.zeros(n); R=np.zeros(n)
for k,a,d,beat in rows:
    f=PRIME*k; e=a*np.exp(-t/d)*(1-np.exp(-t/(.004+.010/k))); p=rng.random(4)*6.283
    L+=e*(.62*np.sin(6.2832*(f-beat/2)*t+p[0])+.38*np.sin(6.2832*(f+beat/2)*t+p[1])); R+=e*(.38*np.sin(6.2832*(f-beat/2)*t+p[0]+.4)+.62*np.sin(6.2832*(f+beat/2)*t+p[1]+.4))
# What strikes it, and the size of the room, which has no walls.
blow=np.convolve(rng.standard_normal(n),np.hanning(60)/30,'same')*np.exp(-t/.05)*.9; L+=blow; R+=blow
def hall(x,seed):
    r=np.random.default_rng(seed); m=int(SR*4.5); h=r.standard_normal(m)*np.exp(-np.arange(m)/SR/1.25); h=np.convolve(h,np.hanning(26)/13,'same'); h[:int(.05*SR)]=0; q=1<<int(np.ceil(np.log2(n+m))); return np.fft.irfft(np.fft.rfft(x,q)*np.fft.rfft(h,q),q)[:n]
wl,wr=hall(L,1),hall(R,2); k=.55*np.abs(L).max()/np.abs(wl).max(); L=L+k*wl; R=R+k*wr
out=np.stack([L,R],1); out=np.tanh(out/np.abs(out).max()*1.5)/np.tanh(1.5)*.89; out*=np.minimum(1,(T-t)/1.6)[:,None]
here=os.path.dirname(os.path.abspath(__file__)); raw=os.path.join(here,'knell.tmp.wav')
with wave.open(raw,'wb') as w: w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((out*32767).astype('<i2').tobytes())
subprocess.run(['ffmpeg','-y','-loglevel','error','-i',raw,'-c:a','libvorbis','-q:a','5',os.path.join(here,'../audio/story/knell.ogg')],check=True); os.remove(raw)
