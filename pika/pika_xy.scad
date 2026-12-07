// pika_xy.scad - RepRapMicron Print In-place Kinematic Axes
// (C) 2026 vik@diamondage.co.nz Released under the GPLV3 or later.
// 
// 0 prints a visualisation, 1 prints the XY Table, 2 prints all the other bits.
sheet_number=1;
// Set to true to show visualisations of the Axis Drivers if sheet_number==0
show_dummy_drivers=true;

// It is a Very Good Idea(TM) to keep the dimensions in Metriccano (10mm) units.
// Printed on Prusa Mk4, 0.2mm layers, 20% infill, 2 v shells, 5 h shells
//
// Size constraints:
// Largely constrained by the attachment point for the Stage, located in the middle.
// If Y size is <120 it overhangs the bar at the top of the Y flexures and won't print.
// If X size <120 it overhangs the sides of the bar and interferes with the Y flexures.

include <../library/m3_parts.scad>
include <../library/metriccano.scad>
//include <../library/nema17lib.scad> Maybe use motors, even for direct drive, but  later...
include <pika_version.scad>

flexure_thick=0.8;  // Width of a flexure beam, that's the very thin direction
flexure_width=5;      // Maximum desired flexing distance off centre
flexure_length=4;
flexure_height=1.2;   // Headroom given to a flexure

// These are used to create suspended or insignificant strings, for stabilizing printed
// parts or creating lines to stop 3D printer brim from invading.
stringer_height=0.4;
stringer_width=0.4;

beam_thick=5;       // Thickness of a vertical structural beam
beam_flexure_side=flexure_width+1;  // Width of a beam on the side contacting the flexure
flexure_clearance=1.5;      // Any flexing part must miss by this much
horizontal_beam_width=7;    // Width of a horizontal beam, used to join flexure pairs.
horizontal_beam_height=10;       // Height of the lower hollow square bracing beams etc.

structure_height=60;    // Maximum height of the total structure
frame_thick=5;              // Thickness of the notionally inflexible frame parts
// Dimensions of the box-like outer wall. If we can get x & y down to 120 that would be nice...
outer_wall_x_holes=12;
outer_wall_y_holes=12;
outer_wall_x=outer_wall_x_holes*metriccano_unit;       
outer_wall_y=outer_wall_y_holes*metriccano_unit;
box_wall=2;

// Sizings for the pair of flexures used everywhere
table_flexure_length=2*flexure_length+beam_thick;
table_flexure_pair_length=4*flexure_length+2*beam_thick+horizontal_beam_width;

// Dimensions of the lower square frame in the X flexures
outer_frame_x=outer_wall_x-2*box_wall-2*table_flexure_length+2*horizontal_beam_width;
outer_frame_y=outer_wall_y-2*box_wall-2*flexure_clearance;
outer_frame_stub=2*horizontal_beam_width+beam_flexure_side+2*flexure_clearance;

// Dimensions of the inner wall
inner_wall_x=outer_wall_x-4*table_flexure_length-2*box_wall;
inner_wall_y=outer_frame_y-2*flexure_clearance-2*horizontal_beam_width;
inner_wall_at_x=(outer_wall_x-inner_wall_x)/2;
inner_wall_at_y=box_wall+2*flexure_clearance+horizontal_beam_width;
// Translation for start of the X Linkage
x_linkage_x_at=outer_wall_x-inner_wall_at_x;
// The length of the bit that slopes up to the inner wall
x_beam_sloping_section=(outer_wall_x-outer_frame_x)/2+horizontal_beam_width+flexure_clearance;

// Dimensions of the central box that suspends the Y axis
muckedup_box_x=0;

// Dimensions of centre platform
centre_platform_x=inner_wall_x-2*box_wall-2*flexure_clearance;
centre_platform_y=inner_wall_y-2*box_wall-2*table_flexure_pair_length;
centre_platform_thick=2;
centre_platform_top_x_width=metriccano_unit*5;
centre_platform_base_x_width=metriccano_unit*4;
centre_platform_overhang=centre_platform_top_x_width-centre_platform_base_x_width;
stage_screw_x_offset=centre_platform_top_x_width/2-7.5;

// Size of the square light well
light_well_size=metriccano_unit/2+0.5;
// This plate fits on top of the stage and has cutouts for magnets in it
magnet_x=30;
magnet_y=10;
magnet_z=3.5;
led_wire_rad=3.2/2;      // Gap for UV LED wires
led_strip_width=8;        // Dimensions of UV LED strip
led_strip_length=20;
led_strip_height=1;
st_plate_height=6;      // Maximum thickness of stage
st_base_thick=st_plate_height-max(m3_screw_head_height,magnet_z,led_wire_rad);        // Minimum thickness of stage base. Allow for a wire channel
stage_holes_x=4;        // Number of holes in the stage
stage_holes_y=6.5;
// Work out stage dimensions to make maths easier
stage_size_x=stage_screw_x_offset*2+metriccano_unit;//(stage_holes_x-1)*metriccano_unit;
stage_size_y=(stage_holes_y-1)*metriccano_unit;
stage_spring_height=2;      // Compressed height of springs used for bed levelling

ysf_beam_length=outer_wall_y-stage_size_y/2-metriccano_unit*3;     // Y Stage Flexure beam length

// A pointer for use in diagrams
module arrow() color([1,0,0]) {
    cylinder(h=8,r1=0,r2=2,$fn=24);
    translate([0,0,8]) cylinder(h=18,r=1,$fn=20);
}

// Flexure used to join beams on the integrated XY Table
module horizontal_flexure() {
    translate([0,0,flexure_height-flexure_thick]) cube([flexure_length,flexure_width,flexure_thick]);
}

// A pair of the flexures used on the integrated XY Table X axis.
// These are staggered about X=0 and tied together with a diagonal "string" to stop them
// from wobbling during printing

module staggered_flexure_pair() {
        translate([0,(beam_flexure_side-flexure_width)/2,0]) horizontal_flexure();
        translate([flexure_length,0,0]) cube([beam_thick,beam_flexure_side,structure_height]);
        translate([flexure_length+beam_thick,(beam_flexure_side-flexure_width)/2,structure_height-flexure_height-0.5]) horizontal_flexure();
    translate([0,beam_flexure_side+horizontal_beam_width+3*flexure_clearance,0]) {
        // Ascending flexure and beam
        translate([-flexure_length,(beam_flexure_side-flexure_width)/2,0]) horizontal_flexure();
        translate([-flexure_length-beam_thick,0,0])
            cube([beam_thick,beam_flexure_side,structure_height]);
        // Top flexure on far end
        translate([-2*flexure_length-beam_thick,(beam_flexure_side-flexure_width)/2,structure_height-flexure_height-0.5])
            horizontal_flexure();
    }
}

