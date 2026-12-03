mode = "assembled";
explode = 24;
$fn = 64;
floor_t = 2.0;
wall_t = 2.2;
lid_t = 2.5;
wall = 8.5;
corner_r = 8.0;
cav = [-4.0, -8.0, 124.5, 36.0];
out = [cav[0]-wall, cav[1]-wall, cav[2]+wall, cav[3]+wall];
inner_r = 3.0;
outer_r = corner_r;
mate_z = 27.0;
z_pi_bot = 6.0;
z_hat_bot = z_pi_bot + 1.2 + 11.0;
z_hat_top = z_hat_bot + 1.6;
function hy(y) = 35 - y;
pi_holes  = [[3.5,3.5],[61.5,3.5],[3.5,26.5],[61.5,26.5]];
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
bat_z0 = floor_t + 1.0;
usb_y = hy(17.5);
sw_x = 105.0;
sd_y = hy(16.9);
m25_clear = 2.7;
m25_head = 5.2;
m25_head_h = 1.8;
boss_od = 6.8;
corner_boss = [[out[0]+5.5,out[1]+5.5],[out[2]-5.5,out[1]+5.5],[out[0]+5.5,out[3]-5.5],[out[2]-5.5,out[3]-5.5]];
lip_h = 1.8;
lip_clear = 0.30;
tol = 0.35;

