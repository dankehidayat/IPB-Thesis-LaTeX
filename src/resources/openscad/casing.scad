// casing.scad -- Parametric enclosure for the EcoOffice monitoring prototype
// Dimensions: 183 x 115 x 62 mm (18.3 x 11.5 x 6.2 cm), matching Gambar 28/29.
// Rendered with OpenSCAD 2021.01 for the final report.
// Units: millimetres. Origin: centre of footprint at the front-left/back axis,
// z = 0 at the bottom of the enclosure.

$fn = 64;

/* ----------------------------- Main parameters ---------------------------- */
W = 183;                 // outer width  (x)
D = 115;                 // outer depth  (y)
H = 62;                  // outer height (z)
corner_r = 4;            // vertical corner radius
wall = 2.5;              // side wall thickness
floor_t = 2.5;           // bottom thickness
lid_t = 4.0;             // top lid thickness

// Four lid screws
screw_inset = 10.0;
screw_clear_d = 3.2;
screw_head_d = 6.4;
screw_head_h = 1.2;
screw_recess_w = 4.6;

// Front LCD bezel and window (front view: left 27 + bezel 71 + right 85 = 183 mm)
lcd_x_from_left = 27.0;
lcd_z_from_bottom = 16.0;
bezel_w = 71.0;
bezel_h = 30.0;
bezel_r = 2.5;
bezel_t = 3.0;           // protrusion in front of the front face
bezel_embed = 1.0;       // embedded into the front wall
window_w = 61.0;
window_h = 20.0;
window_r = 1.2;

// Rear openings (rear view mirrored in x, dimensions from Gambar 29)
// 1) Small rectangular opening: DHT11 blue housing facing outward (airflow).
rear_rect_w = 17.0;
rear_rect_h = 14.0;
rear_rect_x = 32.0;
rear_rect_z = 32.0;

// 2) Round opening with grommet: two cables (terminal and direct live supply).
rear_hole_d = 18.0;
rear_hole_x = -5.0;
rear_hole_z = 32.0;
rear_collar_d = 24.0;
rear_collar_t = 2.2;
cable_d = 5.8;

// 3) Rear service cutout for the ESP32 expansion board ports.
//    The carrier PCB lies horizontally inside the casing; its rear edge faces
//    this opening so the USB Type-C and DC barrel jack face outward.
rear_big_w = 47.0;
rear_big_h = 23.0;
rear_big_x = -48.75;
rear_big_z = 25.0;

// Horizontal carrier PCB and stacked ESP32 DevKit (all dimensions in mm).
carrier_w = 66.0;
carrier_d = 58.0;
carrier_y_center = 25.0;        // spans y = -4 .. 54 (1 mm before inner wall)
carrier_z_top = 18.0;           // top surface of carrier PCB
carrier_t = 1.6;                // carrier PCB thickness
esp_w = 28.0;
esp_len = 52.0;
esp_y_center = 24.0;            // spans y = -2 .. 50
esp_header_h = 8.0;             // female header height between boards
esp_bottom_z = carrier_z_top + esp_header_h;
esp_t = 1.6;                    // ESP32 PCB thickness
port_usb_x = -34.6;
port_usb_z = carrier_z_top + 0.05 + 3.26 / 2;
port_dc_x = -62.8;
port_dc_z = carrier_z_top + 8.8 / 2;
port_led_x = -29.5;
port_led_y = 42.0;

// Small internal features (shown only through openings / for fabrication)
boss_outer_d = 8.0;
boss_hole_d = 2.8;

/* --------------------------------- Helpers -------------------------------- */
module rounded_rect(w, h, r) {
  offset(r = r) square([w - 2 * r, h - 2 * r], center = true);
}

// Rounded prism in XY, extruded along +Z.
module rounded_prism_z(w, d, r, h, z0 = 0) {
  translate([0, 0, z0])
    linear_extrude(height = h)
      rounded_rect(w, d, r);
}

// Shape in XZ plane, extruded toward -Y from y_back to y_back - depth.
module front_extrude(w, h, r, cx, cz, y_back, depth) {
  translate([cx, y_back, cz])
    rotate([90, 0, 0])
      linear_extrude(height = depth)
        rounded_rect(w, h, r);
}

// Shape in XZ plane, extruded toward +Y from y_back to y_back + depth.
module rear_extrude(w, h, r, cx, cz, y_back, depth) {
  translate([cx, y_back, cz])
    rotate([-90, 0, 0])
      linear_extrude(height = depth)
        rounded_rect(w, h, r);
}

