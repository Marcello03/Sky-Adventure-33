import bpy,os,glob
s=bpy.context.scene
files=sorted(glob.glob('footage/*.jpg'))
ed=s.sequence_editor_create()
strip=ed.strips.new_image('Godot',os.path.abspath(files[0]),1,1)
for j in files[1:]:strip.elements.append(os.path.basename(j))
s.frame_start=1
s.frame_end=len(files)
r=s.render
r.resolution_x=strip.elements[0].orig_width
r.resolution_y=strip.elements[0].orig_height
r.resolution_percentage=100
r.fps=30
s.view_settings.view_transform='Standard'
r.filepath=os.path.abspath('Kampf.mp4')
if hasattr(r.image_settings,'media_type'):r.image_settings.media_type='VIDEO'
if hasattr(r,'media_type'):r.media_type='VIDEO'
r.image_settings.file_format='FFMPEG'
r.ffmpeg.format='MPEG4'
r.ffmpeg.codec='H264'
bpy.ops.render.render(animation=True)
print('Frames',bpy.data.movieclips.load(r.filepath).frame_duration)
