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
loft('flicker',[(0,.025,.018,0),(.09,.119,.062,0),(.19,.13,.077,.04),(.32,.07,.051,.092),(.42,.044,.031,.08),(.54,.004,.004,.014)])
loft('tidefin',[(0,.014,.015,0),(.09,.061,.039,.004),(.25,.119,.056,.061),(.39,.145,.049,.16),(.49,.103,.032,.31),(.52,.012,.005,.44)])
loft('roseleaf',[(0,.014,.01,0),(.13,.132,.03,.013),(.24,.148,.042,.061),(.4,.086,.034,.106),(.52,.005,.004,.101)])
loft('quill',[(0,.009,.01,0),(.13,.065,.028,0),(.29,.092,.039,.05),(.38,.075,.03,.098),(.407,.046,.021,.12),(.428,.076,.025,.138),(.56,.049,.016,.24),(.65,.003,.003,.33)])
