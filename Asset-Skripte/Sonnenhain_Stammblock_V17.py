"""Blender 4.x: modular 1m trunk segment, preview and GLB export."""
import bpy, math, random
from pathlib import Path
from datetime import datetime
from mathutils import Vector
OUT=Path.home()/'Desktop'/'Sonnenhain_Assets'/'Stammblock_V17'/datetime.now().strftime('%Y%m%d_%H%M%S')
OUT.mkdir(parents=True,exist_ok=True)
scene=bpy.data.scenes.new('Sonnenhain_Stammblock_V17'); bpy.context.window.scene=scene
asset=bpy.data.collections.new('Stammblock'); scene.collection.children.link(asset)
def mat(name,h):
    c=[int(h[i:i+2],16)/255 for i in (0,2,4)]; c=tuple(v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4 for v in c)+(1,)
    m=bpy.data.materials.new(name); m.diffuse_color=c; m.use_nodes=True
    bs=m.node_tree.nodes.get("Principled BSDF"); bs.inputs["Base Color"].default_value=c; bs.inputs["Roughness"].default_value=.85
    m.roughness=.85
    return m
mats=[mat(n,h) for n,h in [('Rinde','99663C'),('Rinde Licht','BC874F'),('Rinde Schatten','65422C'),('Faser','815333'),('Splintholz','D6A269'),('Kernholz','BA8047'),('Jahresring','A36A3D')]]
def mesh(name,v,f,ids,bevel=0):
    me=bpy.data.meshes.new(name); me.from_pydata(v,[],f); me.update(); ob=bpy.data.objects.new(name,me); asset.objects.link(ob)
    for m in mats: me.materials.append(m)
    for p,i in zip(me.polygons,ids): p.material_index=i
    if bevel:
        mod=ob.modifiers.new('Feine Lichtkanten','BEVEL'); mod.width=bevel; mod.segments=2
        ob.modifiers.new('Gewichtete Normalen','WEIGHTED_NORMAL')
    return ob
# Sonnenhain's own bark: staggered, chunky plates with sunken splits.
# Work in a continuous unwrapped circumference. Face boundaries are not seams.
N=8; U=40; L=96; M=N*U
outline=[(.379*math.cos(-5*math.pi/8+i*math.pi/4),.379*math.sin(-5*math.pi/8+i*math.pi/4)) for i in range(N)]
FACE=math.dist(outline[0],outline[1])
def sat(x): return max(0.,min(1.,x))
def ease(x):
    x=sat(x); return x*x*(3-2*x)