// A pair of the flexures used on the integrated XY Table Y axis
// These are tied delicately together half way up to reduce wobble during printing.
// This needs to be cut after printing.
module table_flexure_pair() {
    translate([0,(beam_flexure_side-flexure_width)/2,structure_height-flexure_height-0.5]) horizontal_flexure();
    translate([flexure_length+beam_thick,(beam_flexure_side-flexure_width)/2,0]) horizontal_flexure();
    translate([flexure_length,0,0]) cube([beam_thick,beam_flexure_side,structure_height]);
    // Leave a gap for a central beam here
    // ...
    // Ascending flexure and beam
    translate([2*flexure_length+beam_thick+horizontal_beam_width,(beam_flexure_side-flexure_width)/2,0]) horizontal_flexure();
    translate([3*flexure_length+beam_thick+horizontal_beam_width,0,0])
        cube([beam_thick,beam_flexure_side,structure_height]);
    // Top flexure on far end
    translate([3*flexure_length+2*beam_thick+horizontal_beam_width,(beam_flexure_side-flexure_width)/2,structure_height-flexure_height-0.5])
        horizontal_flexure();
}

module x_flexure_pair() {
    translate([0,horizontal_beam_width+flexure_clearance,0]) staggered_flexure_pair();
    translate([outer_frame_x-2*horizontal_beam_width,horizontal_beam_width+flexure_clearance,0])
       scale([-1,1,1])  staggered_flexure_pair();
}

module y_flexure_pair() {
        translate([beam_flexure_side,0,0]) rotate([0,0,90]) table_flexure_pair();
        translate([beam_flexure_side,inner_wall_y-table_flexure_pair_length-2*box_wall,0]) rotate([0,0,90]) table_flexure_pair();
}

// A round-ended Metriccano strip with offset end holes holes
module rounded_strip(holes) {
    difference() {
        hull() {
            translate([(holes-1)*metriccano_hole_spacing,0,0])
                metriccano_round_unit();
            metriccano_round_unit();
        }
        translate([metriccano_unit,0,0]) metriccano_screw_hole();
        translate([metriccano_unit*(holes-2),0,0]) metriccano_screw_hole();
    }
}

// Frame to stiffen outer wall and attach base to. Corner holes are solid
// Keep in sync with Base flange (below)
module frame_flange(frame_flange_height) union() {
    // Calcualte the scaling for a metriccano plate to give the frame height
    ffh=metriccano_unit/frame_flange_height;
    scale([1,1,ffh]) {
        translate([-metriccano_unit/2,-metriccano_unit/2,0])
            rounded_strip(outer_wall_x_holes+2);
        translate([-metriccano_unit/2,-metriccano_unit/2,0]) rotate([0,0,90])
            rounded_strip(outer_wall_y_holes+2);
        translate([-metriccano_unit/2,outer_wall_y+metriccano_unit/2,0])
            rounded_strip(outer_wall_x_holes+2);
        translate([outer_wall_x+metriccano_unit/2,-metriccano_unit/2,0]) rotate([0,0,90])
            rounded_strip(outer_wall_y_holes+2);
    }
}

// Matching but thinner flange for the base
module base_flange() union() {
    frame_flange(metriccano_unit);
}


// Reinforcing strip with tapered bottom to ensure it can print without overhangs
module outside_reinforcing_strip(l) {
    hull() {
        translate([0,-0.01,structure_height-metriccano_unit-15])
            cube([l,0.01,metriccano_unit*1.5]);
        translate([-metriccano_unit/2,-metriccano_unit/2,structure_height-metriccano_unit/2-15])
            cube([l+metriccano_unit,0.01,metriccano_unit]);
    }
}

// The outside box to which all the mounting hardware is attached, which has a hole
// through it for the X beam
module outside_box() union() {
    difference() {
        union() {
            cube([outer_wall_x,outer_wall_y,structure_height]);
            frame_flange(metriccano_plate_height);
            // Reinfrocement for filmsy edges
            outside_reinforcing_strip(outer_wall_x);
             scale([-1,1,1]) rotate([0,0,90])outside_reinforcing_strip(outer_wall_y);
            translate([outer_wall_x,0,0]) rotate([0,0,90])outside_reinforcing_strip(outer_wall_y);
            translate([0,outer_wall_y,0]) scale([1,-1,1]) outside_reinforcing_strip(outer_wall_x);
        }
        // Hollow it out
        translate([box_wall,box_wall,-1])
            cube([outer_wall_x-2*box_wall,outer_wall_y-2*box_wall,structure_height*2]);
        // Chop out a hole for the X beam and the sloping connection to the inner wall
        bh=horizontal_beam_height*2.3+flexure_clearance;
        translate([outer_wall_x,outer_wall_y/2,0])
            cube([outer_wall_x,horizontal_beam_width+2*flexure_clearance,bh*2],center=true);
        // And a hole for the Axis Driver attachment plate
        translate([outer_wall_x,outer_wall_y/2-metriccano_unit-flexure_clearance,-0.01])
            cube([100,(metriccano_unit+flexure_clearance)*2,metriccano_unit+0.02]);
        // Recess  pairs of screw holes in the corners
        translate([-metriccano_unit/2,-metriccano_unit/2,metriccano_unit-metriccano_screw_head_height]) {
            translate([metriccano_unit,0,0]) metriccano_screw_cavity(0);
            translate([0,metriccano_unit,0]) metriccano_screw_cavity(0);
            translate([outer_wall_x_holes*metriccano_unit,0,0]) metriccano_screw_cavity(0);
            translate([(outer_wall_x_holes+1)*metriccano_unit,metriccano_unit,0])
                metriccano_screw_cavity(0);
            translate([0,outer_wall_y_holes*metriccano_unit,0]) metriccano_screw_cavity(0);
            translate([metriccano_unit,(outer_wall_y_holes+1)*metriccano_unit,0])
                metriccano_screw_cavity(0);
        }
    }
}

// The inside box containing the stage support
module inside_box() {
    difference() {
    cube([inner_wall_x,inner_wall_y,structure_height]);
    // Hollow it out
    translate([box_wall,box_wall,-1])
        cube([inner_wall_x-2*box_wall,inner_wall_y-2*box_wall,structure_height*2]);    
    }
}

