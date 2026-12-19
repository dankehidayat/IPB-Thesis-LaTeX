// casing.scad - Model parametrik casing EcoOffice (OpenSCAD 2021.01, satuan mm).
// Dimensi luar 183 x 115 x 62 mm; z = 0 di alas dan asal XY di tengah tapak.




$fn = 64; // Resolusi segmen untuk permukaan lengkung.

// Parameter utama dimensi luar dan ketebalan dinding.
W = 183; // Lebar luar (sumbu x).
D = 115; // Kedalaman luar (sumbu y).
H = 62; // Tinggi luar sampai permukaan tutup (sumbu z).
corner_r = 4; // Radius sudut vertikal badan casing.
wall = 2.5; // Tebal dinding samping.
floor_t = 2.5; // Tebal dinding dasar.
lid_t = 4.0; // Tebal tutup atas yang dapat dibuka.

// Sekrup tutup: posisi masuk dan ukuran kepala/ulir.
screw_inset = 10.0; // Jarak pusat sekrup dari tepi luar.
screw_clear_d = 3.2; // Diameter bebas batang sekrup.
screw_head_d = 6.4; // Diameter kepala sekrup.
screw_head_h = 1.2; // Tinggi kepala di atas tutup.
screw_recess_w = 4.6; // Panjang alur silang pada kepala.

// Bezel dan jendela LCD depan (kiri 27 + 71 + kanan 85 = 183 mm).
lcd_x_from_left = 27.0; // Jarak tepi kiri casing ke awal bezel LCD.
lcd_z_from_bottom = 16.0; // Jarak alas ke tepi bawah bezel LCD.
bezel_w = 71.0; // Lebar bezel LCD.
bezel_h = 30.0; // Tinggi bezel LCD.
bezel_r = 2.5; // Radius sudut bezel.
bezel_t = 3.0; // Bagian bezel yang menonjol di depan dinding.
bezel_embed = 1.0; // Bagian bezel yang tertanam ke dinding depan.
window_w = 61.0; // Lebar bukaan jendela LCD.
window_h = 20.0; // Tinggi bukaan jendela LCD.
window_r = 1.2; // Radius sudut jendela LCD.

// Dimensi bukaan belakang; tampak belakang dicerminkan pada sumbu x.
// Bukaan persegi kecil untuk badan biru DHT11 menghadap luar.
rear_rect_w = 17.0; // Lebar bukaan DHT11.
rear_rect_h = 14.0; // Tinggi bukaan DHT11.
rear_rect_x = 32.0; // Posisi x bukaan DHT11 pada koordinat badan.
rear_rect_z = 32.0; // Posisi z bukaan DHT11.

// Bukaan bulat kabel dengan collar karet untuk dua kabel keluar.
rear_hole_d = 18.0; // Diameter bukaan kabel.
rear_hole_x = -5.0; // Posisi x grommet kabel.
rear_hole_z = 32.0; // Posisi z grommet kabel.
rear_collar_d = 24.0; // Diameter luar collar karet.
rear_collar_t = 2.2; // Tebal collar karet.
cable_d = 5.8; // Diameter selubung kabel.

// Bukaan servis papan ekspansi; PCB horizontal menghadap ke belakang.
// Sisi belakang PCB membawa USB-C dan DC jack menghadap keluar.

rear_big_w = 47.0; // Lebar bukaan servis papan ekspansi.
rear_big_h = 23.0; // Tinggi bukaan servis papan ekspansi.
rear_big_x = -48.75; // Posisi x bukaan servis (di kiri tampak belakang).
rear_big_z = 25.0; // Posisi z pusat bukaan servis.

// Geometri PCB pembawa horizontal dan ESP32 yang ditumpuk paralel.
carrier_w = 66.0; // Lebar PCB pembawa.
carrier_d = 58.0; // Kedalaman PCB pembawa.
carrier_y_center = 25.0; // Pusat y PCB; ujung belakang berjarak 1 mm dari dinding dalam.
carrier_z_top = 18.0; // Tinggi permukaan atas PCB pembawa.
carrier_t = 1.6; // Tebal PCB pembawa.
esp_w = 28.0; // Lebar PCB ESP32 DevKit.
esp_len = 52.0; // Panjang PCB ESP32 DevKit.
esp_y_center = 24.0; // Pusat y PCB ESP32; rentang y -2 sampai 50 mm.
esp_header_h = 8.0; // Tinggi female header antara PCB pembawa dan ESP32.
esp_bottom_z = carrier_z_top + esp_header_h; // Ketinggian dasar PCB ESP32 di atas header.
esp_t = 1.6; // Tebal PCB ESP32.
port_usb_x = -34.6; // Posisi x port USB Type-C.
port_usb_z = carrier_z_top + 0.05 + 3.26 / 2; // Pusat z port USB-C di atas permukaan PCB.
port_dc_x = -62.8; // Posisi x jack DC barrel.
port_dc_z = carrier_z_top + 8.8 / 2; // Pusat z jack DC dari tinggi badan jack.
port_led_x = -29.5; // Posisi x LED indikator.
port_led_y = 42.0; // Posisi y LED agar tidak bertabrakan dengan USB-C.

// Dimensi boss sekrup internal pada keempat sudut.
boss_outer_d = 8.0; // Diameter luar boss.
boss_hole_d = 2.8; // Diameter lubang sekrup boss.

// Helper geometri bersama untuk badan, panel, dan bukaan.
module rounded_rect(w, h, r) { // Bangun persegi panjang dengan sudut membulat.
  offset(r = r) square([w - 2 * r, h - 2 * r], center = true); // Bentuk inti diperluas sebesar radius sudut.
}

