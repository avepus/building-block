// ============================================================================
// Slim Fluted Bidirectional Quarter-Turn Bayonet Building Block System
// ============================================================================
// Cube-compatible fast-connect system matching the slim 28 mm beam & 45 mm hub:
//   - Bidirectional (+-90 deg) symmetric cam-lock: twist EITHER way to lock!
//   - Cube-closing ready: push closing beams straight in (0 deg), then reach
//     through the open opposite face of any 6-way hub with a flathead
//     screwdriver (or Part 7 printed Turn Key) to twist ONLY the insert 90 deg
//     — locking BOTH ends simultaneously without spinning the beam or hub!
//   - Built-in symmetric detents + shaft flex slot click smoothly at 90 deg
//   - 45-deg bevelled lugs & 360-deg cam grooves print 100% SUPPORT-FREE
//   - Includes a Hybrid Bayonet-to-Thread Adapter to mix both block systems
// ============================================================================

/* [Part Selector] */
// 1 = Female-Female Bayonet Fluted Beam (Standard 6-in)
// 2 = Double-Male Quarter-Turn Bayonet Insert (Prints flat on bed)
// 3 = 6-Way Bayonet Hub Cube (All 6 ports usable simultaneously)
// 4 = Hybrid Bayonet-to-Thread Adapter Insert (Connects Bayonet <-> Threaded blocks)
// 5 = 90-Degree Gusseted Bayonet Corner Bracket (Prints flat on bed)
// 6 = Quick Bayonet Fit-Test Plate (~15-min print to dial in click & fit)
// 7 = Kid-Safe Hub-Through Turn Key (Prints flat; locks cube inserts without metal tools)
part = 1; // [1:Female-Female Bayonet Beam, 2:Double-Male Bayonet Insert, 3:6-Way Bayonet Hub, 4:Hybrid Bayonet-to-Thread Adapter, 5:90-Deg Bayonet Corner, 6:Quick Fit-Test Plate, 7:Kid-Safe Turn Key]

/* [Beam & Hub Dimensions (mm)] */
body_length  = 152.4; // 6 inches (use 76.2 for 3-in half-beam)
beam_width   = 28.0;  // ~1.10 inches
hub_size     = 45.0;  // Compact 6-way hub; fits 6 inserts simultaneously
edge_chamfer = 2.0;

/* [Weight-Saving Features] */
enable_flutes      = true;  // Recessed I-beam side channels (45-deg self-supporting)
flute_depth        = 2.8;   // Depth of recessed channel on each face
flute_width        = 13.0;  // Outer channel width
end_collar_len     = 21.0;  // Full-width collar length around each end socket
enable_hollow_core = true;  // Hollow axial bore through beam center
core_d             = 9.2;   // Axial through-core diameter

/* [Shear-Relief Shoulder (mm)] */
boss_d     = 17.0;  // Unthreaded shear collar diameter (matches Threaded v2)
boss_h     = 4.0;   // Shear collar depth per side
boss_clear = 0.28;  // Radial slip-fit clearance

/* [Bayonet Cam-Lock Parameters (mm & deg)] */
shaft_d       = 10.8;  // Male bayonet core shaft diameter
lug_d         = 14.4;  // Outer diameter across opposing locking lugs
bayonet_len   = 11.2;  // Male bayonet head length beyond shear shoulder
lug_angle     = 34.0;  // Angular span of each male lug (degrees)
bayonet_clear = 0.35;  // Radial clearance on shaft & lugs (0.30 PLA, 0.35-0.40 PETG)
axial_clear   = 0.20;  // Axial clearance at locked 90-deg dwell position
cam_draw      = 0.45;  // Symmetric axial pull-in distance during +-90-deg twist
detent_bump   = 0.25;  // Symmetric snap-detent ridge height framing 90/270 deg (0 = off)
drive_slot_w  = 1.8;   // Tip slot width (fits flathead screwdriver + acts as flex slot)
enable_flex_slot = true; // Center compliance & screwdriver drive slot in male tip

/* [Hybrid Adapter Thread Parameters (matches threaded_blocks.scad)] */
thread_major_d = 14.0;
thread_length  = 11.2;
thread_pitch   = 2.8;
thread_depth   = 1.25;

