"""The two who walk the hours, sculpted as whole garments. See sculpt.py.

    python3 heroes.py look  spirit out.jpg [piece,piece]   quick pictures
    python3 heroes.py build spirit art/spirit.glb          the game's own copy
    python3 heroes.py wings any art/wings.glb              what each element grows between the shoulders

A hood, a coat that was somebody else's, and a face like a clock before anyone
had put the numbers on. Behind the head hangs a ring with a piece gone from it.
The 36 joints keep the names game/spirit.gd expects.
"""
import sys, os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sculpt import *

person='spirit'
PALETTE={
 'spirit':{'BellIvory':'cfc6b8','BellShadow':'8d7c6c','BellGold':'b89a62','BellMask':'14141f','BellBoot':'3a3034','BellCoat':'2b3046','BellScarf':'e2603a','BellStitch':'d8cbb0','BellSleeve':'3b415c','BellPlum':'5a3038','BellLining':'171826'},
 'dally':{'BellIvory':'4a4a5e','BellShadow':'857a70','BellGold':'a8a8b4','BellMask':'2c2a38','BellBoot':'2c2830','BellCoat':'8a8578','BellScarf':'e2603a','BellStitch':'d8cbb0','BellSleeve':'a09a8a','BellPlum':'5a3038','BellLining':'2c2830'}}
LEGX=.094; ANKLE=.100; KNEE=.355; HIP=.632
def fold(p): return (np.abs(p[0]),p[1],p[2])
_kept={}
def once(name,make):
    key=person+name
    if key not in _kept: _kept[key]=make()
    return _kept[key]
def rag(q,seed=0.0,n=9):
    """A torn edge: long notches of no two sizes. 0 to 1, one is torn away."""
    a=np.abs(np.sin(q*n*.5+seed+.6*np.sin(q*2+seed)))**1.6; b=np.abs(np.sin(q*n*1.31+seed*2.3))**2.4; return .62*(1-a)+.38*(1-b)*(.4+.6*np.sin(q*1.5+seed)**2)
def out(f,x,y,lo=0.0,hi=.6,back=False):
    """Where a line towards the viewer leaves a shape."""
    x,y=np.atleast_1d(np.asarray(x,F)),np.atleast_1d(np.asarray(y,F)); a=np.full(x.shape,lo,F); b=np.full(x.shape,hi,F); s=-1 if back else 1
    for _ in range(26): m=(a+b)/2; q=f((x,y,s*m))<0; a=np.where(q,m,a); b=np.where(q,b,m)
    return s*(a+b)/2

# --- The hood ------------------------------------------------------------------
FACE=(0,1.470); OPEN=(.138,.178,2.0)
def lean(p):
    """Everything in front is set along a slant: the brow comes forward over the face, the chin goes back."""
    x,y,z=p; return z-ramp(-.08,.10,z)*(.27*(y-1.500)-.10*ramp(1.60,1.74,y)*(y-1.60))
BROW=[(0,1.664,.212,.010),(0,1.700,.150,.026),(0,1.736,.060,.044),(0,1.738,-.045,.056),(0,1.690,-.140,.050)]
def crown(p):
    x,y,z0=p; z=lean(p)
    # Narrow over the brow, with one ridge running from the point to the nape.
    w=1.0-.34*ramp(1.52,1.80,y)-.13*ramp(1.44,1.27,y); l=np.where(z<0,1.0-.30*ramp(1.52,1.30,y),1.0-.10*ramp(1.60,1.74,y)); d=egg((x/w,y,z/l),(0,1.492,-.020),(.206,.262,.232))*.90
    d=smin(d,chain((x,y,z0),once('brow',lambda: [tuple(r) for r in curve(BROW,16)]),.02),.085)
    # It falls to the shoulders behind.
    return smin(d,cone((x,y,z0),(0,1.37,-.060),(0,1.215,-.040),.092,.182),.09)
HORN=[(.088,1.655,-.085,.092,.054),(.142,1.700,-.185,.080,.042),(.192,1.708,-.300,.060,.030),(.234,1.668,-.412,.040,.021),(.262,1.596,-.502,.022,.012),(.276,1.520,-.562,.006,.006)]
def horn(p,**k): return leaf(fold(p),HORN,(.75,.62,.2),**k)
def arch(x,y): # the opening: round below, and a point above
    u=np.abs(x)/OPEN[0]; v=(y-FACE[1])/OPEN[1]; return np.where(v>0,np.maximum(0,u)**1.25+np.maximum(0,v)**1.45,(u**2.1+np.abs(v)**2.1))
