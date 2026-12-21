# Image map: final Gambar N → source media → caption

Nomor Gambar mengikuti urutan kemunculan di PDF (juga dipakai oleh LaTeX, Word, dan PPT).
File sumber tetap memakai nama lama `gambarNN.*`; nomor cetak dapat berbeda setelah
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
| 14 | `diagrams/blok-diagram.tex` (TikZ) | Blok diagram |
| 15 | `diagrams/flowchart-sistem.tex` (TikZ) | Flowchart sistem |
| 16 | gambar16.png | Skema rangkaian sistem |
| 17 | gambar28.png | Desain casing tampak depan |
| 18 | gambar29.png | Desain casing tampak belakang |
| 19 | `plots/figur-19-termal.tex` (PGFPlots) | Fungsi keanggotaan fuzzy termal |
| 20 | `plots/figur-20-energi.tex` (PGFPlots) | Fungsi keanggotaan fuzzy energi |
| 21 | gambar17.png | Kode inisialisasi |
| 22 | gambar18.png | Kode inisiasi portal Wi-Fi |
| 23 | gambar19.png | Kode inisialisasi Blynk dan sensor |
| 24 | gambar20.png | Kode pembacaan sensor |
| 25 | gambar21.png | Kode tampilan LCD |
| 26 | gambar22.png | Tegangan dan arus listrik |
| 27 | gambar23.png | Suhu dan kelembapan udara |
| 28 | gambar24.png | Kode pengiriman data Blynk |
| 29 | gambar30.png | Prototipe sistem |
| 30 | gambar31.png | Dasbor aplikasi Blynk |
| 31 | gambar32.png | Data sensor Google Sheets |
| 32 | gambar33.png | Prototipe dalam casing |
| 33 | gambar33b.jpg | Tampak belakang casing setelah perakitan |
| 34 | `plots/figur-33-distribusi-energi.tex` (PGFPlots) | Distribusi data energi listrik |
| 35 | `plots/figur-34-efektivitas-kalibrasi.tex` (PGFPlots) | Efektivitas kalibrasi DHT11 |
| 36 | `plots/figur-35-distribusi-pascakalibrasi.tex` (PGFPlots) | Distribusi pascakalibrasi |
| 37 | `plots/figur-36-permukaan-termal.tex` (PGFPlots) | Permukaan kendali termal |
| 38 | `plots/figur-37-permukaan-energi.tex` (PGFPlots) | Peta keputusan energi |

Catatan:

- `gambar25.png`, `gambar26.png`, `gambar34.png`, `gambar35.png`, dan `gambar36.png`
  sudah dihapus karena tidak lagi dirujuk; grafiknya kini berupa PGFPlots native.
- Grafik 36 memakai sampel sistematis 1:4 pada panel sebaran (2.563 dari 10.250 titik)
  agar lolos batas memori XeTeX; histogram dan boxplot tetap memakai seluruh 10.250 baris.
- Gambar 13 dan 15 berupa diagram TikZ native; `gambar13.png`, `gambar14.png`,
  `gambar15.png`, dan `gambar27.png` tidak lagi dipakai.
- Gambar 17 dan 18 memakai `gambar28.png`/`gambar29.png`; keduanya merupakan render
  OpenSCAD dari model parametrik `src/resources/openscad/casing.scad` (dimensi luar
  183 x 115 x 62 mm).
- Gambar 37 dan 38 adalah permukaan kendali FIS PGFPlots native; datanya dihasilkan
  oleh `src/resources/plots/data/extract_fis_surfaces.py` dari model notebook.
- Blok diagram (Gambar 14) memakai `src/resources/diagrams/blok-diagram.tex` dengan
  tiga kelompok isi: `Sistem Keseluruhan`, `Sistem Pengiriman Data`, dan
  `Sistem Pengamatan Sensor`.
