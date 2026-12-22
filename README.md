# Chocolate-pocket Christmas ornaments

Multicolour 3D-printed tree ornaments that hold a few small chocolates
(Celebrations, Heroes and the like). Each character is printed flat with a
hex mesh in its middle. Softened with hot air and pressed between a positive
and a negative mould, the mesh stretches into a dome that becomes the pocket.
The back is the same character mirrored, so the ornament has a face on both
sides, and it is formed on the same mould: the pocket is the space between the
two domes. The halves are hinged along the bottom (a short piece of filament is
the hinge pin), so the bottom stays shut under the chocolates; a snap-on hanging
clip holds the top shut.
Take the clip off to refill.

**On MakerWorld:** https://makerworld.com/en/models/3883520

<img src="makerworld/images/01-cover-father-christmas.jpg" width="320" alt="Printed Father Christmas ornament with its formed mesh pocket"> <img src="makerworld/images/03-side-pocket.jpg" width="320" alt="Side view showing the front and back domes">

*The first prototype; the current version adds the bottom hinge and the face on the back.*

![The five designs](docs/images/all-designs.png)

Designs: **Father Christmas, reindeer, snowman, gingerbread man, gonk**.

## What's in the box

| Part | Material | Notes |
|---|---|---|
| Front | PLA, 4 colours | Printed face down; colour details are only the first 2–3 layers |
| Back | PLA, 4 colours | The character mirrored, so there's a face on both sides; formed like the front |
| Hinge pin | 1.75 mm filament | A piece of any filament through the knuckles along the bottom; length in the table below |
| Hanging clip | PLA, body colour | Slides over the top tabs, snaps into the tab hole, has the ribbon ring |
| Plug (positive mould) | PETG | One per design, sits on the press pegs |
| Die (negative mould) | PETG | One per design, drops into the press plate |
| Press base + plate | PETG | Shared by all designs |

## Ready-to-print files (`print/`)

Pre-sliced Bambu Studio projects for the **H2S, 0.4 mm nozzle**:

| File | What | Time (estimate) |
|---|---|---|
| `ornaments.3mf` | All 5 ornaments, one plate each (front, back and clip) | about 1 h 10 per plate |
| `tools.3mf` | Plate 1: all plugs and dies; plate 2: the press | 9 h 30 + 4 h 20 |
| `father-christmas.3mf` … `gonk.3mf` | One ornament on its own | about 1 h 10 each |
| `moulds.3mf`, `press.3mf` | The tools as separate projects | 9 h 30, 4 h 20 |

All of them use Bambu Lab's system presets with the changed settings saved in
the project, so they upload to MakerWorld as they are. The listing text and
images are in [makerworld/](makerworld/description.md).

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
3. **Lay** the printed front **face up** on the plug, mesh centred over it,
   with the **hinge end towards you**: the press base stops short at the front
   so the hinge knuckles hang past its edge and the frame lies flat.
4. **Heat** the mesh with a heat gun on its lowest setting, 15–20 cm away,
   moving all the time, until it goes slightly glossy and soft (about 20–40 s).
   A hair dryer isn't hot enough for PLA. Keep the heat off the coloured face
   details as much as you can.
5. **Press**: push the plate straight down by both handles until the die
   squeezes the front flat. Hold about 20 s while it cools.
6. **Fill**: turn it over and put the chocolates in the front's dome.
7. **Form the back** exactly the same way (face up, hinge end towards you).
8. **Hinge**: put the halves face to face so the knuckles along the bottom
   interleave and push a piece of 1.75 mm filament through them. To stop it
   sliding out, touch each end that sticks out with a warm soldering iron (or
   briefly with a lighter flame) so it mushrooms slightly; keep the heat off
   the knuckles. A dab of superglue on the outer knuckles works too. Lengths: Father Christmas 50 mm, reindeer
   44 mm, snowman 28 mm, gingerbread man 62 mm, gonk 54 mm.
9. **Close**: swing the halves shut (the 4 short pins line them up), slide the hanging clip down over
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
python3 tools/check_hinge.py      # halves never collide, closed or opened
tools/bambu_project.sh            # sliced projects into print/ (needs Bambu Studio)
```

`tools/bambu_fix_filaments.py` works around a Bambu Studio CLI limitation: on
export it keeps only one filament's settings, so without the fix every part
would print in filament 1.

Needs OpenSCAD 2021.01 or newer, Python 3 with matplotlib, and Bambu Studio
(its CLI runs headless) for the `print/` projects.

## Licence

© Neil Manfred. Licensed under
[Creative Commons Attribution-NonCommercial-ShareAlike 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/)
(see [LICENSE](LICENSE)).

- You may print these for yourself or as gifts, and remix the design.
- You may **not** sell the files, the prints, or anything made from them.
- Remixes must credit the original and use the same licence.