def hood(p,plain=False):
    x,y,z=p; d=crown(p); a=np.arctan2(x,-z)
    nape=ramp(.03,-.10,z)*ramp(1.60,1.40,y); d=d+.0052*nape*crease(a*2.6+.35*np.sin(y*9)+.6,1.2)-.002*nape
    # Folds run back from the point, and two heavy ones hang beside the face.
    d=d+.0030*ramp(.16,-.02,z)*ramp(1.40,1.54,y)*crease(y*15-z*7+3.0*np.abs(x)+.4,1.3)*ramp(.02,.09,np.abs(x))
    side=ramp(1.52,1.34,y)*ramp(.0,.10,z); d=d-.012*side*np.exp(-((np.abs(x)-.168+.10*(y-1.40))/.022)**2)
    e,u,_,b=horn(p,full=True); d=smin(d,e+.0030*crease(b*2.0+u*4,1.4)*ramp(.1,.4,u),.004+.060*ramp(.5,.1,u))
    if plain: return d
    d=smax(d,-smax((arch(x,y)-1)*.085,-.02-z,.02),.010); d=smin(d,wire(p,RIM(),.0125,True),.014)
    t=np.arctan2(x,z); return smax(d,1.232-.020*np.cos(t)+.030*rag(t,1.3,11)-y,.005)
def mouth(t,grow=0.0):
    c,s=np.cos(t),np.sin(t); lo,hi=np.zeros_like(t),np.full_like(t,.6)
    for _ in range(30): m=(lo+hi)/2; q=arch(m*c,FACE[1]+m*s)<1; lo=np.where(q,m,lo); hi=np.where(q,hi,m)
    r=lo+grow; return r*c,FACE[1]+r*s
def edge(grow,rise,n=120):
    t=np.arange(n)*tau/n; x,y=mouth(t,grow); return np.stack([x,y,out(crown,x,y)+rise],-1)
RIM=lambda: once('rim',lambda: edge(.006,-.006))
MASK=((0,1.466,-.050),(.158,.196,.190),2.10)
def mask(p):
    """The face: a dial of dark glass, set well back."""
    return pill(p,*MASK)
GAP=.78
def halo(p):
    """Twelve strokes, and the place where one of them is missing. The other
    walker wears a thin ring with nothing on it but that one."""
    x,y,z=p; c=(0,1.530,-.268); u,v,w=x,y-c[1],z-c[2]+.10*(y-c[1]); r=np.hypot(u,v); a=np.arctan2(u,v); R=.318; off=np.abs((a-GAP+pi)%tau-pi); mine=person=='spirit'
    keep=(.40-off)*R if mine else (off-.385)*R # positive where there is nothing
    d=smax(smax(np.abs(r-R)-.0130,np.abs(w)-.0072,.004),keep,.003); d=np.minimum(d,smax(np.hypot(r-R+.031,w)-.0036,keep+.010,.002) if mine else np.hypot(r-R+.031,w)-.0044)
    k=np.round(a/(tau/12)); b=a-k*tau/12; l=np.where(np.mod(k,3)==0,.046,.022); return np.minimum(d,smax(smax(smax(np.abs(b)*r-.0056,np.abs(r-R-.008-l*.5)-l*.5,.003),np.abs(w)-.0056,.003),keep+.02 if mine else keep,.002))

# --- The scarf -----------------------------------------------------------------
def coil(p,y0,tilt,away,R,flat,size,turn,seed):
    x,y,z=p; q=np.arctan2(x,z); a=np.sqrt(x*x+((z+.025)/flat)**2)-R*(1+.02*np.sin(2*q+seed)); b=y-(y0+tilt*np.cos(q-away)+.007*np.sin(3*q+seed)); f=np.arctan2(b,a)
    swell=1+.10*np.sin(2*q+seed*2)+.06*np.sin(5*q+seed); r=np.sqrt((a/size[0])**2+(b/size[1])**2)/swell
    t=f*1.5+q*turn+.55*np.sin(2*q+seed); pull=.55+.45*np.sin(q*1.5+seed*3); r=r+(.22*crease(t,3.0)*pull+.11*crease(t*2+1.1,2.2)*(1-pull*.5))*ramp(.35,.9,r)
    return (r-1)*min(size)*.86
def scarf(p):
    low=coil(p,1.196,.024,pi*.93,.176,.90,(.060,.046),1.0,.4); top=coil(p,1.248,.030,pi*1.06,.158,.92,(.052,.042),-1.0,2.1); d=smin(low,top,.008); return smin(d,knot(p),.012)
