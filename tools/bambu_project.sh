#!/usr/bin/env bash
# Make a ready-to-print, pre-sliced Bambu Studio project for each design
# (front, back and hanging clip on one plate, H2S 0.4 nozzle, 4 AMS colours) from the STLs
# that tools/build.py wrote to out/<design>/.
#
#   tools/bambu_project.sh                 # all designs
#   tools/bambu_project.sh snowman gonk
#
#   tools/bambu_project.sh moulds press    # PETG plates: all plugs + dies, the press
#   tools/bambu_project.sh ornaments tools # MakerWorld bundles: all 5 designs on 5 plates of one
#                                          # project; moulds + press on 2 plates of another
#
# Output: print/<name>.3mf, with MakerWorld-style metadata (system presets + changed settings,
# see tools/bambu_makerworld.py). Needs Bambu Studio installed (the CLI runs headless).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BS=${BAMBU_STUDIO:-/opt/bambustudio-bin/AppRun}
SYS=${BAMBU_SYSTEM:-$HOME/.config/BambuStudio/system/BBL}
SLOTS=(white red black tan)   # AMS slots 1-4
BED_W=${BED_W:-340}; BED_H=${BED_H:-320}   # H2S bed; override for another printer
ALL=(father-christmas reindeer snowman gingerbread-man gonk)
designs=("$@"); [ ${#designs[@]} -gt 0 ] || designs=("${ALL[@]}" moulds press ornaments tools)

base_colour() { case $1 in snowman) echo white ;; reindeer|gingerbread-man) echo tan ;; *) echo red ;; esac; }
slot() { local i; for i in "${!SLOTS[@]}"; do [ "${SLOTS[$i]}" = "$1" ] && { echo $((i + 1)); return; }; done; }

W=$(mktemp -d); [ -n "${KEEP_WORK:-}" ] && echo "work dir: $W" >&2 || trap 'rm -rf "$W"' EXIT
# Flatten the system printer/process presets and apply the quick settings.
python3 - "$SYS" "$W" <<'PY'
import json, glob, sys
S, W = sys.argv[1], sys.argv[2]
idx = {}
for sub in ("machine", "process", "filament"):
    for f in glob.glob(f"{S}/{sub}/**/*.json", recursive=True):
        try: d = json.load(open(f))
        except Exception: continue
        if isinstance(d, dict) and "name" in d: idx[(sub, d["name"])] = d
def flat(sub, n):
    d = idx[(sub, n)]; b = flat(sub, d["inherits"]) if d.get("inherits") else {}
    b.update(d); b.pop("inherits", None); return b
m = flat("machine", "Bambu Lab H2S 0.4 nozzle"); m["from"] = "system"
p = flat("process", "0.20mm Standard @BBL H2S"); p["from"] = "system"
p.update({"layer_height": "0.2", "initial_layer_print_height": "0.2", "wall_loops": "2",
          "sparse_infill_density": "15%", "skin_infill_density": "15%",
          "skeleton_infill_density": "15%", "sparse_infill_pattern": "grid",
          "enable_support": "0", "flush_into_infill": "1",
          "name": "0.20mm Standard @BBL H2S"})   # system name: MakerWorld refuses custom presets
json.dump(m, open(f"{W}/m.json", "w")); json.dump(p, open(f"{W}/p.json", "w"))
# Moulds and press: PETG, stiffer and denser so they keep their shape when hot.
p.update({"wall_loops": "3", "sparse_infill_density": "20%", "skin_infill_density": "20%",
          "skeleton_infill_density": "20%", "sparse_infill_pattern": "gyroid",
          "top_shell_layers": "5", "name": "0.20mm Standard @BBL H2S",
          "curr_bed_type": "Textured PEI Plate"})   # PETG: MakerWorld refuses it on the Cool Plate
json.dump(p, open(f"{W}/p-petg.json", "w"))
# PETG filament flattened too: loaded as-is the CLI drops everything it inherits
# (it came out as type PLA with a 45 C bed, which MakerWorld refuses).
f = flat("filament", "Bambu PETG HF @BBL H2S"); f["from"] = "system"
json.dump(f, open(f"{W}/f-petg.json", "w"))
PY