// Prisma bersudut membulat di bidang XY, diekstrusi sepanjang +Z.
module rounded_prism_z(w, d, r, h, z0 = 0) { // Cangkang bersudut membulat dengan alas di z0.
  translate([0, 0, z0]) // Geser alas prisma ke ketinggian z0.
    linear_extrude(height = h) // Tebalkan profil setinggi h sepanjang sumbu Z.
      rounded_rect(w, d, r); // Pakai profil persegi panjang bersudut bulat.
}

// Bentuk XZ yang diekstrusi ke arah -Y dari y_back.
module front_extrude(w, h, r, cx, cz, y_back, depth) { // Buat tonjolan/tembusan pada dinding depan.
  translate([cx, y_back, cz]) // Pindahkan bidang gambar ke posisi cx, y_back, cz.
    rotate([90, 0, 0]) // Putar profil agar tegak di bidang XZ.
      linear_extrude(height = depth) // Beri kedalaman ekstrusi ke arah dalam casing.
        rounded_rect(w, h, r); // Profil bukaan persegi panjang bersudut bulat.
}

// Bentuk XZ yang diekstrusi ke arah +Y dari y_back.
module rear_extrude(w, h, r, cx, cz, y_back, depth) { // Buat fitur atau bukaan pada dinding belakang.
  translate([cx, y_back, cz]) // Pindahkan bidang gambar ke posisi cx, y_back, cz.
    rotate([-90, 0, 0]) // Putar profil agar tegak menghadap dinding belakang.
      linear_extrude(height = depth) // Beri kedalaman ekstrusi ke arah luar belakang.
        rounded_rect(w, h, r); // Profil bukaan persegi panjang bersudut bulat.
}

function lcd_cx() = -W / 2 + lcd_x_from_left + bezel_w / 2; // Pusat x susunan bezel dan jendela LCD.
function lcd_cz() = lcd_z_from_bottom + bezel_h / 2; // Pusat z susunan bezel dan jendela LCD.

// Badan casing: cangkang luar, boss sekrup, dan bukaan.
module body_solid() { // Badan utama tanpa rongga dan tanpa tutup.
  rounded_prism_z(W, D, corner_r, H - lid_t, 0); // Cetak prisma luar setinggi dinding sampai batas tutup.
}

module body_with_bosses() { // Badan dengan empat boss sekrup di dalam sudut.
  union() { // Gabungkan badan utama dengan keempat boss.
    body_solid(); // Pakai geometri badan tertutup sebagai dasar.
// Empat boss silinder berlubang untuk sekrup tutup.
    for (sx = [-1, 1], sy = [-1, 1]) { // Iterasi keempat kombinasi sudut x dan y.
      translate([sx * (W / 2 - screw_inset), sy * (D / 2 - screw_inset), floor_t]) // Tempatkan boss di sudut dalam sesuai inset sekrup.
        difference() { // Kurangi silinder luar boss dengan lubang sekrupnya.
          cylinder(d = boss_outer_d, h = H - lid_t - floor_t); // Volume luar boss dari lantai sampai bawah tutup.
          translate([0, 0, -0.1]) // Geser silinder pemotong ke bawah agar menembus rapat.
            cylinder(d = boss_hole_d, h = H - lid_t - floor_t + 0.2); // Lubang sekrup di tengah boss.
        }
    }
  }
}

module rear_cutouts() { // Kumpulan bukaan pada dinding belakang.
  rear_extrude(rear_rect_w, rear_rect_h, 0.8, // Potong bukaan persegi untuk DHT11 menembus dinding.
               rear_rect_x, rear_rect_z, D / 2 - wall - 1, wall + 2); // Pusat bukaan DHT11 dan rentang y dari dinding dalam ke luar.
  rear_extrude(rear_big_w, rear_big_h, 1.2, // Potong bukaan servis panjang untuk papan ekspansi.
               rear_big_x, rear_big_z, D / 2 - wall - 1, wall + 2); // Pusat bukaan servis dan rentang ekstrusi melalui dinding.
  translate([rear_hole_x, D / 2 - wall - 1, rear_hole_z]) // Posisikan pusat bukaan bulat grommet kabel.
    rotate([-90, 0, 0]) // Arahkan sumbu silinder menembus dinding belakang.
      cylinder(d = rear_hole_d, h = wall + 2); // Silinder pemotong lubang kabel.
}

module body_shell() { // Cangkang badan lengkap: rongga, jendela LCD, dan semua bukaan.
  difference() { // Kurangi badan pejal dengan rongga dan bukaan.
    body_with_bosses(); // Badan dasar yang sudah memiliki boss sekrup.
// Rongga utama di dalam dinding dan di bawah tutup.
    translate([0, 0, floor_t]) // Mulai rongga dari ketinggian lantai dasar.
      linear_extrude(height = H - lid_t - floor_t + 0.2) // Ekstrusi rongga setinggi ruang dalam.
        rounded_rect(W - 2 * wall, D - 2 * wall, max(corner_r - wall, 0.6)); // Ukuran rongga mengikuti dinding dan sudut luar.
// Jendela LCD menembus dinding depan.
    front_extrude(window_w, window_h, window_r, // Bentuk dan posisikan bukaan jendela LCD di depan.
                  lcd_cx(), lcd_cz(), -D / 2 + wall + 0.5, wall + 2.0); // Pusat jendela LCD dan rentang ekstrusi melewati dinding depan.
// Potong semua bukaan dinding belakang.
    rear_cutouts(); // Terapkan bukaan DHT11, servis, dan kabel.
// Lubang bebas sekrup sejajar dengan boss dan tutup.
    for (sx = [-1, 1], sy = [-1, 1]) // Iterasi empat posisi sudut sekrup.
      translate([sx * (W / 2 - screw_inset), sy * (D / 2 - screw_inset), -0.1]) // Posisikan sumbu lubang di tiap sudut.
        cylinder(d = screw_clear_d, h = H - lid_t + 0.2); // Bor lubang bebas sekrup setinggi badan.
  }
}

