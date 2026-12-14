// Octopus build - MEASURED REFERENCE PARTS (the fixed things the printed frame has to fit): PCB, display, and every socket / jack / switch.
// Self-contained except for reusable component files in ../components (the 3.5 mm jack). Every module is a see-through-able solid you can drop into any design to check fit.
// Frame for the panel-mounted parts: local Z points OUT of the panel, origin on the panel's OUTER face, panel material occupies Z in [-wall, 0]; local Y is UP.
// Frame for the PCB: board outline corner at the origin, PCB bottom at Z = 0, +X right, +Y up the long... (160 along X, 100 along Y).
// part = "all" (laid out) | "pcb" | "display" | "gx16" | "tj" | "sj" | "rca" | "barrel" | "boot"
//
// MEASURED (by you, with calipers): PCB outline 160 x 100, mounting holes 150 x 90 (5 mm in from every edge, about 3.15 across); 1/4" jack; 3.5 mm jack; GX16 socket; RCA plate; barrel jack thread.
// FROM DRAWINGS / STEP: display (BTT Mini12864 V2.0: BTT's STEP + size drawings).
// PLACEHOLDER: BOOT0 pushbutton (12 mm metal switch assumed), RCA socket pitch (25) and barrel jack body length (20), 1/4" plug radius.
part = "all";
$fn = 48;  eps = 0.01;
wall = 4;                      // panel thickness the socket models assume (the jacks' threads and nut seats are sized for it)
ghost_a = 1;                   // opacity of the socket colours

// ---- PCB (outline and holes only; the components on it come from the BTT STEP mesh, Octopus_V1.0_STEP_mesh.stl, whose hole inset is WRONG (2.5)) ----
pcb_x = 160;  pcb_y = 100;  pcb_t = 1.6;  pcb_hole_d = 3.15;  pcb_hole_inset = 5;
function pcb_holes() = [for (x = [pcb_hole_inset, pcb_x - pcb_hole_inset], y = [pcb_hole_inset, pcb_y - pcb_hole_inset]) [x, y]];
module meas_pcb() color("seagreen") difference() {
    cube([pcb_x, pcb_y, pcb_t]);
    for (h = pcb_holes()) translate([h[0], h[1], -1]) cylinder(d = pcb_hole_d, h = pcb_t + 2, $fn = 24);
}

// ---- GX16-4 panel socket: origin on the recess floor (the flange sits on it), Z out ----
flange_d = 31.2;  flange_pcd = 24.5;  flange_t = 2.1;  gasket_t = 1.6;  gasket_od = 30;  thread_len = 4.5;  body_od = 15.6;  body_len = 13.4;
gx_rot = 270;  gx_nut_af = 5.5;  gx_nut_access = 1.0;   // flange-screw pattern rotation (one hole straight down); M2.5 nut AF; clearance round the nut's corners in the access channel behind each pocket (the nut goes in from behind)
module meas_gx16() {
    color("black", ghost_a) cylinder(d = gasket_od, h = gasket_t);
    color("silver", ghost_a) translate([0, 0, gasket_t]) cylinder(d = flange_d, h = flange_t);
    color("silver", ghost_a) translate([0, 0, gasket_t + flange_t]) cylinder(d = 15.7, h = thread_len);
    color("silver", ghost_a) translate([0, 0, -body_len]) cylinder(d = body_od, h = body_len);
}

// ---- 1/4" stereo jack: origin on the outer face; the round sits tj_floor behind it ----
tj_body = 17;  tj_body_len = 22;  tj_tab_len = 8;  tj_circle_d = 13.5;  tj_circle_h = 1.5;  tj_nose_d = 10.4;  tj_nose_h = 8;
tj_thread_d = 11.77;  tj_thread_len = 4.5;  tj_flats = 10.34;  tj_washer_od = 17;  tj_washer_id = 12;  tj_washer_t = 0.5;
tj_nut_pts = 16;  tj_nut_id = 11.1;  tj_nut_t = 2.0;  tj_floor = 1.9;
module meas_tj() {
    zi = -tj_floor;
    color("silver", ghost_a) {
        translate([0, 0, zi - tj_circle_h]) cylinder(d = tj_circle_d, h = tj_circle_h + eps);
        translate([0, 0, zi]) cylinder(d = tj_thread_d, h = tj_thread_len);
        translate([0, 0, zi + tj_thread_len]) cylinder(d = tj_nose_d, h = tj_nose_h - tj_thread_len);
        difference() { cylinder(d = tj_washer_od, h = tj_washer_t); translate([0, 0, -1]) cylinder(d = tj_washer_id, h = 3); }
    }
    color("goldenrod", ghost_a) translate([0, 0, tj_washer_t]) difference() { cylinder(d = tj_nut_pts, h = tj_nut_t, $fn = 6); translate([0, 0, -1]) cylinder(d = tj_nut_id, h = tj_nut_t + 2); }
    color("dimgray", ghost_a) translate([-tj_body/2, -tj_body/2, zi - tj_circle_h - tj_body_len]) cube([tj_body, tj_body, tj_body_len]);
    color("goldenrod", ghost_a) translate([-4, -0.4, zi - tj_circle_h - tj_body_len - tj_tab_len]) cube([8, 0.8, tj_tab_len + eps]);
}

