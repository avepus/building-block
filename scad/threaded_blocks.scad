// ============================================================================
// Slim Fluted Shoulder-Locked Threaded Building Block System (v2)
// ============================================================================
// Redesigned for ~60-70% lower filament usage while keeping 6-inch beam length:
//   - Slim 28 mm (~1.1") square cross-section (down from 44.5 mm / 1.75")
//   - Compact 45 mm 6-way hub cube (down from 62 mm; all 6 ports usable at once)
//   - Support-free 45-deg recessed I-beam flutes + hollow axial through-core
//   - 17 mm unthreaded shear-relief shoulder + 14 mm / 2.8 mm-pitch thread
//   - Zero supports required on any part
// ============================================================================

/* [Part Selector] */
// 1 = Female-Female Fluted Beam (Standard)
// 2 = Double-Male Shoulder Insert / Stud (Prints flat on bed)
// 3 = 6-Way Counterbored Hub Cube (All 6 ports usable simultaneously)
// 4 = Male-Female Fluted Beam (Direct-stacking variant)
// 5 = 90-Degree Gusseted Corner Bracket (Prints flat on bed)
// 6 = Quick Fit-Test Plate (Short test socket + stud for 15-min tolerance check)
part = 1; // [1:Female-Female Fluted Beam, 2:Double-Male Shoulder Insert, 3:6-Way Hub Cube, 4:Male-Female Fluted Beam, 5:90-Deg Corner Bracket, 6:Quick Fit-Test Plate]

/* [Beam & Hub Dimensions (mm)] */
// Standard length = 152.4 mm (6 in). Use 76.2 for a 3-in half-beam.
body_length  = 152.4;
beam_width   = 28.0;  // ~1.10 in (slimmed down from 44.5 mm)
hub_size     = 45.0;  // Slimmed down from 62.0 mm; fits 6 studs simultaneously
edge_chamfer = 2.0;

/* [Weight-Saving Features] */
enable_flutes      = true;  // Recessed I-beam side channels (45-deg self-supporting)
flute_depth        = 2.8;   // Depth of recessed channel on each of the 4 beam faces
flute_width        = 13.0;  // Outer width of recessed channel (leaves sturdy corner ribs)
end_collar_len     = 21.0;  // Full-width collar length at each end surrounding socket
enable_hollow_core = true;  // Hollow axial bore through beam center
core_d             = 9.8;   // Axial core diameter (45-deg tapered into socket bores)

/* [Shear-Relief Shoulder (mm)] */
boss_d     = 17.0;  // Unthreaded shear-relief collar diameter
boss_h     = 4.0;   // Shear collar engagement depth per side
boss_clear = 0.28;  // Radial slip-fit clearance (0.25-0.30 for PETG/PLA)

/* [Thread Parameters (mm)] */
thread_major_d        = 14.0;  // Nominal outer thread diameter
thread_length         = 11.2;  // Protrusion past shoulder (~3.5 turns + alignment pilot)
thread_pitch          = 2.8;   // Coarse FDM trapezoidal pitch
thread_depth          = 1.25;  // Radial tooth height (minor_d = 11.5 mm)
thread_clearance      = 0.45;  // Radial thread clearance (0.35 PLA, 0.45 PETG)
// Corner-alignment phase trim (deg) for a Beam + Double-Male Stud + Beam joint.
// Compensates for hand-tightening compliance / print tolerance so square corners
// line up flush when tightened. Increase if the top block still twists past aligned;
// decrease if it stops short. (Each single male-female joint gets half this trim.)
thread_align_trim_deg = 18.0;

/* [Screwdriver Drive Slot (mm)] */
enable_drive_slot = true; // Flathead screwdriver slot on both ends of Part 2 insert
drive_slot_w      = 2.0;  // Slot width (fits regular flathead screwdrivers & printed turn key)
drive_slot_depth  = 3.5;  // Total slot depth from tip (parallel walls + 45-deg self-supporting root)