// Bezel, modul LCD 16x2 menyala, dan tutup atas.
module bezel_ring() { // Bingkai bezel depan dengan bukaan jendela LCD.
  difference() { // Kurangi cincin bezel dengan bukaan jendela.
    front_extrude(bezel_w, bezel_h, bezel_r, // Tonjolkan badan bezel ke depan casing.
                  lcd_cx(), lcd_cz(), -D / 2 + bezel_embed, // Pusat bezel dan kedalaman dari dinding hingga muka bezel.
                  bezel_t + bezel_embed); // Tambahkan ketebalan dan bagian yang tertanam.
    front_extrude(window_w, window_h, window_r, // Bentuk bukaan jendela di dalam bezel.
                  lcd_cx(), lcd_cz(), -D / 2 + bezel_embed + 1.5, // Pusat jendela dan posisi mulai dari dalam bezel.
                  bezel_t + bezel_embed + 2.0); // Kedalaman bukaan melewati seluruh bezel.
  }
}

module lcd_module() { // Susunan LCD 16x2 menyala: kaca, backlight biru, dan teks boot.
// Lapisan kaca gelap pengisi jendela di belakang bezel.
  color([0.018, 0.055, 0.082]) // Warna biru arang untuk kaca LCD.
    translate([lcd_cx(), -D / 2 + 1.55, lcd_cz()]) // Letakkan kaca sedikit di belakang muka depan.
      cube([window_w + 5, 1.2, window_h + 5], center = true); // Ukuran kaca menutup rapat di belakang jendela.
// Panel backlight biru yang menyala.
  color([0.02, 0.80, 1.00]) // Biru terang untuk bidang backlight.
    translate([lcd_cx(), -D / 2 + 0.95, lcd_cz()]) // Posisikan panel di depan kaca.
      cube([window_w - 4, 0.45, window_h - 4], center = true); // Bidang backlight sedikit lebih kecil dari jendela.
// Lapisan glow lembut di permukaan kristal cair.
  color([0.55, 0.93, 1.00]) // Cyan pucat untuk inti cahaya.
    translate([lcd_cx(), -D / 2 + 0.72, lcd_cz()]) // Letakkan glow di depan panel backlight.
      cube([window_w - 8, 0.08, window_h - 6], center = true); // Glow lebih kecil lagi agar tepi tetap gelap.
// Dua baris karakter putih sesuai layar boot firmware.
  color([1.0, 1.0, 1.0]) // Putih penuh untuk teks LCD.
    translate([lcd_cx(), -D / 2 + 0.68, lcd_cz()]) // Posisikan bidang teks di depan glow.
      rotate([90, 0, 0]) { // Orientasikan teks menghadap pembaca di depan.
        translate([0, 3.3, 0]) // Baris atas diturunkan sejauh 3,3 mm.
          linear_extrude(height = 0.09, convexity = 4) // Tebalkan huruf sedikit agar terbaca jelas.
            text("EcoOffice", size = 3.9, // Tulis nama sistem EcoOffice pada baris pertama.
                 font = "Liberation Mono:style=Bold", // Gunakan font monospaced tebal agar mirip LCD karakter.
                 halign = "center", valign = "center"); // Posisikan teks tepat di tengah kolom dan baris.
        translate([0, -3.3, 0]) // Baris kedua ditempatkan 3,3 mm di bawah pusat.
          linear_extrude(height = 0.09, convexity = 4) // Tebalkan huruf baris kedua.
            text("By Danke Hidayat", size = 3.9, // Tulis nama pembuat pada baris kedua.
                 font = "Liberation Mono:style=Bold", // Konsistenkan font dengan baris pertama.
                 halign = "center", valign = "center"); // Konsistenkan perataan tengah.
      }
}

// Tutup atas, sekrup, serta aksesori belakang.
module lid_solid() { // Geometri pejal tutup atas.
  rounded_prism_z(W, D, corner_r, lid_t, H - lid_t); // Cetak tutup setebal lid_t pada posisi puncak casing.
}

module lid() { // Tutup atas dengan empat lubang sekrup.
  difference() { // Kurangi tutup pejal dengan lubang sekrup.
    lid_solid(); // Gunakan bentuk tutup pejal sebagai dasar.
// Lubang bersih untuk keempat sekrup sudut.
    for (sx = [-1, 1], sy = [-1, 1]) // Ulangi untuk empat posisi sudut sekrup.
      translate([sx * (W / 2 - screw_inset), sy * (D / 2 - screw_inset), H - lid_t - 0.1]) // Posisikan sumbu bor di sudut tutup.
        cylinder(d = screw_clear_d, h = lid_t + 0.2); // Bor menembus seluruh tebal tutup.
  }
}

module screw_heads() { // Empat kepala sekrup logam di atas tutup.
  for (sx = [-1, 1], sy = [-1, 1]) // Iterasi empat sudut sekrup.
    translate([sx * (W / 2 - screw_inset), sy * (D / 2 - screw_inset), H - 0.3]) { // Letakkan kepala sekrup di permukaan tutup.

      cylinder(d = screw_head_d, h = screw_head_h); // Bentuk kepala bulat dengan diameter screw_head_d.
// Alur silang gelap di permukaan kepala sekrup.
      translate([0, 0, screw_head_h - 0.05]) { // Pindahkan bidang alur ke puncak kepala.
        cube([screw_recess_w, 1.1, 0.18], center = true); // Satu batang alur horizontal.
        cube([1.1, screw_recess_w, 0.18], center = true); // Satu batang alur vertikal membentuk silang.
      }
    }
}

