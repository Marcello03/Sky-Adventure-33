"""Blender 5.3. Run next to the original V17 script. Build with bake(root,out)."""
import bpy,math,ast,random
import numpy as np
from pathlib import Path

def ease(x):
    t=np.clip(x,0,1)
    return t*t*(3-2*t)

def tint(hexcode):
    return (np.array(list(bytes.fromhex(hexcode)),dtype=np.float32)/255)**2.2

def mix(a,b,t):
    return a+(b-a)*t[...,None]

def stroke(x,y,path):
    d=10.
    for (a,b,r),(c,e,s) in zip(path,path[1:]):
        dx,dy=c-a,e-b
        t=np.clip(((x-a)*dx+(y-b)*dy)/(dx*dx+dy*dy),0,1)
        d=np.minimum(d,np.hypot(x-a-t*dx,y-b-t*dy)-r-(s-r)*t)
    return d

def endgrain(root,q):
    # Preserve V17's hand-drawn centreline, branches and the split.
    data={}
    for stmt in ast.parse((root/'Sonnenhain_Stammblock_V17.py').read_text()).body:
        if isinstance(stmt,ast.Assign) and isinstance(stmt.targets[0],ast.Name):
            name=stmt.targets[0].id
            if name in ('spiral','branches','main','accents'):
                data[name]=ast.literal_eval(stmt.value)
    x=q[None,:]
    y=q[:,None]
    hull=data['spiral'][:12]
    inside=False
    for (a,b,_),(c,d,_) in zip(hull,hull[1:]+hull[:1]):
        if d!=b: inside=inside^(((b>y)!=(d>y)) & (x<a+(y-b)*(c-a)/(d-b)))
    radius=np.maximum(np.maximum(abs(x),abs(y)),(abs(x)+abs(y))*.707107)/.948
    wood=mix(tint('B98C54'),tint('D9AD6D'),inside.astype(np.float32))
    wood=mix(wood,tint('83552E'),ease((radius-.886)/.055))
    for paths,color,alpha in [([data['spiral']]+data['branches'],'A47340',1),
                               (data['accents'],'9B6939',.54),([data['main']],'70432A',1)]:
        d=np.minimum.reduce([stroke(x,y,path) for path in paths])
        wood*=1+.085*np.exp(-((d-.008)/.006)**2)[...,None]
        wood=mix(wood,tint(color),alpha*ease((.0016-d)/.0035))
    return wood

def rind(u,z):
    # Eight hand-sized panels. One atlas wrap, same relief for texture and mesh.
    base=np.array(tint('98643F'))*np.ones((*np.broadcast_shapes(u.shape,z.shape),1),np.float32)
    height=np.zeros(base.shape[:2],np.float32)
    edge=ease(np.minimum(z,1-z)/.054)
    for i,(lo,hi,left,right,depth) in enumerate([
        (.12,.76,.11,.92,.052),(.36,.94,.18,.79,.031),
        (.06,.46,.04,.96,.061),(.18,.91,.27,.90,.024),
        (.28,.88,.06,.96,.059),(.08,.84,.13,.61,.036),
        (.07,.68,.05,.94,.046),(.45,.93,.08,.80,.028)]):
        x=(u-i+.5)%8-.5
        m=(x>=0)&(x<1)
        bend=(.104 if i%2 else -.087)*ease((z-.28-i*.039)/.12)
        lane=x-bend
        a=(lane-left)*.26
        b=(right-lane)*.26
        c=z-lo+(.042 if i%3 else -.074)*(x-.5)
        d=hi-z+.036*(x-.5)
        # Different corner cuts and a narrow light-catching roll at each lip.
        dist=np.minimum(np.minimum(a,b),np.minimum(c,d))
        dist=np.minimum(dist,np.minimum((a+c-.034)*.707,(b+d-.021)*.707))
        dist=np.minimum(dist,np.minimum((a+d-.009)*.707,(b+c-.012)*.707))
        ridge=ease((dist+.012)/.038)
        tone=.91+.078*math.sin(4*i)+.09*ease((lane-.22)/.029)
        tone+=.10*ease((.72-x+.09*z)/.016)
        tone-=.24*(1-ease(np.minimum(x,1-x)/.112))
        tone+=ridge*(.08+.16*math.cos(i*2.1))
        # Narrow painted lip over a soft contact shadow. Relief is unchanged.
        tone-=.23*np.exp(-((dist+.006)/.012)**2)+.29*np.exp(-((dist+.004)/.0036)**2)
        tone+=(.24*np.exp(-((dist-.017)/.009)**2)+.31*np.exp(-((dist-.015)/.0031)**2))*(.54+.46*ease((z-lo)/.15))
        ht=depth*ridge+.009*ease((x-.05)/.15)*ease((.96-x)/.19)
        col=tone[...,None]*tint('98613B')
        if i in (0,4):
            path=[(.28,hi+.05,.003),(.32,lo+.14,.012),(.73,lo+.10,.011),
                  (.74,lo+.33,.010),(.49,lo+.34,.008),(.49,lo+.20,.002)]
        elif i in (2,7):
            path=[(.13,lo-.08,.002),(.39,lo+.14,.012),(.36,lo+.24,.009),(.53,lo+.36,.001)]
        elif i==5:
            path=[(.66,.93,.001),(.72,.56,.011),(.44,.49,.009),(.51,.26,.001)]
        elif i==3:
            path=[(.39,.88,.006),(.43,.69,.009),(.58,.60,.001)]
        else:
            path=[(.14,.06,.001),(.14,.27,.006),(.32,.35,.001)]
        crack=stroke(x*.26,z,[(a*.26,b,r) for a,b,r in path])
        col*=1+.37*np.exp(-((crack-.006)/.0026)**2)[...,None]
        col=mix(col,tint('43261D'),ease((.00115-crack)/.0025)*.92)
        base=np.where(m[...,None],mix(base,col,edge),base)
        height=np.where(m,ht*edge,height)
    return base,height

