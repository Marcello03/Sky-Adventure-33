# Blender 4.x: run in Scripting. Creates a separate scene, never clears existing scenes.
import bpy, math, random
from pathlib import Path
from mathutils import Vector
from datetime import datetime
out=Path.home()/'Desktop'/'Sonnenhain_Assets'/'V42'/datetime.now().strftime('%Y%m%d_%H%M%S')
out.mkdir(parents=True,exist_ok=True)
scene=bpy.data.scenes.new('Sonnenhain V42'); bpy.context.window.scene=scene
# Palette specified in sRGB, converted to linear for Blender vertex colors.
def rgb(h):
    a=[int(h[i:i+2],16)/255 for i in (0,2,4)]
    return tuple(x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4 for x in a)
def mix(a,b,t):
    t=max(0,min(1,t))
    return tuple(x+(y-x)*t for x,y in zip(a,b))
top=rgb('B5EA38'); upper=rgb('397C24'); green=rgb('41852B'); dark=rgb('20551B'); earth=rgb('694632'); shade=rgb('392C23')
mat=bpy.data.materials.new('V42 • gemalte Farben'); mat.use_nodes=True
n=mat.node_tree.nodes; p=n.get('Principled BSDF'); p.inputs['Roughness'].default_value=1
p.inputs['Specular IOR Level'].default_value=0.15
c=n.new('ShaderNodeVertexColor'); c.layer_name='Color'; mat.node_tree.links.new(c.outputs['Color'],p.inputs['Base Color'])
mat.node_tree.links.new(c.outputs['Color'],p.inputs['Emission Color']); p.inputs['Emission Strength'].default_value=.10

# Stretch the grass silhouette vertically, preserving palette and horizontal shapes.
GRASS_STRETCH = 2.05
def grass_z(z):
    return 1-(1-z)*GRASS_STRETCH