function lcd_cx() = -W / 2 + lcd_x_from_left + bezel_w / 2;
function lcd_cz() = lcd_z_from_bottom + bezel_h / 2;

/* ------------------------------ Casing body ------------------------------- */
module body_solid() {
  rounded_prism_z(W, D, corner_r, H - lid_t, 0);
}

module body_with_bosses() {
  union() {
    body_solid();
    // Four internal screw bosses (invisible when closed)
    for (sx = [-1, 1], sy = [-1, 1]) {
      translate([sx * (W / 2 - screw_inset), sy * (D / 2 - screw_inset), floor_t])
        difference() {
          cylinder(d = boss_outer_d, h = H - lid_t - floor_t);
          translate([0, 0, -0.1])
            cylinder(d = boss_hole_d, h = H - lid_t - floor_t + 0.2);
        }
    }
  }
}

module rear_cutouts() {
  rear_extrude(rear_rect_w, rear_rect_h, 0.8,
               rear_rect_x, rear_rect_z, D / 2 - wall - 1, wall + 2);
  rear_extrude(rear_big_w, rear_big_h, 1.2,
               rear_big_x, rear_big_z, D / 2 - wall - 1, wall + 2);
  translate([rear_hole_x, D / 2 - wall - 1, rear_hole_z])
    rotate([-90, 0, 0])
      cylinder(d = rear_hole_d, h = wall + 2);
}

module body_shell() {
  difference() {
    body_with_bosses();
    // Main cavity
    translate([0, 0, floor_t])
      linear_extrude(height = H - lid_t - floor_t + 0.2)
        rounded_rect(W - 2 * wall, D - 2 * wall, max(corner_r - wall, 0.6));
    // Front LCD window through the full front wall
    front_extrude(window_w, window_h, window_r,
                  lcd_cx(), lcd_cz(), -D / 2 + wall + 0.5, wall + 2.0);
    // Rear openings
    rear_cutouts();
    // Screw clearance through bosses (aligned with lid holes)
    for (sx = [-1, 1], sy = [-1, 1])
      translate([sx * (W / 2 - screw_inset), sy * (D / 2 - screw_inset), -0.1])
        cylinder(d = screw_clear_d, h = H - lid_t + 0.2);
  }
}

/* --------------------------- Front bezel and LCD -------------------------- */
module bezel_ring() {
  difference() {
    front_extrude(bezel_w, bezel_h, bezel_r,
                  lcd_cx(), lcd_cz(), -D / 2 + bezel_embed,
                  bezel_t + bezel_embed);
    front_extrude(window_w, window_h, window_r,
                  lcd_cx(), lcd_cz(), -D / 2 + bezel_embed + 1.5,
                  bezel_t + bezel_embed + 2.0);
  }
}

module lcd_module() {
  // Dark LCD frame/glass filling the window behind the bezel.
  color([0.018, 0.055, 0.082])
    translate([lcd_cx(), -D / 2 + 1.55, lcd_cz()])
      cube([window_w + 5, 1.2, window_h + 5], center = true);
  // Powered-on blue backlight panel (16 x 2 character LCD).
  color([0.02, 0.80, 1.00])
    translate([lcd_cx(), -D / 2 + 0.95, lcd_cz()])
      cube([window_w - 4, 0.45, window_h - 4], center = true);
  // Soft inner glow for the lit liquid-crystal surface.
  color([0.55, 0.93, 1.00])
    translate([lcd_cx(), -D / 2 + 0.72, lcd_cz()])
      cube([window_w - 8, 0.08, window_h - 6], center = true);
  // Two character rows (16 columns) showing the firmware boot screen.
  color([1.0, 1.0, 1.0])
    translate([lcd_cx(), -D / 2 + 0.68, lcd_cz()])
      rotate([90, 0, 0]) {
        translate([0, 3.3, 0])
          linear_extrude(height = 0.09, convexity = 4)
            text("EcoOffice", size = 3.9,
                 font = "Liberation Mono:style=Bold",
                 halign = "center", valign = "center");
        translate([0, -3.3, 0])
          linear_extrude(height = 0.09, convexity = 4)
            text("By Danke Hidayat", size = 3.9,
                 font = "Liberation Mono:style=Bold",
                 halign = "center", valign = "center");
      }
}

/* ---------------------------------- Lid ----------------------------------- */
module lid_solid() {
  rounded_prism_z(W, D, corner_r, lid_t, H - lid_t);
}

