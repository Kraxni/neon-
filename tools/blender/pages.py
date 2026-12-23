"""Storybook plates for the big moments: python pages.py name out_folder [samples]"""
import os, sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from forge import *
ART=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../art/story')
INKY='1c1836'
def empty(p=(0,0,0),yaw=0,k=1,roll=0,pitch=0):
    e=bpy.data.objects.new('hold',None); bpy.context.scene.collection.objects.link(e); e.rotation_mode='YXZ'
    e.matrix_world=TO@Matrix.Translation(p)@Euler((pitch,yaw,roll),'YXZ').to_matrix().to_4x4()@Matrix.Diagonal((k,k,k,1))@TO.inverted(); return e
def bring(file,p=(0,0,0),yaw=0,k=1,only=None,mouth='mouth_rest',pose={},tint=None,roll=0,pitch=0,mood=0):
    was=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(ART,file+'.glb')); new=[o for o in bpy.data.objects if o not in was]; hold=empty(p,yaw,k,roll,pitch)
    for o in new:
        n=o.name.split('.')[0]
        if only and n not in only: o.hide_render=True; bpy.data.objects.remove(o); continue
        if n.startswith('mouth_') and n!=mouth: o.hide_render=True
        if o.parent is None:
            if only: o.matrix_world=Matrix.Identity(4)
            o.parent=hold
        if n in pose: o.rotation_mode='YXZ'; a,b,c=pose[n]; o.matrix_basis=o.matrix_basis@(TO@Euler((a,b,c),'YXZ').to_matrix().to_4x4()@TO.inverted())
        if mood and n in('brow_l','brow_r'): o.matrix_basis=o.matrix_basis@(TO@Euler((0,0,mood*(1 if n[-1]=='l' else -1)),'YXZ').to_matrix().to_4x4()@TO.inverted())
        if o.type=='MESH':
            o.data.materials.clear()
            if tint and n.endswith('Dye'):
                a=o.data.color_attributes['Color']; d=np.empty(len(a.data)*4,dtype=np.float32); a.data.foreach_get('color',d); t=rgb(tint)
                for i in range(3): d[i::4]*=t[i]
                a.data.foreach_set('color',d)
    return hold
def hero(p,yaw=0,k=1,arms=(0,0),head=(0,0,0),scarf='ff8a3c',glow='fff3c8'):
    # The bell-hooded spirit, sculpted for stills.
    m=Model('hero%d'%len(bpy.data.objects)); b=m.pivot; b('body','root',(0,.5,0)); b('head','body',(0,1.12,0)); b('arm_r','body',(-.27,1.0,.02)); b('arm_l','body',(.27,1.0,.02))
    s=Sketch(); s.lathe([(0,.12),(.44,.1),(.47,.2),(.37,.55),(.27,.9),(.2,1.1),(0,1.14)],seg=40,wave=lambda a,y:1+.03*sin(a*7)*(y<.4)); m.add('body',s,lambda p,n: mix('1f2a55','3c5190',.5+.5*n.y),kind='cloth')
    s=Sketch(); s.torus((0,.17,0),.455,.028); [s.ball((0,.42+.16*i,.40-.075*i),.07) for i in range(4)]; m.add('body',s,gilt())
    for x in(-.16,.16): s=Sketch(); s.ball((x,.07,.06),(.2,.16,.3)); m.add('body',s,'1a1c38',kind='gloss')
    cream=lambda p,n: mix('c9b9c9','fff4e2',max(0,min(1,.6+.5*n.y)))
    s=Sketch(); s.ball((0,1.5,0),(.98,.86,.92)); 
    for x in(-1,1): s.limb([(x*.3,1.75,-.02,.15),(x*.42,2.0,-.04,.09),(x*.5,2.2,-.08,.025)],14)
    m.add('head',s,cream,fuse=.03,smooth=4,tris=5200)
    s=Sketch(); s.ball((0,1.44,.2),(.72,.56,.66)); m.add('head',s,'120f26')
    for x in(-.14,.14): s=Sketch(); s.ball((x,1.46,.51),(.1,.17,.05)); m.add('head',s,glow,glow=.95)
    for x in(-1,1): s=Sketch(); s.ball((x*.39,1.96,.045),(.1,.3,.06),(0,0,-x*.32)); m.add('head',s,'f0a78e',kind='cloth')
    s=Sketch(); s.torus((0,1.46,.35),.31,.022,(pi/2,0,0),44,8,(1,.8)); m.add('head',s,gilt())
    s=Sketch(); s.torus((0,1.1,0),.27,.09); m.add('body',s,scarf,kind='cloth')
    for x in(-1,1): s=Sketch(); s.tube([(x*(.1+.03*i),1.08-.02*i+.05*sin(i*.9),-.26-.13*i,.06-.003*i) for i in range(9)],8); m.add('body',s,scarf,kind='cloth')
    for k_,x in(('arm_r',-1),('arm_l',1)): s=Sketch(); s.limb([(x*.27,1.0,.02,.09),(x*.4,.78,.1,.085),(x*.42,.62,.2,.09)],12); m.add(k_,s,lambda p,n: mix('26346a','4a62a8',.5+.5*n.y),fuse=.03,smooth=2,tris=700,kind='cloth'); s=Sketch(); s.ball((x*.42,.57,.24),.2); m.add(k_,s,'fff4e2')
    m.bake(18,.5)
    q=lambda n,r: setattr(m.pivots[n][0],'matrix_basis',m.pivots[n][0].matrix_basis@(TO@Euler(r,'YXZ').to_matrix().to_4x4()@TO.inverted()))
    q('arm_r',arms[0] if arms[0] else (0,0,0)); q('arm_l',arms[1] if arms[1] else (0,0,0)); q('head',head)
    m.root.parent=empty(p,yaw,k); return m