// Mounting point for the stage, centred on (0,0)
module stage_mount() {
    difference() {
        // Central cubic form with tapered top
        translate([0,0,metriccano_unit/2]) hull() {
                cube([centre_platform_base_x_width,metriccano_unit*4,metriccano_unit+centre_platform_thick],center=true);
            translate([0,0,metriccano_unit/2]) hull() {
                cube([centre_platform_top_x_width,metriccano_unit*4,centre_platform_thick],center=true);
                translate([0,0,-centre_platform_overhang])
                    cube([centre_platform_base_x_width,centre_platform_y,0.01],center=true);
            }
        }
        // Knock off lower corners to make it print when overhanging
        translate([0,metriccano_unit*2,-centre_platform_thick/2]) rotate([45,0,0])
            cube([metriccano_unit*10+1,metriccano_unit,metriccano_unit],center=true);
        translate([0,-metriccano_unit*2,-centre_platform_thick/2]) rotate([45,0,0])
            cube([metriccano_unit*10+1,metriccano_unit,metriccano_unit],center=true);
        // Screw and nut cavities. Nut slots are very loose to avoid user damaging flexures.
        // Right hand single hole needs to penetrate into the structure for adjustment.
        translate([stage_screw_x_offset,0,centre_platform_thick/2+0.01]) {
            metriccano_screw_hole(20);
            translate([0,0,metriccano_unit/2]) rotate([0,0,0]) scale([1,1,1.1]) metriccano_nut_slot(captive=false);
        }
        // Left side screw pair
        translate([-stage_screw_x_offset,-metriccano_unit*1.5,centre_platform_thick/2]) {
            metriccano_screw_hole();
            translate([0,0,metriccano_unit/2]) rotate([0,0,135]) scale([1,1,1.1]) metriccano_nut_slot(captive=false);
        }
        translate([-stage_screw_x_offset,metriccano_unit*1.5,centre_platform_thick/2]) {
            metriccano_screw_hole();
            translate([0,0,metriccano_unit/2]) rotate([0,0,-135]) scale([1,1,1.1]) metriccano_nut_slot(captive=false);
        }
    }
}

// The pillar that rises up through the middle and holds the stage (or anchor bracket for it)
module centre_platform() {
        translate([outer_wall_x/2,outer_wall_y/2,0]) {
        // The bit the actual Stage will attach to
        translate([0,0,structure_height-centre_platform_thick])
                stage_mount();
        // 45 degree prism with the flat on top . Should be easy-ish to print suspended
        translate([0,0,structure_height]) hull() {
            translate([0,0,-1])
                cube([centre_platform_x,centre_platform_y,centre_platform_thick],center=true);
            translate([0,0,-centre_platform_y*sqrt(2)/2]) cube([centre_platform_x,0.01,0.01],center=true);
        }
        // Centre pillar. We use beam_flexure_side as it is a known robust vertical support.
        translate([0,0,structure_height/2]) {
            cube([beam_flexure_side,centre_platform_y-flexure_length,structure_height],center=true);
            // Couple of end pillars
            translate([beam_flexure_side/2-centre_platform_x/2,0,0]) cube([beam_flexure_side,centre_platform_y-flexure_length,structure_height],center=true);
            translate([-beam_flexure_side/2+centre_platform_x/2,0,0]) cube([beam_flexure_side,centre_platform_y-flexure_length,structure_height],center=true);
        }
    }
}

// Bar that links the X axis framework to the Axis Driver
module x_linkage() translate([x_linkage_x_at,outer_wall_y/2,0]) {
    // Linkage bar, driven end (with fixing plate
    translate([0,-horizontal_beam_width/2,0]) {
        hull() {
            // Create a sloping section that connects the inner wall to the X Beam
            translate([0,0,x_beam_sloping_section+horizontal_beam_height])
                cube([0.01,horizontal_beam_width,horizontal_beam_height]);
            // This sits on top of the X beam
            translate([x_beam_sloping_section,0,horizontal_beam_height])
                cube([horizontal_beam_width,horizontal_beam_width,horizontal_beam_width]);
        }
        // The X Beam to which the Drive Plate attaches
        translate([x_beam_sloping_section,0,0]) {
                cube([outer_wall_x-x_linkage_x_at+metriccano_unit*3-x_beam_sloping_section,horizontal_beam_width,horizontal_beam_height]);
        hull() {
            translate([0,0,horizontal_beam_height]) cube([outer_wall_x-x_linkage_x_at+metriccano_unit*3-
                        x_beam_sloping_section-metriccano_unit,horizontal_beam_width,3]);
            translate([0,horizontal_beam_width/2,horizontal_beam_height+3]) 
                    cube([outer_wall_x-x_linkage_x_at+metriccano_unit*3-
                        x_beam_sloping_section-metriccano_unit-1,0.01,4]);
            }
        }
    }
    // Plate for fixing to X Axis Driver
    translate([outer_wall_x-x_linkage_x_at+metriccano_unit*3,-metriccano_unit/2,metriccano_unit*1.5]) {
        rotate([0,-90,0]) metriccano_plate(2,2,squared=true);
        // Fillet under fixing plate
        hull() {
            translate([-metriccano_unit/2,-metriccano_unit/2,-metriccano_unit/2])
                cube([metriccano_plate_height,metriccano_unit*2,1]);
            translate([-metriccano_unit/2,metriccano_unit/8,-metriccano_unit])
                cube([metriccano_plate_height,horizontal_beam_width,0.01]);
        }
    }
}

