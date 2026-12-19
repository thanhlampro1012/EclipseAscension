"""Sculpted panels and cross sections in Godot bind metres. Run via star_blend.py --craft."""
from math import cos, sin, pi, tau, exp
from mathutils import Vector as V
from functools import lru_cache

GOLD, BRASS, IVORY = "ffdc95", "c27a43", "ffefcf"
SKY, INK, JADE = "+67fcff", "11162f", "19caba"
WINE, COAL, FIRE = "912840", "24192e", "+ff6b21"
ICE, MOON, NIGHT = "+94ffff", "d7f3ff", "22194d"
X, Y, Z = V((1,0,0)), V((0,1,0)), V((0,0,1))


def slots(name):
    if name=="Drake":
        return ("steel","web")
    if name=="Empress":
        return ("steel","veil","hair","face")
    return ("steel","silk","hair","face")


def finish(slot,nodes,links,paint,bsdf):
    # Retain distinct roughness within one steel slot (enamel, copper, polished edge).
    bsdf.inputs["Roughness"].default_value = {"hair":.55,"silk":.84,"face":.8,"veil":.27}.get(slot,.64)
    if slot=="steel":
        ramp = nodes.new("ShaderNodeValToRGB")
        lo,hi = ramp.color_ramp.elements
        lo.color,hi.color = (.65,.65,.65,1),(.21,.21,.21,1)
        hi.position = .65
        links.new(paint.outputs["Color"],ramp.inputs[0])
        links.new(ramp.outputs[0],bsdf.inputs["Roughness"])


def check(name,objects):
    counts = {o.name:len(o.data.polygons) for o in objects}
    body = sum(n for k,n in counts.items() if k not in ("single","twin_left","twin_right"))
    assert body <= (35000 if name=="Warden" else 65000), (name,body)
    assert all(counts.get(k,0)<=5000 for k in ("single","twin_left","twin_right"))
    assert all(0 < len(v.groups) <= 4 and abs(sum(g.weight for g in v.groups)-1)<.001
               for o in objects for v in o.data.vertices)


@lru_cache(None)
def paint(h):
    rgb = bytes.fromhex(h.lstrip("+"))
    return (*(((c/255+.055)/1.055)**2.4 if c>10 else c/3294.6 for c in rgb),
            .1 if h.startswith("+") else 1.)


def mix(a,b,t):
    return tuple(x+(y-x)*t for x,y in zip(a,b))


def curve(ctrl,t):
    row = list(map(V,ctrl))
    while len(row)>1:
        row = [a.lerp(b,t) for a,b in zip(row,row[1:])]
    return row[0]


class Form:
    def __init__(self,groups,joints):
        self.parts = groups
        self.rig = joints
        self.group = "body"

    def origin(self,b):
        return V(self.rig[b][1:])

    def joint(self,b,parent,at):
        self.rig[b] = [parent,*(V(at)+(self.origin(parent) if parent else V()))]
        return b

    def patch(self,b,slot,rows,wrap=True,cap=True,flip=False):
        # Every row is a ring of (local position, colour, [local UV], [weights]).
        src,ids = [],[]
        n = len(rows[0])
        for row in rows:
            for p,c,*extra in row:
                u,v = extra[0] if extra else (p[0],p[1])
                tint = paint(c) if isinstance(c,str) else c
                src.append([*(self.origin(b)+V(p)),*tint,u,v,*extra[1:]])
        for k in range(len(rows)-1):
            for i in range(n if wrap else n-1):
                a = k*n+i
                d = k*n+(i+1)%n
                ids.extend((a,d,d+n,a,d+n,a+n))
        if cap and wrap:
            end = len(src)-n
            for i in range(1,n-1):
                ids.extend((0,i+1,i,end,end+i,end+i+1))
        self.parts[self.group].append([b,slot,src,ids if flip else ids[::-1]])

    def tube(self,b,path,radii,c,n=8,slot="steel",axis=X,tip=None,weights=None,facets=0):
        path = list(map(V,path))
        rows = []
        for k,(p,r) in enumerate(zip(path,radii)):
            t = k/(len(path)-1)
            tangent = (path[min(len(path)-1,k+1)]-path[max(0,k-1)]).normalized()
            x = V(axis)
            if abs(tangent.dot(x))>.97:
                x = Y if abs(tangent.y)<.9 else Z
            z = tangent.cross(x).normalized()
            x = z.cross(tangent)
            rx,rz = r if isinstance(r,tuple) else (r,r)
            tint = mix(paint(c),paint(tip),t) if tip else paint(c)
            row = []
            for i in range(n):
                a = tau*i/n
                shade = 1-facets*(i%2)
                rgb = (*[v*shade for v in tint[:3]],tint[3])
                pt = p+x*(rx*cos(a))+z*(rz*sin(a))
                row.append((pt,rgb,(pt.x,pt.y),weights[k]) if weights else (pt,rgb))
            rows.append(row)
        self.patch(b,slot,rows)

    def stroke(self,b,ctrl,w,c,tip=None,steps=8,n=6,depth=1.,axis=X,slot="steel",taper=.08,facets=0):
        path,radii = [],[]
        for i in range(steps+1):
            t = i/steps
            r = w*(taper+(1-taper)*(1-t**1.75))*(.75+.25*sin(t*pi))
            path.append(curve(ctrl,t))
            radii.append((r,r*depth))
        self.tube(b,path,radii,c,n,slot,axis,tip,facets=facets)

    def oval(self,b,p,r,c,n=12,m=6,slot="steel"):
        a = [pi*(i/m-.5)*.986 for i in range(m+1)]
        self.tube(b,[V(p)+Y*(r[1]*sin(t)) for t in a],
                  [(r[0]*cos(t),r[2]*cos(t)) for t in a],c,n,slot)

    def gem(self,b,p,r,c,axis=Y,across=X):
        q = V(p)
        self.tube(b,[q-axis*r[1],q-axis*(r[1]*.16),q+axis*(r[1]*.29),q+axis*r[1]],
                  [.0008,(r[0],r[2]),(.72*r[0],.72*r[2]),.0008],c,6,axis=across,facets=.52)

    def loop(self,b,center,r,w,c,n=28,x=X,y=Y):
        path = [V(center)+r*(x*cos(tau*i/n)+y*sin(tau*i/n)) for i in range(n+1)]
        self.tube(b,path,[w]*(n+1),c,5,axis=x.cross(y))


