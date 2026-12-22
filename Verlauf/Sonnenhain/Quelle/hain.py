"""Blender background build. One shared vertex-colour surface per module."""
import bpy,math,random,pathlib,os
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
        # Two narrow painted planes form a crooked bark fissure.
        n=len(verts)
        z0=rng.uniform(-.47,-.24)
        bend=rng.choice([-1,1])
        for z,u,w in [(z0,-.11,.002),(z0+.21,-.08,.024),(z0+.31,.09,.018),(.46,.13,.001)]:
            r=(lo*(.5-z)+hi*(.5+z))*.924+.003
            for t in [-w,0,w*.54]:
                x=u*lo*bend+t
                verts.append((r*cos(a)-x*sin(a),r*sin(a)+x*cos(a),z))
        for j in range(3):
            k=n+j*3
            face([k,k+1,k+4,k+3],'713A27')
            face([k+1,k+2,k+5,k+4],'D58949')
        if name=='Foot':
            # Tapered buttress follows the trunk, with a chamfered ridge.
            n=len(verts)
            for z,r,w in [(-.505,.785,.192),(-.29,.711,.166),(-.12,.586,.121),(.41,.433,.032)]:
                for d,u in [(-.23,-1),(-.036,-.76),(0,-.41),(-.018,.65),(-.21,1)]:
                    verts.append(((r+d)*cos(a)-u*w*sin(a),(r+d)*sin(a)+u*w*cos(a),z))
            for j in range(3):
                for k,h in enumerate(['79412B','C77B43','AD5C32','83412B']):
                    t=n+j*5+k
                    face([t,t+1,t+6,t+5],h,.78+.1*j)
            face(list(range(n+4,n-1,-1)),'744027')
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
# Low, short continuation of the buttress in the neighbouring cell.
for x,z,w in [(-.63,-.12,.205),(-.36,-.202,.21),(-.21,-.315,.17),(.21,-.423,.105)]:
    for y,h in [(-1,-.52),(-.92,-.404),(-.48,z-.03),(.29,z),(.92,-.416),(1,-.52)]:
        verts.append((x,y*w,h))
for j in range(3):
    for i,h in enumerate(['733D24','99512B','BD7137','9E562D','753D24','673324']):
        k=j*6+i
        l=j*6+(i+1)%6
        face([k,k+6,l+6,l],h)
face(list(range(6)),'733D24')
face(list(range(23,17,-1)),'834422')
for sign in [-1,1]:
    for x,y,size,angle,tone in [(-.31,.215,.23,.5,'699323'),(-.23,.232,.18,.82,'97BD2E'),(-.18,.192,.27,.25,'557C23')]:
        ringbox((x,sign*y,-.49+size*.35),(.072,.082,size),tone,(-sign*angle,.36,sign*.12),.12,1.5)
finish('Root',10)
start()
ringbox((-.24,0,.04),(.92,.36,.39),'93502A',(0,-.22,0),.29)
ringbox((.22,0,.07),(.61,.265,.28),'AA5F2D',(0,.27,0),.3)
ringbox((.02,.14,.21),(.38,.17,.19),'C47C3B',(0,-.69,.55),.2)
finish('Bough',12)
for idx,name in enumerate(['Spray','Pendant','Bud']):
    start()
    ringbox((-.08,0,.04),(.94,.78,.58),'65BF36',(.06,.19,-.05),.22,.91)
    ringbox((-.17,.04,.32),(.68,.62,.31),'91D73B',(-.06,.12,.08),.19)
    ringbox((.31,-.16,-.11),(.49,.53,.45),'43A43A',(.16,.34,.18),.18)
    if idx!=2:
        ringbox((.17,.33,-.19),(.48,.44,.51),'479D31',(-.25,.32,-.14),.18)
        ringbox((-.18,-.36,-.07),(.44,.30,.33),'6BC337',(.31,.07,-.07),.18)
    if idx==1:
        ringbox((.38,.23,-.45),(.28,.32,.33),'27803E',(-.18,.27,.1),.21)
    finish(name,14+idx*2)
# Angular cuts expose a band of pale sapwood and a smaller amber core.
# The end rings match the undamaged module, including the flared foot.
def notch(name,lo,hi,stage,offset):
    start()
    neck=[1,.76,.50,.24][stage]
    gap=.068+.055*stage
    rings=[(-.501,1),(-gap-.13,1),(-gap-.083,.97),
           (-gap,neck+.035),(-gap+.02,neck),(gap-.02,neck),
           (gap,neck+.035),(gap+.083,.97),(gap+.13,1),(.501,1)]
    for row,(z,factor) in enumerate(rings):
        for i in range(8):
            a=pi*(i+.5)/4
            h=z if row in (0,9) else z+sin(i*4.3+row*.12)*.046+(.021 if i%2 else -.021)
            r=(lo+(hi-lo)*(h+.5))*factor
            if row in (3,4,5,6):r*=1+.12*sin(4.4*i+.08*row)
            verts.append((r*cos(a),r*sin(a),h))
    face(list(range(7,-1,-1)),'93532E')
    face(list(range(72,80)),'F3BD71')
    for row,tone in enumerate([None,'824127','FFCA72','E58E3E','CE702E','EEA348','FFD386','874022',None]):
        for i in range(8):
            j=8*row+i
            k=8*row+(i+1)%8
            bark=['A96137','BA7141','995534','89452A','B86A38','CB8048','A4572D','AC6032'][i]
            face([j,k,k+8,j+8],tone or bark,1+.08*sin(7*i+row))
    for i in range(8):
        angle=i*pi/4
        # Broken slivers at the upper and lower edges of the bark.
        for sign in (-1,1):
            h=sign*(gap+.118+.022*sin(i*2.4))
            d=.923*(lo+(hi-lo)*(h+.5))
            ringbox((d*cos(angle),d*sin(angle),h),(.028,.056+.021*(i%3),.094+.038*(i%3)),['C0773D','873E23','DF9456'][i%3],(.08,math.atan((hi-lo)*.924)+sign*.081,angle),.14)
    finish(name+str(stage),offset)
for j,(name,lo,hi) in enumerate([('Foot',.64,.455),('Stem',.455,.455),('Spire',.455,.315),('Tip',.315,.315)]):
    for stage in range(1,4):
        notch(name,lo,hi,stage,20+j*6+stage*2)
bpy.ops.wm.save_as_mainfile(filepath=str(out/'Sonnenhain-Ernte.blend'))
bpy.ops.export_scene.gltf(filepath=str(pathlib.Path(os.getenv('HAIN_EXPORT',out.parent/'Spiel'))/'hain.glb'),export_format='GLB',export_vertex_color='ACTIVE',export_yup=True)
