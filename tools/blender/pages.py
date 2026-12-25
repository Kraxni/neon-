"""Sets for the storybook plates of the big moments. Blender builds the set and
says who stands where; tools/pages.gd puts the game's own figures on it and
takes the picture:

    python3 pages.py name folder                     name.glb and name.json
    godot --path . -s tools/pages.gd -- folder name   art/story/page_name.webp
"""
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
CAST=[]; LIGHTS=[]
def act(who,p,yaw=0,k=1,mood='',pose='',roll=0,head=(0,0,0),lips='',flame=None):
    """Somebody for tools/pages.gd to put on the set: the figures are the game's own."""
    CAST.append(dict(who=who,p=p,yaw=yaw,k=k,mood=mood,pose=pose,roll=roll,head=head,lips=lips,**({} if flame is None else {'flame':flame})))
def light(p,color,energy,reach=6): LIGHTS.append(dict(p=p,color=color,energy=energy,reach=reach))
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

def clock():
    # The hand that has been missing all along is the one you fight with.
    dial(-1.2,3.4,2.6,'c9b0c4'); s=Sketch(); s.ball((0,2.6,-.80),.46); solid(lambda m:m.add('root',s,gilt()))
    bring('arms',(-.12,2.52,-.80),0,2.05,['WpnFire'],roll=2.20)
    s=Sketch(); s.box((.42,3.02,-1.02),(.16,1.5,.06),(0,0,-.80)); solid(lambda m:m.add('root',s,'4a2444',bevel=.02,kind='gloss'))
    act('hero',(-2.42,.30,-.30),1.30,1.10,'angry','reach',head=(-.10,0,0)); act('wick',(1.55,1.15,.95),-.95,1.0,'scared','reach',lips='round',flame='soft')
    floor('4a3a72'); s=Sketch(); s.lathe([(0,-.4),(.95,-.4),(1.0,.22),(.94,.30),(0,.30)],(-2.42,0,-.30),seg=56); solid(lambda m:m.add('root',s,'6a4a8a',kind='stone'))
    dots(3,60,((-6,6),(0,6),(-1,3)),.045,'ffe9a8'); dots(21,34,((-2.7,-1.1),(.9,2.3),(-.9,.3)),.035,'ffb04a')
    light((-1.75,1.35,.35),'ffb25a',3.2,3.4); light((1.6,1.6,1.9),'ffb45a',1.5,3.2); light((-5,5,5),'8f9cff',1.4,14)
    return dict(eye=(.2,1.7,10.4),at=(-.15,2.30,-.6),lens=42,sky=('0e0a28','4b2f78'),sun=('a9a4ff',.75,(5,7,6)))
def back():
    # It fits. Morning comes in round the edge of the clock.
    dial(-1.2,3.6,2.7,'fff0d8'); bring('arms',(0,2.7,-.80),0,1.75,['WpnFire'])
    s=Sketch(); s.box((.012,3.3,-1.0),(.2,1.3,.06)); s.ball((0,2.7,-.80),.42); solid(lambda m:m.add('root',s,gilt()))
    act('hero',(-.62,0,1.7),2.80,1.15,'soft','',head=(-.20,0,0)); act('wick',(.72,.55,1.75),3.75,1.0,'soft','')
    floor('d9a08a'); dots(4,80,((-6,6),(0,6),(-1,3)),.045,'fff3c0'); light((0,5,3.5),'ffd8a0',2.0,10); light((-4,3,4),'ff9f80',1.2,9)
    return dict(eye=(0,1.5,10.2),at=(0,2.75,-.8),lens=40,sky=('5f6cd0','ffb070'),sun=('ffd9a0',1.35,(-6,6,3)))
def keep():
    # One minute, held very tightly, with the rest of the week going by outside.
    act('hero',(0,0,0),.22,1.12,'soft','hold',head=(-.22,0,.05)); act('wick',(.17,.14,.88),.18,.50,'sad','still',lips='sad',flame='soft')
    floor('2a2658',7); bring('props',(-1.9,0,-1.3),.6,1,['SeatDye'],tint='6f7ac8'); bring('props',(-1.9,0,-1.3),.6,1,['SeatLegs']); bring('props',(1.9,0,-1.6),-.4,1,['LampPost']); bring('props',(1.9,1.52,-1.6),0,1,['Glass'])
    random.seed(9); s=Sketch()
    for i in range(46): s.box((random.uniform(-5,5),random.uniform(.03,5.5),random.uniform(-4,-.6)),(.32,.42,.012),(random.uniform(-3,3),random.uniform(-3,3),random.uniform(-3,3)))
    solid(lambda m:m.add('root',s,lambda p,n:mix('8fa0dc','f4f0ff',.5+.5*n.y),kind='paper'))
    s=Sketch(); s.lathe([(0,0),(1.7,0),(1.7,.05),(0,.05)],(0,3.7,-6),(pi/2,0,0),60); solid(lambda m:m.add('root',s,'c8d4ff',glow=.8,ao=0))
    light((.3,1.0,1.9),'ffa94e',1.9,3.0); light((-3,5,-1),'8ea2ff',2.0,9); return dict(eye=(.95,1.35,6.0),at=(0,1.12,0),lens=50,sky=('0d0d2c','3a3a86'),sun=('9aa6ff',.5,(-4,7,3)))
