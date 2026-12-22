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
# Modular sky couriers. Face points towards -Y.
ball(teal,0,.786,0,.283,.225,.19,0,.113)
ball(navy,0,.573,0,.255,.129,.159,0,.079)
ball(brown,0,.651,0,.3,.064,.204,0,.046)
ball(copper,0,.651,.206,.094,.07,.023,0,.02)
ball(navy,0,.651,.231,.048,.044,.009,0,.009)
ball(azure,0,.651,.241,.023,.023,.008,.785,.003)
for k in (-1,1):
    x=k*.203
    ball(navy,x,.415,0,.112,.14,.116,-k*.19,.035)
    ball(brown,x,.192,.04,.16,.158,.193,0,.071)
    ball(navy,x,.061,.06,.169,.045,.201,0,.035)
    ball(teal,x,.287,.026,.168,.054,.169,0,.033)
    ball(copper,x,.284,.196,.055,.046,.014,0,.014)
    ball(light,x,.148,.201,.122,.047,.044,0,.03)
    ball(teal,k*.309,.916,0,.121,.12,.165,k*.27,.065)
    ball(trim,k*.369,.861,.009,.093,.036,.155,k*.35,.025)
    ball(brown,k*.174,.839,.163,.039,.166,.036,k*.13,.016)
    ball(copper,k*.17,.804,.204,.045,.034,.014,0,.01)
    ball(teal,k*.205,1.006,.055,.071,.071,.099)
ball(trim,0,1.032,0,.288,.076,.229)
ball(trim,-.084,.974,.182,.136,.061,.053,-.31)
ball(copper,.079,1.01,.239,.052,.052,.019,.785,.01)
ball(azure,.079,1.01,.26,.029,.029,.011,.785,.006)
ball(brown,0,.813,-.25,.25,.234,.108,0,.049)
ball(trim,0,.892,-.35,.254,.09,.042,0,.03)
ball(copper,0,.814,-.397,.046,.055,.017,0,.014)
ball(light,0,1.046,-.277,.317,.079,.075,0,.04)
for k in (-1,1):
    ball(brown,k*.182,1.046,-.277,.027,.085,.082,0,.015)
for k in [-1,1]:
    ball(brown,k*.269,.578,.127,.092,.1,.084,k*.14,.03)
    ball(trim,k*.269,.607,.21,.085,.029,.016,k*.14,.011)
    ball(copper,k*.269,.569,.215,.018,.018,.012,.785,.004)
    ball(trim,k*.199,.17,.237,.033,.033,.013,.785,.007)
    ball(navy,k*.316,.953,.027,.141,.091,.187,k*.28,.039)
    ball(copper,k*.351,.922,.174,.065,.048,.036,k*.28,.019)
    ball(azure,k*.354,.926,.208,.03,.03,.008,.785,.005)
ball(trim,-.08,.865,.212,.05,.145,.018,-.52,.018)
ball(trim,-.187,.828,.193,.043,.122,.018,-.79,.015)
join('Coat')
for k in (-1,1):
    x=k*.481
    ball(brown,x,.602,.071,.114,.111,.13,0,.068)
    ball(skin,x,.569,.129,.107,.085,.103,0,.05)
    ball(skin,k*.388,.606,.158,.046,.066,.059,-k*.5)
    ball(copper,x,.699,.07,.134,.039,.137,k*.14,.02)
    ball(navy,x,.753,.07,.115,.027,.108,k*.14,.016)
    join('HandL' if k<0 else 'HandR')
for race in range(4):
    ball(skin,0,1.329,0,.351,.281,.272,0,.155)
    for k in (-1,1):
        if race==0:
            ball(skin,k*.335,1.331,0,.072,.087,.061,k*.38)
        if race==1:
            ball(skin,k*.338,1.42,0,.067,.148,.055,k*.89)
            for i in range(3):
                ball(light,k*(.211+i*.029),1.306+i*.024,.216-i*.013,.014,.012,.016)
        if race==2:
            for j in range(6):
                a=.42+j*.514
                ball(hair,k*.318*sin(a),1.329+.271*cos(a),-.073,.119,.158,.179,a*k, .075)
            ball(skin,k*.278,1.544,.022,.113,.114,.078)
            ball(pink,k*.28,1.548,.082,.065,.071,.024)
            ball(light,k*.084,1.248,.25,.114,.083,.061)
        if race==3:
            ball(skin,k*.342,1.337,0,.127,.123,.074)
            ball(light,k*.351,1.337,.052,.085,.079,.04)
            ball(light,k*.111,1.368,.21,.157,.153,.059)
        x=k*.148
        ball(ink,x,1.385,.257,.102,.092,.03,-k*.20,.043)
        ball(white,x,1.377,.266,.092,.078,.028,-k*.20,.041)
        ball(eye,x-k*.012,1.377,.289,.057,.069,.019)
        ball(ink,x-k*.012,1.381,.305,.031,.048,.012)
        ball(white,x-.014,1.408,.318,.019,.021,.008)
        ball(hair,k*.146,1.49,.259,.098,.02,.026,-k*.28,.011)
        ball(white,x+.018,1.349,.315,.007,.007,.004)
        if race==0:
            for j in range(3):ball(blush,k*(.175+.03*j),1.27+.013*(j%2),.267-j*.006,.009,.009,.006)
        if race==1:
            for j in range(3):ball(teal,k*(.276+.047*j),1.356-j*.068,.111,.068,.105,.048,k*.8,.024)
        if race==2:
            for j in range(3):ball(hair,k*(.24+j*.044),1.144+j*.065,.128,.068,.125,.083,-k*.33,.033)
    if race in [1,3]:
        ball(light if race==3 else skin,0,1.233,.258,.23,.102,.106,0,.088)
        for k in [-1,1]:ball(blush,k*.05,1.278,.356,.014,.011,.006)
    if race==2:ball(ink,0,1.288,.312,.051,.025,.024)
    if race==0:ball(skin,0,1.308,.264,.044,.029,.027)
    for k in [-1,1]:
        ball(ink,k*.034,1.208,.36 if race in [1,3] else (.311 if race==2 else .275),.04,.009,.009,-k*.18)
    join('Face'+str(race))
for style in range(3):
    ball(hair,0,1.552,-.042,.349,.134,.278)
    for k in [-1,1]:
        ball(hair,k*.296,1.484,-.056,.07,.154,.173)
    if style==0:
        for i in range(6):
            ball(hair,-.26+i*.103,1.58+.057*sin(i*.68),.164,.092,.129,.123,.73,.061)
        ball(hair,.12,1.694,.057,.121,.155,.127,.89,.072)
    if style==1:
        for k in [-1,1]:
            ball(hair,k*.191,1.586,.172,.126,.123,.109,-k*.831)
            ball(hair,k*.333,1.252,-.103,.08,.25,.108,k*-.114,.055)
            ball(copper,k*.343,1.141,-.103,.086,.032,.113,0,.018)
        ball(hair,0,1.735,-.112,.153,.125,.151)
        ball(copper,0,1.651,-.114,.146,.039,.14)
    if style==2:
        for j in range(5):
            ball(hair,0,1.702-j*.027,.181-j*.108,.122,.166,.074,.16,.043)
        ball(trim,0,1.545,.028,.356,.044,.27,0,.044)
        ball(azure,0,1.547,.297,.044,.044,.01,.785,.009)
    join('Hair'+str(style))
save('rangers')
b.ops.wm.save_as_mainfile(filepath=str(out/'Rangers.blend'))