# Four individually shaped layouts. Coordinates are in face widths and meters.
# Each major plate is a broad, irregular surface, not a raised line.
# Some deliberately cross the face borders; a few overlap like old bark scales.
layouts=[
    [
        ([(-.17,.07),(.44,.08),(.58,.18),(.48,.32),(.63,.42),(.56,.67),(.27,.74),(.21,.90),(-.13,.96),(-.27,.78),(-.14,.53),(-.26,.31)], .023,.18),
        ([(.56,.03),(1.07,.05),(1.16,.19),(.94,.30),(.98,.47),(.70,.53),(.68,.37),(.55,.29),(.66,.16)], .009,-.05),
        ([(.62,.70),(.89,.60),(1.15,.68),(1.04,.83),(.96,.97),(.52,.98),(.49,.83)], .014,.09),
    ],
    [
        ([(-.10,.02),(.37,.04),(.44,.22),(.29,.36),(.36,.53),(.18,.69),(-.09,.73),(-.17,.55),(-.09,.30)], .016,.06),
        ([(.50,.17),(.85,.12),(1.13,.28),(1.10,.49),(.86,.56),(.93,.78),(.72,.91),(.34,.96),(.33,.77),(.51,.66),(.45,.45),(.58,.34)], .026,.18),
        ([(-.12,.82),(.14,.74),(.29,.86),(.24,.99),(-.15,.99)], .010,-.03),
    ],
    [
        ([(-.24,.24),(.03,.13),(.37,.17),(.48,.36),(.37,.46),(.41,.66),(.23,.76),(.04,.70),(-.09,.87),(-.26,.82),(-.20,.54)], .022,.13),
        ([(.44,.01),(.97,.02),(1.14,.22),(.90,.32),(.72,.26),(.59,.40),(.48,.25)], .013,.05),
        ([(.58,.47),(.93,.39),(1.15,.56),(1.04,.77),(.77,.79),(.69,.97),(.37,.99),(.40,.77),(.56,.70)], .020,.09),
    ],
    [
        ([(-.15,.04),(.36,.05),(.52,.13),(.41,.27),(.51,.42),(.34,.57),(.10,.55),(-.05,.69),(-.24,.58),(-.12,.38),(-.23,.22)], .025,.15),
        ([(.58,.12),(.91,.07),(1.16,.22),(1.04,.47),(.87,.52),(.77,.43),(.59,.53),(.65,.34)], .009,-.06),
        ([(.03,.78),(.30,.65),(.49,.73),(.76,.63),(.95,.76),(.87,.95),(.51,.98),(.44,.91),(.15,.99),(-.09,.94)], .019,.08),
    ],
]
# The cuts are flat-sided, tapered polygon wedges, not thickened round strokes.
# Their path follows the long grain, and they end inside the wood.
cuts=[
    [
        [(.55,.09),(.63,.22),(.55,.32),(.78,.40),(.72,.58),(.65,.44),(.43,.35),(.51,.22)],
        [(.16,.59),(.25,.74),(.14,.83),(.10,.94),(.04,.81),(.17,.74)],
        [(.91,.51),(.84,.58),(.72,.62),(.80,.53),(.91,.48)],
    ],
    [
        [(.34,.12),(.49,.24),(.37,.36),(.48,.53),(.30,.62),(.37,.49),(.25,.34),(.42,.23)],
        [(.79,.60),(.92,.72),(.83,.91),(.79,.77),(.72,.71)],
        [(.03,.50),(.14,.56),(.08,.67),(-.03,.72),(.03,.60)],
    ],
    [
        [(.35,.19),(.53,.35),(.42,.47),(.56,.63),(.42,.77),(.44,.64),(.30,.47),(.42,.34)],
        [(.92,.27),(.83,.35),(1.00,.43),(.87,.42),(.73,.35)],
        [(.11,.76),(.23,.86),(.16,.96),(.11,.88),(.03,.83)],
    ],
    [
        [(.50,.11),(.61,.19),(.48,.29),(.63,.43),(.46,.55),(.48,.43),(.36,.29),(.51,.19)],
        [(.05,.55),(.15,.69),(.05,.85),(-.03,.71),(.02,.64)],
        [(.74,.64),(.89,.72),(.85,.84),(.71,.76),(.67,.69)],
    ],
]
# Distinct orientations and phase variations for the opposite half.
variants=[(0,False,False),(1,False,False),(2,False,False),(3,False,False),
          (2,True,True),(0,True,False),(3,True,True),(1,False,True)]
def transformed(poly,side,flip,reverse):
    return [((side+(1-x if flip else x))*FACE, 1-y if reverse else y) for x,y in poly]
def compiled(poly,payload):
    return (min(x for x,y in poly),max(x for x,y in poly),
            min(y for x,y in poly),max(y for x,y in poly),tuple(zip(poly,poly[1:]+poly[:1])),payload)
plates=[]; fissures=[]
for side,(kind,flip,reverse) in enumerate(variants):
    for poly,height,tone in layouts[kind]:
        plates.append(compiled(transformed(poly,side,flip,reverse),(height,tone)))
    for j,poly in enumerate(cuts[kind]):
        fissures.append(compiled(transformed(poly,side,flip,reverse),(.027 if j==0 else .016,.80 if j==0 else .55)))