def knot(p):
    x,y,z=fold(p); c=(0,1.222,-.232); a=np.arctan2(z-c[2],y-c[1]); loop=egg((x,y-.10*x,z),c,(.038,.048,.040))+.0055*crease(x*110+.6*np.sin(a)+.8,2.0)
    side=leaf((x,y,z),[(.012,1.222,-.226,.032,.024),(.055,1.226,-.222,.044,.027),(.100,1.228,-.200,.046,.022),(.14,1.228,-.165,.038,.014)],(.45,0,-1)); return smin(loop,side,.005)
RIBBON=1.20; TAIL=-.200
def ribbon(p):
    x,y,z=fold(p); t=(TAIL-z)/RIBBON; u=x-(.034+.054*ramp(.0,.16,t)); w=(.034+.030*ramp(.0,.16,t)+.010*ramp(.3,1,t)); near=ramp(.42,.02,t)
    h=1.226-.010*ramp(.10,.0,t)+.0090*near*np.cos(u*130)+.0045*np.sin(u*44+t*4)*(1-near)-.35*u*u
    # The end has been caught in a great many doors.
    s=np.where(p[0]<0,2.1,0.0); torn=.085*np.abs(np.sin(u*46+s))**1.5+.050*np.abs(np.sin(u*101+s*2))**2+.07*np.sign(p[0])*.5; end=(t-.985+torn)*RIBBON; side=.006*np.abs(np.sin(t*31+s))**3*ramp(.4,1,t)
    return smax(smax((np.abs(y-h)-.0066)*.9,np.abs(u)-w+side,.006),smax(end*.8,-.02-t,.006),.005)

# --- The coat -------------------------------------------------------------------
PROFILE=np.array([(.18,.292),(.26,.280),(.36,.254),(.46,.222),(.56,.188),(.66,.156),(.74,.136),(.80,.131),(.88,.141),(.98,.160),(1.07,.172),(1.13,.166),(1.18,.132),(1.24,.085)])
_t=np.linspace(.15,1.28,500); _g=np.convolve(np.interp(np.r_[np.full(20,.15),_t,np.full(20,1.28)],PROFILE[:,0],PROFILE[:,1]),np.hanning(41)/np.hanning(41).sum(),'same')[20:-20]
def girth(y): return np.interp(y,_t,_g).astype(F)
def hang(q): return .318+.050*np.cos(q)+.066*rag(q,.4,9) # longer behind, and torn
def deep(y): return .82+.14*ramp(.70,.40,y)
def coat_side(p,ease=0.0):
    x,y,z=p; q=np.arctan2(x,z); r=np.sqrt(x*x+(z/deep(y))**2); g=girth(y); t=4.0*q+.55*np.sin(2*q+.7)+.35*np.sin(3*q); open_=ramp(.80,.30,y); fall=np.abs(np.cos(t))**.8
    g=g*(1+open_*(.21*fall-.115)); g=g*(1+.020*np.sin(q*3+y*24)*ramp(.70,.80,y)*ramp(1.05,.92,y)); return (r-g)*.86+ease
def front_edge(p): x,y,z=p; return x-(.030-.05*ramp(.95,1.15,y))
def split(p): # it opens from the belt down
    x,y,z=p; return np.abs(x-.012)-.42*np.maximum(0,.735-y)-.004*(y<.735)+.012*np.abs(np.sin(y*41))**2*ramp(.6,.4,y)
ARM=[(.160,1.128,-.008,.062),(.205,1.098,-.004,.066),(.240,1.020,.000,.058),(.268,.915,.004,.051),(.284,.815,.022,.050),(.292,.740,.034,.060)]
SHOULDER=(.198,1.112,-.004); ELBOW=(.268,.905,.004); WRIST=(.300,.690,.044)
def sleeve(p,ease=0.0):
    q=fold(p); d=chain(q,once('arm',lambda: [tuple(r) for r in curve(ARM,14)]),.02)+ease; x,y,z=q; a=np.arctan2(z-.01,x-.27)
    return d+.0075*crease((y+.024*np.cos(a-2.6))*52+.8*np.sin(a),2.4)*ramp(1.02,.96,y)*ramp(.80,.86,y)*(.55+.45*np.cos(a-2.8))+.004*crease(y*36+a,2.4)*ramp(1.12,1.08,y)*ramp(.98,1.03,y)
def arm_end(p,at):
    a,b=V3(ELBOW),V3(WRIST); d=(b-a)/np.linalg.norm(b-a); q=fold(p); return sum((q[i]-(a[i]+(b[i]-a[i])*at))*d[i] for i in range(3))
