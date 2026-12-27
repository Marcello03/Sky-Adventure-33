"""Sonnenhain | Naturstein & Blockbruch V8
Blender 4.3+ / Scripting → Run Script. Neue Szene, Originale bleiben erhalten.
F12 rendert das aktuelle Bild. 1–100 = Abbau, 110 = Übersicht, 120 = Felswand.
Für den GLB-Export EXPORT aktivieren. Alle Texturen entstehen lokal.
"""
import bpy as B, numpy as np, random, math, os
from mathutils import Vector, Euler
from pathlib import Path
from datetime import datetime
EXPORT = B.app.background
root=Path(os.environ.get('SONNENHAIN_OUT',str(Path.home()/'Desktop'/'Sonnenhain_V8'/datetime.now().strftime('%Y%m%d-%H%M%S'))))
out=root/'Bruchlabor'/'sonnenhain'/'modelle'
if EXPORT: out.mkdir(exist_ok=True,parents=True)
scene=B.data.scenes.new('Sonnenhain • Blockbruch V8')
B.context.window.scene=scene
N=256
G=8
W=N+2*G
axis=(np.arange(N,dtype=np.float32)+.5)/N
X,Y=np.meshgrid(axis,axis)
def sat(a): return np.clip(a,0,1)
def ease(a):
    t=sat(a)
    return t*t*(3-2*t)
def norm(a): return a/(np.linalg.norm(a,axis=-1,keepdims=True)+1.e-12)
def v(a):return a[...,None]
def linear(c):return np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4)
def srgb(c):return np.where(c<=.0031308,c*12.92,1.055*np.maximum(c,0)**(1/2.4)-.055)
def layer(a,b,t):return a+(b-a)*v(t)
# V42. Die Originalflächen mit ihren Eckfarben in die neue UV-Textur backen.
def paint_quad(canvas,points,colors):
    for inds in [[0,1,2],[2,3,0]]:
        a,b,c=np.array(points)[inds]
        ca,cb,cc=np.array(colors)[inds]
        ab=b-a; ac=c-a
        det=ab[0]*ac[1]-ac[0]*ab[1]
        if abs(det)<1.e-11: continue
        i,j=np.maximum(0,np.floor(np.minimum(np.minimum(a,b),c)*N).astype(int))
        m,n=np.minimum(N,np.ceil(np.maximum(np.maximum(a,b),c)*N).astype(int))
        if m<=i or n<=j:continue
        u=axis[None,i:m]-a[0]; w=axis[j:n,None]-a[1]
        t=(u*ac[1]-w*ac[0])/det; h=(w*ab[0]-u*ab[1])/det
        mask=(t>=-.00001)&(h>=-.00001)&(t+h<=1.00001)
        canvas[j:n,i:m][mask]=ca+v(t[mask])*(cb-ca)+v(h[mask])*(cc-ca)
def rgb(h):
    a=[int(h[i:i+2],16)/255 for i in (0,2,4)]
    return tuple(x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4 for x in a)
def mix(a,b,t):
    t=max(0,min(1,t))
    return tuple(x+(y-x)*t for x,y in zip(a,b))
top=rgb('B5EA38'); upper=rgb('397C24'); green=rgb('41852B'); dark=rgb('20551B'); earth=rgb('694632'); shade=rgb('392C23')
GRASS_STRETCH = 2.05
def grass_z(z):
    return 1-(1-z)*GRASS_STRETCH

