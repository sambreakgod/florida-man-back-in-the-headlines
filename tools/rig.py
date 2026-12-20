"""Bake the CC0 MakeHuman base into a clothed, reduced 50-joint mesh.
Inputs in argv[1] are base.obj, default.mhskel and default_weights.mhw.
Run from pc with numpy installed, then run bake.gd with Godot 4.3."""
import json
import sys
from pathlib import Path
import numpy as np

source = Path(sys.argv[1])
bones = json.loads((source / "default.mhskel").read_text())["bones"]
weights = json.loads((source / "default_weights.mhw").read_text())["weights"]
verts, faces = [], []
group = ""
for line in (source / "base.obj").read_text().splitlines():
    if line.startswith("v "):
        verts.append(list(map(float, line.split()[1:4])))
    if line.startswith("g "):
        group = line.split()[1]
    if line.startswith("f ") and group == "body":
        face = [int(p.split("/")[0])-1 for p in line.split()[1:]]
        for i in range(1, len(face)-1):
            faces.append([face[0], face[i], face[i+1]])

def channel(name):
    while name:
        for i, prefix in enumerate(["upperarm", "lowerarm", "upperleg", "lowerleg"]):
            if name.startswith(prefix):
                return 3 + i + (4 if name.endswith(".L") else 0)
        if name.startswith(("head", "neck")):
            return 2
        if name.startswith(("spine", "clavicle")):
            return 1
        name = bones[name]["parent"]
    return 0

v = np.array(verts)
w = np.zeros((len(v), 11))
for name, pairs in weights.items():
    for index, weight in pairs:
        w[index, channel(name)] += weight
w /= np.maximum(w.sum(1)[:, None], 1e-6)

def rotation(a, b):
    a, b = a/np.linalg.norm(a), b/np.linalg.norm(b)
    x,y,z = np.cross(a,b)
    skew = np.array([[0,-z,y],[z,0,-x],[-y,x,0]])
    return np.eye(3) + skew + skew@skew/(1+np.dot(a,b))

# Straighten the A-pose around the original elbows and knees.
out = v.copy()
for i, sign in [(3,-1),(7,1)]:
    shoulder = np.array([1.68*sign,5.25,.15])
    elbow = np.array([3.13*sign,3.49,.13])
    wrist = np.array([4.31*sign,2.45,1.76])
    target = np.array([2.23*sign,3.05,.15])
    for j, start, end, pivot, direction in [
        (i,shoulder,elbow,shoulder,target-shoulder),
        (i+1,elbow,wrist,target,np.array([.07*sign,-2.22,.28]))]:
        posed = (v-start) @ rotation(end-start,direction).T + pivot
        out += (posed-v)*w[:,j,None]
    out[:,0] -= sign*np.maximum(0,.49-v[:,1])*.106*(w[:,i+2]+w[:,i+3])

# Tailor the vest, broader shoulders and straight-cut denim legs.
x,y,z = out.T
core = (w[:,:2].sum(1)>.48) & (y>.15) & (y<5.6)
x[core] *= 1.11
z[core] = (z[core]-.17)*1.13+.17
denim = (y<.6) & (y>-3.33) & (np.abs(x)<2.2)
x[denim] *= 1.06
z[denim] *= 1.16
out *= [0.106,0.107,-0.107]
out += [0,0.875,.018]
tri = np.array(faces)
a,b,c = out[tri].transpose(1,0,2)
norm = np.zeros_like(out)
for indices in tri.T:
    np.add.at(norm,indices,np.cross(c-a,b-a))
norm /= np.maximum(1e-7,np.linalg.norm(norm,axis=1)[:,None])
groups = {}
for f in tri:
    x,y,z = out[f].mean(0)
    arm = w[f][:,[3,4,7,8]].sum()/3 > .48
    mat = 'arm' if arm else 'body'
    if y>1.49 and (z>.004 or y>1.733 or (abs(x)>.07 and y>1.64)):
        mat = 'hair'
    groups.setdefault(mat,[]).extend(f.tolist())
# Pose corrections above use the original eleven motion groups. Restore the
# source detail after straightening so the hand, shoe and face stay intact.
def detail(name):
    side = int(name.endswith(".L"))
    if name.startswith("finger"):
        digit, joint = map(int, name[6:-2].split("-"))
        return 20 + side*15 + (digit-1)*3 + joint-1
    for prefix, base in [("foot", 11), ("wrist", 13), ("metacarpal", 13),
                         ("orbicularis03", 15), ("toe", 18)]:
        if name.startswith(prefix):
            return base + side
    if name in ["jaw", "oris01", "oris07.L", "oris07.R"]:
        return 17
    return channel(name)

w = np.zeros((len(v), 50))
for name, pairs in weights.items():
    target = detail(name)
    for index, weight in pairs:
        w[index, target] += weight
joints = w.argsort(axis=1)[:,-4:]
values = np.take_along_axis(w,joints,axis=1)
values /= np.maximum(values.sum(1)[:,None],1e-6)
surfaces = {}
for key, indices in groups.items():
    ids, remap = np.unique(indices,return_inverse=True)
    surfaces[key] = [arr[ids].flatten().round(6).tolist() for arr in
                     (out,norm,joints,values)] + [remap.tolist()]
Path("rig.json").write_text(json.dumps(surfaces))