def block(seed, exposed=(0,1,2,3), name='Block'):
    r=random.Random(seed); vs=[]; fs=[]; cs=[]
    def face(points,colors):
        i=len(vs); vs.extend(points); fs.append(tuple(range(i,i+len(points)))); cs.extend(colors if isinstance(colors,list) else [colors]*len(points))
    # exact unit grid, no bevel gaps. Top is a flat colored triangulated surface.
    # Preserve the original random sequence for all side foliage.
    for i in range(81): r.uniform(-.025,.025)
    tr=random.Random(seed+87231)
    # Shared periodic boundary pattern, with independently varied interior leaves.
    shared=random.Random(71291)
    def make_patches(rng,n):
        return [(rng.random(),rng.random(),rng.uniform(.12,.23),rng.uniform(.085,.15),rng.uniform(-math.pi,math.pi),rng.uniform(.45,.85),rng.uniform(-.28,.28),rng.random()<.42) for _ in range(n)]
    common=make_patches(shared,10)
    patches=make_patches(tr,11)
    N=64
    def smooth(t):
        t=max(0,min(1,t)); return t*t*(3-2*t)
    base_a=rgb('78A92F'); base_b=rgb('63982B'); leaf=rgb('83B338'); light=rgb('B1D64A'); shadow=rgb('578B29')
    def painted(x,y,items,phase):
        wave=.5+.25*math.sin(2*math.pi*(x+y)+phase)+.20*math.cos(2*math.pi*(2*x-y)-phase)
        base=mix(base_a,base_b,wave)
        for px,py,wx,wy,angle,strength,bend,highlight in items:
            dx=(x-px+.5)%1-.5; dy=(y-py+.5)%1-.5
            u=(dx*math.cos(angle)+dy*math.sin(angle))/wx
            v=(-dx*math.sin(angle)+dy*math.cos(angle))/wy
            # Broad, leaning, blunt-ended blades, matching the side silhouette.
            t=(v+1)*.5
            center=bend*t+.09*smooth((t-.72)/.28)
            width=.80+.20*smooth(t/.18)-.18*smooth((t-.20)/.65)-.25*smooth((t-.90)/.10)
            lateral=abs(u-center)-width
            ends=max(-1-v,v-1)
            # Small rounded corners, rather than oval/superellipse outlines.
            d=math.hypot(max(lateral,0),max(ends,0))+min(max(lateral,ends),0)
            base=mix(base,shadow,smooth((.15-d)/.24)*.17)
            fill=smooth((.045-d)/.12)
            blade=mix(base_a,leaf,smooth(t)*.65+.25)
            if highlight: blade=mix(blade,light,smooth((t-.60)/.40)*.72)
            base=mix(base,blade,fill*strength)
        return base
    def top_color(x,y):
        # Same nonuniform color and slope on opposite edges; no flat border.
        edge=smooth(min(x,y,1-x,1-y)/.20)
        return mix(painted(x,y,common,0),painted(x,y,patches,seed*.31),edge)
    grid={(i,j):top_color(i/N,j/N) for i in range(N+1) for j in range(N+1)}
    for i in range(N):
      for j in range(N):
        ids=[(i,j),(i+1,j),(i+1,j+1),(i,j+1)]
        face([(a/N-.5,b/N-.5,1) for a,b in ids],[grid[k] for k in ids])
    face([(-.5,.5,0),(.5,.5,0),(.5,-.5,0),(-.5,-.5,0)],earth)
    for side in exposed:
      def pt(u,z,d=0):
        return [(u-.5,-.5-d,z),(.5+d,u-.5,z),(.5-u,.5+d,z),(-.5-d,.5-u,z)][side]
      def edge_color(u):
        x,y=[(u,0),(1,u),(1-u,1),(0,1-u)][side]
        return top_color(x,y)
      highlights=random.Random(seed*313+side*997)
      # One continuous dark green band, with enlarged angular lobes.
      centers=[]; x=.035
      while x<.97:
        centers.append(x); x+=r.uniform(.055,.125)
      # Merge neighbouring blades into broader clusters: about half the count.
      centers=[sum(centers[i:i+2])/len(centers[i:i+2]) for i in range(0,len(centers),2)]
      # Retain approximately 75% of the V21 clusters, distributed across the face.
      count=max(2,round(len(centers)*.75))
      centers=[centers[round(i*(len(centers)-1)/(count-1))] for i in range(count)]
      # Broad dark undergrowth, independently staggered beneath the bright blades.
      lobes=[(x,r.uniform(.075,.165),r.uniform(.045,.105)+(r.uniform(.025,.055) if r.random()<.4 else 0),r.uniform(-.065,.065)) for x in centers]
      for _ in range(2):
        lobes.append((r.uniform(.12,.88),r.uniform(.055,.10),r.uniform(.115,.155),r.uniform(-.035,.035)))
      def depth(u):
        env=min(1,u/.035,(1-u)/.035)
        return .132+1.20*env*max([0]+[h*max(0,min(1,(1-abs((u-x-s)/(w*1.23)))*3)) for x,w,h,s in lobes])
      # Painted earth: broad irregular clay patches and occasional fossil curls.
      er=random.Random(seed*733+side*197+91)
      soil_base=rgb('815039'); clay=rgb('A96A43'); clay_dark=rgb('593B2C'); curl_light=rgb('B77C50')
      patches_earth=[(er.random(),er.uniform(.03,.48),er.uniform(.17,.34),er.uniform(.09,.21),er.uniform(-.6,.6)) for _ in range(4)]
      # Broad tapered fantasy scroll, not a thin fossil outline.
      curls=[]
      main_left=er.random()<.5
      for cx,scale in [(er.uniform(.32,.38) if main_left else er.uniform(.62,.68),1.25*er.uniform(.85,1.05)), (er.uniform(.78,.83) if main_left else er.uniform(.17,.22),er.uniform(.53,.68))]:
        sign=1 if cx<.5 else -1
        # Rooted, rounded rectangular scroll: broad stem enters from below.
        anchors=[(-.15,-.13),(-.15,.32),(.19,.32),(.19,.075),(-.015,.075),(-.015,.205),(.085,.205)]
        angle=er.uniform(-.19,.19)
        ca,sa=math.cos(angle),math.sin(angle)
        anchors=[(cx+sign*(x*ca-z*sa)*scale,(x*sa+z*ca)*scale) for x,z in anchors]
        pts=[]
        # Rounded corners via quadratic fillets, retaining straight segments.
        def lerp(a,b,t): return (a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t)
        path=[anchors[0]]
        for i in range(1,len(anchors)-1):
          a,b,c=anchors[i-1:i+2]; q=lerp(b,a,.12); v=lerp(b,c,.12)
          start=path[-1]
          path.extend(lerp(start,q,j/8) for j in range(1,9))
          path.extend(lerp(lerp(q,b,j/8),lerp(b,v,j/8),j/8) for j in range(1,9))
        start=path[-1]; path.extend(lerp(start,anchors[-1],j/8) for j in range(1,9))
        for k,(x,z) in enumerate(path):
          t=k/(len(path)-1); pts.append((x,z,scale*1.24*1.12*1.25*(.064-.023*smooth(t))))
        curls.append(pts)
      def soil(u,z):
        edge=smooth(min(u,1-u,z)/.065)
        c=soil_base
        for x,y,w,h,a in patches_earth:
          dx=u-x; dy=z-y
          q=abs((dx*math.cos(a)+dy*math.sin(a))/w)**3+abs((-dx*math.sin(a)+dy*math.cos(a))/h)**3
          c=mix(c,clay if a>0 else clay_dark,smooth((1.15-q)/.65)*.45)
        c=mix(soil_base,c,edge)
        # Solid pigment inside each scroll; only the narrow outline is antialiased.
        for curl_index, pts in enumerate(curls):
          d=min(math.hypot(u-x,z-y)-w for x,y,w in pts)
          # Two related pigments, identical on both scrolls. Directional
          # shading gives the impression of a chunky sculpted clay relief.
          lit=rgb('996344'); shaded=rgb('70432F')
          # Offset distance fields: light from upper left, shadow below right.
          light_side=min(math.hypot(u-x+.018,z-y-.023)-w for x,y,w in pts)
          dark_side=min(math.hypot(u-x-.012,z-y+.018)-w for x,y,w in pts)
          directional=smooth(.5+(dark_side-light_side)/.075)
          pigment=mix(shaded,lit,.48+.48*directional)
          # Keep the interior opaque; blend only the narrow silhouette edge.
          c=mix(c,shaded,smooth((.014-dark_side)/.026)*.45)
          c=mix(c,pigment,smooth((.003-d)/.009))
        return mix(soil_base,c,smooth(min(u,1-u)/.035))
      M=96
      for i in range(M):
        a=i/M;b=(i+1)/M; za=grass_z(1-depth(a));zb=grass_z(1-depth(b))
        for j in range(40):
          t=j/40; t2=(j+1)/40
          corners=[(a,(za-.025)*t),(b,(zb-.025)*t),(b,(zb-.025)*t2),(a,(za-.025)*t2)]
          face([pt(u,z) for u,z in corners],[soil(u,z) for u,z in corners])
        face([pt(a,za-.025),pt(b,zb-.025),pt(b,zb),pt(a,za)],[soil(a,za-.025),soil(b,zb-.025),shade,shade])
        face([pt(a,za),pt(b,zb),pt(b,grass_z(.975)),pt(a,grass_z(.975))],[dark,dark,mix(dark,upper,.28),mix(dark,upper,.28)])
        face([pt(a,grass_z(.975)),pt(b,grass_z(.975)),pt(b,1),pt(a,1)],[upper,upper,edge_color(b),edge_color(a)])
      # Dark foliage in gaps, behind the unchanged foreground blades.
      dr=random.Random(seed*101+side*7919)
      gaps=[(a+b)/2 for a,b in zip(centers,centers[1:])]
      for u in gaps:
        w=min(dr.uniform(.09,.15),u*.94,(1-u)*.94)
        lean=max(w-u,min(1-u-w,dr.uniform(-.075,.075)))
        tip=.965-dr.uniform(.12,.19)-(dr.uniform(.035,.065) if dr.random()<.35 else 0)
        dc=mix(dark,upper,.18)
        rr=[(.965,u,w*.85,upper),(.91,u+lean*.25,w,dc),(tip+.012,u+lean,w*.78,dark),(tip,u+lean+w*.08,w*.55,dark)]
        for (z,x,ww,cc),(z2,x2,ww2,cc2) in zip(rr,rr[1:]):
          face([pt(max(0,x2-ww2),grass_z(z2),.00025),pt(min(1,x2+ww2),grass_z(z2),.00025),pt(min(1,x+ww),grass_z(z),.00025),pt(max(0,x-ww),grass_z(z),.00025)],[cc2,cc2,cc,cc])
      # Irregular flat blades: dark roots match the band, no bright cap or scalloped seam.
      for k,u in enumerate(centers):
        w=min(1.15*r.uniform(.061,.136),u*.95,(1-u)*.95)
        lean=max(w-u,min(1-u-w,r.uniform(-.11,.11)))
        root=.965; tip=root-1.15*(r.uniform(.10,.205)+(r.uniform(.025,.055) if r.random()<.35 else 0)); d=.0015+k*.00012
        col=mix(upper,green,r.uniform(.3,.85)); tipcol=mix(col,rgb('508F32'),r.uniform(.05,.35)); accent=highlights.random()<.42; endcol=mix(tipcol,rgb('A6D34B'),highlights.uniform(.42,.72)) if accent else tipcol
        rows=[(root,u,w*.8,.0004,upper),(.925,u+lean*.25,w,d,upper),(tip+.045,u+lean*.85,w*.82,d,tipcol),(tip+.012,u+lean,w*.78,d,mix(tipcol,endcol,.65)),(tip,u+lean+w*.09,w*.57,d*.8,endcol)]
        for is_shadow in (True,False):
          rr=[(z-(.009*j/3 if is_shadow else 0),x+(.006*j/3 if is_shadow else 0),ww*(1.06 if is_shadow else 1),dd*(.5 if is_shadow else 1),mix(cc,dark,j*.18) if is_shadow else cc) for j,(z,x,ww,dd,cc) in enumerate(rows)]
          for (z,x,ww,dd,cc),(z2,x2,ww2,dd2,cc2) in zip(rr,rr[1:]):
            face([pt(max(0,x2-ww2),grass_z(z2),dd2),pt(min(1,x2+ww2),grass_z(z2),dd2),pt(min(1,x+ww),grass_z(z),dd),pt(max(0,x-ww),grass_z(z),dd)],[cc2,cc2,cc,cc])
      # Straight, almost invisible upper transition, matching blade roots.
      for i in range(M):
        a=i/M;b=(i+1)/M
        face([pt(a,grass_z(.946),.0035),pt(b,grass_z(.946),.0035),pt(b,grass_z(.975),.0035),pt(a,grass_z(.975),.0035)],upper)
        face([pt(a,grass_z(.975),.0035),pt(b,grass_z(.975),.0035),pt(b,1),pt(a,1)],[upper,upper,edge_color(b),edge_color(a)])
      # few simple painted soil flecks, kept subtle
      for _ in range(r.randint(2,4)):
        u=r.uniform(.12,.88); z=r.uniform(.10,.30); w=r.uniform(.018,.04); h=r.uniform(.009,.018)
        # Old flecks replaced by painted soil; retain RNG sequence.
    mesh=bpy.data.meshes.new(name); mesh.from_pydata(vs,[],fs); mesh.update()
    attr=mesh.color_attributes.new(name='Color',type='FLOAT_COLOR',domain='CORNER')
    for i,col in enumerate(cs): attr.data[i].color=(*col,1)
    ob=bpy.data.objects.new(name,mesh); scene.collection.objects.link(ob); ob.data.materials.append(mat); return ob