def solid(fn,bake=True):
    m=Model('solid%d'%len(bpy.data.objects)); fn(m); 
    m.bake(14,.6); return m
def dots(seed,n,box,r,color,g=1):
    random.seed(seed); s=Sketch()
    for i in range(n): k=random.uniform(.4,1)*r; s.ball(tuple(random.uniform(a,b) for a,b in box),k,seg=8)
    solid(lambda m:m.add('root',s,color,glow=g,ao=0))
def floor(color,r=9,y=0): 
    s=Sketch(); s.lathe([(0,y-.5),(r,y-.5),(r,y),(0,y)],seg=64); solid(lambda m:m.add('root',s,color,kind='stone'))
def dial(z,R,y,paper='fff0d0',ring=True):
    def f(m):
        s=Sketch(); s.lathe([(0,0),(R,0),(R,.08),(0,.08)],(0,y,z),(pi/2,0,0),96); m.add('root',s,lambda p,n: mix(paper,'e3b98a',max(0,min(1,(Vector((p.x,p.y-y)).length/R)**3*.8))),kind='paper')
        s=Sketch(); s.torus((0,y,z+.08),R*1.02,R*.055,(pi/2,0,0),96,14); s.torus((0,y,z+.08),R*.7,R*.008,(pi/2,0,0),96,8); m.add('root',s,gilt())
        s=Sketch()
        for i in range(60): a=tau*i/60; l=R*(.13 if i%15==0 else .09 if i%5==0 else .03); s.box((sin(a)*R*.86,y+cos(a)*R*.86,z+.1),(R*(.03 if i%5==0 else .008),l,.04),(0,0,-a))
        m.add('root',s,'4a2444',kind='gloss')
    solid(f)
def island(p,r,top='7cc79a',rock='7a5f92'):
    s=Sketch(); s.lathe([(0,-1.5),(.25,-1.2),(.6,-.6),(.92,-.18),(1,0),(.9,.07),(0,.1)],p,(0,p[0],0),26,wave=lambda a,y:1+.09*sin(a*3+p[0])+.05*sin(a*7)); bmesh.ops.transform(s.bm,matrix=TO@Matrix.Translation(p)@Matrix.Diagonal((r,r,r,1))@Matrix.Translation(-Vector(p))@TO.inverted(),verts=s.bm.verts[:])
    solid(lambda m:m.add('root',s,lambda q,n: top if n.y>.55 else mix(rock,'3a2c5a',max(0,min(1,(p[1]-q.y)/r/1.3))),kind='stone'))
def sun(e=3.2,c='fff0d8',at=(-5,8,6)): lamp('SUN',at,e,c,.12,(0,0,0))

def clock():
    # The hand that has been missing all along is the one you fight with.
    dial(-1.2,3.4,2.6); bring('arms',(0,2.6,-.85),0,1.05,['WpnFire'],roll=.1,pitch=0)
    s=Sketch(); s.box((-.55,2.28,-.98),(1.5,.2,.06),(0,0,.53)); s.ball((0,2.6,-.9),.42); solid(lambda m:m.add('root',s,'4a2444',bevel=.02,kind='gloss'))
    hero((-1.7,0,1.5),2.55,1.0,((-1.9,0,-.2),(0,0,0)),(-.25,0,0)); bring('wick',(1.35,.75,1.7),-2.5,.8,mood=-.3)
    floor('4a3a72'); dots(3,60,((-6,6),(0,6),(-1,3)),.05,'ffe9a8'); lamp('AREA',(0,2.6,2.6),190,'ffd9a0',2,(0,2.6,-1)); lamp('AREA',(5,5,3),240,'9fb0ff',3,(0,1,0)); lamp('POINT',(1.35,1.6,2.0),70,'ffb45a',.4)
    return dict(eye=(.6,1.5,10.6),at=(0,2.75,-.6),lens=40,sky=('0e0a28','4b2f78'),fstop=2.2)