/* [Print Orientation] */
// True = lays Part 1 (Female-Female Bayonet Beam) flat horizontally for 2-4x higher bending
//        strength, clocking keyways horizontally (+-Y) with a 45-deg teardrop core & anti-sag crown.
// False = stands Part 1 upright vertically for uniform layer lines on all 4 sides.
beam_print_flat        = true;
// When beam_print_flat = true: False omits the bed-facing bottom flute for max bed adhesion &
// zero bridging; True keeps flutes on all 4 sides (short 7.4 mm bridge on bottom flute).
flat_beam_bottom_flute = false;
// True = prints Part 2 & Part 4 inserts horizontally flat on bed with lugs horizontal
insert_print_flat      = true;

/* [Corner Bracket Options (mm)] */
corner_leg_len = 62.0;
corner_gusset  = 22.0;

/* [Resolution] */
$fn = 64;

// ============================================================================
// Render Selected Part
// ============================================================================
if (part == 1) {
    bayonet_female_female_beam(body_length);
} else if (part == 2) {
    double_male_bayonet_insert();
} else if (part == 3) {
    bayonet_six_way_hub();
} else if (part == 4) {
    hybrid_bayonet_thread_insert();
} else if (part == 5) {
    bayonet_corner_bracket();
} else if (part == 6) {
    bayonet_fit_test_plate();
} else if (part == 7) {
    kid_safe_turn_key();
}

// ============================================================================
// PART 1: Female-Female Bayonet Fluted Beam
// Supports horizontal flat printing (default, 2-4x stronger) and upright printing.
// Keyways are clocked horizontally (+-Y) when flat for cleanest overhang-free sockets.
// ============================================================================
module bayonet_female_female_beam(len, print_flat = beam_print_flat) {
    module upright_beam() {
        // Rotate sockets by 90 deg around Z when printing flat so entry keyways (0/180)
        // face horizontally (+-Y world) while local +X faces bed (-Z) and -X faces ceiling (+Z).
        sock_rot          = print_flat ? 90 : 0;
        // Under rotate([0,0,90]) -> rotate([0,90,0]), socket +Y maps to world +Z ceiling on BOTH ends!
        horiz_crown_dir   = print_flat ? [0, 1] : [0, 0];
        skip_plus_x_flute = print_flat && !flat_beam_bottom_flute;

        difference() {
            fluted_beam_body(beam_width, len, edge_chamfer, skip_plus_x = skip_plus_x_flute);

            // Bottom (-Z) bayonet socket
            rotate([0, 0, sock_rot])
                bayonet_socket(through_core = enable_hollow_core, crown_dir = horiz_crown_dir);

            // Top (+Z) bayonet socket
            translate([0, 0, len])
                rotate([180, 0, 0])
                    rotate([0, 0, sock_rot])
                        bayonet_socket(through_core = enable_hollow_core, crown_dir = horiz_crown_dir);

            // Hollow axial core
            if (enable_hollow_core) {
                if (print_flat) {
                    axial_teardrop_core(core_d, len);
                } else {
                    translate([0, 0, -0.1])
                        cylinder(d = core_d, h = len + 0.2);
                }
            }
        }
    }

    if (print_flat) {
        translate([-len / 2, 0, beam_width / 2])
            rotate([0, 90, 0])
                upright_beam();
    } else {
        upright_beam();
    }
}

// ============================================================================
// PART 2: Double-Male Quarter-Turn Bayonet Insert
// Lays along X-axis with lugs oriented horizontally along +-Y for continuous
// filament loops and zero unsupported overhangs.
// ============================================================================
module double_male_bayonet_insert() {
    module raw_insert() {
        union() {
            // Central shear-relief collar
            translate([0, 0, -boss_h])
                cylinder(d = boss_d, h = 2 * boss_h);

            // +Z male bayonet head (lugs centered at 90 and 270 deg -> +-Y axis; local -Y faces bed)
            translate([0, 0, boss_h - 0.05])
                rotate([0, 0, 90])
                    male_bayonet_head(bed_side = insert_print_flat ? -1 : 0);

            // -Z male bayonet head (180-deg flip around X -> local +Y faces bed)
            translate([0, 0, -boss_h + 0.05])
                rotate([180, 0, 0])
                    rotate([0, 0, 90])
                        male_bayonet_head(bed_side = insert_print_flat ? 1 : 0);
        }
    }