# Refuse a project with parts off the bed or on a different number of plates than planned.
check_on_bed() {  # 3mf name [plates]
  local info; info=$(unzip -p "$1" Metadata/slice_info.config)
  if grep -q 'key="outside" value="true"' <<<"$info" || [ "$(unzip -Z1 "$1" | grep -c 'Metadata/plate_[0-9]*\.gcode$')" -ne "${3:-1}" ]; then
    echo "$2: parts are outside the ${BED_W}x${BED_H} bed or not on ${3:-1} plate(s)" >&2; exit 1
  fi
}
publish() {  # sliced.3mf name
  cp "$1" "$ROOT/print/$2.3mf"
  python3 "$ROOT/tools/bambu_makerworld.py" "$ROOT/print/$2.3mf" >/dev/null
}
shift_stl() {  # in.stl out.stl dx dy: move a part to its place on the plate
  awk -v dx="$3" -v dy="$4" '$1=="vertex"{printf "   vertex %.4f %.4f %.4f\n",$2+dx,$3+dy,$4;next}{print}' "$1" > "$2"
}
times() {  # sliced 3mf dir -> one line per plate
  local g; for g in "$W"/plate_*.gcode; do echo "  $(basename "$g" .gcode): $(grep -m1 -o 'total estimated time: .*' "$g"), $(grep -cE '^M620 S[0-9]+A' "$g") filament changes"; done
}

# Single-colour PETG plate, auto-arranged.
petg_plate() {  # name stl...
  local name=$1; shift
  rm -f "$W"/sliced.3mf "$W"/plate_1.gcode
  "$BS" --arrange 1 --slice 0 --load-settings "$W/m.json;$W/p-petg.json" \
    --load-filaments "$W/f-petg.json" --outputdir "$W" --export-3mf sliced.3mf "$@" >"$W/log3" 2>&1 \
    || { grep -E 'error|Slicer_Info' "$W/log3" | tail -5 >&2; exit 1; }
  check_on_bed "$W/sliced.3mf" "$name"
  publish "$W/sliced.3mf" "$name"
  echo "$name: $(grep -m1 -o 'total estimated time: .*' "$W/plate_1.gcode"), $(unzip -p "$ROOT/print/$name.3mf" Metadata/slice_info.config | grep -c '<object ') objects"
}

F=$SYS/filament
FILS="$F/Bambu PLA Basic @BBL H2S.json;$F/Bambu PLA Matte @BBL H2S.json;$F/Bambu PLA Lite @BBL H2S.json;$F/Bambu PLA Silk @BBL H2S.json"
mkdir -p "$ROOT/print"
for d in "${designs[@]}"; do
  if [ "$d" = moulds ]; then
    m=(); for x in "${ALL[@]}"; do m+=("$ROOT/out/$x/plug.stl" "$ROOT/out/$x/die.stl"); done
    petg_plate moulds "${m[@]}"; continue
  fi
  if [ "$d" = press ]; then petg_plate press "$ROOT/out/press/base.stl" "$ROOT/out/press/plate.stl"; continue; fi
  if [ "$d" = ornaments ] || [ "$d" = tools ]; then
    # One project, one plate per design (or moulds / press), built from an assemble list.
    rm -rf "$W/al"; mkdir -p "$W/al"; rm -f "$W"/plate_*.gcode "$W"/proj*.3mf "$W"/sliced.3mf
    python3 - "$ROOT" "$W/al" "$d" "$BED_W" "$BED_H" "${ALL[@]}" <<'PY' > "$W/al/list.sh"
import json, os, sys
root, out, kind, bw, bh, designs = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4]), int(sys.argv[5]), sys.argv[6:]
slots = ["white", "red", "black", "tan"]
base = lambda d: "white" if d == "snowman" else "tan" if d in ("reindeer", "gingerbread-man") else "red"
plates, moves = [], []
def obj(src, slot, group, dx, dy):
    dst = os.path.join(out, f"{len(moves)}-{os.path.basename(src)}")
    moves.append(f'shift_stl "{src}" "{dst}" {dx} {dy}')
    return {"path": dst, "count": 1, "filaments": [slot], "assemble_index": [group],
            "pos_x": [0], "pos_y": [0], "pos_z": [0], "subtype": "normal_part"}
if kind == "ornaments":
    for d in designs:
        src, ox, oy, objs = f"{root}/out/{d}", bw // 2 - 50, bh // 2, []
        for g, (half, dx) in enumerate((("front", 0), ("back", 125)), 1):
            objs.append(obj(f"{src}/{half}-base.stl", slots.index(base(d)) + 1, g, ox + dx, oy))
            objs += [obj(f"{src}/{half}-{c}.stl", i + 1, g, ox + dx, oy)
                     for i, c in enumerate(slots) if os.path.exists(f"{src}/{half}-{c}.stl")]
        objs.append(obj(f"{src}/clip.stl", slots.index(base(d)) + 1, 2, ox + 205, oy))   # a part of the back: single-part objects lose their colour
        plates.append({"plate_name": d.replace("-", " ").title(), "need_arrange": False, "objects": objs})
