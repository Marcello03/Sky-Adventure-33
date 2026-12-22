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
for i,name in enumerate(['grove','dune','ice','wild']):
    fur=mat('Coat'+name,['65545a','e7c288','c9ecf7','ed8235'][i])
    mane=mat('Mantle'+name,['354550','8d503a','4c78a4','482436'][i])
    flash=mat('Spark'+name,['a0ea45','ff712a','12eaff','15f6a8'][i])
    if i==1:
        for j in range(7):ball(fur if j%2 else light,0,.546+j*.109,0,.274+.018*j,.082,.197,(-1)**j*.076,.033)
        ball(navy,0,1.4,0,.293,.26,.232,0,.076)
        for j in range(3):ball(fur,0,1.529+j*.07,0,.318-j*.009,.067,.24,.096*(-1)**j,.036)
        ball(fur,0,1.254,0,.308,.095,.249,-.08,.056)
        for k in [-1,1]:
            ball(fur,k*.168,.256,0,.131,.223,.127,0,.04)
            ball(mane,k*.171,.106,.05,.156,.1,.186,0,.035)
            ball(flash,k*.12,1.423,.238,.075,.039,.019,-k*.18)
            for j in range(5):ball(fur if j%2 else light,k*.372,1.067-j*.027,.127+j*.099,.092,.107,.065,0,.035)
            ball(copper,k*.38,.992,.42,.108,.122,.048,0,.033)
        ball(flash,0,1.001,.213,.075,.075,.031,.785,.01)
    else:
        ball(fur,0,.472,0,.285,.265,.548,0,.138)
        ball(mane,0,.568,.306,.335,.343,.225,0,.09)
        ball(fur,0,.763,.488,.33,.269,.283,0,.129)
        ball(light,0,.653,.731,.21,.103,.143,0,.066)
        ball(ink,0,.721,.844,.092,.053,.05,0,.023)
        for k in [-1,1]:
            for f in [-.339,.353]:
                ball(mane,k*.183,.224,f,.101,.184,.107,0,.034)
                ball(light,k*.183,.085,f+.042,.123,.081,.166,0,.037)
            ball(mane,k*.221,1.01,.42,.087,.108 if i==3 else .183,.077,k*.28,.033)
            ball(pink,k*.221,1.024,.488,.043,.071,.015,k*.26)
            ball(ink,k*.154,.827,.752,.066,.064,.031)
            ball(flash,k*.154,.83,.781,.031,.033,.011)
            ball(white,k*.14,.846,.793,.009,.009,.005)
            ball(mane,k*.155,.896,.724,.105,.023,.042,-k*.29,.013)
            if i==3:
                for j in range(2):
                    ball(ink,k*.258,.69+j*.072,.741,.069,.014,.023,k*.32,.008)
                ball(ink,k*.089,.965,.756,.02,.073,.018,k*.28,.011)
                ball(light,k*.137,.627,.832,.085,.054,.044)
                for j in range(4):ball(ink,k*.273,.548,.174-.163*j,.026,.148,.042,k*.073,.02)
                for j in range(2):ball(ink,k*.302,.736+j*.069,.58,.05,.02,.118)
        for j in range(5):
            ball(mane if j<4 else light,0,.516+j*.068,-.465-j*.087,.094,.107,.121,0,.047)
    join('Hunter')
    for k in [-1,0,1]:
        ball(copper,k*.145,(1.761 if i==1 else 1.062)+(.086 if k==0 else 0),.05 if i==1 else .52,.077,.157,.057,k*.37,.037)
        ball(flash,k*.145,(1.805 if i==1 else 1.095),.108 if i==1 else .584,.047,.059,.026,0,.018)
    join('Crown')
    save(name+'_hunter')
    for j,(x,y,r) in enumerate([(-.087,.0,.098),(.012,.033,.151),(.102,-.03,.081)]):
        ball(flash if j!=0 else mane,x,y,0,r*.43,r,r*.46,(j-1)*.45,.029)
    join('Ore')
    save(name+'_ore')
b.ops.wm.save_as_mainfile(filepath=str(out/'Fauna.blend'))