def lapped(p):
    x,y,z=p; step=front_edge(p); lap=ramp(.0,.010,-step)*ramp(.0,.05,z)*ramp(-.20,-.08,x)*ramp(.70,.76,y); return coat_side(p)-.0070*lap+.0035*np.exp(-(step/.005)**2)*(z>0)*(y>.735)
def coat(p):
    x,y,z=p; q=np.arctan2(x,z); body=lapped(p); body=body+.014*np.exp(-(x/.008)**2)*(z<0)*ramp(.62,.54,y)
    d=smax(body,(hang(q)-y)*.8,.006); d=smax(d,-np.where(z>0,split(p),9),.006); d=smax(d,-smax(coat_side(p)+.014,y-.70,.03),.005)
    arm=smax(sleeve(p),arm_end(p,.80)+.022*rag(np.arctan2(z-.03,np.abs(x)-.29),x*0+1.0,8),.006); d=smin(d,arm,.040*ramp(.96,1.09,y)+.002); d=smax(d,-smax(sleeve(p,.014),-arm_end(p,.42),.01),.004); return smax(d,y-1.235,.01)
def inside(p):
    y=p[1]; q=np.arctan2(p[0],p[2]); return smax(smax(np.abs(coat_side(p)+.018)-.004,smax(y-.74,(hang(q)+.012-y)*.8,.003),.003),-np.where(p[2]>0,split(p)-.006,9),.003)
def braid(p): # one dull line down each front edge of the skirt
    x,y,z=p; s=split(p); q=np.arctan2(x,z); return smax(smax(np.abs(lapped(p)-.001)-.0055,np.abs(s-.017)-.0050,.004),smax(smax(-z,y-.725,.004),hang(q)+.004-y,.004),.003)
def mantle(p):
    """Over the shoulders, longer on the left, where something used to be carried."""
    x,y,z=p; q=np.arctan2(x,z); d=egg(p,(0,1.086,-.012),(.272,.156,.200))*.9; d=smin(d,cone(p,(0,1.18,-.02),(0,1.25,-.03),.135,.100),.06)
    low=1.030-.075*ramp(.05,-.22,x)-.060*np.cos(q+pi)+.058*rag(q,2.2,10); drop=ramp(1.16,1.00,y); d=d+.0125*drop*crease(q*5.0+.5*np.sin(q*2)+.3,1.5)-.005*drop
    return smax(d,(low-y)*.82,.006)
def belt(p):
    x,y,z=p; q=np.arctan2(x,z); n=y-.768-.020*np.sin(q+.5); a=smax(np.abs(coat_side(p)-.006)-.0075,np.abs(n)-.0150,.005); m=y-.735-.045*np.sin(q-.9); return np.minimum(a,smax(np.abs(coat_side(p)-.010)-.006,np.abs(m)-.0095,.004))
def dialface(p,part=0):
    z=once('dialz',lambda: float(out(coat_side,0,.766)[0]))+.016; q=(p[0]-.0,p[1]-.766,p[2]-z); r=np.hypot(q[0],q[1])
    if part: return smax(r-.030,np.abs(q[2]-.005)-.004,.003)
    return np.minimum(np.minimum(np.hypot(r-.034,q[2]-.004)-.0066,smax(r-.032,np.abs(q[2])-.005,.003)),cone(q,(0,-.004,.011),(0,.024,.011),.0030,.0018))
def clapper(p):
    """It hangs from the belt on a short chain. It is the shape of nothing useful."""
    c=(-.176,.560,.052); x,y,z=[p[i]-c[i] for i in range(3)]; d=np.minimum(cone((x,y,z),(0,.105,0),(0,.0,0),.0055,.0085),egg((x,y,z),(0,-.018,0),(.024,.030,.024))); d=smin(d,cone((x,y,z),(0,.012,0),(0,-.006,0),.009,.018),.012); d=np.minimum(d,egg((x,y,z),(0,-.050,0),(.008,.012,.008)))
    for i in range(4): t=.118+.021*i; a=(x-.006*i,y-t,z+.004*i); d=np.minimum(d,(np.hypot(np.hypot(a[0] if i%2 else a[2],a[1])-.0092,a[2] if i%2 else a[0])-.0030))
    return d
def pin(p): # what holds the mantle: a small ring on the left
    c=(-.098,1.112,.0); z=once('pin',lambda: float(out(mantle,c[0],c[1])[0]))+.006; q=(p[0]-c[0],p[1]-c[1],p[2]-z+.35*(p[0]-c[0])*-1); r=np.hypot(q[0],q[1]); return np.minimum(np.hypot(r-.027,q[2])-.0052,cone(q,(-.040,-.030,.004),(.036,.027,.004),.0036,.0020))

