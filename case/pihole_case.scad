part = "assembly";
$fn = 64;
tol = 0.25;
wall_t = 2.4;
floor_t = 2.0;
lid_t = 2.8;
lip_h = 2.0;
lip_t = 1.2;
corner_r = 8.0;
cav = [-4.0, -8.0, 124.5, 36.0];
out = [-12.5, -16.5, 133.0, 44.5];
hole_in = 5.0;
corner_holes = [
  [out[0]+hole_in, out[1]+hole_in],
  [out[2]-hole_in, out[1]+hole_in],
  [out[0]+hole_in, out[3]-hole_in],
  [out[2]-hole_in, out[3]-hole_in]
];
function hy(y) = 35 - y;
pi_holes = [[3.5,3.5],[61.5,3.5],[3.5,26.5],[61.5,26.5]];
hat_posts = [[67.5,3.5],[67.5,31.5]];
nav = [[75.5,17.5],[75.5,9.0],[75.5,26.0],[65.5,17.5],[85.5,17.5]];
pwr = [55.5,10.5];
leds = [[68.0,8.8],[85.0,8.5]];
oled_mod = [35.4, 33.5];
oled_mod_c = [32.5, 17.25];
oled_glass = [34.5, 23.0];
oled_aa = [29.42, 14.70];
oled_c = [32.5, 15.2];
oled_view = [34.0, 18.8];
bat0 = [71.0, 0.4];
bat = [52.5, 34.5, 10.5];
usb_y = hy(17.5);
sw_x = 105.0;
sd_y = hy(16.9);
z_pi_bot = floor_t + 3.0;
z_hat_bot = z_pi_bot + 1.2 + 11.0;
z_hat_top = z_hat_bot + 1.6;
z_lid0 = z_hat_top + 5.4;
z_top = z_lid0 + lid_t;
boss_h = z_lid0 - floor_t;
m25_clear = 2.75;
m25_pilot = 2.15;
m25_head = 5.2;
m25_head_h = 1.8;
snap_w = 8.0;
snap_t = 1.4;
snap_over = 0.55;
snap_z = z_lid0 - 1.1;
module rr(x0,y0,x1,y1,r){
  translate([x0+r,y0+r]) offset(r) square([x1-x0-2*r, y1-y0-2*r]);
}
module outline(r=corner_r){
  rr(out[0],out[1],out[2],out[3],r);
}
module inner_outline(inset=wall_t, r=corner_r-1.2){
  rr(out[0]+inset, out[1]+inset, out[2]-inset, out[3]-inset, max(r,0.8));
}
module slots(x0,y0,x1,y1,w=2.2,p=4.4){
  for(x=[x0:p:x1-w]) translate([x,y0]) rr(0,0,w,y1-y0,w/2-0.01);
}
module shield(){
  s=1.0;
  difference(){
    polygon(s*[[0,3.6],[3.2,2.6],[3.0,-0.6],[0,-3.6],[-3.0,-0.6],[-3.2,2.6]]);
    polygon(s*[[0,2.6],[2.3,1.9],[2.1,-0.4],[0,-2.6],[-2.1,-0.4],[-2.3,1.9]]);
  }
}
module port_usbc(){
  usb_face = 121.0;
  translate([usb_face, usb_y-6.0, z_hat_top-1.0])
    cube([out[2]-usb_face+0.3, 12.0, 5.2]);
}
module port_switch(){
  translate([sw_x-7.0, 34.5, z_hat_top-0.6])
    cube([14.0, out[3]-34.5+0.3, 4.2]);
}
module port_pi_left(){
  translate([out[0]-0.2, sd_y-9.0, z_pi_bot-0.6])
    cube([-2.0-(out[0]-0.2), 18.0, 9.0]);
  translate([out[0]-0.2, hy(31.6)-1.5, z_pi_bot-0.4])
    cube([-1.0-(out[0]-0.2), 16.0, 5.2]);
}
module vent_floor(){
  slots(10, 7, 56, 28, 2.4, 4.6);
}
module bat_pocket(){
  translate([bat0[0]-0.6, bat0[1]-0.6, floor_t])
    cube([bat[0]+1.2, bat[1]+1.2, 1.2]);
}
module bat_rails(){
  translate([bat0[0]-0.8, bat0[1]-0.8, floor_t-0.2])
    difference(){
      cube([bat[0]+1.6, bat[1]+1.6, 3.4]);
      translate([1.0,1.0,-0.1]) cube([bat[0]-0.4, bat[1]-0.4, 3.7]);
      translate([-0.2, bat[1]*0.28, 1.2]) cube([2.4, bat[1]*0.44, 2.5]);
    }
}
module floor_boss(xy, h=3.0){
  translate([xy[0], xy[1], floor_t-0.2])
    difference(){
      cylinder(d=7.0, h=h+0.2);
      translate([0,0,-0.1]) cylinder(d=m25_clear, h=h+0.4);
    }
}
module corner_boss(p){
  translate([p[0], p[1], floor_t-0.2])
    difference(){
      cylinder(d=8.0, h=boss_h+0.2);
      translate([0,0,-0.1]) cylinder(d=m25_pilot, h=boss_h+0.4);
      translate([0,0,boss_h-1.0]) cylinder(d1=m25_pilot, d2=m25_pilot+0.6, h=1.3);
    }
}
module snap_hook(side){
  y = (side>0) ? out[3]-wall_t : out[1]+wall_t;
  xs = [out[0]+28, out[2]-28];
  for(x=xs){
    translate([x-snap_w/2, (side>0)? y-snap_t+0.3 : y-0.3, snap_z-1.6]){
      cube([snap_w, snap_t+0.3, 2.8]);
      translate([0, (side>0)? -snap_over : snap_t+0.3, 1.5])
        cube([snap_w, snap_over+0.05, 1.0]);
    }
  }
}
module snap_recess(side){
  y = (side>0) ? out[3]-wall_t-tol : out[1]+wall_t+tol;
  xs = [out[0]+28, out[2]-28];
  for(x=xs){
    translate([x-snap_w/2-0.3, (side>0)? y-0.2 : y-snap_over-0.1, -1.3])
      cube([snap_w+0.6, snap_over+0.5, 1.4]);
  }
}
module bottom_shell(){
  difference(){
    union(){
      difference(){
        linear_extrude(z_lid0) outline();
        translate([0,0,floor_t]) linear_extrude(z_lid0) inner_outline();
      }
      for(p=concat(pi_holes, hat_posts))
        floor_boss([p[0], hy(p[1])], 3.0);
      for(p=corner_holes) corner_boss(p);
      bat_rails();
      snap_hook(1);
      snap_hook(-1);
    }
    translate([0,0,z_lid0-lip_h])
      linear_extrude(lip_h+0.1)
        difference(){
          inner_outline(wall_t-lip_t-tol, corner_r-1.6);
          inner_outline(wall_t+0.05, corner_r-1.2);
        }
    port_usbc();
    port_switch();
    port_pi_left();
    translate([0,0,-0.1]) linear_extrude(floor_t+0.2) vent_floor();
    bat_pocket();
    for(p=concat(pi_holes, hat_posts))
      translate([p[0], hy(p[1]), -0.1]){
        cylinder(d=m25_clear, h=floor_t+3.2);
        cylinder(d=m25_head, h=m25_head_h);
      }
    for(p=corner_holes)
      translate([p[0], p[1], -0.1])
        cylinder(d=m25_clear+0.1, h=floor_t+0.4);
  }
}
module lid_labels(){
  translate([36.0, -7.5]) text("PiHoleGuard", size=4.0, font="DejaVu Sans:style=Bold", halign="center", valign="center");
  translate([9.0, -7.5]) shield();
  translate([pwr[0], hy(pwr[1])-5.2]) text("PWR", size=1.8, font="DejaVu Sans:style=Bold",halign="center", valign="center");
  translate([75.5, hy(17.5)]) for(a=[0,90,180,270]) rotate(a) translate([7.6,0]) polygon([[0,1.2],[0,-1.2],[1.3,0]]);
  translate([leds[0][0], hy(leds[0][1])+3.4]) text("BLOCK", size=1.4, font="DejaVu Sans:style=Bold",halign="center", valign="center");
  translate([leds[1][0], hy(leds[1][1])+3.4]) text("CHG", size=1.4, font="DejaVu Sans:style=Bold",halign="center", valign="center");
  translate([cav[2]-4, usb_y]) rotate(90) text("USB-C", size=1.6, font="DejaVu Sans:style=Bold",halign="center", valign="center");
  translate([sw_x, cav[3]+3.2]) text("OFF  |  ON", size=1.6, font="DejaVu Sans:style=Bold",halign="center", valign="center");
  translate([106.5, -7.5]) text("UPS  1500 mAh", size=2.0, font="DejaVu Sans",halign="center", valign="center");
  translate([38, out[1]+4.2]) text("by theodorismmmm", size=2.0, font="DejaVu Sans",halign="center", valign="center");
}
module lid(){
  difference(){
    union(){
      linear_extrude(lid_t) outline();
      translate([0,0,-lip_h+0.2])
        difference(){
          linear_extrude(lip_h) inner_outline(wall_t-lip_t+0.05, corner_r-2.0);
          translate([0,0,-0.1]) linear_extrude(lip_h+0.2) inner_outline(wall_t+0.15, corner_r-2.6);
        }
      translate([0,0,lid_t-0.7]) linear_extrude(0.7) lid_labels();
    }
    translate([0,0,-0.1]) linear_extrude(lid_t+0.2)
      translate(oled_c) rr(-oled_view[0]/2,-oled_view[1]/2,oled_view[0]/2,oled_view[1]/2,1.5);
    translate([0,0,-0.1]) linear_extrude(0.9)
      translate(oled_c) rr(-oled_view[0]/2-1.6,-oled_view[1]/2-1.6,oled_view[0]/2+1.6,oled_view[1]/2+1.6,2.4);
    for(b=nav) translate([b[0],hy(b[1]),-0.1]) cylinder(d=6.8, h=lid_t+0.2);
    translate([pwr[0],hy(pwr[1]),-0.1]) cylinder(d=4.8, h=lid_t+0.2);
    for(l=leds) translate([l[0],hy(l[1]),-0.1]) cylinder(d=3.0, h=lid_t+0.2);
    for(p=corner_holes){
      translate([p[0],p[1],-0.1]) cylinder(d=m25_clear, h=lid_t+0.2);
      translate([p[0],p[1],lid_t-m25_head_h]) cylinder(d=m25_head, h=m25_head_h+0.2);
    }
    translate([0,0,-0.1]) linear_extrude(lid_t+0.2){
      slots(-2, 9, 12, 28, 2.0, 4.0);
      slots(96, 8, 117, 27, 2.0, 4.0);
    }
    snap_recess(1);
    snap_recess(-1);
  }
}
module cap(d=6.2, fl=9.0, h=6.4){
  cylinder(d=fl, h=1.2);
  cylinder(d=d, h=h);
  translate([0,0,h-0.6]) cylinder(d1=d, d2=d-1.0, h=0.6);
}
module caps(){
  for(i=[0:4]) translate([i*11,0,0]) cap();
  translate([55,0,0]) cap(d=4.4, fl=7.0, h=6.4);
}
module guts(){
  color("#1a7f3c") translate([0,hy(30),z_pi_bot]) cube([65,30,1.2]);
  color("#333") translate([7.1,hy(6),z_pi_bot+1.2]) cube([51,5,11]);
  color("#0b3d1f") translate([0,0,z_hat_bot]) linear_extrude(1.6) rr(0,0,120,35,2.5);
  color("#9aa3ad") translate([bat0[0]+2.5,bat0[1],floor_t+1.0]) cube([bat[0]-2.5,bat[1],bat[2]]);
  color("#10307a") translate([oled_mod_c[0]-oled_mod[0]/2, oled_mod_c[1]-oled_mod[1]/2, z_hat_top+2.5]) cube([oled_mod[0],oled_mod[1],1.2]);
  color("#050505") translate([oled_mod_c[0]-oled_glass[0]/2, oled_mod_c[1]-oled_glass[1]/2, z_hat_top+3.7]) cube([oled_glass[0],oled_glass[1],1.6]);
  color("#3af") translate([oled_c[0]-oled_aa[0]/2, oled_c[1]-oled_aa[1]/2, z_hat_top+5.32]) cube([oled_aa[0],oled_aa[1],0.03]);
  for(b=nav) color("#ddd") translate([b[0],hy(b[1]),z_hat_top+5.0]) cap();
  color("#e33") translate([pwr[0],hy(pwr[1]),z_hat_top+5.0]) cap(d=4.4, fl=7.0);
  color("#ccc") translate([113.3, usb_y-4.5, z_hat_top]) cube([8.2,9,3.26]);
}
module assembly(){
  color([0.82,0.84,0.86]) bottom_shell();
  color([0.18,0.18,0.2]) translate([0,0,z_lid0]) lid();
  guts();
}
if (part=="bottom") bottom_shell();
else if (part=="lid") lid();
else if (part=="caps") caps();
else if (part=="lid_print") translate([0,0,lid_t]) rotate([180,0,0]) lid();
else assembly();
