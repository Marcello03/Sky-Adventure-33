"""Blender 5.3 • in einer neuen leeren Datei ausführen. F12 für die Vorschau.
Bild 1 intakt, 25 / 45 / 68 Bruch, 80 Fund, 100 abgebaut.
Die Weltkoordinaten vor dem Abrunden bestimmen die Projektion (1 m pro Block)."""
import bpy, numpy as np, random, math
from mathutils import Vector
from pathlib import Path
B=bpy
out=Path(__file__).resolve().parent if '__file__' in globals() and Path(__file__).is_file() else Path.home()
s=B.data.scenes.new('Stein • Bruchstudie V5')
B.context.window.scene=s
s.render.engine='CYCLES'
s.cycles.samples=8
s.cycles.use_denoising=True
s.render.resolution_x=1280
s.render.resolution_y=900
s.render.resolution_percentage=100
s.view_settings.view_transform='Khronos PBR Neutral'
s.world=B.data.worlds.new('Himmelsblau')
s.world.use_nodes=True
s.world.node_tree.nodes.get('Background').inputs[0].default_value=(.26,.49,.81,1)
s.frame_end=110
s.render.fps=24
rng=random.Random(321)
R=rng.uniform
def smooth(x):
    t=np.clip(x,0,1)
    return t*t*(3-2*t)
def plates(floor):
    if floor:
        used=set()
        for j in range(12):
            for i in range(12):
                if (i,j) in used: continue
                choices=[(2,1),(1,2),(2,2),(1,1),(2,1),(3,1),(2,2)]
                rng.shuffle(choices)
                for a,b in choices:
                    cells={(x,y) for x in range(i,i+a) for y in range(j,j+b)}
                    if i+a<=12 and j+b<=12 and not cells&used: break
                used.update(cells)
                yield i*.5+.19,j*.5+.24,a*.5,b*.5
    else:
        for j in range(6):
            left=R(0,6)
            widths=np.array([R(.84,1.85) for _ in range(4)])
            for span in widths*6/sum(widths):
                h=R(.365,.625)
                for y,t in [(j,h),(j+h,1-h)]:
                    cut=R(.31,.69)*span
                    if span>1.48 or rng.random()<.36:
                        yield left,y,cut,t
                        yield left+cut,y,span-cut,t
                    else: yield left,y,span,t
                left+=span