# --- Hands and feet --------------------------------------------------------------
def bound(p): # cloth wound round the forearm
    q=fold(p); a,b=V3(ELBOW),V3(WRIST); d=chain(q,[(*ELBOW,.040),((a+b)[0]/2,(a+b)[1]/2,(a+b)[2]/2,.041),(WRIST[0],WRIST[1],WRIST[2],.034)],.02); t=arm_end(p,0.0); x,y,z=q; c=np.arctan2(z-.024,x-.284); w=t*46+c*.5; return smax(d-.0045*np.abs(np.sin(w))**.6+.003,np.maximum(-arm_end(p,.35),arm_end(p,1.02)),.004)
def glove(p):
    q=fold(p); d=egg(q,(.305,.646,.054),(.034,.050,.045)); d=smin(d,cone(q,(.300,.700,.044),(.303,.655,.052),.030,.033),.02)
    for z,l,r in ((.026,.0,.0142),(.050,.010,.0150),(.073,.002,.0140)): d=smin(d,chain(q,[(.312,.612,z,r),(.316,.578-l,z+.004,r*.92),(.302,.550-l,z+.008,r*.82),(.286,.538-l,z+.010,r*.60)],.006),.008)
    return smin(d,chain(q,[(.298,.655,.090,.0155),(.288,.622,.106,.0145),(.278,.594,.108,.0100)],.006),.012)
def trouser(p):
    x,y,z=fold(p); d=chain((x,y,z),[(LEGX,.27,-.002,.046),(LEGX,KNEE,.006,.053),(LEGX-.004,.50,.002,.066),(.076,.66,.0,.082),(.040,.78,.0,.100)],.02); a=np.arctan2(z,x-LEGX); return d+.0055*crease((y+.02*np.sin(a))*48,2.2)*ramp(.44,.38,y)*ramp(.28,.32,y)
def boot(p):
    x,y,z=fold(p); x=x-LEGX; q=(x,y,z); d=chain(q,[(0,.075,-.010,.043),(0,.16,-.008,.043),(0,.255,-.002,.056)],.03); toe=pill((x*(1-.10*ramp(.0,.15,z)),y,z),(0,.040,.070),(.050,.036,.082),2.3); heel=pill(q,(0,.045,-.018),(.043,.042,.052),2.3)
    d=smin(smin(toe,heel,.04),d,.040); a=np.arctan2(x,z+.01); w=y*52+a*.5; d=d-.0040*np.abs(np.sin(w))**.6*ramp(.10,.13,y)*ramp(.245,.225,y)+.0018; return smax(d,smax(.012-y,y-.272-.012*np.cos(a),.0),.005)
def sole(p):
    x,y,z=fold(p); x=x-LEGX; w=.0530-.007*ramp(.05,-.05,z); l=np.where(z>.02,(z-.02)/.138,(z-.02)/-.095); r=(np.abs(x/w)**2.4+np.abs(l)**2.4)**(1/2.4); return smax((r-1)*.05,np.abs(y-.0115)-.0115,.005)
def boottop(p):
    x,y,z=fold(p); x=x-LEGX; r=np.hypot(x,z+.002); a=np.arctan2(x,z); return np.hypot((r-.058)/.0125,(y-.262-.012*np.cos(a))/.020)*.0125-.0125

# --- Joints --------------------------------------------------------------------
def joints():
    b={'Body':(None,(0,.640,0),.4),'Head':('Body',(0,1.300,-.012),.34)}
    for label,x,z in [('Left',-.150,0),('Right',.150,0),('Front',0,.125),('Back',0,-.130)]: b['Hem'+label]=('Body',(x,.690,z),.30)
    for s,k in ((-1,'Left'),(1,'Right')):
        at=lambda q: (s*q[0],q[1],q[2])
        b['Ear'+k]=('Head',at((.108,1.725,-.170)),.2); b['Arm'+k]=('Body',at(SHOULDER),.2); b['Ear'+k+'Tip']=('Ear'+k,at((.178,1.748,-.365)),.2); b['Arm'+k+'Elbow']=('Arm'+k,at(ELBOW),.117); b['Arm'+k+'Wrist']=('Arm'+k+'Elbow',at(WRIST),.075)
        b['Leg'+k]=(None,(s*LEGX,HIP,0),.27); b['Leg'+k+'Knee']=('Leg'+k,(s*LEGX,KNEE,0),.25); b['Leg'+k+'Ankle']=('Leg'+k+'Knee',(s*LEGX,ANKLE,0),.09); prior='Body'
        for i in range(7): b['Ribbon'+k+str(i)]=(prior,(s*.066,1.226,TAIL+.015-.173*i),.114); prior='Ribbon'+k+str(i)
    return b
