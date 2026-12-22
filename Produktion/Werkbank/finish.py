"""Detail pass for Windwerft. Run in Blender with factory settings."""
from pathlib import Path
import bpy as b
out=Path(__file__).parent
b.ops.wm.open_mainfile(filepath=str(out/"Windwerft.blend"))
def box(name,p,size,material,angle=0):
    b.ops.mesh.primitive_cube_add(size=1,location=p)
    ob=b.context.object
    ob.name=name
    ob.scale=size
    b.ops.object.transform_apply(location=False,rotation=False,scale=True)
    ob.rotation_euler=angle if isinstance(angle,tuple) else (0,0,angle)
    ob.data.materials.append(b.data.materials[material])
    mod=ob.modifiers.new("Fase","BEVEL")
    mod.width=min(.006,min(size)*.23)
    mod.segments=2
for ob in list(b.context.scene.objects):
    if ob.name.split('.')[0] in ['Linie','Meissel','Klinge','Ring','Halter','Faser']:
        b.data.objects.remove(ob,do_unlink=True)
glass=b.data.materials['Messing'].copy()
glass.name='Honigglas'
bs=glass.node_tree.nodes.get('Principled BSDF')
bs.inputs['Emission Color'].default_value=(1,.34,.035,1)
bs.inputs['Emission Strength'].default_value=2.2
x,y=-.342,.125
box('Laterne',(x,y,.815),(.113,.113,.156),'Honigglas')
for i in [-1,1]:
    for j in [-1,1]:
        box('Strebe',(x+i*.061,y+j*.061,.815),(.016,.016,.168),'Eisen')
    box('Bügel',(x+i*.04,y,.965),(.014,.018,.065),'Bronze')
box('Griff',(x,y,.994),(.09,.018,.015),'Messing')
for z,w,h,m in [(.89,.16,.024,'Messing'),(.91,.135,.025,'Eisen'),(.932,.092,.024,'Bronze')]:
    box('Haube',(x,y,z),(w,w,h),m)
for i,xx in enumerate([-.14,0,.123,.26]):
    box('Schaft',(xx,.222,.817),(.033,.038,.226),'Splint')
    box('Leder',(xx,.222,.758),(.043,.048,.083),'Nuss')
    box('Bund',(xx,.222,.788),(.048,.052,.014),'Messing')
    w=[.134,.064,.04,.09][i]
    box('Kopf',(xx,.222,.906),(w,.057,.06),'Eisen')
    box('Schliff',(xx,.22,.934),(w+.004,.059,.014),'Messing')
box('Leiste',(.055,.185,.823),(.51,.035,.034),'Bronze')
for xx in [-.18,.29]:
    box('Niet',(xx,.164,.823),(.021,.012,.021),'Messing',(0,.785,0))
# Compass rose and pencil
for k in range(4):
    box('Rose',(0,-.094,.674),(.2 if k%2==0 else .128,.009,.003),'Lack',k*.785-.1)
box('Mitte',(0,-.094,.677),(.048,.048,.005),'Bronze',.685)
for xx in [-.19,.19]:
    box('Falz',(xx,-.095-xx*.1,.674),(.008,.265,.002),'Bronze',-.1)
box('Stift',(.293,-.138,.679),(.027,.26,.032),'Nuss',-.15)
box('Hülse',(.31,-.025,.68),(.029,.04,.034),'Messing',-.15)
for i in range(3):
    box('Fuge',(0,.262,.715+i*.099),(.71,.01,.009),'Eisen')
# Keep the source editable, merge static geometry for export.
b.ops.wm.save_as_mainfile(filepath=str(out/'Windwerft_02.blend'))
b.ops.object.select_all(action='SELECT')
b.ops.object.convert(target='MESH')
b.ops.object.join()
b.ops.object.transform_apply(location=True,rotation=True,scale=True)
b.ops.export_scene.gltf(filepath=str(out/'Windwerft_02.glb'),export_apply=True)