def export(ob,path):
    bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active=ob
    bpy.ops.export_scene.gltf(filepath=str(path),export_format='GLB',use_selection=True)
variants=[]
for i in range(8):
    ob=block(1400+i,name=f'V42 Variante {i+1:02}'); export(ob,out/f'Grasblock_{i+1:02}.glb'); variants.append(ob); ob.location=(i*1.25-4.4,8,0)
# Test landscape: omit hidden faces and use exact grid spacing. Two stepped rows.
heights={(x,y):1+(y>=2) for x in range(5) for y in range(4)}
dirs=[(0,-1),(1,0),(0,1),(-1,0)]
for (x,y),h in heights.items():
  for z in range(h):
    if z<h-1: continue
    sides=tuple(i for i,(dx,dy) in enumerate(dirs) if heights.get((x+dx,y+dy),0)<=z)
    ob=block(1700+x*37+y*71,sides,f'Test {x}-{y}'); ob.location=(x-2,y-1.5,z)
# fill lower visible earth below upper step with simple cubes
for (x,y),h in heights.items():
  if h==2:
    bpy.ops.mesh.primitive_cube_add(size=1,location=(x-2,y-1.5,.5)); ob=bpy.context.object; ob.name='Untergrund'; ob.data.materials.append(mat)
    a=ob.data.color_attributes.new(name='Color',type='FLOAT_COLOR',domain='CORNER')
    for v in a.data:v.color=(*earth,1)
