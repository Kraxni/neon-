"""The two protagonists, sculpted as whole garments. See sculpt.py.

    python3 heroes.py look  spirit out.jpg [piece,piece]   quick pictures
    python3 heroes.py build spirit art/spirit.glb          the game's own copy
    python3 heroes.py wings any art/wings.glb              what each element grows between the shoulders

The 36 joints keep the names and places game/spirit.gd expects. The figure is
modelled as it stands at ease: ears apart, arms a little away from the coat.
"""
import sys, os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sculpt import *

person='spirit'
PALETTE={
 'spirit':{'BellIvory':'f3e3cb','BellShadow':'c98d62','BellGold':'f0b04a','BellMask':'151c48','BellBoot':'6d3a2c','BellCoat':'27499a','BellScarf':'ff7848','BellStitch':'ffe6a8','BellSleeve':'3a62b8','BellPlum':'9c3a34','BellLining':'1a2450'},
 'dally':{'BellIvory':'4a3478','BellShadow':'c98d62','BellGold':'f0b04a','BellMask':'1b1440','BellBoot':'4b2a3e','BellCoat':'d9952e','BellScarf':'ff7848','BellStitch':'ffe6a8','BellSleeve':'efb95a','BellPlum':'9c3a34','BellLining':'5a2c48'}}

# --- The hood ------------------------------------------------------------------
FACE=(0,1.118); OPEN=(.338,.262,2.5)
def mouth(t,grow=0.0):
    """The edge of the hood round the face."""
    c,s=np.cos(t),np.sin(t); k=(np.abs(c)**OPEN[2]+np.abs(s)**OPEN[2])**(-1/OPEN[2]); return (OPEN[0]+grow)*k*c*(1-.07*s),FACE[1]+(OPEN[1]+grow)*k*s
def crown(p):
    x,y,z=p; w=1.05-.15*ramp(1.0,1.62,y); back=1+.05*ramp(.0,-.4,z)
    return egg((x/w,y,z/back),(0,1.150,-.005),(.440,.405,.428))*.95
EARS={'spirit':[(.170,1.33,-.030,.115,.085),(.232,1.45,-.040,.128,.078),(.300,1.585,-.058,.134,.066),(.362,1.715,-.092,.116,.054),(.408,1.825,-.138,.080,.040),(.436,1.905,-.186,.040,.024),(.448,1.945,-.214,.008,.008)],
 'dally':[(.150,1.40,-.03,.090,.075),(.235,1.505,-.03,.100,.074),(.345,1.565,-.028,.106,.070),(.460,1.545,-.022,.112,.064),(.545,1.445,-.012,.122,.058),(.588,1.305,.000,.134,.052),(.602,1.150,.012,.140,.050),(.598,1.010,.020,.122,.046),(.590,.905,.022,.078,.034),(.586,.855,.022,.012,.010)]}
FRONT={'spirit':(.30,.10,1.0),'dally':(.42,.10,1.0)}
def fold(p): return (np.abs(p[0]),p[1],p[2])
def ear(p,**k): return leaf(fold(p),EARS[person],FRONT[person],**k)
def cup(p): return ear(p,lift=.86,wide=.74,deep=.80) # the hollow of an ear
def ear_frame(n):
    C=curve(EARS[person],n); u=np.linspace(0,1,n); T=np.gradient(C[:,:3],axis=0); T/=np.linalg.norm(T,axis=1)[:,None]; f=V3(FRONT[person]); N=f-T*(T@f)[:,None]; N/=np.linalg.norm(N,axis=1)[:,None]; S=np.cross(T,N)
    return u,C[:,:3],S*C[:,3:4],N*C[:,4:5]
def rim_of_ear():
    # Where the hollow meets the outside: up from the hood, round the tip, down again.
    u,c,S,N=ear_frame(110); q=np.vstack([(c+S*(k*.723)+N*.691)[u<.985][::k] for k in (1,-1)]).astype(F); q=q[crown(tuple(q[:,i] for i in range(3)))>.010]
    n=np.arange(len(q)); return settle(lambda p: hood(p,'ear'),q,6,.03),.0088*ramp(-1,9,np.minimum(n,n[::-1]))
