# MakerWorld listing

Published 2026-12-22: https://makerworld.com/en/models/3883520
(listed as "Chocolate Pocket Christmas Ornaments (5 Designs)", category Household › Festivities).

Everything needed to publish these ornaments on MakerWorld, laid out in the
order of the upload form. Copy each block into its field.

## Files to upload

| MakerWorld field | File | Profile name |
|---|---|---|
| Model files (print profiles) | `print/ornaments.3mf` | Ornaments: all 5 characters (PLA, 4 colours) |
| Model files (print profiles) | `print/tools.3mf` | Forming tools: moulds + press (PETG) |
| Raw model files (optional) | `scad/ornament.scad`, `scad/press.scad` | |
| Images | `makerworld/images/`: `00` is the 4:3 web cover, `01` the 3:4 app cover, then the rest in order | |

The 3MF files use Bambu Lab's own presets (H2S 0.4 nozzle, 0.20mm Standard
@BBL H2S, Bambu PLA Basic / Bambu PETG HF) with the few changed settings saved
in the project, which is what MakerWorld accepts. Each plate has its own
thumbnail.

Two profiles rather than one because the ornaments are PLA and the tools are
PETG. MakerWorld's "multiple print profiles" notice is only a recommendation.

## License

Choose **CC BY-NC-SA 4.0** in the upload form (the same as the GitHub repo):
personal use and remixes with credit, no selling of files or prints.

## Name

Chocolate Pocket Christmas Ornaments: Thermoformed Mesh, 5 Characters

## Category

Seasonal Designs › Christmas (or Household › Decor)

## Tags

christmas, ornament, chocolate, thermoforming, mesh, multicolor, AMS, santa,
father christmas, reindeer, snowman, gingerbread, gonk, gift, tree decoration

## Summary (short description)

Multicolour tree ornaments with a stretchy printed mesh pocket that holds
small chocolates. Print flat, heat the mesh, press it into a dome. Face on both
sides, hinged bottom, snap-on hanging clip.

## Description

**A Christmas ornament you can fill with chocolates.**

Each character is printed flat in 4 colours with a thin hex mesh in its
middle. Warm the mesh with a heat gun and press it between the printed
moulds: it stretches into a dome. Do the same with the back and you get a
pocket about 36 mm deep, room for a few Celebrations-sized chocolates.

**Five characters:** Father Christmas, reindeer, snowman, gingerbread man and
gonk.

**Features**
- Face on both sides: the back is the same character mirrored, so it looks
  right from any angle on the tree.
- Hinged bottom: the two halves are joined by a short piece of 1.75 mm
  filament, so the bottom never opens under the weight of the chocolates.
- Snap-on hanging clip with a ribbon ring holds the top shut. Slide it off
  to refill.
- Flat, support-free printing. Colour details are only in the first few
  layers, so each ornament needs just 6–7 filament changes.
- Reusable PETG press and moulds: print them once, form as many as you like.

**Note on the photos:** they show the first prototype. The current version
adds the bottom hinge and the face on the back.

### What you need

| Part | Material | Notes |
|---|---|---|
| Ornament (front, back, clip) | PLA, 4 colours | One plate per character |
| Hinge pin | 1.75 mm filament offcut | Father Christmas 50 mm, reindeer 44 mm, snowman 28 mm, gingerbread man 62 mm, gonk 54 mm |
| Plug + die per character | PETG | All 10 on one plate |
| Press base + plate | PETG | Shared by every character |
| Heat gun | | Lowest setting; a hair dryer isn't hot enough |
| Heat-resistant gloves, ribbon | | |

**AMS slots** (the same for every character): 1 white, 2 red, 3 black,
4 tan / light brown.

### Print profiles

**Ornaments: all 5 characters.** One plate per character with front, back
and clip. Bambu PLA Basic, 0.2 mm layers, 2 walls, 15% infill, no supports.
About 1 h 10 and 6–7 colour changes per plate. Print only the plates you
want.

**Forming tools.** Plate 1: all five plugs and dies (about 9 h 30).
Plate 2: press base and plate (about 4 h 20). Bambu PETG HF, 3 walls, 20%
gyroid infill. Print once.

### Making one

1. Set up the press: the character's plug on the two pegs, its die in the
   plate's hole, key towards the back.
2. Lay the front face up on the plug, mesh centred, hinge end towards you.
   The base stops short at the front so the hinge knuckles hang clear.
3. Heat the mesh with the heat gun on its lowest setting, 15–20 cm away and
   moving all the time, until it turns slightly glossy and soft (20–40 s).
   Keep the heat off the coloured details.
4. Press the plate straight down by both handles and hold about 20 s while
   it cools.
5. Form the back the same way.
6. Put the halves face to face so the bottom knuckles interleave, push the
   filament pin through, and mushroom each end with a warm soldering iron
   (or a dab of superglue).
7. Fill with chocolates, swing it shut (4 short pins line the halves up),
   slide the clip down over the top tabs until it clicks, and add a ribbon.

### Safety

- A heat gun can burn skin and start fires. Lowest setting, keep it moving,
  heat-proof surface, never leave it on unattended.
- Wear heat-resistant gloves when pressing.
- Ventilate the room. If the PLA smokes or browns, it's far too hot.
- Decorations, not toys: the clip and chocolates are small parts. Keep away
  from young children and pets.
- Chocolates should stay in their wrappers; printed PLA isn't food-safe.

### Remix it

Everything is parametric OpenSCAD (`scad/ornament.scad`): pocket depth, mesh
size, hinge and the characters themselves. Source, build scripts and the full
forming guide:
https://github.com/neilmanfredit/xmas-choc-ornaments

Licensed CC BY-NC-SA 4.0: print and remix for personal use, credit the
original, no selling of files or prints.