    if (insert_print_flat) {
        // Rotate onto X-axis: +-Y lugs stay horizontal; shave 0.65 mm flat on bottom (-Z)
        flat_offset = (shaft_d / 2) - 0.65;
        bound       = 2 * (boss_h + bayonet_len) + 10;
        intersection() {
            translate([0, 0, flat_offset])
                rotate([0, 90, 0])
                    raw_insert();
            translate([-bound, -bound, 0])
                cube([2 * bound, 2 * bound, bound]);
        }
    } else {
        translate([0, 0, boss_h + bayonet_len])
            raw_insert();
    }
}

// ============================================================================
// PART 3: Compact 6-Way Bayonet Hub Cube
// All 6 sockets clocked to cube faces so beams always lock square at 90 deg.
// ============================================================================
module bayonet_six_way_hub() {
    bore_d = shaft_d + 2 * bayonet_clear;

    difference() {
        chamfered_box(hub_size, hub_size, hub_size, 3.2);

        // Bottom (-Z) and Top (+Z) sockets
        bayonet_socket(through_core = false);
        translate([0, 0, hub_size])
            rotate([180, 0, 0])
                bayonet_socket(through_core = false);

        // 4 Lateral Sides (+X, +Y, -X, -Y)
        for (ang = [0, 90, 180, 270]) {
            translate([0, 0, hub_size / 2])
                rotate([0, 0, ang])
                    translate([hub_size / 2, 0, 0])
                        rotate([0, -90, 0])
                            bayonet_socket(through_core = false);
        }

        // Central relief cavity (punched open at top by +Z socket -> no flat ceiling)
        translate([0, 0, hub_size / 2])
            sphere(d = max(13.8, bore_d + 2.0));
    }
}

// ============================================================================
// PART 4: Hybrid Bayonet-to-Thread Adapter Insert
// Lets you join any Bayonet block directly to any Threaded v2 block!
// ============================================================================
module hybrid_bayonet_thread_insert() {
    module raw_hybrid() {
        union() {
            // Shared 17 mm central shear collar
            translate([0, 0, -boss_h])
                cylinder(d = boss_d, h = 2 * boss_h);

            // +Z end: Quarter-turn bayonet head (lugs on +-Y; local -Y faces bed)
            translate([0, 0, boss_h - 0.05])
                rotate([0, 0, 90])
                    male_bayonet_head(bed_side = insert_print_flat ? -1 : 0);

            // -Z end: Trapezoidal male screw (matches threaded_blocks.scad)
            translate([0, 0, -boss_h + 0.05])
                rotate([180, 0, 0])
                    adapter_male_screw(thread_major_d, thread_length + 0.05, thread_pitch, thread_depth);
        }
    }

    if (insert_print_flat) {
        flat_offset = (shaft_d / 2) - 0.65;
        bound       = 2 * (boss_h + max(bayonet_len, thread_length)) + 10;
        intersection() {
            translate([0, 0, flat_offset])
                rotate([0, 90, 0])
                    raw_hybrid();
            translate([-bound, -bound, 0])
                cube([2 * bound, 2 * bound, bound]);
        }
    } else {
        translate([0, 0, boss_h + thread_length])
            raw_hybrid();
    }
}

// ============================================================================
// PART 5: 90-Degree Gusseted Bayonet Corner Bracket
// ============================================================================
module bayonet_corner_bracket() {
    w   = beam_width;
    leg = corner_leg_len;
    g   = corner_gusset;

    difference() {
        union() {
            chamfered_box_corner(leg, w, w, edge_chamfer);
            chamfered_box_corner(w, leg, w, edge_chamfer);

            translate([w - 1.0, w - 1.0, edge_chamfer])
                linear_extrude(height = w - 2 * edge_chamfer)
                    polygon([[0, 0], [g + 1.0, 0], [0, g + 1.0]]);
        }

        // +X leg socket
        translate([leg, w / 2, w / 2])
            rotate([0, -90, 0])
                bayonet_socket(through_core = false);

        // +Y leg socket
        translate([w / 2, leg, w / 2])
            rotate([90, 0, 0])
                bayonet_socket(through_core = false);
    }
}

// ============================================================================
// PART 6: Quick Bayonet Fit-Test Plate
// ============================================================================
module bayonet_fit_test_plate() {
    test_h = boss_h + bayonet_len + 6.0;