def gold():
    # Nobody has to be finished. Everybody stays for supper.
    island((0,0,0),6.5,'c98f6a','8a5a78')
    act('morning',(1.85,0.5399999999999999,-1.5),-.12,.92,'happy','cheer',lips='grin'); act('vesper',(-1.55,0.5399999999999999,-1.6),.18,.92,'happy','heart',lips='grin')
    act('bombazine',(-3.35,0.51,-.5),.42,.92,'happy','cheer',lips='grin'); act('nettle',(3.05,0.52,.35),-.40,1.0,'proud','hips',lips='grin'); act('tock',(-1.75,0.5499999999999999,1.0),.32,.9,'happy','',lips='open'); act('almanac',(4.35,0.47,-1.5),-.42,.88,'soft','clasp')
    act('hero',(.62,0.58,1.15),-.12,1.0,'happy','cheer',head=(-.05,0,0)); act('wick',(-.40,1.62,1.35),.10,.95,'happy','cheer',lips='grin')
    bring('props',(0,.5,-3.6),0,1.05,['Tower']); bring('props',(0,4.8,-3.6),.3,1.05,['TowerHead'])
    for i in range(9): a=-1.25+.31*i; c=['ff8f8f','ffd06b','7fd4c0','a99cff'][i%4]; bring('props',(7*sin(a),-.0,-6.2*cos(a)+1),-a,1.0,['Pole']); bring('props',(7*sin(a),0,-6.2*cos(a)+1),-a,1.0,['FlagDye'],tint=c)
    dots(5,130,((-7,7),(1.5,7),(-5,2)),.075,'ffe08a'); dots(6,60,((-7,7),(1.5,7),(-5,2)),.075,'ff9aa8',.7)
    light((-.4,2.9,2.6),'ffc060',.5,4); light((0,6,-6),'ffb070',1.2,12); return dict(eye=(0,2.75,11.4),at=(0,2.45,-.6),lens=46,sky=('5a62d0','ff9f70'),sun=('ffe6c8',.95,(6,6,7)))
def week():
    # Six days and a hole in the week.
    names=[('kettle','ffb7a0'),('gap',''),('c','ffe272'),('d','8fa6e8'),('e','a07af0'),('f','7cc79a'),('g','ff9fb4')]; land=['f0b0a0','','d8c456','6f86c8','7a5fc0','6cb98c','e889a4']
    for i,(n,c) in enumerate(names):
        a=-1.2+.4*i; p=(6.6*sin(a),.35*sin(i*2.1),2.4-4.6*cos(a)*1.05)
        if n=='gap':
            s=Sketch(); [s.ball((p[0]+1.0*cos(tau*k/22),p[1]+.05+.0*k,p[2]+1.0*sin(tau*k/22)),.075,seg=12) for k in range(22)]; solid(lambda m:m.add('root',s,'fff1b8',glow=1,ao=0)); continue
        island(p,1.08,land[i]); q=(p[0],p[1]+.1,p[2]-.1); bring('props',q,-a*.8,.42,['Door']); bring('props',q,-a*.8,.42,['DoorDye'],tint=c); bring('props',q,-a*.8,.42,['DoorKnob'])
    dots(8,70,((-8,8),(-1,6),(-6,0)),.05,'fff0c0'); island((0,-2.0,4.2),2.0,'c98a72'); act('hero',(-.18,-1.8,4.4),pi+.35,.95,'','',head=(-.12,0,0)); act('wick',(.95,-1.05,4.3),pi+.9,.8,'soft','point')
    light((0,5,7),'fff0dc',1.6,12); return dict(eye=(0,1.5,13.6),at=(0,.35,-1),lens=36,sky=('3b3fa0','ff9f88'),sun=('fff0d8',1.1,(-5,8,6)))
def falling():
    # Eleven fifty-nine, going the wrong way.
    act('wick',(.55,.42,.2),-.25,1.45,'scared','cheer',roll=.50,lips='round',flame='')
    s=Sketch(); [s.tube([(-.50+dx*(1-i/15)-.13*i-.004*i*i+.10*sin(i*.9+ph),2.0+dy+.30*i,-.55-.30*i,w*sin(pi*min(1,.18+.82*i/14))**.8*(1-i/17)+.004) for i in range(15)],16) for dx,dy,w,ph in((0,0,.34,0),(-.34,.25,.18,1.6),(.36,.1,.16,3.1))]; solid(lambda m:m.add('root',s,lambda p,n: mix('ffb84a','c0305a',max(0,min(1,(p.y-2.3)/2.6))),glow=.75,ao=0))
    dial(-9,5.2,3.4,'3d3478'); random.seed(3); s=Sketch()
    for i in range(38): s.box((random.uniform(-6,6),random.uniform(-3,7),random.uniform(-6,-.6)),(.4,.52,.014),tuple(random.uniform(-3,3) for _ in range(3)))
    solid(lambda m:m.add('root',s,lambda p,n:mix('7a86d0','f6eeff',.5+.5*n.y),kind='paper')); dots(11,140,((-9,9),(-4,9),(-8,-2)),.06,'dfe4ff')
    for p,r in(((-3.6,-2.6,-3),1.5),((3.8,-3.2,-5),2.0),((-6.5,.2,-7),1.3)): island(p,r,'54549c','3a3270')
    light((-.6,3.0,1.0),'ffae55',1.6,5); light((-5,5,-3),'8fa0ff',2.0,12); return dict(eye=(-.6,.7,6.8),at=(0,1.75,-1),lens=36,sky=('0c0a2a','40347e'),sun=('a88cff',.8,(4,3,8)))
if __name__=='__main__':
    import json
    name,out=sys.argv[1:3]; reset(); o=globals()[name](); o.update(cast=CAST,lights=LIGHTS)
    for x in bpy.data.objects: x.select_set(True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(out,name+'.glb'),export_format='GLB',use_selection=True,export_yup=True,export_materials='NONE',export_vertex_color='ACTIVE',export_all_vertex_colors=False,export_texcoords=True,export_animations=False)
    json.dump(o,open(os.path.join(out,name+'.json'),'w'))