def block(seed, exposed=(0,1,2,3), name='Block'):
    r=random.Random(seed); vs=[]; fs=[]; cs=[]

    canvas=np.zeros((6,N,N,3),np.float32)+np.array(earth)
    earth_tex=canvas.copy()
    def face(points,colors):
        if not isinstance(colors,list):colors=[colors]*4
        if all(p[2]==1 for p in points):
            paint_quad(canvas[4],[(x+.5,y+.5) for x,y,z in points],colors)
        elif any(p[2]>0 for p in points):
            coords=[((x,y,-x,-y)[side]+.5,z) for x,y,z in points]
            paint_quad(canvas[side],coords,colors)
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
    Ntop=64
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
    grid={(i,j):top_color(i/Ntop,j/Ntop) for i in range(Ntop+1) for j in range(Ntop+1)}
    for i in range(Ntop):
      for j in range(Ntop):
        ids=[(i,j),(i+1,j),(i+1,j+1),(i,j+1)]
        face([(a/Ntop-.5,b/Ntop-.5,1) for a,b in ids],[grid[k] for k in ids])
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

      # Die Lehmschicht für Erde auch ohne Bewuchs bis nach oben fortführen.
      grid=np.array([[soil(u/72,z/72) for u in range(73)] for z in range(73)])
      def interp(g):
          f=axis*72; lo=f.astype(int); t=f-lo
          return g[lo]+t[...,None]*(g[lo+1]-g[lo])
      field=np.stack([interp(g) for g in grid])
      field=np.stack([interp(g) for g in field.transpose(1,0,2)]).transpose(1,0,2)
      field*=(.95+.13*Y+.032*np.sin(11*X+7*Y))[...,None]
      earth_tex[side]=field
      canvas[side]=field.copy()
      M=96
      for i in range(M):
        a=i/M;b=(i+1)/M; za=grass_z(1-depth(a));zb=grass_z(1-depth(b))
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

    for f in [4,5]:
        earth_tex[f]=np.array(rgb('875238'))*(.97+.05*np.sin(7*X+6*Y)+.045*np.cos(9*Y-2*X))[...,None]
        er=random.Random(f*119)
        for i in range(11):
            d=abs((X-er.random())/er.uniform(.09,.29))**4+abs((Y-er.random())/er.uniform(.05,.18))**4
            earth_tex[f]*=(1+er.uniform(-.22,.20)*ease((1.35-d)/.8))[...,None]
    canvas[5]=earth_tex[5]
    return srgb(canvas),srgb(earth_tex)
# Die Mauerstruktur aus Stein.py behält die Lagunenfarben und versetzten Fugen.
rng=random.Random(321)
R=rng.uniform
def smooth(x):
    t=np.clip(x,0,1)
    return t*t*(3-2*t)
def paint():
    # Periodic masonry. Unequal beds, partial fissures, soft mineral planes.
    n=N*4
    a=np.ones((n,n,4),np.float32)
    line=(np.arange(n,dtype=np.float32)+.5)*4/n
    h=np.array([.36,.29,.35,.28,.41,.31,.35,.32,.33,.32,.28,.40])
    lo=0
    for j,height in enumerate(h):
        ids=np.where((line>=lo)&(line<lo+height))[0]
        y=line[ids,None]-lo
        lo+=height
        widths=np.array([R(.43,1.12) for _ in range(6)])
        widths*=4/widths.sum()
        left=R(0,1)
        for k,w in enumerate(widths):
            dx=(line-left)%4
            cols=np.where(dx<w)[0]
            x=dx[None,cols]
            left+=w
            u=x/w
            v=y/height
            # Hairline joints with interrupted, tapering shadows.
            e=np.minimum(x,w-x)
            f=np.minimum(y,height-y)
            r=R(.009,.041)
            d=np.minimum(np.minimum(e,f),(.86*e+f-r)*.72)
            seam=smooth((np.cos(8*u+j)+.25)*.95)*R(.12,.68)
            vert=smooth((np.cos(4*v+k)+.3)*.8)*R(.06,.41)
            L=R(.91,1.10)+.042*v+.022*np.sin(4*u+v*3+j)
            L+=.044*smooth((v-.48+u*R(-.45,.45))/.065)
            L-=.07*(1-smooth(d/.039))
            L-=seam*(1-smooth(f/.014))+vert*(1-smooth(e/.008))
            L+=.12*np.exp(-((height-y-.009)/.006)**2)*(.25+seam)
            L+=.09*np.exp(-((x-.009)/.005)**2)*(.2+vert)
            if rng.random()<.54:
                t=x-R(.2,.78)*w
                depth=R(.035,.119)
                z=y if k%2 else height-y
                b=t-z*R(-.4,.4)
                L-=.44*smooth((.013*(1-z/depth)-abs(b))/.003)
                L+=.125*smooth((.005-abs(b-.009))/.003)*smooth(1-z/depth)
            if (j*6+k)%13==3:
                X=(x-w*.5)/height
                Y=v-.47
                D=1
                path=[(-.4,-.17),(.23,-.17),(.23,.23),(-.15,.23),(-.15,.01),(.045,.01)]
                for (p,q),(m,l) in zip(path,path[1:]):
                    t=np.clip(((X-p)*(m-p)+(Y-q)*(l-q))/((m-p)**2+(l-q)**2),0,1)
                    D=np.minimum(D,np.hypot(X-p-t*(m-p),Y-q-t*(l-q)))
                L-=.115*smooth((.052-D)/.035)
            a[ids[:,None],cols,:3]=L[:,:,None]*np.array([R(.145,.175),.47,R(.31,.38)])
    return srgb(a[:,:,:3])