def back():
    # It fits. Morning comes in round the edge of the clock.
    dial(-1.2,3.6,2.7,'fff7e2'); bring('arms',(0,2.7,-.85),0,1.2,['WpnFire'])
    s=Sketch(); s.box((.012,3.3,-.98),(.2,1.3,.06)); s.ball((0,2.7,-.85),.42); solid(lambda m:m.add('root',s,gilt()))
    hero((-.75,0,1.7),2.95,1.0,((-2.6,0,-.1),(-2.6,0,.1)),(-.3,0,0),glow='fff3c8'); bring('wick',(.65,.62,1.8),3.3,.75,pose={'arm_l':(0,0,1.2),'arm_r':(0,0,-1.2)})
    floor('d9a08a'); dots(4,80,((-6,6),(0,6),(-1,3)),.045,'fff3c0'); lamp('AREA',(0,4,-5),1300,'ffd08a',5,(0,1,2)); lamp('AREA',(0,3,5),160,'ffe2c0',3,(0,2,-1)); sun(1.5,'ffd9a0',(-6,5,-4))
    return dict(eye=(0,1.4,10.8),at=(0,2.95,-.8),lens=40,sky=('5f6cd0','ffb070'),fstop=2.4)
def keep():
    # One minute, held very tightly, with the rest of the week going by outside.
    hero((0,0,0),.25,1.0,((-.75,.5,0),(-.75,-.5,0)),(.2,0,.08)); bring('wick',(.12,.2,.66),.1,.5,mood=.45,mouth='mouth_sad')
    floor('2a2658',7); bring('props',(-1.9,0,-1.3),.6,1,['SeatDye'],tint='6f7ac8'); bring('props',(-1.9,0,-1.3),.6,1,['SeatLegs']); bring('props',(1.9,0,-1.6),-.4,1,['LampPost']); bring('props',(1.9,1.52,-1.6),0,1,['Glass'])
    random.seed(9); s=Sketch()
    for i in range(46): s.box((random.uniform(-5,5),random.uniform(.03,5.5),random.uniform(-4,1.6)),(.32,.42,.012),(random.uniform(-3,3),random.uniform(-3,3),random.uniform(-3,3)))
    solid(lambda m:m.add('root',s,lambda p,n:mix('8fa0dc','f4f0ff',.5+.5*n.y),kind='paper'))
    s=Sketch(); s.lathe([(0,0),(1.7,0),(1.7,.05),(0,.05)],(0,3.9,-6),(pi/2,0,0),60); solid(lambda m:m.add('root',s,'c8d4ff',glow=.8,ao=0))
    lamp('POINT',(.15,1.0,1.25),95,'ffa94e',.35); lamp('AREA',(-3,5,-4),420,'8ea2ff',3,(0,1,0)); lamp('AREA',(4,3,4),60,'7a86ff',3,(0,1,0)); return dict(eye=(1.15,1.25,6.7),at=(0,1.2,0),lens=48,sky=('0d0d2c','3a3a86'),fstop=2.0)
def gold():
    # Nobody has to be finished. Everybody stays for supper.
    island((0,0,0),6.5,'e8b57a','8a5a78')
    bring('morning',(1.55,.1,-1.3),-.25,.92,mouth='mouth_grin'); bring('vesper',(-1.45,.1,-1.4),.25,.92,mouth='mouth_grin',pose={'arm_l':(-.5,0,.5)})
    bring('bombazine',(-3.35,.1,-.4),.5,.92,mouth='mouth_grin',pose={'arm_l':(0,0,1.5)}); bring('nettle',(3.0,.1,.1),-.5,1.0,mouth='mouth_grin'); bring('tock',(-1.95,.1,1.05),.45,.85,mouth='mouth_open'); bring('almanac',(4.2,.1,-1.7),-.55,.86)
    hero((.55,.1,1.0),-.15,.95,((-2.7,0,-.25),(0,0,0)),(-.1,0,0)); bring('wick',(-.35,1.35,1.15),.1,.72,mouth='mouth_grin',pose={'arm_l':(0,0,1.4),'arm_r':(0,0,-1.4)})
    bring('props',(0,.1,-3.6),0,1.05,['Tower']); bring('props',(0,4.4,-3.6),.3,1.05,['TowerHead'])
    for i in range(9): a=-1.25+.31*i; c=['ff8f8f','ffd06b','7fd4c0','a99cff'][i%4]; bring('props',(7*sin(a),-.0,-6.2*cos(a)+1),-a,1.0,['Pole']); bring('props',(7*sin(a),0,-6.2*cos(a)+1),-a,1.0,['FlagDye'],tint=c)
    dots(5,130,((-7,7),(1.5,7),(-5,2)),.09,'ffe08a'); dots(6,60,((-7,7),(1.5,7),(-5,2)),.09,'ff9aa8',.7)
    lamp('AREA',(0,5,-9),1500,'ffc078',6,(0,1,0)); lamp('AREA',(3,5,7),420,'fff0dc',5,(0,1,0)); lamp('POINT',(-.35,2.2,1.8),50,'ffc060',.4); return dict(eye=(0,2.7,11.4),at=(0,2.35,-.6),lens=46,sky=('5a62d0','ff9f70'),fstop=3.5)
