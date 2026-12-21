#!/usr/bin/env python3
"""Render every design and the press to STL, and draw a front-view preview.

    python3 tools/build.py                 # all designs + press
    python3 tools/build.py snowman gonk    # just these designs

Output goes to out/<design>/ and out/press/. Needs OpenSCAD on PATH and
matplotlib for previews. Run tools/bambu_project.sh afterwards to make
ready-to-print Bambu Studio projects.
"""
import os
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DESIGNS = ["father-christmas", "reindeer", "snowman", "gingerbread-man", "gonk"]
COLOURS = ["white", "red", "black", "tan"]
PRESS_PARTS = ["base", "plate"]
RGB = {"white": "#f4f4f4", "red": "#c8102e", "black": "#222222", "tan": "#d9a066"}


def scad(src, out, **defs):
    args = ["openscad", "-o", out]
    for k, v in defs.items():
        args += ["-D", f'{k}="{v}"']
    r = subprocess.run(args + [os.path.join(ROOT, "scad", src)], capture_output=True, text=True)
    if r.returncode != 0:
        if "object is empty" in r.stderr:  # colour not used by this design
            return
        raise RuntimeError(f"openscad failed for {out}:\n{r.stderr[-800:]}")
    if os.path.exists(out) and os.path.getsize(out) < 200:
        os.remove(out)


def read_stl(path):
    tris, cur = [], []
    with open(path) as f:
        for line in f:
            s = line.split()
            if s and s[0] == "vertex":
                cur.append(tuple(float(v) for v in s[1:4]))
                if len(cur) == 3:
                    tris.append(cur)
                    cur = []
    return tris


def base_colour(design):
    return {"snowman": "white", "reindeer": "tan", "gingerbread-man": "tan"}.get(design, "red")


def mesh_colour(design):
    return {"gonk": "white"}.get(design, base_colour(design))


def preview(design, d):
    """Both faces, as seen from the front and from behind (each face is printed on the bed)."""
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    from matplotlib.collections import PolyCollection
    fig, axs = plt.subplots(1, 2, figsize=(7, 5), dpi=100)
    for ax, side, label in ((axs[0], "front", "front"), (axs[1], "back", "back")):
        layers = [(f"{side}-base", base_colour(design))] + [(f"{side}-{c}", c) for c in COLOURS]
        for name, col in layers:
            p = os.path.join(d, f"{name}.stl")
            if not os.path.exists(p):
                continue
            polys = []
            for t in read_stl(p):
                # Face is printed on the bed (z = 0): view from below, so mirror x.
                if max(v[2] for v in t) < 0.05:
                    polys.append([(-v[0], v[1]) for v in t])
            ax.add_collection(PolyCollection(polys, facecolor=RGB[col], edgecolor=RGB[col], linewidth=0.3))
        ax.autoscale()
        ax.set_aspect("equal")
        ax.set_facecolor("#2b3a4a")
        ax.set_xticks([])
        ax.set_yticks([])
        ax.set_title(label, fontsize=9)
    fig.suptitle(design)
    fig.savefig(os.path.join(d, "preview.png"), bbox_inches="tight")
    plt.close(fig)


def build_design(design):
    d = os.path.join(ROOT, "out", design)
    os.makedirs(d, exist_ok=True)
    jobs = (["front-base", "back-base", "clip", "plug", "die"] + [f"front-{c}" for c in COLOURS]
            + [f"back-{c}" for c in COLOURS])
    with ThreadPoolExecutor(4) as ex:
        list(ex.map(lambda p: scad("ornament.scad", os.path.join(d, f"{p}.stl"), design=design, part=p), jobs))
    for need in ("front-base", "back-base", "clip", "plug", "die"):
        p = os.path.join(d, f"{need}.stl")
        if not os.path.exists(p) or not read_stl(p):
            raise RuntimeError(f"{design}: {need}.stl is missing or empty")
    preview(design, d)
    print(design, sorted(f for f in os.listdir(d) if f.endswith(".stl")))


def build_press():
    d = os.path.join(ROOT, "out", "press")
    os.makedirs(d, exist_ok=True)
    with ThreadPoolExecutor(4) as ex:
        list(ex.map(lambda p: scad("press.scad", os.path.join(d, f"{p}.stl"), part=p), PRESS_PARTS))
    print("press", sorted(os.listdir(d)))


if __name__ == "__main__":
    wanted = sys.argv[1:] or DESIGNS + ["press"]
    for w in wanted:
        if w == "press":
            build_press()
        elif w in DESIGNS:
            build_design(w)
        else:
            sys.exit(f"unknown design {w!r}; choose from {DESIGNS + ['press']}")
