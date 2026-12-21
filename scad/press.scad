// Hand press for thermoforming the ornament mesh. Print in PETG (or ASA).
//
//   base  - plate with two guide posts and two pegs that locate each plug
//   plate - slides down the posts; each design's die drops into its middle
//           hole (key to the back) and is pushed down by the two handles
//
// Use: put the plug on the pegs, lay the printed front FACE UP with its mesh
// over the plug, heat the mesh with a heat gun on low, then push the plate
// down until the die squeezes the frame flat. Hold ~20 s while it cools.
//
// Render with:  openscad -D 'part="base"' press.scad   (part: base, plate)

part = "base";

post_x  = 62;     // guide posts at (+-post_x, 0)
post_d  = 10;
post_h  = 70;
peg_x   = 15;     // plug pegs at (+-peg_x, 0), plug holes are 4.4
peg_d   = 4.0;
peg_h   = 4;
base_w  = 160; base_l = 110; base_t = 6;
plate_t = 10;
guide   = 0.6;    // clearance on the posts
boss_d  = 20; boss_h = 22;   // long bosses keep the plate square on the posts
die_d   = 80;     // must match ornament.scad
key     = 6;
fit     = 0.6;    // clearance round the die
$fn = 64;

module rplate(w, l, t, r = 8) {
    linear_extrude(t) offset(r = r) square([w - 2 * r, l - 2 * r], center = true);
}

// The base stops short at the front (-y): the ornament lies with its hinge
// end towards you, and the hinge knuckles stick out below the frame, so they
// must hang past the edge rather than prop the frame up off the base.
base_front = 34;   // base ends this far in front of the plug centre
module base() {
    translate([0, (base_l / 2 - base_front) / 2 + 0.0, 0])
        rplate(base_w, base_l / 2 + base_front, base_t);
    for (s = [-1, 1]) {
        translate([s * post_x, 0, base_t - 0.01]) cylinder(d = post_d, h = post_h);
        translate([s * post_x, 0, base_t - 0.01]) cylinder(d1 = post_d + 6, d2 = post_d, h = 3);
        translate([s * peg_x, 0, base_t - 0.01]) cylinder(d = peg_d, h = peg_h, $fn = 32);
        translate([s * peg_x, 0, base_t + peg_h - 0.02]) cylinder(d1 = peg_d, d2 = peg_d - 1, h = 0.8, $fn = 32);
    }
}

module plate() {
    difference() {
        union() {
            rplate(base_w, base_l, plate_t);
            for (s = [-1, 1]) {
                translate([s * post_x, 0, 0]) cylinder(d = boss_d, h = boss_h);
                // handles, diagonally opposite so the push is even
                translate([s * 44, -s * 42, plate_t - 0.01]) cylinder(d = 14, h = 25);
                translate([s * 44, -s * 42, plate_t + 25]) sphere(d = 20);
            }
        }
        for (s = [-1, 1]) translate([s * post_x, 0, -1]) cylinder(d = post_d + guide, h = boss_h + 2);
        translate([0, 0, -1]) cylinder(d = die_d + fit, h = plate_t + 2, $fn = 96);
        translate([-(key + fit) / 2, die_d / 2 - 2, -1]) cube([key + fit, key + 2 + fit, plate_t + 2]);
    }
}

if (part == "base") base();
else if (part == "plate") plate();