module lid() {
  difference() {
    lid_solid();
    // Screw holes
    for (sx = [-1, 1], sy = [-1, 1])
      translate([sx * (W / 2 - screw_inset), sy * (D / 2 - screw_inset), H - lid_t - 0.1])
        cylinder(d = screw_clear_d, h = lid_t + 0.2);
  }
}

module screw_heads() {
  for (sx = [-1, 1], sy = [-1, 1])
    translate([sx * (W / 2 - screw_inset), sy * (D / 2 - screw_inset), H - 0.3]) {
      // Low-profile screw head
      cylinder(d = screw_head_d, h = screw_head_h);
      // Cross recess drawn as dark slots on the head surface
      translate([0, 0, screw_head_h - 0.05]) {
        cube([screw_recess_w, 1.1, 0.18], center = true);
        cube([1.1, screw_recess_w, 0.18], center = true);
      }
    }
}

/* ---------------------------- Rear accessories ---------------------------- */
module rear_collar() {
  translate([rear_hole_x, D / 2 - 0.3, rear_hole_z])
    rotate([-90, 0, 0])
      difference() {
        cylinder(d = rear_collar_d, h = rear_collar_t + 0.3);
        translate([0, 0, -0.1])
          cylinder(d = rear_hole_d, h = rear_collar_t + 0.5);
      }
}

// Two cables leave the round grommet: one from the terminal and one direct
// live supply from the plug.  They bend gently downward outside the casing.
function curve_point(t, x, r) = [
  x,
  pow(1 - t, 2) * 48 + 2 * (1 - t) * t * 60 + pow(t, 2) * 63,
  pow(1 - t, 2) * rear_hole_z + 2 * (1 - t) * t * rear_hole_z + pow(t, 2) * 20
];

module rear_cables() {
  n = 12;
  r = cable_d / 2;
  for (dx = [-4.2, 4.2]) {
    x = rear_hole_x + dx;
    // Slightly different dark jackets keep the two cables distinguishable.
    c = dx < 0 ? [0.035, 0.040, 0.047] : [0.070, 0.078, 0.088];
    color(c)
      for (i = [0 : n - 1])
        hull() {
          translate(curve_point(i / n, x, r)) sphere(r = r, $fn = 24);
          translate(curve_point((i + 1) / n, x, r)) sphere(r = r, $fn = 24);
        }
  }
}

// Blue DHT11 sensor body seated behind the small rectangular opening.  Its
// blue plastic grille faces outward so the sensing element is exposed to air.
module dht11_module() {
  // Mounting flange/PCB inside the wall
  color([0.055, 0.25, 0.42])
    translate([rear_rect_x, D / 2 - wall - 3.6, rear_rect_z])
      cube([23.0, 1.2, 19.0], center = true);
  // Blue plastic housing (15.5 x 12 mm, 5.5 mm thick), recessed 0.4 mm
  color([0.12, 0.50, 0.87])
    translate([rear_rect_x, D / 2 - 0.4 - 2.75, rear_rect_z])
      cube([15.5, 5.5, 12.0], center = true);
  // Ventilation grille on the outward face (3 columns x 4 rows).
  color([0.015, 0.055, 0.10])
    translate([rear_rect_x, D / 2 - 0.35, rear_rect_z])
      for (gx = [-4.2, 0, 4.2], gz = [-3.9, -1.3, 1.3, 3.9])
        translate([gx, 0, gz])
          cube([2.1, 0.18, 1.25], center = true);
}

// ESP32 expansion board seen through the long rear opening.  The carrier PCB
// is horizontal (top surface z = 18 mm); its rear edge carries a USB Type-C
// receptacle and a DC barrel jack facing outward through the opening.  The
// ESP32 DevKit is plugged horizontally on two female header rows, parallel to
// and stacked above the carrier board, matching the real prototype.
module esp32_expansion_board() {
  pcb_b = carrier_z_top - carrier_t;      // 16.4
  y_wall = D / 2;                         // 57.5

  // --- Horizontal carrier PCB ---------------------------------------------
  color([0.040, 0.045, 0.055])
    translate([rear_big_x, carrier_y_center, pcb_b + carrier_t / 2])
      cube([carrier_w, carrier_d, carrier_t], center = true);

