"""Bake a shared colour atlas and orient the grain along each local plank."""
from pathlib import Path
import bpy
import numpy as np
from numpy import sin, exp, abs, clip

out = Path(__file__).parent
bpy.ops.wm.open_mainfile(filepath=str(out/'Windwerft_02.blend'))
palette = dict(Zeder='ad5431', Kernholz='d87a39', Splint='eaa95c', Nuss='683437',
               Messing='fdb947', Bronze='c67435', Eisen='365064', Lack='167886')
width, height = 512, 256
atlas = np.ones((height*2,width*4,4), dtype=np.float32)
y,x = np.mgrid[0:height,0:width]
u = clip((x-10)/(width-21),0,1)
v = clip((y-10)/(height-21),0,1)
edge = np.minimum(np.minimum(u,1-u)*2,np.minimum(v,1-v))
rng = np.random.default_rng(137)
for slot,(name,rgb) in enumerate(palette.items()):
    base = np.array(list(bytes.fromhex(rgb)))
    if slot<4:
        dx,dy = (u-.31-.09*slot)*5, (v-.48)*2
        knot = dx*dx+dy*dy
        flow = v+.035*sin(10*u+slot+v*5)+.019*sin(19*u+12*v)
        flow -= .41*dy*exp(-knot*4)
        wave = flow*44+sin(flow*14+u*4)
        value = 1+.06*sin(wave)+.045*sin(flow*20)+.04*v
        value -= .20*exp(-knot*28)+.19*exp(-((knot-.079)/.014)**2)
        value -= .18*(sin(wave)>.93)*clip(.6+sin(15*u+v*42),0,1)
        value += .115*(sin(wave+.53)>.95)
        value += .18*exp(-edge*32)-.12*exp(-((edge-.065)/.04)**2)
    else:
        t=u+.23*v
        value=.84+.14*v+.08*sin(12*t)+.19*exp(-((t-.42)/.085)**2)
        value+=.31*exp(-edge*25)-.10*exp(-((edge-.085)/.04)**2)
        value+=.095*((t>.68)&(t<.74))
    for _ in range(18):
        a,c=rng.random(2)
        h=(u-a)/rng.uniform(.008,.064)
        k=(v-c+h*(.006 if slot<4 else .043))/.006
        value += rng.choice([-.2,.19]) * clip(2-2*(h*h+k*k),0,1)
    col = value[:,:,None]*base
    col[:,:,2]+=np.maximum(0,1-value)*23
    if slot in (4,5):
        col[:,:,2]+=np.maximum(0,value-1)*195
    i,j=slot//4*height,slot%4*width
    atlas[i:i+height,j:j+width,:3]=clip(col/255,0,1)
img=bpy.data.images.new('Windwerft',width*4,height*2,alpha=False)
img.pixels.foreach_set(atlas.ravel())
img.update()
img.filepath_raw=str(out/'Windwerft.png')
img.file_format='PNG'
img.save()
img.pack()
for name in palette:
    mat=bpy.data.materials[name]
    nodes=mat.node_tree.nodes
    bs=nodes.get('Principled BSDF')
    tex=nodes.new('ShaderNodeTexImage')
    tex.image=img
    tex.location=(-560,250)
    mat.node_tree.links.new(tex.outputs['Color'],bs.inputs['Base Color'])
    bs.inputs['Roughness'].default_value=.34 if name in ('Messing','Bronze') else .71
for index,ob in enumerate(bpy.context.scene.objects):
    name=ob.active_material.name
    if name not in palette: continue
    slot=list(palette).index(name)
    mesh=ob.data
    uv=mesh.uv_layers.active.data
    for poly in mesh.polygons:
        axis=max(range(3),key=lambda a:abs(poly.normal[a]))
        a,c=sorted([k for k in range(3) if k!=axis],key=lambda k:-ob.dimensions[k])
        for loop in poly.loop_indices:
            p=mesh.vertices[mesh.loops[loop].vertex_index].co
            s=.5+p[a]/ob.dimensions[a]
            t=.5+p[c]/ob.dimensions[c]
            if index%2: s=1-s
            if index%3: t=1-t
            uv[loop].uv=((slot%4+.02+.96*s)/4,(slot//4+.04+.92*t)/2)
bpy.ops.wm.save_as_mainfile(filepath=str(out/'Windwerft_03.blend'))
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.convert(target='MESH')
bpy.ops.object.join()
bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
bpy.ops.export_scene.gltf(filepath=str(out/'Windwerft_03.glb'),export_apply=True)