PER=N*FACE
def polygon_distance(x,y,record):
    x0,x1,y0,y1,edges,payload=record
    # periodic coordinates so the texture is continuous around the trunk
    x += PER*round(((x0+x1)*.5-x)/PER)
    if x<x0-.04 or x>x1+.04 or y<y0-.04 or y>y1+.04: return -.1
    inside=False; d2=1.
    for (a,b),(c,d) in edges:
        if (b>y)!=(d>y) and x<a+(y-b)*(c-a)/(d-b): inside=not inside
        dx=c-a; dy=d-b
        t=sat(((x-a)*dx+(y-b)*dy)/(dx*dx+dy*dy))
        d2=min(d2,(x-a-t*dx)**2+(y-b-t*dy)**2)
    return math.sqrt(d2)*(1 if inside else -1)

def bark(side,u,z):
    x=(side+u)*FACE
    # Broad raised surfaces with a modest chamfer; no round highlight halos.
    h=0.; shade=0.; hi=0.
    for region in plates:
        d=polygon_distance(x,z,region)
        height,tone=region[-1]
        m=ease((d+.004)/.017)
        if height*m>h:
            h=height*m
            hi=max(0.,tone)*m
            shade=max(0.,-tone)*m
    # The actual split is below the base surface. No bright outline painted around it.
    cut=0.; darkness=0.
    for region in fissures:
        d=polygon_distance(x,z,region)
        depth,tone=region[-1]
        g=ease((d+.005)/.012)
        cut=max(cut,depth*g)
        darkness=max(darkness,tone*g)
    # Slightly darker exposed wood in quieter valleys; no random noise.
    shade=max(shade,.13*(1-h/.027),darkness)
    edge=ease(min(z,1-z)/.055)
    # Every segment ends at the exact modular radius, uninterrupted across sides.
    return (h-cut)*edge,shade*edge,hi*edge

v=[]; f=[]; ids=[]; bark_colors={}
def blend(a,b,t): return tuple(x+(y-x)*t for x,y in zip(a,b))
base=mats[0].diffuse_color; dark=mats[2].diffuse_color; light=mats[1].diffuse_color
for k in range(L+1):
    z=k/L
    for side in range(N):
        x,y=outline[side]; X,Y=outline[(side+1)%N]; dx,dy=X-x,Y-y; le=math.hypot(dx,dy)
        for j in range(U):
            u=j/U; r,shade,hi=bark(side,u,z)
            bulge=.016*math.sin(math.pi*u)**2
            bark_colors[len(v)]=blend(blend(base,dark,shade),light,hi)
            # Radial offset gives a continuous displacement at octagon corners.
            px=x+dx*u; py=y+dy*u
            radius=math.hypot(px,py)
            v.append((px+px/radius*r+dy/le*bulge,py+py/radius*r-dx/le*bulge,z))
for k in range(L):
    for j in range(M):
        f.append((k*M+j,k*M+(j+1)%M,(k+1)*M+(j+1)%M,(k+1)*M+j)); ids.append(0)