// Aksesori belakang: collar kabel, kabel, DHT11, dan papan ekspansi.
module rear_collar() { // Collar karet pengarah dua kabel di bukaan bulat belakang.
  translate([rear_hole_x, D / 2 - 0.3, rear_hole_z]) // Posisikan collar di pusat bukaan kabel.
    rotate([-90, 0, 0]) // Arahkan cincin keluar menembus dinding.
      difference() { // Kurangi cincin luar dengan lubang dalamnya.
        cylinder(d = rear_collar_d, h = rear_collar_t + 0.3); // Silinder luar collar karet.
        translate([0, 0, -0.1]) // Geser pemotong tepat di belakang muka collar.
          cylinder(d = rear_hole_d, h = rear_collar_t + 0.5); // Lubang dalam collar tempat kabel lewat.
      }
}

// Dua kabel keluar dari grommet: suplai terminal dan suplai langsung.
// Kedua kabel melengkung turun lembut di luar casing.
function curve_point(t, x, r) = [ // Hitung titik kurva Bezier pangkat dua untuk jalur kabel.
  x, // Koordinat x tetap sepanjang jalur kabel.
  pow(1 - t, 2) * 48 + 2 * (1 - t) * t * 60 + pow(t, 2) * 63, // Koordinat y membungkuk keluar belakang 48 ke 63 mm.
  pow(1 - t, 2) * rear_hole_z + 2 * (1 - t) * t * rear_hole_z + pow(t, 2) * 20 // Koordinat z turun dari bukaan 32 ke 20 mm.
];

module rear_cables() { // Dua selubung kabel yang menyatu mengikuti kurva.
  n = 12; // Jumlah segmen hull tiap kabel.
  r = cable_d / 2; // Radius selubung dari diameter kabel.
  for (dx = [-4.2, 4.2]) { // Dua kabel dipisahkan 4,2 mm ke kiri dan kanan pusat.
    x = rear_hole_x + dx; // Posisikan x tiap kabel terhadap pusat grommet.
// Warna jaket sedikit berbeda agar dua kabel mudah dibedakan.
    c = dx < 0 ? [0.035, 0.040, 0.047] : [0.070, 0.078, 0.088]; // Pilih warna gelap untuk kiri dan abu lebih terang untuk kanan.
    color(c) // Terapkan warna jaket kabel.
      for (i = [0 : n - 1]) // Bangun tabung dari segmen-segmen berurutan.
        hull() { // Sambungkan dua bola berdekatan menjadi segmen kabel.
          translate(curve_point(i / n, x, r)) sphere(r = r, $fn = 24); // Bola awal segmen pada titik kurva i.
          translate(curve_point((i + 1) / n, x, r)) sphere(r = r, $fn = 24); // Bola akhir segmen pada titik kurva i+1.
        }
  }
}



module dht11_module() { // Modul DHT11 lengkap dengan flange internal dan kisi keluar.
// Flange/PCB penopang di dalam dinding.
  color([0.055, 0.25, 0.42]) // Biru tua untuk pelat penopang.
    translate([rear_rect_x, D / 2 - wall - 3.6, rear_rect_z]) // Letakkan flange sedikit di belakang dinding.
      cube([23.0, 1.2, 19.0], center = true); // Ukuran flange lebih besar dari badan sensor.
// Badan plastik biru 15,5 x 12 mm, tebal 5,5 mm, masuk 0,4 mm.
  color([0.12, 0.50, 0.87]) // Biru terang untuk rumah plastik DHT11.
    translate([rear_rect_x, D / 2 - 0.4 - 2.75, rear_rect_z]) // Posisikan badan sensor di bukaan.
      cube([15.5, 5.5, 12.0], center = true); // Dimensi badan sensor sesuai datasheet.
// Kisi ventilasi 3 kolom x 4 baris di muka luar.
  color([0.015, 0.055, 0.10]) // Biru sangat gelap untuk celah kisi.
    translate([rear_rect_x, D / 2 - 0.35, rear_rect_z]) // Letakkan kisi di muka luar badan sensor.
      for (gx = [-4.2, 0, 4.2], gz = [-3.9, -1.3, 1.3, 3.9]) // Iterasi posisi kolom dan baris celah udara.
        translate([gx, 0, gz]) // Pindahkan tiap celah ke koordinat lokalnya.
          cube([2.1, 0.18, 1.25], center = true); // Ukuran satu celah ventilasi.
}

// Papan ekspansi tampak dari bukaan belakang dengan PCB pembawa horizontal.
// Sisi belakang PCB membawa USB-C dan DC jack menghadap keluar.
// ESP32 DevKit ditumpuk horizontal di atas dua baris female header.
// Susunan ini mengikuti prototipe nyata, bukan papan vertikal.