def paint(floor):
    n=2304
    a=np.ones((n,n,4),np.float32)
    line=(np.arange(n,dtype=np.float32)+.5)*6/n
    # Settlement is shared by the neighbouring stones. Periodic lattice
    # offsets close across the texture edges, including the four corners.
    wear_rng=random.Random(522 if floor else 201)
    rand=wear_rng.uniform
    chips=random.Random(679)
    def field(count,amp):
        grid=np.array([[rand(-amp,amp) for i in range(count)] for j in range(count)],np.float32)
        t=line*count/6
        i=t.astype(int)
        f=(t-i).astype(np.float32)
        g=grid[:,i]*(1-f)+grid[:,(i+1)%count]*f
        return g[i]*(1-f[:,None])+g[(i+1)%count]*f[:,None]
    shift_x=field(9,.094)+field(19,.019)
    shift_y=field(10,.077 if floor else .055)+field(18,.014)
    age=field(4,1)
    relief=np.zeros((n,n),np.float32)
    spiral=random.Random(71)
    J=spiral.uniform
    def rounded(a,b,r=.038):
        return np.minimum(a,b)-.25/r*np.maximum(r-np.abs(a-b),0)**2
    filled=np.zeros((n,n),bool)
    for left,lo,w,h in plates(floor):
        cols=np.flatnonzero((line-left+.14)%6<w+.28)
        ids=np.flatnonzero((line-lo+.14)%6<h+.28)
        window=np.ix_(ids,cols)
        X=(line[None,cols]+shift_x[window]-left)%6
        Y=(line[ids,None]+shift_y[window]-lo)%6
        inside=(X<w)&(Y<h)
        yid,xid=np.nonzero(inside)
        iy,ix=ids[yid],cols[xid]
        filled[iy,ix]=True
        x,y=X[inside],Y[inside]
        u,v=x/w,y/h
        wear=float(np.clip(.37+.77*age[iy,ix].mean()+rand(-.23,.23),0,1))
        # A tapered gap along a settled edge and larger chips on old patches.
        d=np.minimum(x,w-x)
        for along,edge in [(u,y),(v,x),(u,h-y),(v,w-x)]:
            gap=rand(.0,.008)+wear*rand(.008,.058)*abs(along-rand(.05,.95))
            if rand(0,1)<.12+.54*wear:
                t=along-rand(.04,.96)
                cut=rand(.022,.058)+wear*rand(.013,.082)
                slope=np.maximum(t*rand(.45,1.6),-t*rand(.38,1.32))
                style=chips.random()
                if style<.29:
                    loss=np.maximum(0,cut-slope)
                elif style<.63:
                    loss=np.clip(cut-.74*slope,0,.38*cut)
                else:
                    loss=np.clip(cut-slope*1.33,0,.73*cut)
                    loss+=np.clip(.047-abs(t-.041),0,.021)
                if wear>.20 and chips.random()<.89:
                    gap=gap+loss
            d=rounded(d,edge-gap)
        for X in (x,w-x):
            for Y in (y,h-y):
                d=rounded(d,(X*R(.74,1.36)+Y-R(.013,.090)*( .75+1.38*wear))*.73)
        L=R(.87,1.13)+.051*v+.021*np.sin(4*u+v*3)
        L+=R(-.064,.071)*smooth((v-R(.2,.72)+u*R(-.36,.36))/.057)
        L+=.038*smooth((u-v*.45-.53)/.04)
        L-=.16*(1-smooth(d/.035))
        L+=.19*np.exp(-((d-.017)/.011)**2)*(1-v+u)*.48
        height=.76*smooth((d+.008)/.043)+.11*smooth(d/.095)
        if floor:
            L=L*smooth((d+.002)/.019)+.73*(1-smooth((d+.002)/.019))
            if rng.random()<.25:
                # Rotate the plate and its dimensions together. The stroke
                # always begins beyond the actual edge, even on long slabs.
                X,Y=x-w*.5,y-h*.5
                W,H=w,h
                for _ in range(rng.randrange(4)):
                    X,Y,W,H=Y,-X,H,W
                scale=min(W,H)*rand(.8,1.04)
                X,Y=X/scale,Y/scale
                # Mirror, bend and taper the channel while keeping its mouth open.
                if spiral.getrandbits(1): Y=-Y
                Y=Y+J(-.055,.055)*np.sin(6*X+J(0,6))+J(-.07,.07)*X
                X=X+J(-.044,.044)*np.cos(7*Y+J(0,6))
                bend=J(.06,.15)
                anchors=np.array([(-W/(2*scale)-.25,J(-.34,-.13)),
                    (J(.19,.32),J(-.33,-.25)),(J(.22,.33),J(.21,.32)),
                    (J(-.32,-.18),J(.22,.31)),(J(-.30,-.18),J(-.064,.025)),
                    (J(.015,.085),J(-.045,.075))])
                path=[anchors[0]]
                for prev,p,nxt in zip(anchors,anchors[1:],anchors[2:]):
                    a0=p+(prev-p)*min(.39,bend/np.linalg.norm(prev-p))
                    a1=p+(nxt-p)*min(.39,bend/np.linalg.norm(nxt-p))
                    for t in np.linspace(0,1,8):
                        path.append((1-t)**2*a0+2*t*(1-t)*p+t*t*a1)
                path.append(anchors[-1])
                radius=rand(.073,.096)
                D=1
                for k,((p,q),(m,l)) in enumerate(zip(path,path[1:])):
                    t=np.clip(((X-p)*(m-p)+(Y-q)*(l-q))/((m-p)**2+(l-q)**2),0,1)
                    width=radius*(1.20-.54*(k+t)/(len(path)-1))
                    D=np.minimum(D,np.hypot(X-p-t*(m-p),Y-q-t*(l-q))-width)
                ink=smooth((-D+.009)/.032)
                L=L*(1-ink)+.669*ink
                height*=1-.55*smooth((.014-D)/.053)
            col=[R(.166,.207),.505,R(.329,.401)]
        else:
            for along,edge in [(u,y),(v,x),(u,h-y),(v,w-x)]:
                if rng.random()<.58:
                    taper=np.maximum(0,1-np.abs(along-R(.02,.98))/R(.22,.68))
                    g=edge-R(.014,.040)*(.56+wear)*taper**.75
                    L-=.41*smooth(-g/.011)
                    L+=.24*np.exp(-((g-.011)/.012)**2)*taper
            if rng.random()<.43:
                z=y if rng.random()<.5 else h-y
                b=x-R(.14,.86)*w-z*R(-.7,.7)
                dep=R(.085,.17)
                # A chunky chipped notch with one bright cut plane.
                if dep>.109 and wear>.17:
                    t=z/dep
                    half=.054*np.maximum(0,1-t)**.68
                    cut=half-abs(b)
                    height*=1-.65*smooth((cut+.012)/.029)
                    L-=.43*smooth(cut/.011)
                    L+=.28*smooth((.026-abs(b-half-.009))/.018)*smooth((1-t)*3)
            col=[R(.12,.166),.408,R(.356,.432)]
        bed=(.71-.20*wear) if floor else (.72-.32*wear)
        L=bed+(L-bed)*smooth((d+.005)/.012)
        relief[iy,ix]=height
        a[iy,ix,:3]=L[:,None]*np.array(col)
    assert filled.all(), "Lücke im Steinverband"
    img=B.data.images.new('Platten' if floor else 'Felslagen',n,n,float_buffer=True)
    img.pixels.foreach_set(a.ravel())
    img.pack()
    # Wrap the smoothing kernel at the tile edges.
    for axis in (0,1):
        relief=sum(np.roll(relief,i,axis)*w for i,w in enumerate([1,4,6,4,1],-2))/16
    depth=B.data.images.new(img.name+' • Relief',n,n,float_buffer=True)
    depth.colorspace_settings.name='Non-Color'
    a[:,:,:3]=relief[:,:,None]
    depth.pixels.foreach_set(a.ravel())
    depth.pack()
    return img,depth
