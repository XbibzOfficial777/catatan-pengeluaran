# Changelog Catatan Pengeluaran

Semua perubahan penting pada **Catatan Pengeluaran** dicatat di dokumen ini.

## [1.6.3] - 2026-12-05

### Improved

- Halaman utama kini bisa digeser: swipe kiri/kanan di konten untuk pindah tab Ringkasan ↔ Pengeluaran ↔ Hutang ↔ Tabungan, tidak harus tap bottom bar atau menggeser pill glass-nya.

## [1.6.2] - 2026-12-05

### Improved

- UI jauh lebih ringan: kartu di dalam list (pengeluaran, hutang, metric, akun, anggaran) kini memakai glass bening ringan tanpa BackdropFilter blur mahal, sehingga scroll mulus di HP low-end. Blur asli hanya untuk AppBar, bottom bar, FAB, dan kartu hero.
- Bottom bar bisa digeser: swipe kiri/kanan pada pill glass untuk pindah tab (Ringkasan/Pengeluaran/Hutang/Tabungan), selain tap seperti referensi liquid glass.

## [1.6.1] - 2026-12-05

### Fixed

- Bug oval raksasa v1.6.0: panel Liquid Glass mengembang setinggi layar di slot bottom bar karena `Container` ikut menentukan ukuran Stack. Kini backdrop blur memakai `Positioned.fill` dan hanya konten yang menentukan ukuran panel; bottom bar dibatasi tinggi 64px.

## [1.6.0] - 2026-12-05

### Added

- UI Liquid Glass bening (port `@ybouane/liquidglass`): panel glass dengan backdrop blur, bevel, fresnel, specular, dan chromatic fringe pada AppBar, bottom bar, FAB, serta semua kartu (Uang Saku, Total Pengeluaran, Metric, Akun, Anggaran, Tabungan, Pengeluaran/Hutang).
- Background ambient Liquid Glass (blob orange/mint/sky) agar refraksi glass terbaca di terang dan gelap.
- Preset glass: clear/bening, frosted, dark, button, magnifier dome, dan pill tab indicator.

### Fixed

- Tabrakan UI/UX: sheet Pengaturan, Pusat Fitur Keuangan, dan Pengingat yang transparan sehingga dashboard menembus — kini opaque dengan background surface.
- Judul AppBar kepotong ("Cat...") karena 5 tombol aksi — kini 2 aksi langsung + menu overflow.
- FAB dan bottom bar menutupi konten — padding ListView disesuaikan (atas 96, bawah 180) dan bottom bar menjadi pill glass melayang.

## [1.5.0] - 2026-08-22

### Added

- Transaksi cepat dari action notification pengingat.
- OCR struk on-device pada Android/iOS dengan fallback input manual pada Web.
- Merchant, teks struk, klasifikasi bisnis, penanda deductible pajak, dan nominal pajak pada pengeluaran.
- Kategori merchant otomatis dengan aturan kata kunci bawaan dan aturan custom pengguna.
- Batas pengeluaran harian berdasarkan sisa anggaran kategori dan sisa hari bulan berjalan.
- Deteksi pola transaksi berulang dan tombol untuk menjadikannya transaksi berulang.
- Rekonsiliasi saldo akun/dompet dengan histori selisih saldo aktual.
- Split bill dengan pembagian nominal, daftar peserta, dan status pembayaran tiap peserta.
- Pusat fitur finansial yang scrollable untuk target keuangan, analisis, dan status offline-first.
- Sheet Excel tambahan untuk Split Bill serta laporan Bisnis & Pajak.
- Koleksi fitur baru masuk ke backup `.bibzcup` XML/HMAC dan tetap kompatibel dengan backup versi lama.

### Improved

- Flutter Web tetap dapat dibuild karena OCR memakai conditional platform implementation.
- OCR dipin ke `google_mlkit_text_recognition` 0.16.0 yang kompatibel dengan Dart 3.8.1/Flutter 3.32.1.
- Deployment target iOS dinaikkan ke 15.5 sesuai minimum ML Kit.
- VersionCode metadata updater memakai `2020` untuk varian arm64-v8a dan `baseVersionCode` `20` agar perbandingan split APK konsisten.

