// =====================================================================
//  PiHoleGuard - LASER-CUT ACRYLIC SANDWICH CASE
//  Raspberry Pi Zero 2 W + PiHoleGuard UPS HAT v1.1 + 103450 LiPo   (by theodorismmmm)
//  10 layers of 3 mm acrylic: clear bottom, 8 clear frames, smoked-grey top.
//  Coordinates: X = HAT x, Y = 35 - HAT y (Y=0 = front edge, OLED side)  [mm]
//  Export per layer:  openscad -D 'layer="F3"' -D 'mode="cut"' -o F3_cut.dxf ...
// =====================================================================
tabs_on = true;     // false = ignore the battery locating tabs (used by the fit check)
layer = "all";      // "BOTTOM" | "F1".."F8" | "TOP" | "TOP_NOWINDOW" | "all"
mode  = "3d";       // "cut" | "engrave" | "3d" | "exploded" | "caps" | "battery" | "fit"
t     = 3.0;        // acrylic thickness (BOTTOM + frames)
t_top = 3.0;        // smoked TOP sheet thickness (Formulor only sells the grey transparent XT in 3 mm; a 2 mm sheet would cut the screen recess from 4.9 to 3.9 mm)
NF    = 8;          // number of clear frame layers (8 x 3 = 24 mm inner height)
$fn   = 64;
/* ---------- outline ---------- */
wall = 8.5;  corner_r = 8.0;   // thick walls so the M3 standoffs sit fully in acrylic
// v1.2: cavity grown +2 mm right (103450 + PCM = 52.5 mm no longer touches the right wall) and +4 mm to the front
//       (JST-PH plug + wire bend must fit in front of the HAT edge, see docs/BUILD.md battery section)
cav  = [-4.0, -8.0, 124.5, 36.0];            // inner cavity x0,y0,x1,y1  (HAT is 0..120 x 0..35)
out  = [cav[0]-wall, cav[1]-wall, cav[2]+wall, cav[3]+wall];   // 146 x 61
hole_in = 5.0;                                // corner hole inset from outer edge
corner_holes = [[out[0]+hole_in,out[1]+hole_in],[out[2]-hole_in,out[1]+hole_in],[out[0]+hole_in,out[3]-hole_in],[out[2]-hole_in,out[3]-hole_in]];
m3_clear = 3.3;  standoff_hole = 6.0;         // frames: hole for M3 brass hex standoff 5 mm A/F
/* ---------- stack (z of each layer bottom: BOTTOM 0, F1 3 ... F8 24, TOP 27) ---------- */
z_pi_bot = 2*t;            // Pi on 3 mm nylon spacers on the bottom plate -> 6.0
z_hat_bot = z_pi_bot + 1.2 + 11.0;   // 18.2
z_hat_top = z_hat_bot + 1.6;         // 19.8
function hy(y) = 35 - y;
pi_holes  = [[3.5,3.5],[61.5,3.5],[3.5,26.5],[61.5,26.5]];
hat_posts = [[67.5,3.5],[67.5,31.5]];
nav = [[75.5,17.5],[75.5,9.0],[75.5,26.0],[65.5,17.5],[85.5,17.5]];  // OK UP DOWN BACK RIGHT
pwr = [55.5,10.5];  leds = [[68.0,8.8],[85.0,8.5]];
// 1.3in SH1106 module (Orient Display AOM12864A0-1.3 drawing): PCB 35.4 x 33.5, glass 34.5 x 23.0, viewing area 31.4 x 16.7, ACTIVE AREA 29.42 x 14.70.
// Pin row = KiCad J3 (y 32.5), module edge 2.0 mm in front of the pins (silkscreen/fab outline), module rotated 180 deg (pins at the FRONT, software rotate=2).
// Active-area centre is 14.7 mm from the PIN edge of the module -> Y = 0.5 + 14.7, centred on X = 32.5.
oled_mod = [35.4, 33.5];  oled_mod_c = [32.5, 17.25];     // module outline + centre (case coords)
oled_glass = [34.5, 23.0];                                  // glass, centred on the module
oled_aa = [29.42, 14.70]; oled_c = [32.5, 15.2];            // ACTIVE AREA centre = window centre
oled_view = [34.0, 18.8];                                   // window (v1.2: was 31.0 x 16.5 and 2 mm off-centre)
bat0 = [71.0, 0.4]; bat = [52.5, 34.5, 10.5];   // 50 mm pouch + 2.5 mm PCM on the LEFT end; x0 clears the HAT posts H5/H6
bat_z0 = t + 1.0;                  // battery sits on 1 mm foam tape on the bottom plate
usb_y = hy(17.5);  sw_x = 105.0;  sd_y = hy(16.9);
/* side openings: [layer list, side, centre, width] */
module rr(x0,y0,x1,y1,r){ translate([x0+r,y0+r]) offset(r) square([x1-x0-2*r, y1-y0-2*r]); }
module outline() rr(out[0],out[1],out[2],out[3],corner_r);
module cavity()  difference(){ rr(cav[0],cav[1],cav[2],cav[3],2.0); for(p=corner_holes) translate(p) circle(r=boss_r); }
boss_r = 5.8;   // material ring around each standoff (2.8 mm of acrylic round the 6 mm hole)
function is_in(l, list) = len([for(x=list) if(x==l) 1]) > 0;
module frame_cut(l){
  difference(){
    outline();
    cavity();
    for(p=corner_holes) translate(p) circle(d=standoff_hole);
    // USB-C (right wall): plug overmold 12.4 x 6.5 needs F6..F8 (z 18..27)
    if (is_in(l,["F6","F7","F8"])) translate([cav[2]-1, usb_y-6.75]) square([wall+2, 13.5]);
    // slide switch (back wall): through slot + finger pocket from the outside (wall 2 mm there)
    if (is_in(l,["F6","F7"])) translate([sw_x-5, cav[3]-1]) square([10, wall+2]);
    if (is_in(l,["F5","F6","F7","F8"])) translate([sw_x-10, out[3]-6]) rr(0,0,20,8,1.5);
    // micro-SD (left wall): card slot in F2, finger pocket F1..F3
    if (l=="F2") translate([out[0]-1, sd_y-7]) square([wall+2, 14]);
    if (is_in(l,["F1","F2","F3"])) translate([out[0]-2, sd_y-10]) rr(0,0,8.5,20,1.5);
  }
  // battery locating tabs on the front wall (F1..F3), right half only: the JST lead runs along the front wall at x 71..94
  if (tabs_on && is_in(l,["F1","F2","F3"])) for(x=[[104,122]]) translate([x[0], cav[1]-0.5]) square([x[1]-x[0], (bat0[1]-0.4) - (cav[1]-0.5)]);
}
module slots(x0,y0,x1,y1,w=2.2,p=4.4){ for(x=[x0:p:x1-w]) translate([x,y0]) rr(0,0,w,y1-y0,w/2-0.01); }
module bottom_cut(){
  difference(){
    outline();
    for(p=corner_holes) translate(p) circle(d=m3_clear);
    for(p=concat(pi_holes,hat_posts)) translate([p[0],hy(p[1])]) circle(d=2.75);
    slots(10, 7, 56, 28);                 // under the Pi (chimney with the top grill)
  }
}
module top_cut(window=true){
  difference(){
    outline();
    for(p=corner_holes) translate(p) circle(d=m3_clear);
    if (window) translate(oled_c) rr(-oled_view[0]/2,-oled_view[1]/2,oled_view[0]/2,oled_view[1]/2,1.5);
    for(b=nav) translate([b[0],hy(b[1])]) circle(d=6.8);
    translate([pwr[0],hy(pwr[1])]) circle(d=4.8);
    for(l=leds) translate([l[0],hy(l[1])]) circle(d=3.0);
    slots(-2, 9, 12, 28, 2.0, 4.0);       // vent grill left of the OLED
    slots(96, 8, 117, 27, 2.0, 4.0);      // vent grill over the IP5306 / power section
  }
}
module top_engrave(window=true){
  // bezel line around the screen, Pi-hole logo, labels, D-pad arrows
  translate(oled_c) difference(){ rr(-oled_view[0]/2-2.3,-oled_view[1]/2-2.3,oled_view[0]/2+2.3,oled_view[1]/2+2.3,3.3); rr(-oled_view[0]/2-1.7,-oled_view[1]/2-1.7,oled_view[0]/2+1.7,oled_view[1]/2+1.7,2.7); }
  translate([36.0, -7.5]) text("PiHoleGuard", size=4.0, font="DejaVu Sans:style=Bold", halign="center", valign="center");
  translate([9.0, -7.5]) shield();
  translate([pwr[0], hy(pwr[1])-5.2]) text("PWR", size=1.8, font="DejaVu Sans:style=Bold", halign="center", valign="center");
  translate([75.5, hy(17.5)]) for(a=[0,90,180,270]) rotate(a) translate([7.6,0]) polygon([[0,1.2],[0,-1.2],[1.3,0]]);   // D-pad arrows
  translate([leds[0][0], hy(leds[0][1])+3.4]) text("BLOCK", size=1.4, font="DejaVu Sans:style=Bold", halign="center", valign="center");
  translate([leds[1][0], hy(leds[1][1])+3.4]) text("CHG", size=1.4, font="DejaVu Sans:style=Bold", halign="center", valign="center");
  translate([cav[2]-4, usb_y]) rotate(90) text("USB-C", size=1.6, font="DejaVu Sans:style=Bold", halign="center", valign="center");
  translate([sw_x, cav[3]+3.2]) text("OFF  |  ON", size=1.6, font="DejaVu Sans:style=Bold", halign="center", valign="center");
  translate([106.5, -7.5]) text("UPS  1500 mAh", size=2.0, font="DejaVu Sans", halign="center", valign="center");
}
module shield(){ s=1.0; difference(){ polygon(s*[[0,3.6],[3.2,2.6],[3.0,-0.6],[0,-3.6],[-3.0,-0.6],[-3.2,2.6]]); polygon(s*[[0,2.6],[2.3,1.9],[2.1,-0.4],[0,-2.6],[-2.1,-0.4],[-2.3,1.9]]); } }
module bottom_engrave(){
  // (rubber-foot marks removed: they collided with the battery outline - stick 4 bumpons in the corners by eye)
  translate(bat0) difference(){ square([bat[0],bat[1]]); translate([0.5,0.5]) square([bat[0]-1,bat[1]-1]); }   // battery position (foam tape)
  translate([98, 17.6]) text("103450 LiPo", size=3, font="DejaVu Sans", halign="center", valign="center");
  translate([38, 31.0]) mirror([1,0]) text("PiHoleGuard  v1.1", size=2.6, font="DejaVu Sans:style=Bold", halign="center", valign="center");
  translate([38, 26.8]) mirror([1,0]) text("by theodorismmmm", size=2.0, font="DejaVu Sans", halign="center", valign="center");
}
/* ---------- 2D dispatcher ---------- */
module layer2d(l, m){
  if (m=="cut") {
    if (l=="BOTTOM") bottom_cut(); else if (l=="TOP") top_cut(true); else if (l=="TOP_NOWINDOW") top_cut(false); else frame_cut(l);
  } else {
    if (l=="BOTTOM") bottom_engrave(); else if (l=="TOP") top_engrave(true); else if (l=="TOP_NOWINDOW") top_engrave(false);
  }
}
/* ---------- button caps (3D print, PETG/PLA, flange down) ---------- */
top_z1 = (NF+1)*t + t_top;                      // top surface of the case (30.0)
cap_len = top_z1 - (z_hat_top + 5.0) + 1.5;   // switch top -> 1.5 mm proud of the top plate
module cap(d=6.2, fl=9.0){ cylinder(d=fl, h=1.2); cylinder(d=d, h=cap_len - 0.0); translate([0,0,cap_len-0.6]) cylinder(d1=d, d2=d-1.0, h=0.6); }
module caps(){ for(i=[0:4]) translate([i*11,0,0]) cap(); translate([55,0,0]) cap(d=4.4, fl=7.0); }
/* ---------- 3D model ---------- */
names = concat(["BOTTOM"], [for(i=[1:NF]) str("F",i)], ["TOP"]);
module plate(i, gap=0){
  l = names[i];
  col = (l=="TOP") ? [0.18,0.18,0.2,0.80] : [0.75,0.9,1.0,0.28];
  translate([0,0,i*(t+gap)]) {
    color(col) linear_extrude(l=="TOP"?t_top:t) layer2d(l,"cut");
    if (l=="TOP"||l=="BOTTOM") color([1,1,1,0.9]) translate([0,0,l=="TOP"?t_top-0.01:-0.02]) linear_extrude(0.05) layer2d(l,"engrave");
  }
}
/* ---------- real-geometry solids shared by the 3D model, the renders and the fit check ---------- */
hexd = 5.0/cos(30);                       // circumscribed diameter of a 5 mm A/F hex standoff (5.77)
z_hat_under = z_hat_bot - 1.5;            // lowest point of the THT pins under the HAT
j4  = [93.0, 0.0];                        // JST-PH S2B-PH-K (KiCad 92,28.6; STEP bbox 5.9 x 7.6 x 4.85): x 90.05..95.95, y 0.15..7.75, mouth faces the FRONT
plug_y1 = 0.15;  plug_len = 3.5;          // PHR-2 plug: 6.0 wide, 4.65 high, 3.5 mm sticking out of the receptacle mouth
plug_ye = plug_y1 - plug_len;             // -3.35
wire_band = 2.5;                          // wire bend room behind the plug
wire_z = bat_z0 + 5.0;                    // battery mid-height, lead runs along the front wall
module bat_solid(d=0){                    // d>0 grows (rounded), d<0 shrinks
  if (d>0) hull() for(x=[0,1],y=[0,1],z=[0,1]) translate([bat0[0]+x*bat[0], bat0[1]+y*bat[1], bat_z0+z*bat[2]]) sphere(r=d, $fn=24);   // exact Minkowski sum with a ball (crude 20-gon)
  else translate([bat0[0]-d, bat0[1]-d, bat_z0-d]) cube([bat[0]+2*d, bat[1]+2*d, bat[2]+2*d]);
}
module plates_solid(){ for(i=[0:len(names)-1]) translate([0,0,i*t]) linear_extrude(names[i]=="TOP"?t_top:t) layer2d(names[i],"cut"); }
module brass_solid(){ for(p=corner_holes) translate([p[0],p[1],t]) cylinder(d=hexd, h=NF*t, $fn=6); }
module hatposts_solid(){ for(p=hat_posts) translate([p[0],hy(p[1]),t]) cylinder(d=hexd, h=z_hat_bot-t, $fn=6); }       // M2.5 hex posts bottom plate -> HAT
module pi_solid(){
  translate([0,hy(30),z_pi_bot]) cube([65,30,1.2]);                                                                  // Pi Zero 2 W
  translate([-2.4,hy(19),z_pi_bot]) cube([10.4,8,1.0]);                                                              // micro-SD
  translate([8.5,hy(31.6),z_pi_bot]) cube([7.5,4,1.5]); translate([37,hy(31.4),z_pi_bot]) cube([21.5,3.8,1.4]);      // HDMI, USB (overhang 1.6)
  translate([7.1,hy(6),z_pi_bot+1.2]) cube([51,5,11]);                                                               // GPIO header + HAT socket
  for(p=pi_holes) { translate([p[0],hy(p[1]),t]) cylinder(d=hexd, h=z_pi_bot-t, $fn=6); translate([p[0],hy(p[1]),z_pi_bot+1.2]) cylinder(d=hexd, h=z_hat_bot-z_pi_bot-1.2, $fn=6); }
}
module hat_solid(){
  translate([0,0,z_hat_bot]) linear_extrude(1.6) rr(0,0,120,35,2.5);
  for(b=concat(nav,[pwr])) translate([b[0]-3,hy(b[1])-3,z_hat_under]) cube([6,6,1.5]);                               // tact-switch pins
  translate([90.05,0.15,z_hat_under]) cube([5.9,7.6,1.5]);                                                          // J4 body / pins
  translate([113.3,usb_y-4.5,z_hat_under]) cube([8.2,9,1.5]);                                                        // USB-C shell pins
  translate([sw_x-4,hy(5.4)-2,z_hat_under]) cube([8,5,1.5]);                                                         // slide switch
  translate([27,hy(16)-3.2,z_hat_bot-5.4]) cylinder(d=6.3,h=5.4);                                                    // C6 (under HAT, Pi side)
}
module plug_solid(){ translate([j4[0]-3, plug_ye, z_hat_top+0.2]) cube([6, plug_len+0.01, 4.65]); }
module wires_solid(){   // lead leaves the PCM front corner, runs along the front wall, rises behind the plug
  translate([bat0[0]+0.3, cav[1]+0.5, wire_z-1.0]) cube([3.0, bat0[1]-cav[1]+0.0, 2.0]);                              // PCM corner -> wall strip
  translate([bat0[0]+0.3, plug_ye-wire_band, wire_z-1.0]) cube([j4[0]+1.5-(bat0[0]+0.3), wire_band, 2.0]);          // along the front
  translate([j4[0]-1.5, plug_ye-wire_band, wire_z-1.0]) cube([3.0, wire_band, z_hat_top+3.2-(wire_z-1.0)]);          // up to the plug
}
module oled_solid(){
  translate([oled_mod_c[0]-oled_mod[0]/2, oled_mod_c[1]-oled_mod[1]/2, z_hat_top+2.5]) cube([oled_mod[0],oled_mod[1],1.2]);        // PCB
  translate([oled_mod_c[0]-oled_glass[0]/2, oled_mod_c[1]-oled_glass[1]/2, z_hat_top+3.7]) cube([oled_glass[0],oled_glass[1],1.6]); // glass
}
module guts(dz=0, sel="all"){
  translate([0,0,dz]){
   if (sel!="high") {
    color("#1a7f3c") translate([0,hy(30),z_pi_bot]) cube([65,30,1.2]);                       // Pi Zero 2 W
    color("#202020") translate([12,hy(28),z_pi_bot+1.2]) cube([14,12,1.2]);
    color("#333") translate([7.1,hy(6),z_pi_bot+1.2]) cube([51,5,11]);                        // header + socket
   }
   if (sel!="low") { color("#0b3d1f") translate([0,0,z_hat_bot]) linear_extrude(1.6) rr(0,0,120,35,2.5);       // HAT
   }
   if (sel!="high") {
    // battery: 50 mm pouch + 2.5 mm PCM (left), foam tape under it, JST lead along the front wall to J4
    color("#9aa3ad") translate([bat0[0]+2.5,bat0[1],bat_z0]) cube([bat[0]-2.5,bat[1],bat[2]]);
    color("#1f8f3a") translate([bat0[0],bat0[1],bat_z0+0.8]) cube([2.5,bat[1],bat[2]-1.6]);
    color("#e8e8e8") translate([bat0[0]+4,bat0[1]+4,bat_z0+bat[2]-0.04]) cube([bat[0]-8,bat[1]-8,0.05]);
    color("#e33") translate([bat0[0]+0.3, plug_ye-wire_band+0.2, wire_z]) cube([j4[0]-0.3-bat0[0]-0.3, 1.0, 1.0]);
    color("#222") translate([bat0[0]+0.3, plug_ye-wire_band+1.3, wire_z]) cube([j4[0]-0.3-bat0[0]-0.3, 1.0, 1.0]);
    color("#e33") translate([bat0[0]+0.3, cav[1]+0.7, wire_z]) cube([1.2, bat0[1]-cav[1]-0.7, 1.0]);
    color("#e33") translate([j4[0]-1.4, plug_ye-wire_band+0.2, wire_z]) cube([1.2, 1.0, z_hat_top+3.2-wire_z]);
    color("#222") translate([j4[0]+0.2, plug_ye-wire_band+1.3, wire_z]) cube([1.2, 1.0, z_hat_top+3.2-wire_z]);
   }
   if (sel!="low") {
    color("#f4f4f0") plug_solid();
    color("#c9a227") translate([90.05,0.15,z_hat_top]) cube([5.9,7.6,4.85]);               // J4 housing
    // OLED module on its header (real outline) with glass, black border and active area
    color("#10307a") translate([oled_mod_c[0]-oled_mod[0]/2, oled_mod_c[1]-oled_mod[1]/2, z_hat_top+2.5]) cube([oled_mod[0],oled_mod[1],1.2]);
    color("#050505") translate([oled_mod_c[0]-oled_glass[0]/2, oled_mod_c[1]-oled_glass[1]/2, z_hat_top+3.7]) cube([oled_glass[0],oled_glass[1],1.6]);
    color("#000") translate([oled_c[0]-15.7, oled_c[1]-8.35, z_hat_top+5.30]) cube([31.4,16.7,0.03]);
    color("#3af") translate([oled_c[0]-oled_aa[0]/2, oled_c[1]-oled_aa[1]/2, z_hat_top+5.32]) cube([oled_aa[0],oled_aa[1],0.03]);
    for(b=nav) color("#ddd") translate([b[0],hy(b[1]),z_hat_top+5.0]) cap();
    color("#e33") translate([pwr[0],hy(pwr[1]),z_hat_top+5.0]) cap(d=4.4, fl=7.0);
    for(b=concat(nav,[pwr])) color("#222") translate([b[0]-3,hy(b[1])-3,z_hat_top]) cube([6,6,3.5]);
    color("#ccc") translate([113.3, usb_y-4.5, z_hat_top]) cube([8.2,9,3.26]);
   }
   if (sel!="high") {
    color("#c9a227") hatposts_solid();
   }
   if (sel!="low") {
   }
   if (sel!="high") {
    for(p=corner_holes) color("#c9a227") translate([p[0],p[1],t]) cylinder(d=5.6, h=NF*t, $fn=6);   // brass standoffs
    for(p=corner_holes) for(z=[-0.01, top_z1-0.01]) color("#aaa") translate([p[0],p[1],z==-0.01?-1.6:z]) cylinder(d=5.5,h=1.6);
   }
  }
}
module guts_low(){ guts(0,"low"); }
module guts_high(){ guts(0,"high"); }
sec_y = 17.0;
/* ---------- fit check: openscad -D mode=\"fit\" -D fit_a=\"battery\" -D fit_b=\"plates\" -D fit_d=0.3 : empty output = no overlap ---------- */
fit_a = "battery"; fit_b = "plates"; fit_d = 0;
module fit_part(n, d=0){
  if (n=="battery") bat_solid(d); else if (n=="plates") plates_solid(); else if (n=="brass") brass_solid(); else if (n=="hatposts") hatposts_solid();
  else if (n=="pi") pi_solid(); else if (n=="hat") hat_solid(); else if (n=="plug") plug_solid(); else if (n=="wires") wires_solid(); else if (n=="oled") oled_solid();
}