module pika_flexure_assembly() {
    outside_box();
    translate([box_wall,box_wall+flexure_clearance,0]) {
        // The X axis flexures onna square
        translate([table_flexure_length,0,0]) x_flexure_pair();
        translate([table_flexure_length,outer_frame_y,0]) 
            scale([1,-1,1]) x_flexure_pair();
        // Panels to join the outer X flexures to prevent torque
        translate([beam_thick-box_wall*1.5+flexure_length,outer_frame_y/2,structure_height/2])
            cube([box_wall,outer_frame_y-2*outer_frame_stub-beam_flexure_side,structure_height],center=true);
        translate([outer_wall_x-2*box_wall-flexure_length-beam_thick/2,outer_frame_y/2,structure_height/2]) {
            // This has a hole in it to allow the X Beam through
            difference() {
                cube([box_wall,outer_frame_y-2*outer_frame_stub-beam_flexure_side,structure_height],center=true);
                bh1=horizontal_beam_height*2.5+flexure_clearance;
                translate([0,0,-structure_height/2])
                    cube([outer_wall_x,horizontal_beam_width+2*flexure_clearance,bh1*2],center=true);
            }
        }

        // Panels to join the inner X flexures to prevent torque
        translate([table_flexure_length*1.5+beam_thick/2-box_wall/2,outer_frame_y/2,structure_height/2])
            cube([box_wall,inner_wall_y,structure_height],center=true);
        translate([outer_wall_x-table_flexure_length*2+box_wall/2,outer_frame_y/2,structure_height/2]) {
            // This has a hole in it to allow the X Beam through
            difference() {
                cube([box_wall,inner_wall_y,structure_height],center=true);
                        // Chop out a hole for the X beam and the sloping connection to the inner wall
                bh2=x_beam_sloping_section+horizontal_beam_height*2+flexure_clearance;
                translate([0,0,-structure_height/2])
                    cube([outer_wall_x,horizontal_beam_width+2*flexure_clearance,bh2*2],center=true);
            }
            // Now stick a bit across the bottom of the hole for stability
            translate([0,0,-structure_height/2+horizontal_beam_height/2])
                cube([box_wall,inner_wall_y,horizontal_beam_height],center=true);
        }

        // Make the outer hollow square bracing beam with staggered edges
        translate([(outer_wall_x-outer_frame_x)/2-box_wall,0,0]) {
            difference() {
                // Square frame
                cube([outer_frame_x,outer_frame_y,horizontal_beam_height]);
                // Hollow it out
                translate([horizontal_beam_width,horizontal_beam_width,-1])
                    cube([outer_frame_x-2*horizontal_beam_width,outer_frame_y-2*horizontal_beam_width,horizontal_beam_height*2]);
                // Cut away two sides where we stagger it
                translate([-outer_frame_x/2,outer_frame_stub,-1])
                    cube([outer_frame_x*2,outer_frame_y-2*outer_frame_stub,horizontal_beam_height*2]);
            }
            // Kink back in towards the centre. Needs to be a bit narrower than usual so
            // we can add a panel linking the X flexures
            translate([horizontal_beam_width,outer_frame_stub-horizontal_beam_width,0])
                cube([horizontal_beam_width-box_wall,outer_frame_y-2*outer_frame_stub+2*horizontal_beam_width,horizontal_beam_height]);
            translate([outer_frame_x-2*horizontal_beam_width+box_wall,outer_frame_stub-horizontal_beam_width,0])
                cube([horizontal_beam_width-box_wall,outer_frame_y-2*outer_frame_stub+2*horizontal_beam_width,horizontal_beam_height]);
        }
    }
    translate([inner_wall_at_x,inner_wall_at_y,0]) {
       inside_box();
        // Flexures closest to X=0 (left side)
        translate([box_wall+flexure_clearance,box_wall,0]) {
            y_flexure_pair();
            // Join the outer flexures with a wall so they won't twist
            translate([0,flexure_length+(beam_thick-box_wall)/2,0])
                cube([inner_wall_x-2*flexure_length,box_wall,structure_height]);
            translate([0,inner_wall_y-2*flexure_length-(beam_thick+box_wall)/2,0])
                cube([inner_wall_x-2*flexure_length,box_wall,structure_height]);
            // Join the inner flexures so they won't twist either
            // We have to poke holes in this for the inner frame
            difference() {
                union() {
                    translate([0,table_flexure_length*2-box_wall/2,0])
                        cube([inner_wall_x-2*flexure_length,box_wall,structure_height]);
                    translate([0,inner_wall_y-table_flexure_length*2-flexure_length-(beam_thick-box_wall)/2,0])
                        cube([inner_wall_x-2*flexure_length,box_wall,structure_height]);
                }
                // The holes for the inner frame to pass
                centre_frame_hole_width=horizontal_beam_width+beam_thick+flexure_clearance*2;
                translate([-1,0,-1])
                    cube([centre_frame_hole_width+2,inner_wall_y,horizontal_beam_height+flexure_clearance+2]);
                translate([inner_wall_x-centre_frame_hole_width-horizontal_beam_width-flexure_clearance,0,-1])
                    cube([centre_frame_hole_width+2,inner_wall_y,horizontal_beam_height+flexure_clearance+2]);
            }
        }
        // Flexures away from X=0 (right side)
        translate([inner_wall_x-box_wall-flexure_clearance-beam_flexure_side,box_wall,0])  {
            y_flexure_pair();
        }
        // Two beams linking the pairs of flexures
        translate([box_wall+flexure_clearance,table_flexure_length+box_wall,0])
            cube([inner_wall_x-2*box_wall-2*flexure_clearance,horizontal_beam_width,horizontal_beam_height]);
        translate([box_wall+flexure_clearance,inner_wall_y-horizontal_beam_width-table_flexure_length-box_wall,0])
            cube([inner_wall_x-2*box_wall-2*flexure_clearance,horizontal_beam_width,horizontal_beam_height]);
        // Two beams linking the above linked paris, looking a bit like ][
        translate([box_wall+2*flexure_clearance+beam_flexure_side,table_flexure_length+box_wall,0])
            cube([horizontal_beam_width,inner_wall_y-2*box_wall-table_flexure_pair_length,horizontal_beam_height]);
        translate([inner_wall_x-box_wall-2*flexure_clearance-beam_flexure_side-horizontal_beam_width
        ,table_flexure_length+box_wall,0])
            cube([horizontal_beam_width,inner_wall_y-2*box_wall-table_flexure_pair_length,horizontal_beam_height]);
    }
    centre_platform();
    x_linkage();
    translate([outer_wall_x/2+5,0,structure_height-5]) rotate([90,0,0]) version_text();
}

// Tapered Axis Driver mount for near the driving end that should be printable without support
// The width of the support is defined in Metriccano units.
// The "drop" is used to lower the microscope support
module generic_mount(driver_front_mount_width_mu=1,drop=0) {
    union() {
        // Raise the top mounting point to the top of the axes structure
        translate([0,0,metriccano_unit*5]) hull() {
            // Form a Metriccano compliant beam with a 45 degree tapered underside, extending 2U
            cube([metriccano_unit*2,driver_front_mount_width_mu*metriccano_unit,metriccano_unit]);
            translate([0,0,-metriccano_unit*2])
                cube([0.01,driver_front_mount_width_mu*metriccano_unit,0.01]);
        }
        // Create a rigid backing
        cube([metriccano_unit/2,driver_front_mount_width_mu*metriccano_unit,metriccano_unit*5]);
        // A base for anchoring the lower edge of the Axis Driver
        cube([metriccano_unit*2,driver_front_mount_width_mu*metriccano_unit,metriccano_unit*2-drop]);    
    }
}