module esp32_expansion_board() { // Papan ekspansi horizontal: PCB pembawa, USB-C, DC jack, dan ESP32 di atas header.
  pcb_b = carrier_z_top - carrier_t; // Ketinggian bawah PCB pembawa.
  y_wall = D / 2; // Posisi muka dinding belakang.

// PCB pembawa horizontal dengan silkscreen dan SMD dekat tepi belakang.
  color([0.040, 0.045, 0.055]) // Warna hijau sangat gelap/abu untuk PCB pembawa.
    translate([rear_big_x, carrier_y_center, pcb_b + carrier_t / 2]) // Pusatkan PCB horizontal di dalam casing.
      cube([carrier_w, carrier_d, carrier_t], center = true); // Dimensi PCB pembawa 66 x 58 x 1,6 mm.

// Bingkai silkscreen dan tanda pad pada permukaan atas PCB.
  color([0.63, 0.67, 0.72]) { // Putih keabu-abuan untuk sablon.
    translate([rear_big_x, carrier_y_center - 1.5, carrier_z_top + 0.025]) // Garis sablon melintang dekat tepi belakang.
      cube([57.0, 0.32, 0.05], center = true); // Dimensi garis silkscreen pertama.
    translate([rear_big_x, carrier_y_center + 23.0, carrier_z_top + 0.025]) // Garis sablon kedua lebih ke belakang.
      cube([38.0, 0.32, 0.05], center = true); // Dimensi garis silkscreen kedua.
    translate([rear_big_x + 28.0, carrier_y_center - 1.5, carrier_z_top + 0.025]) // Garis sablon memanjang di sisi kanan.
      cube([0.32, 49.5, 0.05], center = true); // Dimensi garis silkscreen memanjang.
  }
  color([0.76, 0.61, 0.23]) // Emas untuk pad sudut PCB pembawa.
    for (sx = [-1, 1], sy = [-1, 1]) // Empat kombinasi sudut untuk pad.
      translate([rear_big_x + sx * 28.0, carrier_y_center + sy * 22.5 - 2.5, // Posisikan pad di sudut PCB.
                 carrier_z_top + 0.04]) // Letakkan pad di permukaan atas PCB.
        cube([1.0, 1.0, 0.07], center = true); // Ukuran satu pad emas.

// Beberapa komponen SMD kecil pada PCB dekat tepi belakang.
  color([0.045, 0.048, 0.055]) { // Hitam untuk badan komponen SMD.
    translate([-42.0, 46.5, carrier_z_top + 0.55]) // Posisikan IC SMD pertama dekat bukaan.
      cube([3.0, 2.4, 1.05], center = true); // Dimensi IC SMD pertama.
    translate([-50.0, 49.5, carrier_z_top + 0.40]) // Posisikan IC SMD kedua.
      cube([2.1, 1.5, 0.75], center = true); // Dimensi IC SMD kedua.
    translate([-38.5, 50.0, carrier_z_top + 0.32]) // Posisikan komponen SMD ketiga.
      cube([1.5, 1.1, 0.60], center = true); // Dimensi komponen SMD ketiga.
  }
  color([0.66, 0.68, 0.72]) { // Metal untuk kaki/terminal komponen SMD.
    translate([-42.0, 46.5, carrier_z_top + 1.10]) // Terminal pertama di atas IC pertama.
      cube([2.4, 1.8, 0.12], center = true); // Ukuran terminal pertama.
    translate([-50.0, 49.5, carrier_z_top + 0.82]) // Terminal kedua di atas IC kedua.
      cube([1.6, 1.1, 0.10], center = true); // Ukuran terminal kedua.
  }

// Receptacle USB Type-C di sisi kiri tepi belakang, menghadap keluar.
  usb_shell_len = 9.0; // Panjang selongsong logam searah sumbu y.
  usb_front = y_wall + 0.35; // Muka depan port sedikit menonjol dari dinding (+) 0,35 mm.
  usb_yc = usb_front - usb_shell_len / 2; // Pusat y selongsong dihitung dari muka depan.
// Penopang plastik gelap di belakang selongsong logam.
  color([0.050, 0.055, 0.065]) // Hitam untuk dudukan plastik USB-C.
    translate([port_usb_x, usb_yc - 2.0, port_usb_z - 0.05]) // Posisikan dudukan di belakang port.
      cube([8.4, 5.2, 2.6], center = true); // Dimensi dudukan USB-C.
// Selongsong logam kapsul 8,94 x 3,26 mm dari dua silinder.
  color([0.70, 0.73, 0.77]) // Abu terang untuk selongsong logam.
    hull() { // Satukan kedua silinder menjadi kapsul.
      for (px = [-2.84, 2.84]) // Dua pusat silinder di ujung kiri dan kanan kapsul.
        translate([port_usb_x + px, usb_yc, port_usb_z]) // Posisikan tiap silinder di sumbu port.
          rotate([-90, 0, 0]) // Arahkan sumbu silinder sepanjang y.
            cylinder(d = 3.26, h = usb_shell_len, center = true, $fn = 48); // Volume logam selongsong USB-C.
    }
// Bukaan gelap dan lidah tengah menghadap keluar (+Y).
  color([0.014, 0.017, 0.022]) // Hitam pekat untuk rongga port.
    hull() { // Bentuk celah kapsul gelap dari dua silinder.
      for (px = [-2.62, 2.62]) // Dua pusat celah sesuai lebar internal port.
        translate([port_usb_x + px, usb_front + 0.028, port_usb_z]) // Letakkan celah sedikit di depan muka selongsong.
          rotate([-90, 0, 0]) // Arahkan silinder pemotong sepanjang y.
            cylinder(d = 2.25, h = 0.06, center = true, $fn = 32); // Volume celah gelap port.
    }
  color([0.66, 0.69, 0.73]) // Logam terang untuk lidah kontak tengah.
    translate([port_usb_x, usb_front + 0.055, port_usb_z - 0.06]) // Posisikan lidah di tengah celah USB-C.
      cube([5.1, 0.10, 0.50], center = true); // Dimensi lidah kontak.
// Kaki solder pada kedua sisi dudukan selongsong.
  color([0.68, 0.71, 0.75]) // Abu metalik untuk kaki solder.
    for (px = [-4.7, 4.7], py = [49.3, 52.2]) // Iterasi dua sisi x dan dua posisi y kaki solder.
      translate([port_usb_x + px, py, carrier_z_top + 0.28]) // Posisikan kaki di atas PCB pembawa.
        cube([1.1, 1.0, 0.5], center = true); // Ukuran satu kaki solder.

// Jack DC barrel di sisi kanan baris port belakang.
  dc_w = 11.5; // Lebar rumah jack DC.
  dc_h = 8.8; // Tinggi rumah jack DC.
  dc_depth = 10.5; // Kedalaman rumah jack searah y.
  dc_front = y_wall + 0.28; // Muka jack sedikit menonjol dari dinding (+) 0,28 mm.
  dc_back = dc_front - dc_depth; // Posisi belakang rumah jack dihitung dari muka depan.
  color([0.072, 0.077, 0.090]) // Hitam untuk rumah jack DC.
    rear_extrude(dc_w, dc_h, 2.2, port_dc_x, port_dc_z, // Bentuk rumah jack DC bersudut membulat.
                 dc_back, dc_depth - 0.30); // Pusat jack dan kedalaman dari belakang hingga muka.
// Ring collar depan, lubang gelap, dan pin logam tengah.
  color([0.060, 0.065, 0.078]) // Bentuk cincin collar melalui selisih dua silinder.
    difference() { // Hitam untuk ring collar jack.
      translate([port_dc_x, dc_front - 0.10, port_dc_z]) // Buat cincin dengan mengurangi silinder tengah.
        rotate([-90, 0, 0]) // Posisikan ring sedikit di belakang muka jack.
          cylinder(d = 9.2, h = 0.50, center = true, $fn = 64); // Arahkan ring sepanjang y menghadap luar.
      translate([port_dc_x, dc_front - 0.10, port_dc_z]) // Diameter luar collar jack DC.
        rotate([-90, 0, 0]) // Pindahkan pusat silinder pemotong ring.
          cylinder(d = 5.6, h = 1.20, center = true, $fn = 56); // Sumbu pemotong sejajar y.
    }
  color([0.012, 0.014, 0.018]) // Hitam untuk cakram rongga jack DC.
    translate([port_dc_x, dc_front - 0.26, port_dc_z]) // Hitam untuk rongga dalam jack DC.
      rotate([-90, 0, 0]) // Posisikan cakram gelap di belakang ring.
        cylinder(d = 5.58, h = 0.10, center = true, $fn = 56); // Arahkan cakram sejajar bidang XZ.
  color([0.73, 0.76, 0.80]) // Bidang rongga gelap jack.
    translate([port_dc_x, dc_front - 0.05, port_dc_z]) // Perak untuk pin pusat jack.
      rotate([-90, 0, 0]) // Letakkan pin di tengah rongga jack.
        cylinder(d = 2.0, h = 0.50, center = true, $fn = 32); // Arahkan pin sepanjang y menuju luar.

// Dua kapasitor elektrolitik vertikal di dekat jack DC.
  for (cap = [[-68.5, 43.5, 4.6, 7.0], [-64.0, 47.0, 4.0, 6.2]], i = [0 : 1]) { // Iterasi dua posisi/diameter/tinggi kapasitor.
    cx = cap[0]; cy = cap[1]; cd = cap[2]; ch = cap[3]; // Ekstrak parameter kapasitor dari daftar.
    color([0.030, 0.050, 0.075]) // Biru sangat gelap untuk selubung kapasitor.
      translate([cx, cy, carrier_z_top + ch / 2]) // Posisikan kapasitor vertikal di atas PCB.
        cylinder(d = cd, h = ch, center = true, $fn = 48); // Tabung badan kapasitor.
    color([0.72, 0.75, 0.79]) // Perak untuk tutup atas kapasitor.
      translate([cx, cy, carrier_z_top + ch + 0.10]) // Letakkan tutup sedikit di atas badan kapasitor.
        cylinder(d = cd - 0.35, h = 0.22, center = true, $fn = 48); // Bidang logam tutup kapasitor.
    color([0.24, 0.26, 0.30]) // Abu gelap untuk tanda polaritas.
      translate([cx, cy, carrier_z_top + ch + 0.22]) // Posisikan tanda di atas tutup kapasitor.
        cube([cd * 0.50, 0.28, 0.04], center = true); // Potongan kecil penanda polaritas.
  }

// Jumper kuning pada header vertikal dekat USB-C.
  jx = -36.0; // Posisi x jumper agar terlihat di bukaan.
  jy = 46.5; // Posisi y jumper di atas PCB.
  color([0.035, 0.038, 0.045]) // Hitam untuk dudukan header.
    translate([jx, jy, carrier_z_top + 1.2]) // Posisikan dudukan header di atas PCB.
      cube([6.4, 2.8, 2.4], center = true); // Ukuran blok dudukan header.
  color([0.64, 0.57, 0.30]) // Emas untuk pin header.
    for (px = [-1.9, 1.9]) // Dua pin sejajar di kiri dan kanan dudukan.
      translate([jx + px, jy, carrier_z_top + 3.0]) // Posisikan tiap pin di atas dudukan.
        cylinder(d = 0.65, h = 4.0, center = true, $fn = 16); // Batang pin vertikal.
  color([0.93, 0.78, 0.10]) { // Kuning mencolok untuk tutup jumper.
    translate([jx, jy, carrier_z_top + 5.0]) // Letakkan badan jumper di puncak pin.
      cube([4.5, 3.3, 4.7], center = true); // Ukuran badan plastik jumper.
    translate([jx, jy, carrier_z_top + 7.42]) // Posisikan bagian atas jumper.
      cube([3.5, 2.3, 0.35], center = true); // Tonjolan tipis penutup atas jumper.
  }

// LED indikator merah pada permukaan atas PCB pembawa.
  color([0.040, 0.043, 0.050]) // Hitam untuk rumah LED.
    translate([port_led_x, port_led_y, carrier_z_top + 0.25]) // Posisikan LED dekat tepi belakang.
      cylinder(d = 4.4, h = 0.50, center = true, $fn = 32); // Cincin dasar LED.
  color([0.86, 0.10, 0.07]) // Merah untuk lensa LED.
    translate([port_led_x, port_led_y, carrier_z_top + 1.35]) // Posisikan lensa di atas dasar.
      cylinder(d = 3.0, h = 2.3, center = true, $fn = 32); // Badan lensa LED.
  color([1.00, 0.32, 0.22]) // Merah terang untuk puncak lensa.
    translate([port_led_x, port_led_y, carrier_z_top + 2.52]) // Posisikan puncak lensa cahaya.
      cylinder(d = 2.2, h = 0.10, center = true, $fn = 24); // Bidang puncak LED.

// Dua baris female header penopang ESP32 horizontal.
  for (hx = [-12.0, 12.0]) { // Iterasi dua baris header di kiri dan kanan pusat PCB.
    color([0.032, 0.035, 0.042]) // Hitam untuk blok header.
      translate([rear_big_x + hx, esp_y_center, carrier_z_top + esp_header_h / 2]) // Posisikan blok header di atas PCB pembawa.
        cube([2.54, 45.0, esp_header_h], center = true); // Dimensi blok header 2,54 x 45 x 8 mm.
// Kontak soket tersembunyi di sepanjang bagian atas header.
    color([0.015, 0.017, 0.022]) // Hitam pekat untuk celah kontak.
      for (k = [-8 : 8]) // 17 slot kontak dengan jarak 2,54 mm.
        translate([rear_big_x + hx, esp_y_center + k * 2.54, // Posisikan slot sepanjang baris header.
                   carrier_z_top + esp_header_h - 0.04]) // Letakkan slot sedikit di bawah permukaan header.
          cube([1.4, 1.4, 0.12], center = true); // Ukuran satu slot kontak.
  }

// PCB ESP32 DevKit horizontal, sejajar dan bertumpu pada kedua header.
  esp_zc = esp_bottom_z + esp_t / 2; // Ketinggian pusat PCB ESP32 dihitung dari dasar + tebal.
  color([0.028, 0.033, 0.042]) // Hitam untuk PCB ESP32.
    translate([rear_big_x, esp_y_center, esp_zc]) // Letakkan PCB ESP32 tepat di atas header.
      cube([esp_w, esp_len, esp_t], center = true); // Dimensi PCB ESP32 28 x 52 x 1,6 mm.

// Pad castellated emas di kedua sisi panjang PCB ESP32.
  color([0.84, 0.67, 0.23]) // Emas untuk pad kontak.
    for (k = [-8 : 8], px = [-13.25, 13.25]) // Iterasi 17 posisi memanjang dan dua sisi lebar.
      translate([rear_big_x + px, esp_y_center + k * 2.54, esp_bottom_z + esp_t + 0.035]) // Posisikan tiap pad di tepi atas PCB.
        cube([0.92, 1.28, 0.07], center = true); // Ukuran satu pad castellated.

// Zona antena di tepi depan (jauh dari port), dengan jalur meander.
  color([0.018, 0.021, 0.027]) // Hitam pekat untuk area antena.
    translate([rear_big_x, esp_y_center - 20.3, esp_bottom_z + esp_t + 0.025]) // Posisikan bidang antena di tepi depan PCB ESP32.
      cube([18.8, 9.2, 0.05], center = true); // Ukuran bidang antena.
  color([0.83, 0.65, 0.22]) { // Emas untuk jalur antena.
    translate([rear_big_x, esp_y_center - 17.0, esp_bottom_z + esp_t + 0.065]) // Posisikan segmen meander pertama.
      cube([14.6, 0.42, 0.08], center = true); // Jalur antena horizontal pertama.
    for (k = [0 : 4]) // Lima segmen vertikal meander.
      translate([rear_big_x - 6.2 + k * 3.1, esp_y_center - 20.1, // Posisikan tiap segmen meander.
                 esp_bottom_z + esp_t + 0.065]) // Letakkan segmen di permukaan antena.
        cube([0.42, 6.3, 0.08], center = true); // Ukuran segmen vertikal meander.
    translate([rear_big_x, esp_y_center - 23.3, esp_bottom_z + esp_t + 0.065]) // Posisikan segmen meander penutup.
      cube([14.6, 0.42, 0.08], center = true); // Jalur antena horizontal penutup.
  }

// Pelindung RF logam di atas modul utama dekat sisi belakang.
  shield_y = esp_y_center + 5.0; // Posisikan pelindung RF dekat tengah belakang PCB.
  color([0.70, 0.73, 0.77]) // Perak untuk pelindung RF.
    translate([rear_big_x, shield_y, esp_bottom_z + esp_t + 1.20]) // Letakkan pelindung RF di atas PCB.
      cube([16.2, 16.0, 2.40], center = true); // Dimensi pelindung RF.
  color([0.80, 0.83, 0.86]) // Perak lebih terang untuk penutup atas pelindung.
    translate([rear_big_x, shield_y, esp_bottom_z + esp_t + 2.48]) // Letakkan penutup tipis di atas pelindung.
      cube([15.2, 15.0, 0.18], center = true); // Dimensi penutup pelindung.
  color([0.37, 0.40, 0.44]) { // Abu gelap untuk tulisan/laser marking pelindung.
    translate([rear_big_x - 1.5, shield_y + 0.5, esp_bottom_z + esp_t + 2.60]) // Posisikan baris marking pertama.
      cube([5.2, 0.42, 0.06], center = true); // Ukuran baris marking pertama.
    translate([rear_big_x - 0.8, shield_y - 1.2, esp_bottom_z + esp_t + 2.60]) // Posisikan baris marking kedua.
      cube([6.6, 0.42, 0.06], center = true); // Ukuran baris marking kedua.
    translate([rear_big_x - 1.8, shield_y + 2.9, esp_bottom_z + esp_t + 2.60]) // Posisikan baris marking ketiga.
      cube([4.8, 0.42, 0.06], center = true); // Ukuran baris marking ketiga.
  }

// IC SMD kecil dan regulator di antara pelindung dan tepi USB.
  color([0.045, 0.050, 0.058]) { // Hitam untuk badan IC SMD.
    translate([rear_big_x + 4.5, esp_y_center + 17.0, esp_bottom_z + esp_t + 0.55]) // Posisikan IC pertama di atas PCB ESP32.
      cube([3.6, 4.2, 1.05], center = true); // Dimensi IC pertama.
    translate([rear_big_x - 5.5, esp_y_center + 16.0, esp_bottom_z + esp_t + 0.42]) // Posisikan IC kedua.
      cube([2.6, 2.0, 0.78], center = true); // Dimensi IC kedua.
    translate([rear_big_x - 8.5, esp_y_center - 12.0, esp_bottom_z + esp_t + 0.34]) // Posisikan komponen SMD ketiga.
      cube([2.0, 1.4, 0.62], center = true); // Dimensi komponen SMD ketiga.
  }
  color([0.62, 0.65, 0.69]) // Perak untuk kaki IC.
    translate([rear_big_x + 4.5, esp_y_center + 17.0, esp_bottom_z + esp_t + 1.10]) // Posisikan kaki IC pertama.
      cube([2.8, 3.2, 0.12], center = true); // Dimensi kaki IC.

// Dua tombol tactile di dekat sudut belakang PCB ESP32.
  for (bx = [-8.8, 8.8]) { // Iterasi dua posisi x tombol.
    color([0.055, 0.060, 0.070]) // Hitam untuk alas tombol.
      translate([rear_big_x + bx, esp_y_center + 20.0, esp_bottom_z + esp_t + 0.08]) // Posisikan alas tombol di atas PCB.
        cube([4.3, 4.3, 0.16], center = true); // Dimensi alas tombol.
    color([0.70, 0.73, 0.77]) // Perak untuk badan tombol.
      translate([rear_big_x + bx, esp_y_center + 20.0, esp_bottom_z + esp_t + 0.85]) // Posisikan badan tombol di atas alas.
        cube([3.5, 3.5, 1.45], center = true); // Dimensi badan tombol.
    color([0.11, 0.12, 0.14]) // Abu gelap untuk penutup tombol.
      translate([rear_big_x + bx, esp_y_center + 20.0, esp_bottom_z + esp_t + 1.62]) // Letakkan penutup tombol di puncak.
        cube([2.4, 2.4, 0.24], center = true); // Ukuran penutup tekan.
  }

// Receptacle micro-USB kecil di tepi belakang PCB ESP32.
  usb2_y = esp_y_center + esp_len / 2 + 0.65; // Pusat y micro-USB dihitung dari tepi belakang PCB.
  color([0.69, 0.72, 0.76]) // Perak untuk selongsong micro-USB.
    translate([rear_big_x, usb2_y, esp_bottom_z + 1.00]) // Posisikan micro-USB di tepi belakang.
      cube([5.4, 2.2, 2.05], center = true); // Ukuran selongsong micro-USB.
  color([0.015, 0.018, 0.023]) // Hitam untuk mulut micro-USB.
    translate([rear_big_x, usb2_y + 1.12, esp_bottom_z + 1.00]) // Letakkan celah mulut di muka belakang.
      cube([4.2, 0.08, 0.95], center = true); // Dimensi celah micro-USB.
}

