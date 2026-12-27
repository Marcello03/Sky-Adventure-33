"""Blender background generator. Outputs next to this file."""
import bpy as b
from pathlib import Path
from mathutils import Vector
from math import pi
out=Path(__file__).resolve().parent
b.ops.wm.read_factory_settings(use_empty=True)
s=b.context.scene
import numpy as np
# A seamless sheet of layered mineral facets, in linear colour.
rng=np.random.default_rng(331)
y,x=np.mgrid[:512,:512]/512
value=np.ones_like(x)
for i in range(125):
    u,v=rng.random(2)
    w,h=rng.uniform(.018,.068,2)
    d=np.maximum(abs((x-u+.5)%1-.5)-w,abs((y-v+.5)%1-.5)-h)
    value+=rng.uniform(-.149,.148)*np.clip(.5-d*110,0,1)
    value+=.037*np.exp(-((d+.004)*164)**2)*(y<v)
sheet=b.data.images.new('Hammerschlag',width=512,height=512,alpha=False)
sheet.colorspace_settings.name='Non-Color'
rgba=np.ones((512,512,4),dtype=np.float32)
rgba[:,:,:3]=np.clip(value,.67,1.35)[:,:,None]*[.215,.251,.325]
sheet.pixels.foreach_set(rgba.ravel())
sheet.pack()
metal=b.data.materials.new('Inseleisen')
metal.use_nodes=True
tree=metal.node_tree
p=tree.nodes.get('Principled BSDF').inputs
p['Metallic'].default_value=.23
p['Roughness'].default_value=.39
tex=tree.nodes.new('ShaderNodeTexImage')
tex.image=sheet
tree.links.new(tex.outputs[0],p['Base Color'])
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
    uv=a.data.uv_layers.active.data
    offset=rng.random(2)
    for f in a.data.polygons:
        axis=max(range(3),key=lambda i:abs(f.normal[i]))
        for j in f.loop_indices:
            co=a.data.vertices[a.data.loops[j].vertex_index].co
            uv[j].uv=(co[(axis+1)%3]*1.32+offset[0],co[(axis+2)%3]*1.32+offset[1])
    a.rotation_euler.z=angle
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
# Stepped silhouette with a high transverse piece and two offset feet.
for x,y,z,w,d,h,angle,r in [
    (-.113,-.055,-.055,.30,.36,.30,-.038,.031),
    (.125,-.113,-.099,.232,.324,.285,.065,.028),
    (.195,.116,-.045,.198,.203,.258,-.085,.025),
    (-.033,.119,-.008,.36,.182,.287,.025,.031),
    (-.054,.018,.151,.252,.459,.171,-.063,.024)]:
    box(x,y,z,w,d,h,metal,r)
render('ore',(4.8,-7,4.1),.856)