  // Subtle silkscreen frame and pad marks on the carrier top surface.
  color([0.63, 0.67, 0.72]) {
    translate([rear_big_x, carrier_y_center - 1.5, carrier_z_top + 0.025])
      cube([57.0, 0.32, 0.05], center = true);
    translate([rear_big_x, carrier_y_center + 23.0, carrier_z_top + 0.025])
      cube([38.0, 0.32, 0.05], center = true);
    translate([rear_big_x + 28.0, carrier_y_center - 1.5, carrier_z_top + 0.025])
      cube([0.32, 49.5, 0.05], center = true);
  }
  color([0.76, 0.61, 0.23])
    for (sx = [-1, 1], sy = [-1, 1])
      translate([rear_big_x + sx * 28.0, carrier_y_center + sy * 22.5 - 2.5,
                 carrier_z_top + 0.04])
        cube([1.0, 1.0, 0.07], center = true);

  // Few small SMD parts on the carrier near the rear edge.
  color([0.045, 0.048, 0.055]) {
    translate([-42.0, 46.5, carrier_z_top + 0.55])
      cube([3.0, 2.4, 1.05], center = true);
    translate([-50.0, 49.5, carrier_z_top + 0.40])
      cube([2.1, 1.5, 0.75], center = true);
    translate([-38.5, 50.0, carrier_z_top + 0.32])
      cube([1.5, 1.1, 0.60], center = true);
  }
  color([0.66, 0.68, 0.72]) {
    translate([-42.0, 46.5, carrier_z_top + 1.10])
      cube([2.4, 1.8, 0.12], center = true);
    translate([-50.0, 49.5, carrier_z_top + 0.82])
      cube([1.6, 1.1, 0.10], center = true);
  }

  // --- USB Type-C receptacle (rear edge, left side of port row) ------------
  usb_shell_len = 9.0;
  usb_front = y_wall + 0.35;              // 57.85, protrudes 0.35 mm
  usb_yc = usb_front - usb_shell_len / 2;
  // Dark plastic support behind the metal shield.
  color([0.050, 0.055, 0.065])
    translate([port_usb_x, usb_yc - 2.0, port_usb_z - 0.05])
      cube([8.4, 5.2, 2.6], center = true);
  // Metal shield: rounded capsule 8.94 x 3.26 mm (hull of two cylinders).
  color([0.70, 0.73, 0.77])
    hull() {
      for (px = [-2.84, 2.84])
        translate([port_usb_x + px, usb_yc, port_usb_z])
          rotate([-90, 0, 0])
            cylinder(d = 3.26, h = usb_shell_len, center = true, $fn = 48);
    }
  // Dark opening and central tongue facing outward (+Y).
  color([0.014, 0.017, 0.022])
    hull() {
      for (px = [-2.62, 2.62])
        translate([port_usb_x + px, usb_front + 0.028, port_usb_z])
          rotate([-90, 0, 0])
            cylinder(d = 2.25, h = 0.06, center = true, $fn = 32);
    }
  color([0.66, 0.69, 0.73])
    translate([port_usb_x, usb_front + 0.055, port_usb_z - 0.06])
      cube([5.1, 0.10, 0.50], center = true);
  // Solder legs on both sides of the shell.
  color([0.68, 0.71, 0.75])
    for (px = [-4.7, 4.7], py = [49.3, 52.2])
      translate([port_usb_x + px, py, carrier_z_top + 0.28])
        cube([1.1, 1.0, 0.5], center = true);

  // --- DC barrel jack (rear edge, right side of port row) -------------------
  dc_w = 11.5;
  dc_h = 8.8;
  dc_depth = 10.5;
  dc_front = y_wall + 0.28;               // 57.78
  dc_back = dc_front - dc_depth;
  color([0.072, 0.077, 0.090])
    rear_extrude(dc_w, dc_h, 2.2, port_dc_x, port_dc_z,
                 dc_back, dc_depth - 0.30);
  // Front collar ring with concentric dark bore and metal center pin.
  color([0.060, 0.065, 0.078])
    difference() {
      translate([port_dc_x, dc_front - 0.10, port_dc_z])
        rotate([-90, 0, 0])
          cylinder(d = 9.2, h = 0.50, center = true, $fn = 64);
      translate([port_dc_x, dc_front - 0.10, port_dc_z])
        rotate([-90, 0, 0])
          cylinder(d = 5.6, h = 1.20, center = true, $fn = 56);
    }
  color([0.012, 0.014, 0.018])
    translate([port_dc_x, dc_front - 0.26, port_dc_z])
      rotate([-90, 0, 0])
        cylinder(d = 5.58, h = 0.10, center = true, $fn = 56);
  color([0.73, 0.76, 0.80])
    translate([port_dc_x, dc_front - 0.05, port_dc_z])
      rotate([-90, 0, 0])
        cylinder(d = 2.0, h = 0.50, center = true, $fn = 32);