    // Short single-socket test collar
    translate([-beam_width * 0.85, 0, 0])
        difference() {
            chamfered_box(beam_width, beam_width, test_h, edge_chamfer);
            translate([0, 0, test_h])
                rotate([180, 0, 0])
                    bayonet_socket(through_core = true);
            translate([0, 0, -0.1])
                cylinder(d = core_d, h = test_h + 0.2);
        }

    // Matching double-male bayonet insert laid flat beside it
    translate([beam_width * 0.85, 0, 0])
        rotate([0, 0, 90])
            double_male_bayonet_insert();
}

// ============================================================================
// PART 7: Kid-Safe 3D-Printed Hub-Through Turn Key
// Prints flat on bed (zero supports). Reaches straight through any open outer
// face of the 45 mm 6-Way Hub to twist a cube-closing insert 90 deg.
// ============================================================================
module kid_safe_turn_key() {
    shaft_len  = 44.0;   // Reaches 30+ mm through hub center + 14 mm grip clearance
    key_shaft_d = 8.4;   // Clears 11.5 mm hub bore & 14.6 mm center tunnel easily
    blade_t    = max(1.2, drive_slot_w - 0.32); // Slip-fit inside tip drive slot
    blade_len  = 7.0;
    blade_w    = shaft_d - 1.6;
    handle_w   = 36.0;
    handle_h   = 11.0;
    key_thick  = key_shaft_d - 1.2; // Flat bottom & top for crisp flat printing

    intersection() {
        translate([0, 0, key_thick / 2]) {
            union() {
                // Rounded T-handle grip
                hull() {
                    translate([0, -handle_w / 2 + handle_h / 2, 0])
                        cylinder(d = handle_h, h = key_thick, center = true);
                    translate([0,  handle_w / 2 - handle_h / 2, 0])
                        cylinder(d = handle_h, h = key_thick, center = true);
                }

                // Round guide shaft extending along +X
                translate([handle_h / 2 - 2, 0, 0])
                    rotate([0, 90, 0])
                        cylinder(d = key_shaft_d, h = shaft_len + 2);

                // Tapered flathead driver blade at tip (stands vertically in Z so full width prints strong!)
                translate([handle_h / 2 + shaft_len - 0.5, 0, 0])
                    hull() {
                        cube([0.5, blade_w, blade_t], center = true);
                        translate([blade_len, 0, 0])
                            cube([0.5, blade_w - 1.4, blade_t - 0.2], center = true);
                    }
            }
        }
        // Clip cleanly flat on build plate (z = 0 to key_thick)
        translate([-30, -30, 0])
            cube([120, 60, key_thick]);
    }
}

// ============================================================================
// Bayonet Male Head & Female Cam-Lock Socket Modules
// ============================================================================

// Male quarter-turn head with 2 opposing 45-deg bevelled lugs (at 0 and 180 deg).
// bed_side = -1 or +1 bevels only the bed-facing underside of horizontal lugs at 45 deg
// so flat-printed inserts have ZERO mid-air overhangs while keeping full lug engagement.
module male_bayonet_head(bed_side = -1) {
    r_shaft   = shaft_d / 2;
    r_lug     = lug_d / 2;
    dr        = r_lug - r_shaft;   // ~1.8 mm radial lug height -> 1.8 mm 45-deg axial ramps
    z_lug_bot = 3.8;               // Clears 45-deg counterbore cone for full radial shelf lock
    crest_h   = 2.0;               // Full-diameter lug flat height
    tip_chamf = 1.2;