def bake(root,out):
    out.mkdir(exist_ok=True,parents=True)
    scene=bpy.data.scenes.new('Stamm V18')
    bpy.context.window.scene=scene
    atlas=np.ones((2048,2048,4),np.float32)
    q=((np.arange(1024,dtype=np.float32)+.5)/512-1)*1.1
    atlas[:1024,:1024,:3]=endgrain(root,q)
    atlas[:1024,1024:,:3]=atlas[:1024,1023::-1,:3]
    u=((np.arange(2048,dtype=np.float32)+.5)-16)*8/2016
    for i in range(0,1024,64):
        z=(np.arange(i,i+64,dtype=np.float32)+.5-16)/992
        atlas[i+1024:i+1088,:,:3]=rind(u[None,:],z[:,None])[0]
    img=bpy.data.images.new('Holz V18',2048,2048,float_buffer=True)
    img.pixels.foreach_set(atlas.ravel())
    img.filepath_raw=str(out/'holz.png')
    img.file_format='PNG'
    img.save()
    steps,levels=80,26
    us=np.arange(steps)/steps*8
    _,ht=rind(us[None,:],np.linspace(0,1,levels+1)[:,None])
    verts=[];faces=[];uv=[]
    for j in range(levels+1):
        for k,p in enumerate(us):
            ang=math.pi*(int(p)/4-5/8)
            xy=np.array([math.cos(ang),math.sin(ang)])
            xy+=(p%1)*(np.array([math.cos(ang+math.pi/4),math.sin(ang+math.pi/4)])-xy)
            xy*=.338+(.009*math.sin((p%1)*math.pi)**2+ht[j,k])/np.linalg.norm(xy)
            verts.append((*xy,(j/levels-.5)*.994))
    for j in range(levels):
        for k in range(steps):
            a=j*steps+k;b=j*steps+(k+1)%steps
            faces.append((a,b,b+steps,a+steps))
            uv.extend([((16+2016*(k+du)/steps)/2048,(1040+992*(j+dv)/levels)/2048)
                       for du,dv in [(0,0),(1,0),(1,1),(0,1)]])
    for sign in [-1,1]:
        offset=levels*steps if sign==1 else 0
        ring=list(range(offset,offset+steps))
        for scale,z in [(.997,.5),(.946,.5)]:
            inner=[]
            for k in range(steps):
                x,y,_=verts[offset+k]
                inner.append(len(verts))
                verts.append((x*scale,y*scale,z*sign))
            for i in range(steps):
                faces.append((ring[i-1],ring[i],inner[i],inner[i-1])[::sign])
            ring=inner
        faces.append(tuple(ring[::sign]))
    for f in faces[levels*steps:]:
        for i in f:
            x,y,z=verts[i]
            uv.append((.25+.25*x*np.sign(z)/(.338*1.1),.25+.25*y/(.338*1.1)))
    mesh=bpy.data.meshes.new('Holz')
    mesh.from_pydata(verts,[],faces)
    mesh.update()
    coords=mesh.uv_layers.new()
    for i,t in enumerate(uv):coords.data[i].uv=t
    for f in mesh.polygons:f.use_smooth=f.index<levels*steps
    body=bpy.data.objects.new('Stammblock_V18',mesh)
    scene.collection.objects.link(body)
    mat=bpy.data.materials.new('Honigrinde')
    mat.use_nodes=True
    nt=mat.node_tree
    tex=nt.nodes.new('ShaderNodeTexImage')
    tex.image=img
    tex.location=(-500,100)
    bs=nt.nodes.get('Principled BSDF')
    bs.inputs['Roughness'].default_value=.87
    nt.links.new(tex.outputs[0],bs.inputs[0])
    mesh.materials.append(mat)
    bpy.context.view_layer.objects.active=body
    body.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(out/'stamm.glb'),use_selection=True,use_active_scene=True,export_materials='NONE',export_texcoords=True)
    return body,img

if __name__=='__main__':
    root=Path(__file__).resolve().parent
    ob,img=bake(root,root/'V20')
    img.pack()
    for area in bpy.context.screen.areas:
        if area.type=='VIEW_3D':
            area.spaces.active.region_3d.view_distance=2
            area.spaces.active.overlay.show_overlays=False
            area.spaces.active.shading.type='MATERIAL'
    bpy.ops.wm.save_as_mainfile(filepath=str(root/'V20/Stamm.blend'),compress=True)
