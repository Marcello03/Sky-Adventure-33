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
canvas=mat('Canvas','eb8038')
cream=mat('Sail','ffdf91')
hull=mat('Rosewood','914637')
blue=mat('Deck','185469')
brass=mat('Hardware','eca547')
for j in range(4):
    ball(hull if j%2 else brown,0,.02+j*.184,0,.89+.141*j,.128,1.69+.205*j,0,.124)
ball(brass,0,.65,0,1.39,.052,2.35,0,.046)
ball(blue,0,.735,0,1.36,.067,2.33,0,.043)
for j in range(11):
    ball(hull if j%2 else brown,(j-5)*.23,.81,0,.11,.025,2.21,0,.02)
for k in [-1,1]:
    for f in [-2,-1,0,1,2]:
        ball(blue,k*1.364,.355,f,.085,.17,.168,0,.06)
        ball(brass,k*1.439,.359,f,.027,.129,.129,0,.044)
        ball(azure,k*1.472,.36,f,.014,.088,.085,0,.035)
        ball(hull,k*1.281,1.035,f,.061,.24,.063,0,.027)
    ball(brass,k*1.285,1.263,0,.077,.061,2.138,0,.042)
    for f in [-1.64,1.64]:
        ball(brown,k*1.191,2.062,f,.033,1.121,.034,-k*.105,.016)
    ball(blue,k*1.54,.819,.75,.368,.329,.645,0,.176)
    ball(brass,k*1.54,.819,1.26,.398,.352,.08,0,.061)
    for a in [-.73,.84]:
        ball(hull,k*1.54,.819,1.51,.101,.755,.064,a,.055)
    ball(brass,k*1.54,.819,1.58,.137,.132,.098)
    ball(blue,k*.845,.429,2.286,.444,.126,.081,k*.21,.06)
ball(brass,0,.51,2.355,.303,.303,.073,.785,.04)
ball(azure,0,.51,2.428,.195,.195,.02,.785,.019)
ball(hull,0,1.168,-1.247,.517,.405,.492,0,.056)
ball(blue,0,1.602,-1.247,.604,.063,.526,0,.033)
join('Gondola')
for j in range(11):
    f=j*.548-2.74
    r=(1-(f/3.12)**2)**.5
    ball([canvas,cream,canvas,blue,canvas,canvas,canvas,blue,canvas,cream,canvas][j],0,0,f,1.841*r,1.598*r,.604)
    if j in [2,4,6,8]:
        ball(brown,0,0,f,1.861*r,1.619*r,.074)
for k in [-1,1]:
    ball(brass,0,0,k*3.266,.485,.443,.192)
    ball(blue,0,0,k*3.411,.325,.319,.086)
    ball(azure,0,0,k*3.49,.172,.172,.047)
    ball(brass,k*1.827,0,0,.066,.623,.61,.0,.06)
    ball(blue,k*1.895,0,0,.026,.497,.502,0,.022)
    ball(cream,k*1.925,0,0,.038,.273,.272,0,.025)
join('Balloon')
save("cutter")
b.ops.wm.save_as_mainfile(filepath=str(out/'Windsegler.blend'))