/* ---------- per-part export for the docs renderer (tools/render3d): openscad -D mode=\"part\" -D part_name=\"battery\" -o battery.stl ---------- */
part_name = "plate"; part_i = 0;
module part_geom(n){
  if (n=="plate") translate([0,0,part_i*t+0.01]) linear_extrude((names[part_i]=="TOP"?t_top:t)-0.02) layer2d(names[part_i],"cut");
  else if (n=="eng_top") translate([0,0,top_z1-0.15]) linear_extrude(0.2) layer2d("TOP","engrave");
  else if (n=="eng_bottom") translate([0,0,-0.05]) linear_extrude(0.2) layer2d("BOTTOM","engrave");
  else if (n=="brass") for(p=corner_holes) translate([p[0],p[1],t+0.02]) cylinder(d=5.6, h=NF*t-0.04, $fn=6);
  else if (n=="screws") for(p=corner_holes) for(z=[-1.6, top_z1]) translate([p[0],p[1],z]) cylinder(d=5.5,h=1.6);
  else if (n=="nylon") { for(p=hat_posts) translate([p[0],hy(p[1]),t]) cylinder(d=5.0, h=z_hat_bot-t, $fn=6);
                          for(p=pi_holes) { translate([p[0],hy(p[1]),t]) cylinder(d=5.0, h=z_pi_bot-t, $fn=6); translate([p[0],hy(p[1]),z_pi_bot+1.2]) cylinder(d=5.0, h=z_hat_bot-z_pi_bot-1.2, $fn=6); } }
  else if (n=="pi_board") translate([0,hy(30),z_pi_bot]) cube([65,30,1.2]);
  else if (n=="pi_parts") { translate([12,hy(28),z_pi_bot+1.2]) cube([14,12,1.2]); translate([-2.4,hy(19),z_pi_bot]) cube([10.4,8,1.0]);
                            translate([8.5,hy(31.6),z_pi_bot]) cube([7.5,4,1.5]); translate([37,hy(31.4),z_pi_bot]) cube([21.5,3.8,1.4]); }
  else if (n=="pi_header") translate([7.1,hy(6),z_pi_bot+1.2]) cube([51,5,11]);
  else if (n=="hat_board") translate([0,0,z_hat_bot]) linear_extrude(1.6) rr(0,0,120,35,2.5);
  else if (n=="hat_parts") { for(b=concat(nav,[pwr])) translate([b[0]-3,hy(b[1])-3,z_hat_top]) cube([6,6,3.5]); translate([sw_x-4,hy(5.4)-2,z_hat_top]) cube([8,4,3]); }
  else if (n=="usb") translate([113.3, usb_y-4.5, z_hat_top]) cube([8.2,9,3.26]);
  else if (n=="j4") translate([90.05,0.15,z_hat_top]) cube([5.9,7.6,4.85]);
  else if (n=="plug") plug_solid();
  else if (n=="cap_white") { for(b=nav) translate([b[0],hy(b[1]),z_hat_top+5.0]) cap(); }
  else if (n=="cap_red") translate([pwr[0],hy(pwr[1]),z_hat_top+5.0]) cap(d=4.4, fl=7.0);
  else if (n=="oled_pcb") translate([oled_mod_c[0]-oled_mod[0]/2, oled_mod_c[1]-oled_mod[1]/2, z_hat_top+2.5]) cube([oled_mod[0],oled_mod[1],1.2]);
  else if (n=="oled_glass") translate([oled_mod_c[0]-oled_glass[0]/2, oled_mod_c[1]-oled_glass[1]/2, z_hat_top+3.7]) cube([oled_glass[0],oled_glass[1],1.6]);
  else if (n=="oled_va") translate([oled_c[0]-15.7, oled_c[1]-8.35, z_hat_top+5.3]) cube([31.4,16.7,0.03]);
  else if (n=="oled_aa") translate([oled_c[0]-oled_aa[0]/2, oled_c[1]-oled_aa[1]/2, z_hat_top+5.33]) cube([oled_aa[0],oled_aa[1],0.02]);
  else if (n=="bat_pouch") translate([bat0[0]+2.5,bat0[1],bat_z0]) cube([bat[0]-2.5,bat[1],bat[2]]);
  else if (n=="bat_pcm") translate([bat0[0],bat0[1],bat_z0+0.8]) cube([2.5,bat[1],bat[2]-1.6]);
  else if (n=="bat_label") translate([bat0[0]+4,bat0[1]+4,bat_z0+bat[2]-0.02]) cube([bat[0]-8,bat[1]-8,0.05]);
  else if (n=="foam") translate([bat0[0]+0.5,bat0[1]+0.5,t]) cube([bat[0]-1,bat[1]-1,1.0]);
  else if (n=="wire_red") { translate([bat0[0]+0.3, plug_ye-wire_band+0.2, wire_z]) cube([j4[0]-0.3-bat0[0]-0.3, 1.0, 1.0]);
                            translate([bat0[0]+0.3, cav[1]+0.7, wire_z]) cube([1.2, bat0[1]-cav[1]-0.7+0.5, 1.0]);
                            translate([j4[0]-1.4, plug_ye-wire_band+0.2, wire_z]) cube([1.2, 1.0, z_hat_top+3.2-wire_z]); }
  else if (n=="wire_black") { translate([bat0[0]+1.7, plug_ye-wire_band+1.3, wire_z]) cube([j4[0]-0.3-bat0[0]-1.7, 1.0, 1.0]);
                            translate([bat0[0]+1.7, cav[1]+0.7, wire_z]) cube([1.2, bat0[1]-cav[1]-0.7+0.5, 1.0]);
                            translate([j4[0]+0.2, plug_ye-wire_band+1.3, wire_z]) cube([1.2, 1.0, z_hat_top+3.2-wire_z]); }
}
/* ---------- sectional / exploded views for the docs ---------- */
module plate_range(a,b,dz=0){ for(i=[a:b]) translate([0,0,dz]) plate(i); }
if (mode=="fit") intersection(){ fit_part(fit_a, fit_d); fit_part(fit_b); }
else if (mode=="part") part_geom(part_name);
else if (mode=="battery") {          // battery bay: bottom + F1..F5 in place, everything above the battery lifted away
  plate_range(0,6,0);
  color("#c9a227") hatposts_solid();
  guts_low();
  translate([0,0,42]) { guts_high(); plate_range(7,9,0); }
}
else if (mode=="section") difference(){ union(){ guts(); for(i=[0:len(names)-1]) plate(i); } translate([-60,-60,-10]) cube([400,60+sec_y,80]); }
else
if (mode=="cut" || mode=="engrave") layer2d(layer, mode);
else if (mode=="caps") caps();
else if (mode=="exploded") { for(i=[0:len(names)-1]) plate(i, 9); guts(9*1.5); }
else { guts(); for(i=[0:len(names)-1]) plate(i); }
