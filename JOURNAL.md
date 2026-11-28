# PiHoleGuard journal

This is the project journal for [Hack Club Fabricate](https://fabricate.hackclub.com). Each entry has a short title, a write-up of what I did and what was hard, images, and the hours I spent.

I'm leaving `Hours: ___` blank on most entries so I can fill them in myself. I don't want to guess. The planning session below is the one I already timed.

Images live in `journal/images/`. If an image is missing after a sync, I can also upload it in Fabricate.

# The idea: a small home-network ad blocker

I want PiHoleGuard to be a small ad blocker that blocks ads and trackers for every device on my home network. I'm building it because I hate constant ads. The plan is a Pi Zero 2 W running Pi-hole, plus a UPS HAT with a 1.3 inch screen and buttons so I can pause blocking without a browser. Today I worked out the power path, the main parts and a 120 x 35 mm layout.

![System block diagram](journal/images/system_block_diagram.png)

![Parts I chose, with the prices we actually have](journal/images/parts_choice_table.png)

![Board layout plan, 120 x 35 mm](journal/images/board_layout_plan.png)

Hours: 1.5

# Schematic and picking the parts

I drew the schematic in KiCad around the IP5306, so one chip handles charging, the 5 V boost and the power path. I added DW01A + FS8205A on the battery, an INA219 for voltage and current, and USB-C with 5.1 k CC resistors. I looked at a TP4056 plus a separate boost, and at the BQ chargers, but those were either two chips or tiny QFNs I didn't want to hand-solder.

![Bare board, top, after I placed the parts](journal/images/pcb_3d_top.png)

Hours: ___

# PCB layout, DRC and Gerbers

I laid out the 120 x 35 mm board in KiCad and ran DRC until it was clean: 0 errors and 0 unconnected pads. There are still silkscreen warnings where text sits near pads or the board edge, but those are cosmetic. I also tried to export EasyEDA Standard files, not Pro. The first imports failed, and I had to fix the JSON until it actually opened and rounded-tripped.

![Board isometric](journal/images/pcb_3d_iso.png)

![Board underside, including the silkscreen](journal/images/pcb_3d_bottom.png)

Hours: ___

# Assembled 3D renders

I made assembled 3D views of the HAT with the OLED, the battery and a Pi. The first isometric shot was taken from the short end of the board, so the landscape 128 x 64 screen looked like it was standing on its side. The Pi and battery also rendered with black faces, because a negative scale had flipped the mesh, and the Pi sat 1.6 mm too high. I fixed the models and re-rendered from the front.

![Assembled HAT, front isometric, landscape screen](journal/images/pcb_assembled_iso.png)

![HAT on a Pi Zero 2 W](journal/images/pcb_assembled_on_pi.png)

Hours: ___

# Cases, the window, and making the battery fit

I designed a laser-cut acrylic case and a 3D-printed one. The first screen window was too small and off-centre, so the picture looked tiny and got clipped. The 103450 battery also didn't fit: it hit the nylon posts in the acrylic case and the walls in the printed one. I grew both cases, recentred the window, and checked the fit in OpenSCAD. It clears now, but only by a few tenths of a millimetre.

![Acrylic case, screen visible](journal/images/acrylic_assembled.png)

![103450 LiPo in place in the acrylic case](journal/images/acrylic_battery_in_place.png)

![3D-printed case](journal/images/case_3dprint_assembly.png)

Hours: ___

# OLED panel software

I wrote a Python panel for the SH1106 that talks to Pi-hole's v6 API, with a v5 fallback. The module is mounted upside-down, pins at the front, so the software rotates the image 180 degrees and every screen is a normal landscape 128 x 64 menu. You can watch usage, pause blocking, toggle lists and shut the Pi down on low battery. I renamed the app, the service and the install paths to PiHoleGuard.

![All UI screens, landscape 128 x 64](journal/images/piholeguard_ui_screens.png)

Hours: ___

# Build docs, how it works, and cost

I wrote a build guide, a how-it-works page and a cost estimate, plus a short note with the battery clearance numbers. COST.md only uses prices we actually checked, like the Formulor sheet prices, and a rough total for one prototype. I didn't invent line-item chip prices, because they were never stored in the BOM. This is still a prototype: no board has been assembled yet.

![Top view of the finished acrylic case](journal/images/acrylic_top_view.png)

Hours: ___