def slate():
    """Nahtlose Viererfläche mit flachen, abgesetzten Schieferlagen."""
    r=np.random.default_rng(780)
    u=(np.arange(N*4,dtype=np.float32)+.5)/N
    x,y=np.meshgrid(u,u)
    C=np.zeros((*x.shape,3),np.float32)+np.array([.335,.533,.735],np.float32)
    H=np.zeros_like(x)
    for a,b,amp in [(1,2,.018),(1,5,.014),(2,-3,.009),(2,7,.008),(0,9,.012)]:
        C+=v(amp*np.sin((a*x+b*y)*math.pi/2+r.uniform(-3,3)))
    R=r.uniform
    def area(cx,cy,w,h):
        X=(u-cx+2)%4-2; Y=(u-cy+2)%4-2
        i=np.where(abs(X)<w)[0]; j=np.where(abs(Y)<h)[0]
        return np.ix_(j,i),X[None,i],Y[j,None]
    def ramp(x,xp,p):
        return sum(np.interp(x+off,xp,p) for off in [-.012,0,.012])/3
    for row in range(13):
        for col in range(3):
            cx=(row*.715+col*1.333+R(-.22,.22))%4
            cy=(row*4/13+R(-.095,.095))%4
            w=R(.54,1.12); h=R(.05,.144)
            ids,xx,yy=area(cx,cy,w+.05,h+.19)
            t=xx/w
            k=[-1,-.85,-.61,-.55,-.11,.33,.36,.70,.82,1]
            b=R(-.035,.035); a=R(-.047,.047)
            p=[0,.018,.016,.016+b,.016+b,.014+b,b+a,a+b,.018+a,.025+a]
            lo=ramp(t,k,p)-h*.76
            hi=lo+h*ramp(t,k,[.09,1.10,1.47,1.52,1.43,1.78,1.55,1.52,.97,.06])
            taper=ease((1-abs(t))/.25)
            field=ease((yy-lo+.012)/.035)*ease((hi-yy+.018)/.075)*taper
            inner=ease((yy-lo-.04)/.045)*field
            sel=r.choice(5,p=[.32,.19,.20,.17,.12])
            tone=np.array([[-.053,-.059,-.047],[-.047,-.028,.003],[.044,.05,.032],[-.04,-.023,-.038],[.016,.052,.062]])[sel]
            C[ids]+=v(field)*tone*1.13+v(inner)*.016
            H[ids]+=field*.0024
            d=yy-lo
            mask=taper*ease((np.cos(4*t+col*2.1+row)+.45)/.81)
            line=np.exp(-((d-.012)/.012)**2)*mask
            lip=np.exp(-((d+.009)/.013)**2)*mask
            C[ids]+=v(.058*lip-.064*line)
            H[ids]+=.0015*(lip-line)
            # Kleine kantige Absplitterung innerhalb der grossen Fläche.
            pos=R(-.59,.56); size=R(.16,.39)
            u1=(t-pos)/size
            dd=d-R(.039,.094)-R(-.019,.019)*u1
            fleck=ease((1-abs(u1))/.20)*ease((dd+.015)/.014)*ease((.039-abs(u1)*.029-dd)/.019)
            C[ids]+=v(fleck*R(-.037,.04))
            H[ids]+=fleck*.0009
    for j in range(31):
        w=R(.10,.38)
        ids,xx,yy=area(R(0,4),R(0,4),w+.01,.15)
        t=xx/w
        dz=R(-.041,.043)
        s=ramp(t,[-1,-.48,.08,.135,.63,1],[R(-.02,.02),0,0,dz,dz,dz+.012])
        d=yy-s; fade=ease((1-abs(t))/.58)
        ink=fade*np.exp(-(d/.0055)**2)
        C[ids]+=v(-ink*.085+.041*fade*np.exp(-((d+.009)/.006)**2))
        H[ids]-=.0018*ink
    return sat(C),H