    difference() {
        union() {
            // Core cylindrical shaft + lead-in tip chamfer
            cylinder(d = shaft_d, h = bayonet_len - tip_chamf + 0.05);
            translate([0, 0, bayonet_len - tip_chamf])
                cylinder(d1 = shaft_d, d2 = shaft_d - 2.4, h = tip_chamf);

            // Two opposing 45-deg bevelled lugs at 0 and 180 deg
            for (base_ang = [0, 180]) {
                rotate([0, 0, base_ang])
                    bayonet_lug_arc(
                        r_in    = r_shaft - 0.25,
                        r_out   = r_lug,
                        z_start = z_lug_bot,
                        ramp_h  = dr,
                        crest_h = crest_h,
                        ang_span = lug_angle
                    );
            }
        }

        // 45-deg underside support bevel starting flush on the shaft wall at +-lug_angle/2:
        // Plane |x| + bed_side * y <= x_base - y_base slopes upward at 45 deg in world Z.
        if (bed_side != 0) {
            half_a = lug_angle / 2;
            c_plane = r_shaft * (cos(half_a) + sin(half_a));
            for (sx = [-1, 1]) {
                // Remove region where sx*x + bed_side*y > c_plane
                translate([sx * c_plane, 0, -1])
                    rotate([0, 0, sx > 0 ? (bed_side * 45) : (180 - bed_side * 45)])
                        translate([0, -2 * r_lug, 0])
                            cube([2 * r_lug, 4 * r_lug, bayonet_len + 2]);
            }
        }

        // Vertical compliance & flathead-screwdriver drive slot between the two +-X lugs
        // (stands vertically in Z when printed flat -> zero bridging, uncut full lugs!).
        if (enable_flex_slot) {
            slot_w   = drive_slot_w;
            slot_z0  = 1.2;
            translate([-slot_w / 2, -r_shaft - 1, slot_z0])
                cube([slot_w, 2 * (r_shaft + 1), bayonet_len - slot_z0 + 1]);
            // Stress-relief root round at base of flex slot
            translate([0, 0, slot_z0])
                rotate([90, 0, 0])
                    cylinder(d = slot_w + 0.6, h = shaft_d + 2, center = true);
        }
    }
}

// Watertight 45-deg bevelled arc polyhedron for a single male bayonet lug
module bayonet_lug_arc(r_in, r_out, z_start, ramp_h, crest_h, ang_span) {
    steps = max(12, ceil((ang_span / 360) * $fn * 1.5));
    half_a = ang_span / 2;

    z0 = z_start;
    z1 = z_start + ramp_h;
    z2 = z1 + crest_h;
    z3 = z2 + ramp_h;

    pts = [
        for (i = [0 : steps])
            let (
                u   = i / steps,
                ang = -half_a + u * ang_span,
                // Gentle 3-step radial lead-in at ends for smooth rotational entry
                end_k = min(i, steps - i),
                taper = (end_k < 2) ? (0.35 + 0.325 * end_k) : 1.0,
                ro    = r_in + (r_out - r_in) * taper,
                ca    = cos(ang),
                sa    = sin(ang)
            )
            each [
                [r_in * ca, r_in * sa, z0],
                [ro   * ca, ro   * sa, z1],
                [ro   * ca, ro   * sa, z2],
                [r_in * ca, r_in * sa, z3]
            ]
    ];

    side_faces = [
        for (i = [0 : steps - 1])
            let (a = i * 4, b = (i + 1) * 4)
            each [
                [a + 0, a + 1, b + 1, b + 0],
                [a + 1, a + 2, b + 2, b + 1],
                [a + 2, a + 3, b + 3, b + 2],
                [a + 3, a + 0, b + 0, b + 3]
            ]
    ];

    start_cap = [[0, 3, 2, 1]];
    last      = steps * 4;
    end_cap   = [[last + 0, last + 1, last + 2, last + 3]];

    polyhedron(
        points    = pts,
        faces     = concat(start_cap, side_faces, end_cap),
        convexity = 6
    );
}

// Female quarter-turn cam-lock socket (100% 45-deg self-supporting overhangs)
module bayonet_socket(through_core = false, crown_dir = [0, 0]) {
    cb_d        = boss_d + 2 * boss_clear;
    bore_d      = shaft_d + 2 * bayonet_clear;
    f_lug_d     = lug_d + 2 * bayonet_clear;
    r_in        = (bore_d / 2) - 0.3;
    r_out       = f_lug_d / 2;
    dr          = (lug_d - shaft_d) / 2;
    ramp_h      = (r_out - r_in); // Exact 45-deg lower & upper groove walls

    // Male lug sits at z_male = [3.8 .. 3.8+dr .. 5.8+dr .. 5.8+2*dr] above boss seat.
    // At locked 90 deg, boss is seated at z = boss_h, so lower ramp starts at boss_h + 3.8 - axial_clear.
    // At unlocked 0 deg, cam_draw starts shallower by cam_draw.
    z_lock_bot  = boss_h + 3.8 - axial_clear;
    z_entry_bot = z_lock_bot - cam_draw;
    f_crest_h   = 2.0 + 2 * axial_clear + 0.25;
    extra_depth = 1.2;