def hood(p,plain=False):
    x,y,z=p; d=crown(p)
    # The cloth hangs from the ears and drapes behind the neck.
    nape=ramp(.05,-.25,z)*ramp(1.05,.90,y)*ramp(.40,.10,np.abs(x)); d=d+.011*nape*crease((y-.9*x*x)*38+.9+1.1*np.sin(x*9),1.6)-.005*nape
    e,u,_,_=ear(p,full=True); d=smin(d,smax(e,-cup(p),.022),.002+(.075 if person=='spirit' else .060)*ramp(.42,.16,u))
    if plain=='ear': return d
    d=smin(d,wire(fold(p),*once('ear rim',rim_of_ear)),.008)
    if plain: return d
    a=np.arctan2(y-FACE[1],x); k=(np.abs(x/OPEN[0]/(1-.07*np.sin(a)))**OPEN[2]+np.abs((y-FACE[1])/OPEN[1])**OPEN[2])**(1/OPEN[2])
    d=smax(d,-smax((k-1)*.27,.05-z,.02),.014)
    return smin(d,wire(p,RIM(),.031,True),.030)
_kept={}
def once(name,make):
    key=person+name
    if key not in _kept: _kept[key]=make()
    return _kept[key]
def out(f,x,y,lo=0.0,hi=.6,back=False):
    """Where a line towards the viewer leaves a shape."""
    x,y=np.atleast_1d(np.asarray(x,F)),np.atleast_1d(np.asarray(y,F)); a=np.full(x.shape,lo,F); b=np.full(x.shape,hi,F); s=-1 if back else 1
    for _ in range(26): m=(a+b)/2; q=f((x,y,s*m))<0; a=np.where(q,m,a); b=np.where(q,b,m)
    return s*(a+b)/2
def edge(grow,rise,n=96):
    t=np.arange(n)*tau/n; x,y=mouth(t,grow); return np.stack([x,y,out(crown,x,y)+rise],-1)
RIM=lambda: once('rim',lambda: edge(.016,-.010))
def lining(): # the bright inside of an ear, laid in the hollow from rim to rim
    u,c,S,N=ear_frame(76); k=u<.988; c,S,N=c[k],S[k],N[k]; m=17; A=.723*1.02*np.sin(np.linspace(-1,1,m)*pi/2)[None]; V=[]; T=[]; n=len(c); D=np.linalg.norm(N,axis=1)[:,None]
    # As deep as the hollow, and just under the rim at its edges.
    h=np.minimum(.86-.80*np.sqrt(np.maximum(0,1-(A/.74)**2))+.0030/D,np.sqrt(1-A*A)-.0045/D); q=(c[:,None]+S[:,None]*A[...,None]+N[:,None]*h[...,None]).reshape(-1,3)
    for s_ in (1,-1):
        b=len(V)*n*m; V.append(q*(s_,1,1))
        for i in range(n-1):
            for j in range(m-1): e=b+i*m+j; f=[(e,e+1,e+m+1),(e,e+m+1,e+m)]; T+=f if s_>0 else [t[::-1] for t in f]
    V=np.vstack(V).astype(F); T=np.array(T,'int32'); g=np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]]).sum(0); return V,(T if g[2]>0 else T[:,::-1])
GLASS=((0,1.112,-.02),(.392,.335,.405),2.35)
def glass(p): return pill(p,*GLASS)
def glassy(v):
    """Kept exact, because the eyes are painted on it."""
    c,r,n=GLASS; return c[2]+r[2]*np.maximum(0,1-np.abs(v[0]/r[0])**n-np.abs((v[1]-c[1])/r[1])**n)**(1/n)
EMBLEM=1.215
def sewing(p,n):
    """One seam over the crown, a row of stitches on either side."""
    x,y,z=p; on=ramp(.10,.02,z)+ramp(1.42,1.47,y); on=sat(on)*ramp(.74,.80,y)*np.where(z<0,ramp(.110,.125,np.abs(y-EMBLEM)),1); s=np.arctan2(z+.0,y-1.15)*.42; dash=ramp(.25,.55,np.abs(np.sin(s*pi/.040)))
    h=-.0050*np.exp(-(x/.0042)**2)*on+.0036*np.exp(-((np.abs(x)-.019)/.0046)**2)*dash*on
    # and one round the face
    e=wire(p,once('hemline',lambda: edge(.062,.0)),0,True); a=np.arctan2(y-FACE[1],x); h=h-.0036*np.exp(-(e/.0038)**2)
    return h
