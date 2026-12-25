"""Sonnenhain torch V22. Run in Blender's Scripting workspace (Blender 4.x)."""
import bpy, math, random
from pathlib import Path
from datetime import datetime
from mathutils import Vector
from math import sin, cos, pi

OUT = Path.home() / 'Desktop' / 'Sonnenhain_Assets' / 'Fackel_V22' / datetime.now().strftime('%Y%m%d_%H%M%S')
OUT.mkdir(parents=True, exist_ok=True)
# New scene: leave the existing grass scene untouched.
scene = bpy.data.scenes.new('Sonnenhain_Fackel_V22')
bpy.context.window.scene = scene
scene.render.fps = 24
scene.view_settings.view_transform = 'Standard'
scene.frame_start, scene.frame_end = 1, 73
asset = bpy.data.collections.new('Fackel_Asset'); scene.collection.children.link(asset)
preview = bpy.data.collections.new('Vorschau'); scene.collection.children.link(preview)

def rgba(h):
    a = [int(h[i:i+2],16)/255 for i in (0,2,4)]
    return tuple(v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4 for v in a)+(1,)

def mat(name, h, emission=0):
    m=bpy.data.materials.new(name); m.diffuse_color=rgba(h); m.use_nodes=True
    p=m.node_tree.nodes.get('Principled BSDF'); p.inputs['Base Color'].default_value=rgba(h)
    p.inputs['Roughness'].default_value=.85
    if emission:
        p.inputs['Emission Color'].default_value=rgba(h); p.inputs['Emission Strength'].default_value=emission
    return m
wood=[mat('Holz warm','825032'),mat('Holz Schatten','593820'),mat('Holz Licht','A66B3D')]
bark=mat('Holz Schnitzerei','68432A'); band=mat('Wicklung','594337'); bandlight=mat('Wicklung Licht','8A6946')
coal=mat('Verkohltes Holz','352A25'); outer=mat('Flamme Orange','F47720',.7); inner=mat('Flamme Gold','FFB52C',1.1); core=mat('Flamme Kern','FFE58A',1.4); sparkmat=mat('Funken','FFC34D',2)

def mesh(name, verts, faces, materials, indices=None, collection=asset):
    me=bpy.data.meshes.new(name); me.from_pydata(verts,[],faces); me.update()
    ob=bpy.data.objects.new(name,me); collection.objects.link(ob)
    for m in materials: me.materials.append(m)
    if indices:
        for p,i in zip(me.polygons,indices): p.material_index=i
    return ob

def rings(name, specs, materials, n=8, seed=1, bevel=0):
    rng=random.Random(seed); verts=[]; faces=[]; ids=[]
    radial=[rng.uniform(.88,1.12) for _ in range(n)]
    for z,rx,ry,cx,cy,twist in specs:
        for j in range(n):
            a=2*pi*j/n+twist
            verts.append((cx+rx*cos(a)*radial[j],cy+ry*sin(a)*radial[j],z))
    faces.append(tuple(reversed(range(n)))); ids.append(0)
    for k in range(len(specs)-1):
        for j in range(n):
            faces.append((k*n+j,k*n+(j+1)%n,(k+1)*n+(j+1)%n,(k+1)*n+j))
            ids.append(([0,2,0,1,1,0,2,0][j%8])%len(materials))
    faces.append(tuple(range((len(specs)-1)*n,len(specs)*n))); ids.append(0)
    ob=mesh(name,verts,faces,materials,ids)
    if bevel:
        mod=ob.modifiers.new('Weiche Cartoon-Kanten','BEVEL'); mod.width=bevel; mod.segments=2
        mod=ob.modifiers.new('Flache Lichtflaechen','WEIGHTED_NORMAL')
    return ob

# Fourfold symmetric wooden shaft, transitioning from square to stepped round crown.
def profile(name, levels, outline, mats, bevel):
    n=len(outline); vs=[(x*r,y*r,z) for z,r in levels for x,y in outline]
    fs=[tuple(reversed(range(n)))]; ids=[1]
    for k in range(len(levels)-1):
        for j in range(n):
            fs.append((k*n+j,k*n+(j+1)%n,(k+1)*n+(j+1)%n,(k+1)*n+j)); ids.append(0 if n==4 else [0,0,2,0][j%4])
    fs.append(tuple(range((len(levels)-1)*n,len(levels)*n))); ids.append(1)
    ob=mesh(name,vs,fs,mats,ids); mod=ob.modifiers.new('Weiche Kanten','BEVEL'); mod.width=bevel; mod.segments=3
    ob.modifiers.new('Lichtflaechen','WEIGHTED_NORMAL'); return ob