// flip_mount puts the lower hole on the side
module driver_front_mount(flip_nut=false) {
    difference() {
        generic_mount();
        // Holes for Axis Driver attachment screws and nuts.
        translate([metriccano_unit/2,metriccano_unit/2,metriccano_unit*1.5])
            rotate([0,90,0]) metriccano_screw_hole(metriccano_unit*10);
        translate([metriccano_unit/2,metriccano_unit/2,metriccano_unit*5.5])
            rotate([0,90,0]) metriccano_screw_hole(metriccano_unit*10);
        // Nut slots. No need to make them captive
        // Top
        translate([metriccano_unit,metriccano_unit/2,metriccano_unit*5.5])
            rotate([0,-90,0])metriccano_nut_slot(captive=false);
        // Bottom
        translate([metriccano_unit*1.4,metriccano_unit/2,metriccano_unit*1.5])
            // Rotate nut slot cavity to come out the left or right side
            if (flip_nut) {
                rotate([-90,0,0]) rotate([0,-90,0]) metriccano_nut_slot(15,captive=false);
            } else {
                rotate([90,0,0]) rotate([0,-90,0]) metriccano_nut_slot(15,captive=false);
            }
    }
}

// Axis Driver mount for attaching to the Motor Pillar
module driver_rear_mount(l=structure_height,holed=true) {
    difference() {
        translate([0,0,l/2])
            cube([metriccano_unit,metriccano_unit,l],center=true);
        // Two screw holes
        if (holed) {
            translate([0,0,metriccano_unit*1.5])
                rotate([0,90,0]) metriccano_screw_hole();
            translate([0,0,metriccano_unit*5.5])
                rotate([0,90,0]) metriccano_screw_hole();
        }
    }
}

z_tower_corner_offset=3;  // Stand the Z Tower off from the XY frame corner by this much

//Z  Axis Driver mount for attaching to the front of the Motor Pillar
module z_driver_front_mount(l=110) {
    difference() {
        union() {
            // These supports extend way into the frame and are cut off square later
            translate([0,0,l/2])
                // Part that the Axis Driver screws to
                cube([metriccano_unit,metriccano_unit,l],center=true);
            translate([0,outer_frame_y/2,structure_height/2])
                // Beam linking to frame
                cube([metriccano_unit,metriccano_unit+outer_frame_y,structure_height],center=true);
                // Diagonal bracing
                hull() {
                    translate([0,metriccano_unit/2,structure_height+metriccano_unit])
                        cube([metriccano_unit,0.01,metriccano_unit*2],center=true);
                    translate([0,metriccano_unit,structure_height])
                        cube([metriccano_unit,metriccano_unit,0.01],center=true);
                }
        }
        // We use a 50mm screw down the pillar as a stiffener.
        translate([0,0,l-40])
            metriccano_nut_slot(captive=false);
        // Screw holes in the top
        translate([0,0,l-24])
            metriccano_screw_hole(50);
    }
}

//Z  Axis Driver mount for attaching to the rear of the Motor Pillar
module z_driver_rear_mount(l=80) {
    difference() {
        translate([0,0,l/2])
            cube([metriccano_unit,metriccano_unit,l],center=true);
        translate([0,0,l-metriccano_unit/2])
            rotate([90,0,-90]) metriccano_nut_slot();
        // Screw hole at the top
        translate([0,0,l-metriccano_unit/2])
            rotate([0,90,0]) metriccano_screw_hole();
    }
}

//NOTE: Z Tower is pre-positioned and rotated
z_tower_height=107;
module pika_z_tower() translate([outer_frame_x+1.5*metriccano_unit+z_tower_corner_offset,metriccano_unit*12+z_tower_corner_offset,0]) rotate([0,0,135]) union() {
    // The bits that prop up the highest point of the Z Axis Driver
    translate([-metriccano_unit*2,0,0]) scale([-1,1,1]) z_driver_front_mount(z_tower_height);
    translate([metriccano_unit*2,0,0]) z_driver_front_mount(z_tower_height);
    // A beam to connect and reinforce the corner of the frame
    translate([0,outer_wall_y/2,structure_height/2])
        cube([metriccano_unit,outer_wall_y,structure_height],center=true);
    translate([-metriccano_unit,-metriccano_unit*2,0])
        z_driver_rear_mount(z_tower_height-3*metriccano_unit);
    translate([metriccano_unit,-metriccano_unit*2,0]) scale([-1,1,1])
        z_driver_rear_mount(z_tower_height-3*metriccano_unit);
    // Rigid box
    box_ht=z_tower_height-4.5*metriccano_unit;
    // Hollow box supporting the bottom of the axis driver.
    translate([0,-metriccano_unit,box_ht/2]) difference() {
        cube([metriccano_unit*4,metriccano_unit*2.5,box_ht],center=true);
        translate([0,0,metriccano_unit/2])
            cube([metriccano_unit*3,metriccano_unit*2,box_ht],center=true);
    }
    // Lugs. Double height to match the flange. Recess screw holes.
    difference() {
        hull() {
            translate([-metriccano_unit*2.5,-1.5*metriccano_unit,0])
                cylinder(h=metriccano_unit,r=metriccano_unit/2);
            translate([metriccano_unit*2.5,-1.5*metriccano_unit,0])
                cylinder(h=metriccano_unit,r=metriccano_unit/2);
        }
        translate([-metriccano_unit*2.5,-1.5*metriccano_unit,metriccano_unit-metriccano_screw_head_height])
            metriccano_screw_cavity();
        translate([metriccano_unit*2.5,-1.5*metriccano_unit,metriccano_unit-metriccano_screw_head_height])
            metriccano_screw_cavity();
    }
}

pole_clip_width=3;
pole_stand_rad=16/2;             // 16mm pole
pole_stand_arm_length=6;     // Length of stand arm in metriccano units.
// Distance from outer wall of XY Table to centre of pole
pole_standoff_x=pole_stand_rad+8.8;
pole_standoff_y=pole_stand_rad+pole_clip_width/2+7.9;
bottom_socket_height=metriccano_unit;
bottom_socket_base_thick=0;