    // 1. Counterbore pocket for 17 mm unthreaded shear collar + entry chamfer
    translate([0, 0, -0.1]) {
        cylinder(d = cb_d, h = boss_h + 0.1);
        horizontal_crown_relief(cb_d, boss_h + 0.1, crown_dir, max_extra = 0.85);
    }
    translate([0, 0, -0.1])
        cylinder(d1 = cb_d + 1.4, d2 = cb_d, h = 1.5);

    // 2. 45-deg transition cone from counterbore into central shaft bore
    taper_h = (cb_d - bore_d) / 2;
    translate([0, 0, boss_h - 0.05])
        cylinder(d1 = cb_d, d2 = bore_d, h = taper_h + 0.05);

    // 3. Central shaft bore + 45-deg bottom taper (no flat ceiling bridge)
    sock_end_z = boss_h + bayonet_len + extra_depth;
    translate([0, 0, boss_h - 0.1]) {
        cylinder(d = bore_d, h = bayonet_len + extra_depth + 0.1);
        horizontal_crown_relief(bore_d, bayonet_len + extra_depth + 0.1, crown_dir, max_extra = 0.65);
    }

    target_d   = through_core ? min(core_d, bore_d) : 2.0;
    end_cone_h = (bore_d - target_d) / 2;
    if (end_cone_h > 0.1) {
        translate([0, 0, sock_end_z - 0.05])
            cylinder(d1 = bore_d, d2 = target_d, h = end_cone_h + 0.05);
    }

    // 4. Two opposing axial entry keyways (at 0 and 180 deg) with 45-deg top roof!
    keyway_ang = lug_angle + 8.0;
    keyway_top_crest = z_entry_bot + ramp_h + f_crest_h;
    for (base_ang = [0, 180]) {
        rotate([0, 0, base_ang])
            bayonet_entry_keyway(
                r_in        = r_in,
                r_out       = r_out + 0.1,
                z_from      = boss_h - 0.1,
                z_top_crest = keyway_top_crest,
                ramp_h      = ramp_h,
                ang_span    = keyway_ang
            );
    }

    // 5. Bidirectional 360-deg symmetric cam groove (twist +90 OR -90 deg to lock!)
    // Allows both hand-twisting either way AND locking both ends of a cube insert
    // simultaneously with a single 90-deg turn via screwdriver/Turn Key.
    bayonet_cam_groove_bidirectional(
        r_in    = r_in,
        r_out   = r_out,
        z_entry = z_entry_bot,
        z_lock  = z_lock_bot,
        crest_h = f_crest_h,
        lug_ang = lug_angle,
        detent  = detent_bump
    );
}

// Axial push-in slot from counterbore floor up to cam groove start, capped by a 45-deg roof
module bayonet_entry_keyway(r_in, r_out, z_from, z_top_crest, ramp_h, ang_span) {
    steps  = max(10, ceil((ang_span / 360) * $fn * 1.5));
    half_a = ang_span / 2;
    z_apex = z_top_crest + ramp_h;

    pts = [
        for (i = [0 : steps])
            let (
                ang = -half_a + (i / steps) * ang_span,
                ca  = cos(ang),
                sa  = sin(ang)
            )
            each [
                [r_in  * ca, r_in  * sa, z_from],
                [r_out * ca, r_out * sa, z_from],
                [r_out * ca, r_out * sa, z_top_crest],
                [r_in  * ca, r_in  * sa, z_apex]
            ]
    ];

    side_faces = [
        for (i = [0 : steps - 1])
            let (a = i * 4, b = (i + 1) * 4)
            each [
                [a + 0, a + 1, b + 1, b + 0],
                [a + 1, a + 2, b + 2, b + 1],
                [a + 2, a + 3, b + 3, b + 2],
                [a + 3, a + 0, b + 0, b + 3]
            ]
    ];

    start_cap = [[0, 3, 2, 1]];
    last      = steps * 4;
    end_cap   = [[last + 0, last + 1, last + 2, last + 3]];

    polyhedron(
        points    = pts,
        faces     = concat(start_cap, side_faces, end_cap),
        convexity = 6
    );
}

// Closed 360-deg bidirectional cam groove:
//   - Entry keyways at 0 / 180 deg (z = z_entry)
//   - Smooth symmetric cam-draw peaking at locked dwell zones 90 / 270 deg (z = z_lock)
//   - Symmetric detent ridges framing both sides of 90 & 270 deg (at +-26 deg from lock)
//   - Pure 45-deg lower & upper wall slopes everywhere (100% support-free!)
module bayonet_cam_groove_bidirectional(r_in, r_out, z_entry, z_lock, crest_h, lug_ang, detent) {
    steps = max(120, $fn * 2);