## [1.4.0] - 2026-08-21

### Test Release

- Rilis pengujian updater dari versi 1.3.9 ke 1.4.0.
- Metadata memakai versionCode arm64-v8a `2019` dan menyimpan baseVersionCode `19`, sehingga APK arm64 lama dengan build `2018` dapat mendeteksi update 1.4.0.
- Asset universal dan arm64-v8a tetap tersedia untuk menguji pemilihan arsitektur otomatis.

## [1.3.9] - 2026-08-21

### Added

- Fallback metadata updater melalui Gist publik setelah raw GitHub dan sebelum Contents API.
- Deteksi ABI Android melalui `Build.SUPPORTED_ABIS` untuk memilih APK arm64-v8a atau universal secara otomatis.
- Fallback unduhan dari APK arm64-v8a ke APK universal bila asset arm64 gagal diambil.
- Jadwal cek update dengan pilihan nonaktif, per menit saat aplikasi terbuka, 15 menit, per jam, 6 jam, per hari, dan interval custom.

### Improved

- Scheduler background Android memakai alarm inexact dengan batas praktis minimum 15 menit; interval lebih kecil tetap berjalan sebagai timer foreground.
- Metadata versi dan release notes diperbarui ke build 18.

## [1.3.8] - 2026-08-21

### Improved

- Changelog sekarang dirender sebagai Markdown di dalam aplikasi, termasuk heading, daftar, penekanan, code, dan blockquote.
- Renderer Markdown memakai `flutter_markdown_plus` versi 1.0.7 yang kompatibel dengan Dart 3.8.1/FlutLab.
- Dialog changelog tetap scrollable dan teksnya dapat dipilih untuk disalin.

## [1.3.7] - 2026-08-21

### Fixed

- Updater memakai raw GitHub sebagai sumber metadata utama sehingga tidak bergantung pada rate limit Contents API yang dapat mengembalikan HTTP 403.
- Contents API tetap tersedia sebagai fallback, dengan User-Agent resmi dan validasi metadata yang lebih ketat.
- Pesan ketika tidak ada update sekarang menampilkan versi/build lokal serta versi/build server untuk membantu diagnosis.

## [1.3.6] - 2026-08-21

### Added

- Changelog resmi dari GitHub yang ditampilkan satu kali setelah aplikasi selesai diperbarui.
- Tutorial onboarding untuk instalasi pertama dengan panduan pencatatan pengeluaran, hutang/piutang, tabungan, backup, dan restore.
- Menu tekan lama pada riwayat pengeluaran dan hutang dengan pilihan edit, hapus, serta tandai lunas.
- Pratinjau lampiran gambar langsung dari riwayat pengeluaran dan hutang.
- Metadata updater dan release asset universal serta arm64-v8a untuk versi 1.3.6.

### Fixed

- Penghapusan tujuan Tabungan sekarang langsung dikembalikan ke halaman utama dan disimpan secara persisten.
- Hapus tujuan Tabungan tidak lagi meninggalkan item lama setelah sheet ditutup.
- Lampiran yang hilang atau rusak menampilkan placeholder yang aman, bukan menyebabkan halaman gagal dirender.

### Improved

- Alur update memakai `CHANGELOG.MD` GitHub dengan cache-busting dan fallback error yang aman.
- Status onboarding dan versi changelog terakhir disimpan secara lokal agar dialog tidak muncul berulang.
- APK release tetap dibuild dalam dua varian: universal dan arm64-v8a.

## [1.3.3] - 2026-08-21

- Audit keamanan dan keandalan data.
- Restore lintas perangkat dengan integritas backup yang lebih ketat.
- Hardening gambar, updater terverifikasi, dan perbaikan build Flutter 3.32/FlutLab.

## [1.3.2] - 2026-08-21

- Perbaikan updater aplikasi, restore `.bibzcup`, cache-busting metadata, dan fallback download GitHub Release.