// Basic body shape of the clip that holds the microscope pole (no hole in it yet)
module pole_socket_body(ht) {
    // Squared end, attaches to XY Table and framework etc.
    translate([-metriccano_unit/2,0,0]) cube([metriccano_unit,pole_standoff_y,ht]);
    // Rounded end
    cylinder(h=ht,r=pole_stand_rad+pole_clip_width,$fn=64);
}

// The socket shape that holds the bottom of the microcope pole. Split for springy grip.
module pole_socket(ht) {
    difference() {
        pole_socket_body(ht);
        // A split to give the grip a bit of spring
        translate([0,-pole_stand_rad*2,box_wall]) cube([1,(pole_stand_rad+pole_clip_width)*2,ht*3],center=true);
    }
}

// Holds the base of the pole
module pole_bottom_socket() {
        pole_socket(bottom_socket_height);
}

// Holds the top of the pole. Sits below Z=0, bottom sloped at 45 deg to print without support
module pole_top_socket() {
    difference() {
        // Socket shape
        translate([0,0,-structure_height]) pole_socket(structure_height);
        // Sloping face
        translate([-25,-pole_stand_rad-pole_clip_width,-metriccano_unit])
            rotate([-135,0,0]) cube(100);
    }
}

// This is subtracted from the pole_bracket location to make the actual hole for
// the microscope pole, right through whatever it is attached to.
module pole_hole() {
    // Hole in the middle for post
    cylinder(h=structure_height*3,r=pole_stand_rad,center=true,$fn=64);
}

// Structure to hold the microscope pole on the side of the outer frame
module pole_bracket() {
    difference() {
        union() {
                translate([0,0,structure_height]) pole_top_socket();
                pole_bottom_socket();
                // Back brace
                translate([-metriccano_unit/2,0,0])
                    cube([metriccano_unit,pole_standoff_y,structure_height]);
        }
        // Two screw access holes
        translate([0,metriccano_unit*1.25,metriccano_unit*1.5])
            rotate([0,90,0]) metriccano_screw_hole();
        translate([0,metriccano_unit*1.25,metriccano_unit*5.5])
            rotate([0,90,0]) metriccano_screw_hole();
    }
}

// This attaches to the base and covers the hole in the bottom of the pole bracket
module pole_bottom_cover() {
    pole_socket_body(metriccano_unit);
}

module pika_xy_table() union() {
    difference() {
        // Weld everythign into one lump so we can poke a microscope pole hole in it.
        union() {
            pika_flexure_assembly();
            // X Axis Driver front mount
            translate([outer_wall_x,metriccano_unit*1,0]) driver_front_mount();
            // Y Axis Driver front mount
            translate([metriccano_unit*2,outer_wall_y,0]) rotate([0,0,90]) driver_front_mount(flip_nut=true);
            // X Axis Driver rear mount (closer to motor)
            translate([outer_wall_x-3*metriccano_unit,-metriccano_unit/2,0])
                driver_rear_mount();
            // Y Axis Driver rear mount (closer to motor)
            translate([-metriccano_unit/2,outer_wall_y-3*metriccano_unit,0])
                rotate([0,0,90]) driver_rear_mount();
            // Piece of bracing on the same side as the Y Axis Driver motor
            translate([-metriccano_unit/2,3.5*metriccano_unit,0])
                rotate([0,0,90]) driver_rear_mount(holed=true);
            // Piece of bracing on the same side as the X Axis Driver flexures
            translate([outer_wall_x+metriccano_unit/2,outer_wall_y-3.5*metriccano_unit,0])
                rotate([0,0,90]) driver_rear_mount(holed=false);
            // Microscope pole mount
            translate([pole_standoff_x,-pole_standoff_y,0]) pole_bracket();
        }
        translate([pole_standoff_x,-pole_standoff_y,0]) pole_hole();
    }
    // Tower to attach Z Axis Driver. Cut off excess beam
    difference() {
        pika_z_tower();
        // This is the same size as the outer perimeter of the flexure structure
        translate([0,0,-1]) cube([outer_wall_x,outer_wall_y,structure_height+2]);
    }
    // A thin strip that will prevent a printed brim from going inside the flexures
    translate([outer_wall_x+metriccano_unit-0.3,outer_wall_y/2,0.2]) cube([stringer_width,50,stringer_height],center=true);
}

// Corner foot with deep nut recess. Note: points downwards...
module base_foot() translate([0,0,-metriccano_plate_height]) {
    difference() {
        union() {
            // L-shape
            hull() {
                cylinder(h=metriccano_plate_height,r=metriccano_unit/2);
                translate([metriccano_unit,0,0])
                    cylinder(h=metriccano_plate_height,r=metriccano_unit/2);
            }
            hull() {
                cylinder(h=metriccano_plate_height,r=metriccano_unit/2);
                translate([0,metriccano_unit,0])
                    cylinder(h=metriccano_plate_height,r=metriccano_unit/2);
            }
        }
        // Very deep nut holes.
        translate([0,0,metriccano_plate_height]) {
            translate([metriccano_unit,0,0])
                rotate([180,0,0]) metriccano_nut_cavity_tapered(captive=true);
            translate([0,metriccano_unit,0])
                rotate([180,0,0]) metriccano_nut_cavity_tapered(captive=true);
        }
    }
}

// The base prevents the bottoms of the flexures in the completed Pika assembly dragging on
// the ground. 
// It has a notch in it that allows the X Beam to move without catching on the base.
// It also has to support the Z Tower to reduce vibration. 
module pika_base() union() {
    difference() {
        // Create a slice of Z Tower and attach it to the frame.
        union() {
            scale([1,1,metriccano_unit/2])
                intersection() {
                    pika_z_tower();
                    // Slice off a 1mm piece of the entire bottom of the Z Tower
                    cube([999,999,2],center=true);
                }
             base_flange();
             // Bit to brace the bottom of the microscope pole
             translate([pole_standoff_x,-pole_standoff_y,-metriccano_unit/2]) pole_bottom_cover();
        }
        // Chop out a hole for the X beam. Fairly generous as it may droop when cut upside down.
        translate([outer_wall_x/2,(outer_wall_y-horizontal_beam_width)/2-flexure_clearance,metriccano_plate_height-1.5])
            cube([outer_wall_x,horizontal_beam_width+2*flexure_clearance,2]);
        // Clear the iner space
        translate([0,0,-1]) cube([outer_wall_x,outer_wall_y,structure_height]);
    }
    // Corner feet
    translate([-metriccano_unit/2,-metriccano_unit/2,0]) base_foot();
    translate([-metriccano_unit/2,metriccano_unit*(outer_wall_y_holes+0.5),0])
        rotate([0,0,-90]) base_foot();
    translate([metriccano_unit*(outer_wall_x_holes+0.5),-metriccano_unit/2,0])
        rotate([0,0,90]) base_foot();
    // Bar under the bottom of the Z tower
        // Lugs
        translate([outer_frame_x+1.5*metriccano_unit+z_tower_corner_offset,metriccano_unit*12+z_tower_corner_offset,-5]) rotate([0,0,135]) {
            difference() {
                hull() {
                    translate([-metriccano_unit*2.5,-1.5*metriccano_unit,0])
                        cylinder(h=metriccano_plate_height,r=metriccano_unit/2);
                    translate([metriccano_unit*2.5,-1.5*metriccano_unit,0])
                        cylinder(h=metriccano_plate_height,r=metriccano_unit/2);
                }
                // Very deep nut holes.
                translate([-metriccano_unit*2.5,-1.5*metriccano_unit,metriccano_plate_height])
                    rotate([180,0,0]) metriccano_nut_cavity_tapered(captive=true);
                translate([metriccano_unit*2.5,-1.5*metriccano_unit,metriccano_plate_height])
                    rotate([180,0,0]) metriccano_nut_cavity_tapered(captive=true);
         }
     }
}

