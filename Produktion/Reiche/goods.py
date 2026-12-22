"""Sonnenriff. Local Z is up, origin at the palm. Export separate game meshes."""
import bpy as b
from pathlib import Path
from math import pi
out=Path(__file__).parent
b.ops.wm.read_factory_settings(use_empty=True)
def mat(name,hexcode,metal=0,glow=0):
    m=b.data.materials.new(name)
    c=tuple((v/255)**2.2 for v in bytes.fromhex(hexcode))+(1,)
    m.diffuse_color=c
    m.use_nodes=True
    p=m.node_tree.nodes.get("Principled BSDF")
    p.inputs['Base Color'].default_value=c
    p.inputs['Metallic'].default_value=metal
    p.inputs['Roughness'].default_value=.57
    if glow:
        p.inputs['Emission Color'].default_value=c
        p.inputs['Emission Strength'].default_value=glow
    return m
wood=mat('Walnuss','773921')
wrap=mat('Leder','a85c32')
dark=mat('Brüniert','20243b',.13)
brass=mat('Messing','e59c39',.18)
pale=mat('Flachs','edc074')
jade=mat('Seeglas','1ddfc2',0,.38)
slate=mat('Schiefer','59546a')
flint=mat('Feuerstein','aa9994')
iron=mat('Eisen','496789',.18)
silver=mat('Schliff','a9cdd5',.16)
storm=mat('Sturmstahl','333875',.14)
sky=mat('Aether','4fb9d8',.08)
def slab(points,depth,m,y=0,r=.003):
    # Front and back plates of the forged profile
    n=len(points)
    if sum(x*v-z*u for (x,z),(u,v) in zip(points,points[1:]+points[:1]))<0:points=points[::-1]
    verts=[(x,y+s*depth/2,z) for s in [-1,1] for x,z in points]
    faces=[tuple(range(n)),tuple(reversed(range(n,2*n)))]
    for i in range(n):
        j=(i+1)%n
        faces.append((i,n+i,n+j,j))
    data=b.data.meshes.new(m.name)
    data.from_pydata(verts,[],faces)
    data.materials.append(m)
    ob=b.data.objects.new(m.name,data)
    b.context.collection.objects.link(ob)
    mod=ob.modifiers.new('Fase','BEVEL')
    mod.width=r
    mod.segments=1
    return ob
def band(z,w,h,m,x=0,tilt=0):
    return slab([(x-w,z-h-tilt),(x+w,z-h+tilt),(x+w,z+h+tilt),(x-w,z+h-tilt)],2*w,m,r=.004)
def crest(z,d):
    for scale,m in [(1.0,trim),(.75,dark),(.49,gem)]:
        w=.047*scale
        slab([(0,z+w),(w,z),(0,z-w),(-w,z)],d,m)
        d+=.008
def export(key):
    b.ops.object.select_all(action='SELECT')
    b.context.view_layer.objects.active=next(iter(b.context.scene.objects))
    b.ops.object.convert(target='MESH')
    b.ops.object.join()
    ob=b.context.object
    ob.name=key
    b.ops.export_scene.gltf(filepath=str(out/(key+'.glb')),export_apply=True)
    models.append(ob.data.copy())
    b.data.objects.remove(ob,do_unlink=True)
models=[]
trim,gem=brass,jade
def plate(w,h,z,d,m,y=0,x=0):
    a=min(w,h)*.36
    slab([(x+u,z+v) for u,v in [(-w+a,h),(w-a,h),(w,h-a),(w,-h+a),(w-a,-h),(-w+a,-h),(-w,-h+a),(-w,h-a)]],d,m,y,.009)
def seal(z,y,s):
    for i,m in enumerate([brass,dark,jade]):
        r=s*(1-.26*i)
        slab([(0,z+r),(r,z),(0,z-r),(-r,z)],.027,m,y-.02*i,.005)
mint=mat('Geist','88fff2',0,.65)
rust=mat('Rost','c96531')
rose=mat('Kupferlicht','ffd290',.06)
def shard(x,z,y,r,h,bend,m,shine):
    p=[(x-r,z),(x-r*.72,z+.64*h),(x+bend,z+h),(x+r,z+h*.42),(x+r*.76,z)]
    slab(p,r*1.42,m,y,.007)
    slab([p[1],p[2],(x+.1*r,z+.32*h),(x-.5*r,z+.16*h)],r*.22,shine,y-.712*r,.003)
shard(0,-.159,0,.125,.339,.101,slate,silver)
slab([(-.112,-.111),(.036,-.099),(.119,-.008),(.085,-.151),(-.064,-.15)],.017,iron,-.09)
export('sharp')
shard(-.092,-.144,0,.074,.249,-.077,iron,jade)
shard(.078,-.147,.015,.065,.216,.086,sky,mint)
shard(-.008,-.144,-.054,.081,.331,.024,jade,mint)
seal(-.082,-.113,.048)
export('fragment')
plate(.172,.089,-.064,.174,slate)
for x,z,h,w in [(-.101,-.079,.166,-.048),(.006,-.082,.245,-.014),(.096,-.076,.172,.051)]:
    shard(x,z,-.069,.067,h,w,rust,rose)
for j in range(3):plate(.036,.031,-.102+j*.012,.044,iron,-.127,-.09+.089*j)
export('ore')
plate(.21,.077,0,.175,iron)
plate(.189,.022,.041,.181,silver)
for x in [-.153,.153]:plate(.018,.085,0,.199,dark,x=x)
seal(0,-.098,.054)
export('ingot')
for i,data in enumerate(models):
    obj=b.data.objects.new(data.name,data)
    b.context.collection.objects.link(obj)
    obj.location=((i%4)*1.12,0,-(i//4)*1.02)
b.ops.wm.save_as_mainfile(filepath=str(out/'Fundstuecke.blend'))
