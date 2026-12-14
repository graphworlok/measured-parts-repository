// COMPONENT: 3.5 mm stereo panel jack (threaded bushing, D-flats, 3 flat solder tabs) - MEASURED with calipers.
// Reusable and self-contained: include <.../components/jack_3p5mm_stereo.scad> (an include defines nothing at the top level except
// sj_* parameters, so it renders nothing by itself). View it with SmarterFrame/View_SJ.scad.
//
// Frame: origin on the panel's OUTER face, +Z out of the panel (the plug goes in along -Z), +Y up = toward the single-tab side.
// The panel wall it mounts in occupies Z in [-sj_mount_wall, 0]; the housing sits behind it.
//
//   meas_sj(alpha = 1)        the jack: bushing + D-flat boss, nut, housing (1 mm walls, open rear, front-edge opening), 3 solder tabs
//   sj_panel_cut(clear = 0.2) through-hole for it in a panel of thickness sj_mount_wall (clear = per side)
//
// MEASURED: housing 9.1 x 10 x 9, 1 mm walls, rear open; bushing thread 5.9 x 3.9; boss 8 dia with flats 6 apart; nut 8 OD x 1.95;
// tabs 0.25 thick, 5 long from the housing (2.5 at 1.5 wide, then 2.5 at 2 wide with a 0.5 x 1 wire slot along the tab);
// tab positions and the front-edge opening as below.

sj_mount_wall = 4;             // panel thickness the jack is modelled in (its thread length allows this)
sj_body_w = 9.1;  sj_body_h = 10;  sj_body_len = 9;  sj_thread_d = 5.9;  sj_thread_len = 3.9;
sj_boss_d = 8;  sj_boss_flats = 6;  sj_boss_h = 0.5;  sj_nut_od = 8;  sj_nut_id = 5.5;  sj_nut_t = 1.95;  sj_off = 1;  sj_floor = 1.3;
sj_wall = 1;                   // housing wall thickness
sj_slot_from = 0;  sj_slot_len = 2.5;   // opening in the +Y wall: starts this far behind the housing's front (0 = at the front face), runs this far back,
                                        // spans the inside width in X, and is cut down to the line of the bushing's upper D-flat (y = sj_boss_flats / 2)
sj_pin_len = 5;                // solder tab length out of the housing
sj_tab_t = 0.25;  sj_tab_w1 = 1.5;  sj_tab_w2 = 2;  sj_tab_l1 = 2.5;  sj_hole_w = 0.5;  sj_hole_h = 1;   // tab: thickness, neck width, blade width, neck length, wire slot (w across, h along)
// Each tab: [x, y, z, [rx, ry, rz]] = where it leaves the housing and its rotation; unrotated, a tab points -Z (straight back),
// blade width along X, thickness along Y.
//   1: +Y inner wall, centred in X, flat face flush against the wall, straight back from the open rear
//   2: -Y inner wall, the same
//   3: out through the front-edge opening in the +Y wall, centred in X, at z = -5, pointing +Y (lying flat: width along X, thickness along Z)
sj_tabs = [[0, -sj_off + sj_body_h/2 - sj_wall - sj_tab_t/2, -sj_mount_wall - sj_body_len, [0, 0, 0]],
           [0, -sj_off - sj_body_h/2 + sj_wall + sj_tab_t/2, -sj_mount_wall - sj_body_len, [0, 0, 0]],
           [0, -sj_off + sj_body_h/2, -sj_mount_wall - 1, [90, 0, 0]]];
sj_eps = 0.01;

module sj_tab(alpha = 1) {     // origin where the tab leaves the housing, pointing -Z; blade width along X, thickness along Y
    color("goldenrod", alpha) difference() {
        union() {
            translate([-sj_tab_w1/2, -sj_tab_t/2, -sj_tab_l1]) cube([sj_tab_w1, sj_tab_t, sj_tab_l1 + sj_eps]);
            translate([-sj_tab_w2/2, -sj_tab_t/2, -sj_pin_len]) cube([sj_tab_w2, sj_tab_t, sj_pin_len - sj_tab_l1]);
        }
        translate([-sj_hole_w/2, -1, -sj_tab_l1 - (sj_pin_len - sj_tab_l1)/2 - sj_hole_h/2]) cube([sj_hole_w, 2, sj_hole_h]);   // wire slot, centred in the blade
    }
}

module meas_sj(alpha = 1) {
    zi = -sj_mount_wall;
    color("silver", alpha) {
        translate([0, 0, zi]) difference() { cylinder(d = sj_thread_d, h = sj_thread_len, $fn = 32); translate([0, 0, -1]) cylinder(d = 3.6, h = sj_thread_len + 2, $fn = 24); }
        translate([0, 0, zi]) linear_extrude(sj_boss_h) intersection() { circle(d = sj_boss_d, $fn = 40); square([sj_boss_d + 2, sj_boss_flats], center = true); }
    }
    color("goldenrod", alpha) translate([0, 0, zi + sj_boss_h + sj_floor]) difference() { cylinder(d = sj_nut_od, h = sj_nut_t, $fn = 40); translate([0, 0, -1]) cylinder(d = sj_nut_id, h = sj_nut_t + 2, $fn = 24); }
    color("dimgray", alpha) difference() {
        translate([-sj_body_w/2, -sj_off - sj_body_h/2, zi - sj_body_len]) difference() {   // housing: 1 mm walls, open rear
            cube([sj_body_w, sj_body_h, sj_body_len]);
            translate([sj_wall, sj_wall, -sj_eps]) cube([sj_body_w - 2*sj_wall, sj_body_h - 2*sj_wall, sj_body_len - sj_wall + sj_eps]);
        }
        translate([-sj_body_w/2 + sj_wall, sj_boss_flats/2, zi - sj_slot_from - sj_slot_len])   // front-edge opening in the +Y wall, down to the D-flat line
            cube([sj_body_w - 2*sj_wall, -sj_off + sj_body_h/2 - sj_boss_flats/2 + 1, sj_slot_len + sj_eps]);
    }
    for (t = sj_tabs) translate([t[0], t[1], t[2]]) rotate(t[3]) sj_tab(alpha);
}

module sj_panel_cut(clear = 0.2) translate([0, 0, -sj_mount_wall - 1]) cylinder(d = sj_thread_d + 2*clear, h = sj_mount_wall + 2, $fn = 48);