# Original Sonnenhain end grain: a broad, asymmetric angular growth curl.
# Same warm three-zone palette as V16, new independent contour.
spiral=[(-.85,.12,.010),(-.73,.41,.035),(-.43,.65,.055),(-.12,.72,.026),(.32,.77,.046),(.67,.52,.065),(.78,.13,.042),(.65,-.28,.035),(.37,-.61,.071),(-.05,-.74,.032),(-.49,-.64,.062),(-.68,-.30,.039),(-.47,.04,.025),(-.31,.35,.064),(.10,.49,.039),(.40,.28,.055),(.38,-.10,.041),(.12,-.30,.059),(-.16,-.23,.035),(-.25,.02,.031),(-.06,.18,.049),(.14,.08,.011)]
branches=[
    [(-.43,.65,.052),(-.51,.78,.034),(-.62,.86,.006)],
    [(.67,.52,.053),(.82,.46,.026),(.89,.37,.003)],
    [(.37,-.61,.063),(.42,-.77,.03),(.36,-.91,.006)],
    [(-.49,-.64,.052),(-.62,-.74,.04),(-.75,-.80,.004)],
    [(-.31,.35,.058),(-.33,.50,.023),(-.46,.57,.006)],
    [(.12,-.30,.055),(.11,-.45,.027),(.19,-.51,.003)]
]
main=[(-.73,-.63,.009),(-.45,-.43,.021),(-.19,-.14,.025),(.04,-.03,.020),(.22,.23,.023),(.48,.36,.018),(.77,.63,.006)]
accents=[
    [(-.83,-.19,.005),(-.77,-.38,.013),(-.68,-.48,.005)],
    [(-.16,.85,.005),(.09,.90,.013),(.23,.85,.003)],
    [(.84,-.18,.003),(.78,-.40,.017),(.58,-.55,.004)],
    [(-.45,.16,.005),(-.39,.11,.012),(-.32,.05,.004)],
    [(.04,-.58,.003),(.19,-.57,.013),(.27,-.51,.004)]
]
def field(x,y,path):
    best=10.
    for (a,b,w),(c,d,W) in zip(path,path[1:]):
        dx,dy=c-a,d-b; t=max(0,min(1,((x-a)*dx+(y-b)*dy)/(dx*dx+dy*dy)))
        best=min(best,math.hypot(x-a-t*dx,y-b-t*dy)-(w+(W-w)*t))
    return best
# Broad matte colour regions and shallow carved geometry, no custom shader.
mats.extend([mat('Innenholz Comic','BE935C'),mat('Schnitzgrund','AA804D'),mat('Riss','89623B'),mat('Holzrand','A57543')])
def clamp(t): return max(0,min(1,t))
cap_colors={}
def mix(a,b,t): return tuple(x+(y-x)*t for x,y in zip(a,b))
def soft(t):
    t=clamp(t); return t*t*(3-2*t)
from functools import lru_cache
@lru_cache(maxsize=150000)
def grain_fields(X,Y):
    return min(field(X,Y,p) for p in [spiral]+branches),field(X,Y,main),min(field(X,Y,p) for p in accents)
# Three broad wood zones: dark bark, warm transition wood, light heart.
# Hand-shaped radial boundary, deliberately not a perfect concentric ring.
zone_colors=[mat('Dunkler Rindenrand','795637').diffuse_color,
             mat('Uebergangsholz','A98253').diffuse_color,
             mat('Helles Innenholz','BD945F').diffuse_color]
# The outer growth winding defines the light heartwood boundary.
heart_outline=[(x,y) for x,y,w in spiral[:12]]
spiral_color=mat('Dunkle Holzmaserung','987044').diffuse_color
crack_color=mat('Hauptriss','89623D').diffuse_color
def heart_distance(x,y):
    inside=False; distance=10.
    for (a,b),(c,d) in zip(heart_outline,heart_outline[1:]+heart_outline[:1]):
        if (b>y)!=(d>y) and x < a+(y-b)*(c-a)/(d-b): inside=not inside
        dx,dy=c-a,d-b
        t=clamp(((x-a)*dx+(y-b)*dy)/(dx*dx+dy*dy))
        distance=min(distance,math.hypot(x-a-t*dx,y-b-t*dy))
    return distance if inside else -distance
def cap_color(x,y,scale,top):
    X,Y=x/.382,y/.382
    if not top: X=-X
    ds,dc,da=grain_fields(X,Y)
    c=mix(zone_colors[1],zone_colors[2],soft((heart_distance(X,Y)+.012)/.024))
    c=mix(c,zone_colors[0],soft((scale-.91)/.045))
    fade=soft((1-scale)/.012)
    c=mix(c,mats[10].diffuse_color,.42*soft((.003-da)/.008)*fade)
    c=mix(c,spiral_color,soft((.004-ds)/.009)*fade)
    return mix(c,crack_color,soft((.005-dc)/.010)*soft((1-scale)/.008))