def portrait(f,queen):
    # Cross sections narrow to a rounded V. Angular density peaks at the nose.
    scale = 1.42 if queen else 1.
    b = "head"
    rings = [(-.122,.009,.019,-.069),(-.118,.027,.039,-.051),(-.11,.043,.056,-.038),
             (-.094,.061,.075,-.029),(-.08,.075,.087,-.021),(-.071,.081,.094,-.017),
             (-.066,.085,.097,-.016),(-.062,.087,.099,-.015),(-.058,.089,.1,-.014),
             (-.05,.093,.104,-.012),(-.043,.096,.107,-.01),(-.037,.098,.108,-.009),
             (-.031,.1,.109,-.008),(-.021,.102,.11,-.007),(-.013,.104,.112,-.005),
             (-.004,.105,.114,-.004),(.008,.105,.115,-.003),(.018,.105,.116,-.002),
             (.031,.106,.117,-.001),(.047,.106,.118,0),(.077,.101,.114,.003),
             (.104,.088,.101,.004),(.13,.064,.078,.006),(.15,.01,.016,.007)]
    rows = []
    for y,rx,rz,z in rings:
        row = []
        for j in range(-24,24):
            angle = j*.082 if abs(j)<=16 else (1.312+(abs(j)-16)*(pi-1.312)/8)*(1 if j>0 else -1)
            x = rx*sin(angle)
            a = abs(x)
            depth = z-rz*cos(angle)
            def falloff(cx,cy,sx,sy):
                return exp(-((a-cx)/sx)**2-((y-cy)/sy)**2)
            if cos(angle)>0:
                depth -= .013*falloff(0,-.019,.012,.031)+.014*falloff(0,-.036,.011,.007)
                depth += .006*falloff(.045,.001,.031,.015)
                depth -= .005*falloff(.053,-.029,.037,.019)+.003*falloff(.043,.026,.03,.009)
                depth -= .004*falloff(0,-.066,.018,.003)+.003*falloff(.006,-.058,.012,.003)
            uv = (x*(.94 if queen else 1.),y-(.12*a-.005 if queen else 0)) if cos(angle)>.32 else (.14,y)
            row.append((V((x,y,depth))*scale,"ffe2ce",uv))
        rows.append(row)
    f.patch(b,"face",rows,flip=True)
    for s in [-1,1]:
        f.oval(b,V((s*.102,-.021,.002))*scale,V((.017,.033,.018))*scale,"e89c8b")
        f.oval(b,V((s*.108,-.021,-.009))*scale,V((.009,.021,.011))*scale,"ba6e68",8,4)
        f.loop(b,V((s*.11,-.061,-.009))*scale,.013*scale,.0024*scale,GOLD,16)
        f.gem(b,V((s*.11,-.091,-.009))*scale,(.007*scale,.019*scale,.005*scale),ICE if queen else SKY)
    # A continuous cap closes the hairline behind the individual locks.
    cap = []
    for i in range(9):
        row = []
        for j in range(28):
            a = j*tau/28
            t = .045+(1.72-.68*cos(a))*(i/8)
            p = V((.121*sin(t)*sin(a),.016+.157*cos(t),.009-.139*sin(t)*cos(a)))
            row.append((p*scale,"989eda" if queen else "b3c8eb"))
        cap.append(row)
    f.patch(b,"hair",cap,cap=False)
    for j in range(-6,7):
        u = j/6
        a = abs(u)
        length = .036+.023*sin(j*1.52)-.13*a**6
        path = [(.015,.16,.006),(.09*u,.159,-.116),
                (.119*u-.016,.08,-.171+.062*a*a),(.113*u-.011,length,-.144+.066*a*a)]
        f.stroke(b,[V(p)*scale for p in path],scale*(.021+.005*a),
                 "9ea4eb" if queen else "aec2e9",MOON,9,6,.43,slot="hair",taper=.025)
    for s in [-1,1]:
        for j in range(6):
            z = -.07+.039*j
            ctrl = [(0,.164,.014),(s*.123,.138,z),(s*(.146-.006*j),-.003,z+.03),
                    (s*(.127-.01*j),-.114-.046*cos(2*j),z+.07)]
            f.stroke(b,[V(p)*scale for p in ctrl],.038*scale,"abb6eb",MOON,8,6,.42,Z,"hair")
        for j in range(2):
            b0 = "head" if queen else "lock"+str(int(s>0))
            offset = f.origin("head")-f.origin(b0)
            ctrl = [(s*.082,.105,-.067),(s*.132,.047,-.098),
                    (s*(.089+j*.05),-.089,-.088),(s*(.148-j*.035),-.189+j*.05,-.056)]
            f.stroke(b0,[V(p)*scale+offset for p in ctrl],(.022-j*.008)*scale,
                     "b5c3f0",MOON,10,6,.53,slot="hair")

