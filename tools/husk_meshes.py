"""Pivotted mask, carapace and wing parts for the Bellwake husks.
Run in Blender 5.3 object mode with an absolute GLB output_path.
The design axes here are +Y up, +Z muzzle and +X port.
"""
import bpy
from math import sin, cos, tau, pi

def sculpt(name,profile,sections=16,lobes=0,pleat=0,angle=0,lean=0,smooth=True):
    pts=[]
    polygons=[]
    for j,(h,w,d,x,z) in enumerate(profile):
        for i in range(sections):
            a=tau*i/sections+angle
            scallop=1+pleat*cos(a*lobes)
            y=h+lean*cos(a)*w
            pts.append((x+cos(a)*w*scallop,-z-sin(a)*d*scallop,y))
            if j:
                p=(j-1)*sections+i
                q=(j-1)*sections+(i+1)%sections
                polygons.append((p,p+sections,q+sections,q))
    polygons.append(tuple(range(sections)))
    polygons.append(tuple(reversed(range(len(pts)-sections,len(pts)))))
    mesh=bpy.data.meshes.new(name)
    meshes.append(mesh)
    mesh.from_pydata(pts,[],polygons)
    if mesh.validate(): raise RuntimeError(name)
    for poly in mesh.polygons:
        poly.use_smooth=smooth and len(poly.vertices)==4
    mesh.update()
    obj=bpy.data.objects.new(name,mesh)
    objects.append(obj)
    bpy.context.scene.collection.objects.link(obj)
    obj.select_set(True)
    print(name,len(mesh.vertices),len(mesh.polygons))

def build():
    # The eye area projects forward under the swept forehead.
    sculpt('HuskMask',[
        (-.54,.14,.21,0,-.015),(-.49,.32,.34,0,0),(-.26,.55,.46,0,.06),
        (.046,.635,.58,0,.0),(.26,.614,.49,0,-.045),(.473,.47,.4,0,-.138),
        (.535,.21,.18,0,-.19)],24)
    sculpt('HuskBrow',[
        (-.065,.048,.053,0,0),(.02,.194,.087,0,0),(.093,.221,.098,.013,-.02),
        (.161,.084,.064,.112,-.127),(.256,.013,.022,.249,-.264)],10,lean=.45)
    sculpt('HuskBeak',[
        (-.25,.016,.015,0,.17),(-.13,.093,.052,0,.112),(.067,.154,.135,0,.029),
        (.17,.055,.051,0,-.028)],6,angle=pi/2,smooth=False)
    sculpt('HuskClaw',[
        (-.5,.031,.023,-.146,.147),(-.35,.127,.127,-.03,.19),(-.135,.154,.154,.011,.119),
        (.142,.145,.14,0,-.015),(.47,.072,.071,-.14,-.163)],9)
    sculpt('HuskPlume',[
        (0,.035,.02,0,0),(.21,.127,.039,.012,-.014),(.54,.184,.065,.055,-.071),
        (.82,.128,.031,.162,-.152),(1.0,.007,.006,.29,-.275)],8,angle=pi/4,lean=-.18)
    sculpt('HuskPlate',[
        (-.62,.052,.033,-.19,-.067),(-.48,.197,.078,-.102,.018),(-.16,.347,.115,-.02,.108),
        (.205,.388,.149,.04,.106),(.415,.297,.127,.127,-.008),(.594,.093,.047,.284,-.124)
        ],12,lean=.19)
    sculpt('HuskShell',[
        (-.42,.263,.3,0,-.143),(-.36,.634,.557,0,-.169),(-.19,.861,.64,0,-.143),
        (.12,.866,.671,0,-.159),(.38,.693,.534,0,-.242),(.595,.427,.355,0,-.322),
        (.736,.186,.107,0,-.436)],32,8,.042,pi/8)
    sculpt('HuskRim',[
        (-.066,.848,.666,0,-.151),(-.03,.89,.71,0,-.151),(.056,.892,.72,0,-.151),
        (.078,.836,.655,0,-.151)],32,8,.041,pi/8)
    sculpt('HuskEar',[
        (-.22,.091,.09,0,.01),(.03,.142,.133,0,.02),(.19,.092,.093,.09,.043),
        (.444,.049,.048,.19,-.021),(.61,.01,.008,.145,-.12)],10)
    sculpt('HuskCowl',[
        (-.05,.738,.692,0,0),(.041,.763,.72,0,.041),(.101,.623,.6,0,.048),
        (.23,.534,.51,0,.03),(.495,.283,.32,.051,-.17),(.61,.147,.106,.127,-.33),
        (.655,.062,.052,.209,-.42)],30,10,.036)
    sculpt('KeeperCrown',[
        (-.06,.461,.46,0,0),(.09,.483,.482,0,0),(.209,.403,.402,0,0),
        (.334,.34,.34,0,0),(.421,.424,.424,0,0),(.492,.438,.438,0,0)],32,8,.044)
    sculpt('KeeperDrum',[
        (-.45,.58,.581,0,0),(-.379,.628,.629,0,0),(-.267,.515,.512,0,0),
        (-.195,.46,.46,0,0),(.084,.461,.46,0,0),(.317,.524,.52,0,0),
        (.43,.517,.518,0,0)],30,10,.049)

context=bpy.context
if context.mode!='OBJECT': raise RuntimeError('Object mode is required')
original=list(context.selected_objects)
active=context.view_layer.objects.active
objects,meshes=[],[]
try:
    for item in original: item.select_set(False)
    build()
    context.view_layer.objects.active=objects[0]
    context.view_layer.update()
    print(bpy.ops.export_scene.gltf(filepath=output_path,use_selection=True,export_skins=False,
        export_animations=False,export_yup=True))
finally:
    for item in objects: bpy.data.objects.remove(item,do_unlink=True)
    for mesh in meshes: bpy.data.meshes.remove(mesh)
    for item in original: item.select_set(True)
    context.view_layer.objects.active=active