/* [Print Orientation] */
// True = lays Part 1 (Female-Female Beam) flat horizontally for 2-4x higher bending strength,
//        with a 45-deg teardrop axial core and anti-sag counterbore crown relief (no supports).
// False = stands Part 1 upright vertically for uniform layer lines on all 4 sides.
beam_print_flat        = true;
// When beam_print_flat = true: False omits the bed-facing bottom flute for max bed adhesion &
// zero bridging; True keeps flutes on all 4 sides (short 7.4 mm bridge on bottom flute).
flat_beam_bottom_flute = false;
// True = lays Part 2 (Double-Male Insert) flat on bed with slight D-cut for max tensile strength
stud_print_flat        = true;

/* [Corner Bracket Options (mm)] */
corner_leg_len = 62.0;  // Length of each leg from outer corner on Part 5
corner_gusset  = 22.0;  // 45-degree inside reinforcement brace

/* [Resolution] */
$fn = 64;

// ============================================================================
// Render Selected Part
// ============================================================================
if (part == 1) {
    female_female_beam(body_length);
} else if (part == 2) {
    double_male_stud();
} else if (part == 3) {
    counterbored_six_way_hub();
} else if (part == 4) {
    male_female_beam(body_length);
} else if (part == 5) {
    gusseted_corner_bracket();
} else if (part == 6) {
    fit_test_plate();
}

// ============================================================================
// PART 1: Female-Female Slim Fluted Beam
// Supports both horizontal flat printing (default, 2-4x stronger) and upright printing.
// ============================================================================
module female_female_beam(len, print_flat = beam_print_flat) {
    module upright_beam() {
        // In horizontal print mode: after rotate([0, 90, 0]), local +X points to -Z (bed)
        // and local -X points to +Z (ceiling).
        skip_plus_x_flute = print_flat && !flat_beam_bottom_flute;
        horiz_crown_dir   = print_flat ? [-1, 0] : [0, 0];

