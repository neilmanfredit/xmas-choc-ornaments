#!/usr/bin/env bash
# Make a ready-to-print, pre-sliced Bambu Studio project for each design
# (front, back and hanging clip on one plate, H2S 0.4 nozzle, 4 AMS colours) from the STLs
# that tools/build.py wrote to out/<design>/.
#
#   tools/bambu_project.sh                 # all designs
#   tools/bambu_project.sh snowman gonk
#
#   tools/bambu_project.sh moulds press    # PETG plates: all plugs + dies, the press
#
# Output: print/<name>.3mf. Needs Bambu Studio installed (the CLI runs headless).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BS=${BAMBU_STUDIO:-/opt/bambustudio-bin/AppRun}
SYS=${BAMBU_SYSTEM:-$HOME/.config/BambuStudio/system/BBL}
SLOTS=(white red black tan)   # AMS slots 1-4
BED_W=${BED_W:-340}; BED_H=${BED_H:-320}   # H2S bed; override for another printer
ALL=(father-christmas reindeer snowman gingerbread-man gonk)
designs=("$@"); [ ${#designs[@]} -gt 0 ] || designs=("${ALL[@]}" moulds press)

base_colour() { case $1 in snowman) echo white ;; reindeer|gingerbread-man) echo tan ;; *) echo red ;; esac; }
slot() { local i; for i in "${!SLOTS[@]}"; do [ "${SLOTS[$i]}" = "$1" ] && { echo $((i + 1)); return; }; done; }

W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
# Flatten the system printer/process presets and apply the quick settings.
python3 - "$SYS" "$W" <<'PY'
import json, glob, sys
S, W = sys.argv[1], sys.argv[2]
idx = {}
for sub in ("machine", "process"):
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
          "name": "0.20mm Standard @BBL H2S - ornaments"})
json.dump(m, open(f"{W}/m.json", "w")); json.dump(p, open(f"{W}/p.json", "w"))
# Moulds and press: PETG, stiffer and denser so they keep their shape when hot.
p.update({"wall_loops": "3", "sparse_infill_density": "20%", "skin_infill_density": "20%",
          "skeleton_infill_density": "20%", "sparse_infill_pattern": "gyroid",
          "top_shell_layers": "5", "name": "0.20mm Standard @BBL H2S - PETG tooling"})
json.dump(p, open(f"{W}/p-petg.json", "w"))
PY

# Refuse a project with parts off the bed or spread over more than one plate.
check_on_bed() {  # 3mf name
  local info; info=$(unzip -p "$1" Metadata/slice_info.config)
  if grep -q 'key="outside" value="true"' <<<"$info" || [ "$(unzip -Z1 "$1" | grep -c 'Metadata/plate_[0-9]*\.gcode$')" -ne 1 ]; then
    echo "$2: parts are outside the ${BED_W}x${BED_H} bed or need more than one plate" >&2; exit 1
  fi
}

# Single-colour PETG plate, auto-arranged.
petg_plate() {  # name stl...
  local name=$1; shift
  rm -f "$W"/sliced.3mf "$W"/plate_1.gcode
  "$BS" --arrange 1 --slice 0 --load-settings "$W/m.json;$W/p-petg.json" \
    --load-filaments "$SYS/filament/Bambu PETG HF @BBL H2S.json" --outputdir "$W" --export-3mf sliced.3mf "$@" >"$W/log3" 2>&1 \
    || { grep -E 'error|Slicer_Info' "$W/log3" | tail -5 >&2; exit 1; }
  check_on_bed "$W/sliced.3mf" "$name"
  cp "$W/sliced.3mf" "$ROOT/print/$name.3mf"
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
  add "$src/back-base.stl" "$(base_colour "$d")" 115
  for c in "${SLOTS[@]}"; do [ -f "$src/back-$c.stl" ] && add "$src/back-$c.stl" "$c" 115; done
  add "$src/clip.stl" "$(base_colour "$d")" 200   # same colour as the body: no extra swaps
  rm -f "$W"/proj*.3mf "$W"/sliced.3mf "$W"/plate_1.gcode
  "$BS" --assemble --arrange 0 --load-settings "$W/m.json;$W/p.json" --load-filaments "$FILS" \
    --load-filament-ids "$(IFS=,; echo "${ids[*]}")" --outputdir "$W" --export-3mf proj.3mf "${files[@]}" >"$W/log1" 2>&1 \
    || { tail -5 "$W/log1" >&2; exit 1; }
  python3 "$ROOT/tools/bambu_fix_filaments.py" "$W/proj.3mf" "$W/proj-fixed.3mf"
  "$BS" --slice 0 --outputdir "$W" --export-3mf sliced.3mf "$W/proj-fixed.3mf" >"$W/log2" 2>&1 \
    || { grep -E 'error|Slicer_Info' "$W/log2" | tail -5 >&2; exit 1; }
  check_on_bed "$W/sliced.3mf" "$d"
  cp "$W/sliced.3mf" "$ROOT/print/$d.3mf"
  echo "$d: $(grep -m1 -o 'total estimated time: .*' "$W/plate_1.gcode"), $(grep -cE '^M620 S[0-9]+A' "$W/plate_1.gcode") filament changes"
done