def material(name,col,texture=None):
    m=B.data.materials.new(name)
    m.diffuse_color=(*col,1)
    m.use_nodes=True
    nodes=m.node_tree.nodes
    bs=nodes.get('Principled BSDF')
    bs.inputs[0].default_value=(*col,1)
    bs.inputs['Roughness'].default_value=.77
    if texture:
        node=nodes.new('ShaderNodeTexImage')
        node.image,depth=texture
        height=nodes.new('ShaderNodeTexImage')
        height.image=depth
        height.location=(-740,-50)
        height.interpolation='Cubic'
        bump=nodes.new('ShaderNodeBump')
        bump.location=(-340,-85)
        bump.inputs['Strength'].default_value=.76
        bump.inputs['Distance'].default_value=.015
        m.node_tree.links.new(height.outputs[0],bump.inputs['Height'])
        m.node_tree.links.new(bump.outputs[0],bs.inputs['Normal'])
        node.location=(-420,300)
        m.node_tree.links.new(node.outputs[0],bs.inputs[0])
    return m
rock=material('Stein • Mint',(.12,.46,.42),paint(True))
wall=material('Stein • Lagune',(.13,.4,.4),paint(False))
rng.seed(827)
inner=material('Bruch • Petrol',(.046,.215,.26))
deep=material('Tiefe',(.013,.075,.103))
def group(name):
    c=B.data.collections.new(name)
    s.collection.children.link(c)
    return c
def solid(name,poly,low,high,mat,bevel=.015,side=None):
    n=len(poly)
    vs=[(x,y,z) for z in (low,high) for x,y in poly]
    faces=[tuple(reversed(range(n))),tuple(range(n,2*n))]+[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]
    me=B.data.meshes.new(name)
    center=Vector((sum(x for x,y in poly)/n,sum(y for x,y in poly)/n,(low+high)/2))
    me.from_pydata([Vector(v)-center for v in vs],[],faces)
    me.update()
    ob=B.data.objects.new(name,me)
    collection.objects.link(ob)
    ob.location=center
    me.materials.append(mat)
    if mat==rock and side is None: side=wall
    if side: me.materials.append(side)
    uv=me.uv_layers.new()
    for face in me.polygons:
        if side and face.index!=1: face.material_index=1
        for i in face.loop_indices:
            x,y,z=vs[me.loops[i].vertex_index]
            uv.data[i].uv=((x+.5)/6,(y+.5)/6) if face.index<2 else ((x+y+.5)/6,z/6)
    if bevel==0: return ob
    b=ob.modifiers.new('Kantenschliff','BEVEL')
    b.width=bevel
    b.segments=7
    b.harden_normals=True
    ob.modifiers.new('Flächenlicht','WEIGHTED_NORMAL')
    return ob
def box(name,x,y,z,w,h,t,mat=rock,b=.030):
    return solid(name,[(x,y),(x+w,y),(x+w,y+h),(x,y+h)],z,z+t,mat,b)
def show(o,start,end):
    for frame,val in [(1,True),(start,False),(end+1,True)]:
        o.hide_render=o.hide_viewport=val
        for prop in ['hide_render','hide_viewport']: o.keyframe_insert(prop,frame=frame)
collection=group('01 • Felsband und Boden')
for x,y,w,h in [(-3.5,-2.5,7,2),(-3.5,.5,7,2),(-3.5,-.5,3,1),(.5,-.5,3,1)]:
    box('Boden',x,y,-1,w,h,1,rock,0)
box('Schacht',-.5,-.5,-1.02,1,1,.02,deep,0)
box('Wand',-3.5,1.5,0,7,1,2)
box('Absatz',-3.5,.5,0,2,1,1)
box('Pfeiler',1.5,.5,0,1,1,2)
collection=group('02 • Einzelblock und Fund')
stone=box('Stein • intakt',-.5,-.5,-1,1,1,1,rock,0)
show(stone,1,19)
drop=box('Stein • Fund',-.5,-.5,-1,1,1,1,rock,.051)
show(drop,78,98)
def key(o,frame):
    for prop in ['location','rotation_euler','scale']: o.keyframe_insert(prop,frame=frame)
