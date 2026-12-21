# Tugas Akhir Diploma IV (D4) — Teknologi Rekayasa Komputer, IPB University

[![LaTeX](https://img.shields.io/badge/LaTeX-LuaLaTeX-blue.svg)](https://www.latex-project.org/)
[![Tectonic](https://img.shields.io/badge/Tectonic-supported-blueviolet.svg)](https://tectonic-typesetting.github.io/)
[![Build PDF](https://github.com/dankehidayat/IPB-Thesis-LaTeX/actions/workflows/build.yml/badge.svg)](https://github.com/dankehidayat/IPB-Thesis-LaTeX/actions/workflows/build.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

> **Catatan Program Studi:** Dokumen LaTeX ini disesuaikan untuk **Tugas Akhir
> Diploma IV (D4) Program Studi Teknologi Rekayasa Komputer, Sekolah Vokasi
> IPB University**. Ketentuan dan formatnya dapat berbeda dari pedoman tugas
> akhir/skripsi program Sarjana (S1). Untuk S1, gunakan template asli di
> [raihanpka/ipb-thesis-latex](https://github.com/raihanpka/ipb-thesis-latex).

Repositori ini memuat naskah Tugas Akhir D4 beserta sumber LaTeX yang
digunakan untuk menghasilkannya. Template dasar mengikuti **Pedoman Penyajian
Tugas Akhir (PPTA) IPB 2026**, lalu disesuaikan dengan kebutuhan dan format
laporan Program Studi Teknologi Rekayasa Komputer, Sekolah Vokasi.

## Tentang Naskah

| Keterangan | Isi |
|---|---|
| Judul | Implementasi Logika Fuzzy Mamdani untuk Pemantauan Energi Listrik dan Suhu Ruangan Secara Real-Time Berbasis IoT |
| Judul Inggris | Implementation of Mamdani Fuzzy Logic for Real-Time Monitoring of Electric Energy and Room Temperature Based on IoT |
| Penulis | Danke Hidayat |
| NIM | J0304211049 |
| Program Studi | Teknologi Rekayasa Komputer (TRK) |
| Sekolah | Sekolah Vokasi, IPB University |
| Pembimbing | Dr. Ridwan Siskandar, S.Si., M.Si. |
| Penguji | Lathifunnisa Fathonah, S.ST., M.T. |
| Tanggal Ujian | 23 Agustus 2026 |
| Tanggal Lulus | Dikosongkan sampai tanggal kelulusan ditetapkan |
| Tahun | 2026 |

Naskah ini hanya memiliki **satu pembimbing dan satu penguji**. Tidak ada
placeholder pembimbing/penguji kedua; halaman pengesahan dan halaman penguji
sudah disesuaikan untuk satu nama.

## Unduh PDF

PDF hasil build otomatis tersedia di halaman
[Releases](https://github.com/dankehidayat/IPB-Thesis-LaTeX/releases). Setiap
tag `v*` akan membuat rilis baru dengan berkas:

```
Tugas-Akhir-Danke-Hidayat.pdf
```

Tautan unduhan langsung untuk rilis terbaru:

<https://github.com/dankehidayat/IPB-Thesis-LaTeX/releases/latest/download/Tugas-Akhir-Danke-Hidayat.pdf>

PDF juga diunggah sebagai artifact pada setiap push dan pull request di tab
**Actions**. Artifact bersifat sementara; gunakan Release untuk versi yang
permanen.

## Mulai Cepat

Prasyarat: `make`, `python3`, dan salah satu compiler LaTeX (Tectonic
direkomendasikan).

```bash
make doctor      # cek compiler dan tool yang tersedia
make             # build PDF (otomatis memilih compiler)
```

Hasil build berada di:

```
dist/Skripsi_TRK_Danke_Hidayat_<Bulan_Tahun>.pdf
```

Salinan terbaru juga ditulis ke `main.pdf` di root repositori. Keduanya adalah
artefak build dan tidak dilacak Git. Direktori `build/` menyimpan berkas
sementara.

Perintah lain yang sering dipakai:

```bash
make build                 # build dengan auto-detect
make build ENGINE=tectonic # paksa Tectonic
make build ENGINE=lualatex # paksa LuaLaTeX (butuh latexmk + biber)
make clean                 # hapus berkas sementara dan build/
make distclean             # hapus build/ dan dist/
make validate              # validasi dengan chktex (jika terpasang)
make watch                 # build ulang saat berkas berubah
make help                  # daftar target
```

Windows memakai `make.bat` dengan target yang sama:

```bat
make.bat
make.bat build
make.bat tectonic
make.bat pdflatex
make.bat clean
make.bat validate
```

## Kebutuhan

- **Tectonic** (disarankan): instalasi ringan, otomatis mengunduh paket LaTeX,
  dan sudah diuji untuk naskah ini. Versi yang dipakai CI: 0.17.0.
- **LuaLaTeX**: memerlukan TeX Live/BasicTeX/MacTeX, `latexmk`, dan `biber`.
  Ini jalur yang paling dekat dengan Times New Roman asli.
- **pdfLaTeX**: didukung sebagai fallback, memerlukan `latexmk`.
- **chktex**: opsional, hanya untuk `make validate`.
- **Python 3**: dipakai `scripts/extract-info.py` untuk menyusun nama berkas
  keluaran dari `src/config/information.tex`.

Instalasi per platform, troubleshooting, dan kustomisasi lanjutan dijelaskan
di [GUIDE.md](GUIDE.md). Panduan tersebut awalnya ditulis untuk template S1;
gunakan bagian teknisnya sebagai referensi, tetapi **acuan format naskah ini
tetap pedoman D4/Program Studi**.

## Struktur Proyek

```text
IPB-Thesis-LaTeX/
├── .chktexrc
├── .github/
│   └── workflows/
│       └── build.yml
├── .gitignore
├── CHANGELOG.md
├── CITATION.cff
├── GUIDE.md
├── LICENSE
├── Makefile
├── README.md
├── make.bat
├── docs/
│   ├── Templat tugas akhir S1.docx
│   └── Template Tugas Akhir.dotx
├── scripts/
│   ├── extract-info.py
│   └── spinner.sh
└── src/
    ├── main.tex
    ├── abstract/
    │   ├── abstract.tex
    │   ├── abstract-en.tex
    │   └── abstract-id.tex
    ├── backmatter/
    │   ├── daftar-pustaka.tex
    │   ├── gamtek.tex
    │   ├── kode-apps-script.tex
    │   ├── lampiran.tex
    │   ├── riwayat-hidup.tex
    │   └── skematik.tex
    ├── chapters/
    │   ├── chapter-1.tex
    │   ├── chapter-2.tex
    │   ├── chapter-3.tex
    │   ├── chapter-4.tex
    │   └── chapter-5.tex
    ├── config/
    │   ├── hyphenation-id.tex
    │   ├── indonesian.lbx
    │   ├── information.tex
    │   ├── ipb-thesis.sty
    │   └── tikz-flowchart.tex
    ├── equations/
    │   ├── persamaan01.tex
    │   ├── persamaan02.tex
    │   ├── persamaan03.tex
    │   ├── persamaan04.tex
    │   └── persamaan05.tex
    ├── preliminaries/
    │   ├── cover.tex
    │   ├── daftar-isi.tex
    │   ├── hak-cipta.tex
    │   ├── halaman-judul.tex
    │   ├── lembar-persetujuan.tex
    │   ├── penguji.tex
    │   ├── pernyataan.tex
    │   └── prakata.tex
    ├── refs/
    │   ├── daftar-pustaka.bib
    │   ├── ipb.csl
    │   └── ipb-en.csl
    ├── resources/
    │   ├── image-map.md
    │   ├── ipb-logo-hitam.png
    │   ├── ipb-logo.png
    │   ├── diagrams/
    │   │   ├── blok-diagram.tex
    │   │   ├── flowchart-sistem.tex
    │   │   ├── gamtek-casing-views.tex
    │   │   ├── gamtek-rear-panel.tex
    │   │   └── prosedur-kerja.tex
    │   ├── images/
    │   │   ├── gambar01.png ... gambar12.png
    │   │   ├── gambar16.png ... gambar24.png
    │   │   ├── gambar28.png ... gambar33.png
    │   │   └── gambar33b.jpg
    │   ├── kicad/
    │   ├── openscad/
    │   │   ├── casing.scad
    │   │   └── README.md
    │   └── plots/
    │       ├── data/
    │       ├── figur-19-termal.tex
    │       ├── figur-20-energi.tex
    │       ├── figur-33-distribusi-energi.tex
    │       ├── figur-34-efektivitas-kalibrasi.tex
    │       ├── figur-35-distribusi-pascakalibrasi.tex
    │       ├── figur-36-permukaan-termal.tex
    │       └── figur-37-permukaan-energi.tex
    └── tables/
        ├── tabel01.tex
        ├── tabel02.tex
        ├── tabel03.tex
        ├── tabel04.tex
        ├── tabel05.tex
        ├── tabel06.tex
        ├── tabel07.tex
        ├── tabel08.tex
        ├── tabel09.tex
        ├── tabel10.tex
        └── tabel-pinout.tex
```

`docs/` berisi dokumen Word S1 dari upstream. Dokumen tersebut **bukan** acuan
format D4; hanya disimpan sebagai referensi historis. `main.pdf`, `build/`, dan
`dist/` dihasilkan oleh build dan tidak ada di Git.

## Menulis dan Mengubah Naskah

- **Data penulis dan institusi** ada di `src/config/information.tex`. Berkas
  ini adalah satu sumber kebenaran untuk halaman sampul, pengesahan, penguji,
  prakata, dan metadata PDF.
- **Satu pembimbing dan satu penguji** sudah dikonfigurasi. Jangan mengisi
  kembali placeholder pembimbing/penguji kedua. `\TanggalLulus{}` sengaja
  kosong dan akan diisi setelah tanggal kelulusan ditetapkan.
- **Isi bab** ada di `src/chapters/chapter-1.tex` sampai `chapter-5.tex`.
  Tambahkan bab baru dengan membuat berkas baru dan menambahkan
  `\input{chapters/chapter-N}` di `src/main.tex`.
- **Tabel**: tabel utama `src/tables/tabelNN.tex` (`tabel01`–`tabel10`) dipanggil dengan
  `\input{tables/tabelNN}`. Tabel lampiran longtable memakai pola `tabel-<slug>.tex`
  (`tabel-pinout.tex`). Pengaturan default tabel tersedia lewat `\ipbtablestyle`;
  kolom rata kiri/tengah memakai tipe `L{...}`/`C{...}`.
- **Persamaan**: `src/equations/persamaanNN.tex` (`persamaan01`–`persamaan05`, urut
  kemunculan di naskah) dipanggil dengan `\input{equations/persamaanNN}`; label
  memakai pola semantik `eq:<slug>`.
- **Gambar**: disimpan di `src/resources/images/` dan dipanggil dengan nama berkas
  tanpa ekstensi, misalnya `\includegraphics{gambar01}`. Pencarian gambar diatur
  oleh `\graphicspath{{resources/images/}}`. Plot PGFPlots memakai pola
  `plots/figur-NN-<slug>.tex`, diagram TikZ memakai `diagrams/<slug>.tex`, dan
  pemetaan nomor gambar dicatat di `src/resources/image-map.md`.
- **Lampiran** berisi kode Arduino dan notebook dalam `lstlisting`; berkas
  lampiran cukup besar, jadi edit dengan hati-hati dan build ulang untuk
  memastikan pemenggalan halaman tetap baik.
- **Peta gambar** tersedia di `src/resources/image-map.md` untuk memetakan
  nama berkas ke isi gambar.

## Sitasi dan Daftar Pustaka

Naskah memakai **BibLaTeX** dengan gaya `authoryear` yang disesuaikan ke
**CSE edisi ke-9** (nama–tahun), sesuai pedoman PPTA. Sitasi di teks memakai:

```latex
\citep{kunci}
\citet{kunci}
```

Database referensi ada di `src/refs/daftar-pustaka.bib` dan dimuat melalui
`\addbibresource{src/refs/daftar-pustaka.bib}`. Naskah saat ini memiliki 42
sitasi.

Backend bibliografi mengikuti engine:

- **LuaLaTeX**: `biber` (wajib terpasang).
- **Tectonic/XeTeX**: BibTeX, dijalankan otomatis oleh Tectonic.
- **pdfLaTeX**: BibTeX melalui `latexmk`.

Berkas `src/refs/ipb.csl` dan `src/refs/ipb-en.csl` hanya untuk pengguna
Pandoc/citeproc. Build LaTeX tidak memakai CSL tersebut.

## Format Naskah

Pengaturan utama berada di `src/config/ipb-thesis.sty`.

| Elemen | Spesifikasi |
|---|---|
| Kertas | A4 (210 × 297 mm) |
| Margin | dalam 4 cm; luar, atas, dan bawah 3 cm |
| Mirror margins | Aktif (`twoside`) |
| Font teks | Times New Roman 12 pt; fallback Liberation Serif/Latin Modern |
| Spasi teks | Tunggal, disesuaikan setara Word (±13,8 pt) |
| Indentasi paragraf | 1 cm |
| Jarak antarparagraf | 0 pt |
| Judul bab | 14 pt, tebal, rata tengah, huruf kapital |
| Judul subbab | 12 pt, tebal, rata kiri |
| Judul sub-subbab | 12 pt, tidak tebal, rata kiri |
| Penomoran bab | Romawi kapital (I, II, III, IV, V) |
| Penomoran subbab | Arab desimal (1.1, 1.2, ...) |
| Nomor halaman awal | Romawi, tidak dicetak |
| Nomor halaman isi/akhir | Arab di sudut luar atas |
| Caption gambar | Di bawah gambar, rata tengah |
| Caption tabel | Di atas tabel, rata tengah |
| Sitasi | BibLaTeX nama–tahun/CSE edisi ke-9 |
| Bahasa utama | Indonesia, dengan dukungan Inggris |

### Penyimpangan yang disengaja

Beberapa pilihan berikut berbeda dari template S1/upstream dan disengaja untuk
naskah ini:

- `openany`: bab dapat dimulai pada halaman genap atau ganjil. Template S1
  memaksa pembukaan bab pada halaman ganjil; naskah ini tidak.
- Caption gambar dan tabel dibuat **rata tengah** dan tidak memakai hanging
  indent bawaan template.
- `frenchspacing` aktif: spasi setelah titik akhir kalimat tidak dilebarkan.
- Pemenggalan kata otomatis dinonaktifkan (`\hyphenpenalty=10000`) agar
  mengikuti perilaku dokumen Word.
- Hanya ada satu pembimbing dan satu penguji.
- `Tanggal Lulus` sengaja kosong.

Pedoman dan templat resmi IPB University tetap menjadi acuan tertinggi. Jika
program studi menerbitkan ketentuan D4 yang berbeda, ketentuan tersebut yang
berlaku.

## Build Otomatis (CI/CD)

Workflow `.github/workflows/build.yml` menjalankan:

| Event | Hasil |
|---|---|
| Push ke `main` | PDF artifact `thesis-pdf` |
| Pull request | PDF artifact untuk ditinjau |
| `workflow_dispatch` | PDF artifact |
| Push tag `v*` | GitHub Release dengan `Tugas-Akhir-Danke-Hidayat.pdf` |

Workflow memakai Tectonic 0.17.0, cache bundle Tectonic, lalu menjalankan
`make doctor` dan `make build`. Untuk membuat rilis:

```bash
git tag v1.0.0
git push origin v1.0.0
```

**Catatan font:** runner CI memakai Tectonic. Jika Times New Roman tidak
tersedia, `ipb-thesis.sty` memakai **Liberation Serif** (metrik kompatibel),
lalu TeX Gyre Termes, lalu Latin Modern. Runner Ubuntu umumnya memakai
Liberation Serif; PDF rilis karena itu bisa berbeda tipis dari PDF yang
dibangun lokal dengan Times New Roman asli. Untuk PDF final dengan Times New
Roman, build di mesin yang memiliki font tersebut (misalnya macOS dengan
LuaLaTeX/Tectonic) atau pasang font Microsoft di workflow.

## Validasi dan Troubleshooting

1. Jalankan `make doctor` untuk melihat compiler dan tool yang terdeteksi.
2. Jika `make` gagal karena compiler tidak ditemukan, pasang Tectonic
   (`brew install tectonic`, `winget install tectonic`, atau unduh dari situs
   Tectonic).
3. Jika memakai LuaLaTeX, pastikan `latexmk` dan `biber` tersedia:
   `make doctor` akan menandainya.
4. `make validate` membutuhkan `chktex`. Di macOS: `brew install chktex`.
5. Jika referensi atau daftar isi belum stabil, build ulang; Tectonic
   menjalankan BibTeX dan rerun secara otomatis. LuaLaTeX memerlukan beberapa
   lintasan `latexmk`.
6. Jika gambar tidak ditemukan, pastikan berkas ada di
   `src/resources/images/` dan dipanggil tanpa ekstensi.
7. `main.pdf`, `build/`, dan `dist/` dapat dihapus kapan saja dengan
   `make clean` atau `make distclean`.

Log build CI dapat dilihat di tab **Actions** repositori. Jika workflow gagal,
periksa langkah `Check toolchain`, `Build PDF`, dan apakah PDF benar-benar
terbentuk di `dist/`.

## Lisensi dan Hak Cipta

- **Kode/template LaTeX** dilisensikan di bawah [Lisensi MIT](LICENSE).
- **Naskah Tugas Akhir** (teks, gambar, data, dan lampiran) adalah milik
  **Danke Hidayat**, 2026. Jangan menggunakan kembali naskah tanpa izin.
- **Pedoman dan templat Word resmi** merupakan milik **IPB University**.
  Repositori ini bukan produk resmi dan tidak terafiliasi dengan IPB
  University.
- Template LaTeX berasal dari
  [raihanpka/ipb-thesis-latex](https://github.com/raihanpka/ipb-thesis-latex)
  dan tetap mempertahankan atribusi kontributor aslinya.

## Kredit dan Atribusi

**Naskah:**
- *Danke Hidayat* — penulis Tugas Akhir D4, Program Studi Teknologi Rekayasa
  Komputer, Sekolah Vokasi IPB University.

**Template dan kontributor upstream:**
- *Raihan Putra Kirana* — GitHub:
  [@raihanpka](https://github.com/raihanpka)
- *Mochamad Chairulridjal Nurvikri* — GitHub:
  [@chairulridjal](https://github.com/chairulridjal)
- *Ghiffari Bravia Hisham* — GitHub:
  [@ghiffaribraviah](https://github.com/ghiffaribraviah)

**Atribusi tambahan:**
- Berkas CSL di `src/refs/ipb.csl` dan `src/refs/ipb-en.csl` diadaptasi dari
  [auriza/csl-ipb](https://github.com/auriza/csl-ipb) karya *Auriza Rahmad
  Akbar* ([@auriza](https://github.com/auriza)), lalu diselaraskan dengan
  aturan jumlah penulis PPTA 2026.
- Struktur proyek terinspirasi dari *Petra Novandi*:
  [petrabarus/if-itb-latex](https://github.com/petrabarus/if-itb-latex).
- Pedoman dan templat Word resmi merupakan milik **IPB University**.

**Kontribusi:** repositori ini adalah naskah pribadi. Perbaikan teknis pada
build, CI, atau template dapat diajukan melalui issue/pull request; perubahan
isi naskah tetap menjadi kewenangan penulis.

Lihat [GUIDE.md](GUIDE.md) untuk instalasi dan troubleshooting, serta
[CHANGELOG.md](CHANGELOG.md) untuk riwayat perubahan.
