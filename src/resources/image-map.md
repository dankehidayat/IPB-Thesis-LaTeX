# Image map: final Gambar N → source media → caption

Nomor Gambar mengikuti urutan kemunculan di PDF (juga dipakai oleh LaTeX, Word, dan PPT).
File sumber tetap memakai nama lama `gambarNN.png`; nomor cetak dapat berbeda setelah
restrukturisasi Bab III–IV.

| Gambar | File sumber | Caption |
|---:|---|---|
| 1 | gambar01.png | State of the art penelitian |
| 2 | gambar02.png | Mikrokontroler ESP32 |
| 3 | gambar03.png | Papan ekspansi ESP32 |
| 4 | gambar04.png | DHT11 |
| 5 | gambar05.png | PZEM-004T |
| 6 | gambar06.png | PZCT-02 |
| 7 | gambar07.png | LCD I2C 16x2 |
| 8 | gambar08.png | Fritzing |
| 9 | gambar09.png | OpenSCAD |
| 10 | gambar10.png | Arduino IDE |
| 11 | gambar11.png | Google Colab |
| 12 | gambar12.png | Google Sheets |
| 13 | `diagrams/prosedur-kerja.tex` (TikZ) | Prosedur kerja penelitian |
| 14 | diagrams/blok-diagram.tex (TikZ) | Blok diagram |
| 15 | `diagrams/flowchart-sistem.tex` (TikZ) | Flowchart sistem |
| 16 | gambar16.png | Skema rangkaian sistem |
| 17 | gambar28.png | Desain casing tampak depan |
| 18 | gambar29.png | Desain casing tampak belakang |
| 19 | `plots/figur-19-termal.tex` (PGFPlots) | Fungsi keanggotaan fuzzy modul kenyamanan termal |
| 20 | `plots/figur-20-energi.tex` (PGFPlots) | Fungsi keanggotaan fuzzy modul efisiensi energi |
| 21 | gambar17.png | Kode inisialisasi |
| 22 | gambar18.png | Kode untuk inisiasi portal Wi-Fi |
| 23 | gambar19.png | Kode inisialisasi Blynk, sensor PZEM-004T, dan DHT11 |
| 24 | gambar20.png | Kode untuk pembacaan nilai sensor |
| 25 | gambar21.png | Kode untuk menampilkan nilai sensor ke LCD |
| 26 | gambar22.png | Nilai tegangan dan arus listrik |
| 27 | gambar23.png | Nilai suhu dan kelembapan udara |
| 28 | gambar24.png | Kode untuk mengirim data ke aplikasi Blynk |
| 29 | gambar30.png | Prototipe sistem |
| 30 | gambar31.png | Dasbor aplikasi Blynk |
| 31 | gambar32.png | Nilai data sensor pada Google Sheets |
| 32 | gambar33.png | Prototipe dalam casing |
| 33 | `plots/figur-33-distribusi-energi.tex` (PGFPlots) | Distribusi dan karakteristik data energi listrik |
| 34 | `plots/figur-34-efektivitas-kalibrasi.tex` (PGFPlots) | Efektivitas kalibrasi sensor DHT11 |
| 35 | `plots/figur-35-distribusi-pascakalibrasi.tex` (PGFPlots) | Distribusi suhu dan kelembapan pasca-kalibrasi |
| 36 | `plots/figur-36-permukaan-termal.tex` (PGFPlots) | Permukaan kendali modul kenyamanan termal |
| 37 | `plots/figur-37-permukaan-energi.tex` (PGFPlots) | Peta keputusan modul efisiensi energi |

Catatan: `gambar27.png` dihapus karena duplikat visual Gambar 19. Gambar 19, 20,
33, 34, dan 35 kini berupa grafik PGFPlots native (`src/resources/plots/`) dengan
data di `src/resources/plots/data/`; lima berkas PNG lama (`gambar25.png`,
`gambar26.png`, `gambar34.png`, `gambar35.png`, `gambar36.png`) tidak lagi
dirujuk oleh naskah. Grafik 35 memakai sampel sistematis 1:4 pada panel sebaran
(2.563 dari 10.250 titik) agar lolos batas memori XeTeX; histogram dan boxplot
tetap memakai seluruh 10.250 baris.
Gambar 13 (prosedur kerja) dan Gambar 15 (flowchart sistem) berupa diagram TikZ
native di `src/resources/diagrams/`; `gambar13.png` dan `gambar15.png` dihapus.
Gambar 17 dan 18 memakai `gambar28.png`/`gambar29.png` (kini bercaption
"Desain casing tampak depan"/"tampak belakang"); keduanya merupakan render
OpenSCAD dari model parametrik `src/resources/openscad/casing.scad` (dimensi
luar 183 x 115 x 62 mm). Gambar 17 menampilkan LCD 16x2 menyala dengan teks
boot `EcoOffice`/`By Danke Hidayat`; Gambar 18 menampilkan papan ekspansi dan
ESP32 yang terpasang horizontal bertumpuk melalui header dengan port USB-C dan
DC jack menghadap keluar melalui bukaan servis 47 x 23 mm. `gambar30.png`
adalah prototipe pada Bab IV.
Gambar 36 dan 37 adalah permukaan kendali FIS PGFPlots native; datanya dihasilkan
oleh `src/resources/plots/data/extract_fis_surfaces.py` dari model notebook.

- Blok diagram (Gambar 14) kini memakai TikZ native `src/resources/diagrams/blok-diagram.tex` dengan gaya yang sama seperti flowchart dan tetap mempertahankan tiga kelompok isi asli: `Sistem Keseluruhan`, `Sistem Pengiriman Data`, dan `Sistem Pengamatan Sensor`. Isi tidak ditambah Catu Daya atau Apps Script. Berkas `gambar14.png` tidak lagi dipakai.

- Lima grafik hasil notebook telah dikonversi ke PGFPlots native; data ekspor reproduktif ada di `src/resources/plots/data/` (lihat `extract_pgfplots.py`).
