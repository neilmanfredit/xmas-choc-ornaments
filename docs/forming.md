# Forming tips

## Before the first real one

- **Test the fit of your chocolates.** Each dome is about 54 mm across and
  18 mm deep (`depth` in `scad/ornament.scad`), and the front and back domes
  together make a pocket about 36 mm deep. Measure two or three of the
  chocolates you plan to use. If they don't fit, change `depth` (deeper
  needs more stretch, so go up in small steps) or the plug sizes in
  `plug_half()`, and rebuild.
- **Print one front first**, form it, and check the mesh stretches without
  tearing before printing a batch.

## Heating

Read the safety section in the README first: heat-resistant gloves, a
heat-proof surface and a ventilated room.

- Heat gun, **lowest setting**, 15–20 cm away, always moving.
- Aim at the mesh, not the coloured frame. The frame is thicker and should
  stay stiff so it stays flat.
- The mesh is ready when it looks slightly glossy and droops a little onto
  the plug. That's usually 20–40 seconds.
- Too hot and the mesh sags through or holes tear. Too cold and strands snap
  when you press.

## Which way up

- **Both halves:** face up, hinge end towards you. The mesh is flush with the
  coloured face, so each dome bulges out of its own face. Both use the same
  plug and die.
- The hinge knuckles stick out below the frame; they must hang past the front
  edge of the press base, or the frame won't lie flat.

## Pressing

- Push the plate **straight down** with both handles at once.
- Hold it down for about 20 seconds, then lift. A blast of cool air
  (heat gun on cold, or a fan) speeds this up.
- If the dome comes out lopsided, the front wasn't centred on the plug.
  Re-heat the mesh gently and press again; PLA can be re-formed.

## Troubleshooting

| Problem | Fix |
|---|---|
| Mesh tears | Less heat, or make the mesh holes smaller (`mesh_h`) / strands wider (`mesh_w`) |
| Dome too shallow | More heat, hold longer; check the die is the right way round (key to the back) |
| Frame warps | Keep the heat on the mesh only; let it cool fully in the press |
| Back plate loose | Pins are 3.0 mm into 3.25 mm holes; lower `pin_hole` to 3.15 |
| Clip won't click | The tab hole is 2.4 mm; raise `tab_hole` to 2.6 or reduce the clip bumps |
| Plug or die softening | Print them in PETG or ASA, not PLA |
