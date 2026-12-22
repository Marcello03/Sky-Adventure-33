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
# X points towards the string, Z along the stave. Nocks at (.18, +/-.59).
band(0,.031,.176,wood)
for i in range(7):
    band(-.089+.027*i,.035,.011,dark,tilt=.006)
for sign in (-1,1):
    def limb(points,depth,m):
        slab([(x,z*sign) for x,z in points],depth,m,r=.004)
    band(.108*sign,.048,.013,brass)
    limb([(-.04,.119),(-.065,.256),(-.024,.347),(.119,.519),(.17,.62),(.217,.589),(.171,.47),(.063,.287),(.032,.12)],.065,wood)
    limb([(-.048,.138),(-.064,.255),(-.03,.351),(.115,.531),(.152,.537),(.052,.307),(.055,.154)],.074,storm)
    limb([(-.047,.185),(-.087,.339),(-.029,.294),(.11,.503),(-.032,.366),(-.099,.299)],.083,brass)
    limb([(-.023,.292),(.105,.464),(.019,.282)],.085,sky)
    limb([(.112,.489),(.173,.585),(.15,.654),(.206,.615),(.217,.575),(.173,.47)],.078,brass)
    limb([(.119,.499),(.16,.568),(.194,.549),(.169,.485)],.084,dark)
    band(sign*.159,.06,.045,iron)
    for y in (-1,1):
        for i,m in enumerate([brass,storm,jade]):
            w=.052-i*.014
            slab([(0,.206*sign+w),(w,.206*sign),(0,.206*sign-w),(-w,.206*sign)],.015,m,y*(.064+i*.011))
export('bow')
for key,metal,fin in [('arrow',silver,pale),('tempest',sky,jade)]:
    band(-.055,.012,.335,wood if key=='arrow' else storm)
    band(.274,.022,.031,brass)
    band(-.369,.019,.017,brass)
    for k in (-1,1):
        slab([(x*k,z) for x,z in [(.006,-.21),(.045,-.285),(.049,-.37),(.009,-.336)]],.021,fin)
        slab([(0,.266),(.052*k,.24),(0,.4)],.043,metal)
        if key=='tempest':
            slab([(0,.263),(.064*k,.22),(.023*k,.314)],.048,brass)
            slab([(0,.344),(.022*k,.294),(0,.268)],.05,jade)
    export(key)
for i,data in enumerate(models):
    obj=b.data.objects.new(data.name,data)
    b.context.collection.objects.link(obj)
    obj.location=(i*.54,0,0)
b.ops.wm.save_as_mainfile(filepath=str(out/'Windbogen.blend'))
