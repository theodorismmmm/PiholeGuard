# PiHoleGuard

![Full assembly](journal/images/acrylic_assembled.png)

PiHoleGuard is a tool that blocks ads network-wide. It runs on a Raspberry Pi Zero 2 W and a 1500 mAh lithium battery, so it even works without a power connection.

I chose to make this because I'm on the internet a lot, and as a student I do a lot of research. Most sites have ads, and I don't want to pay to remove them or download sketchy tools, so I decided to make my own tool just for this. I once saw a TikTok about Pi-hole, software made for exactly this, and asked myself: can't I just build a full tool out of it? So I did, and this is where I am now.

## What it does

PiHoleGuard blocks ads across all my devices, like my laptop, iPad, phone and more. The screen will run my own Pi-hole based software, which I can control with the buttons. It shows stats like connected devices, ads and trackers blocked so far, settings, and more.

## How it works

It works using the Pi-hole software. Pi-hole blocks ads by acting as a DNS sinkhole on my network. It catches the domain name lookups from my devices and answers with a dead-end address (`0.0.0.0`) for known ad and tracking domains, so the ads never load. It also has a 1500 mAh battery, so it keeps working without a power connection.

## The PCB

![PCB top](journal/images/pcb_3d_top.png)
![PCB bottom](journal/images/pcb_3d_bottom.png)
![PCB v1.4 3D](journal/images/pcb_v1_4_3d.png)

I designed the board to stay small, but not too small, because the battery and other parts still need to fit. It has buttons that control the software UI and a power switch. It has its own battery, so it keeps working without a steady power connection. It sits on top of the Pi Zero 2 W as a HAT through the 40-pin header, and it's powered through a USB-C cable.

## Schematic

[Schematic PDF](schematic/PiHoleGuard_v1_schematic.pdf)

## Wiring diagram

## Power and battery

I wanted a battery so I can take it to other places, like a friend's house or work, and use it there. I also hate cable mess, and without a cable it looks clean.

## Case

![Top view](journal/images/acrylic_top_view.png)
![Screen close-up](journal/images/acrylic_screen_closeup.png)
![Battery in place](journal/images/acrylic_battery_in_place.png)

The acrylic case looks clean because it's transparent, and I don't like 3D-printed filament cases. It will be laser cut, so it's custom fitted to my board. It's held together with screws and is made of 10 layers.

## BOM

[BOM.csv](BOM.csv), total 106.34 EUR

## Files

- `pcb/` EasyEDA PCB, Gerbers, BOM and CPL for JLCPCB
- `case/` `pihole_case.scad`, `stl/pihole_case_bottom.stl`, `stl/pihole_case_lid.stl`, `stl/acrylic_case_button_caps.stl`, `previews/`, laser archive (`pihole_acrylic_case.scad`, `dxf/`, `svg/`, `sheets/`), `PiHoleGuard_full_assembly.step`
- `schematic/` schematic
- `journal/` images

## What's next

Next I will build the custom software.

## Credits

Thanks to Pi-hole for the software and Hack Club Fabricate for the support.