def glove(f,b,s,loose=False):
    # The dorsal surface shares its boundary loops with the four fingers and thumb.
    start = len(f.parts[f.group])
    def palm(i,j,k):
        y = -.048+.012*j
        return V((s*(.022+.012*i+.002*sin(pi*j/8)),y,k*.022))
    def cell(a,d,e,g):
        f.patch(b,"steel",[[(a,INK),(d,INK)],[(g,INK),(e,INK)]],False,False,s<0)
    for j in range(8):
        for k in [-1,1]:
            x = 2 if k>0 else 0
            cell(palm(x,j,-k),palm(x,j+1,-k),palm(x,j+1,k),palm(x,j,k))
        if j<4 or j>=6:
            for i in range(2):
                cell(palm(i,j,1),palm(i+1,j,1),palm(i+1,j+1,1),palm(i,j+1,1))
    for k in [-1,1]:
        j = 8 if k>0 else 0
        for i in range(2):
            cell(palm(i,j,k),palm(i+1,j,k),palm(i+1,j,-k),palm(i,j,-k))
    for j in range(5):
        thumb = j==4
        h = 4 if thumb else j*2
        k = 1 if thumb else -1
        loop = [(1,0),(2,0),(2,1),(2,2),(1,2),(0,2),(0,1),(0,0)]
        if not thumb:
            loop = loop[::-1]
        rows = [[(palm(i,h+v,k),INK) for i,v in loop]]
        # Tangent initially points out of the hand, then curves around a 38 mm grip.
        for step in range(1,9):
            t = step/8
            a = t*(2.45 if thumb else 2.84-.09*abs(2-j))
            r = .0117*(1-.19*t)*(.34 if step==8 else .87 if step in (3,6,7) else 1.)
            center = V((s*(.034*cos(a)-.003*t),-.036+.024*(h//2)+(.029*t if thumb else -.003*t),
                        k*(.021*(1-t)**2+.029*sin(a))))
            if loose and not thumb:
                center += V((-s*.015*t,0,-.031*t))
            side = V((s*cos(a),0,k*sin(a)))
            row = []
            for i,v in loop:
                d = (side*(i-1)+Y*(v-1)).normalized()
                tint = "425276" if step in (2,5) else "222544"
                row.append((center+d*r,tint))
            rows.append(row)
        # The start cap is the opening in the palm.
        f.patch(b,"steel",rows,cap=False,flip=s<0)
        p = f.parts[f.group][-1]
        for i in range(1,7):
            tri = [64,64+i,65+i]
            p[3].extend(tri if s<0 else tri[::-1])
    pts,ids = [],[]
    for _,_,v,tri in f.parts[f.group][start:]:
        ids.extend(i+len(pts) for i in tri)
        pts.extend(v)
    f.parts[f.group][start:] = [[b,"steel",pts,ids]]
    f.gem(b,(s*.049,.009,0),(.014,.034,.005),BRASS,Y,Z)
    f.gem(b,(s*.053,.012,0),(.007,.017,.004),SKY,Y,Z)
    for i in range(4):
        f.stroke(b,[(s*.045,-.036+i*.024,-.007),(s*.052,-.036+i*.024,-.025),
                    (s*.024,-.036+i*.024,-.038)],.0028,GOLD,steps=4,n=4,taper=.7)


def panels(f):
    for i in range(-2,3):
        b = "hem"+str(i+2)
        path = [(-i*.022,-.414,-.172),(.019*i,-.698,-.143),(.057*i-.079,-.89,.116),
                (.074*i-.088,-1.232+.102*abs(i)-.039*i,.181+.051*i)]
        rows = []
        for j in range(13):
            t = j/12
            center = curve(path,t)
            w = .056+.04*sin(t*pi*.84)-.063*t**6
            row = []
            for sign in (1,-1):
                for k in range(-5,6):
                    u = -sign*k/5
                    fold = (.007+.009*t)*sin(5.6*u+2*t+i)+.012*u*u
                    p = center+V((u*w,.058*t**4*abs(u),fold+sign*.004))
                    c = ("193a60" if k%3 else "28446e") if sign>0 else "38dfcb"
                    if abs(k)==5 or j==12:
                        c = GOLD
                    elif abs(k)==4 or j==11:
                        c = BRASS
                    row.append((p,c))
            rows.append(row)
        f.patch(b,"silk",rows)
        for s in [-1,1]:
            path = [rows[k][5+3*s][0]+Z*.004 for k in range(6,12)]
            f.tube(b,path,[.002]*6,GOLD,4,axis=X)
        f.gem(b,rows[9][5][0]+Z*.017,(.014,.063,.009),GOLD)
        f.gem(b,rows[9][5][0]+Z*.024,(.008,.045,.006),SKY)


def blade(f,key):
    f.group = key
    b = "grip_L" if key=="twin_left" else "grip_R"
    twin = key.startswith("twin")
    height = 1.13 if twin else 1.56
    w = .029
    # Keep the crossguard and wrapped handle. Mill both faces of the blade.
    f.parts[key] = [part for i,part in enumerate(f.parts[key][:19]) if i not in (0,1,4)]
    rows = []
    for j in range(14):
        t = j/13
        y = .135+(height-.135)*t
        x = .13*max(0,(y-.32)/.81)**3 if twin else 0.
        scale = .003 if j==13 else (1-.26*t)*(.78 if j==12 else 1)
        row = []
        for sign in (1,-1):
            for u,h,c in [(-1,0,MOON),(-.64,.009,"90accf"),(-.31,.014,INK),
                          (-.14,.009,SKY),(.14,.009,SKY),
                          (.31,.014,INK),(.64,.009,"d2ecff")]:
                row.append(((x+sign*u*w*scale,y,sign*h*scale),c))
        rows.append(row)
    f.patch(b,"steel",rows,flip=True)
    for sign in [-1,1]:
        f.loop(b,(0,.212,sign*.019),.035,.003,GOLD,16)
        f.gem(b,(0,.213,sign*.023),(.012,.05,.007),SKY)
    f.group = "body"


def empress(f):
    f.joint("root","",(0,0,0))
    f.joint("pelvis","root",(0,0,0))
    b = f.joint("spine","pelvis",(0,0,0))
    f.joint("chest_lock",b,(0,1.42,-.19))
    f.joint("head",b,(0,1.88,0))
    portrait(f,True)
    # Faceted silk corset with nested clavicle plates.
    rings = [(.082,.721,.687),(.104,.74,.72),(.18,.71,.69),(.33,.579,.56),(.62,.417,.394),
             (.86,.331,.304),(1.04,.29,.263),(1.16,.227,.217),(1.22,.194,.172),(1.28,.184,.162),
             (1.36,.201,.166),(1.45,.256,.217),(1.516,.282,.221),(1.592,.29,.138),
             (1.628,.175,.112),(1.655,.087,.086),(1.772,.078,.077)]
    rows = []
    for j,(y,w,d) in enumerate(rings):
        row = []
        for i in range(64):
            a = tau*i/64
            flute = .94+.06*cos(12*a)
            c = [NIGHT,"4657b7","594f9e","282265"][i%4]
            if j in (1,8,9,14):
                c = GOLD if i%3 else BRASS
            if j>=15:
                c = "f2bfae"
            row.append(((w*cos(a)*flute,y,-d*sin(a)*flute),c))
        rows.append(row)
    f.patch(b,"steel",rows)
    for s in [-1,1]:
        for k in range(5):
            h = 1.27+k*.064
            f.stroke(b,[(0,h,-.192-.019*k),(.141*s,h+.025,-.227),
                        (.229*s,h+.119,-.11),(.296*s,h+.16,-.063)],
                     .059,"5176ca",MOON,9,6,.31,Y,facets=.45)
        f.stroke(b,[(0,1.414,-.233),(.116*s,1.496,-.256),(.29*s,1.705,-.057)],
                 .014,BRASS,GOLD,10,6)
    f.gem(b,(0,1.48,-.277),(.067,.137,.034),GOLD)
    f.gem(b,(0,1.48,-.306),(.049,.109,.024),ICE)
    f.loop("head",(0,.168,.012),.193,.018,GOLD,48,X,Z)
    f.loop("head",(0,.187,.012),.202,.007,ICE,48,X,Z)
    for i in range(15):
        a = tau*i/15
        radial = V((sin(a),0,-cos(a)))
        h = .22+.084*cos(3*a)+.078*(i%2)+.082*cos(a)
        base = Y*.113+radial*.19
        v = (radial*.47+Y).normalized()
        f.gem("head",base+v*h*.44,(.054,h*.5,.049),"93b7ff",v,radial.cross(Y))
        f.gem("head",base+v*h*.41+radial*.037,(.015,h*.41,.013),ICE if i%2 else GOLD,v,radial.cross(Y))
    f.gem("head",(0,.116,-.22),(.034,.086,.021),GOLD)
    f.gem("head",(0,.116,-.238),(.022,.063,.016),ICE)
    for i in range(4):
        s = -1 if i<2 else 1
        lock = f.joint("lock%d"%i,"head",(s*(.165-i%2*.079),.055,.077+i%2*.108))
        end = f.joint("fall%d"%i,lock,(0,-.607,.105))
        for j in range(4):
            ctrl = [(0,.064,0),(s*.154,-.29,.127),(-s*.12,-.767,.123*j),
                    (s*(.151+.113*cos(i+j)), -1.36+.203*sin(j*4+i),.36+.136*cos(j*2))]
            ts = [k/17 for k in range(18)]
            weights = [min(1.,max(0.,(t-.34)*3.5)) for t in ts]
            f.tube(lock,[curve(ctrl,t) for t in ts],
                   [(.061*(1-.98*t**4),.024*(1-.9*t**5)) for t in ts],
                   "b6befb",8,"hair",X,"7499ed" if j%2 else MOON,
                   [{lock:1-w,end:w} for w in weights],.12)
    for side,s in [("_L",-1),("_R",1)]:
        f.joint("foot"+side,"pelvis",(s*.14,.084,0))
        arm = f.joint("arm"+side,b,(s*.34,1.6,0))
        elbow = f.joint("elbow"+side,arm,(0,-.35,0))
        hand = f.joint("grip"+side,elbow,(0,-.345,0))
        for anchor,r,c in [(arm,.095,"323072"),(elbow,.087,"958de6")]:
            f.tube(anchor,[(0,-t,0) for t in (-.04,0,.083,.171,.257,.306,.354)],
                   [r*x for x in (.44,.99,1.04,.93,.78,.69,.53)],c,16,tip=MOON,facets=.17)
        for j in range(4):
            ctrl = [(-.094*s,-.031*j,-.014),(.033*s,.087-.063*j,-.059),
                    (.147*s,.135-.127*j,.102),(.239*s,.178-.172*j,.231)]
            f.stroke(arm,ctrl,.092,"5458bd",MOON,7,6,.45,Z,facets=.53)
            f.stroke(arm,[V(q)-Z*.061 for q in ctrl],.008,BRASS,GOLD,7,5)
        for j in range(3):
            f.loop(elbow,(0,-.297+.03*j,0),.072+j*.009,.007,GOLD,24,X,Z)
        f.tube(hand,[(0,-t,0) for t in (-.031,.01,.049,.093,.123)],
               [(.04,.032),(.043,.035),(.058,.029),(.056,.024),(.047,.015)],"a4b9eb",14,tip=MOON)
        f.gem(hand,(0,-.061,-.03),(.021,.046,.009),GOLD)
        for i in range(5):
            thumb = i==4
            q = (-s*.047,-.044,0) if thumb else ((i-1.5)*.026,-.108,0)
            finger = f.joint("digit"+side+str(i),hand,q)
            length = [.11,.123,.114,.091,.088][i]
            tip = f.joint("nail"+side+str(i),finger,(0,-length*.51,0))
            path = [(0,-length*t,-.012*t*t) for t in (0,.1,.33,.48,.58,.8,.94,1)]
            f.tube(finger,path,[.015,.015,.012,.013,.012,.011,.01,.005],"cad6fd",9,tip=MOON,
                   weights=[{finger:1-t,tip:t} for t in (0,0,0,.23,.78,1,1,1)])
            f.loop(finger,(0,-.023,0),.014,.0023,GOLD,12,X,Z)
            f.gem(tip,(0,-length*.43,-.019),(.008,.022,.004),ICE)
        if s==1:
            f.joint("fx_tip","nail_R0",(0,-.055,0))
            f.joint("fx_base",hand,(0,-.108,0))
    for i in range(12):
        a = tau*i/12
        out = V((-sin(a),0,-cos(a)))
        across = V((cos(a),0,-sin(a)))
        b = f.joint("train%d"%i,"spine",Y*1.22+out*.21)
        for layer in range(2):
            rows = []
            for k in range(14):
                t = k/13
                row = []
                for j in range(-5,6):
                    u = j/5
                    width = (.07+.165*sin(2.25*t)-.165*t**6)*(1-.24*layer)
                    radius = .06*layer+.02*u*u+.017*sin(5*u+3*t)+.083*t**3
                    y = -(1.22-.24*layer-.067*(i%2))*t+.117*t**4*abs(u)
                    p = Y*y+out*radius+across*(u*width)
                    c = ("6cbdf7" if layer else ("6553ac" if i%2 else NIGHT))
                    if abs(j)==5 or k==13:
                        c = MOON if layer else GOLD
                    if abs(j)==4 or k==12:
                        c = "5a90d9"
                    row.append((p,c))
                rows.append(row)
            f.patch(b,"veil" if layer else "steel",rows,wrap=False)
        f.gem(b,-Y*.79+out*.162,(.061,.269,.028),"7398fc",Y,across)
        f.gem(b,-Y*.792+out*.187,(.023,.197,.012),ICE,Y,across)
    b = f.joint("halo","spine",(0,1.91,.45))
    for r,c in [(.79,GOLD),(.73,ICE),(.692,"7393e9")]:
        f.loop(b,(0,0,0),r,.014 if c==GOLD else .007,c,72)
    for i in range(12):
        u = V((-sin(i*pi/6),cos(i*pi/6),0))
        ray = f.joint("ray%d"%i,b,u*.86)
        h = .25 if i%2==0 else .127
        for j,c in enumerate([GOLD,MOON,ICE]):
            f.gem(ray,-Z*(j*.039),(.078-j*.027,h*(1-.2*j),.036),c,u,Z)
    b = f.joint("gem","spine",(0,1.52,-.83))
    f.gem(b,(0,0,0),(.112,.165,.075),ICE)
    f.loop(b,(0,0,0),.23,.023,GOLD,36)
    f.loop(b,(0,0,0),.202,.006,ICE,36)

def drake(f):
    f.joint("root","",(0,0,0))
    f.joint("pelvis","root",(0,0,0))
    f.joint("spine","pelvis",(0,1.46,0))
    f.joint("chest_lock","spine",(0,0,-.44))
    f.joint("ribs","spine",(0,0,0))
    # Three flexible sections beneath overlapping rigid scutes.
    parent = "spine"
    for i in range(3):
        parent = f.joint("neck%d"%i,parent,(0,.27,-.205))
    f.joint("head",parent,(0,.27,-.205))
    f.joint("jaw","head",(0,-.23,-.08))
    f.joint("throat","jaw",(0,.11,-.41))
    f.joint("fx_mouth","jaw",(0,.23,-.64))
    f.tube("ribs",[(0,-.13,1.26),(0,-.1,1.11),(0,-.08,.81),(0,-.07,.42),
                   (0,0,.05),(0,.03,-.32),(0,.05,-.57),(0,.11,-.76)],
           [.16,.39,(.52,.48),(.65,.54),(.76,.67),(.73,.68),(.54,.49),.26],
           COAL,28,tip="762b3b",facets=.18)
    for i in range(8):
        y = -.52+.154*i
        z = -.46-.36*sin(.38+i*.32)
        w = .49-.125*abs(i-3)/3
        for s in (-1,1):
            f.stroke("ribs",[(0,y,z),(s*w*.81,y+.025,z+.071),(s*w*1.2,y+.24,z+.265)],
                     .102,BRASS if i%3==2 else WINE,"341c39",6,6,.47,Y,facets=.4)
            f.stroke("ribs",[(0,y-.059,z-.01),(s*w*.71,y,z+.038),(s*w,y+.14,z+.18)],
                     .012,FIRE,BRASS,5,4)
    path,radii,weights = [],[],[]
    for j in range(19):
        t = j/18
        path.append((0,.01+.88*t,-.04-.65*t-.089*sin(t*pi)))
        r = .46-.174*t+.03*sin(t*6*pi)
        radii.append((r,r*1.13))
        k = min(2,j//6)
        blend = j/6-k
        weights.append({"neck%d"%k:1-blend,"head" if k==2 else "neck%d"%(k+1):blend})
    f.tube("neck0",path,radii,COAL,24,tip="642539",weights=weights)
    for j in range(3):
        b = "neck%d"%j
        for k in range(2):
            r = .475-j*.06-k*.026
            for i in range(10):
                a = tau*(i+k*.5)/10
                v = V((sin(a),.60*cos(a),.8*cos(a)))
                u = V((cos(a),-.6*sin(a),-.8*sin(a)))
                p = V((0,.15*k,-.1*k-.055))+v*r
                f.stroke(b,[p-v*.045,p+v*.054+Y*.118,p+v*.083+Y*.218+Z*.025],
                         r*.34,BRASS if i%5==0 else "9e3540",COAL,4,6,.35,u,facets=.48)
        f.stroke(b,[(0,.15,.24),(0,.39,.46),(0,.5,.73)],.124,COAL,BRASS,6,6,facets=.42)
    # Nasal ridge, recessed palate, mandibular rail, ember nested in the pharynx.
    f.tube("head",[(0,.046,.33),(0,.033,.21),(0,.045,.05),(0,.02,-.16),(0,.03,-.37),
                   (0,-.011,-.54),(0,-.047,-.69),(0,-.085,-.86),(0,-.06,-.981),(0,-.076,-1.038)],
           [.115,.269,(.372,.309),(.435,.34),(.422,.29),(.314,.21),(.241,.158),
            (.227,.128),(.231,.134),(.156,.077)],"391933",24,tip="a84437",facets=.24)
    f.tube("jaw",[(0,0,.098),(0,-.04,-.08),(0,-.092,-.26),(0,-.103,-.46),
                  (0,-.093,-.67),(0,-.08,-.843),(0,-.049,-.935)],
           [.172,(.316,.143),(.278,.105),(.247,.094),(.201,.094),(.19,.078),(.119,.062)],
           COAL,20,tip=WINE,facets=.23)
    f.stroke("jaw",[(0,.024,-.18),(0,.004,-.49),(0,.003,-.798)],.125,"fb5735","841730",9,10,.37)
    f.oval("throat",(0,0,0),(.116,.105,.142),"+ffce52",18,10)
    for j in range(4):
        f.loop("throat",(0,0,-.036*j),.134-.019*j,.009,FIRE if j%2 else BRASS,24)
    for i in range(6):
        p = V((0,.307-.061*i,-.298-.122*i))
        f.stroke("head",[p+Z*.012,p+Y*.055,p+Z*(.34-.033*i)+Y*(.31-.035*i)],
                 .11-.011*i,"942536",GOLD,6,6,.71,facets=.51)
    for s in [-1,1]:
        for b,k in [("head",1),("jaw",-1)]:
            for i in range(9):
                x = s*(.25-.013*i)
                z = -.42-.067*i if k>0 else -.301-.067*i
                y = -.157 if k>0 else -.035
                h = (.225 if i in (2,6) and k==1 else .084+.025*cos(2*i))*(1 if k==1 else .76)
                f.stroke(b,[(x,y,z),(x,y-k*h*.76,z-.021),(x*.89,y-k*h,z+.016)],
                         .044 if h>.14 else .026,"ed9553",IVORY,5,6)
        f.stroke("head",[(s*.11,-.182,-1.012),(s*.185,-.227,-.805),(s*.281,-.153,-.504),
                         (s*.464,.062,-.221)],.033,GOLD,"a74029",10,6,.6,Y)
        f.oval("head",(s*.113,-.038,-1.038),(.062,.041,.032),COAL,12,5)
        f.oval("head",(s*.117,-.036,-1.066),(.033,.016,.012),FIRE,10,4)
        f.stroke("head",[(s*.041,-.065,-1.06),(s*.086,.061,-1.08),
                         (s*.196,.038,-1.021),(s*.261,.063,-.749)],.03,BRASS,COAL,9,7)
        for k in range(4):
            z = -.933+.115*k
            f.stroke("head",[(s*.014,.067+.042*k,z),(s*.187,.091+.04*k,z-.031),
                             (s*(.239+.022*k),-.074,z+.083)],
                     .053,"a23434",COAL,6,6,.45,Z,facets=.52)
        # Layered carapace covers the junction between ribs and front legs.
        for k in range(6):
            y = .37-.145*k
            for j in range(4):
                z = -.52+.27*j
                w = (.63-.049*abs(j-2)-.022*(k-2)**2)*s
                p = V((w,y,z))
                f.stroke("ribs",[p,p+V((.23*s,.013,.09)),p+V((.28*s,-.084,.39))],
                         .132,"8e293b" if k%2 else "5c2035",COAL,6,6,.49,Y,facets=.45)
                f.stroke("ribs",[p,p+V((.249*s,.048,.089)),p+V((.302*s,-.054,.39))],
                         .018,BRASS,GOLD,5,4)
        for j in range(4):
            f.stroke("ribs",[(s*.12,.39,.89-j*.355),(s*.37,.647,.831-j*.39),
                            (s*.49,.814,.99-j*.397)],.148,COAL,BRASS,6,7,facets=.41)
        # Slit pupils are canted outwards, readable from both sides.
        p = V((s*.303,.065,-.569))
        across = V((.8*s,.29,.55))
        f.gem("head",p,(.065,.17,.072),COAL,across,Y)
        f.gem("head",p-Z*.027,(.042,.123,.057),"+ffae22",across,Y)
        f.gem("head",p-Z*.083,(.011,.041,.013),INK)
        f.oval("head",p+V((s*.011,.016,-.094)),(.009,.01,.009),IVORY,8,4)
        for i in range(5):
            y = .173-.087*i
            ctrl = [(s*.19,y-.059,-.667+.039*i),(s*.387,y+.034,-.541),
                    (s*(.51+.025*i),y+.117,-.171),(s*(.628+.047*i),y+.34-.126*i,.246+.061*i)]
            f.stroke("head",ctrl,.092,BRASS if i==0 else "89233b",COAL,9,8,.69,Y,facets=.47)
            f.stroke("head",[V(p)-Z*.037+Y*.038 for p in ctrl],.014,GOLD,BRASS,7,5)
        ctrl = [(s*.243,.151,-.14),(s*.794,.449,.021),(s*.515,.896,.433),(s*.92,1.275,.975)]
        f.stroke("head",ctrl,.192,"903935",IVORY,16,12,facets=.29)
        for i in range(3):
            a = curve(ctrl,.34+.16*i)
            f.stroke("head",[a,a+V((s*.26,.12,.034)),a+V((s*(.49-.066*i),.42,.26))],
                     .106-.02*i,BRASS,IVORY,8,7,facets=.33)
        for i in range(8):
            a = .1+.068*i
            p = curve(ctrl,a)
            tangent = (curve(ctrl,a+.018)-p).normalized()
            h = .201*(.75+.25*sin(a*pi))*(1-.92*a**1.75)
            f.tube("head",[p,p+tangent*.028,p+tangent*.041],[h,h+.009,h-.009],BRASS,10,tip=GOLD)
        wing(f,s)
        paws(f,s)
    parent = "spine"
    for i in range(7):
        b = f.joint("tail%d"%i,parent,(0,-.15,.94) if i==0 else (0,0,.52))
        parent = b
    for i in range(6):
        b = "tail%d"%i
        w = .31-.043*i
        f.tube(b,[(0,0,t*.13) for t in range(5)],[w-.011*j for j in range(5)],"703145",16,
               tip=COAL,weights=[{b:1-j/4,"tail%d"%(i+1):j/4} for j in range(5)],facets=.3)
        for k in range(3):
            f.stroke(b,[(0,w*.71,.152*k),(0,w+.101,.071+.152*k),(0,w*1.82,.37+.152*k)],
                     w*.33,WINE,GOLD,5,6,facets=.41)
        for s in (-1,1):
            for j in range(3):
                f.stroke(b,[(s*w*.81,.036,j*.145),(s*w*1.16,.048,j*.15+.09),
                            (s*w*.88,.097,j*.15+.31)],w*.29,BRASS,COAL,5,5,.64,Y)
    f.gem("tail6",(0,0,.128),(.147,.323,.091),FIRE,Z)


def wing(f,s):
    side = "_R" if s>0 else "_L"
    b = f.joint("wing"+side,"spine",(s*.56,.39,.09))
    e = V((s*1.25,1.54,-.21))
    fold = f.joint("fan"+side,b,e)
    f.stroke(b,[(0,0,0),(s*.81,.391,-.297),e],.264,COAL,WINE,12,12,taper=.55,facets=.29)
    f.oval(b,e,(.204,.189,.181),BRASS)
    f.stroke(b,[e,e+V((s*.073,.534,-.033)),e+V((s*.369,.797,.167))],.127,WINE,IVORY,10,8)
    for j in range(5):
        p = e.lerp(V(),.17*j)
        f.stroke(b,[p,p+V((s*.04,.16,-.21)),p+V((s*.36,.34,-.161))],.111,COAL,GOLD,6,6)
    tips = [V((s*x,y,z))-e for x,y,z in [(4.47,1.12,.34),(3.22,-.39,.77),(2.02,-.93,1.09),
                                           (.99,-1.07,1.01),(0,-.27,.48)]]
    def spline(j,t):
        return t*tips[j]+V((s*(.29-.036*j),.43-.063*j,-.176))*sin(pi*t)
    for j in range(5):
        ctrl = [spline(j,k/13) for k in range(14)]
        r = .114 if j==0 else .056
        f.tube(fold,ctrl,[r*(1-.973*k/13) for k in range(14)],"511d33",8,axis=Z,tip=GOLD,facets=.36)
        if j==4:
            break
        rows = []
        for k in range(17):
            row = []
            for i in range(17):
                u = i/16
                scallop = sin(pi*u)
                notch = max(0,1-abs(i-(4+(j*3)%9)))*(.113+.049*sin(j+s))
                t = .018+.982*k/16*(1-.118*scallop-notch-.027*scallop*sin(u*17+j))
                p = spline(j,t).lerp(spline(j+1,t),u)+Z*(.197*scallop*sin(t*2.46))
                row.append((p,(k/16,u,0,1),(u,t),{fold:1.,b:0.}))
            rows.append(row)
        f.patch(fold,"web",rows,wrap=False)
        for i in (4,9,13):
            path = [rows[k][i][0]-Z*.009 for k in range(2,17)]
            f.tube(fold,path,[.012*(1-k/16) for k in range(15)],WINE,4,axis=Z,tip=BRASS)


def paws(f,s):
    for rear in (False,True):
        side = ("_hind" if rear else "")+("_R" if s>0 else "_L")
        foot = f.joint("foot"+side,"root",(s*(.91 if rear else .77),.145,1.32 if rear else -.04))
        for k in ["thigh","shin"]:
            b = f.joint(k+side,"root",(s*.82,1.35 if k=="thigh" else .76,.96 if rear else .11))
            r = .327 if k=="thigh" else .235
            f.tube(b,[(0,-t,0) for t in (-.12,0,.23,.48,.71,.93,1.08)],
                   [r*x for x in (.58,1.,1.13,1.,.82,.7,.47)],WINE,14,tip=COAL,facets=.2)
            for i in range(4):
                y = -.17*i-.07
                f.stroke(b,[(0,y,-r*.82),(s*r*.67,y-.1,-r),(s*r*1.33,y-.16,-.018)],
                         r*.53,"a43e3c",BRASS,5,6,.49,Y,facets=.43)
        f.oval(foot,(0,.014,0),(.254,.157,.278),COAL,16,8)
        for i in (-1,0,1):
            z = -.54+.089*abs(i)
            f.tube(foot,[(i*.11,.042,0),(i*.142,.042,-.153),(i*.17,.031,-.231),
                         (i*.187,-.029,-.325)],[.103,.117,.104,.066],WINE,10,tip=BRASS)
            f.stroke(foot,[(i*.179,.011,-.241),(i*.221,.042,z+.082),(i*.237,-.144,z)],
                     .091,BRASS,IVORY,8,8,facets=.26)


def knight(f):
    f.parts["body"] = [a for a in f.parts["body"] if a[0] not in ("grip_R","hand_L")
                       and a[:2]!=["head","silk"]]
    glove(f,"grip_R",1)
    glove(f,"hand_L",-1,True)
    # Preserve the original tapered profile at 15 m. Add relief below fx_base.
    f.group = "single"
    for sign in [-1,1]:
        f.loop("grip_R",(0,.212,sign*.019),.035,.003,GOLD,16)
    f.group = "body"
    for i in range(13):
        u = (i-6)/6
        ctrl = [(0,.169,.044),(-.031,.47+.08*cos(i),.24),(-.26+.14*u,.25+.24*u,.66),
                (-.43+.19*u,-.19+.32*u,.87+.09*cos(i*3))]
        f.stroke("head",ctrl,.039,"40152b","ff6748" if i%3==0 else "d02042",15,8,.3,Y,"silk",.025)
    for b,y,z,r in [("spine",.365,-.213,.081),("head",.126,-.186,.037)]:
        center = V((0,y,z))
        f.loop(b,center,r,.004,GOLD)
        f.loop(b,center,r*.78,.0025,BRASS)
        for i in range(12):
            a = i*pi/6
            v = X*sin(a)+Y*cos(a)
            f.gem(b,center+v*r,(.005,.016 if i%3==0 else .007,.004),GOLD,v,Z)
        f.gem(b,center,(r*.42,r*1.24,.014),BRASS)
        f.gem(b,center-Z*.012,(r*.27,r*.78,.012),FIRE)
    for s in [-1,1]:
        arm = "arm_"+("L" if s<0 else "R")
        for k in range(3):
            y = .056-k*.058
            f.stroke(arm,[(-.033*s,y,-.087),(.082*s,y+.04,-.154),(.155*s,y-.078,-.063)],
                     .01,BRASS,GOLD,9,6,.4,Y)
        for k in range(4):
            start = (.04*s,.42-.039*k,-.199+.005*k)
            end = (.223*s,.476-.037*k,-.085)
            f.stroke("spine",[start,(.126*s,.524-.04*k,-.178),end],.006,GOLD,BRASS,9,5,.52,Y)
    # Two shorter, forward ranks split around the original eight long pinions.
    f.group = "wings"
    for s in [-1,1]:
        for layer in [1,2]:
            for i in range(8):
                a = .41+.245*i+.045*layer
                length = 1.61-.35*layer
                tip = V((s*(.26+length*sin(a)),length*cos(a)-.09,.39+.064*i-.15*layer))
                ctrl = [(.11*s,.14,.066),(.38*s,.45-.09*i,-.09*layer),
                        (.85*tip.x,tip.y*.56+.27,.24-.14*layer),tip]
                f.stroke("wings",ctrl,.103-.014*layer,COAL,"cc4a43" if layer==1 else BRASS,
                         10,6,.26,Y,facets=.51)
                f.stroke("wings",[V(p)-Z*.026 for p in ctrl],.009,GOLD,FIRE,8,4,1,Y)
    f.group = "body"


def model(name,groups,joints):
    form = Form(groups,joints)
    if name=="Warden":
        warden(form)
    elif name=="Knight":
        knight(form)
    elif name=="Drake":
        drake(form)
    else:
        empress(form)


def warden(f):
    f.parts["body"] = [a for a in f.parts["body"] if a[0] not in ("head","pony","lock0","lock1","grip_R")
                       and not a[0].startswith("hem")]
    f.parts["free_hand"] = []
    for part in f.parts["body"]:
        if part[0]=="spine":
            for p in part[2]:
                p[0] *= 1-.08*exp(-((p[1]-1.12)/.104)**2)
    portrait(f,False)
    f.joint("cascade","pony",(0,-.094,.194))
    f.joint("cascade_end","cascade",(0,-.168,.065))
    for j in range(-4,5):
        u = j/4
        ctrl = [(0,.034,.02),(.102*u,.214,.194),(.145*u,-.144,.29),
                (.19*u+.04*sin(j),-.58+.126*cos(j*2),.29+.105*cos(j))]
        path,radii,weights = [],[],[]
        for i in range(15):
            t = i/14
            path.append(curve(ctrl,t))
            w = (.035+.009*cos(j))*(.55+.52*sin(pi*t))*(1-.98*t**5)
            radii.append((w,w*.58))
            a = min(1,max(0,(t-.27)*3))
            h = min(1,max(0,(t-.64)*3))
            weights.append({"pony":1-a,"cascade":a-h,"cascade_end":h})
        f.tube("pony",path,radii,"aac7e6",6,"hair",X,MOON,weights,.1)
    f.loop("pony",(0,.036,.052),.054,.009,GOLD,22,X,Y)
    for s in [-1,1]:
        f.stroke("head",[(s*.084,.048,-.103),(s*.134,.098,-.083),(s*.166,.129,-.043)],
                 .012,BRASS,GOLD,6,5,.4)
        f.gem("head",(s*.108,.064,-.102),(.009,.022,.008),SKY)
        f.stroke("arm_"+("L" if s<0 else "R"),[(0,.032,-.048),(.086*s,.086,-.018),(.128*s,.058,.051)],
                 .026,"365378",MOON,6,6,.5,Z)
    panels(f)
    glove(f,"grip_R",1)
    for k in ("single","twin_left","twin_right"):
        blade(f,k)
    f.group = "twin_left"
    glove(f,"grip_L",-1)
    f.group = "free_hand"
    glove(f,"hand_L",-1,True)
    f.group = "body"