def seal(p):
    t=np.arange(72)*tau/72; f=lambda q: hood(q,True)
    if person=='dally':
        ring=lambda: (lambda x,y: np.stack([x,y,out(f,x,y,.1,.7,True)],-1))
        def moon():
            # Two arcs that share their tips.
            a=np.radians(np.linspace(100,350,34)); c=np.array([.030,.030]); e=lambda t: np.array([.098*math.cos(t),.098*math.sin(t)])-c; q=e(a[0]); w=e(a[-1]); r=np.hypot(*q); b=np.linspace(math.atan2(w[1],w[0])+tau,math.atan2(q[1],q[0]),34)
            x=np.r_[.098*np.cos(a),c[0]+r*np.cos(b[1:-1])]; y=EMBLEM+np.r_[.098*np.sin(a),c[1]+r*np.sin(b[1:-1])]; return np.stack([x,y,out(f,x,y,.1,.7,True)],-1)
        d=wire(p,once('moon',moon),.0085,True)
    else:
        def dial(): x,y=.094*np.cos(t),EMBLEM+.094*np.sin(t); return np.stack([x,y,out(f,x,y,.1,.7,True)],-1)
        def hand(): y=EMBLEM+np.linspace(-.012,.062,12); x=0*y; return np.stack([x,y,out(f,x,y,.1,.7,True)],-1)
        d=np.minimum(wire(p,once('dial',dial),.0080,True),wire(p,once('hand',hand),.0080))
        for k in range(4): d=np.minimum(d,wire(p,once('tick%d'%k,lambda: (lambda x,y: np.stack([x,y,out(f,x,y,.1,.7,True)],-1))(np.linspace(.068,.080,4)*math.cos(k*pi/2),EMBLEM+np.linspace(.068,.080,4)*math.sin(k*pi/2))),.0062))
    return d

# --- The scarf -----------------------------------------------------------------
def coil(p,y0,tilt,away,R,flat,size,turn,seed):
    x,y,z=p; q=np.arctan2(x,z); a=np.sqrt(x*x+(z/flat)**2)-R*(1+.02*np.sin(2*q+seed)); b=y-(y0+tilt*np.cos(q-away)+.008*np.sin(3*q+seed)); f=np.arctan2(b,a)
    swell=1+.07*np.sin(2*q+seed*2)+.05*np.sin(5*q+seed); r=np.sqrt((a/size[0])**2+(b/size[1])**2)/swell
    # Long creases that climb slowly round the neck, deep where it is pulled tight.
    t=f*1.5+q*turn+.55*np.sin(2*q+seed); pull=.55+.45*np.sin(q*1.5+seed*3); r=r+(.20*crease(t,3.2)*pull+.09*crease(t*2+1.1,2.2)*(1-pull*.5))*ramp(.35,.9,r)
    return (r-1)*min(size)*.86
def scarf(p):
    low=coil(p,.775,.030,pi*.93,.330,.95,(.088,.070),1.0,.4); top=coil(p,.850,.046,pi*1.06,.300,.96,(.080,.062),-1.0,2.1)
    d=smin(low,top,.010); return smin(d,knot(p),.012)
def knot(p):
    """Two gathered ends drawn through one tight loop."""
    x,y,z=fold(p); c=(0,.806,-.385); a=np.arctan2(z-c[2],y-c[1]); q=(x,y,z)
    loop=egg((x,y-.10*x,z),c,(.047,.066,.052))+.0070*crease(x*95+.6*np.sin(a)+.8,2.0)
    side=leaf(q,[(.020,.806,-.372,.040,.030),(.075,.812,-.366,.058,.036),(.140,.818,-.338,.066,.030),(.20,.822,-.29,.060,.022)],(.45,0,-1)); f=np.arctan2(y-c[1],x+.02); side=side+.010*crease(f*5.0+.7,2.0)*ramp(.30,.06,x)
    return smin(loop,side,.005)
RIBBON=1.20
def ribbon(p):
    x,y,z=fold(p); t=(-.335-z)/RIBBON; u=x-(.052+.049*ramp(.0,.12,t)); w=(.050+.036*ramp(.0,.16,t)+.008*ramp(.3,1,t)); near=ramp(.42,.02,t)
    # Gathered where it leaves the knot, and slowly opening.
    h=.822-.012*ramp(.10,.0,t)*1.0+.0100*near*np.cos(u*105)+.0045*np.sin(u*38+t*4)*(1-near)-.35*u*u
    end=(t-1+.42*np.abs(np.abs(u)-w)*0+.055*(1-np.abs(u)/w))*RIBBON; return smax(smax((np.abs(y-h)-.0078)*.9,np.abs(u)-w,.007),smax(end,-.02-t,.006),.006)
def bands(p): # two bright lines near the end
    x,y,z=p; t=(-.335-z)/RIBBON; q=np.minimum(np.abs(t-.885)-.0105,np.abs(t-.925)-.0045)*RIBBON; return smax(ribbon(p)-.0032,q,.003)