def tiles(arr):
    # UV aus der Weltposition. Sichtbare Vorder- und Seitenfläche treffen sich an der Kante.
    def tile(x,y):
        return arr[y*N:(y+1)*N,x*N:(x+1)*N].copy()
    return np.stack([tile(1,2),tile(2,2),tile(2,2)[:,::-1],tile(1,2)[:,::-1],tile(1,1),tile(1,1)[::-1]])

# Konvexe Zellen. Jede Schnittfläche wird auf beiden Seiten mit gegenläufiger
# Winding-Order geschlossen. Die gespeicherte ID entspricht der alten Würfelfläche.
V=Vector
verts=[V((x*.5,y*.5,z*.5)) for z in (-1,1) for x,y in [(-1,-1),(1,-1),(1,1),(-1,1)]]
quads=[(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7),(4,5,6,7),(3,2,1,0)]
cube=[(i,[verts[k] for k in q]) for i,q in enumerate(quads)]
def project(i,p):
    a,b,c=p
    return np.array([(a,c),(b,c),(-a,c),(-b,c),(a,b),(a,-b)][i])+.5
def points(cell):
    return list({tuple(round(k,6) for k in p):p for f,poly in cell for p in poly}.values())
def center(cell):
    pts=points(cell)
    return sum(pts,V())/len(pts)
def split(cell,n,offset):
    n=V(n)
    def half(normal,limit):
        faces=[]; cap=[]
        for f,poly in cell:
            q=[]
            for a,b in zip(poly,poly[1:]+poly[:1]):
                u=a.dot(normal)-limit; w=b.dot(normal)-limit
                if u<=0:q.append(a)
                if u*w<0:
                    p=a.lerp(b,u/(u-w)); q.append(p)
                    if all((p-z).length>.00001 for z in cap):cap.append(p)
            if len(q)>2:faces.append((f,q))
        assert len(cap)>2,(n,offset)
        mid=sum(cap,V())/len(cap)
        ax=normal.orthogonal().normalized(); ay=normal.normalized().cross(ax)
        cap.sort(key=lambda p:math.atan2((p-mid).dot(ay),(p-mid).dot(ax)))
        return faces+[(-1,cap)]
    return [half(n,offset),half(-n,-offset)]
def fracture(kind):
    seed=603+kind*117
    r=random.Random(seed); R=r.uniform
    tilt=[.29,.39,.31,.12][kind]
    def cut(c,ax,ratio,lean=None):
        n=[R(-tilt,tilt) for i in range(3)]
        if lean is not None:n=list(lean)
        n[ax]=1
        coords=[p.dot(V(n)) for p in points(c)]
        limit=min(coords)+(max(coords)-min(coords))*ratio
        return split(c,n,limit)
    # Versetzte Schnitte: Die Lagen springen an den Bruchkanten.
    a,b=cut(cube,1,[.48,.50,.55,.44][kind],([.17,1,-.18] if kind==0 else None))
    left,right=cut(a,0,.415,([1,.14,-.17] if kind==0 else None))
    rear=cut(b,0,.595)
    cells=[]
    for i,c in enumerate([left,right]+rear):
        cells+=cut(c,2,[.55,.39,.46,.63][i],([[.21,.12,1],[-.07,-.18,1],[-.19,.12,1],[.11,.08,1]][i] if kind==0 else None))
    states=[[cube],cells]
    second=[]; more=[]
    for i,c in enumerate(cells):
        ax=[[0,1,1,0,2,2,0,0],[1,2,0,0,2,1,0,1],[2,0,1,0,0,2,1,1],[0,2,0,1,2,0,1,2]][kind][i]
        if i in [1,2,4,7]:
            second.append(c)
            more+=cut(c,ax,R(.36,.64))
        else:
            m,l=cut(c,ax,R(.38,.66))
            second.extend([m,l])
            if i in [3,6]:
                more+=[m]+cut(l,2 if ax==0 else 0,.52)
            else:more.extend([m,l])
    states.extend([second,more])
    return states