square=[(-1,-1),(1,-1),(1,1),(-1,1)]
step=[(-.45,-1),(.45,-1),(.45,-.82),(.82,-.82),(.82,-.45),(1,-.45),(1,.45),(.82,.45),(.82,.82),(.45,.82),(.45,1),(-.45,1),(-.45,.82),(-.82,.82),(-.82,.45),(-1,.45),(-1,-.45),(-.82,-.45),(-.82,-.82),(-.45,-.82)]
wood=[mat('Holz Honigbraun','805034'),mat('Holz Stirn dunkel','4E2D20'),mat('Holz Kante','AA7044')]
# Rectangular voxel geometry only: stepped silhouette, no sloping surfaces.
wood=[mat('Holz Honigbraun','865335'),mat('Holz Schatten','563321'),mat('Holz Licht','A66B40')]
grain=mat('Holzfaser dunkel','654027'); relief=mat('Schnitzrelief','AA7044')
def detail_box(name,x,y,z,dx,dy,dz,material,angle=0,bevel=.003):
    vs=[(u*dx/2,v*dy/2,w*dz/2) for u,v,w in [(-1,-1,-1),(1,-1,-1),(1,1,-1),(-1,1,-1),(-1,-1,1),(1,-1,1),(1,1,1),(-1,1,1)]]
    ob=mesh(name,vs,[(3,2,1,0),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7),(4,5,6,7)],[material]); ob.location=(x*cos(angle)-y*sin(angle),x*sin(angle)+y*cos(angle),z); ob.rotation_euler.z=angle
    if bevel:
        m=ob.modifiers.new('Weiche Kanten','BEVEL'); m.width=bevel; m.segments=2
        ob.modifiers.new('Lichtflaechen','WEIGHTED_NORMAL')
    return ob

# Three dominant wood colours, with narrow bevels for crisp highlights.
import bmesh
body=mat('Schaft Dunkelbraun','59351F'); trim=mat('Schnitzerei Goldbraun','B47736'); crown=mat('Kopf Kastanienbraun','965025')
for m in (body,trim,crown):
    m.node_tree.nodes.get('Principled BSDF').inputs['Roughness'].default_value=.52
# Square tapered shaft, flat faces and small edge highlights.
handle=profile('Massiver konischer Vierkantschaft',[(0,.059),(.80,.115),(.87,.123)],square,[body,body,body],.004)
detail_box('Fusskante',0,0,.025,.135,.135,.035,body,bevel=.003)
# V15 eight-block layout, true cubes, all aligned to world axes.
# Keep top at .995 to preserve the existing fire position.
size=.160
for i,(x,y) in enumerate([(.175,0),(.123,.123),(0,.175),(-.123,.123),(-.175,0),(-.123,-.123),(0,-.175),(.123,-.123)]):
    detail_box('Kopf Wuerfel %02d'%i,x,y,.995-size/2,size,size,size,crown,angle=0,bevel=.004)
# Concealed central support, overlaps the ring and shaft.
detail_box('Kopfkern',0,0,.915,.26,.26,.16,crown,bevel=.003)
detail_box('Glutbett',0,0,1.002,.29,.29,.018,coal,bevel=.002)
# Compact square spiral, broad ribbon with a square opening and short tail.
# Fit the relief to the tapered face; no floating ornaments.
path=[(-2,-3),(-2,-2),(-2,-1),(-2,0),(-2,1),(-2,2),(-1,2),(0,2),(1,2),(2,2),(2,1),(2,0),(2,-1),(1,-1),(0,-1),(0,0)]
for side in range(4):
    a=side*pi/2; u=.027; uz=.035; occupied=set(path)|{(-2,z) for z in range(-5,-3)}; vs=[]; fs=[]; lut={}
    for x,z in sorted(occupied):
        for dx,dy,dz,corners in [(-1,0,0,[(0,0,0),(0,0,1),(0,1,1),(0,1,0)]),(1,0,0,[(1,0,0),(1,1,0),(1,1,1),(1,0,1)]),(0,-1,0,[(0,0,0),(1,0,0),(1,0,1),(0,0,1)]),(0,1,0,[(0,1,0),(0,1,1),(1,1,1),(1,1,0)]),(0,0,-1,[(0,0,0),(0,1,0),(1,1,0),(1,0,0)]),(0,0,1,[(0,0,1),(1,0,1),(1,1,1),(0,1,1)])]:
            if dy==0 and (x+dx,z+dz) in occupied: continue
            face=[]
            for i,j,k in corners:
                key=(x+i,j,z+k)
                if key not in lut:
                    zz=.65+(key[2]-.5)*uz
                    radius=.059+.056*zz/.80
                    lut[key]=len(vs); vs.append(((key[0]-.5)*u,-radius-.019+key[1]*.024,zz))
                face.append(lut[key])
            fs.append(face)
    ob=mesh('Kompakter Quadratschnörkel',vs,fs,[trim]); ob.rotation_euler.z=a
    bm=bmesh.new(); bm.from_mesh(ob.data); bmesh.ops.dissolve_limit(bm,angle_limit=.001,verts=list(bm.verts),edges=list(bm.edges)); bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces)); bm.to_mesh(ob.data); bm.free(); ob.data.update()
    m=ob.modifiers.new('Schmale Glanzkante','BEVEL'); m.width=.0025; m.segments=2
    ob.modifiers.new('Flache Lichtflaechen','WEIGHTED_NORMAL')
