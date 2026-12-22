#!/usr/bin/env python3
"""Make a 3MF from tools/bambu_project.sh acceptable to MakerWorld, in place.

MakerWorld refuses projects with "custom printer types or filament types". A project
saved by Bambu Studio names the *system* presets and lists the settings changed from
them in different_settings_to_system; the CLI build instead carries flattened presets.
This rewrites the metadata to the Bambu Studio form:
  - process/printer/filament ids are the system preset names, nothing inherits a custom one
  - different_settings_to_system lists the process keys changed from the system process
  - slice_info names the printer model (H2S = O1S), which the CLI leaves blank
  - every plate gets the thumbnail the project already points to (the headless CLI can't
    draw one): a top-down render of the plate's meshes in their filament colours

    bambu_makerworld.py file.3mf [...]
"""
import glob, io, json, os, re, shutil, sys, tempfile, zipfile
import xml.etree.ElementTree as ET

SYS = os.path.expanduser(os.environ.get("BAMBU_SYSTEM", "~/.config/BambuStudio/system/BBL"))
PRINTER, PROCESS, MODEL_ID = "Bambu Lab H2S 0.4 nozzle", "0.20mm Standard @BBL H2S", "O1S"
IGNORE = {"name", "inherits", "from", "type", "instantiation", "setting_id", "version",
          "print_settings_id", "compatible_printers", "compatible_printers_condition", "description"}


def flat(sub, name, idx={}):
    if not idx:
        for f in glob.glob(f"{SYS}/*/**/*.json", recursive=True):
            try:
                d = json.load(open(f))
            except ValueError:
                continue
            if isinstance(d, dict) and "name" in d:
                idx[(os.path.relpath(f, SYS).split(os.sep)[0], d["name"])] = d
    d = idx[(sub, name)]
    b = flat(sub, d["inherits"]) if d.get("inherits") else {}
    b.update(d)
    return b


def norm(v):
    """Compare values the way the slicer means them: '100%' == '100', '1' == '1.0'."""
    out = []
    for x in (v if isinstance(v, list) else [v]):
        try:
            out.append(float(str(x).rstrip("%")))
        except ValueError:
            out.append(str(x))
    return out


NS = {"m": "http://schemas.microsoft.com/3dmanufacturing/core/2015/02",
      "p": "http://schemas.microsoft.com/3dmanufacturing/production/2015/06"}


def mat(t):
    """3MF transform string -> function mapping (x, y, z)."""
    m = [float(v) for v in t.split()] if t else [1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0]
    return lambda x, y, z: (x * m[0] + y * m[3] + z * m[6] + m[9],
                            x * m[1] + y * m[4] + z * m[7] + m[10],
                            x * m[2] + y * m[5] + z * m[8] + m[11])


def thumbnails(files, cfg):
    """{plate number: PNG bytes (512 px)}, drawn from the meshes, as seen from above."""
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    from matplotlib.collections import PolyCollection
    from matplotlib.colors import to_rgb
    meshes = {}
    def mesh(path, oid):
        if (path, oid) not in meshes:
            root = ET.fromstring(files[path.lstrip("/")])
            for o in root.iter(f"{{{NS['m']}}}object"):
                vs = [(float(v.get("x")), float(v.get("y")), float(v.get("z"))) for v in o.iter(f"{{{NS['m']}}}vertex")]
                ts = [(int(t.get("v1")), int(t.get("v2")), int(t.get("v3"))) for t in o.iter(f"{{{NS['m']}}}triangle")]
                meshes[(path, o.get("id"))] = (vs, ts)
        return meshes[(path, oid)]
    ms = files["Metadata/model_settings.config"].decode()
    obj_ext, part_ext = {}, {}
    for o in re.findall(r'<object id="(\d+)">(.*?)</object>', ms, re.S):
        e = re.search(r'^\s*<metadata key="extruder" value="(\d+)"', o[1], re.M)
        obj_ext[o[0]] = int(e.group(1)) if e else 1
        for pid, body in re.findall(r'<part id="(\d+)"[^>]*>(.*?)</part>', o[1], re.S):
            e = re.search(r'key="extruder" value="(\d+)"', body)
            if e:
                part_ext[(o[0], pid)] = int(e.group(1))
    plates = {int(n): re.findall(r'key="object_id" value="(\d+)"', body)
              for n, body in re.findall(r'<plate>\s*<metadata key="plater_id" value="(\d+)"/>(.*?)</plate>', ms, re.S)}
    colours = cfg.get("filament_colour") or ["#C8102E"]
    root = ET.fromstring(files["3D/3dmodel.model"])
    objs = {o.get("id"): o for o in root.iter(f"{{{NS['m']}}}object")}
    items = {i.get("objectid"): i.get("transform") for i in root.iter(f"{{{NS['m']}}}item")}
    bw, bh = 340, 320
    out = {}
    for n, oids in plates.items():
        polys, cols, zs = [], [], []
        for oid in oids:
            outer = mat(items.get(oid))
            for c in objs[oid].iter(f"{{{NS['m']}}}component"):
                inner = mat(c.get("transform"))
                vs, ts = mesh(c.get(f"{{{NS['p']}}}path"), c.get("objectid"))
                pts = [outer(*inner(*v)) for v in vs]
                base = to_rgb(colours[(part_ext.get((oid, c.get("objectid")), obj_ext.get(oid, 1)) - 1) % len(colours)])
                for a, b, d in ts:
                    A, B, D = pts[a], pts[b], pts[d]
                    nz = ((B[0] - A[0]) * (D[1] - A[1]) - (B[1] - A[1]) * (D[0] - A[0]))
                    if nz <= 0:
                        continue                      # facing down: hidden from above
                    ux, uy, uz = B[0] - A[0], B[1] - A[1], B[2] - A[2]
                    vx, vy, vz = D[0] - A[0], D[1] - A[1], D[2] - A[2]
                    nx, ny = uy * vz - uz * vy, uz * vx - ux * vz
                    lit = 0.65 + 0.35 * nz / max((nx * nx + ny * ny + nz * nz) ** 0.5, 1e-9)
                    polys.append([(A[0], A[1]), (B[0], B[1]), (D[0], D[1])])
                    cols.append(tuple(min(1, ch * lit) for ch in base))
                    zs.append(max(A[2], B[2], D[2]))
        order = sorted(range(len(polys)), key=zs.__getitem__)
        xs = [x for p in polys for x, _ in p] or [0]
        ys = [y for p in polys for _, y in p] or [0]
        cx, cy = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2
        fig = plt.figure(figsize=(5.12, 5.12), dpi=100)
        ax = fig.add_axes([0, 0, 1, 1])
        ax.set_facecolor("#3a3f44")
        ax.add_collection(PolyCollection([polys[i] for i in order], facecolors=[cols[i] for i in order],
                                         edgecolors="none", antialiased=False))
        half = max(bw, bh) / 2
        ax.set_xlim(cx - half, cx + half)
        ax.set_ylim(cy - half, cy + half)
        ax.set_aspect("equal")
        ax.axis("off")
        fig.patch.set_facecolor("#3a3f44")
        buf = io.BytesIO()
        fig.savefig(buf, format="png", facecolor=fig.get_facecolor())
        plt.close(fig)
        out[n] = buf.getvalue()
    return out


