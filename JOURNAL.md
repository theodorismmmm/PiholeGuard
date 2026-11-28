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
