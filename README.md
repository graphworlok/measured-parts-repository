# Octopus measured parts

OpenSCAD models of the real parts an enclosure for a BigTreeTech Octopus V1.1 controller has to fit, with one STL per part for checking fit.
They are reference solids, not parts to print.

| Part | Source |
|---|---|
| Octopus V1.1 board outline and mounting holes (160 x 100 mm, holes 150 x 90 apart, 5 mm in from each edge, about 3.15 mm across) | measured with calipers |
| 1/4" panel jack, GX16 socket, RCA plate, barrel jack thread, 3.5 mm stereo jack | measured with calipers |
| BTT Mini12864 V2.0 display | from BigTreeTech's published drawings and STEP file |
| BOOT0 pushbutton (12 mm), RCA socket pitch (25 mm), barrel jack body length (20 mm), board component heights | **placeholders / assumptions**, not measured |

BigTreeTech's own V1.0 STEP shows the mounting holes 2.5 mm in. The V1.1 board measures 5 mm, matching BigTreeTech's published 150 x 90 hole spacing. Do not take hole positions from the V1.0 model.

## Use

```
measured/Octopus_Measured_Parts.scad      part = "all" | "pcb" | "display" | "gx16" | "tj" | "sj" | "rca" | "barrel" | "boot"
measured/stl/measured_<part>.stl          one STL per part
components/jack_3p5mm_stereo.scad         3.5 mm jack (measured), included by the file above
components/screw_8_32.scad                8-32 screw and captive-washer nut (measured hardware)
```

Frame for panel-mounted parts: local Z points out of the panel, the origin is on the panel's outer face, panel material occupies Z in [-wall, 0] with `wall = 4`, and local Y is up.
Frame for the PCB: board corner at the origin, board bottom at Z = 0, 160 mm along X and 100 mm along Y.

Open `measured/Octopus_Measured_Parts.scad` in OpenSCAD 2021.01 or later and press F5. The STLs were exported with OpenSCAD 2026 and the manifold backend.

## Licence

CC0 1.0: no rights reserved. See `LICENSE`.
