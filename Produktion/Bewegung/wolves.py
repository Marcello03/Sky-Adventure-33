import bpy as b
from pathlib import Path
from math import pi,cos,sin
out=Path(__file__).parent
b.ops.wm.read_factory_settings(use_empty=True)
def mat(name,col):
    m=b.data.materials.new(name)
    m.diffuse_color=tuple((v/255)**2.2 for v in bytes.fromhex(col))+(1,)
    m.use_nodes=True
    p=m.node_tree.nodes.get("Principled BSDF")
    p.inputs["Base Color"].default_value=m.diffuse_color
    p.inputs["Roughness"].default_value=.64
    return m
skin=mat('Skin','de975a')
light=mat('Cream','ffe2a1')
blush=mat('Freckle','a24a33')
ink=mat('Ink','27182a')
hair=mat('Locks','683033')
eye=mat('Iris','23a38f')
white=mat('White','fff9ee')
copper=mat('Metal','f5ad47')
teal=mat('Uniform','17acaa')
brown=mat('Leather','5c3442')
azure=mat('Jewel','65fceb')
trim=mat('Stitch','ffa942')
navy=mat('Boot','203048')
pink=mat('Nose','dd7566')
parts=[]
def ball(m,x,h,f,a,c,d,tilt=0,box=0):
    if not box:
        b.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=10,location=(x,-f,h))
        b.ops.object.shade_smooth()
    else:
        b.ops.mesh.primitive_cube_add(location=(x,-f,h))
    o=b.context.object
    o.scale=(a,d,c)
    o.rotation_euler[1]=tilt
    o.data.materials.append(m)
    if box:
        b.ops.object.transform_apply(location=False,rotation=False,scale=True)
        mod=o.modifiers.new("Chamfer","BEVEL")
        mod.width=box
        mod.segments=3
    return o
def join(name):
    b.ops.object.select_all(action='DESELECT')
    for o in list(b.context.scene.objects):
        if o not in parts:
            o.select_set(True)
            b.context.view_layer.objects.active=o
    b.ops.object.convert(target='MESH')
    b.ops.object.join()
    o=b.context.object
    b.ops.object.transform_apply(location=True,rotation=True,scale=True)
    o.name=name
    parts.append(o)
def save(name):
    b.ops.object.select_all(action='SELECT')
    b.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_apply=True,use_selection=True)
    for o in parts:o.hide_set(True)
    parts.clear()
    b.ops.object.select_all(action='DESELECT')
for i,name in enumerate(['wood','snow']):
    fur=mat('Fur'+name,['846158','e7f6ff'][i])
    mane=mat('Mantle'+name,['473743','5779ab'][i])
    flash=mat('Eyes'+name,['96ef51','1bddff'][i])
    ball(fur,0,.55,-.07,.315,.29,.565,0,.145)
    ball(mane,0,.641,.27,.381,.344,.301,0,.136)
    for k in [-1,1]:
        ball(light,.139*k,.523,.516,.118,.228,.105,-.47*k,.071)
        for j in range(3):
            ball(mane,k*(.318-j*.027),.69-j*.104,.22,.078,.157,.21,-.52*k,.048)
    ball(copper,0,.522,.61,.082,.082,.038,.785,.02)
    join('Chest')
    for k in [-1,1]:
        for f in [-.374,.278]:
            ball(fur,k*.19,.34,f,.108,.21,.134,0,.068)
            ball(mane,k*.19,.174,f,.091,.123,.103,0,.041)
            ball(light,k*.19,.088,f+.052,.108,.076,.152,0,.039)
            join('Leg'+('F' if f>0 else 'B')+('L' if k<0 else 'R'))
    for j in range(6):
        ball(mane if j<4 else light,0,.55+j*.072,-.56-j*.098,.102,.116,.143,0,.064)
    join('Tail')
    ball(fur,0,.912,.497,.32,.26,.29,0,.138)
    ball(light,0,.805,.794,.176,.105,.209,0,.067)
    ball(ink,0,.866,.984,.106,.058,.056,0,.025)
    for k in [-1,1]:
        for j in range(3):
            ball(mane,k*(.198+j*.03),1.133+j*.083,.408,.122-j*.033,.094,.099,k*.27,.039)
        ball(pink,k*.221,1.192,.496,.052,.102,.018,k*.29,.015)
        ball(light,k*.225,.828,.674,.13,.098,.104,-k*.36,.043)
        ball(ink,k*.155,.981,.761,.073,.076,.041)
        ball(flash,k*.155,.977,.794,.046,.049,.022)
        ball(ink,k*.155,.979,.81,.021,.038,.01)
        ball(white,k*.138,1.002,.822,.012,.012,.008)
        ball(mane,k*.161,1.064,.754,.099,.028,.038,-k*.28,.017)
        ball(white,k*.129,.752,.884,.024,.053,.027,0,.011)
    join('Skull')
    ball(mane,0,.701,.794,.144,.042,.17,0,.03)
    ball(pink,0,.74,.845,.102,.014,.101)
    join('Jaw')
    for k in [-1,0,1]:
        ball(copper,k*.119,1.23+(.105 if k==0 else 0),.572,.068,.146,.071,k*.32,.028)
        ball(flash,k*.119,1.27+(.105 if k==0 else 0),.636,.043,.052,.026,0,.015)
    join('Crown')
    save(name)
b.ops.wm.save_as_mainfile(filepath=str(out/'Woelfe.blend'))