  // --- Two electrolytic capacitors on the carrier (near DC jack) ------------
  for (cap = [[-68.5, 43.5, 4.6, 7.0], [-64.0, 47.0, 4.0, 6.2]], i = [0 : 1]) {
    cx = cap[0]; cy = cap[1]; cd = cap[2]; ch = cap[3];
    color([0.030, 0.050, 0.075])
      translate([cx, cy, carrier_z_top + ch / 2])
        cylinder(d = cd, h = ch, center = true, $fn = 48);
    color([0.72, 0.75, 0.79])
      translate([cx, cy, carrier_z_top + ch + 0.10])
        cylinder(d = cd - 0.35, h = 0.22, center = true, $fn = 48);
    color([0.24, 0.26, 0.30])
      translate([cx, cy, carrier_z_top + ch + 0.22])
        cube([cd * 0.50, 0.28, 0.04], center = true);
  }

  // --- Yellow jumper cap on a vertical pin header ---------------------------
  jx = -36.0;
  jy = 46.5;
  color([0.035, 0.038, 0.045])
    translate([jx, jy, carrier_z_top + 1.2])
      cube([6.4, 2.8, 2.4], center = true);
  color([0.64, 0.57, 0.30])
    for (px = [-1.9, 1.9])
      translate([jx + px, jy, carrier_z_top + 3.0])
        cylinder(d = 0.65, h = 4.0, center = true, $fn = 16);
  color([0.93, 0.78, 0.10]) {
    translate([jx, jy, carrier_z_top + 5.0])
      cube([4.5, 3.3, 4.7], center = true);
    translate([jx, jy, carrier_z_top + 7.42])
      cube([3.5, 2.3, 0.35], center = true);
  }

  // --- Red indicator LED on carrier top ------------------------------------
  color([0.040, 0.043, 0.050])
    translate([port_led_x, port_led_y, carrier_z_top + 0.25])
      cylinder(d = 4.4, h = 0.50, center = true, $fn = 32);
  color([0.86, 0.10, 0.07])
    translate([port_led_x, port_led_y, carrier_z_top + 1.35])
      cylinder(d = 3.0, h = 2.3, center = true, $fn = 32);
  color([1.00, 0.32, 0.22])
    translate([port_led_x, port_led_y, carrier_z_top + 2.52])
      cylinder(d = 2.2, h = 0.10, center = true, $fn = 24);

  // --- Female header rows supporting the horizontal ESP32 DevKit -----------
  for (hx = [-12.0, 12.0]) {
    color([0.032, 0.035, 0.042])
      translate([rear_big_x + hx, esp_y_center, carrier_z_top + esp_header_h / 2])
        cube([2.54, 45.0, esp_header_h], center = true);
    // Recessed socket contacts along the top of each strip.
    color([0.015, 0.017, 0.022])
      for (k = [-8 : 8])
        translate([rear_big_x + hx, esp_y_center + k * 2.54,
                   carrier_z_top + esp_header_h - 0.04])
          cube([1.4, 1.4, 0.12], center = true);
  }

  // --- ESP32 DevKit PCB, horizontal and parallel above carrier board --------
  esp_zc = esp_bottom_z + esp_t / 2;
  color([0.028, 0.033, 0.042])
    translate([rear_big_x, esp_y_center, esp_zc])
      cube([esp_w, esp_len, esp_t], center = true);

  // Gold castellated pads along both long edges.
  color([0.84, 0.67, 0.23])
    for (k = [-8 : 8], px = [-13.25, 13.25])
      translate([rear_big_x + px, esp_y_center + k * 2.54, esp_bottom_z + esp_t + 0.035])
        cube([0.92, 1.28, 0.07], center = true);

  // Antenna zone at the front edge (away from rear port edge), with meander.
  color([0.018, 0.021, 0.027])
    translate([rear_big_x, esp_y_center - 20.3, esp_bottom_z + esp_t + 0.025])
      cube([18.8, 9.2, 0.05], center = true);
  color([0.83, 0.65, 0.22]) {
    translate([rear_big_x, esp_y_center - 17.0, esp_bottom_z + esp_t + 0.065])
      cube([14.6, 0.42, 0.08], center = true);
    for (k = [0 : 4])
      translate([rear_big_x - 6.2 + k * 3.1, esp_y_center - 20.1,
                 esp_bottom_z + esp_t + 0.065])
        cube([0.42, 6.3, 0.08], center = true);
    translate([rear_big_x, esp_y_center - 23.3, esp_bottom_z + esp_t + 0.065])
      cube([14.6, 0.42, 0.08], center = true);
  }