# --- The coat -------------------------------------------------------------------
PROFILE=np.array([(.18,.400),(.24,.384),(.30,.352),(.36,.318),(.44,.284),(.52,.262),(.58,.256),(.66,.262),(.74,.258),(.80,.236),(.90,.20)])
_t=np.linspace(.15,.95,400); _g=np.convolve(np.interp(np.r_[np.full(20,.15),_t,np.full(20,.95)],PROFILE[:,0],PROFILE[:,1]),np.hanning(41)/np.hanning(41).sum(),'same')[20:-20]
def girth(y): return np.interp(y,_t,_g).astype(F)
def hang(q): return .262+.030*np.cos(q)+.007*np.sin(3*q+1) # longer behind
def coat_side(p,ease=0.0):
    x,y,z=p; q=np.arctan2(x,z); r=np.sqrt(x*x+(z/.93)**2); g=girth(y)
    # Pleats open from the waist down: round on top, narrow between.
    t=4.5*q+.45*np.sin(2*q+.7)+.25*np.sin(3*q); open_=ramp(.585,.25,y); fall=np.abs(np.cos(t))**.85
    g=g*(1+open_*(.155*fall-.085)); g=g*(1+.018*np.sin(q*3+y*22)*ramp(.46,.56,y)*ramp(.72,.62,y))
    return (r-g)*.88+ease
def front_edge(p): # which side of the overlap a point is on
    x,y,z=p; return x-(.062+.10*ramp(.70,.30,y)*.35)
ARM=[(.215,.735,-.004,.070),(.268,.710,.004,.080),(.318,.650,.014,.081),(.368,.565,.026,.080),(.396,.500,.038,.084),(.411,.462,.046,.090)]
ELBOW=(.368,.565,.026); WRIST=(.408,.468,.044)
def sleeve(p,ease=0.0):
    q=fold(p); d=chain(q,once('arm',lambda: [tuple(r) for r in curve(ARM,14)]),.02)+ease
    # The cloth bunches inside the elbow and twists towards the cuff.
    x,y,z=q; a=np.arctan2(z-.026,x-.36); return d+.0085*crease((y+.030*np.cos(a-2.6))*46+.8*np.sin(a),2.6)*ramp(.66,.60,y)*ramp(.475,.52,y)*(.55+.45*np.cos(a-2.8))+.005*crease(y*30+a*1.0,2.4)*ramp(.74,.70,y)*ramp(.60,.65,y)
def arm_end(p,at): # a plane across the forearm
    a,b=V3(ELBOW),V3(ARM[-1][:3]); d=(b-a)/np.linalg.norm(b-a); q=fold(p); return sum((q[i]-(a[i]+(b[i]-a[i])*at))*d[i] for i in range(3))
def lapped(p):
    x,y,z=p; step=front_edge(p); lap=ramp(.0,.012,-step)*ramp(.0,.05,z)*ramp(-.24,-.10,x); return coat_side(p)-.0085*lap+.004*np.exp(-(step/.006)**2)*(z>0)
def coat(p):
    x,y,z=p; q=np.arctan2(x,z); body=lapped(p)
    # A slit behind, for running.
    body=body+.016*np.exp(-(x/.010)**2)*(z<0)*ramp(.47,.40,y)
    d=smax(body,hang(q)-y,.010); d=smax(d,-smax(coat_side(p)+.017,y-.47,.03),.005)
    arm=smax(sleeve(p),arm_end(p,1.02),.008); d=smin(d,arm,.052*ramp(.56,.70,y)+.002)
    d=smax(d,-smax(sleeve(p,.018),-arm_end(p,.72),.01),.004); return smax(d,y-.86,.01)
def inside(p): # the lining
    y=p[1]; q=np.arctan2(p[0],p[2]); return smax(np.abs(coat_side(p)+.021)-.004,smax(y-.50,hang(q)+.012-y,.003),.003)
def braid(p): # one bright line along the hem and round each cuff
    x,y,z=p; q=np.arctan2(x,z); h=hang(q)+.021; d=smax(np.abs(lapped(p)-.001)-.0065,np.abs(y-h)-.0085,.005); d=smax(d,-smax(np.abs(x)-.007,z,.0),.002)
    return np.minimum(d,smax(np.abs(sleeve(p,-.012))-.0065,np.abs(arm_end(p,.60))-.0075,.005))
def cuffs(p): return smax(smax(sleeve(p,-.0125),np.maximum(-arm_end(p,.60),arm_end(p,1.045)),.009),-smax(sleeve(p,.018),-arm_end(p,.72),.01),.004)
def belt(p):
    x,y,z=p; q=np.abs(np.arctan2(x,-z)); w=.0245; b=np.maximum(q-.62,0)*.26; return smax(np.abs(coat_side(p)-.006)-.0075,np.hypot(b,y-.535+.012*q*q)-w,.006)
