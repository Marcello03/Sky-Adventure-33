# Run with Blender -b Stein.blend -P export.py from the asset directory.
import bpy, numpy as np, json, struct, zlib
from pathlib import Path
out=Path.cwd()/'Spiel/art/atelier'
def chunk(tag,data):
    return struct.pack('>I',len(data))+tag+data+struct.pack('>I',zlib.crc32(tag+data))
def pixels(name):
    im=bpy.data.images[name]
    a=np.empty(len(im.pixels),np.float32)
    im.pixels.foreach_get(a)
    return a.reshape(im.size[1],im.size[0],4)[::-1]
for name,key in [('Platten','stone_cap'),('Felslagen','stone_wall')]:
    a=pixels(name)
    a[:,:,:3]=1.055*np.maximum(a[:,:,:3],0)**(1/2.4)-.055
    a[:,:,3]=pixels(name+' • Relief')[:,:,0]
    h,w,_=a.shape
    data=b''.join(b'\0'+row.tobytes() for row in np.clip(a*255+.5,0,255).astype('uint8'))
    (out/(key+'.png')).write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',w,h,8,6,0,0,0))+chunk(b'IDAT',zlib.compress(data))+chunk(b'IEND',b''))
frames=[]
s=bpy.context.scene
for f in [30,50,70]:
    s.frame_set(f)
    pieces=[]
    for ob in s.objects:
        if ob.name.startswith('Scholle'):
            pts=[ob.matrix_world@ob.data.vertices[i].co for i in ob.data.polygons[1].vertices]
            pieces.append([[round(v,5) for v in p] for p in pts])
    assert len(pieces)==9
    frames.append(pieces)
(out/'stone_cuts.json').write_text(json.dumps(frames))
