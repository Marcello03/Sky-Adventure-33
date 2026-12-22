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
for tier,(prefix,core,edge,trim,gem) in enumerate([
 ('stone',slate,flint,wrap,pale),('iron',iron,silver,brass,jade),('storm',storm,sky,brass,jade)]):
    for kind in ['axe','pick','sword']:
        sword=kind=='sword'
        z=.11 if sword else .279
        band((z-.14)/2,.026,(z+.14)/2,wood if tier<2 else dark)
        for i in range(6):
            band(-.099+i*.033,.031,.014,wrap if tier==0 else dark,tilt=.008)
        for h in [-.126,.088]:
            band(h,.035,.01,trim)
        band(-.147,.039,.014,core)
        if sword:
            length=.415+.034*tier
            tip=[(-.061,.128),(-.073,.219),(-.061,length),(.003,length+.102),(.061,length),(.073,.219),(.061,.128)]
            if tier==0:tip[1:2]=[(-.075,.216),(-.049,.24),(-.068,.254)]
            slab(tip,.044,edge,r=.006)
            slab([(-.044,.13),(-.05,.23),(-.042,length),(0,length+.07),(.042,length),(.05,.23),(.044,.13)],.056,core)
            slab([(-.008,.15),(0,length-.02),(.01,.15)],.061,gem if tier==2 else dark)
            for side in [-1,1]:
                slab([(side*x,h) for x,h in [(0,.086),(.12,.105),(.159,.156),(.138,.18),(.093,.141),(0,.143)]],.071,trim,r=.007)
            crest(.125,.084)
        else:
            band(.209,.035,.014,trim)
            if kind=='axe':
                slab([(-.065,.195),(-.173,.151),(-.208,.214),(-.222,.293),(-.18,.382),(-.093,.345),(.083,.33),(.112,.259),(-.037,.251)],.072,edge,r=.009)
                slab([(-.065,.195),(-.147,.18),(-.177,.26),(-.153,.356),(-.09,.341),(.087,.326),(.102,.263),(-.041,.25)],.081,core,r=.006)
                slab([(-.05,.299),(-.139,.327),(-.121,.29),(-.145,.241)],.086,gem if tier==2 else dark)
            else:
                for side in [-1,1]:
                    slab([(side*x,h) for x,h in [(0,.337),(.135,.327),(.222,.268),(.267,.157),(.175,.228),(.11,.249),(0,.245)]],.063,edge,r=.006)
                    slab([(side*x,h) for x,h in [(0,.335),(.13,.322),(.214,.267),(.242,.198),(.126,.274),(0,.258)]],.072,core)
                    if tier:
                        slab([(side*x,h) for x,h in [(.08,.324),(.111,.321),(.116,.253),(.093,.252)]],.077,trim)
            band(.29,.047,.062,dark if tier else wood)
            for h in [.236,.347]:band(h,.052,.009,trim)
            crest(.29,.105)
        if tier==2:
            for side in [-1,1]:
                slab([(side*.049,z),(side*.078,z+.065),(side*.074,z+.012),(side*.052,z-.02)],.093,sky)
        export(prefix+'_'+kind)
band(.0,.087,.055,storm).scale.x=2.25
for x in [-.13,.13]:band(0,.092,.059,brass).scale.x=.22; b.context.collection.objects[-1].location.x=x
crest(0,.18)
export('storm_ingot')
for i,data in enumerate(models):
    obj=b.data.objects.new(data.name,data)
    b.context.collection.objects.link(obj)
    obj.location=((i%3)*.7,0,-(i//3)*.84)
b.ops.wm.save_as_mainfile(filepath=str(out/'Sonnenriff.blend'))
