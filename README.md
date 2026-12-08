# Spherical Volumetric Grid System (SVGS)

**Author: Nugraha Andriawan** · Bahasa Indonesia ([English summary at the bottom](#english-summary))

Alur kerja dan alat audit untuk membuat aset 3D karakter Roblox **100% dari kode (Luau)** tanpa Blender. Lahir dari kebutuhan nyata di laptop yang tidak kuat menjalankan Blender, lalu dipakai penuh di proyek game Roblox **ReefCast** hingga menghasilkan **106 varian outfit siap pakai** (sarung tangan, topi, rompi/jaket, celana/waders, sepatu/sandal, ditambah joran & reel) yang pas di badan avatar R15 — termasuk saat bergerak (lari dan loncat).

> **Status jujur:** SVGS adalah **alur kerja parametrik + alat audit dari kode**, bukan pengganti Blender untuk sculpting karakter organik atau retopologi manual. Fokusnya adalah aset wearable/gear Roblox yang cepat dibuat, ringan, terukur, dan pas di avatar R15.

---

## Mengapa SVGS? (Dibandingkan Alur Blender Biasa)

| Aspek | Alur Blender Tradisional | Alur Script SVGS (Luau) |
|---|---|---|
| **Kecepatan iterasi** | Edit mesh → UV → export `.fbx` → upload Studio → tes → ulangi (menit–jam per revisi) | Ubah parameter/angka di Luau → sync/build → langsung lihat di Studio (**hitungan detik**). 1 builder + 6 tema otomatis menghasilkan puluhan varian sekaligus. |
| **Ringan di perangkat** | Butuh RAM & GPU memadai untuk viewport Blender | Berjalan murni lewat script teks + Roblox Studio; **1 `EditableMesh` per slot** di-clone ke kiri/kanan + detail 0-EM. |
| **Mudah diimplementasikan** | Harus rigging/cage ulang tiap proporsi avatar berubah | Cukup panggil modul (`SmoothOutfitVisual`), sistem otomatis membaca ukuran OBB (Oriented Bounding Box) tiap limb R15 dan langsung menempel pas. |
| **Konsistensi pengukuran** | Mengandalkan perasaan mata dari sudut tertentu | Diukur dengan angka pasti (grid 0,1 stud, sumbu XYZ lokal, kamera bola 360°, audit raycast). |

---

## Perjalanan Nyata (Real): Dari Hanya Script Sebelum Grid Hingga Hasil Lengkap

### Fase A — Sebelum Pakai Grid (Hanya Script Biasa)
Di awal proyek, aset dibuat langsung dengan script tanpa grid ukur. Hasil nyatanya terlihat jelas pada angka & visual berikut:
- Lebar sepatu membengkak `1,39×` lebar kaki, panjang `1,64×`, dan sol menembus lantai (`FloorGap = -0,233 stud`).
- Bentuk sol & kerah atas terlihat **kaku kotak (boxy)** dan terasa seperti "sepatu badut" karena menebak ukuran dari mata saja.

![Fase A - Hanya script sebelum pakai grid](docs/images/00a-script-only-before-grid.jpg)

---

### Fase B — Ukur Kaki Avatar Asli Pakai Grid Halus (Tanpa Outfit)
Langkah koreksi pertama: **lepas semua outfit**, lalu pasang grid halus 7× (`major kuning = 0,100 stud`, `minor cyan = 0,0143 stud`) tepat di kaki asli avatar R15 + titik hijau di sendi mata kaki (`RightAnkle`).
- Dari sini langsung didapat data presisi: `RightFoot = 0,721 × 0,820 × 1,243 stud`, jarak telapak → mata kaki `0,471 stud`, serta tinggi lengkungan punggung kaki di setiap irisan Z (`0,328 → 0,471 → 0,718 → 0,820 → 0,796 → 0,717`).

![Fase B - Ukur kaki avatar pakai grid halus](docs/images/00b-bare-foot-grid7x.jpg)

---

### Fase C — Sepatu Mode Transparan di Atas Kaki Asli + Grid
Sepatu dipasang kembali dalam **mode transparan (`Transparency = 0,45`)** di atas kaki asli dan grid halus.
- Dengan cara ini langsung terlihat persis seberapa dekat kulit sepatu membungkus ujung jari, punggung kaki, dan tumit avatar (`X = 1,17×`, `Z = 1,10×`, `FloorGap = -0,050`), sehingga ukuran bisa dirampingkan agar benar-benar pas tanpa kebesaran.

![Fase C - Sepatu transparan di atas kaki avatar + grid](docs/images/00c-transparent-shoe-grid7x.jpg)

---

### Fase D — Pengembangan ke Empat Tahap SVGS (Grid XYZ + Bola Kamera Fibonacci)

#### Tahap 0 — Tanpa grid (perbandingan visual)
Melihat model utuh dari kamera biasa saja tanpa alat ukur: cepat, tapi tidak bisa membaca selisih milimeter/stud secara objektif.

![Tahap 0 - Tanpa grid](docs/images/01-no-grid.png)

#### Tahap 1 — Dengan grid kecil 0,1 stud
Grid 0,1 stud dipasang di bidang tengah anggota badan (kuning tiap 0,5; biru tiap 0,1) dan kotak merah = ukuran asli bagian tubuh (`src/FitDebug.luau`). Sekarang ukuran bisa **dibaca sebagai angka**: lebar, tinggi, dan selisih terhadap kotak merah.

![Tahap 1 - Grid kecil 0.1 stud](docs/images/02-small-grid.png)

#### Tahap 2 — Grid dengan sumbu XYZ lokal
Tiga sumbu berwarna (**X merah**, **Y hijau**, **Z biru**) dengan tanda tiap 0,5 stud memakai kerangka lokal limb (bukan arah dunia), jadi "depan/samping/atas" tidak ambigu dan konsisten antar-avatar.

![Tahap 2 - Grid XYZ](docs/images/03-xyz-grid.png)

#### Tahap 3 — Grid XYZ + Bola Kamera Fibonacci & Sampling Adaptif (SVGS Penuh)
Bola mengelilingi objek; titik kamera disebar merata 360° dengan **Fibonacci sphere** (kuning) pada jarak & FOV sama sehingga tidak ada sudut terlewat. Di dalam volume itu, **sampling grid adaptif** (quadtree) menaruh sel rapat di sudut/sambungan/celah, lalu raycast otomatis mendeteksi kulit yang terbuka (`FitAudit.Run`) dan `Sweep` mengujinya di pose lari/lompat.

![Tahap 3 - Grid XYZ + bola kamera](docs/images/04-xyz-sphere.png)

Fungsi kunci di `src/FitAudit.luau`: `SphereViews`, `Adaptive`, `BoxFaces`, `AuditBox`, `Run`, `Sweep`, `Orbit`. Tes matematika mandiri (headless Lune): `tests/FitAudit.check.luau`.

---

### Fase E — Hasil Akhir Lengkap di Roblox Studio (106 Varian Terverifikasi)

Setelah semua temuan grid diterapkan ke 5 slot outfit (baju default Roblox dilepas seluruhnya agar setiap celah kulit langsung terlihat):

#### 1. Sepatu & Boot (Kontur Kaki Organik, Split Pergelangan Kaki)
Sol tidak lagi kotak/badut, mengikuti lekuk anatomis kaki (`footContourRing`), dan boot tinggi dipisah antara bagian telapak (`Foot`, 1 EM) dan betis (`LowerLeg`, 0 EM) supaya **tidak hilang/terpotong saat lari maupun loncat**.

| Samping | Belakang |
|---|---|
| ![Hasil sepatu samping](docs/images/05-result-side.jpg) | ![Hasil sepatu belakang](docs/images/06-result-back.jpg) |

#### 2. Full Set Pria (Idle & Uji Gerak Mid-Run / Lari)
Menggabungkan **Topi Boonie + Jaket Insulated + Celana Cargo + Boot Wading (`BlueCamo`)** dengan baju default dilepas. Pelvis (`LowerTorso`) membungkus rapat dengan clone mesh bertekstur yang sama, siku & lutut memakai ujung membulat (*ball-joint cap*), menghasilkan **0% kulit/pantat/kaki tembus saat lari penuh**.

| Full Set Pria (Idle 3/4) | Uji Gerak Lari / Mid-Run (Samping-Belakang — 0% Tembus) |
|---|---|
| ![Full set pria idle](docs/images/07-fullset-male-idle.jpg) | ![Full set pria mid-run](docs/images/08-fullset-midrun.jpg) |

#### 3. Varian Wanita (Tekstur Prosedural 64×64 + Detail Bordir 16×16)
Dari kerangka kode yang sama, cukup mengganti profil potongan & tema prosedural (`PinkPolka`, `CoralMermaid`, `LavenderQuilt`) untuk menghasilkan Shorts, Waders, hingga Overpants 3-baffle quilted lengkap dengan pita, klip suspender, knee pad, dan badge bordir.

| Shorts (`PinkPolka`) | Waders (`CoralMermaid`) | Overpants (`LavenderQuilt`) |
|---|---|---|
| ![Shorts PinkPolka](docs/images/09-female-shorts.jpg) | ![Waders CoralMermaid](docs/images/10-female-waders.jpg) | ![Overpants LavenderQuilt](docs/images/11-female-overpants.jpg) |

---

## Aturan Bentuk & Gerak yang Terbukti di Lapangan
1. **Pas + melengkung = kelola limb asli dengan tepat:** anggota badan R15 bersudut kotak. Untuk sepatu tertutup & sarung tangan, sembunyikan `Foot`/`Hand` asli saat dipakai (simpan transparansi asli di attribute, kembalikan saat dilepas) agar bentuk luar tetap ramping & organik tanpa kebesaran.
2. **Jangan kaku kotak — gunakan profil cembung & ball-joint cap:** superellipse dengan sudut lembut + ujung membulat di bahu, siku, pinggul, dan lutut agar saat lengan/kaki menekuk tidak membentuk patahan kotak yang kaku.
3. **Pisah di sendi saat gerak:** boot tinggi dipisah di pergelangan (`Foot` + `LowerLeg`), dan celana/pelvis di-weld langsung ke `LowerTorso` (memakai clone 1-EM bertekstur yang sama) sehingga pantat & pinggul tidak pernah menonjol keluar saat lari.
4. **Angka dulu, gambar dulu, baru klaim:** semua ukuran mengacu pada hasil ukur OBB aktual di Studio, dan setiap slot diverifikasi lewat screenshot dengan baju default dilepas.

---

## Aset yang Berhasil Dihasilkan (Proyek ReefCast — 106 Varian Outfit)
Semua dibangun prosedural dari script + 6 tekstur kain/kulit `64×64` + 6 badge bordir `16×16`:
- **Sarung Tangan (Gloves):** 14 item (kiri/kanan, cuff 0-EM, channel grip joran)
- **Slot 1 — Topi (Hats):** 14 varian (Boonie, SunHat, Cap, Beanie — Cowok & Cewek)
- **Slot 2 — Rompi / Jaket:** 30 varian (Vest, Rain, Wading, Anorak, Insulated × 6 tema)
- **Slot 3 — Sepatu (Footwear):** 24 varian (Swallow, Boat, Deck, Wading × 6 tema)
- **Slot 4 — Celana / Waders:** 24 varian (Cargo, Shorts, Waders, Overpants × 6 tema)
- **Alat Pancing:** Joran (Tier 1–5), Reel, Tali, dan Kail prosedural.

Rincian kronologis lengkap ada di [`HISTORY.md`](HISTORY.md).

---

## Isi Repo
| Path | Isi |
|---|---|
| `src/FitAudit.luau` | Kamera bola Fibonacci, grid adaptif, audit clipping raycast, sweep pose |
| `src/FitDebug.luau` | Grid 0,1 stud + sumbu XYZ + kotak anggota badan di Studio |
| `src/SmoothMeshBuilder.luau` | Builder loft cincin & tube → `EditableMesh` |
| `tests/FitAudit.check.luau` | Tes matematika murni (Lune, tanpa perlu buka Studio) |
| `skill/SKILL.md` | Panduan/skill siap pakai untuk agen AI |
| `examples/` | Kode produksi nyata dari ReefCast (`SmoothFishingApparel.luau`, `SmoothOutfitVisual.luau` — butuh modul proyek, bukan standalone) |
| `docs/OUTFIT-PRINCIPLES.md` | Prinsip fit, geometri, gerak, tampilan, dan checklist verifikasi |
| `docs/images/` | 14 foto nyata dari hanya script sebelum grid, ukur kaki grid 7×, sepatu transparan, 4 tahap SVGS, hingga hasil akhir 106 varian |
| [`HISTORY.md`](HISTORY.md) | Riwayat pengembangan lengkap per tanggal |

---

## Keterbatasan (Catatan Jujur)
- **Batas `EditableMesh` client Roblox (~6–8 mesh hidup):** di mode prosedural penuh, memakai 4 slot outfit + joran/reel secara bersamaan sudah mendekati batas client Roblox. Untuk produksi skala besar (semua 5 slot + joran serentak untuk banyak pemain), mesh hasil script sebaiknya di-bake/upload menjadi asset `MeshId` Roblox (0 live `EditableMesh`).
- **Menyembunyikan `Foot`/`Hand` asli:** tidak cocok jika game memakai Layered Clothing standar Roblox pada bagian tersebut.
- **Raycast membaca `CollisionFidelity=Box`:** audit raycast memakai bounding box tabrakan limb, bukan detail chamfer mikro.
- **Klaim keaslian:** teknik kamera bola, quadtree adaptif, dan audit raycast sendiri adalah teknik grafika standar; nilai tambahnya adalah **integrasi praktisnya untuk membuat & mengaudit wearable Roblox murni dari kode Luau tanpa Blender**.

## Lisensi
MIT (lihat [`LICENSE`](LICENSE)) atas nama **Nugraha Andriawan**.

---

## English Summary
**Spherical Volumetric Grid System (SVGS)** is a 100% code-only (Luau) workflow and verification toolkit for building Roblox R15 wearables without Blender — designed to be **faster to iterate** (seconds in code vs. Blender export/re-import loops), **lighter** (runs smoothly on low-spec laptops using 1 cloned `EditableMesh` per slot + 0-EM details), and **easy to integrate** (automatic R15 limb OBB fitting).

This repo documents the **real end-to-end progression** from (0) guessing without a grid (boxy/oversized "clown" shapes & run-cycle clipping), (1) 0.1-stud reference grid, (2) local XYZ axes, (3) Fibonacci camera sphere + adaptive sampling + raycast clipping audit, to (4) **106 verified fishing outfit variants** (Gloves, Hats, Jackets/Vests, Footwear, Pants/Waders across 6 Male/Female procedural themes) with **0% skin/butt/ankle poke-through during full run motion**. See [Keterbatasan](#keterbatasan-catatan-jujur) for honest runtime `EditableMesh` budget notes.