def sided(p,w):
    left=p[0]<0; o={}
    for k,v in w.items():
        if '*' in k: o[k.replace('*','Left')]=np.where(left,v,0); o[k.replace('*','Right')]=np.where(left,0,v)
        else: o[k]=v
    return o
def one(name): return lambda p: {name:np.ones_like(p[0])}
def w_hood(p):
    e,u,_,_=horn(p,full=True); a=ramp(.10,.38,u)*ramp(.06,.0,e); t=ramp(.42,.74,u)*a; low=ramp(1.40,1.25,p[1])*.75; return sided(p,{'Head':(1-a)*(1-low),'Body':(1-a)*low,'Ear*':a-t,'Ear*Tip':t})
def w_coat(p,on=None):
    x,y,z=p; q=np.arctan2(x,z); h=ramp(.735,.40,y); a=coat_side(p)-sleeve(p); b=.002+.024*ramp(.98,1.08,y)
    if on is None: on=ramp(-b,.0,a)
    on=on*ramp(.135,.175,np.abs(x)); f=fold(p); A,B,C=V3(SHOULDER),V3(ELBOW),V3(WRIST); up=sum((f[i]-A[i])*(B-A)[i] for i in range(3))/float((B-A)@(B-A)); low=sum((f[i]-B[i])*(C-B)[i] for i in range(3))/float((C-B)@(C-B))
    arm=on*ramp(-.22,.30,up); e=arm*ramp(-.26,.26,low); w=e*.30*ramp(.55,1.1,low); s=h*np.sin(q)**2*(1-arm); k=h*np.cos(q)**2*(1-arm)
    return {**sided(p,{'Arm*':arm-e,'Arm*Elbow':e-w,'Arm*Wrist':w}),'Body':1-arm-s-k,'HemRight':np.where(x>0,s,0),'HemLeft':np.where(x>0,0,s),'HemFront':np.where(z>0,k,0),'HemBack':np.where(z>0,0,k)}
def w_mantle(p): a=ramp(.135,.245,np.abs(p[0]))*ramp(1.22,1.10,p[1])*.62; return sided(p,{'Body':1-a,'Arm*':a})
def w_leg(p): y=p[1]; a=ramp(.150,.085,y); l=ramp(.300,.410,y); return sided(p,{'Leg*':l,'Leg*Knee':np.maximum(0,1-l-a),'Leg*Ankle':a})
def w_ribbon(p):
    t=np.clip((TAIL+.015-p[2])/.173-.5,0,6); o={'Body':ramp(TAIL-.030,TAIL,p[2])}; keep=1-o['Body']; r={}
    for i in range(7): r['Ribbon*'+str(i)]=np.maximum(0,1-np.abs(t-i))*keep
    return {**o,**sided(p,r)}
def w_low(p): return w_coat(p,np.zeros_like(p[0]))
def w_trouser(p): b=ramp(.60,.72,p[1]); return {k:v*(1-b) for k,v in w_leg(p).items()}|{'Body':b}
def w_fore(p): t=arm_end(p,0.0)/.225; w=ramp(.78,1.05,t); return sided(p,{'Arm*Elbow':1-w,'Arm*Wrist':w})