        difference() {
            fluted_beam_body(beam_width, len, edge_chamfer, skip_plus_x = skip_plus_x_flute);

            // Bottom (-Z local -> -X world) counterbored threaded socket
            counterbored_socket(through_core = enable_hollow_core, crown_dir = horiz_crown_dir);

            // Top (+Z local -> +X world) counterbored threaded socket
            // Note: rotate([180, 0, 0]) preserves X, so local -X still points to +Z world ceiling!
            translate([0, 0, len])
                rotate([180, 0, 0])
                    counterbored_socket(through_core = enable_hollow_core, crown_dir = horiz_crown_dir);

            // Hollow axial core connecting both sockets
            if (enable_hollow_core) {
                if (print_flat) {
                    // 45-deg teardrop tunnel (pointing toward local -X -> world +Z ceiling)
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
// PART 2: Double-Male Shoulder Insert / Coupler
// Prints horizontally flat on the build plate for maximum tensile strength.
// Includes vertical flathead screwdriver slots on both ends (zero overhangs).
// ============================================================================
module double_male_stud() {
    total_half_len = boss_h + thread_length;
    eff_slot_depth = min(drive_slot_depth, thread_length);

    module raw_stud() {
        difference() {
            union() {
                // Central shear-relief collar (boss_h seats into each mating block)
                translate([0, 0, -boss_h])
                    cylinder(d = boss_d, h = 2 * boss_h);

                // Center alignment ring groove (visual midpoint indicator)
                // +Z male screw
                translate([0, 0, boss_h - 0.05])
                    male_screw(thread_major_d, thread_length + 0.05, thread_pitch, thread_depth);

                // -Z male screw (right-hand thread preserved under 180-deg rotation)
                translate([0, 0, -boss_h + 0.05])
                    rotate([180, 0, 0])
                        male_screw(thread_major_d, thread_length + 0.05, thread_pitch, thread_depth);
            }

            // Flathead screwdriver drive slots on both ends:
            // Oriented along local X (vertical in world Z when printed flat) so there are
            // zero overhangs/bridging, with a 45-deg V-root for support-free upright prints too.
            if (enable_drive_slot && drive_slot_w > 0 && eff_slot_depth > 0) {
                translate([0, 0, total_half_len])
                    screwdriver_slot_cutter(drive_slot_w, eff_slot_depth, thread_major_d + 2);
                translate([0, 0, -total_half_len])
                    rotate([180, 0, 0])
                        screwdriver_slot_cutter(drive_slot_w, eff_slot_depth, thread_major_d + 2);
            }
        }
    }

    if (stud_print_flat) {
        // Lay along X-axis and shave 0.8 mm off thread bottom (2.3 mm off central boss)
        // so both threaded ends and the central collar sit flat on the print bed.
        flat_offset = (thread_major_d / 2) - 0.8;
        bound       = 2 * (boss_h + thread_length) + 10;
        intersection() {
            translate([0, 0, flat_offset])
                rotate([0, 90, 0])
                    raw_stud();
            translate([-bound, -bound, 0])
                cube([2 * bound, 2 * bound, bound]);
        }
    } else {
        translate([0, 0, total_half_len])
            raw_stud();
    }
}

// Support-free flathead screwdriver slot cutter positioned at z = 0 cutting toward -Z.
// Thin along Y, spanning full diameter along X (vertical in Z when stud prints flat).
module screwdriver_slot_cutter(slot_w, slot_depth, span_x) {
    hw    = slot_w / 2;
    ch    = min(0.4, slot_depth * 0.25);             // 45-deg entry lead-in chamfer
    v_h   = min(hw, max(0, slot_depth - ch));        // 45-deg self-supporting V-root height
    par_d = slot_depth - v_h;                        // Parallel-wall depth from tip

    rotate([0, 90, 0])
        linear_extrude(height = span_x, center = true)
            polygon([
                [-1.0,        -(hw + ch)],
                [ 0.0,        -(hw + ch)],
                [ ch,         -hw],
                [ par_d,      -hw],
                [ slot_depth,  0],
                [ par_d,       hw],
                [ ch,          hw],
                [ 0.0,         hw + ch],
                [-1.0,         hw + ch]
            ]);
}

// ============================================================================
// PART 3: Compact 6-Way Counterbored Hub Cube
// Sized so all 6 inserts can thread completely flush simultaneously.
// ============================================================================
module counterbored_six_way_hub() {
    f_minor_d = (thread_major_d - 2 * thread_depth) + 2 * thread_clearance;

    difference() {
        chamfered_box(hub_size, hub_size, hub_size, 3.2);

        // Bottom (-Z) and Top (+Z) sockets
        counterbored_socket(through_core = false);
        translate([0, 0, hub_size])
            rotate([180, 0, 0])
                counterbored_socket(through_core = false);

        // 4 Lateral Sides (+X, +Y, -X, -Y)
        for (ang = [0, 90, 180, 270]) {
            translate([0, 0, hub_size / 2])
                rotate([0, 0, ang])
                    translate([hub_size / 2, 0, 0])
                        rotate([0, -90, 0])
                            counterbored_socket(through_core = false);
        }

        // Merge socket tips cleanly at center so no detached island is created
        // Top socket punches through the apex, leaving zero unsupported ceiling.
        translate([0, 0, hub_size / 2])
            sphere(d = max(14.5, f_minor_d + 2.0));
    }
}

// ============================================================================
// PART 4: Male-Female Slim Fluted Beam
// ============================================================================
module male_female_beam(len) {
    difference() {
        union() {
            fluted_beam_body(beam_width, len, edge_chamfer);

            // Top shear-relief shoulder
            translate([0, 0, len - 0.05])
                cylinder(d = boss_d, h = boss_h + 0.05);

            // Top male screw
            translate([0, 0, len + boss_h - 0.05])
                male_screw(thread_major_d, thread_length + 0.05, thread_pitch, thread_depth);
        }

        // Bottom counterbored socket
        counterbored_socket(through_core = enable_hollow_core);

        // Blind lightweighting axial core (stops with 45-deg cone below top boss)
        if (enable_hollow_core) {
            core_stop = len - 6.0;
            if (core_stop > 20) {
                translate([0, 0, -0.1])
                    cylinder(d = core_d, h = core_stop);
                translate([0, 0, core_stop - 0.05])
                    cylinder(d1 = core_d, d2 = 0.4, h = (core_d / 2) + 0.05);
            }
        }
    }
}

// ============================================================================
// PART 5: 90-Degree Gusseted Structural Corner Bracket
// Prints flat on the X-Y bed for continuous filament strands around the bend.
// ============================================================================
module gusseted_corner_bracket() {
    w   = beam_width;
    leg = corner_leg_len;
    g   = corner_gusset;

    difference() {
        union() {
            // X-axis leg
            chamfered_box_corner(leg, w, w, edge_chamfer);
            // Y-axis leg
            chamfered_box_corner(w, leg, w, edge_chamfer);

            // 45-degree internal gusset web
            translate([w - 1.0, w - 1.0, edge_chamfer])
                linear_extrude(height = w - 2 * edge_chamfer)
                    polygon([[0, 0], [g + 1.0, 0], [0, g + 1.0]]);
        }

        // Socket on +X leg end
        translate([leg, w / 2, w / 2])
            rotate([0, -90, 0])
                counterbored_socket(through_core = false);

        // Socket on +Y leg end
        translate([w / 2, leg, w / 2])
            rotate([90, 0, 0])
                counterbored_socket(through_core = false);
    }
}

// ============================================================================
// PART 6: Quick Fit-Test Plate (~15-20 min print to verify tolerances)
// ============================================================================
module fit_test_plate() {
    test_h = boss_h + thread_length + 6.0;

    // Short single-socket test block
    translate([-beam_width * 0.85, 0, 0])
        difference() {
            chamfered_box(beam_width, beam_width, test_h, edge_chamfer);
            translate([0, 0, test_h])
                rotate([180, 0, 0])
                    counterbored_socket(through_core = true);
            translate([0, 0, -0.1])
                cylinder(d = core_d, h = test_h + 0.2);
        }

    // Matching double-male stud laid flat beside it
    translate([beam_width * 0.85, 0, 0])
        rotate([0, 0, 90])
            double_male_stud();
}

// ============================================================================
// Shared Body & Fluting Geometry
// ============================================================================
module fluted_beam_body(w, len, c, skip_plus_x = false) {
    z1 = end_collar_len;
    z2 = len - end_collar_len;
    flute_span = z2 - z1;

    difference() {
        chamfered_box(w, w, len, c);

        // Cut 45-degree self-supporting flutes on faces (skip +X face if resting flat on bed)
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

// 45-degree bevelled frustum channel cutter on the +X face
module flute_cutter_plus_x(w, z1, z2, fw, fd) {
    span   = z2 - z1;
    inner_w = fw - 2 * fd;
    inner_h = span - 2 * fd;

    hull() {
        // Outer opening plane at X = w/2
        translate([w / 2, -fw / 2, z1])
            cube([0.5, fw, span]);

        // Recessed floor plane at X = w/2 - fd (inset by fd on all 4 edges -> 45 deg walls)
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

// ============================================================================
// Shared Counterbored Socket & Trapezoidal Thread Modules
// ============================================================================
module counterbored_socket(through_core = false, crown_dir = [0, 0]) {
    cb_d        = boss_d + 2 * boss_clear;
    f_minor_d   = (thread_major_d - 2 * thread_depth) + 2 * thread_clearance;
    taper_h     = (cb_d - f_minor_d) / 2; // 45-degree self-supporting transition
    extra_depth = 1.5;

    // 1. Slip-fit counterbore pocket for unthreaded shear collar (+ horizontal anti-sag crown)
    translate([0, 0, -0.1]) {
        cylinder(d = cb_d, h = boss_h + 0.1);
        horizontal_crown_relief(cb_d, boss_h + 0.1, crown_dir, max_extra = 0.85);
    }

    // 2. Entry chamfer on outer counterbore rim
    translate([0, 0, -0.1])
        cylinder(d1 = cb_d + 1.4, d2 = cb_d, h = 1.5);

    // 3. 45-degree self-supporting transition cone from counterbore into thread bore
    translate([0, 0, boss_h - 0.05])
        cylinder(d1 = cb_d, d2 = f_minor_d, h = taper_h + 0.05);

    // 4. Recessed female trapezoidal thread socket
    translate([0, 0, boss_h]) {
        female_socket(thread_major_d, thread_length, thread_pitch, thread_depth, thread_clearance, extra_depth);
        horizontal_crown_relief(f_minor_d, thread_length + extra_depth, crown_dir, max_extra = 0.65);
    }

    // 5. 45-degree taper at bottom of socket (avoids flat ceiling bridge in vertical prints)
    sock_end_z = boss_h + thread_length + extra_depth;
    target_d   = through_core ? min(core_d, f_minor_d) : 2.0;
    end_cone_h = (f_minor_d - target_d) / 2;
    if (end_cone_h > 0.1) {
        translate([0, 0, sock_end_z - 0.05])
            cylinder(d1 = f_minor_d, d2 = target_d, h = end_cone_h + 0.05);
    }
}

module male_screw(major_d, length, pitch, depth) {
    minor_d    = major_d - 2 * depth;
    undercut_h = 1.5;            // Relief at base clears 45-deg counterbore cone
    pilot_h    = 2.2;            // Unthreaded alignment nose for easy straight starts
    pilot_d    = minor_d - 0.4;
    tip_chamf  = 1.2;

    // Base relief undercut
    cylinder(d = minor_d - 0.5, h = undercut_h + 0.05);

    // Main minor-diameter core cylinder
    translate([0, 0, undercut_h])
        cylinder(d = minor_d, h = length - undercut_h - pilot_h + 0.05);

    // Unthreaded alignment pilot nose + lead-in bevel
    translate([0, 0, length - pilot_h]) {
        cylinder(d = pilot_d, h = pilot_h - tip_chamf + 0.05);
        translate([0, 0, pilot_h - tip_chamf])
            cylinder(d1 = pilot_d, d2 = max(2.0, pilot_d - 2.0), h = tip_chamf);
    }

    // Clock male thread phase so every single joint tightens at a multiple of 90 deg
    // (180 deg), aligning corners on both Double-Male Stud assemblies (Part 1/2/3/5)
    // and direct Male-Female beams (Part 4) without changing existing female sockets.
    z_m0_rel        = -0.05 + undercut_h + 0.38 * pitch;
    z_f0_rel        = 1.0; // Matches translate([0, 0, 1.0]) in female_socket()
    dz_flank        = 0.26 * pitch * (thread_clearance / (depth + 0.15));
    phi_tight_cad   = ((z_m0_rel - z_f0_rel + dz_flank) / pitch) * 360;
    clock_phase_deg = phi_tight_cad + (thread_align_trim_deg / 2) - 180;

    // Helical trapezoidal thread ridge (tapers cleanly before pilot nose)
    thread_span = (length - pilot_h) - undercut_h - (0.76 * pitch);
    if (thread_span > pitch * 0.5) {
        translate([0, 0, undercut_h + 0.38 * pitch])
            rotate([0, 0, clock_phase_deg])
                cgal_trapezoidal_thread(major_d, minor_d - 0.3, thread_span, pitch);
    }
}

module female_socket(major_d, length, pitch, depth, clearance, extra_depth = 1.5) {
    f_major_d = major_d + 2 * clearance;
    f_minor_d = (major_d - 2 * depth) + 2 * clearance;

    // Core minor-diameter bore
    translate([0, 0, -0.1])
        cylinder(d = f_minor_d, h = length + extra_depth + 0.1);

    // 45-deg lead-in chamfer into female threads
    translate([0, 0, -0.1])
        cylinder(d1 = f_major_d + 1.2, d2 = f_minor_d, h = 1.8);

    // Helical female thread groove
    translate([0, 0, 1.0])
        cgal_trapezoidal_thread(f_major_d, f_minor_d - 0.3, length + extra_depth - 1.2, pitch);
}

// Watertight single-polyhedron trapezoidal thread with smooth lead-in/out tapers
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
