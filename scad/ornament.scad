// Chocolate-pocket Christmas ornaments, thermoformed from a printed mesh.
//
// Each ornament is three printed parts (front, back, clip) plus a mould pair for the press:
//   front - multicolour character printed FLAT and FACE DOWN. Its middle is a
//           thin wavy mesh. Softened with hot air and pushed over the mould in
//           the press, the mesh stretches into a dome that holds chocolates.
//           Colour details are only the first 2 layers, so swaps are few.
//   back  - the same character mirrored, so the ornament has a face on both
//           sides; formed exactly like the front
//   hinge - knuckles along the flattened bottom edge of both halves; a piece
//           of 1.75 mm filament is the hinge pin, so the bottom never opens
//   clip  - hanging loop that slides over the top tabs of front and back,
//           snaps into place and holds the top shut (remove it to refill)
//   plug  - positive mould for this design (sits on the press base pegs)
//   die   - matching negative mould (drops into the press plate)
//
// Render with:  openscad -D 'design="snowman"' -D 'part="front-white"' ornament.scad
// part is one of: front-base, front-white, front-red, front-black, front-tan,
//                 back-base, back-white, back-red, back-black, back-tan,
//                 clip, plug, die, preview
// design is one of: father-christmas, reindeer, snowman, gingerbread-man, gonk

design = "father-christmas";
part   = "preview";

// ---- shared dimensions (mm) -------------------------------------------------
t_front  = 2.4;   // front thickness (solid parts)
inlay    = 0.4;   // colour detail depth in the face (2 layers at 0.2 mm)
t_back   = t_front;   // back half is a mirrored front: same thickness
depth    = 18;    // dome depth (fits small chocolate bars)
draft    = 4;     // plug side draft in degrees, so the dome releases
fillet   = 5;     // plug top edge radius
mesh_t   = 0.6;   // mesh thickness (3 layers at 0.2 mm)
mesh_w   = 0.9;   // hex mesh wall width (2 lines with a 0.4 nozzle)
mesh_h   = 4.0;   // hex hole size across flats
die_gap  = 0.3;   // extra clearance between the mesh and the negative die
mesh_m   = 3.0;   // mesh extends this far beyond the plug footprint
pin_d    = 3.0;   // locating pins on the inside of the front
pin_hole = 3.5;   // matching blind holes in the back (loose: the hinge and clip hold it, pins only line it up)
pin_len  = 1.5;   // pin length; the back's holes are t_front - 0.6 = 1.8 deep
hinge_r  = t_front;   // knuckle radius: centred on the joint, so it just touches the print bed
hinge_pin = 1.95;     // pin hole for a piece of 1.75 mm filament
hinge_gap = 0.4;      // clearance between knuckles of the two halves
hinge_kn = 4;         // target knuckle length
tab_w    = 12;    // hanging-clip tab on the top of the front and back
tab_up   = 8;     // tab sticks up this far above the top of the silhouette
tab_hole = 2.4;   // hole through both tabs; the clip's bumps snap into it
loc_x    = 15;    // plug locating holes at (+-loc_x, 0), match press pegs
loc_d    = 4.4;   // locating hole diameter (press pegs are 4.0)
$fn = 64;

// Filament slots (keep the AMS loaded like this for every design):
//   1 white, 2 red, 3 black, 4 tan (light brown)
colours = ["white", "red", "black", "tan"];

// ---- per-design data ----------------------------------------------------------
// Window centre in ornament coordinates.
function wc(d) =
    d == "father-christmas" ? [0, -4]  :
    d == "snowman"          ? [0, -12] :
    d == "reindeer"         ? [0, -10] :
    d == "gingerbread-man"  ? [0, -2]  :
    d == "gonk"             ? [0, -14] : [0, 0];

// Base (body) colour of the front and back.
function base_colour(d) =
    d == "snowman" ? "white" :
    (d == "reindeer" || d == "gingerbread-man") ? "tan" : "red";

// Mesh colour (defaults to the base colour).
function mesh_colour(d) = d == "gonk" ? "white" : base_colour(d);

// Top centre of the silhouette, where the hanging clip goes.
function top_x(d) = (d == "father-christmas" || d == "gonk") ? 6 : 0;
function top_y(d) =
    d == "father-christmas" ? 96 :
    d == "snowman"          ? 84 :
    d == "reindeer"         ? 63 :
    d == "gingerbread-man"  ? 68 :
    d == "gonk"             ? 104 : 80;

