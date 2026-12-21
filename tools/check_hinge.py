#!/usr/bin/env python3
"""Check every design's two halves never collide: closed, and with the front swung open 30 and 60 degrees
about the hinge axis. Uses OpenSCAD's own geometry (an empty intersection means no collision).

    python3 tools/check_hinge.py               # all designs
    python3 tools/check_hinge.py snowman
"""
import os, subprocess, sys, tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DESIGNS = ["father-christmas", "reindeer", "snowman", "gingerbread-man", "gonk"]


def collides(design, angle):
    src = f"""include <{ROOT}/scad/ornament.scad>
part = "none";
d = "{design}";
intersection() {{
    translate([0, hinge_y(d), t_front]) rotate([-{angle}, 0, 0]) translate([0, -hinge_y(d), -t_front]) half_base(d, 0);
    translate([0, 0, 2 * t_front]) mirror([0, 0, 1]) half_base(d, 1);
}}
"""
    with tempfile.TemporaryDirectory() as t:
        f = os.path.join(t, "c.scad")
        open(f, "w").write(src)
        r = subprocess.run(["openscad", "-o", os.path.join(t, "c.stl"), f], capture_output=True, text=True)
        if "empty" in r.stderr:
            return False
        if r.returncode:
            raise RuntimeError(r.stderr[-500:])
        return True


if __name__ == "__main__":
    bad = 0
    for d in sys.argv[1:] or DESIGNS:
        for a in (0, 30, 60):
            c = collides(d, a)
            bad += c
            print(f"{d:17} {a:2} deg: {'COLLISION' if c else 'clear'}")
    sys.exit(1 if bad else 0)