else:  # moulds on plate 1, press on plate 2, each arranged on its plate by the slicer
    for name, parts in (("Moulds (PETG)", [f"{root}/out/{d}/{p}.stl" for d in designs for p in ("plug", "die")]),
                        ("Press (PETG)", [f"{root}/out/press/base.stl", f"{root}/out/press/plate.stl"])):
        objs = [obj(stl, 1, i + 1, bw // 2, bh // 2) for i, stl in enumerate(parts)]
        plates.append({"plate_name": name, "need_arrange": True, "objects": objs})
json.dump({"plates": plates}, open(f"{out}/list.json", "w"), indent=1)
print("\n".join(moves))
PY
    . "$W/al/list.sh"
    if [ "$d" = ornaments ]; then
      "$BS" --load-assemble-list "$W/al/list.json" --load-settings "$W/m.json;$W/p.json" --load-filaments "$FILS" \
        --outputdir "$W" --export-3mf proj.3mf >"$W/log1" 2>&1 || { tail -5 "$W/log1" >&2; exit 1; }
      python3 "$ROOT/tools/bambu_fix_filaments.py" "$W/proj.3mf" "$W/proj-fixed.3mf"; n=${#ALL[@]}
      # Prime tower in the same free corner on every plate (the CLI's default for extra plates hits the back).
      python3 - "$W/proj-fixed.3mf" "$n" <<'PY'
import json, sys, zipfile
f, n = sys.argv[1], int(sys.argv[2])
z = zipfile.ZipFile(f); files = {k: z.read(k) for k in z.namelist()}; z.close()
c = json.loads(files["Metadata/project_settings.config"])
c["wipe_tower_x"], c["wipe_tower_y"] = ["15"] * n, ["220"] * n
files["Metadata/project_settings.config"] = json.dumps(c, indent=4).encode()
with zipfile.ZipFile(f, "w", zipfile.ZIP_DEFLATED) as z:
    for k, v in files.items(): z.writestr(k, v)
PY
    else
      "$BS" --load-assemble-list "$W/al/list.json" --load-settings "$W/m.json;$W/p-petg.json" \
        --load-filaments "$W/f-petg.json" --outputdir "$W" --export-3mf proj-fixed.3mf >"$W/log1" 2>&1 \
        || { tail -5 "$W/log1" >&2; exit 1; }; n=2
    fi
    "$BS" --slice 0 --outputdir "$W" --export-3mf sliced.3mf "$W/proj-fixed.3mf" >"$W/log2" 2>&1 \
      || { grep -E 'error|Slicer_Info' "$W/log2" | tail -5 >&2; exit 1; }
    check_on_bed "$W/sliced.3mf" "$d" "$n"
    publish "$W/sliced.3mf" "$d"
    echo "$d: $n plates"; times
    continue
  fi
  src="$ROOT/out/$d"; [ -f "$src/front-base.stl" ] || { echo "run tools/build.py $d first" >&2; exit 1; }
  files=(); ids=()
  # Front left of centre, back and clip to its right, all on the bed centre line.
  add() {  # stl colour dx
    awk -v dx="$3" -v ox="$((BED_W / 2 - 50))" -v oy="$((BED_H / 2))" \
      '$1=="vertex"{printf "   vertex %.4f %.4f %.4f\n",$2+ox+dx,$3+oy,$4;next}{print}' "$1" > "$W/$(basename "$1")"
    files+=("$W/$(basename "$1")"); ids+=("$(slot "$2")")
  }
  add "$src/front-base.stl" "$(base_colour "$d")" 0
  for c in "${SLOTS[@]}"; do [ -f "$src/front-$c.stl" ] && add "$src/front-$c.stl" "$c" 0; done
  add "$src/back-base.stl" "$(base_colour "$d")" 125
  for c in "${SLOTS[@]}"; do [ -f "$src/back-$c.stl" ] && add "$src/back-$c.stl" "$c" 125; done
  add "$src/clip.stl" "$(base_colour "$d")" 205   # same colour as the body: no extra swaps
  rm -f "$W"/proj*.3mf "$W"/sliced.3mf "$W"/plate_1.gcode
  "$BS" --assemble --arrange 0 --load-settings "$W/m.json;$W/p.json" --load-filaments "$FILS" \
    --load-filament-ids "$(IFS=,; echo "${ids[*]}")" --outputdir "$W" --export-3mf proj.3mf "${files[@]}" >"$W/log1" 2>&1 \
    || { tail -5 "$W/log1" >&2; exit 1; }
  python3 "$ROOT/tools/bambu_fix_filaments.py" "$W/proj.3mf" "$W/proj-fixed.3mf"
  "$BS" --slice 0 --outputdir "$W" --export-3mf sliced.3mf "$W/proj-fixed.3mf" >"$W/log2" 2>&1 \
    || { grep -E 'error|Slicer_Info' "$W/log2" | tail -5 >&2; exit 1; }
  check_on_bed "$W/sliced.3mf" "$d"
  publish "$W/sliced.3mf" "$d"
  echo "$d: $(grep -m1 -o 'total estimated time: .*' "$W/plate_1.gcode"), $(grep -cE '^M620 S[0-9]+A' "$W/plate_1.gcode") filament changes"
done