def small(png):
    from PIL import Image
    im = Image.open(io.BytesIO(png))
    im.thumbnail((128, 128))
    buf = io.BytesIO()
    im.save(buf, format="PNG")
    return buf.getvalue()


def fix(path):
    with zipfile.ZipFile(path) as z:
        files = {n: z.read(n) for n in z.namelist()}
    need = ["Metadata/project_settings.config", "Metadata/model_settings.config", "3D/3dmodel.model"]
    missing = [n for n in need if n not in files]
    if missing:
        raise SystemExit(f"{path}: not a Bambu Studio project (missing {', '.join(missing)})")
    cfg = json.loads(files["Metadata/project_settings.config"])
    proc = flat("process", PROCESS)
    changed = sorted(k for k, v in proc.items()
                     if k not in IGNORE and k in cfg and norm(cfg[k]) != norm(v))
    n_fil = len(cfg.get("filament_settings_id", []))
    cfg["print_settings_id"] = PROCESS
    cfg["printer_settings_id"] = PRINTER
    cfg["different_settings_to_system"] = [";".join(changed)] + [""] * (n_fil + 1)
    cfg["inherits_group"] = [""] * (n_fil + 2)
    cfg.pop("inherits", None)
    for k in [k for k in cfg if k.endswith("settings_id") and isinstance(cfg[k], str)]:
        if re.search(r" - ", cfg[k]):
            raise SystemExit(f"{path}: {k} still names a custom preset: {cfg[k]}")
    files["Metadata/project_settings.config"] = json.dumps(cfg, indent=4).encode()
    si = files.get("Metadata/slice_info.config")
    if si:
        files["Metadata/slice_info.config"] = si.replace(
            b'key="printer_model_id" value=""', f'key="printer_model_id" value="{MODEL_ID}"'.encode())
    ms = files["Metadata/model_settings.config"].decode()
    for n, png in thumbnails(files, cfg).items():
        files[f"Metadata/plate_{n}.png"] = png
        files[f"Metadata/plate_{n}_small.png"] = small(png)
        tag = f'<metadata key="plater_id" value="{n}"/>'
        if tag in ms and f'value="Metadata/plate_{n}.png"' not in ms:
            ms = ms.replace(tag, tag + f'\n    <metadata key="thumbnail_file" value="Metadata/plate_{n}.png"/>', 1)
    files["Metadata/model_settings.config"] = ms.encode()
    fd, tmp = tempfile.mkstemp(suffix=".3mf", dir=os.path.dirname(os.path.abspath(path)))
    os.close(fd)
    with zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED) as z:
        for n, b in files.items():
            z.writestr(n, b)
    shutil.move(tmp, path)
    return changed


if __name__ == "__main__":
    try:
        import matplotlib, PIL  # noqa: F401  (thumbnails)
    except ImportError as e:
        raise SystemExit(f"needs matplotlib and Pillow for the plate thumbnails: {e}")
    for p in sys.argv[1:]:
        print(f"{os.path.basename(p)}: process {PROCESS} with {len(fix(p))} changed settings")
