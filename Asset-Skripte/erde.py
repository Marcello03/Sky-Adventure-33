"""Blender background bake. Extract the V42 soil brush before grass covers it."""
from pathlib import Path
import bpy
import random
import numpy as np

def bake(root,out):
    source=next(root.glob('Sonnenhain_Grasblock_*.py')).read_text()
    # Reuse the V42 seed sequence, curl contours, palette and directional shading.
    source=source[:source.index('      M=96')]
    source=source[:source.index('    grid={')]+source[source.index('    for side in exposed:'):]
    source=source.replace("Path.home()/'Desktop'/'Sonnenhain_Assets'/'V42'/datetime.now().strftime('%Y%m%d_%H%M%S')","destination")
    source=source.replace('      def soil(u,z):','''      def soil(u,z,base=None):
        z=np.asarray(z)
        u=np.asarray(u)''')
    source=source.replace('        edge=smooth(min(u,1-u,z)/.065)','''        def smooth(t):
          t=np.clip(t,0,1)
          return t*t*(3-2*t)
        def mix(a,b,t):
          return np.asarray(a)+(np.asarray(b)-a)*np.clip(t,0,1)[...,None]
        edge=1.0''')
    source=source.replace('smooth(min(u,1-u)/.035)','1.0')
    # The original stamp sampled isolated circles. Sweep a continuously
    # tapered brush along the same path, including for the two lighting taps.
    source=source.replace('min(math.hypot(u-x,z-y)-w for x,y,w in pts)','stroke(u,z,pts)')
    source=source.replace('min(math.hypot(u-x+.018,z-y-.023)-w for x,y,w in pts)','stroke(u+.018,z-.023,pts)')
    source=source.replace('min(math.hypot(u-x-.012,z-y+.018)-w for x,y,w in pts)','stroke(u-.012,z+.018,pts)')
    source+='''
      return soil,patches_earth,curls
'''
    source=source.replace('        c=soil_base','        c=soil_base if base is None else base')
    def stroke(u,z,points):
        field=np.full((z.size,u.size),.12,np.float32)
        for (x,y,r),(a,b,r2) in zip(points,points[1:]):
            dx,dy=a-x,b-y
            length=np.hypot(dx,dy)
            if length<1e-8:
                continue
            # Only distances within the painted outline affect the result.
            pad=max(r,r2)+.04
            i,j=np.searchsorted(u,[min(x,a)-pad,max(x,a)+pad])
            k,l=np.searchsorted(z[:,0],[min(y,b)-pad,max(y,b)+pad])
            px,py=u[i:j]-x,z[k:l]-y
            along=(px*dx+py*dy)/length
            across=np.abs(px*dy-py*dx)/length
            slope=np.clip((r2-r)/length,-.999,.999)
            t=np.clip(along+across*(slope/np.sqrt(1-slope*slope)),0,length)
            section=field[k:l,i:j]
            np.minimum(section,np.hypot(along-t,across)-r-t*slope,out=section)
        return field

    scope={'destination':out,'np':np,'stroke':stroke}
    exec(source,scope)
    size=512
    tiles=5
    extent=size*tiles
    canvas=np.ones((extent,extent,4),np.float32)
    rng=random.Random(4225)
    # Scatter the original V42 strokes independently of voxel boundaries.
    patches_all=[]
    curls_all=[]
    for k in range(tiles*tiles):
        soil,patches,curls=scope['block'](1400+k,exposed=(0,))
        ox,oy=k%tiles,k//tiles
        patches.extend((1-x,1-y,w,h,-a) for x,y,w,h,a in patches[:])
        patches_all.extend((x+ox,y+oy,w,h,a) for x,y,w,h,a in patches)
        shift=rng.uniform(-.24,.24)
        for i,curve in enumerate(curls):
            if rng.random() < (.19 if i==0 else .46):
                continue
            scale=rng.uniform(.78,1.12)
            rise=rng.uniform(-.21,.23)
            curls_all.append([(ox+shift+.5+(x-.5)*scale,oy+rise+y*scale,w*scale)
                              for x,y,w in curve])
    patches.clear()
    curls.clear()
    # Paint each footprint once, wrapping the pixel indices across all edges.
    def paint(x,y):
        region=np.ix_(y%extent,x%extent)
        base=canvas[region][:,:,:3]
        canvas[region[0],region[1],:3]=soil((x.astype(np.float32)+.5)/size,
                                             (y.astype(np.float32)[:,None]+.5)/size,base)
    canvas[:,:,:3]=soil(np.array([0.]),np.array([[0.]]))
    for patch in patches_all:
        x,y,w,h,a=patch
        pad=int(np.ceil(1.2*np.hypot(w,h)*size))
        patches[:]=[patch]
        paint(np.arange(int(x*size)-pad,int(x*size)+pad),
              np.arange(int(y*size)-pad,int(y*size)+pad))
    patches.clear()
    for curve in curls_all:
        def span(axis):
            low=min(p[axis]-p[2] for p in curve)-.06
            high=max(p[axis]+p[2] for p in curve)+.06
            return np.arange(int(np.floor(low*size)),int(np.ceil(high*size)))
        curls[:]=[curve]
        paint(span(0),span(1))
    img=bpy.data.images.new('erde',extent,extent,float_buffer=True)
    img.pixels.foreach_set(canvas.ravel())
    img.filepath_raw=str(out/'erde.png')
    img.file_format='PNG'
    img.save()

if __name__=='__main__':
    root=Path(__file__).resolve().parent
    out=root.parent/'Spiel/art/atelier'
    out.mkdir(parents=True,exist_ok=True)
    bake(root,out)