// Length of the crossbeam at the end of the main beam.
ysf_max_flex=8;     // Maximum distance we are ever expecting the Y flexure beam to flex
ysf_flexure_width=0.8;  // Width of the flexures used on the Y Beam
ysf_minor_crossbeam=frame_thick+2*ysf_max_flex+2*ysf_flexure_width;
// Thickness of the X Stage Flexure assembly (needs to be same height as stage
ysf_thick=metriccano_plate_height;
ysf_flexure_length=ysf_beam_length-25;
// Flexure used in x_stage_flexures
module ysf_flexure() {
    translate([-ysf_flexure_width/2,0,0]) cube([ysf_flexure_width,ysf_flexure_length,ysf_thick]);
}

// A pair of flexures with a crossbar
module ysf_flexure_pair() {
    translate([-ysf_max_flex/2-ysf_flexure_width/2,0,0]) ysf_flexure();
    translate([ysf_max_flex/2+ysf_flexure_width/2,0,0]) ysf_flexure();
    // Crossbar is taller to allow clearance on the Bar
    translate([-(ysf_max_flex+2*ysf_flexure_width)/2,ysf_flexure_length,0]) cube([ysf_max_flex+2*ysf_flexure_width,frame_thick,ysf_thick+flexure_clearance]);
}

// The dimensions of the well that lets UV light up from under the stage
module light_well() {
    hull() {
        translate([light_well_size,light_well_size,0])
            cylinder(h=metriccano_unit*3,r=metriccano_screw_rad,$fn=20,center=true);
        translate([-light_well_size,light_well_size,0])
            cylinder(h=metriccano_unit*3,r=metriccano_screw_rad,$fn=20,center=true);
        translate([light_well_size,-light_well_size,0])
            cylinder(h=metriccano_unit*3,r=metriccano_screw_rad,$fn=20,center=true);
        translate([-light_well_size,-light_well_size,0])
            cylinder(h=metriccano_unit*3,r=metriccano_screw_rad,$fn=20,center=true);
    }
}

// The shape of the magnet cavity in the slide top. Has tiny protrusions in the ends that can be
// mashed to grip the magnet firmly
module magnet_slot() {
    magnet_nub_width=0.8;
    difference() {
        // A magnet-shaped thing
        cube([magnet_x,magnet_y,magnet_z+0.01],center=true);
        // Whack 4 notches in it, which become points that hold the magnet steady
        translate([magnet_x/4,magnet_y/2,0]) rotate([0,0,45])
            cube([magnet_nub_width,magnet_nub_width,magnet_z+0.01],center=true);
        translate([magnet_x/4,-magnet_y/2,0]) rotate([0,0,45])
            cube([magnet_nub_width,magnet_nub_width,magnet_z+0.01],center=true);
        translate([-magnet_x/4,magnet_y/2,0]) rotate([0,0,45])
            cube([magnet_nub_width,magnet_nub_width,magnet_z+0.01],center=true);
        translate([-magnet_x/4,-magnet_y/2,0]) rotate([0,0,45])
            cube([magnet_nub_width,magnet_nub_width,magnet_z+0.01],center=true);
    }
}

// The top section of the stage. Has recesses for grounding pillar and slide mount magnets
module stage_top() {
    difference() {
        // Scale the plate to be the same thickness as a magnet plus a screw head
        union() {
            // A pseudo metriccano plate
            hull() {
                translate([-stage_size_x/2,-stage_size_y/2,0])
                    cylinder(h=st_plate_height,r=metriccano_unit/2);
                translate([stage_size_x/2,-stage_size_y/2,0])
                    cylinder(h=st_plate_height,r=metriccano_unit/2);
                translate([-stage_size_x/2,stage_size_y/2,st_plate_height/2])
                    cube([metriccano_unit,metriccano_unit,st_plate_height],center=true);
                translate([stage_size_x/2,stage_size_y/2,st_plate_height/2])
                    cube([metriccano_unit,metriccano_unit,st_plate_height],center=true);
            }
            // Version stamp
            translate([stage_size_x/2+metriccano_unit*0.5,0,st_plate_height/2]) rotate([0,90,0]) rotate([180,180,90])
                scale(0.8) version_text();
        }
        // Chop out the light well
        light_well();
        // Chop out magnet slots. Insetting from ends by 3mm allows the touchplate on a slide to get to the centre of the stage.
        translate([0,stage_size_y/2-metriccano_screw_rad*2,magnet_z/2]) magnet_slot();
        translate([0,metriccano_screw_rad*2-stage_size_y/2,magnet_z/2]) magnet_slot();

        // Hollow out a cavity for the UV LED under the light well
        translate([0,0,st_plate_height])
            cube([led_strip_width,led_strip_length,led_strip_height*2],center=true);
        // Cavity for LED wires
        translate([0,-stage_size_y/2,st_plate_height-led_wire_rad*0.35]) rotate([-90,0,0]) rotate([0,0,180/8]) 
            cylinder(h=stage_size_y,r=led_wire_rad,$fn=8,center=true);
        // Cavity for solder joints onto UV LED strip, bending wires to terminals, etc.
        solder_cavity_len=7;
        solder_cavity_height=2.6;
        translate([0,-light_well_size/2-solder_cavity_len,st_plate_height])
            cube([led_strip_width,solder_cavity_len,solder_cavity_height*2],center=true);

        // Holes for screw heads, all of which are inverted and symmetric
        cap_screw_ht=3;
        translate([0,0,cap_screw_ht]) rotate([0,180,0]) {
            translate([stage_screw_x_offset,0,0]) 
                metriccano_screw_cavity(inverted=true);
            translate([-stage_screw_x_offset,metriccano_unit*1.5,0])
                metriccano_screw_cavity(inverted=true);
            translate([-stage_screw_x_offset,-metriccano_unit*1.5,0])
                metriccano_screw_cavity(inverted=true);
        }
    }
}