# Continuous carved ribbon around the four faces, connected to the spiral tails.
# The raised band is a single closed mesh, not four disconnected strips.
zs=(.455,.479); vs=[]
for z in zs:
    r=.059+.056*z/.80
    for offset in (.017,-.004):
        vs.extend((x*(r+offset),y*(r+offset),z) for x,y in square)
fs=[]
for j in range(4):
    k=(j+1)%4
    fs.extend([(j,k,8+k,8+j),(4+k,4+j,12+j,12+k),(8+j,8+k,12+k,12+j),(k,j,4+j,4+k)])
ob=mesh('Durchgehendes Schnitzband',vs,fs,[trim])
m=ob.modifiers.new('Schmale Glanzkante','BEVEL'); m.width=.002; m.segments=2
ob.modifiers.new('Flache Lichtflaechen','WEIGHTED_NORMAL')
# Restrained stylised wood grain: two broad stepped inlays on each face.
# Flat colour fields, not thin spikes or detached decorative cubes.
grain_light=mat('Holzmaserung warm','80502D')
grain_dark=mat('Holzmaserung dunkel','422819')
for material in (grain_light,grain_dark):
    material.node_tree.nodes.get('Principled BSDF').inputs['Roughness'].default_value=.58
# Each outline is a single broad angular ribbon, fitted to the tapered shaft.
grain_shapes=[([(-.047,.085),(-.025,.085),(-.025,.21),(-.014,.21),(-.014,.38),(-.035,.38),(-.035,.245),(-.047,.245)],grain_light), ([(.025,.13),(.045,.13),(.045,.29),(.057,.29),(.057,.445),(.037,.445),(.037,.32),(.025,.32)],grain_dark)]
for side in range(4):
    for index,(points,material) in enumerate(grain_shapes[1:]):
        n=len(points)
        verts=[(x,-(.059+.056*z/.80)-depth,z) for depth in (.0015,-.002) for x,z in points]
        faces=[tuple(range(n)),tuple(reversed(range(n,2*n)))]+[(j,(j+1)%n,(j+1)%n+n,j+n) for j in range(n)]
        ob=mesh('Breite Holzmaserung %d %d'%(side,index),verts,faces,[material]); ob.rotation_euler.z=side*pi/2
        bm=bmesh.new(); bm.from_mesh(ob.data); bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces)); bm.to_mesh(ob.data); bm.free(); ob.data.update()
        mod=ob.modifiers.new('Feine Lichtkante','BEVEL'); mod.width=.0008; mod.segments=2
        ob.modifiers.new('Flache Lichtflaechen','WEIGHTED_NORMAL')
# Fixed voxel lattice. Every visible cell is face-connected to the base.
fire_mats=[mat('Feuer Gelb','FFD34C',.55),mat('Feuer Gold','FF9A20',.43),mat('Feuer Orange','FF3008',.40),mat('Feuer Rot','F51008',.44),mat('Feuer Dunkelrot','BC0C08',.34)]
meshes=[]
for i,m in enumerate(fire_mats):
    me=bpy.data.meshes.new('Feuerwuerfel_%d'%i); me.from_pydata([(x*.5,y*.5,z*.5) for x,y,z in [(-1,-1,-1),(1,-1,-1),(1,1,-1),(-1,1,-1),(-1,-1,1),(1,-1,1),(1,1,1),(-1,1,1)]],[],[(3,2,1,0),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7),(4,5,6,7)]); me.materials.append(m); me.update(); meshes.append(me)