module rr(x0,y0,x1,y1,r){
  translate([x0+r,y0+r]) offset(r) square([max(0.01,x1-x0-2*r), max(0.01,y1-y0-2*r)]);
}
module outline(r=outer_r){ rr(out[0],out[1],out[2],out[3],r); }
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
module port_usb(){
  translate([cav[2]-0.2, usb_y-7.0, z_hat_top-0.8]) cube([wall+wall_t+3, 14.0, 5.2]);
}
module port_switch(){
  translate([sw_x-6.0, cav[3]-0.2, z_hat_top-1.2]) cube([12.0, wall+wall_t+3, 5.8]);
}
module port_sd(){
  translate([out[0]-1, sd_y-8.0, z_pi_bot-0.6]) cube([wall_t+5, 16.0, 3.8]);
}
module port_pi_usb(){
  translate([8.5-1.5, out[1]-1, z_pi_bot-0.5]) cube([10.5, wall_t+5, 4.2]);
}
module port_pi_hdmi(){
  translate([37-1.5, out[1]-1, z_pi_bot-0.5]) cube([24.5, wall_t+5, 4.2]);
}
module pi_boss(){
  for(p=pi_holes){
    translate([p[0], hy(p[1]), floor_t-0.01])
      difference(){
        cylinder(d=boss_od, h=z_pi_bot-floor_t+0.01);
        translate([0,0,-0.1]) cylinder(d=m25_clear, h=z_pi_bot-floor_t+0.3);
      }
  }
}
module hat_boss(){
  for(p=hat_posts){
    translate([p[0], hy(p[1]), floor_t-0.01])
      difference(){
        cylinder(d=boss_od, h=z_hat_bot-floor_t+0.01);
        translate([0,0,-0.1]) cylinder(d=m25_clear, h=z_hat_bot-floor_t+0.3);
      }
  }
}
module corner_posts(){
  for(p=corner_boss){
    translate([p[0], p[1], floor_t-0.01])
      difference(){
        cylinder(d=8.2, h=mate_z-floor_t+0.01);
        translate([0,0,-0.1]) cylinder(d=m25_clear, h=mate_z-floor_t+0.3);
      }
  }
}
module bat_rails(){
  translate([bat0[0]-1.2, bat0[1]-1.2, floor_t-0.01])
    difference(){
      cube([bat[0]+2.4, bat[1]+2.4, 4.0]);
      translate([1.2-tol, 1.2-tol, 1.0]) cube([bat[0]+2*tol, bat[1]+2*tol, 5]);
      translate([bat[0]*0.18, -0.5, 1.0]) cube([bat[0]*0.64, bat[1]+3.4, 5]);
      translate([-0.5, bat[1]*0.22, 1.0]) cube([bat[0]+3.4, bat[1]*0.56, 5]);
    }
}
module credit(){
  translate([38, 31.0]) mirror([1,0]) text("PiHoleGuard  v1.2", size=2.4, font="DejaVu Sans:style=Bold", halign="center", valign="center");
  translate([38, 27.2]) mirror([1,0]) text("by theodorismmmm", size=1.9, font="DejaVu Sans",halign="center", valign="center");
}
module bottom_shell(){
  difference(){
    union(){
      difference(){
        linear_extrude(mate_z) outline();
        translate([0,0,floor_t]) linear_extrude(mate_z+0.1) offset(-wall_t) outline();
      }
      pi_boss();
      hat_boss();
      corner_posts();
      bat_rails();
    }
    for(p=concat(pi_holes, hat_posts))
      translate([p[0], hy(p[1]), -0.1]) cylinder(d=m25_clear, h=floor_t+0.2);
    for(p=concat(pi_holes, hat_posts))
      translate([p[0], hy(p[1]), -0.01]) cylinder(d=m25_head, h=m25_head_h);
    for(p=corner_boss)
      translate([p[0], p[1], -0.1]) cylinder(d=m25_clear, h=mate_z+0.2);
    port_usb();
    port_switch();
    port_sd();
    port_pi_usb();
    port_pi_hdmi();
    translate([0,0,-0.1]) linear_extrude(floor_t+0.2) slots(10, 7, 56, 28);
    translate([0,0,floor_t-0.25]) linear_extrude(0.3) credit();
  }
}
module lid_cutouts(){
  translate(oled_c) rr(-oled_view[0]/2,-oled_view[1]/2,oled_view[0]/2,oled_view[1]/2,1.5);
  for(b=nav) translate([b[0],hy(b[1])]) circle(d=6.8);
  translate([pwr[0],hy(pwr[1])]) circle(d=4.8);
  for(l=leds) translate([l[0],hy(l[1])]) circle(d=3.2);
  slots(-2, 9, 12, 28, 2.0, 4.0);
  slots(96, 8, 117, 27, 2.0, 4.0);
  for(p=corner_boss) translate(p) circle(d=m25_clear);
}
module lid_engrave(){
  translate(oled_c) difference(){
    rr(-oled_view[0]/2-2.3,-oled_view[1]/2-2.3,oled_view[0]/2+2.3,oled_view[1]/2+2.3,3.3);
    rr(-oled_view[0]/2-1.7,-oled_view[1]/2-1.7,oled_view[0]/2+1.7,oled_view[1]/2+1.7,2.7);
  }
  translate([36.0, -7.5]) text("PiHoleGuard", size=4.0, font="DejaVu Sans:style=Bold",halign="center", valign="center");
  translate([9.0, -7.5]) shield();
  translate([pwr[0], hy(pwr[1])-5.2]) text("PWR", size=1.8, font="DejaVu Sans:style=Bold",halign="center", valign="center");
  translate([75.5, hy(17.5)]) for(a=[0,90,180,270]) rotate(a) translate([7.6,0]) polygon([[0,1.2],[0,-1.2],[1.3,0]]);
  translate([leds[0][0], hy(leds[0][1])+3.4]) text("BLOCK", size=1.4, font="DejaVu Sans:style=Bold",halign="center", valign="center");
  translate([leds[1][0], hy(leds[1][1])+3.4]) text("CHG", size=1.4, font="DejaVu Sans:style=Bold",halign="center", valign="center");
  translate([cav[2]-4, usb_y]) rotate(90) text("USB-C", size=1.6, font="DejaVu Sans:style=Bold",halign="center", valign="center");
  translate([sw_x, cav[3]+3.2]) text("OFF  |  ON", size=1.6, font="DejaVu Sans:style=Bold",halign="center", valign="center");
  translate([106.5, -7.5]) text("UPS  1500 mAh", size=2.0, font="DejaVu Sans",halign="center", valign="center");
}
module top_lid(){
  difference(){
    union(){
      linear_extrude(lid_t) outline();
      translate([0,0,-lip_h+0.05])
        difference(){
          linear_extrude(lip_h) offset(-(wall_t*0.45+lip_clear)) outline(max(0.5,outer_r-0.8));
          translate([0,0,-0.05]) linear_extrude(lip_h+0.2) offset(-(wall_t*0.45+lip_clear+1.15)) outline(max(0.4,outer_r-1.6));
        }
    }
    translate([0,0,-lip_h-0.1]) linear_extrude(lid_t+lip_h+0.2) lid_cutouts();
    translate([0,0,lid_t-0.45]) linear_extrude(0.5) lid_engrave();
    for(p=corner_boss) translate([p[0], p[1], lid_t-m25_head_h]) cylinder(d=m25_head, h=m25_head_h+0.1);
  }
}
module cap(d=6.2, fl=9.0, h=8.5){
  cylinder(d=fl, h=1.2);
  cylinder(d=d, h=h);
  translate([0,0,h-0.6]) cylinder(d1=d, d2=d-1.0, h=0.6);
}
module guts(dz=0){
  translate([0,0,dz]){
    color("#1a7f3c") translate([0,hy(30),z_pi_bot]) cube([65,30,1.2]);
    color("#202020") translate([12,hy(28),z_pi_bot+1.2]) cube([14,12,1.2]);
    color("#333333") translate([7.1,hy(6),z_pi_bot+1.2]) cube([51,5,11]);
    color("#0b3d1f") translate([0,0,z_hat_bot]) linear_extrude(1.6) rr(0,0,120,35,2.5);
    color("#9aa3ad") translate([bat0[0]+2.5,bat0[1],bat_z0]) cube([bat[0]-2.5,bat[1],bat[2]]);
    color("#1f8f3a") translate([bat0[0],bat0[1],bat_z0+0.8]) cube([2.5,bat[1],bat[2]-1.6]);
    color("#10307a") translate([oled_mod_c[0]-oled_mod[0]/2, oled_mod_c[1]-oled_mod[1]/2, z_hat_top+2.5]) cube([oled_mod[0],oled_mod[1],1.2]);
    color("#050505") translate([oled_mod_c[0]-oled_glass[0]/2, oled_mod_c[1]-oled_glass[1]/2, z_hat_top+3.7]) cube([oled_glass[0],oled_glass[1],1.6]);
    color("#33aaff") translate([oled_c[0]-oled_aa[0]/2, oled_c[1]-oled_aa[1]/2, z_hat_top+5.32]) cube([oled_aa[0],oled_aa[1],0.08]);
    for(b=nav) color("#eeeeee") translate([b[0],hy(b[1]),z_hat_top+5.0]) cap();
    color("#ee3333") translate([pwr[0],hy(pwr[1]),z_hat_top+5.0]) cap(d=4.4, fl=7.0);
    for(b=concat(nav,[pwr])) color("#222222") translate([b[0]-3,hy(b[1])-3,z_hat_top]) cube([6,6,3.5]);
    color("#cccccc") translate([113.3, usb_y-4.5, z_hat_top]) cube([8.2,9,3.26]);
    color("#c9a227") translate([90.05,0.15,z_hat_top]) cube([5.9,7.6,4.85]);
  }
}
module assembled_view(){
  color("#cfd5dc") bottom_shell();
  color("#2b3038") translate([0,0,mate_z]) top_lid();
  guts();
}
module exploded_view(){
  color([0.82,0.86,0.90,0.55]) bottom_shell();
  guts(explode*0.85);
  color("#2b3038") translate([0,0,mate_z+explode*1.55]) top_lid();
}
module bottom_only(){ color("#cfd5dc") bottom_shell(); }
module lid_only(){ color("#2b3038") top_lid(); }
module topdown_view(){
  color("#cfd5dc") bottom_shell();
  color("#2b3038") translate([0,0,mate_z]) top_lid();
  guts();
}

if (mode=="bottom") bottom_only();
else if (mode=="lid") lid_only();
else if (mode=="exploded") exploded_view();
else if (mode=="topdown") topdown_view();
else if (mode=="stl_bottom") bottom_shell();
else if (mode=="stl_lid") top_lid();
else assembled_view();
