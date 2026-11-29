tabs_on = true;
layer = "all";
mode  = "3d";
t     = 3.0;
t_top = 3.0;
NF    = 8;
$fn   = 64;
wall = 8.5;  corner_r = 8.0;
cav  = [-4.0, -8.0, 124.5, 36.0];
out  = [cav[0]-wall, cav[1]-wall, cav[2]+wall, cav[3]+wall];
hole_in = 5.0;
corner_holes = [[out[0]+hole_in,out[1]+hole_in],[out[2]-hole_in,out[1]+hole_in],[out[0]+hole_in,out[3]-hole_in],[out[2]-hole_in,out[3]-hole_in]];
m3_clear = 3.3;  standoff_hole = 6.0;
z_pi_bot = 2*t;
z_hat_bot = z_pi_bot + 1.2 + 11.0;
z_hat_top = z_hat_bot + 1.6;
function hy(y) = 35 - y;
pi_holes  = [[3.5,3.5],[61.5,3.5],[3.5,26.5],[61.5,26.5]];
hat_posts = [[67.5,3.5],[67.5,31.5]];
nav = [[75.5,17.5],[75.5,9.0],[75.5,26.0],[65.5,17.5],[85.5,17.5]];
pwr = [55.5,10.5];  leds = [[68.0,8.8],[85.0,8.5]];
oled_mod = [35.4, 33.5];  oled_mod_c = [32.5, 17.25];
oled_glass = [34.5, 23.0];
oled_aa = [29.42, 14.70]; oled_c = [32.5, 15.2];
oled_view = [34.0, 18.8];
bat0 = [71.0, 0.4]; bat = [52.5, 34.5, 10.5];
bat_z0 = t + 1.0;
usb_y = hy(17.5);  sw_x = 105.0;  sd_y = hy(16.9);
module rr(x0,y0,x1,y1,r){ translate([x0+r,y0+r]) offset(r) square([x1-x0-2*r, y1-y0-2*r]); }
module outline() rr(out[0],out[1],out[2],out[3],corner_r);
module cavity()  difference(){ rr(cav[0],cav[1],cav[2],cav[3],2.0); for(p=corner_holes) translate(p) circle(r=boss_r); }
boss_r = 5.8;
function is_in(l, list) = len([for(x=list) if(x==l) 1]) > 0;
module frame_cut(l){
  difference(){
    outline();
    cavity();
    for(p=corner_holes) translate(p) circle(d=standoff_hole);
    if (is_in(l,["F6","F7","F8"])) translate([cav[2]-1, usb_y-6.75]) square([wall+2, 13.5]);
    if (is_in(l,["F6","F7"])) translate([sw_x-5, cav[3]-1]) square([10, wall+2]);
    if (is_in(l,["F5","F6","F7","F8"])) translate([sw_x-10, out[3]-6]) rr(0,0,20,8,1.5);
    if (l=="F2") translate([out[0]-1, sd_y-7]) square([wall+2, 14]);
    if (is_in(l,["F1","F2","F3"])) translate([out[0]-2, sd_y-10]) rr(0,0,8.5,20,1.5);
  }
  if (tabs_on && is_in(l,["F1","F2","F3"])) for(x=[[104,122]]) translate([x[0], cav[1]-0.5]) square([x[1]-x[0], (bat0[1]-0.4) - (cav[1]-0.5)]);
}
module slots(x0,y0,x1,y1,w=2.2,p=4.4){ for(x=[x0:p:x1-w]) translate([x,y0]) rr(0,0,w,y1-y0,w/2-0.01); }
module bottom_cut(){
  difference(){
    outline();
    for(p=corner_holes) translate(p) circle(d=m3_clear);
    for(p=concat(pi_holes,hat_posts)) translate([p[0],hy(p[1])]) circle(d=2.75);
    slots(10, 7, 56, 28);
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
    slots(-2, 9, 12, 28, 2.0, 4.0);
    slots(96, 8, 117, 27, 2.0, 4.0);
  }
}
module top_engrave(window=true){
  translate(oled_c) difference(){ rr(-oled_view[0]/2-2.3,-oled_view[1]/2-2.3,oled_view[0]/2+2.3,oled_view[1]/2+2.3,3.3); rr(-oled_view[0]/2-1.7,-oled_view[1]/2-1.7,oled_view[0]/2+1.7,oled_view[1]/2+1.7,2.7); }
  translate([36.0, -7.5]) text("PiHoleGuard", size=4.0, font="DejaVu Sans:style=Bold", halign="center", valign="center");
  translate([9.0, -7.5]) shield();
  translate([pwr[0], hy(pwr[1])-5.2]) text("PWR", size=1.8, font="DejaVu Sans:style=Bold", halign="center", valign="center");
  translate([75.5, hy(17.5)]) for(a=[0,90,180,270]) rotate(a) translate([7.6,0]) polygon([[0,1.2],[0,-1.2],[1.3,0]]);
  translate([leds[0][0], hy(leds[0][1])+3.4]) text("BLOCK", size=1.4, font="DejaVu Sans:style=Bold", halign="center", valign="center");
  translate([leds[1][0], hy(leds[1][1])+3.4]) text("CHG", size=1.4, font="DejaVu Sans:style=Bold", halign="center", valign="center");
  translate([cav[2]-4, usb_y]) rotate(90) text("USB-C", size=1.6, font="DejaVu Sans:style=Bold", halign="center", valign="center");
  translate([sw_x, cav[3]+3.2]) text("OFF  |  ON", size=1.6, font="DejaVu Sans:style=Bold", halign="center", valign="center");
  translate([106.5, -7.5]) text("UPS  1500 mAh", size=2.0, font="DejaVu Sans", halign="center", valign="center");
}
module shield(){ s=1.0; difference(){ polygon(s*[[0,3.6],[3.2,2.6],[3.0,-0.6],[0,-3.6],[-3.0,-0.6],[-3.2,2.6]]); polygon(s*[[0,2.6],[2.3,1.9],[2.1,-0.4],[0,-2.6],[-2.1,-0.4],[-2.3,1.9]]); } }
module bottom_engrave(){
  translate(bat0) difference(){ square([bat[0],bat[1]]); translate([0.5,0.5]) square([bat[0]-1,bat[1]-1]); }
  translate([98, 17.6]) text("103450 LiPo", size=3, font="DejaVu Sans", halign="center", valign="center");
  translate([38, 31.0]) mirror([1,0]) text("PiHoleGuard  v1.1", size=2.6, font="DejaVu Sans:style=Bold", halign="center", valign="center");
  translate([38, 26.8]) mirror([1,0]) text("by theodorismmmm", size=2.0, font="DejaVu Sans", halign="center", valign="center");
}
module layer2d(l, m){
  if (m=="cut") {
    if (l=="BOTTOM") bottom_cut(); else if (l=="TOP") top_cut(true); else if (l=="TOP_NOWINDOW") top_cut(false); else frame_cut(l);
  } else {
    if (l=="BOTTOM") bottom_engrave(); else if (l=="TOP") top_engrave(true); else if (l=="TOP_NOWINDOW") top_engrave(false);
  }
}
top_z1 = (NF+1)*t + t_top;
cap_len = top_z1 - (z_hat_top + 5.0) + 1.5;
module cap(d=6.2, fl=9.0){ cylinder(d=fl, h=1.2); cylinder(d=d, h=cap_len - 0.0); translate([0,0,cap_len-0.6]) cylinder(d1=d, d2=d-1.0, h=0.6); }
module caps(){ for(i=[0:4]) translate([i*11,0,0]) cap(); translate([55,0,0]) cap(d=4.4, fl=7.0); }
names = concat(["BOTTOM"], [for(i=[1:NF]) str("F",i)], ["TOP"]);
module plate(i, gap=0){
  l = names[i];
  col = (l=="TOP") ? [0.18,0.18,0.2,0.80] : [0.75,0.9,1.0,0.28];
  translate([0,0,i*(t+gap)]) {
    color(col) linear_extrude(l=="TOP"?t_top:t) layer2d(l,"cut");
    if (l=="TOP"||l=="BOTTOM") color([1,1,1,0.9]) translate([0,0,l=="TOP"?t_top-0.01:-0.02]) linear_extrude(0.05) layer2d(l,"engrave");
  }
}
hexd = 5.0/cos(30);
z_hat_under = z_hat_bot - 1.5;
j4  = [93.0, 0.0];
plug_y1 = 0.15;  plug_len = 3.5;
plug_ye = plug_y1 - plug_len;
wire_band = 2.5;
wire_z = bat_z0 + 5.0;
module bat_solid(d=0){
  if (d>0) hull() for(x=[0,1],y=[0,1],z=[0,1]) translate([bat0[0]+x*bat[0], bat0[1]+y*bat[1], bat_z0+z*bat[2]]) sphere(r=d, $fn=24);
  else translate([bat0[0]-d, bat0[1]-d, bat_z0-d]) cube([bat[0]+2*d, bat[1]+2*d, bat[2]+2*d]);
}
module plates_solid(){ for(i=[0:len(names)-1]) translate([0,0,i*t]) linear_extrude(names[i]=="TOP"?t_top:t) layer2d(names[i],"cut"); }
module brass_solid(){ for(p=corner_holes) translate([p[0],p[1],t]) cylinder(d=hexd, h=NF*t, $fn=6); }
module hatposts_solid(){ for(p=hat_posts) translate([p[0],hy(p[1]),t]) cylinder(d=hexd, h=z_hat_bot-t, $fn=6); }
module pi_solid(){
  translate([0,hy(30),z_pi_bot]) cube([65,30,1.2]);
  translate([-2.4,hy(19),z_pi_bot]) cube([10.4,8,1.0]);
  translate([8.5,hy(31.6),z_pi_bot]) cube([7.5,4,1.5]); translate([37,hy(31.4),z_pi_bot]) cube([21.5,3.8,1.4]);
  translate([7.1,hy(6),z_pi_bot+1.2]) cube([51,5,11]);
  for(p=pi_holes) { translate([p[0],hy(p[1]),t]) cylinder(d=hexd, h=z_pi_bot-t, $fn=6); translate([p[0],hy(p[1]),z_pi_bot+1.2]) cylinder(d=hexd, h=z_hat_bot-z_pi_bot-1.2, $fn=6); }
}
module hat_solid(){
  translate([0,0,z_hat_bot]) linear_extrude(1.6) rr(0,0,120,35,2.5);
  for(b=concat(nav,[pwr])) translate([b[0]-3,hy(b[1])-3,z_hat_under]) cube([6,6,1.5]);
  translate([90.05,0.15,z_hat_under]) cube([5.9,7.6,1.5]);
  translate([113.3,usb_y-4.5,z_hat_under]) cube([8.2,9,1.5]);
  translate([sw_x-4,hy(5.4)-2,z_hat_under]) cube([8,5,1.5]);
  translate([27,hy(16)-3.2,z_hat_bot-5.4]) cylinder(d=6.3,h=5.4);
}
module plug_solid(){ translate([j4[0]-3, plug_ye, z_hat_top+0.2]) cube([6, plug_len+0.01, 4.65]); }
module wires_solid(){
  translate([bat0[0]+0.3, cav[1]+0.5, wire_z-1.0]) cube([3.0, bat0[1]-cav[1]+0.0, 2.0]);
  translate([bat0[0]+0.3, plug_ye-wire_band, wire_z-1.0]) cube([j4[0]+1.5-(bat0[0]+0.3), wire_band, 2.0]);
  translate([j4[0]-1.5, plug_ye-wire_band, wire_z-1.0]) cube([3.0, wire_band, z_hat_top+3.2-(wire_z-1.0)]);
}
module oled_solid(){
  translate([oled_mod_c[0]-oled_mod[0]/2, oled_mod_c[1]-oled_mod[1]/2, z_hat_top+2.5]) cube([oled_mod[0],oled_mod[1],1.2]);
  translate([oled_mod_c[0]-oled_glass[0]/2, oled_mod_c[1]-oled_glass[1]/2, z_hat_top+3.7]) cube([oled_glass[0],oled_glass[1],1.6]);
}
module guts(dz=0, sel="all"){
  translate([0,0,dz]){
   if (sel!="high") {
    color("#1a7f3c") translate([0,hy(30),z_pi_bot]) cube([65,30,1.2]);
    color("#202020") translate([12,hy(28),z_pi_bot+1.2]) cube([14,12,1.2]);
    color("#333") translate([7.1,hy(6),z_pi_bot+1.2]) cube([51,5,11]);
   }
   if (sel!="low") { color("#0b3d1f") translate([0,0,z_hat_bot]) linear_extrude(1.6) rr(0,0,120,35,2.5);
   }
   if (sel!="high") {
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
    color("#c9a227") translate([90.05,0.15,z_hat_top]) cube([5.9,7.6,4.85]);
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
    for(p=corner_holes) color("#c9a227") translate([p[0],p[1],t]) cylinder(d=5.6, h=NF*t, $fn=6);
    for(p=corner_holes) for(z=[-0.01, top_z1-0.01]) color("#aaa") translate([p[0],p[1],z==-0.01?-1.6:z]) cylinder(d=5.5,h=1.6);
   }
  }
}
module guts_low(){ guts(0,"low"); }
module guts_high(){ guts(0,"high"); }
sec_y = 17.0;
fit_a = "battery"; fit_b = "plates"; fit_d = 0;
module fit_part(n, d=0){
  if (n=="battery") bat_solid(d); else if (n=="plates") plates_solid(); else if (n=="brass") brass_solid(); else if (n=="hatposts") hatposts_solid();
  else if (n=="pi") pi_solid(); else if (n=="hat") hat_solid(); else if (n=="plug") plug_solid(); else if (n=="wires") wires_solid(); else if (n=="oled") oled_solid();
}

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
module plate_range(a,b,dz=0){ for(i=[a:b]) translate([0,0,dz]) plate(i); }
if (mode=="fit") intersection(){ fit_part(fit_a, fit_d); fit_part(fit_b); }
else if (mode=="part") part_geom(part_name);
else if (mode=="battery") {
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