// Half sizes of the plug footprint (x, y), used for pins and the trim template.
function plug_half(d) =
    d == "gingerbread-man" ? [22, 25] :
    d == "gonk"            ? [27, 30] : [27, 27];

// Hinge axis height (the character is cut flat here) and the stretches of
// that flat bottom edge that carry knuckles.
function hinge_y(d) =
    d == "father-christmas" ? -55 :
    d == "snowman"          ? -49 :
    d == "reindeer"         ? -56 :
    d == "gingerbread-man"  ? -67 :
    d == "gonk"             ? -59 : -50;
function hinge_segs(d) =
    d == "father-christmas" ? [[-24, -8], [8, 24]] :
    d == "snowman"          ? [[-13, 13]] :
    d == "reindeer"         ? [[-21, -9], [9, 21]] :
    d == "gingerbread-man"  ? [[-30, -16], [16, 30]] :
    d == "gonk"             ? [[-26, -10], [10, 26]] : [];

// Colour priority: earlier colours win where details overlap.
function priority(d) =
    d == "father-christmas" ? ["black", "white", "tan"] :
    d == "snowman"          ? ["red", "black", "tan"] :
    d == "reindeer"         ? ["red", "black", "white"] :
    d == "gingerbread-man"  ? ["black", "red", "white"] :
    d == "gonk"             ? ["tan", "black", "white"] : [];

// Plug footprint, centred on the origin. Convex shapes only (hull is used).
module plug_base(d) {
    h = plug_half(d);
    if (d == "gingerbread-man") offset(r = 8) square([2 * h[0] - 16, 2 * h[1] - 16], center = true);
    else scale([h[0], h[1]]) circle(r = 1);
}

module rrect(c, s, r) { translate(c) offset(r = r) square([s[0] - 2 * r, s[1] - 2 * r], center = true); }
module tab(d) { translate([top_x(d) - tab_w / 2, top_y(d) - 4]) square([tab_w, tab_up + 4]); }
module tab_hole(d) { translate([top_x(d), top_y(d) + 3, -1]) cylinder(d = tab_hole, h = 10, $fn = 24); }
module bar(a, b, w) { hull() { translate(a) circle(d = w); translate(b) circle(d = w); } }

// Character outline.
module silhouette(d) {
    if (d == "father-christmas") {
        translate([0, -4]) circle(r = 42);
        translate([0, 46]) circle(r = 20);
        polygon([[-20, 54], [20, 54], [6, 88]]);
        translate([6, 90]) circle(r = 6.5);
        for (s = [-1, 1]) {
            rrect([s * 16, -50], [20, 12], 3);
            translate([s * 41, 6]) circle(r = 10);
        }
    } else if (d == "snowman") {
        translate([0, -12]) circle(r = 40);
        translate([0, 40]) circle(r = 22);
        rrect([0, 60.5], [48, 5], 1);
        rrect([0, 73], [30, 22], 1);
        rrect([0, 24], [50, 9], 3);
        rrect([15, 12], [9, 26], 3);
    } else if (d == "reindeer") {
        translate([0, -10]) circle(r = 40);
        translate([0, 44]) circle(r = 19);
        for (s = [-1, 1]) {
            translate([s * 19, 56]) rotate(s * 30) scale([10, 5]) circle(r = 1);
            bar([s * 8, 58], [s * 18, 80], 4.5);
            bar([s * 14, 70], [s * 25, 74], 4);
            rrect([s * 15, -51], [14, 12], 3);
        }
    } else if (d == "gingerbread-man") {
        translate([0, 48]) circle(r = 20);
        rrect([0, -2], [64, 72], 12);
        for (s = [-1, 1]) {
            bar([s * 26, 18], [s * 48, 10], 20);
            bar([s * 15, -32], [s * 23, -60], 22);
        }
    } else if (d == "gonk") {
        translate([0, -14]) circle(r = 40);
        hull() { translate([-42, 12]) square([84, 4]); translate([6, 101]) circle(r = 3); }
        translate([0, 18]) circle(r = 10);
        for (s = [-1, 1]) translate([s * 18, -54]) scale([13, 7]) circle(r = 1);
    }
}

// Silhouette cut flat at the hinge axis: nothing may sit below the axis, or
// the halves couldn't swing open.
module body(d) { intersection() { silhouette(d); translate([-200, hinge_y(d)]) square([400, 400]); } }

