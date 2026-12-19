#!/usr/bin/env python3
"""Fix a project 3MF exported by the Bambu Studio CLI for multi-colour printing.

The CLI writes the filament names but only one filament's worth of every other
per-filament setting, so everything would print in filament 1. This rebuilds
those settings for the 4 AMS slots (all Bambu PLA Basic) with the slot colours,
and sizes the purge matrix to 4x4.

    bambu_fix_filaments.py in.3mf out.3mf
"""
import glob
import json
import os
import sys
import zipfile

SYSTEM = os.path.expanduser("~/.config/BambuStudio/system/BBL/filament")
PRESET = "Bambu PLA Basic @BBL H2S"
# Slots: 1 white, 2 red, 3 black, 4 tan.
COLOURS = ["#FFFFFF", "#C8102E", "#000000", "#D9A066"]
DARK = [False, True, True, False]
SKIP = {"name", "inherits", "from", "type", "instantiation", "setting_id", "filament_id",
        "compatible_printers", "compatible_printers_condition", "compatible_prints",
        "compatible_prints_condition", "version", "is_custom_defined", "description"}


def load_presets():
    idx = {}
    for f in glob.glob(SYSTEM + "/**/*.json", recursive=True):
        try:
            d = json.load(open(f))
        except (OSError, ValueError):
            continue
        if isinstance(d, dict) and "name" in d:
            idx[d["name"]] = d
    return idx


def flat(idx, name):
    d = idx[name]
    b = flat(idx, d["inherits"]) if d.get("inherits") else {}
    b.update(d)
    return b


def main(src, dst):
    n = len(COLOURS)
    preset = flat(load_presets(), PRESET)
    zin = zipfile.ZipFile(src)
    proj = json.loads(zin.read("Metadata/project_settings.config"))
    for k, v in preset.items():
        if k not in SKIP and k in proj and isinstance(v, list):
            proj[k] = v * n
    proj["filament_colour"] = COLOURS
    proj["default_filament_colour"] = [""] * n
    proj["filament_settings_id"] = [PRESET] * n
    proj["filament_ids"] = [preset.get("filament_id", "")] * n
    proj["filament_map"] = ["1"] * n
    # Purge volumes (row = from, col = to): more when going dark -> light.
    m = []
    for i in range(n):
        for j in range(n):
            m.append("0" if i == j else ("560" if DARK[i] and not DARK[j] else "280"))
    proj["flush_volumes_matrix"] = m
    proj["flush_volumes_vector"] = ["140"] * (2 * n)
    with zipfile.ZipFile(dst, "w", zipfile.ZIP_DEFLATED) as zout:
        for it in zin.infolist():
            data = zin.read(it.filename)
            if it.filename == "Metadata/project_settings.config":
                data = json.dumps(proj, indent=4).encode()
            zout.writestr(it, data)


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
