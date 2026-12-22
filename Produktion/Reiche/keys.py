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
for i,(name,c,g) in enumerate([('grove','356552','a1ef51'),('dune','bf5628','ffc74b'),('ice','405bc7','64fafa'),('wild','147453','32ffc0')]):
    core=mat(name,c,.14)
    gem=mat(name+'Heart',g,0,.48)
    trim=brass if i%2 else silver
    for r,m in [(.18,dark),(.16,trim),(.135,core),(.094,gem)]:
        slab([(0,r*1.32),(r,.0),(0,-r*1.32),(-r,0)],.28-r,m)
    for sign in [-1,1]:
        slab([(x*sign,z) for x,z in [(.1,.084),(.17,.16),(.215,.146),(.2,-.028),(.108,-.15),(.152,.01)]],.09,trim)
        band(.01,.023,.028,gem,sign*.177)
    export(name+'_key')
    plate(.223,.08,0,.163,core)
    for j in [-1,1]:plate(.022,.089,0,.178,trim,x=j*.139)
    seal(0,-.087,.07)
    export(name+'_bar')
    band(-.028,.027,.148,dark)
    for j in range(4):band(-.126+j*.047,.032,.012,core,tilt=.008)
    band(-.174,.044,.018,trim)
    for sign in [-1,1]:
        pts=[(0,.084),(.064,.1),(.049,.328),(.084,.46),(.0,.588)]
        if i==1:pts=[(0,.084),(.069,.143),(.034,.323),(.105,.461),(.0,.533)]
        if i==2:pts=[(0,.084),(.043,.13),(.043,.366),(.066,.464),(0,.642)]
        if i==3:pts=[(0,.084),(.06,.117),(.092,.318),(.084,.41),(.0,.61)]
        slab([(x*sign,z) for x,z in pts],.042,silver)
        slab([(x*sign*.79,z*.95) for x,z in pts],.047,core)
        slab([(x*sign,z) for x,z in [(0,.144),(.014,.234),(.0,.474)]],.05,gem)
        slab([(x*sign,z) for x,z in [(0,.053),(.125,.09),(.16,.174+i*.012),(.081,.137),(0,.123)]],.08,trim)
    seal(.10,-.044,.058)
    export(name+'_blade')
    plate(.313,.18,.0,.464,core)
    for j in range(3):
        z=.078-j*.087
        slab([(-.279,z+.04),(.0,z),(.279,z+.04),(.222,z-.023),(0,z-.091),(-.222,z-.023)],.034,core if j!=1 else dark,-.257+j*.009)
    for sign in [-1,1]:
        plate(.134,.095,.094,.367,core,x=sign*.353)
        plate(.14,.031,.081,.386,trim,x=sign*.353)
        for j in range(i+1):
            plate(.018,.034,.132,.399,gem,x=sign*(.298+j*.044))
        slab([(x*sign,z) for x,z in [(0,.057),(.258,.202),(.223,.128),(0,-.053)]],.037,trim,-.288)
    seal(.024,-.312,.079)
    export(name+'_vest')
for i,data in enumerate(models):
    obj=b.data.objects.new(data.name,data)
    b.context.collection.objects.link(obj)
    obj.location=((i%4)*1.12,0,-(i//4)*1.02)
b.ops.wm.save_as_mainfile(filepath=str(out/'Reiche.blend'))
