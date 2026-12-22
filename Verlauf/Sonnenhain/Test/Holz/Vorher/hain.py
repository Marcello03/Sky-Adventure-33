"""Blender background build. One shared vertex-colour surface per module."""
import bpy,math,random,pathlib
from mathutils import Vector,Euler
from math import cos,sin,pi
out=pathlib.Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
rng=random.Random(518)
mat=bpy.data.materials.new('Sonnenhain')
mat.use_nodes=True
nodes=mat.node_tree.nodes
attr=nodes.new('ShaderNodeVertexColor')
attr.layer_name='Paint'
mat.node_tree.links.new(attr.outputs[0],nodes.get('Principled BSDF').inputs['Base Color'])
def color(h):
    return tuple(((int(h[i:i+2],16)/255+.055)/1.055)**2.4 for i in (0,2,4))
def start():
    global verts,faces,colors
    verts,faces,colors=[],[],[]
def face(ids,h,value=1):
    faces.append(ids)
    colors.append(tuple(min(1,x*value) for x in color(h))+(1,))
def finish(name,x):
    m=bpy.data.meshes.new(name)
    m.from_pydata(verts,[],faces)
    m.update()
    c=m.color_attributes.new(name='Paint',type='FLOAT_COLOR',domain='CORNER')
    for p,col in zip(m.polygons,colors):
        for i in p.loop_indices:c.data[i].color=col
    m.materials.append(mat)
    ob=bpy.data.objects.new(name,m)
    bpy.context.collection.objects.link(ob)
    ob.location.x=x
def ringbox(pos,size,h,rot=(0,0,0),bevel=.13,taper=1):
    a,b,c=[v*.5 for v in size]
    R=Euler(rot).to_matrix()
    e=min(a,b,c)*bevel
    n=len(verts)
    for z,d,k in [(-c,e,taper),(-c+e,0,taper),(c-e,0,1),(c,e,1)]:
        A,B=a*k-d,b*k-d
        for x,y in [(-A+e,-B),(A-e,-B),(A,-B+e),(A,B-e),(A-e,B),(-A+e,B),(-A,B-e),(-A,-B+e)]:
            verts.append(Vector(pos)+R@Vector((x,y,z)))
    face(list(range(n+7,n-1,-1)),h,.58)
    for row,gain in enumerate([.78,1,1.28]):
        for i in range(8):
            j=n+8*row+i
            k=n+8*row+(i+1)%8
            face([j,k,k+8,j+8],h,gain*(1.05 if i%2 else 1))
    face(list(range(n+24,n+32)),h,1.15)
def bole(name,lo,hi,offset,mark):
    start()
    bark=['A96137','BA7141','995534','89452A','B86A38','CB8048','A4572D','AC6032']
    for z,r in [(-.501,lo),(-.19,lo*.68+hi*.32),(.501,hi)]:
        for i in range(8):
            a=pi*(i+.5)/4
            verts.append((r*cos(a),r*sin(a),z))
    for row in range(2):
        for i in range(8):
            j=row*8+i;k=row*8+(i+1)%8
            face([j,k,k+8,j+8],bark[i],.83 if name=='Foot' and row==0 else 1)
    face(list(range(7,-1,-1)),'93532E')
    face(list(range(16,24)),'EDAD61')
    for i in range(8):
        a=i*pi/4
        for j in range(2):
            z=rng.uniform(-.21,.21)
            r=(lo*(.5-z)+hi*(.5+z))*.924
            u=(j-.5)*r*.36
            ringbox((r*cos(a)-u*sin(a),r*sin(a)+u*cos(a),z),(.022,.12*r,rng.uniform(.24,.54)),rng.choice(['CE8447','8D4529','9B532C','D99150']),(rng.uniform(-.09,.09),math.atan((hi-lo)*.924),a),.16)
    if mark:
        for i in [1,4,6]:
            a=i*pi/4
            for r,w,h in [(.012,.214,'DA9150'),(.026,.154,'70331D'),(.04,.074,'A65027')]:
                d=lo*.924+r
                ringbox((d*cos(a),d*sin(a),.06),(.038,w,w*1.22),h,(.66,0,a),.22)
    finish(name,offset)
bole('Foot',.64,.455,0,False)
bole('Stem',.455,.455,2,False)
bole('Knot',.455,.455,4,True)
bole('Spire',.455,.315,6,False)
bole('Tip',.315,.315,8,False)
start()
ringbox((-.24,0,-.18),(1.02,.47,.47),'B56832',(0,.48,0),.35)
ringbox((.16,0,-.36),(.51,.36,.28),'C97C40',(0,.2,0),.29)
ringbox((-.25,.04,.026),(.72,.17,.098),'DA9351',(0,.5,.03),.28)
finish('Root',10)
start()
ringbox((-.24,0,.04),(.92,.36,.39),'93502A',(0,-.22,0),.29)
ringbox((.22,0,.07),(.61,.265,.28),'AA5F2D',(0,.27,0),.3)
ringbox((.02,.14,.21),(.38,.17,.19),'C47C3B',(0,-.69,.55),.2)
finish('Bough',12)
for idx,name in enumerate(['Spray','Pendant','Bud']):
    start()
    ringbox((-.08,0,.04),(.94,.78,.58),'57B641',(.06,.19,-.05),.22,.91)
    ringbox((-.17,.04,.32),(.68,.62,.31),'91D73B',(-.06,.12,.08),.19)
    ringbox((.31,-.16,-.11),(.49,.53,.45),'43A43A',(.16,.34,.18),.18)
    if idx!=2:
        ringbox((.17,.33,-.19),(.48,.44,.51),'368E3B',(-.25,.32,-.14),.18)
        ringbox((-.18,-.36,-.07),(.44,.30,.33),'6BC337',(.31,.07,-.07),.18)
    if idx==1:
        ringbox((.33,.2,-.49),(.32,.37,.41),'27803E',(-.18,.27,.1),.21)
    finish(name,14+idx*2)
bpy.ops.wm.save_as_mainfile(filepath=str(out/'Sonnenhain.blend'))
bpy.ops.export_scene.gltf(filepath=str(out.parent/'Spiel'/'hain.glb'),export_format='GLB',export_vertex_color='ACTIVE',export_yup=True)