for top in (False,True):
    z=float(top); prev=[(L*M if top else 0)+j for j in range(M)]
    boundary=[v[j][:2] for j in prev]
    def sample(x,y,scale):
        X,Y=x/.382,y/.382
        if not top: X=-X
        ds,dc,da=grain_fields(X,Y)
        fade=clamp((1-scale)/.018)
        depth=max(.0015*soft(-ds/.020),.0022*soft(-dc/.018),.0005*soft(-da/.012))*fade
        tone=0 if scale>.94 else 10 if scale>.84 else 9 if dc<-.012 else 8 if ds<-.012 else 7
        return depth,tone
    for j in prev: cap_colors[j]=cap_color(*v[j][:2],1,top)
    for k in range(1,101):
        scale=1-k/101; cur=[]
        for bx,by in boundary:
            x,y=bx*scale,by*scale; depth,_=sample(x,y,scale)
            cur.append(len(v)); cap_colors[len(v)]=cap_color(x,y,scale,top); v.append((x,y,z-depth if top else z+depth))
        for j in range(M):
            q=(prev[j],prev[(j+1)%M],cur[(j+1)%M],cur[j]); f.append(q if top else q[::-1]);
            x=sum(v[i][0] for i in q)/4; y=sum(v[i][1] for i in q)/4
            ids.append(11)
        prev=cur
    f.append(tuple(prev if top else prev[::-1])); ids.append(11)
capmat=mat('Innenholz - matte Vertexfarben','FFFFFF'); capmat.use_nodes=True
nt=capmat.node_tree; bs=nt.nodes.get('Principled BSDF'); bs.inputs['Roughness'].default_value=.85
vc=nt.nodes.new('ShaderNodeVertexColor'); vc.layer_name='Holzfarbe'; nt.links.new(vc.outputs['Color'],bs.inputs['Base Color']); mats.append(capmat)
body=mesh('Stamm - Rinde und geschnitztes Innenholz',v,f,ids)
# Continuous per-corner colors; keep the matte palette and mesh relief.
attr=body.data.color_attributes.new(name='Holzfarbe',type='FLOAT_COLOR',domain='CORNER')
for poly in body.data.polygons:
    is_cap=poly.material_index==11
    poly.use_smooth=True
    for li in poly.loop_indices:
        vi=body.data.loops[li].vertex_index
        attr.data[li].color=cap_colors[vi] if is_cap else bark_colors[vi]
# Use a single matte vertex-color material for both viewport and GLB.
body.data.materials.clear()
body.data.materials.append(capmat)
for poly in body.data.polygons: poly.material_index=0
body.name='Stammblock_V17'
body['grid_height']=1.0; body['hits_to_break']=4
body['design']='Sonnenhain - layered angular bark plates'
bpy.context.view_layer.update()
for ob in bpy.context.view_layer.objects: ob.select_set(False)
body.select_set(True); bpy.context.view_layer.objects.active=body
from mathutils import Quaternion
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type=='VIEW_3D':
            sp=area.spaces.active
            sp.shading.type='SOLID'; sp.shading.light='STUDIO'; sp.shading.color_type='VERTEX'
            sp.shading.background_type='WORLD'; sp.shading.show_specular_highlight=False; sp.shading.show_cavity=False; sp.shading.show_shadows=False
            sp.region_3d.view_location=(0,0,.5); sp.region_3d.view_distance=2.8
            sp.region_3d.view_rotation=Quaternion((0.88,0.38,0.12,0.25)).normalized()
            sp.region_3d.view_perspective='ORTHO'
bpy.ops.wm.save_as_mainfile(filepath=str(OUT/'Stammblock_V17.blend'))
bpy.ops.export_scene.gltf(filepath=str(OUT/'Stammblock_V17.glb'),export_format='GLB',use_selection=True,use_active_scene=True)
print('Export:',OUT)
