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