// Raw colour detail shapes (before priority and clipping).
module detail(d, c) {
    if (d == "father-christmas") {
        // Face: tan skin with red cheeks and nose (holes showing the red body),
        // white brows, moustache, sideburns and a curly beard, black eyes with
        // white highlights (holes in the pupils) and a small black mouth.
        if (c == "white") {
            difference() {   // beard, with an opening for the mouth (red lips show through)
                hull() { for (s = [-1, 1]) translate([s * 12, 33]) circle(r = 5); translate([0, 22]) circle(r = 10); }
                translate([0, 38.4]) scale([4.6, 1.9]) circle(r = 1);
            }
            for (s = [-1, 1]) {
                hull() { translate([s * 12.5, 34]) circle(r = 4); translate([s * 13.5, 53]) circle(r = 2.2); }   // sideburns
                hull() { translate([s * 1.5, 44]) circle(r = 2.2); translate([s * 7, 43.2]) circle(r = 2.4); }  // moustache
                hull() { translate([s * 7, 43.2]) circle(r = 2); translate([s * 11.5, 45.3]) circle(r = 1.2); } // curled tips
                hull() { translate([s * 3, 54]) circle(r = 1.1); translate([s * 7.5, 54.6]) circle(r = 1.3); }   // eyebrows
                translate([s * 5.2 + 0.6, 51.1]) circle(r = 0.7);                                              // eye highlights
            }
            rrect([0, 60], [46, 7], 3);   // hat brim
            translate([6, 90]) circle(r = 6.5);
        }
        if (c == "tan") difference() {
            translate([0, 47]) scale([13, 10]) circle(r = 1);
            for (s = [-1, 1]) translate([s * 9.6, 47.4]) circle(r = 2.2);   // rosy cheeks
            translate([0, 47.6]) circle(r = 2.4);                             // nose
        }
        if (c == "black") {
            translate([0, 38.2]) scale([2.8, 0.9]) circle(r = 1);            // mouth
            for (s = [-1, 1]) {
                difference() { translate([s * 5.2, 50.5]) circle(r = 1.9); translate([s * 5.2 + 0.6, 51.1]) circle(r = 0.7); }
                rrect([s * 16, -52], [20, 9], 3);
                translate([s * 43, 5]) circle(r = 7.5);
            }
            translate([-50, -40]) square([100, 6]);
        }
    } else if (d == "snowman") {
        if (c == "black") {
            rrect([0, 60.5], [48, 5], 1);
            rrect([0, 73], [30, 22], 1);
            for (s = [-1, 1]) translate([s * 7, 45]) circle(r = 2);
            for (p = [[-7, 33], [-2.5, 31], [2.5, 31], [7, 33]]) translate(p) circle(r = 1.3);
        }
        if (c == "red") {
            rrect([0, 67], [30, 4], 0.5);
            rrect([0, 24], [50, 9], 3);
            rrect([15, 12], [9, 26], 3);
        }
        if (c == "tan") polygon([[1, 36.5], [1, 42.5], [15, 39.5]]);
    } else if (d == "reindeer") {
        if (c == "white") translate([0, 37]) scale([12, 9]) circle(r = 1);
        if (c == "red") translate([0, 41]) circle(r = 5);
        if (c == "black") for (s = [-1, 1]) {
            translate([s * 7, 50]) circle(r = 2);
            rrect([s * 15, -54], [14, 6], 2);
        }
    } else if (d == "gingerbread-man") {
        if (c == "white") {
            intersection() {
                difference() { translate([0, 46]) circle(r = 10); translate([0, 46]) circle(r = 8); }
                translate([-20, 20]) square([40, 22]);
            }
            for (s = [-1, 1]) {
                translate([s * 44 - 1.25, -5]) square([2.5, 35]);
                translate([s * 22 - 12, -53.5]) square([24, 2.5]);
            }
        }
        if (c == "black") for (s = [-1, 1]) translate([s * 7, 53]) circle(r = 2.2);
        if (c == "red") {
            polygon([[0, 28], [-9, 33], [-9, 23]]);
            polygon([[0, 28], [9, 33], [9, 23]]);
            translate([0, 28]) circle(r = 2.2);
        }
    } else if (d == "gonk") {
        if (c == "white") translate([0, -14]) circle(r = 40);
        if (c == "tan") translate([0, 18]) circle(r = 10);
        if (c == "black") for (s = [-1, 1]) translate([s * 18, -54]) scale([13, 7]) circle(r = 1);
    }
}