    // Locked lug at 90 deg spans [90 - lug_ang/2, 90 + lug_ang/2] (d90 <= 17 deg).
    // Place symmetric detent ridges at d90 = 26 deg (spanning 18.5..33.5 deg),
    // leaving a clean zero-interference locked pocket at 90 & 270 deg.
    det_center_d90 = (lug_ang / 2) + 9.0;
    det_half_w     = 7.5;

    r_lug_nom = lug_d / 2;
    r_det_min = r_lug_nom - detent;

    pts = [
        for (i = [0 : steps - 1])
            let (
                ang = (i / steps) * 360.0,
                // Angular distance from nearest locked center (90 or 270 deg): 0..90
                d90 = abs((ang % 180.0) - 90.0),
                // Symmetric cam-draw: 0 near keyways (d90 >= 74), 1 in lock dwell (d90 <= 16)
                cam_u = min(1.0, max(0.0, (74.0 - d90) / (74.0 - 16.0))),
                z0    = z_entry + (z_lock - z_entry) * cam_u,
                // Symmetric cosine detent ridges at d90 = det_center_d90
                d_det = abs(d90 - det_center_d90),
                det_k = (detent > 0 && d_det < det_half_w)
                        ? 0.5 * (1.0 + cos(180.0 * d_det / det_half_w))
                        : 0.0,
                ro    = r_out - (r_out - r_det_min) * det_k,
                // Exact 45-deg self-supporting ramps everywhere
                rh    = ro - r_in,
                ca    = cos(ang),
                sa    = sin(ang)
            )
            each [
                [r_in * ca, r_in * sa, z0],
                [ro   * ca, ro   * sa, z0 + rh],
                [ro   * ca, ro   * sa, z0 + rh + crest_h],
                [r_in * ca, r_in * sa, z0 + 2 * rh + crest_h]
            ]
    ];

    // Closed toroidal ring (wraps seamlessly from i = steps-1 back to 0)
    faces = [
        for (i = [0 : steps - 1])
            let (
                a = i * 4,
                b = ((i + 1) % steps) * 4
            )
            each [
                [a + 0, a + 1, b + 1, b + 0],
                [a + 1, a + 2, b + 2, b + 1],
                [a + 2, a + 3, b + 3, b + 2],
                [a + 3, a + 0, b + 0, b + 3]
            ]
    ];

    polyhedron(
        points    = pts,
        faces     = faces,
        convexity = 10
    );
}

// ============================================================================
// Shared Body, Fluting & Hybrid Screw Helpers
// ============================================================================
module fluted_beam_body(w, len, c, skip_plus_x = false) {
    z1 = end_collar_len;
    z2 = len - end_collar_len;
    flute_span = z2 - z1;

    difference() {
        chamfered_box(w, w, len, c);

        if (enable_flutes && flute_span > (2 * flute_depth + 6.0) && flute_width > (2 * flute_depth + 2.0)) {
            angles = skip_plus_x ? [90, 180, 270] : [0, 90, 180, 270];
            for (ang = angles) {
                rotate([0, 0, ang])
                    flute_cutter_plus_x(w, z1, z2, flute_width, flute_depth);
            }
        }
    }
}

// 45-deg self-supporting teardrop axial core (crest toward local -X -> world +Z when flat)
module axial_teardrop_core(d, len) {
    r = d / 2;
    translate([0, 0, -0.1])
        linear_extrude(height = len + 0.2)
            hull() {
                circle(d = d);
                translate([-r * 1.22, 0])
                    square([0.4, r * 0.36], center = true);
            }
}

// Truncated 45-deg crown relief for horizontal circular pockets (prevents top-layer sag binding)
module horizontal_crown_relief(d, h, crown_dir = [0, 0], max_extra = 0.85) {
    dir_len = norm(crown_dir);
    if (dir_len > 0.1) {
        r = d / 2;
        ang = atan2(crown_dir[1], crown_dir[0]);
        apex_r = min(r * 1.38, r + max_extra);
        flat_w = max(0.8, 2 * (r * 1.4142 - apex_r));
        rotate([0, 0, ang])
            linear_extrude(height = h)
                hull() {
                    circle(r = r);
                    translate([apex_r - 0.1, 0])
                        square([0.2, flat_w], center = true);
                }
    }
}