for f,z,scale,angle in [(78,-.12,.42,0),(82,.72,.82,.26),(88,.57,.63,.65),(98,.36,.015,1.5)]:
    drop.location=(max(0,f-88)*.08,-max(0,f-88)*.15,z)
    drop.rotation_euler=(angle*.65,angle*.43,angle)
    drop.scale=(scale,)*3
    key(drop,f)
collection=group('03 • Bruchstücke')
# Voronoi cells keep the original top projection as the slab separates.
sites=[Vector(((i+R(.15,.85))/3-.5,(j+R(.15,.85))/3-.5)) for i in range(3) for j in range(3)]
for p in sites:
    poly=[Vector(v) for v in [(-.5,-.5),(.5,-.5),(.5,.5),(-.5,.5)]]
    for q in sites:
        if p==q: continue
        cut=[]
        for a,b in zip(poly,poly[1:]+poly[:1]):
            u=(a-(p+q)/2).dot(q-p)
            v=(b-(p+q)/2).dot(q-p)
            if u<=0: cut.append(a)
            if (u<0)!=(v<0): cut.append(a.lerp(b,u/(u-v)))
        poly=cut
    o=solid('Scholle',poly,-.32,0,rock,.013,inner)
    show(o,20,77)
    start=o.location.copy()
    depth=.24-.36*p.length+R(.015,.086)
    tilt=Vector((R(-.36,.36),R(-.32,.32),R(-.06,.06)))
    for f,m in [(20,.12),(36,.12),(39,.45),(56,.45),(59,1),(77,1)]:
        o.scale=(1-.13*m,1-.13*m,1)
        o.location=start-Vector((0,0,m*depth))
        o.rotation_euler=tilt*m
        key(o,f)
collection=group('04 • Splitter')
for f in [20,39,59,78]:
    for i in range(23):
        w=R(.017,.074)
        o=box('Splitter',0,0,0,w,w,w,inner if i%3 else rock,.003)
        show(o,f,f+13)
        x,y=R(-.37,.37),R(-.37,.37)
        for t,h in [(0,0),(5,R(.14,.46)),(13,-.02)]:
            o.location=(x*(1+t*.14),y*(1+t*.14),h)
            o.rotation_euler=(t*.34,i,t*.23)
            o.scale=(1-t/14,)*3
            key(o,f+t)
collection=group('05 • Studio')
def aim(o,xyz,target):
    o.location=xyz
    o.rotation_euler=(Vector(target)-Vector(xyz)).to_track_quat('-Z','Y').to_euler()
cam=B.data.objects.new('Ansicht',B.data.cameras.new('Objektiv'))
collection.objects.link(cam)
s.camera=cam
cam.data.lens=52
aim(cam,(2.55,-4.8,3.55),(0,0,.34))
sun=B.data.objects.new('Morgensonne',B.data.lights.new('Sonne','SUN'))
collection.objects.link(sun)
sun.data.energy=3.3
sun.data.color=(1,.92,.67)
sun.data.angle=.19
aim(sun,(-4,-2,6),(0,0,0))
for f,title in [(1,'Intakt'),(20,'1'),(39,'2'),(59,'3'),(78,'4'),(83,'Fund'),(100,'Abgebaut')]:
    s.timeline_markers.new(title,frame=f)
s.frame_set(83)
for area in B.context.screen.areas:
    if area.type=='VIEW_3D':
        v=area.spaces.active
        v.region_3d.view_perspective='CAMERA'
        v.overlay.show_overlays=False
        v.shading.color_type='TEXTURE'
        v.shading.light='STUDIO'
        v.shading.type='MATERIAL'
if B.app.background:
    B.data.texts.load(str(Path(__file__).resolve()))
    B.ops.wm.save_as_mainfile(filepath=str(out/'Stein.blend'),compress=True)
    for f in (2,1,83,30,50,70,103,3):
        s.frame_set(f)
        if f==1:
            aim(cam,(.91,-4.95,2.32),(0,.55,.4))
            s.render.resolution_percentage=100
        elif f==2:
            aim(cam,(.4,-2.15,3.4),(0,-.25,0))
            s.render.resolution_percentage=100
        elif f==3:
            aim(cam,(-.86,-2.55,1.74),(0,-.46,0))
            aim(sun,(-6,1,2.9),(0,0,0))
            s.render.resolution_percentage=100
        elif f==83:
            aim(cam,(2.55,-4.8,3.55),(0,0,.34))
            s.render.resolution_percentage=100
        else:
            aim(cam,(1.35,-1.6,1.96),(0,0,-.06))
            s.render.resolution_percentage=60
        s.render.filepath=str(out/('Bild%02d.png'%f))
        B.ops.render.render(write_still=True)
