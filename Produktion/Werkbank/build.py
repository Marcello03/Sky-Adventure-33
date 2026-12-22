import bpy as b, math, random
from pathlib import Path
out=Path(__file__).parent
def mat(name,h,metal=0):
    m=b.data.materials.new(name)
    rgb=[(v/255)**2.2 for v in bytes.fromhex(h)]
    m.diffuse_color=(*rgb,1)
    m.use_nodes=True
    bs=m.node_tree.nodes.get("Principled BSDF")
    bs.inputs['Base Color'].default_value=m.diffuse_color
    bs.inputs['Metallic'].default_value=metal
    bs.inputs['Roughness'].default_value=.43
    return m
def box(name,p,size,m,r=.01,rot=(0,0,0)):
    b.ops.mesh.primitive_cube_add(size=1,location=p)
    ob=b.context.object
    ob.name=name
    ob.scale=size
    b.ops.object.transform_apply(location=False,rotation=False,scale=True)
    ob.rotation_euler=rot
    ob.data.materials.append(m)
    if r:
        mod=ob.modifiers.new("Kanten","BEVEL")
        mod.width=r
        mod.segments=2
    return ob
for high in (False,True):
    b.ops.wm.read_factory_settings(use_empty=True)
    random.seed(31)
    name="Windwerft" if high else "Kupferhain"
    wood=mat("Zeder","944428")
    honey=mat("Kernholz","c9733c")
    light=mat("Splint","e39951")
    dark=mat("Nuss","522836")
    steel=mat("Eisen","264152")
    gold=mat("Messing","ffb544",.38)
    trim=mat("Bronze","ac5629",.25)
    teal=mat("Lack","126371")
    stone=mat("Kristall","41f5df")
    paper=mat("Plan","ffe7ad")
    for x in (-.36,.36):
        for y in (-.26,.26):
            box("Stütze",(x,y,.29),(.142,.145,.55),wood,.017)
            for z,w,h,m in [(.064,.19,.128,steel),(.127,.18,.032,gold),(.465,.168,.09,steel)]:
                box("Schuh",(x,y,z),(w,w,h),m)
            box("Niet",(x,y-.088,.073),(.046,.016,.046),gold,.004,(0,.785,0))
        box("Querholz",(x,0,.19),(.1,.55,.09),dark)
    box("Ablage",(0,0,.19),(.76,.56,.065),wood)
    for i in range(3):
        box("Vorrat",(-.11+i*.013,-.07,.25+i*.046),(.44,.38,.044),[light,honey,wood][i],.005,(0,0,.05*i))
    box("Zarge",(0,0,.48),(.84,.59,.155),dark)
    box("Schubfach",(0,-.304,.477),(.54,.06,.136),teal if high else wood)
    box("Fassung",(0,-.34,.479),(.112,.03,.112),gold,.008,(0,.785,0))
    box("Einlage",(0,-.36,.479),(.074,.024,.074),steel,.005,(0,.785,0))
    box("Windstein",(0,-.377,.48),(.049,.024,.049),stone,.006,(0,.785,0))
    for side in (-1,1):
        box("Griff",(side*.158,-.338,.48),(.116,.03,.021),gold)
    for i in range(4):
        y=-.285+.19*i
        box("Bohle",(0,y,.599),(.978,.187,.119),[honey,light,honey,wood][i],.014)
        for j in range(5):
            box("Faser",(random.uniform(-.29,.29),y+random.uniform(-.07,.07),.659), (random.uniform(.05,.23),.004,.001),wood if j%2 else light,0,(0,0,random.uniform(-.04,.04)))
    for x in (-.415,.415):
        box("Band",(x,0,.603),(.093,.776,.133),steel,.012)
        for y in (-.34,.34):
            box("Kappe",(x,y,.606),(.102,.105,.14),gold,.012)
            box("Bolzen",(x,y,.681),(.04,.04,.015),trim,.004,(0,0,.785))
    box("Feuerschale",(-.342,.125,.693),(.162,.16,.073),steel)
    box("Reif",(-.342,.125,.731),(.176,.17,.027),gold)
    if high:
        box("Werkzeugwand",(0,.302,.818),(.85,.073,.316),teal)
        box("Kranz",(0,.30,.984),(.93,.11,.065),gold)
        for x in (-.397,.397):
            box("Pfosten",(x,.30,.82),(.087,.12,.394),steel)
        for i in range(4):
            x=-.14+i*.133
            box("Meissel",(x,.243,.841),(.036,.04,.16),light)
            box("Klinge",(x,.237,.761),(.056,.036,.071),steel)
            box("Ring",(x,.237,.883),(.047,.05,.033),gold)
        box("Halter",(.06,.213,.822),(.545,.038,.032),gold)
        box("Skizze",(0,-.095,.666),(.48,.32,.012),paper,.004,(0,0,-.1))
        for i in range(4):
            box("Linie",(-.045,-.17+i*.042,.674),(.26-i*.024,.009,.003),trim,0,(0,0,-.1))
    else:
        box("Matte",(0,0,.666),(.5,.64,.014),teal,.006)
        box("Hammerstiel",(.012,-.067,.706),(.076,.44,.071),wood,.012,(0,0,-.4))
        box("Hammerkopf",(.095,.119,.728),(.335,.128,.142),steel,.017,(0,0,-.4))
        box("Manschette",(.095,.119,.728),(.09,.14,.15),gold,.01,(0,0,-.4))
    b.ops.wm.save_as_mainfile(filepath=str(out/(name+".blend")))
    b.ops.export_scene.gltf(filepath=str(out/(name+".glb")),export_apply=True)
