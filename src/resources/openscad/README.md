# Model OpenSCAD Casing EcoOffice

Model parametrik casing prototipe EcoOffice dibuat dengan OpenSCAD 2021.01.
Berkas utama: `casing.scad`.

## Isi Paket

- `casing.scad`: model 3D satu berkas tanpa pustaka eksternal.
- `casing_tampak_depan.png`: render tampak depan 3/4, LCD 16x2 menyala dengan teks boot `EcoOffice` / `By Danke Hidayat`.
- `casing_tampak_belakang.png`: render tampak belakang, memperlihatkan bukaan DHT11, grommet dua kabel, dan bukaan servis 47 x 23 mm dengan papan ekspansi ESP32 serta port USB Type-C dan DC jack menghadap keluar.

## Dimensi Utama

| Parameter | Nilai |
|---|---:|
| Dimensi luar | 183 x 115 x 62 mm |
| Tebal dinding | 2,5 mm |
| Tebal lantai | 2,5 mm |
| Tebal tutup atas | 4,0 mm |
| Bezel LCD | 71 x 30 mm; jendela 61 x 20 mm |
| Bukaan sensor DHT11 | 17 x 14 mm |
| Grommet kabel | Diameter luar 24 mm; lubang 18 mm |
| Bukaan servis belakang | 47 x 23 mm |
| Susunan ekspansi | PCB pembawa dan ESP32 DevKit horizontal, ditumpuk melalui header |

## Cara Membuka dan Merender

1. Buka `casing.scad` di OpenSCAD, tekan **F5** untuk preview berwarna atau **F6** untuk render.
2. Contoh render baris perintah (mode preview agar warna tetap terbaca):

```sh
# Tampak depan 3/4
openscad -o casing_tampak_depan.png --imgsize=2400,1600 --projection=p \
  --viewall --autocenter --camera=0,0,0,63,0,-35,330 \
  --colorscheme=Tomorrow casing.scad

# Tampak belakang 3/4
openscad -o casing_tampak_belakang.png --imgsize=1400,900 --projection=p \
  --viewall --autocenter --camera=-15,45,24,72,0,172,295 \
  --colorscheme=Tomorrow casing.scad
```

Catatan: `--render` dapat menonaktifkan pewarnaan objek pada OpenSCAD 2021.01 sehingga dokumentasi memakai mode preview. Brightness backlight LCD pada gambar laporan merupakan koreksi pencahayaan pasca-render; geometri dan teksnya tetap berasal dari `lcd_module()`.

## Kaitan dengan Laporan

Model ini menghasilkan Gambar 17 dan Gambar 18, sedangkan dimensi rincinya disajikan pada Gambar Teknik (Gamtek) Lampiran 1 laporan.