// Y Stage Flexure Assembly
// Mounting plate used for attachment to axis driver
module y_flexure_plate()  {
    translate([0,-metriccano_plate_height/2,metriccano_unit]) difference() {
        // Plate with 2 elongated holes in it
        cube([metriccano_unit*2,metriccano_plate_height,metriccano_unit*2],center=true);
        translate([-metriccano_unit/2,0,metriccano_unit/2]) rotate([90,0,0]) hull() {
            translate([0,0.5,0]) metriccano_screw_hole();
            translate([0,-0.5,0]) metriccano_screw_hole();
        }
        translate([metriccano_unit/2,0,metriccano_unit/2]) rotate([90,0,0]) hull() {
            translate([0,0.5,0]) metriccano_screw_hole();
            translate([0,-0.5,0]) metriccano_screw_hole();
        }
    }
}
// Joins the Y Axis Driver to the Stage.
module y_stage_flexure() {
    // Central bar, with Axis Driver attachment.
    translate([0,2*flexure_clearance,0]) {
        // Bar
        translate([-frame_thick/2,0,0])
            cube([frame_thick,ysf_beam_length-metriccano_unit,ysf_thick]);
        // Minor crossbeam and flexures
        translate([-ysf_minor_crossbeam/2,0,0]) cube([ysf_minor_crossbeam,frame_thick,ysf_thick]);
        translate([ysf_minor_crossbeam/2+ysf_max_flex/2,frame_thick,0]) ysf_flexure_pair();
        translate([-ysf_minor_crossbeam/2-ysf_max_flex/2,frame_thick,0]) ysf_flexure_pair();
    }
    // Standoff blocks that attach to the Stage
    translate([ysf_minor_crossbeam/2+ysf_max_flex,-1,0]) {
        cube([frame_thick,frame_thick+2*flexure_clearance+1,ysf_thick]);
    }
    translate([-ysf_minor_crossbeam/2-ysf_max_flex-frame_thick,-1,0]) {
        cube([frame_thick,frame_thick+2*flexure_clearance+1,ysf_thick]);
    }
    // Beam that braces the two lower beams against the Stage
    translate([0,-0.5,ysf_thick/2]) 
        cube([(ysf_minor_crossbeam+flexure_clearance)*2,frame_thick,ysf_thick],center=true);
    // Beam that passes over the main bar, joining the two flexure pairs
    translate([0,frame_thick*1.5+ysf_flexure_length+flexure_clearance*2,frame_thick/2+ysf_thick+flexure_clearance])
        cube([4*ysf_max_flex,frame_thick,frame_thick],center=true);
    // Plate for fixing to Y Axis Driver
    y_fix_plate_disp=st_plate_height-centre_platform_thick/2+stage_spring_height;
    translate([0,ysf_beam_length-metriccano_unit/2,y_fix_plate_disp+metriccano_unit])
        y_flexure_plate();
    translate([metriccano_unit/2,ysf_beam_length-metriccano_unit/2,metriccano_unit*1.5]) {
        // Fillet under fixing plate
        hull() {
            translate([-metriccano_unit*1.5,-metriccano_unit/2,y_fix_plate_disp-metriccano_unit/2])
                cube([metriccano_unit*2,metriccano_plate_height,1]);
            translate([-metriccano_unit*3/4,-metriccano_unit/2,-metriccano_unit-frame_thick])
                cube([frame_thick,metriccano_plate_height,0.01]);
        }
    }
}

// A stage with an Y axis flexure (length fl) stuck out the end
module flexured_stage() translate([0,0,-st_plate_height]) {
    stage_top();
    // Shift the flexure and anchor en masse
    translate([0,stage_size_y/2+metriccano_unit/2,0])
        y_stage_flexure();
}


// Dummy Axis Drivers for model positioning (there is a 2mm offset of Metriccano holes in the
// model. My bad. Doesn't matter when you're actually printing one but too lazy to fix today.
module axis_driver() {
    if (show_dummy_drivers && (sheet_number==0)) {
        import("frame_trio.stl");
        translate([metriccano_unit*9.3,0,-metriccano_unit*4.5]) rotate([0,0,180]) import("motor_pillar_pika.stl");
    }
}

if (show_dummy_drivers) {
    // Y Driver
    %translate([metriccano_unit*4.8,outer_wall_y+metriccano_unit*2,metriccano_unit*4]) rotate([-90,180,0]) axis_driver();
    // X Driver
    %translate([outer_wall_x+metriccano_unit*2,metriccano_unit*(floor(outer_wall_y_holes/2)-1.2),metriccano_unit*4]) rotate([-90,0,-90]) axis_driver();
    // Z Driver
    %translate([outer_wall_x/2+3*metriccano_unit+z_tower_corner_offset-2,outer_wall_y/2+3*metriccano_unit+z_tower_corner_offset-1,z_tower_height+metriccano_unit/2]) rotate([0,0,45]) axis_driver();
}

if (sheet_number==0) {
    // Assembled for viewing
    translate([0,0,metriccano_unit/2]) 
        pika_xy_table();
    pika_base();
    translate([outer_wall_x/2,outer_wall_y/2,structure_height+metriccano_unit*1.5-centre_platform_thick/2+stage_spring_height]) rotate([0,180,0]) flexured_stage();
}else if (sheet_number==1) {
    // Stage frame
    pika_xy_table();
} else if (sheet_number==2) {
    // Base, Stage, and mounting parts
    // Flip the base over so the feet stick up in the air
    translate([0,0,metriccano_plate_height]) rotate([180,0,90]) pika_base();
   // Uncomment this translate/rotate to see how the Stage fits on the XY Table
   //translate([outer_wall_x/2,outer_wall_y/2,structure_height+metriccano_unit+st_plate_height]) rotate([0,180,0])
    translate([45,42,st_plate_height]) rotate([0,0,-40]) flexured_stage();
}