def buttons(p):
    def spots():
        o=[]
        for y,r in ((.590,.019),(.505,.017),(.420,.017)): x=.024+.10*float(ramp(.70,.30,np.array(y)))*.35; o.append((x,y,float(out(coat_side,x,y)[0])+.006,r))
        for x in (-.118,.118): o.append((x,.528,float(out(coat_side,x,.528,back=True)[0])-.013,.0165))
        return o
    d=None
    for x,y,z,r in once('buttons',spots):
        n=V3((x,0,z)); n=n/np.linalg.norm(n); a=(p[0]-x)*n[0]+(p[2]-z)*n[2]; f=np.sqrt(np.maximum(0,(p[0]-x)**2+(p[1]-y)**2+(p[2]-z)**2-a*a)); e=smax(np.hypot(f/1.0,np.maximum(0,np.abs(a)-.0))-r*1.0,np.abs(a)-.0075+.0035*ramp(r*.75,r*.35,f),.004); d=e if d is None else np.minimum(d,e)
    return d
def brooch(p,part=0):
    z=once('brooch',lambda: float(out(coat_side,0,.668)[0]))+.020; q=(p[0],p[1]-.668,p[2]-z); r=np.hypot(q[0],q[1])
    if part: return np.minimum(smax(r-.034,np.abs(q[2]-.007)-.004,.003),9)
    rim=np.hypot(r-.038,q[2]-.005)-.0085; hand=np.minimum(cone(q,(0,0,.013),(0,.022,.013),.0032,.0032),cone(q,(0,0,.013),(.015,-.007,.013),.0032,.0032)); return np.minimum(np.minimum(rim,smax(r-.036,np.abs(q[2])-.006,.003)),hand)

# --- The satchel ----------------------------------------------------------------
# Letters nobody has delivered yet. It hangs on the right, a little behind.
BAG=((.262,.455,-.175),2.30)
def at_bag(p):
    c,a=BAG; x,y,z=[p[i]-c[i] for i in range(3)]; s,k=math.sin(a),math.cos(a); return x*k-z*s,y,x*s+z*k # across, up, out
def block(q,r,e): d=[np.abs(q[i])-r[i]+e for i in range(3)]; return np.sqrt(sum(np.maximum(w,0)**2 for w in d))+np.minimum(np.maximum(np.maximum(d[0],d[1]),d[2]),0)-e
def satchel(p):
    u,v,w=at_bag(p); w=w-.014-.12*v; bulge=.010*(1-(u/.095)**2)*(1-(v/.075)**2); return block((u*(1+.5*v),v,w-bulge*.5),(.088,.066,.034),.022)
def flap(p):
    u,v,w=at_bag(p); low=-.012-.030*np.sqrt(np.maximum(0,1-(u/.10)**2)); return smax(np.abs(satchel(p)-.0045)-.0045,smax(low-v,-(w+.012),.006),.005)
def clasp(p):
    u,v,w=at_bag(p); f=once('clasp',lambda: float(out(lambda k: satchel(tuple(BAG[0][i]+(k[0]*(math.cos(BAG[1]),0,-math.sin(BAG[1]))[i]+k[1]*(0,1,0)[i]+k[2]*(math.sin(BAG[1]),0,math.cos(BAG[1]))[i]) for i in range(3))),0,-.030)[0]))+.012
    return np.minimum(egg((u,v,w),(0,-.030,f),(.015,.015,.008)),1)
def belted(p): # the strap: over the left shoulder, down to the bag
    x,y,z=p; n=(x-.02)*.60+(y-.640)*.80; d=smax(np.abs(lapped(p)-.004)-.0065,np.abs(n)-.0155,.005); return smax(d,.40-y,.004)

# --- Hands and feet --------------------------------------------------------------
def glove(p):
    q=fold(p); d=egg(q,(.420,.402,.058),(.068,.078,.078)); a=[]
    for z,l in ((.012,.0),(.054,.010),(.096,.003)): d=smin(d,chain(q,[(.436,.372,z*.86+.012,.036),(.440,.322-l,z*.94+.008,.034),(.412,.296-l,z*.96+.008,.031),(.386,.312-l,z*.96+.008,.027)],.012),.015)
    d=smin(d,chain(q,[(.404,.408,.112,.031),(.384,.372,.138,.029),(.372,.334,.140,.025)],.012),.020)
    x,y,z=q; return d+.0035*np.exp(-((y-.386)/.006)**2)*ramp(.40,.44,x)
def gauntlet(p): # its turned edge
    a,b=V3(ELBOW),V3(ARM[-1][:3]); d=(b-a)/np.linalg.norm(b-a); c=b+d*.004; q=fold(p); t=sum((q[i]-c[i])*d[i] for i in range(3)); r=np.sqrt(np.maximum(0,sum((q[i]-c[i])**2 for i in range(3))-t*t)); return np.hypot((r-.060)*.9,t-.004)-.021
