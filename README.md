# Chocolate-pocket Christmas ornaments

Multicolour 3D-printed tree ornaments that hold a few small chocolates
(Celebrations, Heroes and the like). Each character is printed flat with a
hex mesh in its middle. Softened with hot air and pressed between a positive
and a negative mould, the mesh stretches into a dome that becomes the pocket.
The back has the same mesh and is formed on the same mould, so it domes out
the other way: the pocket is the space between the two domes. A snap-on hanging
clip holds the two halves together.
Take the clip off to refill.

![The five designs](docs/images/all-designs.png)

Designs: **Father Christmas, reindeer, snowman, gingerbread man, gonk**.

## What's in the box

| Part | Material | Notes |
|---|---|---|
| Front | PLA, 4 colours | Printed face down; colour details are only the first 2–3 layers |
| Back | PLA, body colour | Same mesh as the front, formed on the same plug and die; presses onto 4 pins on the front |
| Hanging clip | PLA, body colour | Slides over the top tabs, snaps into the tab hole, has the ribbon ring |
| Plug (positive mould) | PETG | One per design, sits on the press pegs |
| Die (negative mould) | PETG | One per design, drops into the press plate |
| Press base + plate | PETG | Shared by all designs |

## Ready-to-print files (`print/`)

Pre-sliced Bambu Studio projects for the **H2S, 0.4 mm nozzle**:

| File | What | Time (estimate) |
|---|---|---|
| `father-christmas.3mf` … `gonk.3mf` | Front, back and clip for one ornament | about 1 h each |
| `moulds.3mf` | All 5 plugs and 5 dies on one plate | about 9 h 15 min |
| `press.3mf` | Press base and plate | about 4 h 40 min |

**AMS slots, the same for every design (max 4 colours per print):**

| Slot | Colour |
|---|---|
| 1 | White |
| 2 | Red |
| 3 | Black |
| 4 | Tan / light brown |

Ornaments: 0.2 mm layers, 2 walls, 15% infill. Moulds and press: PETG, 3 walls,
20% gyroid infill. No supports anywhere. If you change filament type, re-slice
before sending.

## Safety

- A heat gun gets far hotter than the PLA needs and can burn skin and start
  fires. Use it on its lowest setting, keep it moving, work on a heat-proof
  surface, and never leave it on unattended. Let the nozzle cool on its stand.
- Wear heat-resistant gloves when handling hot parts and pressing.
- Ventilate the room: overheated plastic gives off fumes. If the PLA smokes or
  browns, it's far too hot.
- The moulds are PETG. They're fine for short contacts with softened PLA but
  will soften if blasted directly; for heavy use print them in ASA.
- These are decorations, not toys: the clip and chocolates are small parts.
  Keep away from young children and pets.

## Making one

1. **Print** the press and moulds once (PETG), then the ornament (PLA).
2. **Set up** the press: put the design's plug on the two pegs and its die in
   the plate's hole, with the key towards the back.
3. **Lay** the printed front **face up** on the plug, mesh centred over it.
4. **Heat** the mesh with a heat gun on its lowest setting, 15–20 cm away,
   moving all the time, until it goes slightly glossy and soft (about 20–40 s).
   A hair dryer isn't hot enough for PLA. Keep the heat off the coloured face
   details as much as you can.
5. **Press**: push the plate straight down by both handles until the die
   squeezes the front flat. Hold about 20 s while it cools.
6. **Fill**: turn it over and put the chocolates in the front's dome.
7. **Form the back** the same way, but lay it **mesh side down**: the mesh is
   flush with the side that was on the print bed, so put that side on the plug.
   It then domes away from the front.
8. **Close**: press the back onto the 4 pins, slide the hanging clip down over
   the two top tabs until it clicks, and tie a ribbon through the ring.

See [docs/forming.md](docs/forming.md) for tips and troubleshooting.

## Changing things

Everything is parametric OpenSCAD:

- `scad/ornament.scad`: the designs, mesh, back, clip and moulds. Each dome
  is `depth` (18 mm) deep, so with front and back the pocket is about 36 mm;
  measure your chocolates.
- `scad/press.scad`: the press.

Rebuild:

```bash
python3 tools/build.py            # STLs + previews into out/
tools/bambu_project.sh            # sliced projects into print/ (needs Bambu Studio)
```

`tools/bambu_fix_filaments.py` works around a Bambu Studio CLI limitation: on
export it keeps only one filament's settings, so without the fix every part
would print in filament 1.

Needs OpenSCAD 2021.01 or newer, Python 3 with matplotlib, and Bambu Studio
(its CLI runs headless) for the `print/` projects.