module flute_cutter_plus_x(w, z1, z2, fw, fd) {
    span    = z2 - z1;
    inner_w = fw - 2 * fd;
    inner_h = span - 2 * fd;

    hull() {
        translate([w / 2, -fw / 2, z1])
            cube([0.5, fw, span]);
        translate([w / 2 - fd, -inner_w / 2, z1 + fd])
            cube([0.05, inner_w, inner_h]);
    }
}

module chamfered_box(w, h, len, c) {
    translate([-w / 2, -h / 2, 0])
        chamfered_box_corner(w, h, len, c);
}

module chamfered_box_corner(w, h, len, c) {
    hull() {
        translate([0, c, c]) cube([w, h - 2 * c, len - 2 * c]);
        translate([c, 0, c]) cube([w - 2 * c, h, len - 2 * c]);
        translate([c, c, 0]) cube([w - 2 * c, h - 2 * c, len]);
    }
}

// Male trapezoidal screw used by Part 4 (Hybrid Bayonet-to-Thread Adapter)
module adapter_male_screw(major_d, length, pitch, depth) {
    minor_d    = major_d - 2 * depth;
    undercut_h = 1.5;
    pilot_h    = 2.2;
    pilot_d    = minor_d - 0.4;
    tip_chamf  = 1.2;

    cylinder(d = minor_d - 0.5, h = undercut_h + 0.05);
    translate([0, 0, undercut_h])
        cylinder(d = minor_d, h = length - undercut_h - pilot_h + 0.05);
    translate([0, 0, length - pilot_h]) {
        cylinder(d = pilot_d, h = pilot_h - tip_chamf + 0.05);
        translate([0, 0, pilot_h - tip_chamf])
            cylinder(d1 = pilot_d, d2 = max(2.0, pilot_d - 2.0), h = tip_chamf);
    }

    thread_span = (length - pilot_h) - undercut_h - (0.76 * pitch);
    if (thread_span > pitch * 0.5) {
        translate([0, 0, undercut_h + 0.38 * pitch])
            cgal_trapezoidal_thread(major_d, minor_d - 0.3, thread_span, pitch);
    }
}

module cgal_trapezoidal_thread(major_d, minor_d, length, pitch) {
    r_min = minor_d / 2;
    r_max = major_d / 2;

    steps_per_rev = max(32, $fn);
    total_revs    = length / pitch;
    total_steps   = max(8, ceil(total_revs * steps_per_rev));
    taper_steps   = min(floor(total_steps / 3), ceil(steps_per_rev * 0.5));

    dz0 = -0.38 * pitch;
    dz1 = -0.12 * pitch;
    dz2 =  0.12 * pitch;
    dz3 =  0.38 * pitch;

    pts = [
        for (i = [0 : total_steps])
            let (
                t       = (i / total_steps) * total_revs,
                ang     = t * 360,
                zc      = t * pitch,
                end_d   = min(i, total_steps - i),
                k       = (end_d < taper_steps) ? (end_d / taper_steps) : 1.0,
                r_crest = r_min + (r_max - r_min) * (0.05 + 0.95 * k),
                ca      = cos(ang),
                sa      = sin(ang)
            )
            each [
                [r_min   * ca, r_min   * sa, zc + dz0],
                [r_crest * ca, r_crest * sa, zc + dz1],
                [r_crest * ca, r_crest * sa, zc + dz2],
                [r_min   * ca, r_min   * sa, zc + dz3]
            ]
    ];

    side_faces = [
        for (i = [0 : total_steps - 1])
            let (a = i * 4, b = (i + 1) * 4)
            each [
                [a + 0, a + 1, b + 1, b + 0],
                [a + 1, a + 2, b + 2, b + 1],
                [a + 2, a + 3, b + 3, b + 2],
                [a + 3, a + 0, b + 0, b + 3]
            ]
    ];

    start_cap = [[0, 3, 2, 1]];
    last      = total_steps * 4;
    end_cap   = [[last + 0, last + 1, last + 2, last + 3]];

    polyhedron(
        points    = pts,
        faces     = concat(start_cap, side_faces, end_cap),
        convexity = 10
    );
}