CELL=.046
# 24 distinct poses, each held for three frames. A solid central column and
# overlapping filled layers guarantee no holes, even as the silhouette changes.
def pose(k):
    t=2*pi*k/24; cells=set()
    height=12+round(1.1*sin(3*t)+.8*cos(5*t))
    for z in range(height):
        h=z/12
        r=max(.65,3.5*(1-min(h,1))**.7+.4+.45*sin(3*t-z*.65))
        cx=round(h*(1.5*sin(2*t-z*.52)+.8*cos(5*t+z*.3)))
        cy=round(h*(1.5*cos(3*t-z*.39)+.7*sin(4*t+z*.5)))
        for x in range(-5,6):
            for y in range(-5,6):
                if abs(x-cx)**1.65+abs(y-cy)**1.65 <= r**1.65: cells.add((x,y,z))
        for x in range(min(0,cx),max(0,cx)+1): cells.add((x,0,z))
        for y in range(min(0,cy),max(0,cy)+1): cells.add((cx,y,z))
    # Short tongues erupt from different sides, with connected roots.
    for j in range(4):
        angle=j*pi/2+.65*sin(2*t+j)+.35*cos(5*t-j)
        start=3+round(1.4*sin(3*t+j*2))
        length=3+round(1.2*cos(4*t+j*1.7))
        reach=2+round(1.2*sin(5*t+j*2.2))
        for q in range(length):
            z=min(height-1,start+q)
            x=round(cos(angle)*(2+reach*sin(pi*(q+.5)/length)))
            y=round(sin(angle)*(2+reach*sin(pi*(q+.5)/length)))
            for u in range(min(0,x),max(0,x)+1): cells.add((u,0,z))
            for v in range(min(0,y),max(0,y)+1): cells.add((x,v,z))
            if q<length-1:
                cells.add((x-(1 if x>0 else -1 if x<0 else 0),y,z))
    for z in (0,1):
        for x in range(-4,5):
            for y in range(-4,5):
                # Stable central bed, with a gently flickering outer rim.
                rim=abs(x)+abs(y)
                wave=sin(2*t+x*.8+y*.65+z*.9)+.35*cos(3*t-y*.7)
                if rim<=5 or (rim==6 and wave>-.25) or (z==1 and rim==7 and wave>1.05):
                    cells.add((x,y,z))
    return cells
poses=[pose(k) for k in range(24)]
# Verify face connectivity in every pose before creating animation.
for cells in poses:
    seen={(0,0,0)}; todo=list(seen)
    while todo:
        x,y,z=todo.pop()
        for dx,dy,dz in ((1,0,0),(-1,0,0),(0,1,0),(0,-1,0),(0,0,1),(0,0,-1)):
            n=(x+dx,y+dy,z+dz)
            if n in cells and n not in seen: seen.add(n); todo.append(n)
    assert seen==cells, 'Disconnected flame'
# Animate colour as well as occupancy using mutually exclusive fixed-colour cubes.
# The hot core moves sideways and sends irregular pulses upward.
def cell_color(x,y,z,k):
    t=2*pi*k/24
    cx=.65*sin(2*t-z*.65)+.30*cos(3*t-z*.9)
    cy=.65*cos(2*t-z*.55)+.25*sin(3*t-z*.7)
    if z>=5:
        cx=1.15*sin(2*t-z*.65)+.55*cos(5*t-z*.9)
        cy=1.1*cos(3*t-z*.55)+.45*sin(4*t-z*.7)
    d=abs(x-cx)+abs(y-cy)
    pulse=sin(3*t-z*1.1)+.45*cos(5*t-z*.8+x*.7+y*.4)
    if z<3 and d<3.1+.45*pulse: return 0
    if z<5 and d<3.3+.55*pulse: return 1
    if z<7 and d<3.5+.65*pulse: return 2
    return 3 if z<10 else 4