def trouser(p): return chain(fold(p),[(.155,.24,.0,.074),(.155,.36,.0,.082),(.120,.50,.0,.100)],.02)
def boot(p):
    x,y,z=fold(p); x=x-.155; q=(x,y,z); d=chain(q,[(0,.10,-.012,.080),(0,.20,-.006,.080),(0,.31,.0,.088)],.03); toe=pill((x*(1-.10*ramp(.0,.15,z)),y,z),(0,.066,.090),(.098,.070,.112),2.3); heel=pill(q,(0,.066,-.020),(.082,.070,.084),2.3)
    d=smin(smin(toe,heel,.05),d,.055); a=np.arctan2(x,z+.01); d=d+.0075*crease((y-.03*np.cos(a))*40+.4,2.6)*ramp(.115,.15,y)*ramp(.265,.225,y)*(.6+.4*np.cos(a))
    d=d+.004*np.exp(-((z-.100-.30*(x*x))/.0048)**2)*ramp(.03,.05,y); return smax(d,smax(.020-y,y-.34,.0),.006)
def sole(p):
    x,y,z=fold(p); x=x-.155; w=.098-.016*ramp(.06,-.06,z)+.0*z; l=np.where(z>.03,(z-.03)/.182,(z-.03)/-.150); r=(np.abs(x/w/1.07)**2.4+np.abs(l)**2.4)**(1/2.4); d=smax((r-1)*.09,np.abs(y-.018)-.018,.009); return smax(d,-smax(np.abs(z+.010)-.018,y-.010,.004),.004)
def turnover(p): # the soft folded top of a boot
    x,y,z=fold(p); x=x-.155; r=np.hypot(x,z); a=np.arctan2(x,z); return np.hypot((r-.092-.002*np.sin(a*5))/.021,(y-.302+.010*np.cos(a))/.036)*.021-.021
def strap(p):
    x,y,z=fold(p); q=(x,y,z); d=smax(boot(p)-.0085,np.abs((y-.128)-.42*(z-.06))-.0135,.005); return smax(d,.02-z,.004)
def buckle(p):
    x,y,z=fold(p); q=(x,y,z); c=once('buckle',lambda: float(out(lambda k: boot((k[0],k[1],k[2])),.155,.135)[0])); n=V3((0,.62,.78)); u=V3((0,.78,-.62)); a=x-.155; b=(y-.135)*u[1]+(z-c)*u[2]; h=(y-.135)*n[1]+(z-c)*n[2]-.010
    r=np.maximum(np.abs(a)-.013,0); s=np.maximum(np.abs(b)-.011,0); return np.hypot(np.hypot(r,s)-.007,h)-.0048

# --- Joints --------------------------------------------------------------------
SHOULDER=(.262,.712,.004)
EARJOINT={'spirit':((.200,1.390,-.035),(.335,1.655,-.074)),'dally':((.200,1.465,-.030),(.548,1.440,-.012))}
def joints():
    b={'Body':(None,(0,0,0),.7),'Head':('Body',(0,1.168,0),.34)}
    for label,x,z in [('Left',-.22,0),('Right',.22,0),('Front',0,.21),('Back',0,-.21)]: b['Hem'+label]=('Body',(x,.513,z),.223)
    for s,k in ((-1,'Left'),(1,'Right')):
        at=lambda q: (s*q[0],q[1],q[2]); a,t=EARJOINT[person]
        b['Ear'+k]=('Head',at(a),.3); b['Arm'+k]=('Body',at(SHOULDER),.2); b['Ear'+k+'Tip']=('Ear'+k,at(t),.23); b['Arm'+k+'Elbow']=('Arm'+k,at(ELBOW),.117); b['Arm'+k+'Wrist']=('Arm'+k+'Elbow',at(WRIST),.075)
        b['Leg'+k]=(None,(s*.155,.366,0),.135); b['Leg'+k+'Knee']=('Leg'+k,(s*.155,.231,0),.116); b['Leg'+k+'Ankle']=('Leg'+k+'Knee',(s*.155,.115,0),.103); prior='Body'
        for i in range(7): b['Ribbon'+k+str(i)]=(prior,(s*.101,.825,-.32-.173*i),.114); prior='Ribbon'+k+str(i)
    return b
def sided(p,w):
    """The same share for the joint on whichever side a point is."""
    left=p[0]<0; o={}
    for k,v in w.items():
        if '*' in k: o[k.replace('*','Left')]=np.where(left,v,0); o[k.replace('*','Right')]=np.where(left,0,v)
        else: o[k]=v
    return o