// Mesh area (the part that becomes the dome), in ornament coordinates.
module window(d) { translate(wc(d)) offset(r = mesh_m) plug_base(d); }

function pins(d) = let(c = wc(d), h = plug_half(d) + [mesh_m + 3, mesh_m + 3])
    [[c[0] + h[0], c[1]], [c[0] - h[0], c[1]], [c[0], c[1] + h[1]], [c[0], c[1] - h[1]]];

// Hex mesh (honeycomb) with a solid band round the edge, clipped to the mesh area.
module hexes(c, R) {
    dx = mesh_h + mesh_w; dy = dx * sqrt(3) / 2;
    for (j = [-ceil(R / dy) : ceil(R / dy)], i = [-ceil(R / dx) - 1 : ceil(R / dx) + 1])
        translate(c + [i * dx + (j % 2) * dx / 2, j * dy]) rotate(30) circle(d = mesh_h / cos(30), $fn = 6);
}
module lattice(d) {
    difference() { window(d); hexes(wc(d), 50); }
    difference() { window(d); offset(delta = -1.2) window(d); }
}

// Final 2D region of one detail colour: raw shape minus higher-priority
// colours, clipped to the silhouette, window removed.
function cidx(d, c) = let(r = search([c], priority(d))[0]) is_num(r) ? r : -1;

module region(d, c) {
    p = priority(d);
    i = cidx(d, c);
    difference() {
        intersection() { detail(d, c); body(d); }
        window(d);
        if (i > 0) for (j = [0 : i - 1]) detail(d, p[j]);
    }
}

// All detail colours of the design except the base colour, merged.
module all_details(d) { for (c = priority(d)) if (c != base_colour(d)) region(d, c); }

// Knuckles of one half (side 0 = front, 1 = back) in assembled x, printed
// coordinates (face on the bed, joint at z = t_front). Each flat stretch is
// split into knuckles that alternate between the halves. grow = clearance.
module knuckles(d, side, grow = 0) {
    for (sg = hinge_segs(d)) {
        len = sg[1] - sg[0];
        n = max(3, round((len + hinge_gap) / (hinge_kn + hinge_gap)));
        kl = (len - (n - 1) * hinge_gap) / n;
        for (i = [0 : n - 1]) if (i % 2 == side)
            translate([sg[0] + i * (kl + hinge_gap) - grow, hinge_y(d), t_front])
                rotate([0, 90, 0]) cylinder(r = hinge_r + grow, h = kl + 2 * grow, $fn = 40);
    }
}
module hinge_pin_hole(d) {
    s = hinge_segs(d);
    translate([s[0][0] - 1, hinge_y(d), t_front]) rotate([0, 90, 0])
        cylinder(d = hinge_pin, h = s[len(s) - 1][1] - s[0][0] + 2, $fn = 24);
}

// One half, base colour, in assembled x (the back is mirrored afterwards).
module half_base(d, side) {
    assert(len(hinge_segs(d)) > 0, str("no hinge defined for design ", d));
    difference() {
        union() {
            linear_extrude(t_front) difference() { union() { body(d); tab(d); } window(d); }
            knuckles(d, side);
        }
        tab_hole(d);
        translate([0, 0, -0.01]) linear_extrude(inlay + 0.01) all_details(d);
        knuckles(d, 1 - side, hinge_gap);           // room for the other half's knuckles
        hinge_pin_hole(d);
        // blind holes from the inside: the back's face stays unbroken
        if (side == 1) for (p = pins(d)) translate([p[0], p[1], 0.6]) cylinder(d = pin_hole, h = t_front, $fn = 24);
    }
    if (mesh_colour(d) == base_colour(d)) linear_extrude(mesh_t) lattice(d);
    if (side == 0) for (p = pins(d)) translate([p[0], p[1], t_front - 0.01])
        difference() {   // short locating pins with a chamfered tip, so they find the holes as the hinge closes
            cylinder(d = pin_d, h = pin_len, $fn = 24);
            translate([0, 0, pin_len - 0.8]) difference() { cylinder(d = pin_d + 1, h = 2); cylinder(d1 = pin_d, d2 = pin_d - 1.2, h = 0.8, $fn = 24); }
        }
}
module front_base(d) { half_base(d, 0); }

// Detail colour as a separate part (first 2 layers of the face).
module front_colour(d, c) {
    if (c != base_colour(d) && cidx(d, c) >= 0)
        linear_extrude(inlay) region(d, c);
    if (c != base_colour(d) && c == mesh_colour(d))
        linear_extrude(mesh_t) lattice(d);
}