scene.world=bpy.data.worlds.new('V42 World'); scene.world.color=(.35,.35,.35)
def aim(ob,target): ob.rotation_euler=(Vector(target)-ob.location).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.camera_add(location=(7,-10,7)); cam=bpy.context.object; aim(cam,(0,0,1)); cam.data.type='ORTHO'; cam.data.ortho_scale=8.8; scene.camera=cam
for loc,power,size in [((-4,-5,8),1100,6),((5,-2,5),450,5)]:
    bpy.ops.object.light_add(type='AREA',location=loc); ob=bpy.context.object; ob.data.energy=power; ob.data.shape='DISK'; ob.data.size=size; aim(ob,(0,0,1))
scene.render.engine='CYCLES'; scene.cycles.samples=32; scene.cycles.use_denoising=True
scene.view_settings.view_transform='Standard'; scene.render.resolution_x=1400; scene.render.resolution_y=1000; scene.render.resolution_percentage=100
bpy.ops.object.select_all(action='DESELECT')
for screen in bpy.data.screens:
  for area in screen.areas:
    if area.type=='VIEW_3D':
      area.spaces.active.overlay.show_overlays=False; area.spaces.active.shading.type='MATERIAL'; area.spaces.active.region_3d.view_perspective='CAMERA'
bpy.ops.wm.save_as_mainfile(filepath=str(out/'Sonnenhain_V42.blend'))
print('V42 gespeichert:',out)