// ---- 3.5 mm stereo jack: a reusable component file (measured). Frame: origin on the outer face, +Z out, +Y toward the single-tab side ----
include <../components/jack_3p5mm_stereo.scad>

// ---- RCA pair on their metal plate (plate 56 x 22 x 2, screws 46 apart, socket cups 11 behind): origin on the panel's outer face, plate behind the wall ----
panel_len = 56;  panel_h = 22;  panel_t = 2;  panel_cup = 11;  panel_screw_pitch = 46;  panel_hole_d = 3;  rca_pitch = 25;  rca_hole = 10.5;
module meas_rca() {
    color("dimgray") translate([0, 0, -wall - panel_t]) difference() {
        translate([-panel_len/2, -panel_h/2, 0]) cube([panel_len, panel_h, panel_t]);
        for (sx = [-1, 1]) translate([sx*panel_screw_pitch/2, 0, -1]) cylinder(d = panel_hole_d, h = panel_t + 2, $fn = 24);
    }
    for (sx = [-1, 1]) translate([sx*rca_pitch/2, 0, 0]) {
        color("silver") translate([0, 0, -wall - panel_t]) cylinder(d = rca_hole - 1, h = wall + panel_t + 8);
        color(sx < 0 ? "white" : "red") translate([0, 0, -wall - panel_t - panel_cup]) cylinder(d = 9, h = panel_cup);
    }
}

// ---- barrel power jack (thread 11.4, flats 10.5, collar 14, about 20 of body behind the panel) ----
jack_d = 11.4;  jack_len = 20;  jack_collar_d = 14;
jack_nut_af = 13.5;   // hex nut on the thread behind the slab (as Octopus_Case.scad)
module meas_barrel() color("silver") { translate([0, 0, -wall - jack_len]) cylinder(d = jack_d, h = wall + jack_len); cylinder(d = jack_collar_d, h = 4); }

// ---- BOOT0 pushbutton: PLACEHOLDER (12 mm metal switch, 25 behind the panel, 15 bezel) ----
boot_sw_d = 12;  boot_sw_body = 25;  boot_sw_head_d = 15;  boot_sw_head_h = 4;
boot_nut_af = 16;     // ASSUMED (12 mm metal pushbutton, not measured): hex nut behind the slab
panel_nut_access = 2.0;   // per side round a panel nut's corners: room for a socket / box spanner, straight back out of the part
module meas_boot() color("crimson") { translate([0, 0, -wall - boot_sw_body]) cylinder(d = boot_sw_d - 1, h = boot_sw_body + wall); cylinder(d = boot_sw_head_d, h = boot_sw_head_h); }

// ---- BTT Mini12864 V2.0 display: PCB top face z = 0, LCD side up (+Z) ----
disp_w = 105;  disp_h = 47;  disp_pcb_t = 1.6;
module meas_display() {
    color("midnightblue") translate([0, 0, -disp_pcb_t]) difference() {
        cube([disp_w, disp_h, disp_pcb_t]);
        for (hx = [9.0, 102.0], hy = [3.0, 44.0]) translate([hx, hy, -1]) cylinder(d = 3, h = disp_pcb_t + 2, $fn = 24);
    }
    color("dimgray") translate([12.95, 4.9, 0]) cube([57.2, 37.8, 6]);                                          // LCD module, 6 proud
    color("lightblue") translate([17, 9, 5.9]) cube([48, 29, 0.2]);                                             // viewing area (approx.)
    color("silver") { translate([91.9, 26.9, 0]) cylinder(d = 14, h = 24.5, $fn = 40); translate([91.9 - 5.85, 26.9 - 7.5, -3.65]) cube([11.7, 15, 3.65]); }   // encoder + knob (knob 24.5 proud)
    color("red") { translate([104.99 - 12.53 - 3.75, 8.71 - 3, 0]) cube([7.5, 6, 3.5]); translate([104.99 - 12.53, 8.71, 0]) cylinder(d = 3.5, h = 4.95, $fn = 24); }   // RESET
    color("black") for (x0 = [48.65, 69.5]) translate([x0, 9.7, -8.25]) cube([20, 8.5, 8.25 - disp_pcb_t]);      // EXP1 / EXP2 headers
    color("silver") translate([0, 12.6, -3.05]) cube([16.7, 28, 3.05 - disp_pcb_t]);                              // microSD socket
}

if (part == "pcb") meas_pcb();
else if (part == "display") meas_display();
else if (part == "gx16") meas_gx16();
else if (part == "tj") meas_tj();
else if (part == "sj") meas_sj();
else if (part == "rca") meas_rca();
else if (part == "barrel") meas_barrel();
else if (part == "boot") meas_boot();
else if (part == "all") {
    meas_pcb();
    translate([0, -60, 0]) meas_display();
    translate([-40, 30, 0]) meas_gx16();   translate([-80, 30, 0]) meas_tj();   translate([-110, 30, 0]) meas_sj();
    translate([-40, 80, 0]) meas_rca();    translate([-80, 80, 0]) meas_barrel(); translate([-110, 80, 0]) meas_boot();
}
