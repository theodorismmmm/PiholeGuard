---
title: "PiHoleGuard"
github: "https://github.com/theodorismmmm/PiholeGuard"
description: "PiHoleGuard is a small ad blocker that blocks ads and trackers for every device on my home network: phones, laptops, TVs, all of them. Im building it so i can get rid of these ads in my daily life and browse peacefully. \n"
created_at: "2026-11-28"
total_time: "14h 54m"
---

# November 28, 2026: Planning

![](https://fabricate.hackclub-assets.com/ea8faef7880505653132fcf7842dfe3dd1df4c3468f17e34b33c8a63642a1550/image-png/IMG_1587.

I want PiHoleGuard to be a small ad blocker that blocks ads and trackers for every device on my home network. I'm building it because I hate constant ads. The plan is a Pi Zero 2 W running Pi-hole, plus a UPS HAT with a 1.3 inch screen and buttons so I can pause blocking without a browser. Today I worked out the power path, the main parts and a 120 x 35 mm layout.

Raspberry Pi Zero 2 W (with 40-pin header)
1.3" OLED, SH1106, I2C, 4-pin
103450 LiPo, 2000 mAh, JST-PH 2.0
microSD card, 16 GB+
IP5306
DW01A
FS8205A
INA219
AO3401A
Slide switch
USB-C port
JST-PH battery plug
2×20 female header
6× tactile buttons, 6×6 mm
Green LED, 3 mm
Red LED, 3 mm
1 µH inductor
20 mΩ resistor
220 µF capacitor
10 µF, 22 µF and 100 nF capacitors
5.1k, 100k, 180k, 10k, 330 Ω, 1k and 100 Ω resistors
Clear acrylic, 3 mm
Smoked grey acrylic, 3 mm
M3 brass standoffs
M2.5 screws

**Total time spent: 3h**

# November 28, 2026: Placed selected Parts

I placed my chosen parts and aligned them
First i reviewed the size and chose 120x35 mm with 2 layers.
It fits on top of the Pi zero 2 W as a HAT.
On the right side ive added the IP5306 (U1) charger and boost chip, inductor L1, USB-C (J2, power only), and battery protection DW01A + FS8205A (U3/Q2). They sit together so the high-current paths stay short.
My battery connecter sits at the board edge, near the protection chips so the battery wires are short and easy to plug in.
C4, C5 and C12 on the 5 V output, right at U1. C7 sits next to the INA219 for its 3.3 V supply. Close caps mean less noise.
On the bottom sitsC6 and C9 went underneath because there wasn't enough room on top.
The rest like the I2C (INA219 for battery measuring), buttons and LEDs sit away from the power section, closer to where you can reach and see them.
The hardest part was fitting all the power parts into a tight space without blocking the wiring.

![](https://fabricate.hackclub-assets.com/f6114665d7f494870aece000da76071859611065d1b909f27f6ed2d6fed4be77/image-png/image.png)
![](https://fabricate.hackclub-assets.com/5c25c6282442e7f4f2bdfb5b382c898e1d41cb906102bbe6f94a4f8fd6ca1033/image-png/image%202.png)

**Total time spent: 3h 24m**

# November 29, 2026: Routed all the Power connections

This was the hardest part since the start of the project. At first i had many errors.
The hardest part was managing the wires. I used some Vias too.
Later today im going to attempt the rest of the wiring (33 signal wires)

![](https://fabricate.hackclub-assets.com/e4d27d619d436c1185e59b6de778d5c4e07f73f3ad0bf22a5b8644dd69d38163/image-jpeg/IMG_0369.jpeg)
wires).

**Total time spent: 2h**

# November 29, 2026: Completely wired the full PCB 

I routed the rest of the PCB. It wasn’t that challanging. I’m now doing some checks to see if everything actually fits and would work. Next im going to setup the repo by creating the BOM etc. 

![](https://fabricate.hackclub-assets.com/309de43eb38347525d25c95fb1d4120e9ac0eeb0396223f43392f66a547ff03e/image-jpeg/IMG_0370.jpeg)

**Total time spent: 2h**

# November 29, 2026: Created BOM

This part took ages. I’ve searched for every part. The pcb will be from JLCPCB and the parts from LCSC berry base and more. This part was a little time taking but i dont regret it .

![](https://fabricate.hackclub-assets.com/7a0e8136c88ba0618aa77c3d43a7321c587f29ad90fb38a364f728b71e780cce/image-png/IMG_0372.png)
![](https://fabricate.hackclub-assets.com/a392e38109e148f4842209612a448f78cb7a3722a9d84f01a0ee8611b1ba66b2/image-png/IMG_0373.png)

**Total time spent: 1h 30m**

# November 29, 2026: Designed the case

I completely forgot about the case. I just hopped on blender. I decided for an acrylic layered case. It looks very good. This part was easyier than any other part.
![](https://fabricate.hackclub-assets.com/210a78c3b08473a46c5269075b93b8e3c03fa9857b6b57bd94b43159ec1d54b2/image-png/image%204.png)

**Total time spent: 1h**

# November 29, 2026: Design ready

Ive took many screenshots of the 3d case with the screen and all. I made a little fake ui as an overlay so it looks good. I will make my own software soon but this takes a little. So good progress today. I also exported all the files and made the repo ready. In the picture you will see the full product with the case fully assembled. And i also forgot to tell, ive replaced the 2000mAh to 1500mAh due to now 2000 being available in Germany.

![](https://fabricate.hackclub-assets.com/291f106aa82b91bc40aa2432f8a3ff98057ca1d887e3c17290de6cedf1ad2f0c/image-png/acrylic_assembled.png)

**Total time spent: 2h**