def one(name): return lambda p: {name:np.ones_like(p[0])}
def w_hood(p):
    e,u,_,_=ear(p,full=True); a=ramp(.05,.36,u)*ramp(.09,.0,e); t=ramp(.40,.74,u)*a; return sided(p,{'Head':1-a,'Ear*':a-t,'Ear*Tip':t})
def w_coat(p,on=None):
    # Below the shoulder a sleeve and the skirt may touch, but never pull at each other.
    x,y,z=p; q=np.arctan2(x,z); h=ramp(.57,.27,y); a=coat_side(p)-sleeve(p); b=.002+.028*ramp(.60,.70,y)
    if on is None: on=ramp(-b,.0,a)
    on=on*ramp(.20,.25,np.abs(x))
    f=fold(p); A,B,C=V3(SHOULDER),V3(ELBOW),V3(WRIST); up=sum((f[i]-A[i])*(B-A)[i] for i in range(3))/float((B-A)@(B-A)); low=sum((f[i]-B[i])*(C-B)[i] for i in range(3))/float((C-B)@(C-B))
    arm=on*ramp(-.18,.42,up); e=arm*ramp(-.42,.40,low); w=e*.30*ramp(.55,1.1,low); s=h*np.sin(q)**2*(1-arm); k=h*np.cos(q)**2*(1-arm)
    return {**sided(p,{'Arm*':arm-e,'Arm*Elbow':e-w,'Arm*Wrist':w}),'Body':1-arm-s-k,'HemRight':np.where(x>0,s,0),'HemLeft':np.where(x>0,0,s),'HemFront':np.where(z>0,k,0),'HemBack':np.where(z>0,0,k)}
def w_leg(p):
    y=p[1]; a=ramp(.175,.105,y); l=ramp(.205,.285,y); return sided(p,{'Leg*':l,'Leg*Knee':1-l-a,'Leg*Ankle':a})
def w_ribbon(p):
    t=np.clip((-.32-p[2])/.173-.5,0,6); o={'Body':ramp(-.365,-.335,p[2])}; keep=1-o['Body']; r={}
    for i in range(7): r['Ribbon*'+str(i)]=np.maximum(0,1-np.abs(t-i))*keep
    return {**o,**sided(p,r)}
def w_cuff(p): return w_coat(p,np.ones_like(p[0]))
def w_braid(p): return w_coat(p,(p[1]>.36).astype(F))
def w_strap(p): return w_coat(p,np.zeros_like(p[0]))
def w_trouser(p): b=ramp(.36,.44,p[1]); return {k:v*(1-b) for k,v in w_leg(p).items()}|{'Body':b}
def w_bag(p): n=np.ones_like(p[0]); return {'Body':n*.72,'HemRight':n*.14,'HemBack':n*.14}