def pieces():
    c=((-.40,.20,-.36),(.40,1.26,.36))
    return [
     Piece('hood','BellIvory',hood,((-.32,1.16,-.62),(.32,1.86,.30)),.0036,7600,weigh=w_hood,hide=lambda p: mask(p)<-.03),
     Piece('mask','BellMask',mask,((-.18,1.25,-.02),(.18,1.71,.22)),.0036,2200,weigh=one('Head')),
     Piece('halo','BellGold',halo,((-.40,1.14,-.36),(.40,1.95,-.16)),.0026,3600,weigh=one('Head')),
     Piece('scarf','BellScarf',scarf,((-.28,1.10,-.32),(.28,1.34,.24)),.003,5600,hide=lambda p: hood(p,True)<-.012,weigh=one('Body')),
     Piece('ribbons','BellScarf',ribbon,((-.20,1.17,-1.42),(.20,1.28,-.19)),.0034,3600,hide=lambda p: p[2]>TAIL,weigh=w_ribbon),
     Piece('mantle','BellIvory',mantle,((-.30,.88,-.24),(.30,1.28,.22)),.0034,4600,hide=lambda p: (p[1]>1.225)|(coat_side(p)<-.016),weigh=w_mantle),
     Piece('coat','BellCoat',coat,c,.0036,9000,hide=lambda p: (coat_side(p)<-.012)&(p[1]<.76)&(sleeve(p)>.0)|(p[1]>1.19),weigh=w_coat),
     Piece('lining','BellLining',inside,c,.0034,2600,hide=lambda p: coat_side(p)>-.0175,weigh=w_low),
     Piece('braid','BellGold',braid,((-.36,.22,.0),(.36,.76,.36)),.0026,1500,hide=lambda p: lapped(p)<-.001,weigh=w_low),
     Piece('belt','BellBoot',belt,((-.20,.64,-.18),(.20,.84,.18)),.0026,1700,hide=lambda p: coat_side(p)<-.001,weigh=one('Body')),
     Piece('buckle','BellGold',dialface,((-.05,.71,.06),(.05,.82,.20)),.0016,900,hide=lambda p: coat_side(p)<-.004,weigh=one('Body')),
     Piece('dial','BellStitch',lambda p: dialface(p,1),((-.05,.71,.06),(.05,.82,.20)),.002,260,weigh=one('Body')),
     Piece('clapper','BellGold',clapper,((-.23,.48,.0),(-.13,.78,.10)),.0015,1100,weigh=lambda p: {'Body':.45+0*p[0],'HemLeft':.55+0*p[0]}),
     Piece('pin','BellGold',pin,((-.17,1.05,.08),(-.03,1.18,.24)),.0016,800,hide=lambda p: mantle(p)<-.004,weigh=one('Body')),
     Piece('bindings','BellShadow',bound,((-.36,.66,-.05),(.36,.90,.11)),.0024,2600,hide=lambda p: (sleeve(p)<-.004)&(arm_end(p,.60)<0),weigh=w_fore),
     Piece('gloves','BellBoot',glove,((-.36,.51,-.01),(.36,.74,.14)),.0021,3600,hide=lambda p: bound(p)<-.004,weigh=lambda p: sided(p,{'Arm*Wrist':np.ones_like(p[0])})),
     Piece('trousers','BellLining',trouser,((-.20,.20,-.13),(.20,.86,.13)),.0046,1500,hide=lambda p: (boot(p)<-.008)|(p[1]>.80),weigh=w_trouser),
     Piece('boots','BellBoot',boot,((-.17,.0,-.09),(.17,.31,.17)),.0026,3600,hide=lambda p: p[1]>.262,weigh=w_leg),
     Piece('soles','BellLining',sole,((-.17,-.01,-.09),(.17,.04,.17)),.0026,1000,hide=lambda p: boot(p)<-.008,weigh=w_leg),
     Piece('boottops','BellShadow',boottop,((-.18,.22,-.09),(.18,.31,.09)),.0026,1100,hide=lambda p: boot(p)<-.004,weigh=w_leg)]
LOOKS={'BellIvory':(.8,0,.4,0),'BellGold':(.38,1,0,0),'BellMask':(.16,0,0,1),'BellScarf':(.8,0,.8,0),'BellCoat':(.8,0,.4,0),'BellSleeve':(.75,0,.6,0),'BellBoot':(.5,0,.1,.1),'BellShadow':(.8,0,.3,0),'BellStitch':(.5,.2,0,0),'BellLining':(.8,0,.2,0),'BellPlum':(.8,0,.6,0)}

