"""Blender -b --factory-startup -P build.py, from any directory."""
from pathlib import Path
import bpy,json
asset_root=Path(__file__).parent
out=asset_root.parent/'Spiel/art/atelier'
out.mkdir(parents=True,exist_ok=True)
def source(key):
    s=next(asset_root.glob('Sonnenhain_'+key+'*.py')).read_text()
    return '\n'.join('OUT=out' if 'Path.home()' in l else l for l in s.splitlines())
# Sample the same radial field at gameplay resolution. Keep the cut faces.
s=source('Stammblock').split('from mathutils import Quaternion')[0]
s=s.replace('U=40; L=96','U=10; L=30').replace('range(1,101)','range(1,23)').replace('1-k/101','1-k/23')
exec(s,globals())
for vertex in body.data.vertices: vertex.co.z-=.5
bpy.ops.export_scene.gltf(filepath=str(out/'stamm.glb'),use_selection=True,use_active_scene=True,export_vertex_color='ACTIVE')
bpy.ops.wm.read_factory_settings(use_empty=True)
exec(source('Fackel').split('# Export only')[0],globals())
# Keep the 24 held poses. Each becomes one shared MultiMesh in Godot.
frames=[]
for k in range(24):
    scene.frame_set(1+3*k)
    frame=[]
    for ob in asset.objects:
        if ob.data in meshes and ob.scale.x>.001:
            x,y,z=ob.location
            frame.append([round(a,5) for a in [x,z,-y,ob.scale.x]]+[meshes.index(ob.data)])
    assert len(frame)>30
    frames.append(frame)
(out/'feuer.json').write_text(json.dumps(frames,separators=(',',':')))
for ob in asset.objects: ob.select_set(ob.data not in meshes)
bpy.context.view_layer.objects.active=handle
bpy.ops.export_scene.gltf(filepath=str(out/'fackel.glb'),use_selection=True,export_animations=False,export_apply=True)

# Project the V42 vertex colours onto tiled faces, retaining blade draw order.
# Four seed variants share periodic boundaries. No extra terrain draw calls.
import numpy as np
grass=source('Grasblock').split('    mesh=bpy.data.meshes.new')[0]
# Sample the original paint field more finely without adding game vertices.
# Interpolate its regular top grid in bulk and rasterise only the side faces.
grass=grass.replace("N=64","N=192").replace("M=96","M=192")
grass=grass.replace("range(40):","range(80):").replace("j/40","j/80").replace("(j+1)/40","(j+1)/80")
grass=grass[:grass.index("    for i in range(N):")]+grass[grass.index("    for side in exposed:"):]
scope={'out':out}
exec(grass+'    return vs,fs,cs,grid,N',scope)
size=1024  # 2x supersampling on each axis
tiles=[np.ones((size*2,size*2,4),dtype=np.float32) for _ in range(2)]
for k in range(4):
    vs,fs,cs,grid,n=scope['block'](1400+k,exposed=(0,))
    lattice=np.array([[grid[i,j] for i in range(n+1)] for j in range(n+1)],dtype=np.float32)
    # Centre-aligned bilinear sampling of the continuous, periodic meadow.
    q=(np.arange(size,dtype=np.float32)+.5)*n/size
    ix=q.astype(int)
    w=(q-ix).astype(np.float32)[:,None]
    row=lattice[:,ix]*(1-w)+lattice[:,ix+1]*w
    tiles[0][(1-k//2)*size:(2-k//2)*size,k%2*size:(k%2+1)*size,:3]=row[ix]*(1-w[:,None])+row[ix+1]*w[:,None]
    for face in fs:
        p=[vs[i] for i in face]
        if all(z==0 for x,y,z in p):continue
        side=int(not all(z==1 for x,y,z in p))
        tile=tiles[side][(1-k//2)*size: (2-k//2)*size,k%2*size:(k%2+1)*size]
        uv=[((x+.5)*size-.5,(z if side else y+.5)*size-.5) for x,y,z in p]
        for i in range(1,len(face)-1):
            ix=[0,i,i+1]
            (a,b),(c,d),(e,f)=[uv[j] for j in ix]
            det=(c-a)*(f-b)-(e-a)*(d-b)
            if abs(det)<1e-8:continue
            x0=max(0,math.ceil(min(a,c,e)));x1=min(size,math.floor(max(a,c,e))+1)
            y0=max(0,math.ceil(min(b,d,f)));y1=min(size,math.floor(max(b,d,f))+1)
            if x1<=x0 or y1<=y0:continue
            y,x=np.ogrid[y0:y1,x0:x1]
            u=((x-a)*(f-b)-(y-b)*(e-a))/det
            w=((c-a)*(y-b)-(d-b)*(x-a))/det
            mask=(u>=-1e-6)&(w>=-1e-6)&(u+w<=1.000001)
            colors=np.asarray([cs[face[j]] for j in ix])
            tile[y0:y1,x0:x1,:3][mask]=np.stack([1-u-w,u,w],-1)[mask]@colors
for name,data in zip(['wiese','kante'],tiles):
    assert data[:,:,0].max()<1
    data=data.reshape(size,2,size,2,4).mean(axis=(1,3))
    img=bpy.data.images.new(name,size,size,float_buffer=True)
    img.pixels.foreach_set(data.ravel())
    img.filepath_raw=str(out/(name+'.png'))
    img.file_format='PNG'
    img.save()

# Bake matching bare earth from the same grass source.
import runpy
runpy.run_path(str(asset_root/'erde.py'))['bake'](asset_root,out)