BOX_HOOD={'spirit':((-.53,.70,-.52),(.53,2.0,.50)),'dally':((-.78,.70,-.52),(.78,1.72,.50))}
def pieces():
    h=BOX_HOOD[person]; c=((-.52,.17,-.42),(.52,.90,.42))
    return [
     Piece('hood','BellIvory',hood,h,.0045,8000,weigh=w_hood,detail=sewing,hide=lambda p: glass(p)<-.03),
     Piece('ears','BellScarf',None,None,weigh=w_hood,made=lining),
     Piece('piping','BellGold',None,None,weigh=one('Head'),made=lambda: cord(edge(-.014,.006,120),.0095)),
     Piece('seal','BellScarf',seal,((-.15,1.05,-.50),(.15,1.35,-.25)),.0022,1400,hide=lambda p: hood(p,True)<-.003,weigh=one('Head')),
     Piece('glass','BellMask',glass,((-.42,.75,-.05),(.42,1.48,.42)),.008,2200,weigh=one('Head')),
     Piece('scarf','BellScarf',scarf,((-.46,.64,-.50),(.46,.98,.44)),.004,6500,hide=lambda p: np.minimum(hood(p,True)+.02,np.where(p[1]<.80,coat_side(p)+.03,1))<0,weigh=one('Body')),
     Piece('ribbons','BellScarf',ribbon,((-.24,.76,-1.56),(.24,.88,-.32)),.004,3600,hide=lambda p: p[2]>-.33,weigh=w_ribbon),
     Piece('bands','BellGold',bands,((-.24,.78,-1.50),(.24,.86,-1.35)),.0025,900,weigh=w_ribbon),
     Piece('coat','BellCoat',coat,c,.004,8500,hide=lambda p: (coat_side(p)<-.012)&(p[1]<.60)&(sleeve(p)>.0)|(p[1]>.80),weigh=w_coat),
     Piece('lining','BellLining',inside,c,.0035,2500,hide=lambda p: coat_side(p)>-.0205,weigh=w_coat),
     Piece('braid','BellGold',braid,c,.003,3000,hide=lambda p: np.minimum(lapped(p)+.0025,sleeve(p,-.012)+.0025)<0,weigh=w_braid),
     Piece('cuffs','BellSleeve',cuffs,c,.0035,2200,hide=lambda p: (sleeve(p)<-.004)&(arm_end(p,.85)<0),weigh=w_cuff),
     Piece('belt','BellSleeve',belt,((-.26,.45,-.36),(.26,.62,-.05)),.003,900,hide=lambda p: coat_side(p)<-.001,weigh=w_coat),
     Piece('buttons','BellGold',buttons,((-.16,.38,-.36),(.16,.63,.40)),.0022,1200,hide=lambda p: coat_side(p)<-.004,weigh=w_coat),
     Piece('brooch','BellGold',brooch,((-.06,.60,.15),(.06,.73,.36)),.0018,1200,hide=lambda p: coat_side(p)<-.004,weigh=one('Body')),
     Piece('dial','BellStitch',lambda p: brooch(p,1),((-.06,.60,.15),(.06,.73,.36)),.002,300,weigh=one('Body')),
     Piece('gloves','BellBoot',glove,((-.51,.22,-.06),(.51,.52,.20)),.0032,3600,hide=lambda p: (sleeve(p)<-.012)&(arm_end(p,1.0)<0),weigh=lambda p: sided(p,{'Arm*Wrist':np.ones_like(p[0])})),
     Piece('gauntlets','BellShadow',gauntlet,((-.52,.38,-.06),(.52,.53,.16)),.0035,1300,weigh=lambda p: sided(p,{'Arm*Wrist':.7+0*p[0],'Arm*Elbow':.3+0*p[0]})),
     Piece('trousers','BellLining',trouser,((-.27,.15,-.13),(.27,.52,.13)),.006,700,hide=lambda p: (boot(p)<-.012)|(p[1]>.47),weigh=w_trouser),
     Piece('boots','BellBoot',boot,((-.29,.0,-.16),(.29,.38,.24)),.0036,3800,hide=lambda p: p[1]>.325,weigh=w_leg),
     Piece('soles','BellLining',sole,((-.29,-.01,-.16),(.29,.06,.24)),.0036,1500,hide=lambda p: boot(p)<-.010,weigh=w_leg),
     Piece('turnovers','BellShadow',turnover,((-.29,.24,-.13),(.29,.36,.13)),.0036,1400,hide=lambda p: boot(p)<-.008,weigh=w_leg),
     Piece('straps','BellShadow',strap,((-.29,.05,.0),(.29,.22,.24)),.003,1200,hide=lambda p: boot(p)<-.001,weigh=w_leg),
     Piece('buckles','BellGold',buckle,((-.20,.08,.05),(.20,.19,.24)),.002,900,weigh=w_leg)]+([] if person=='dally' else [
     Piece('satchel','BellShadow',satchel,((.10,.34,-.34),(.42,.56,.0)),.0035,1000,hide=lambda p: coat_side(p)<-.01,weigh=w_bag),
     Piece('flap','BellShadow',flap,((.10,.34,-.34),(.42,.56,.0)),.003,1200,hide=lambda p: satchel(p)<-.002,weigh=w_bag),
     Piece('clasp','BellGold',clasp,((.10,.38,-.34),(.42,.48,.0)),.002,300,weigh=w_bag),
     Piece('strap','BellShadow',belted,((-.32,.38,-.32),(.32,.86,.32)),.003,1800,hide=lambda p: lapped(p)<-.001,weigh=w_strap)])
LOOKS={'BellIvory':(.62,0,.5,0),'BellGold':(.28,1,0,0),'BellMask':(.12,0,0,1),'BellScarf':(.8,0,.8,0),'BellCoat':(.75,0,.6,0),'BellSleeve':(.75,0,.6,0),'BellBoot':(.42,0,.1,.2),'BellShadow':(.5,0,.2,.1),'BellStitch':(.5,.2,0,0),'BellLining':(.7,0,.2,0),'BellPlum':(.8,0,.6,0)}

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
        views=[(.0,.06),(.65,.10),(1.57,.04),(2.6,.12),(pi,.10)]
        if len(sys.argv)>6 and sys.argv[6]=='near': views=[(.0,.05,1.18,1.25),(.7,.12,1.18,1.25),(.35,.05,.52,1.15),(2.7,.12,1.05,1.3),(pi,.08,.55,1.15)]
        shoot(path,views)
    if do=='build': finish(pieces(),joints(),path,PALETTE[person],LOOKS,float(sys.argv[4]) if len(sys.argv)>4 else 1.0)
    if do=='wings': wings(path)
