"""Run in Blender and capture each OBJ between BEGIN and END in art/.
Construct meshes in Z-up space without changing the open scene.
"""
import bpy
from math import sin, cos, tau


def loft(name, rows, coat=False):
    verts, faces = [], []
    count = 48 if coat else 16
    for j,(z,rx,ry,sweep) in enumerate(rows):
        for i in range(count):
            a = tau*i/count
            hem = max(0,1-(z-.2)/.4) if coat else 0
            r = 1+.05*hem*cos(8*a)
            verts.append((rx*r*cos(a),ry*r*sin(a)+sweep,
                          z-hem*(.052*cos(8*a)+.055*sin(a))))
            if j:
                v = (j-1)*count+i
                w = (j-1)*count+(i+1)%count
                faces.append((v,w,w+count,v+count))
    faces.append(tuple(reversed(range(count))))
    faces.append(tuple(range(len(verts)-count,len(verts))))
    mesh = bpy.data.meshes.new(name)
    try:
        mesh.from_pydata(verts,[],faces)
        mesh.validate()
        mesh.update()
        for poly in mesh.polygons:
            poly.use_smooth = len(poly.vertices)==4
        lines = ['o '+name]
        for v in mesh.vertices:
            x,y,z = v.co
            lines.append(f'v {x:.6f} {z:.6f} {-y:.6f}')
        lines.append('s 1')
        for p in mesh.polygons:
            lines.append('f '+' '.join(str(i+1) for i in p.vertices))
        print('BEGIN'+name+'\n'+'\n'.join(lines)+'\nEND')
    finally:
        bpy.data.meshes.remove(mesh)

loft('bellcoat',[(.25,.414,.37,.035),(.305,.39,.36,.029),(.46,.316,.302,.01),
                 (.60,.311,.286,0),(.735,.356,.307,0),(.813,.259,.238,0)],True)
loft('sunear',[(-.03,.078,.069,0),(.1,.137,.12,0),(.22,.157,.115,.008),
               (.36,.135,.10,.037),(.5,.084,.077,.1),(.60,.043,.042,.18),
               (.685,.006,.006,.246)])
# What an element grows behind the shoulders. Round tips, few turns: these stand
# next to the face, so they must never look like claws.
def petal(name,rows,steps=5):
    fine=[]
    for a in range(len(rows)-1):
        p=[rows[max(0,min(len(rows)-1,a+k))] for k in (-1,0,1,2)]
        for n in range(steps):
            t=n/steps
            fine.append(tuple(max(.002 if c in (1,2) else -9,.5*((2*q[1])+(q[2]-q[0])*t+(2*q[0]-5*q[1]+4*q[2]-q[3])*t*t+(3*q[1]-q[0]-3*q[2]+q[3])*t**3)) for c,q in enumerate(zip(*p))))
    loft(name,fine+[rows[-1]])
petal('flicker',[(0,.03,.03,0),(.05,.085,.065,0),(.17,.130,.092,.02),(.30,.108,.076,.055),(.41,.066,.050,.070),(.475,.036,.028,.062),(.50,.004,.004,.055)])
petal('tidefin',[(0,.03,.02,0),(.06,.072,.044,.004),(.20,.118,.056,.045),(.34,.132,.052,.12),(.44,.106,.044,.19),(.50,.055,.026,.235),(.515,.004,.004,.25)])
petal('roseleaf',[(0,.02,.015,0),(.06,.085,.034,.005),(.18,.140,.046,.035),(.32,.122,.042,.075),(.42,.076,.032,.098),(.475,.036,.018,.105),(.49,.004,.004,.105)])
petal('quill',[(0,.018,.016,0),(.10,.060,.032,0),(.26,.092,.042,.04),(.42,.084,.036,.115),(.53,.054,.026,.18),(.585,.026,.014,.215),(.60,.003,.003,.225)])
