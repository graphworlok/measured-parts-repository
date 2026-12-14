// COMPONENT: 8-32 screw + captive-washer nut joining two printed parts (user's hardware, measured 2026-12-14). Reusable,
// include-safe (only sc_* parameters at top level; renders nothing by itself).
//
// Frame: origin at the joint plane = the top of the LOWER part (where the upper part's foot sits), +Z up.
// The screw goes in from above through the upper part (thickness sc_upper_t) and the lower part (sc_lower_t, e.g. boss + plate);
// the nut sits in a hex pocket opening to the lower part's underside (the bed side), its rotating crenellated lock washer up
// against the pocket ceiling. The pocket stops it turning: tighten from above with a Phillips driver.
//
//   upper part : sc_upper_cut()   subtract: clearance hole
//   lower part : sc_lower_cut()   subtract: clearance hole + nut pocket from the underside
//   hardware   : sc_screw(), sc_nut()   ghosts, in place
//
// Hardware as measured by the user:
//   screw : 8-32 button head, Phillips; head 8 dia x 2.5 (highest point); a 0.5 captive crenellated washer under it;
//           13.5 total height, 9.5 of exposed thread. Read as: 13.5 - 2.5 - 0.5 = 10.5 below the washer, the last 9.5 threaded
//           (1 mm plain under the washer).
//   nut   : 8-32, 3 thick, 8.5 across flats, 9.5 across points, with a rotating crenellated lock-washer insert that stands
//           0.7 proud uncompressed; it is round, wider than the flats but within the points (user) - its seat is a round
//           recess over the hex. The screw's washer is within its head.

sc_d = 4.166;          // 8-32 major diameter (0.164 in)
sc_minor = 3.30;       // minor diameter (stiffness)
sc_head_d = 8.0;  sc_head_h = 2.5;  sc_washer_t = 0.5;
sc_len = 13.5;  sc_thread = 9.5;
sc_nut_af = 8.5;  sc_nut_pts = 9.5;  sc_nut_t = 3.0;  sc_lock_t = 0.7;   // lock washer: proud of the nut, uncompressed
sc_lock_tight = 0.2;   // what is left of the lock washer once tight (assumed)
sc_hole = 4.4;         // clearance, both parts (printed holes come out small; the joint is held by the clamp, not the hole)
sc_nut_clear = 0.15;   // per side, nut pocket across flats (and round the lock washer)
sc_lock_d = sc_nut_pts;   // lock washer: at most the nut's points (user); an expression, so the optimisers' hash ignores it (plate cut only)
sc_pocket_extra = 0.2; // pocket deeper than nut + lock washer: the nut drops in flush, then pulls up as it tightens
sc_access = 0.75;      // per side round the head: room for the head and a Phillips driver straight down onto it
sc_driver_len = 75;    // ASSUMED #2 Phillips screwdriver: shaft length (head to handle) - inside the sc_head_d + 2 sc_access column
sc_handle_d = 32;      // ASSUMED handle diameter: above the shaft, its own clear column
sc_upper_t = 4;        // upper part's thickness at the joint (the holder foot)
sc_lower_t = 7;        // lower part's thickness at the joint (plate 4 + boss 3)
sc_bottom_gap = 0.3;   // the screw tip stops at least this far above the lower part's underside (the plate sits flat on the bench)
sc_eps = 0.01;

sc_shank = sc_len - sc_head_h - sc_washer_t;                         // below the head's washer: 10.5
sc_pocket_h = sc_nut_t + sc_lock_t + sc_pocket_extra;                 // nut pocket depth from the underside: 3.9
sc_tip_z = sc_upper_t - sc_shank;                                     // tip, relative to the joint plane (-6.5)
sc_tip_gap = sc_lower_t + sc_tip_z;                                   // tip above the underside (0.5)
sc_nut_bot = sc_pocket_h - sc_lock_tight - sc_nut_t;                  // tight nut's underside above the lower part's underside (0.7)
sc_thread_top = sc_tip_gap + sc_thread;                               // top of the thread above the underside

assert(sc_tip_gap >= sc_bottom_gap, "screw: the tip would stand out below the plate (screw too long for the stack)");
assert(sc_tip_gap <= sc_nut_bot, "screw: the tip stops inside the nut (screw too short for full engagement)");
assert(sc_thread_top >= sc_pocket_h, "screw: the thread runs out inside the nut");
assert(sc_thread_top <= sc_lower_t + sc_upper_t, "screw: thread above the head?");
assert(sc_lower_t - sc_pocket_h >= 2.5, "screw: too little plastic above the nut pocket to clamp on");
echo(str("screw_8_32: stack ", sc_upper_t, " + ", sc_lower_t, "; tip ", sc_tip_gap, " above the underside; nut pocket ", sc_pocket_h,
         " deep; ", sc_lower_t - sc_pocket_h, " of plastic over the nut; full ", sc_nut_t, " of nut engaged"));

module sc_upper_cut() translate([0, 0, -1]) cylinder(d = sc_hole, h = sc_upper_t + 2, $fn = 32);
module sc_lower_cut() {
    translate([0, 0, -sc_lower_t - 1]) cylinder(d = sc_hole, h = sc_lower_t + 2, $fn = 32);
    translate([0, 0, -sc_lower_t - 1]) rotate(30) cylinder(d = (sc_nut_af + 2 * sc_nut_clear) / cos(30), h = 1 + sc_pocket_h, $fn = 6);
    translate([0, 0, -sc_lower_t + sc_nut_t]) cylinder(d = sc_lock_d + 2 * sc_nut_clear, h = sc_pocket_h - sc_nut_t + sc_eps, $fn = 48);   // lock washer seat: the band above a flush nut
}
sc_hex_grip = sc_nut_t - sc_nut_bot;   // the tight nut's height still inside the hex (stops it turning)
assert(sc_hex_grip >= 1.5, "screw: too little of the tight nut left in the hex to stop it turning");
module sc_screw() color("silver") {
    translate([0, 0, sc_upper_t]) { cylinder(d = sc_head_d, h = sc_washer_t); translate([0, 0, sc_washer_t]) scale([1, 1, sc_head_h / (sc_head_d / 2)]) difference() { sphere(d = sc_head_d, $fn = 32); translate([0, 0, -sc_head_d]) cube(2 * sc_head_d, center = true); } }
    translate([0, 0, sc_tip_z]) cylinder(d = sc_d, h = sc_shank + sc_eps, $fn = 24);
}
module sc_nut() color("goldenrod") translate([0, 0, -sc_lower_t + sc_nut_bot]) {
    rotate(30) difference() { cylinder(d = sc_nut_af / cos(30), h = sc_nut_t, $fn = 6); translate([0, 0, -1]) cylinder(d = sc_d - 0.6, h = sc_nut_t + 2, $fn = 24); }
    translate([0, 0, sc_nut_t]) difference() { cylinder(d = sc_lock_d, h = sc_lock_tight, $fn = 32); translate([0, 0, -1]) cylinder(d = sc_d, h = 3, $fn = 24); }
}