def painted_break(data,height,cells,stage,kind):
    C=data.copy(); H=height.copy()
    if not stage:return C,H
    # Lichtkante und frisch freigelegtes Gestein direkt im jeweiligen Farbatlas.
    for j,cell in enumerate(cells):
        r=random.Random(775+kind*98+j)
        tint=r.uniform(-.066,.074)*stage/3
        for f,poly in cell:
            if f<0:continue
            mask=np.ones_like(X)
            edge=np.ones_like(X); lit=np.zeros_like(X)
            pts=[project(f,p) for p in poly]
            for p,q in zip(pts,pts[1:]+pts[:1]):
                dx,dy=q-p; length=math.hypot(dx,dy)
                if length<1.e-6:continue
                d=((Y-p[1])*dx-(X-p[0])*dy)/length
                mask*=ease((d+.002)/.004)
                if any(abs(p[i]-q[i])<.00001 and min(abs(p[i]),abs(p[i]-1))<.00001 for i in (0,1)):continue
                lit=np.where(d<edge,(dx+.52*dy)/length,lit)
                edge=np.minimum(edge,d)
            size=[0,.0075,.014,.020][stage]
            rim=np.exp(-((edge-size*.78)/(size*.47))**2)
            shadow=ease((size*.67-edge)/(size*.67))
            strength=(.23*stage**.5)*shadow
            C[f]*=1+v(mask*(tint-strength-.23*lit*rim))
            H[f]-=mask*ease((size-edge)/size)*size*.49
    return sat(C),H

def atlas(a):
    tiles=[np.pad(b,((G,G),(G,G),(0,0)),mode='edge') for b in a]
    return np.concatenate([np.concatenate(tiles[i:i+3],axis=1) for i in (0,3)])
def normals(h):
    du=(np.roll(h,-1,axis=-1)-np.roll(h,1,axis=-1))*N*.5
    dv=(np.roll(h,-1,axis=-2)-np.roll(h,1,axis=-2))*N*.5
    if h.ndim==3:
        du[:,:,[0,-1]]=0; dv[:,[0,-1]]=0
    return norm(np.stack([-du,-dv,np.ones_like(h)],axis=-1))*.5+.5
def picture(name,pixels,raw):
    h,w=pixels.shape[:2]
    img=B.data.images.new(name,w,h,alpha=False,float_buffer=False)
    img.colorspace_settings.name='Non-Color' if raw else 'sRGB'
    rgba=np.ones((h,w,4),np.float32);rgba[:,:,:3]=sat(pixels)
    img.pixels.foreach_set(rgba.ravel());img.update();img.pack()
    return img
def surface(name,color=None,albedo=None,normal=None):
    m=B.data.materials.new(name);m.use_nodes=True
    nodes=m.node_tree.nodes; link=m.node_tree.links.new
    bs=nodes.get('Principled BSDF');bs.inputs['Roughness'].default_value=.86
    bs.inputs['Specular IOR Level'].default_value=.22
    if color is not None:
        m.diffuse_color=(*linear(np.array(color)),1)
        bs.inputs['Base Color'].default_value=m.diffuse_color
    if albedo is not None:
        a=nodes.new('ShaderNodeTexImage');a.location=(-640,320)
        a.image=picture(name+'_Farbe',albedo,False);link(a.outputs[0],bs.inputs['Base Color'])
        if normal is not None:
            h=nodes.new('ShaderNodeTexImage');h.location=(-640,-60)
            h.image=picture(name+'_Relief',normal,True)
            nm=nodes.new('ShaderNodeNormalMap');nm.location=(-330,-60)
            link(h.outputs[0],nm.inputs['Color']); link(nm.outputs[0],bs.inputs['Normal'])
        nodes.active=a
    return m
def group(name):
    g=B.data.collections.new(name);scene.collection.children.link(g);return g