for x,y,z in sorted(set.union(*poses)):
    colors=[cell_color(x,y,z,k) if (x,y,z) in p else -1 for k,p in enumerate(poses)]
    for color in sorted(set(colors)-{-1}):
        ob=bpy.data.objects.new('Feuer_%d_%d_%d_%d'%(x,y,z,color),meshes[color]); asset.objects.link(ob)
        ob.location=(x*CELL,y*CELL,1.012+CELL*(z+.5))
        states=[c==color for c in colors]
        if all(states): ob.scale=(CELL,)*3; continue
        for f in range(1,74):
            visible=states[((f-1)//3)%24]; ob.scale=(CELL if visible else 0,)*3
            ob.keyframe_insert(data_path='scale',frame=f,group='Voxel Feuer')
        action=ob.animation_data.action
        curves=getattr(action,'fcurves',None)
        if curves is None:
            curves=[fc for layer in action.layers for strip in layer.strips for bag in strip.channelbags for fc in bag.fcurves]
        for fc in curves:
            for key in fc.keyframe_points: key.interpolation='CONSTANT'
# Discrete rising embers, detached only above the solid flame.
for j in range(9):
    rng=random.Random(812+j)
    period=24
    offset=j*8
    lifetime=rng.randint(5,9)
    angle=rng.uniform(0,2*pi)
    size=rng.choice((.019,.024,.030))
    ob=bpy.data.objects.new('Funke_%02d'%j,meshes[3 if j%3 else 2]); asset.objects.link(ob)
    for f in range(1,74):
        phase=((f-1)//3-offset//3)%period
        active=phase<lifetime
        z=1.012+CELL*(12.5)+phase*.037
        r=.025+phase*.017
        ob.location=(round(cos(angle+.28*sin(phase*.8+j))*r/.023)*.023,round(sin(angle+.28*sin(phase*.8+j))*r/.023)*.023,round(z/.023)*.023)
        ob.scale=(size if active else 0,)*3
        ob.keyframe_insert(data_path='location',frame=f,group='Funken')
        ob.keyframe_insert(data_path='scale',frame=f,group='Funken')
    action=ob.animation_data.action
    curves=getattr(action,'fcurves',None)
    if curves is None:
        curves=[fc for layer in action.layers for strip in layer.strips for bag in strip.channelbags for fc in bag.fcurves]
    for fc in curves:
        for key in fc.keyframe_points: key.interpolation='CONSTANT'
# Export only the asset, not the preview camera or lamps.
scene.frame_set(1)
bpy.ops.object.select_all(action='DESELECT')
for ob in asset.objects: ob.select_set(True)
bpy.context.view_layer.objects.active=handle
bpy.ops.export_scene.gltf(filepath=str(OUT/'Sonnenhain_Fackel_V22.glb'),export_format='GLB',use_selection=True,export_animations=True,export_animation_mode='SCENE',export_frame_range=True,export_force_sampling=False,export_apply=True)
# Preview lighting, not part of the GLB. Godot light can be added separately.
def light(name,kind,loc,energy,color,size):
    d=bpy.data.lights.new(name,kind); d.energy=energy; d.color=color
    if kind=='AREA': d.shape='DISK'; d.size=size
    else: d.shadow_soft_size=size
    ob=bpy.data.objects.new(name,d); preview.objects.link(ob); ob.location=loc
    if kind=='AREA': ob.rotation_euler=(Vector((0,0,.7))-ob.location).to_track_quat('-Z','Y').to_euler()
    return ob
light('Vorschau_Key','AREA',(2,-3,4),380,(1,.85,.65),2.0)
light('Vorschau_Fill','AREA',(-3,-1,2),65,(.65,.78,1),3)
lamp=light('Feuerlicht','POINT',(0,0,1.18),13,(1,.37,.08),.25)
for f in range(1,74,4):
    t=2*pi*(f-1)/72; lamp.data.energy=13+2*sin(3*t)+1.5*sin(5*t); lamp.data.keyframe_insert(data_path='energy',frame=f)
camd=bpy.data.cameras.new('Vorschau_Kamera'); cam=bpy.data.objects.new('Vorschau_Kamera',camd); preview.objects.link(cam); cam.location=(2.5,-4,2.2); cam.rotation_euler=(Vector((0,0,1.0))-cam.location).to_track_quat('-Z','Y').to_euler(); camd.type='ORTHO'; camd.ortho_scale=2.5; scene.camera=cam
scene.world=bpy.data.worlds.new('Vorschau_Welt'); scene.world.use_nodes=True; scene.world.node_tree.nodes['Background'].inputs[0].default_value=(.12,.15,.19,1); scene.world.node_tree.nodes['Background'].inputs[1].default_value=.5
scene.render.resolution_x=900; scene.render.resolution_y=900; scene.render.resolution_percentage=100
scene.frame_end=72
scene.frame_set(1)
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type=='VIEW_3D':
            area.spaces.active.shading.type='MATERIAL'
            area.spaces.active.shading.use_scene_lights=True
            area.spaces.active.shading.use_scene_world=True
bpy.ops.wm.save_as_mainfile(filepath=str(OUT/'Sonnenhain_Fackel_V22.blend'))
print('Fertig:',OUT)
