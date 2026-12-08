# Spherical Volumetric Grid System (SVGS)

**Bikin aset 3D Roblox dari kode, tanpa Blender, dan buktikan pas di badan avatar dengan angka.**
Oleh **Nugraha Andriawan** · Bahasa Indonesia ([English summary](#english-summary))

![hasil akhir](docs/images/07-fullset-male-idle.jpg)

## Ringkasan 30 detik
- **Masalah:** laptop tidak kuat menjalankan Blender, padahal game butuh banyak outfit dan gear yang pas di avatar R15.
- **Solusi:** model dibuat dengan script Luau, lalu diperiksa dengan **grid + sumbu XYZ + bola kamera** dan audit tembus otomatis.
- **Hasil di proyek pribadi (ReefCast):** 106 varian outfit (sarung tangan, topi, jaket, celana, sepatu) plus joran dan reel. Lumayan, masih ada perbaikan ([lihat keterbatasan](#keterbatasan-jujur)).
- **Bukan:** pengganti Blender untuk sculpting, retopologi, UV manual, atau rigging.

**Daftar isi:** [Alurnya](#alurnya) · [Perjalanan 6 langkah](#perjalanan-6-langkah) · [Aturan bentuk](#aturan-bentuk) · [Hasil](#hasil) · [Aset](#aset-yang-dihasilkan) · [Isi repo](#isi-repo) · [Keterbatasan](#keterbatasan-jujur)

---

## Alurnya
```mermaid
flowchart LR
  A[Script saja] --> B[Ukur anggota badan<br/>dengan grid]
  B --> C[Item transparan<br/>di atas grid]
  C --> D[Grid + sumbu XYZ]
  D --> E[XYZ + bola kamera<br/>+ grid adaptif]
  E --> F[Audit tembus otomatis<br/>+ uji lari/lompat]
  F -->|ada celah| C
  F -->|0 celah| G[Simpan snapshot]
```

## Perjalanan 6 langkah
Setiap langkah menjawab satu kelemahan langkah sebelumnya.

### 1. Hanya script, tanpa grid
Ukuran ditebak dari mata. Hasil nyata: sepatu **1,39x** lebar kaki, **1,64x** panjang, sol menembus lantai (`FloorGap = -0,233`), bentuk kotak seperti "sepatu badut".
**Kelemahan:** tidak ada angka, jadi tidak tahu seberapa salah.

![tanpa grid](docs/images/00a-script-only-before-grid.jpg)

### 2. Ukur kaki avatar dengan grid halus
Semua outfit dilepas, grid 0,1 stud (halus sampai 0,0143) dipasang di kaki asli. Didapat: `RightFoot = 0,721 x 0,820 x 1,243 stud`, tumit ke mata kaki `0,471`, dan tinggi punggung kaki tiap irisan.
**Kelemahan:** baru tahu ukuran kaki, belum tahu seberapa pas sepatunya.

![ukur kaki](docs/images/00b-bare-foot-grid7x.jpg)

### 3. Sepatu dibuat transparan di atas grid
Sepatu dipasang kembali dengan transparansi 0,45 di atas kaki dan grid, jadi terlihat jarak kulit sepatu ke kaki. Dari sini sepatu dirampingkan (X `1,17x`, Z `1,10x`, `FloorGap = -0,050`).
**Kelemahan:** hanya dari satu sudut, dan masih "kira-kira" tanpa sumbu yang jelas.

![sepatu transparan](docs/images/00c-transparent-shoe-grid7x.jpg)

### 4. Grid kecil dan kotak ukuran asli
Grid 0,1 stud di bidang tengah (kuning tiap 0,5, biru tiap 0,1) dan **kotak merah = ukuran asli anggota badan**. Selisih item terhadap kotak merah bisa dibaca langsung (`src/FitDebug.luau`).

| Tanpa grid | Dengan grid kecil |
|---|---|
| ![](docs/images/01-no-grid.png) | ![](docs/images/02-small-grid.png) |

### 5. Grid dengan sumbu XYZ
Sumbu **X merah, Y hijau, Z biru**, tanda tiap 0,5 stud, memakai kerangka lokal anggota badan (bukan arah dunia). "Depan", "samping", "atas" jadi tidak ambigu dan hasil sebanding antar avatar.

![grid xyz](docs/images/03-xyz-grid.png)

### 6. Grid XYZ + bola kamera (SVGS penuh)
Titik kuning = posisi kamera yang disebar merata di permukaan bola (**Fibonacci sphere**), semuanya menatap pusat dengan jarak dan FOV sama, jadi tidak ada sudut terlewat. Di dalam volume itu **grid adaptif** (quadtree) memakai sel kecil hanya di sudut, sambungan, dan celah. Lalu **raycast** ke permukaan anggota badan: sel yang tidak tertutup item = celah atau tembus. `Sweep` mengulangnya di pose lari dan lompat.

![xyz + bola](docs/images/04-xyz-sphere.png)

Fungsi di `src/FitAudit.luau`: `SphereViews`, `Adaptive`, `BoxFaces`, `AuditBox`, `Run`, `Sweep`, `Orbit`. Tes tanpa Studio: `lune run tests/FitAudit.check.luau`.

---

## Aturan bentuk
1. **Pas + bulat = ganti bagian aslinya.** Anggota badan R15 itu kotak. Cangkang bulat yang menutup sudutnya pasti kebesaran (superellipse n=3 butuh k >= 1,17). Solusi: sembunyikan bagian asli saat item dipakai (nilai asli disimpan di attribute, dikembalikan saat dilepas), bangun oval tepat di ukuran anggota badan (k sekitar 1,0-1,05), tambah silinder warna kulit di atas manset. Dipakai untuk kaki (`Foot`), tangan (`Hand`), dan betis (`LowerLeg`) pada boot tinggi.
2. **Cembung, bukan kotak.** Profil tong (+4-6% di tengah, jangan menyempit), manset melebar, ujung membulat di siku dan lutut.
3. **Ikut sendi.** Bagian yang menekuk di-weld ke anggota badan yang menekuk; pelvis di-weld ke `LowerTorso`.
4. **Angka dulu, baru klaim.** Item vs anggota badan <= +5% per sumbu, sel terbuka = 0, vertex di dalam benda yang dipegang = 0. Aturan lengkap: [`docs/OUTFIT-PRINCIPLES.md`](docs/OUTFIT-PRINCIPLES.md).

## Hasil
Baju default dilepas supaya setiap celah kulit kelihatan.

| Sepatu, samping | Sepatu, belakang |
|---|---|
| ![](docs/images/05-result-side.jpg) | ![](docs/images/06-result-back.jpg) |

| Set pria, diam | Set pria, saat lari |
|---|---|
| ![](docs/images/07-fullset-male-idle.jpg) | ![](docs/images/08-fullset-midrun.jpg) |

| Shorts `PinkPolka` | Waders `CoralMermaid` | Overpants `LavenderQuilt` |
|---|---|---|
| ![](docs/images/09-female-shorts.jpg) | ![](docs/images/10-female-waders.jpg) | ![](docs/images/11-female-overpants.jpg) |

Di foto-foto ini tidak terlihat kulit atau pantat yang menembus. Itu pengamatan pada foto yang diambil, bukan jaminan untuk semua pose.

## Aset yang dihasilkan
Semua prosedural dari script, dengan 6 tekstur kain 64x64 dan 6 lencana bordir 16x16.

| Slot | Jumlah | Isi |
|---|---|---|
| Sarung tangan | 14 | 7 model x kiri/kanan, alur pegangan joran |
| Topi | 14 | Boonie, SunHat, Cap, Beanie (pria dan wanita) |
| Jaket/rompi | 30 | Vest, Rain, Wading, Anorak, Insulated x 6 tema |
| Sepatu | 24 | Swallow, Boat, Deck, Wading x 6 tema |
| Celana/waders | 24 | Cargo, Shorts, Waders, Overpants x 6 tema |
| **Total outfit** | **106** | plus joran (tier 1-5), reel, tali, kail |

Riwayat per tanggal: [`HISTORY.md`](HISTORY.md).

## Isi repo
| Path | Isi |
|---|---|
| `src/FitAudit.luau` | kamera bola, grid adaptif, audit tembus, sweep pose |
| `src/FitDebug.luau` | grid 0,1 stud dan kotak anggota badan di Studio |
| `src/SmoothMeshBuilder.luau` | loft cincin dan tube menjadi `EditableMesh` |
| `tests/FitAudit.check.luau` | tes matematika murni (Lune) |
| `skill/SKILL.md` | skill untuk agen AI |
| `examples/` | kode produksi dari ReefCast (butuh modul proyek, bukan mandiri) |
| `docs/` | prinsip outfit dan 14 foto |

## Keterbatasan jujur
- **Batas `EditableMesh`:** klien Roblox hanya menahan sekitar 6-8 mesh hidup. Untuk banyak pemain dengan set penuh, mesh sebaiknya di-bake dan di-upload sebagai aset `MeshId`. Apakah mesh dari kode bertahan setelah publish belum diuji.
- **Bagian asli disembunyikan** (kaki, tangan, betis): tidak cocok bila game memakai Layered Clothing pada bagian itu.
- **Raycast membaca kotak tabrakan** (`CollisionFidelity=Box`), bukan sudut yang di-chamfer.
- **Belum lengkap diuji:** versi boot profil tong (kode sudah ada, belum difoto), dan `Sweep` pose lompat untuk semua varian.
- **Soal keaslian:** kamera bola, quadtree, dan audit raycast adalah teknik standar. Yang baru hanya integrasinya untuk membuat dan memeriksa wearable Roblox dari kode.

## Lisensi
MIT, atas nama **Nugraha Andriawan** ([`LICENSE`](LICENSE)).

---

## English summary
**SVGS** is a code-only (Luau) workflow to build and verify Roblox R15 wearables without Blender, for low-spec laptops. Steps: script only, measure the bare limb on a fine grid, overlay the item transparently, add local XYZ axes, then a Fibonacci camera sphere with adaptive sampling and a raycast clipping audit plus run/jump sweeps. Core rule: a snug round shell over a box-cornered R15 limb requires hiding the real limb and building a true convex oval. Used in a personal project (106 outfit variants + rods/reels) with decent results; see [limitations](#keterbatasan-jujur).