// Perakitan akhir semua komponen menjadi casing utuh.
module casing(show_lcd = true) { // Rakit casing; LCD dapat disembunyikan lewat show_lcd=false.
// Cangkang badan utama.
  color([0.26, 0.30, 0.36]) body_shell(); // Abu kebiruan untuk badan casing.
// Bezel depan gelap dan layar LCD menyala.
  color([0.085, 0.095, 0.115]) bezel_ring(); // Arang gelap untuk bezel.
  if (show_lcd) { // LCD hanya ditambahkan bila show_lcd aktif.
    lcd_module(); // Panggil modul LCD 16x2 menyala.
  }
// Celah gelap tipis sebagai gasket antara badan dan tutup.
  color([0.055, 0.065, 0.08]) // Hitam untuk gasket.
    translate([0, 0, H - lid_t - 0.35]) // Letakkan gasket tepat di bawah tutup.
      rounded_prism_z(W + 0.16, D + 0.16, corner_r, 0.55); // Bidang tipis gasket lebih lebar sedikit dari badan.
// Tutup atas sedikit lebih terang agar batas terlihat.
  color([0.31, 0.36, 0.43]) lid(); // Biru abu-abu terang untuk tutup.
// Kepala sekrup logam di dataran tutup.
  color([0.82, 0.84, 0.87]) screw_heads(); // Perak terang untuk sekrup.
// Collar karet dan dua kabel keluar dari belakang.
  color([0.08, 0.09, 0.10]) rear_collar(); // Hitam untuk collar karet.
  rear_cables(); // Gambar dua kabel melengkung keluar.
// Bukaan belakang: sensor DHT11 dan papan ekspansi horizontal.
  dht11_module(); // Pasang modul DHT11 di bukaan persegi.
  esp32_expansion_board(); // Pasang papan ekspansi dengan port menghadap keluar.
}

casing(); // Bangun model utama casing untuk render.
