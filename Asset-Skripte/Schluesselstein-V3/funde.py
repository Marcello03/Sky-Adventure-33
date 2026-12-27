"""Blender background generator. Outputs next to this file."""
import bpy as b
from pathlib import Path
from mathutils import Vector
from math import pi
out=Path(__file__).resolve().parent
b.ops.wm.read_factory_settings(use_empty=True)
s=b.context.scene
def paint(name,rgb,e=0):
    mat=b.data.materials.new(name)
    mat.use_nodes=True
    p=mat.node_tree.nodes.get('Principled BSDF').inputs
    p['Base Color'].default_value=(*rgb,1)
    p['Emission Color'].default_value=(*rgb,1)
    p['Emission Strength'].default_value=e
    return mat
rock=paint('Schiefer',(.079,.113,.184))
band=paint('Lagen',(.098,.14,.21))
dark=paint('Fassung',(.042,.062,.11))
lime=paint('Rune',(.29,.98,.036),.76)
green=paint('Kern',(.011,.83,.052),.74)
mint=paint('Licht',(.11,1,.14),.94)
def box(x,y,z,w,d,h,m,r=.008):
    b.ops.mesh.primitive_cube_add(size=1,location=(x,y,z))
    a=b.context.object
    a.dimensions=(w,d,h)
    b.ops.object.transform_apply(location=False,rotation=False,scale=True)
    a.data.materials.append(m)
    v=a.modifiers.new('Fase','BEVEL')
    v.width=min(r,min(w,d,h)*.44)
    v.segments=3
    v.harden_normals=True
    a.modifiers.new('Normal','WEIGHTED_NORMAL')
    b.ops.object.convert(target='MESH')
def pair():
    for k in [-1,1]:
        box(k*.296,0,0,.306,.261,.28,rock,.016)
        box(k*.139,0,0,.09,.292,.306,dark,.012)
        box(k*.207,0,0,.033,.27,.289,green)
        for j in [-1,1]:

            pts=[(.205,-.056),(.357,-.056),(.357,.051),(.276,.051),(.276,.006)]
            for (x,z),(u,v) in zip(pts,pts[1:]):
                box(k*(x+u)/2,j*.133,k*(z+v)/2,abs(x-u)+.029,.007,abs(z-v)+.029,lime)
            box(k*.207,j*.136,0,.031,.005,.27,lime)
            box(k*.207,0,j*.145,.031,.27,.005,lime)
    box(0,0,0,.202,.25,.266,green,.009)
    for z in [-.081,.021,.095]:
        box(0,0,z,.184,.255,.015,mint)
def render(name,pos,span):
    objs=[a for a in s.objects if a.type=='MESH']
    b.ops.object.select_all(action='DESELECT')
    for a in objs:a.select_set(True)
    b.context.view_layer.objects.active=objs[0]
    b.ops.object.join()
    a=b.context.object
    b.ops.object.origin_set(type='ORIGIN_CURSOR')
    a.name=name
    b.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_format='GLB',use_selection=True,export_animations=False)
    # Freeze one luminous phase for the small inventory silhouettes.
    for slot in a.material_slots:
        src=slot.material
        mat=slot.material=src.copy()
        nodes=mat.node_tree.nodes
        link=mat.node_tree.links.new
        shader=nodes.get('Principled BSDF')
        wave=nodes.new("ShaderNodeTexWave")
        wave.bands_direction='DIAGONAL' if src in (green,lime,mint) else 'Z'
        wave.inputs['Scale'].default_value=1.65 if src in (green,lime,mint) else (1.4 if name=='green_fragment' else 2.6)
        wave.inputs['Distortion'].default_value=1.55
        wave.inputs['Detail'].default_value=1.
        ramp=nodes.new('ShaderNodeValToRGB')
        c=shader.inputs['Base Color'].default_value
        colors=[tuple(v*f for v in c[:3])+(1,) for f in (.835,1.055)]
        if src in (green,lime,mint):
            colors=[(.013,.49,.026,1),(.66,1,.119,1)] if src==lime else [(.001,.36,.027,1),(.132,1,.133,1)]
            link(ramp.outputs[0],shader.inputs['Emission Color'])
        for i in range(2):ramp.color_ramp.elements[i].color=colors[i]
        link(wave.outputs['Fac'],ramp.inputs[0])
        link(ramp.outputs[0],shader.inputs['Base Color'])
    cam.location=pos
    cam.rotation_euler=(-Vector(pos)).to_track_quat('-Z','Y').to_euler()
    cam.data.ortho_scale=span
    s.render.filepath=str(out/(name+'.png'))
    b.ops.render.render(write_still=True)
    b.data.objects.remove(a,do_unlink=True)
b.ops.object.camera_add()
cam=s.camera=b.context.object
cam.data.type='ORTHO'
s.render.engine='CYCLES'
s.cycles.samples=12
s.render.film_transparent=True
s.render.resolution_x=s.render.resolution_y=384
s.render.resolution_percentage=100
s.view_settings.view_transform='Standard'
s.world=b.data.worlds.new('Sky')
s.world.color=(.63,.68,.79)
for xyz,power in [((-2,-4,5),480),((2,1,3),320)]:
    b.ops.object.light_add(type='AREA',location=xyz)
    a=b.context.object
    a.rotation_euler=(-Vector(xyz)).to_track_quat('-Z','Y').to_euler()
    a.data.energy=power
    a.data.size=3
# Soft ivory silhouette for small inventory slots (Blender 5).
tree=s.compositing_node_group=b.data.node_groups.new("Umriss","CompositorNodeTree")
tree.interface.new_socket(name="Image",in_out="OUTPUT",socket_type="NodeSocketColor")
node=tree.nodes.new
link=tree.links.new
layers=node("CompositorNodeRLayers")
expand=node("CompositorNodeDilateErode")
expand.inputs["Size"].default_value=6
link(layers.outputs["Alpha"],expand.inputs[0])
base=node("CompositorNodeSetAlpha")
base.inputs[0].default_value=(1,.98,.89,1)
link(expand.outputs[0],base.inputs[1])
over=node("CompositorNodeAlphaOver")
print(list(over.inputs.keys()))
link(base.outputs[0],over.inputs["Background"])
link(layers.outputs[0],over.inputs["Foreground"])
link(over.outputs[0],node("NodeGroupOutput").inputs[0])
pair()
render('green_fragment',(3,-7,2.6),1.02)
box(0,0,0,.51,.51,.51,green,.05)
for k in [-1,1]:
    box(0,0,k*.213,.61,.35,.198,rock,.028)
    box(k*.212,0,0,.19,.61,.34,rock,.024)
    box(0,k*.22,0,.197,.188,.505,dark,.02)
    box(-k*.052,k*.319,0,.032,.013,.47,lime)
    for x,z,w,h in [(.002,.075,.112,.031),(.056,.021,.032,.136),(.03,-.031,.075,.031)]:
        box(k*x,k*.319,z,w,.013,h,lime)
    box(0,-k*.052,k*.315,.032,.346,.013,lime)
    box(k*.31,0,0,.014,.035,.328,lime)
    for x,y,w,d in [(.054,0,.24,.032),(.16,.055,.032,.14),(.118,.11,.11,.032),(.08,.084,.032,.073)]:
        box(k*x,y,k*.315,w,d,.013,lime)
render('green_key',(4,-6,5),1.02)