def build(label,collection,parts,mat,inside,stage,kind,world=None,bevel=None,offset=0):
    if stage and len(parts)>1:
        chunks=[]
        for i,cell in enumerate(parts):
            width=[0,.012,.025,.041][stage]*(.87+.24*random.Random(83*i+kind).random())
            piece=build(label if not i else 'Span',collection,[cell],mat,inside,stage,kind,world,width,i)
            B.context.view_layer.objects.active=piece
            for modifier in list(piece.modifiers):
                B.ops.object.modifier_apply(modifier=modifier.name)
            chunks.append(piece)
        B.ops.object.select_all(action='DESELECT')
        for piece in chunks:piece.select_set(True)
        B.context.view_layer.objects.active=chunks[0]
        B.ops.object.join()
        return chunks[0]
    vs=[];faces=[];ids=[];uvs=[]
    for index,c in enumerate(parts,offset):
        keys={}; mid=center(c)
        r=random.Random(404+index+kind*1111)
        # Leicht versetzte, aber weiterhin zusammenhängende Silhouette.
        amt=[0,.0,.27,1.0][stage]
        rot=Euler(tuple(amt*r.uniform(-.071,.071) for _ in range(3))).to_matrix()
        scale=[1,.996,.965,.91][stage]
        shift=V(tuple(r.uniform(-.014,.014)*amt for k in range(3)))
        if stage==3 and index%5==3: shift-=mid*.075
        for f,poly in c:
            face=[]
            for p in poly:
                k=tuple(round(n,5) for n in p)
                if k not in keys:
                    keys[k]=len(vs)
                    if world:
                        q=V([p[i]*world[1][i] for i in range(3)])
                    else:
                        q=mid+shift+rot@((p-mid)*scale)
                        q=V([max(-.5,min(.5,s)) for s in q])
                    vs.append(q)
                face.append(keys[k])
                if world:
                    x,y,z=vs[keys[k]]+V(world[0])
                    uv=((x+y+2.0)/4,(z+2)/4) if f<4 else ((x+1.5)/4,(y+1.5)/4)
                elif f<0:uv=(0.,0.)
                else:
                    u,w=project(f,p)
                    uv=((f%3+(G+u*N)/W)/3,(f//3+(G+w*N)/W)/2)
                uvs.append(uv)
            faces.append(face);ids.append(int(f<0))
    me=B.data.meshes.new(label);me.from_pydata(vs,[],faces);me.update()
    ob=B.data.objects.new(label,me);collection.objects.link(ob)
    me.materials.append(mat)
    if stage:me.materials.append(inside)
    for i,poly in enumerate(me.polygons):poly.material_index=ids[i]
    uv=me.uv_layers.new(name='UV')
    uv.data.foreach_set('uv',np.asarray(uvs,dtype=np.float32).ravel())
    if world:ob.location=world[0]
    b=[.021,.012,.024,.037][stage] if bevel is None else bevel
    if b:
        mod=ob.modifiers.new('Kantenschliff','BEVEL');mod.width=b;mod.segments=4;mod.profile=.55;mod.harden_normals=True
        mod.use_clamp_overlap=True
        ob.modifiers.new('Flächenlicht','WEIGHTED_NORMAL')
    return ob
def export(ob):
    tri=ob.modifiers.new('GLB','TRIANGULATE')
    B.ops.object.select_all(action='DESELECT');ob.select_set(True)
    B.context.view_layer.objects.active=ob
    B.ops.export_scene.gltf(filepath=str(out/(ob.name.split('.')[0]+'.glb')),export_format='GLB',use_selection=True,use_active_scene=True,export_apply=True,export_tangents=True,export_animations=False,export_yup=True)
    ob.select_set(False)
    ob.modifiers.remove(tri)
def key(ob,f,show):
    ob.hide_viewport=ob.hide_render=not show
    for prop in ('hide_viewport','hide_render'):ob.keyframe_insert(data_path=prop,frame=f)
def visible(ob,a,b):
    if a>1:key(ob,1,False)
    key(ob,a,True);key(ob,b+1,False)
def clone(src,col,loc):
    o=src.copy();o.animation_data_clear();o.hide_render=o.hide_viewport=False;o.visible_shadow=True
    col.objects.link(o);o.location=loc;return o
scene.render.engine='CYCLES';scene.cycles.samples=10;scene.cycles.use_denoising=False
scene.cycles.max_bounces=2;scene.cycles.diffuse_bounces=1
scene.render.resolution_x=1440;scene.render.resolution_y=960;scene.render.resolution_percentage=100
scene.render.fps=24;scene.frame_end=120;scene.view_settings.view_transform='Standard'
scene.world=B.data.worlds.new('Wolkenlicht');scene.world.use_nodes=True
bg=scene.world.node_tree.nodes.get('Background');bg.inputs[0].default_value=(.55,.69,.85,1);bg.inputs[1].default_value=.72
studio=group('00 • Licht und Kamera')
grid=group('01 • Materialvergleich | Bild 110')
mine=group('02 • Abbau | Bilder 1 bis 100')
wall=group('03 • Steinbruch | Bild 120')
print('V42 backen',flush=True)
grass,soil=block(1400)
rock,h=slate();brick=paint()
def emboss(c,amp):
    a=c.mean(axis=-1)
    for i in range(3):a=(a*2+np.roll(a,1,1)+np.roll(a,-1,1)+np.roll(a,1,2)+np.roll(a,-1,2))/6
    return amp*a
br=tiles(brick)
materials=[(tiles(rock),tiles(h)),(soil,emboss(soil,.018)),(grass,emboss(grass,.014)),(br,emboss(br,.022))]
labels=['Naturstein','Erde','Grasblock','Steinbrick']
inside_colors=[(.195,.335,.495),(.315,.156,.088),(.345,.195,.111),(.146,.372,.381)]
others=[];samples=[]
for k,(data,H) in enumerate(materials):
    states=fracture(k)
    inn=surface(labels[k]+' • Kern',inside_colors[k]);others.append(inn);objs=[]
    for j,cells in enumerate(states):
        label=labels[k]+'_'+str(j)
        print(label,flush=True)
        c,mh=painted_break(data,H,cells,j,k)
        mat=surface(label,albedo=atlas(c),normal=atlas(normals(mh)))
        ob=build(label,grid,cells,mat,inn,j,k)
        if EXPORT:export(ob)
        ob.location=((j-1.5)*1.66,(j-1.5)*.664,(1.5-k)*1.79)
        ob.visible_shadow=False
        visible(ob,105,114)
        objs.append(ob)
    samples.append(objs)
def aim(o,loc,target):
    o.location=loc;o.rotation_euler=(V(target)-V(loc)).to_track_quat('-Z','Y').to_euler()
cam=B.data.objects.new('Ansicht',B.data.cameras.new('Orthografisch'));studio.objects.link(cam);scene.camera=cam
cam.data.type='ORTHO'
def camera(f,offset,target,scale):
    aim(cam,V(offset)+V(target),target);cam.data.ortho_scale=scale
    for prop in ('location','rotation_euler'):cam.keyframe_insert(data_path=prop,frame=f)
    cam.data.keyframe_insert(data_path='ortho_scale',frame=f)
sun=B.data.objects.new('Spätnachmittag',B.data.lights.new('Sonne','SUN'));studio.objects.link(sun)
sun.data.energy=2.15;sun.data.angle=.085;sun.data.color=(1,.946,.84);aim(sun,(-4,-6,6),(0,0,0))
rim=B.data.objects.new('Himmelslicht',B.data.lights.new('Kante','SUN'));studio.objects.link(rim)
rim.data.energy=1.5;rim.data.angle=.12;rim.data.color=(.63,.86,1);aim(rim,(5,1,4),(0,0,0))
def render(name,w,h,samp=8):
    scene.render.resolution_x=w;scene.render.resolution_y=h;scene.cycles.samples=samp
    scene.render.filepath=str(root/(name+'.png')); B.ops.render.render(write_still=True,scene=scene.name)

# Ein zusammenhängendes Relief für den Steinbruch, ohne Fugen am Raster.
slab=surface('Naturstein • Flächentextur',albedo=rock,normal=normals(h))
if EXPORT:
    for nd in slab.node_tree.nodes:
        if nd.type=='TEX_IMAGE':
            basename='Fels_Farbe' if nd.image.colorspace_settings.name=='sRGB' else 'Fels_Normal'
            nd.image.save(filepath=str(out/(basename+'.png')))
def ledge(name,loc,size,bevel=.007):
    ob=build(name,wall,[cube],slab,None,0,0,world=(loc,size),bevel=bevel)
    visible(ob,1,104);key(ob,115,True)
    return ob
ledge('Sohle',(0,-1,-.5),(14,10,1),0)
ledge('Felswand',(0,2.5,1.5),(14,1,3))
ledge('Stufe links',(-2.75,1.25,.5),(4.5,1.5,1))
ledge('Hochbank',(-3.5,1.25,1.5),(3,1.5,1))
ledge('Stufe rechts',(3.25,1.25,.5),(4.5,1.5,1))
ledge('Fels rechts',(3.75,1.25,1.5),(3.5,1.5,1))
ledge('Kante',(-3.25,-.5,.5),(3.5,2,1))
for x,y,z,j in [(-1.,1.,1.5,3),(1.5,1.,1.5,1),(0,0,.5,0)]:
    ob=clone(samples[0][j],wall,(x,y,z));visible(ob,115,120)
def transform(o,f):
    for keyname in ('location','rotation_euler','scale'):o.keyframe_insert(data_path=keyname,frame=f)
for j,(a,b) in enumerate([(1,16),(17,35),(36,56),(57,80)]):
    ob=clone(samples[0][j],mine,(0,0,.5))
    visible(ob,a,b)
    if j:
        for t,q in [(0,.964),(2,1.006),(4,1.)]:
            ob.scale=(q,q,q);ob.location.z=q*.5;transform(ob,a+t)
drop=clone(samples[0][0],mine,(0,0,.5))
visible(drop,81,101)
for t,z,size,ang in [(0,.53,.38,0),(6,.97,.38,.32),(13,.68,.32,.67),(17,.71,.29,1.0),(20,.95,.003,1.4)]:
    drop.location=(max(0,t-13)*.055,-max(0,t-13)*.12,z)
    drop.scale=(size,)*3; drop.rotation_euler=(ang*.44,ang*.36,ang)
    transform(drop,t+81)
rng=random.Random(192);R=rng.uniform
flakes=[surface('Splitter '+str(i),c) for i,c in enumerate([(.24,.414,.616),(.418,.65,.814),(.18,.34,.50)])]
for j,f in enumerate([17,36,57,81]):
    for i in range([8,12,16,34][j]):
        angle=R(-math.pi,math.pi) if j==3 else R(-2.6,.05)
        direction=V((math.cos(angle),math.sin(angle),0))
        o=build('Splitter',mine,[cube],flakes[i%3],None,0,0,bevel=.086)
        visible(o,f,f+13); size=R(.034,.095)*(1.42 if j==3 else 1)
        start=direction*(.49 if j<3 else .26)+V((0,0,R(.35,.96)))
        speed=R(.58,1.75); vz=R(.51,2.53);spin=R(-.4,.4)
        for t in range(14):
            sec=t/24; z=max(.045,start.z+sec*vz-5.35*sec**2)
            pt=start+sec*speed*direction
            o.location=(pt.x,pt.y,z)
            o.rotation_euler=(i+spin*t,spin*t*.66,t*.13)
            d=size*(1-(t/13)**2);o.scale=(d,d*.87,d*.82)
            transform(o,f+t)
for f,off,scale in [(1,(3.8,-9,4.6),2.76),(17,(3.1,-9,4.3),2.63),(36,(1.6,-9,4.55),2.55),(57,(-2.5,-9,5),2.62),(80,(-6,-8,4.1),2.78),(100,(-6.4,-8,4.3),3.08),(104,(-6.4,-8,4.3),3.08)]:
    camera(f,off,(0,0,.50),scale)
for f in [105,110,114]:camera(f,(4,-10,4.5),(0,0,0),7.55)
for f in [115,120]:camera(f,(3.1,-10,3.95),(.00,.60,1.08),5.28)
for j,n in [(1,'Intakt'),(17,'Anriss'),(36,'Aufbruch'),(57,'Kurz vor dem Zerfall'),(81,'Abgebaut'),(105,'Alle vier Materialien'),(115,'Steinbruch')]:
    scene.timeline_markers.new(n,frame=j)
# Die Welt beleuchtet die Blöcke separat von der Hintergrundfarbe im Katalog.
wn=scene.world.node_tree
lp=wn.nodes.new('ShaderNodeLightPath')
mixnode=wn.nodes.new('ShaderNodeMixRGB')
mixnode.inputs[1].default_value=(.55,.69,.85,1)
mixnode.inputs[2].default_value=(.033,.068,.116,1)
wn.links.new(lp.outputs['Is Camera Ray'],mixnode.inputs[0])
wn.links.new(mixnode.outputs[0],bg.inputs['Color'])
scene.frame_set(110)
scene.render.resolution_x=1500;scene.render.resolution_y=1500;scene.cycles.samples=24
for area in B.context.screen.areas if B.context.screen else []:
    if area.type=='VIEW_3D':
        sp=area.spaces.active;sp.overlay.show_overlays=False;sp.region_3d.view_perspective='CAMERA'
        sp.shading.type='MATERIAL'
if EXPORT:
    B.context.preferences.filepaths.save_version=0 if B.app.background else B.context.preferences.filepaths.save_version
    B.ops.wm.save_as_mainfile(filepath=str(root/'Sonnenhain_V8.blend'),compress=True,copy=True)
    if B.app.background:
        render('Bruchstufen_V8',1500,1500,16)
        scene.frame_set(120);render('Steinbruch_V8',1600,1000,22)