module back_base(d) { mirror([1, 0, 0]) half_base(d, 1); }

// Hanging clip: slides down over the stacked front and back tabs, snaps two
// bumps into the tab hole and clamps the body shut. Ring on top for ribbon.
// Local axes: x across the tab, y through the ornament thickness, z up.
clip_wall = 1.6;
module clip() {
    gap = t_front + t_back + 0.15;
    w = tab_w + 4 + 2 * 0.3;  ty = gap + 2 * clip_wall;  h = 12;
    difference() {
        union() {
            translate([-w / 2, -ty / 2, 0]) cube([w, ty, h]);
            translate([0, ty / 2, h + 4]) rotate([90, 0, 0]) cylinder(r = 6.5, h = ty);
        }
        translate([-(tab_w + 0.6) / 2, -gap / 2, -1]) cube([tab_w + 0.6, gap, 11]);
        translate([0, ty / 2 + 1, h + 4]) rotate([90, 0, 0]) cylinder(r = 3.2, h = ty + 2);
    }
    // snap bumps on both inner faces, level with the tab hole (5 mm up)
    for (s = [-1, 1]) intersection() {
        translate([0, s * (gap / 2 + 0.4), 5]) sphere(d = 2.2, $fn = 24);
        translate([-2, -gap / 2, 3]) cube([4, gap, 4]);
    }
}

// The ornament lies FACE UP on the plug, so the mesh sits t_front - mesh_t
// above the press base when it is squeezed flat. The plug's plinth lifts
// the dome by that much, so the finished dome is `depth` deep.
plinth = t_front - mesh_t;

// Dome shape (drafted sides, rounded top edge) grown outward by g.
module dome(d, g = 0) {
    tn = tan(draft);
    hull() {
        for (a = [0 : 15 : 90]) {
            z = depth - fillet + fillet * sin(a);
            inset = z * tn + fillet * (1 - cos(a));
            translate([0, 0, z + g - 0.01]) linear_extrude(0.01) offset(delta = g - inset) plug_base(d);
        }
        translate([0, 0, -1]) linear_extrude(1.01) offset(delta = g) plug_base(d);
    }
}

// Positive mould: plinth + dome, two locating holes underneath.
module plug(d) {
    difference() {
        union() {
            linear_extrude(plinth) plug_base(d);
            translate([0, 0, plinth]) intersection() { dome(d); translate([-100, -100, 0]) cube([200, 200, 50]); }
        }
        for (s = [-1, 1]) translate([s * loc_x, 0, -1]) cylinder(d = loc_d, h = 6, $fn = 32);
    }
}

// Negative mould: a puck that drops into the press plate. Its flat bottom
// squeezes the ornament frame onto the base; the recess is the dome grown by
// the mesh thickness plus a little clearance. Printed recess-up.
die_d = 80; die_h = depth + 5; lip_d = 88; lip_h = 3; key = 6;
module die(d) {
    difference() {
        union() {
            cylinder(d = die_d, h = die_h, $fn = 96);
            translate([0, 0, die_h - lip_h]) cylinder(d = lip_d, h = lip_h, $fn = 96);
            translate([-key / 2, die_d / 2 - 1, 0]) cube([key, key, die_h]);   // key: points to +y
        }
        // recess, opening at z = 0 (the face that meets the ornament)
        translate([0, 0, -0.01]) intersection() {
            dome(d, mesh_t + die_gap);
            translate([-100, -100, 0]) cube([200, 200, 50]);
        }
    }
}

function colour_rgb(c) = c == "white" ? "white" : c == "red" ? "red" : c == "black" ? [0.15, 0.15, 0.15] : [0.85, 0.65, 0.45];

if (part == "front-base") front_base(design);
else if (part == "back-base") back_base(design);
else if (part == "plug") plug(design);
else if (part == "clip") translate([0, 0, (t_front + t_back + 0.15) / 2 + clip_wall]) rotate([-90, 0, 0]) clip();   // lying on its side
else if (part == "die") rotate([180, 0, 0]) translate([0, 0, -die_h]) die(design);
else if (part == "preview") {
    color(colour_rgb(base_colour(design))) front_base(design);
    for (c = colours) color(colour_rgb(c)) front_colour(design, c);
}
else for (c = colours) {
    if (part == str("front-", c)) front_colour(design, c);
    if (part == str("back-", c)) mirror([1, 0, 0]) front_colour(design, c);
}