# --- What an element grows between the shoulders --------------------------------
# For the right side: a line of x,y,z,half width; then how much it cups.
WINGS={
 'fire':[([(0,0,0,.030),(.10,.13,-.035,.085),(.22,.30,-.060,.105),(.31,.48,-.085,.078),(.315,.64,-.13,.036),(.27,.76,-.18,.002)],.05),
         ([(0,-.01,.004,.028),(.14,.055,-.03,.070),(.30,.13,-.055,.078),(.435,.26,-.085,.052),(.475,.40,-.12,.022),(.455,.49,-.15,.002)],.05),
         ([(0,-.03,.008,.024),(.13,-.035,-.02,.050),(.265,-.015,-.045,.052),(.375,.07,-.07,.030),(.41,.155,-.09,.002)],.04)],
 'water':[([(0,0,0,.026),(.09,.13,-.035,.080),(.20,.29,-.07,.125),(.335,.44,-.12,.130),(.46,.54,-.18,.080),(.54,.575,-.23,.004)],.07),
          ([(0,-.02,.006,.024),(.13,.04,-.03,.065),(.285,.09,-.065,.098),(.43,.13,-.11,.090),(.54,.14,-.16,.045),(.59,.13,-.19,.003)],.06)],
 'leaf':[([(0,0,0,.018),(.08,.14,-.03,.062),(.17,.29,-.055,.112),(.255,.44,-.085,.100),(.32,.57,-.12,.050),(.355,.66,-.15,.002)],.09),
         ([(0,-.01,.004,.016),(.12,.07,-.028,.055),(.26,.145,-.055,.092),(.385,.21,-.085,.076),(.48,.255,-.115,.034),(.53,.275,-.135,.002)],.08),
         ([(0,-.03,.008,.014),(.11,-.02,-.02,.040),(.22,-.025,-.04,.062),(.32,-.02,-.06,.046),(.395,-.01,-.08,.002)],.07)],
 'quill':[([(0,0,0,.016),(.08,.17,-.03,.046),(.15,.36,-.055,.066),(.20,.55,-.085,.062),(.225,.70,-.12,.040),(.235,.79,-.15,.003)],.05),
          ([(0,-.01,.003,.016),(.115,.13,-.03,.044),(.235,.28,-.055,.062),(.34,.43,-.085,.056),(.41,.545,-.115,.034),(.445,.61,-.135,.003)],.05),
          ([(0,-.02,.006,.014),(.14,.07,-.026,.040),(.29,.145,-.05,.054),(.425,.215,-.08,.046),(.52,.265,-.105,.026),(.565,.29,-.12,.003)],.05),
          ([(0,-.035,.009,.012),(.13,.0,-.02,.034),(.265,.02,-.042,.044),(.385,.04,-.066,.034),(.465,.055,-.085,.003)],.04)]}
def wings(path):
    obs=[]
    for name,blades in WINGS.items():
        for side,tag in ((-1,'L'),(1,'R')):
            V,T,U=[],[],[]
            for k,(rows,dip) in enumerate(blades):
                n,m=27,9; C=curve(rows,n); pos=C[:,:3]; t=np.gradient(pos,axis=0); t/=np.linalg.norm(t,axis=1)[:,None]; f=np.array([.10,.05,-1.0]); N=f-t*(t@f)[:,None]; N/=np.linalg.norm(N,axis=1)[:,None]; S=np.cross(t,N); base=len(V)
                for i in range(n):
                    for j in range(m):
                        u=j/(m-1)*2-1; w=max(.001,C[i,3]); q=pos[i]+S[i]*u*w+N[i]*(dip*u*u*w*4-dip*w*2+.012*k); V.append((q[0]*side,q[1],q[2])); U.append((j/(m-1),i/(n-1),(k+.5)/4))
                for i in range(n-1):
                    for j in range(m-1): a=base+i*m+j; T+=[(a,a+1,a+m+1),(a,a+m+1,a+m)]
            o=solid(name+tag,np.array(V,F),np.array(T)); me=o.data; c=np.empty(len(me.loops),'int32'); me.loops.foreach_get('vertex_index',c); U=np.array(U,F); me.uv_layers.new(name='Along').data.foreach_set('uv',np.stack([U[c,0],1-U[c,1]],-1).ravel()); me.uv_layers.new(name='Which').data.foreach_set('uv',np.stack([U[c,2],0*U[c,2]],-1).ravel()); obs.append(o)
    pick(obs); bpy.ops.export_scene.gltf(filepath=os.path.abspath(path),use_selection=True,export_yup=True,export_materials='NONE',export_animations=False)

if __name__=='__main__':
    do,person,path=sys.argv[1:4]; bpy.ops.wm.read_factory_settings(use_empty=True)
    if do=='look':
        only=sys.argv[4].split(',') if len(sys.argv)>4 and sys.argv[4]!='all' else None; fine=float(sys.argv[5]) if len(sys.argv)>5 else 1.6
        for q in pieces():
            if only and q.name not in only: continue
            t=time.time(); o=q.high(fine); r=LOOKS[q.label]; o.data.materials.append(stuff(q.label,PALETTE[person][q.label],r[0],r[1],r[2],r[3])); print(q.name,len(o.data.polygons),round(time.time()-t,1),flush=True)
        views=[(.0,.06),(.65,.10),(1.57,.04),(2.6,.22),(pi,.10)]
        if len(sys.argv)>6 and sys.argv[6]=='near': views=[(.0,.05,1.45,.80),(.7,.12,1.45,.85),(.35,.05,.42,.95),(2.7,.12,1.35,1.0),(pi,.08,.62,1.0)]
        shoot(path,views)
    if do=='build': finish(pieces(),joints(),path,PALETTE[person],LOOKS,float(sys.argv[4]) if len(sys.argv)>4 else 1.0)
    if do=='wings': wings(path)