  // Silver RF shield over the main module, toward the rear half.
  shield_y = esp_y_center + 5.0;
  color([0.70, 0.73, 0.77])
    translate([rear_big_x, shield_y, esp_bottom_z + esp_t + 1.20])
      cube([16.2, 16.0, 2.40], center = true);
  color([0.80, 0.83, 0.86])
    translate([rear_big_x, shield_y, esp_bottom_z + esp_t + 2.48])
      cube([15.2, 15.0, 0.18], center = true);
  color([0.37, 0.40, 0.44]) {
    translate([rear_big_x - 1.5, shield_y + 0.5, esp_bottom_z + esp_t + 2.60])
      cube([5.2, 0.42, 0.06], center = true);
    translate([rear_big_x - 0.8, shield_y - 1.2, esp_bottom_z + esp_t + 2.60])
      cube([6.6, 0.42, 0.06], center = true);
    translate([rear_big_x - 1.8, shield_y + 2.9, esp_bottom_z + esp_t + 2.60])
      cube([4.8, 0.42, 0.06], center = true);
  }

  // Small SMD integrated circuits and regulator between shield and USB edge.
  color([0.045, 0.050, 0.058]) {
    translate([rear_big_x + 4.5, esp_y_center + 17.0, esp_bottom_z + esp_t + 0.55])
      cube([3.6, 4.2, 1.05], center = true);
    translate([rear_big_x - 5.5, esp_y_center + 16.0, esp_bottom_z + esp_t + 0.42])
      cube([2.6, 2.0, 0.78], center = true);
    translate([rear_big_x - 8.5, esp_y_center - 12.0, esp_bottom_z + esp_t + 0.34])
      cube([2.0, 1.4, 0.62], center = true);
  }
  color([0.62, 0.65, 0.69])
    translate([rear_big_x + 4.5, esp_y_center + 17.0, esp_bottom_z + esp_t + 1.10])
      cube([2.8, 3.2, 0.12], center = true);

  // Two tactile buttons near the rear corners of the ESP32 DevKit.
  for (bx = [-8.8, 8.8]) {
    color([0.055, 0.060, 0.070])
      translate([rear_big_x + bx, esp_y_center + 20.0, esp_bottom_z + esp_t + 0.08])
        cube([4.3, 4.3, 0.16], center = true);
    color([0.70, 0.73, 0.77])
      translate([rear_big_x + bx, esp_y_center + 20.0, esp_bottom_z + esp_t + 0.85])
        cube([3.5, 3.5, 1.45], center = true);
    color([0.11, 0.12, 0.14])
      translate([rear_big_x + bx, esp_y_center + 20.0, esp_bottom_z + esp_t + 1.62])
        cube([2.4, 2.4, 0.24], center = true);
  }

  // Small micro-USB receptacle on the rear edge of the ESP32 DevKit.
  usb2_y = esp_y_center + esp_len / 2 + 0.65;
  color([0.69, 0.72, 0.76])
    translate([rear_big_x, usb2_y, esp_bottom_z + 1.00])
      cube([5.4, 2.2, 2.05], center = true);
  color([0.015, 0.018, 0.023])
    translate([rear_big_x, usb2_y + 1.12, esp_bottom_z + 1.00])
      cube([4.2, 0.08, 0.95], center = true);
}

/* ------------------------------- Assembly --------------------------------- */
module casing(show_lcd = true) {
  // Main body shell
  color([0.26, 0.30, 0.36]) body_shell();
  // Front bezel (dark) and display
  color([0.085, 0.095, 0.115]) bezel_ring();
  if (show_lcd) {
    lcd_module();
  }
  // Thin dark seam/gasket between body and removable lid
  color([0.055, 0.065, 0.08])
    translate([0, 0, H - lid_t - 0.35])
      rounded_prism_z(W + 0.16, D + 0.16, corner_r, 0.55);
  // Top lid, slightly lighter for visual separation
  color([0.31, 0.36, 0.43]) lid();
  // Screw heads (metallic)
  color([0.82, 0.84, 0.87]) screw_heads();
  // Rear grommet collar (rubber) and two outgoing cables
  color([0.08, 0.09, 0.10]) rear_collar();
  rear_cables();
  // Rear openings: DHT11 sensor and the horizontally mounted ESP32 board
  dht11_module();
  esp32_expansion_board();
}

casing();
