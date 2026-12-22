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
# Winged crown
plate(.386,.13,.096,.66,iron)
plate(.315,.067,.207,.52,storm)
plate(.398,.032,.013,.69,brass)
for k in [-1,1]:
    plate(.064,.158,-.09,.48,iron,0,.341*k)
    slab([(k*x,z) for x,z in [(.28,.06),(.49,.28),(.46,.11),(.365,-.018)]],.084,brass,-.18)
    plate(.032,.054,-.11,.05,sky,-.255,k*.344)
seal(.045,-.36,.095)
export('helm')
plate(.314,.181,0,.468,iron)
for i in range(3):
    z=-.16+i*.098
    w=.246+.035*i
    slab([(-w,z+.061),(0,z+.01),(w,z+.061),(w-.019,z-.016),(0,z-.082),(-w+.019,z-.016)],.053,storm if i%2==0 else iron,-.231-.018*i)
for k in [-1,1]:
    plate(.133,.103,.109,.382,storm,0,k*.348)
    plate(.142,.029,.067,.4,brass,0,k*.348)
    slab([(k*x,z) for x,z in [(0,.095),(.244,.192),(.248,.137),(0,.013)]],.04,brass,-.274)
seal(.048,-.307,.092)
export('armor')
plate(.147,.145,0,.286,iron)
plate(.158,.044,.105,.306,brass)
for i in range(3):plate(.137,.031,-.118+.054*i,.052,storm,-.142)
seal(.033,-.174,.063)
export('guards')
plate(.173,.125,-.058,.446,storm,-.04)
plate(.164,.117,.081,.339,iron)
plate(.178,.038,.15,.37,brass)
plate(.179,.034,-.16,.453,dark,-.04)
plate(.164,.039,-.048,.128,silver,-.235)
seal(.074,-.194,.07)
export('boots')
for i,m in enumerate([dark,brass,iron,storm]):
    s=1-i*.085
    slab([(x*s,z*s) for x,z in [(-.232,.194),(0,.28),(.232,.194),(.195,-.093),(0,-.285),(-.195,-.093)]],.052,m,-.053-i*.024,.006)
seal(.03,-.173,.099)
for k in [-1,1]:
    slab([(k*x,z) for x,z in [(.044,.014),(.165,.125),(.14,.032),(.072,-.016)]],.024,sky,-.163)
export('shield')
band(.09,.027,.362,wood)
for i in range(10):band(-.202+i*.04,.032,.017,dark,tilt=.006)
for h in [-.246,.218,.322,.538]:band(h,.044,.018,brass)
plate(.218,.102,.425,.187,storm)
for k in [-1,1]:
    plate(.054,.122,.425,.233,iron,0,k*.193)
    plate(.022,.114,.425,.221,silver,0,k*.244)
    plate(.014,.107,.425,.205,brass,0,k*.128)
seal(.425,-.11,.088)
export('hammer')
for i,data in enumerate(models):
    obj=b.data.objects.new(data.name,data)
    b.context.collection.objects.link(obj)
    obj.location=((i%3)*1.24,0,-(i//3)*1.1)
b.ops.wm.save_as_mainfile(filepath=str(out/'Gezeiten.blend'))
