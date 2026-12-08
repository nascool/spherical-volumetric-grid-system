# Spherical Volumetric Grid System (SVGS)

**Author: Nugraha Andriawan** · Bahasa Indonesia (English summary at the bottom)

Cara membuat dan memeriksa aset 3D untuk Roblox **dari kode (Luau)**, tanpa Blender. Dibuat karena keterbatasan laptop untuk menjalankan Blender. Sudah dipakai di proyek game Roblox pribadi (outfit, sepatu, sarung tangan, topi, jaket, celana, joran, reel). Hasilnya lumayan, dan masih perlu beberapa perbaikan (lihat [Keterbatasan](#keterbatasan)).

> Status jujur: ini **alur kerja + alat audit**, bukan pengganti Blender. Tidak untuk sculpting, retopologi, UV manual, atau rigging.

## Masalah yang dipecahkan
Item yang dipasang di badan avatar sering: terlalu besar, tidak menempel di kulit, kotak (boxy), atau tembus (clipping). Melihat dari satu sudut tidak cukup untuk menemukan itu.

## Dari nol, empat tahap

### Tahap 0 - Tanpa grid
Hanya melihat model utuh dari kamera biasa. Cepat, tapi tidak bisa mengukur: "kelihatannya agak besar" adalah tebakan.

![tanpa grid](docs/images/01-no-grid.png)

### Tahap 1 - Dengan grid kecil
Grid 0,1 stud dipasang di bidang tengah anggota badan (kuning tiap 0,5; biru tiap 0,1) dan kotak merah = ukuran asli bagian tubuh. Sekarang ukuran bisa **dibaca sebagai angka**: lebar, tinggi, dan selisih terhadap kotak merah. Kode: `src/FitDebug.luau`.

![grid kecil](docs/images/02-small-grid.png)

### Tahap 2 - Grid dengan sumbu XYZ
Tiga sumbu berwarna (X merah, Y hijau, Z biru) dengan tanda tiap 0,5 stud. Semua pengukuran memakai kerangka lokal yang sama (bukan arah dunia), jadi "depan/samping/atas" tidak ambigu dan hasil bisa dibandingkan antar-avatar.

![grid xyz](docs/images/03-xyz-grid.png)

### Tahap 3 - Grid XYZ + bola di dalamnya (SVGS penuh)
Bola mengelilingi objek; titik-titik kamera disebar merata dengan **Fibonacci sphere** (kuning). Dari tiap titik, kamera menatap pusat dengan jarak dan FOV yang sama, sehingga tidak ada sudut yang terlewat. Di dalam volume itu, sampling **grid adaptif** (quadtree): sel besar di permukaan halus, sel kecil hanya di tempat yang berubah (sambungan, sudut, celah). Lalu raycast ke permukaan anggota badan: sel yang tidak tertutup item = **celah/tembus** (`FitAudit.Run`), dan `Sweep` mengulangnya di pose lari/lompat.

![xyz + bola](docs/images/04-xyz-sphere.png)

Fungsi kunci di `src/FitAudit.luau`: `SphereViews`, `Adaptive`, `BoxFaces`, `AuditBox`, `Run`, `Sweep`, `Orbit`. Tes mandiri: `tests/FitAudit.check.luau` (Lune).

## Aturan bentuk yang dipelajari
- **Pas + bulat = ganti bagian aslinya.** Anggota badan R15 itu kotak; cangkang bulat yang menutup sudutnya pasti kebesaran. Sembunyikan bagian aslinya saat dipakai (simpan nilai asli di attribute, kembalikan saat dilepas), bangun oval tepat di ukuran anggota badan (k ~ 1,0-1,05), tambah silinder warna kulit di atas manset.
- **Cembung, bukan kotak.** Profil tong (+4-6% di tengah, jangan menyempit), superellipse n ~ 2,3, manset melebar.
- **Angka, bukan kesan:** item vs anggota badan <= +5% per sumbu, sel terbuka = 0, vertex di dalam benda yang dipegang = 0.

Contoh hasil (sepatu bot coklat, versi oval; versi tong belum difoto karena koneksi Studio putus):

| Samping | Belakang |
|---|---|
| ![samping](docs/images/05-result-side.jpg) | ![belakang](docs/images/06-result-back.jpg) |

## Isi repo
| Path | Isi |
|---|---|
| `src/FitAudit.luau` | kamera bola, grid adaptif, audit clipping, sweep pose |
| `src/FitDebug.luau` | grid kecil + kotak anggota badan di Studio |
| `src/SmoothMeshBuilder.luau` | loft cincin -> EditableMesh |
| `tests/FitAudit.check.luau` | tes matematika murni (Lune) |
| `skill/SKILL.md` | skill untuk agen AI (Claude Code dll.) |
| `examples/` | kode sepatu dan outfit nyata dari proyek (butuh modul proyek, bukan mandiri) |
| `docs/OUTFIT-PRINCIPLES.md` | aturan fit, geometri, gerak, tampilan, checklist |
| [`HISTORY.md`](HISTORY.md) | riwayat pengembangan dan daftar aset yang dihasilkan |

## Aset yang dihasilkan (di proyek ReefCast)
Sarung tangan 7 varian x kiri/kanan, topi, jaket, celana, 24 sepatu (4 model x 6 tema), joran, reel/line/hook, tekstur prosedural 64x64 (6 pola) dan 6 lencana 16x16. Rinciannya di `HISTORY.md`. Batas keras: **maks ~8 EditableMesh hidup per klien**, jadi satu mesh per bagian tubuh dan di-clone kiri/kanan.

## Keterbatasan
- Bagian aslinya disembunyikan -> tidak cocok bila game memakai Layered Clothing/animasi kulit.
- Raycast melihat kotak tabrakan (CollisionFidelity=Box), bukan sudut yang di-chamfer.
- Mesh yang dibuat dari kode adalah data runtime; apakah bertahan setelah publish belum diuji.
- Sweep pose lari/lompat belum dijalankan; varian warna lain dan versi perempuan belum difoto ulang setelah perubahan terakhir.
- Konsep "kamera bola + grid adaptif + deteksi clipping" sendiri bukan temuan baru (teknik standar fotogrametri/inspeksi); yang baru hanya **integrasinya** untuk alur Roblox dari kode.

## Lisensi
MIT (lihat `LICENSE`). Referensi gambar sepatu dari proyek tidak disertakan.

---
### English summary
SVGS is a code-only (Luau) workflow to build and verify Roblox 3D items without Blender: view the item (1) without a grid, (2) with a 0.1-stud grid, (3) with a local XYZ-axis grid, (4) with XYZ plus a Fibonacci-sphere camera shell and adaptive sampling; then run an automatic raycast clipping/gap audit and pose sweeps. Key rule: a snug round shell over a box-cornered R15 limb requires hiding the real limb and building a true convex oval. Used in a personal Roblox project with decent results; see Limitations above.