def week():
    # Six days and a hole in the week.
    names=[('kettle','ffb7a0'),('gap',''),('c','ffe272'),('d','8fa6e8'),('e','a07af0'),('f','7cc79a'),('g','ff9fb4')]; land=['f0b0a0','','d8c456','6f86c8','7a5fc0','6cb98c','e889a4']
    for i,(n,c) in enumerate(names):
        a=-1.2+.4*i; p=(6.6*sin(a),.35*sin(i*2.1),2.4-4.6*cos(a)*1.05)
        if n=='gap':
            s=Sketch(); [s.ball((p[0]+1.0*cos(tau*k/22),p[1]+.05+.0*k,p[2]+1.0*sin(tau*k/22)),.075,seg=8) for k in range(22)]; solid(lambda m:m.add('root',s,'fff1b8',glow=1,ao=0)); continue
        island(p,1.08,land[i]); q=(p[0],p[1]+.1,p[2]-.1); bring('props',q,-a*.8,.42,['Door']); bring('props',q,-a*.8,.42,['DoorDye'],tint=c); bring('props',q,-a*.8,.42,['DoorKnob'])
    dots(8,70,((-8,8),(-1,6),(-6,0)),.05,'fff0c0'); island((0,-2.0,4.2),2.0,'c98a72'); hero((0,-1.8,4.4),pi+.15,.8,(None,None),(-.2,0,0))
    lamp('AREA',(0,4,6),380,'fff0dc',5,(0,0,-2)); lamp('AREA',(-6,6,-4),900,'ffb48c',4,(0,0,0)); sun(2.2); return dict(eye=(0,1.5,13.6),at=(0,.35,-1),lens=36,sky=('3b3fa0','ff9f88'),fstop=3.2)
def falling():
    # Eleven fifty-nine, going the wrong way.
    bring('wick',(.9,.75,0),-.35,1.05,mouth='mouth_open',pose={'arm_l':(0,0,1.9),'arm_r':(0,0,-1.9)},roll=.55,mood=.5)
    s=Sketch(); s.tube([(.45-.10*i,1.95+.5*i,-.3-.32*i,.16*(1-i/15)+.01) for i in range(15)],10); solid(lambda m:m.add('root',s,lambda p,n: mix('ffd070','ff5a3a',max(0,min(1,(p.y-2.6)/5))),glow=.95,ao=0))
    dial(-9,5.2,3.4,'3d3478'); random.seed(3); s=Sketch()
    for i in range(38): s.box((random.uniform(-6,6),random.uniform(-3,7),random.uniform(-6,1)),(.4,.52,.014),tuple(random.uniform(-3,3) for _ in range(3)))
    solid(lambda m:m.add('root',s,lambda p,n:mix('7a86d0','f6eeff',.5+.5*n.y),kind='paper')); dots(11,140,((-9,9),(-4,9),(-8,-2)),.06,'dfe4ff')
    for p,r in(((-3.6,-2.6,-3),1.5),((3.8,-3.2,-5),2.0),((-6.5,.2,-7),1.3)): island(p,r,'54549c','3a3270')
    lamp('POINT',(.6,2.4,1.4),260,'ffae55',.5); lamp('AREA',(-5,5,-3),700,'8fa0ff',4,(0,1,0)); lamp('AREA',(4,1,6),120,'a88cff',4,(0,1,0)); return dict(eye=(-.6,.7,6.8),at=(0,1.6,-1),lens=38,sky=('0c0a2a','40347e'),fstop=1.8)
if __name__=='__main__':
    name,out=sys.argv[1:3]; reset(); o=globals()[name](); png=os.path.join(out,'page_%s.png'%name)
    m=clay()
    for n in m.node_tree.nodes:
        if n.type=='MATH' and n.operation=='MULTIPLY': n.inputs[1].default_value=.8
    shoot(png,o['eye'],o['at'],o['lens'],(1280,720),int(sys.argv[3]) if len(sys.argv)>3 else 48,o['sky'],o['fstop'],view='Standard')
