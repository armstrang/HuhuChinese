# Rencana rilis Huhu Chinese (dulu XueCi Mandarin) di Google Play

Sebelum rilis 2.1.0 (dicatat 24 Des 2026): unggah teks dan screenshot baru dari `store/`, lalu perbarui situs (`docs/index.html` dan gambarnya masih 2.0.9; situs langsung tayang setiap push, jadi ubah bersamaan dengan rilis).

Status 12 Desember 2026: versi terbaru **v2.0.7** (tag di `main`). v2.0.6 menambah pelajaran berpandu, tokoh 你, suara dialog
(paket suara on-demand lewat Play) dan rekaman suara sendiri di role-play; kebijakan privasi diperbarui 12 Des 2026 untuk keduanya.
Review editorial teks pelajaran HSK 1–6 dan cerita h4–h6 selesai 25 Des 2026; tinggal smoke test 5 menit di HP fisik dan samakan Data safety di Play Console dengan `store/listing.md` (29 Des 2026: "ya, mengumpulkan", karena sinkron Drive opsional dan catatan teknis Google Play Billing; pengembang tetap tidak menerima data).

Status 7 Desember 2026: aplikasi bernama **Huhu Chinese** (paket tetap `com.armstrang.xueci`); rilis stabil v1.15 sudah
terbit, v2.0 (Josh: "perubahan total") dibangun dari `main` dengan `[release final 2.0]` (APK di GitHub, AAB terenkripsi ke branch `aab-out`).
Langkah AAB di `build-apk.yml` gagal kalau secret `XC_UPLOAD_*` kosong, jadi rilis yang lulus berarti kuncinya terpasang.
Donasi 护法 (Google Play Billing, konsumable sekali bayar) memberi penghargaan tampilan saja; pembayaran diproses
Google Play. Isian Data safety yang berlaku ada di `store/listing.md`.

Status per 20 Oktober 2026 (riwayat): akun Play Console, GitHub Pages, email kontak, 12 tester dan uji di HP sudah siap (Josh). Saat itu aplikasi (Flutter) diuji sebagai 1.0-alpha (pre-release `v1.0-alpha-N` di
GitHub Releases). Centang item di bawah saat selesai.

## 1. Keputusan

- [x] **Nama paket: `com.armstrang.xueci`.** Tidak bisa diganti setelah terbit di Play.
- [x] **Jenis akun developer: pribadi.** Akun yang dibuat setelah 13 November 2023 wajib uji tertutup dengan
  **minimal 12 tester selama 14 hari berturut-turut** sebelum boleh rilis ke publik. Kumpulkan calon tester dari sekarang.
- [x] **Model bisnis: gratis, tanpa iklan** (Josh, 19 Okt 2026). Pembelian sekali bayar "Pendukung" yang tidak mengunci
  materi belajar bisa dipertimbangkan setelah akun Play aktif.
- [x] **Izin `INTERNET` tetap ada** (Josh, 19 Okt 2026). Sekarang dipakai hanya untuk Google Play (donasi, pengecekan
  pembayaran terlambat saat aplikasi dibuka, lembar ulasan, unduhan model pengenal suara) dan sinkron Google Drive bila
  pengguna menyalakannya. Tidak ada server Huhu Chinese. Isian Data safety: `store/listing.md`.
- [x] **Sinkron Google Drive: dibuat, opsional** (keputusan Okt 2026 "tidak dibuat" sudah diganti). Mati sampai pengguna
  menyalakannya di layar Cadangan; izin `drive.appdata` saja, file cadangan ke folder aplikasi tersembunyi di Drive
  pengguna sendiri. Kode cadangan + Android Auto Backup tetap ada.
- [ ] **APK di GitHub tetap dibagikan setelah ada versi Play?** Mulai 30 September 2026 Indonesia mewajibkan aplikasi
  didaftarkan oleh developer terverifikasi (cek detailnya di Android Developer Console). Kalau APK GitHub tetap
  dibagikan, daftarkan nama paketnya juga.

## 2. Kunci tanda tangan

APK di GitHub (rilis dan alpha) ditandatangani **kunci sideload** dari secret `XC_SIGN_*`, dibuat sekali lewat workflow
manual **Make sideload key** (Des 2026). Kunci lama `keystore/xueci.jks` beserta sandinya dulu ada di repo publik, jadi
sudah dihapus dan tidak dipakai lagi (masih ada di riwayat git). Akibatnya pengguna APK GitHub perlu buat cadangan,
copot aplikasi lama, lalu pasang versi baru sekali saja; pengguna Play tidak terpengaruh.

- [x] **Kunci sideload dibuat** (Josh, dari HP, 15 Des 2026): secret `XC_SIGN_*` terisi, Certificate SHA-1
  `35:44:E5:71:B0:B4:7F:82:F2:DD:C1:FF:B0:EF:56:B7:C6:D4:75:AD`. Langkahnya ada di kepala file
  `.github/workflows/make-sideload-key.yml`; jangan dijalankan lagi dengan *replace* kecuali Josh memutuskan.
- [ ] **Login Google Drive untuk APK GitHub** (Josh, setelah kunci sideload dibuat): tanpa ini APK yang ditandatangani
  kunci baru menampilkan "Sinkronisasi Google Drive belum diaktifkan untuk build ini" saat sinkron Drive dinyalakan.
  1. SHA-1 kunci sideload: `35:44:E5:71:B0:B4:7F:82:F2:DD:C1:FF:B0:EF:56:B7:C6:D4:75:AD` (dari ringkasan run **Make
     sideload key** 15 Des 2026; sidik jari ini bukan rahasia).
  2. Google Cloud Console → proyek OAuth Huhu Chinese → **APIs & Services → Credentials → Create credentials → OAuth
     client ID**.
  3. Application type **Android**, package name `com.armstrang.xueci`, tempel SHA-1 tadi, lalu **Create**.
  4. Dua klien Android yang sudah ada tetap dibiarkan: kunci Play App Signing (pengguna Play) dan kunci Alpha lama
     (SHA-1 `AA:FE:57:…`). Klien Alpha lama boleh dihapus setelah pengguna APK GitHub pindah ke kunci baru. Klien
     Play jangan diubah.
- **Aturan tanda tangan** (Claude dan Antigravity sama-sama mengerjakan repo ini): APK hanya ditandatangani di GitHub
  Actions dari secret `XC_SIGN_*`; bundle Play ditandatangani kunci upload (`XC_UPLOAD_*`) lalu ditandatangani ulang
  oleh Play App Signing. Jangan ubah pengaturan tanda tangan (`signingConfigs` di `build.gradle.kts`, langkah tanda
  tangan di workflow, `make-sideload-key.yml`) dan jangan commit keystore, sandi atau token. APK yang dibangun di
  komputer lain memakai kunci debug komputer itu: sinkron Google Drive tidak jalan di APK itu kecuali SHA-1 kunci
  debug-nya didaftarkan sebagai klien OAuth Android `com.armstrang.xueci`. Jangan bagikan APK seperti itu.

Untuk Play:

- [x] **Upload key dibuat** (20 Okt 2026, oleh Claude karena Josh tidak punya komputer; file `.jks` + kata sandi
  disimpan Josh, tidak ada di repo). Cara manual, kalau suatu saat perlu kunci baru: **buat upload key** di komputer sendiri (jangan di repo, jangan kirim ke siapa pun), simpan baik-baik:

  ```
  keytool -genkeypair -v -keystore xueci-upload.jks -alias upload -keyalg RSA -keysize 4096 -validity 10000
  base64 -w0 xueci-upload.jks > upload.b64      # Windows: certutil -encode xueci-upload.jks upload.b64
  ```
- [x] Isi di repo → **Settings → Secrets and variables → Actions** (terbukti: AAB v1.15, 5 Des 2026, lulus langkah kunci upload): `XC_UPLOAD_KEYSTORE_B64` (isi `upload.b64`),
  `XC_UPLOAD_STORE_PASSWORD`, `XC_UPLOAD_KEY_ALIAS` (`upload`), `XC_UPLOAD_KEY_PASSWORD`. Bundle (.aab) rilis berikutnya
  ditandatangani dengan kunci ini; tanpa secret itu, bundle memakai kunci uji dan jangan diunggah ke Play.
- [ ] Di Play Console pilih **Play App Signing**.

## 3. Pekerjaan teknis

- [x] Target SDK 36 (Android 16), edge-to-edge, splash screen.
- [x] Android App Bundle (.aab) dibuat CI bersama APK.
- [x] Font dibundel, belajar berjalan offline (kecuali donasi, sinkron Drive opsional, dan unduhan paket Play); kebijakan
  privasi di `docs/privacy/index.html` (ID + EN lengkap, ringkasan TH + VI, terakhir diperbarui 30 Des 2026).
- [x] Kontras teks diuji otomatis di setiap layar dan tema.
- [x] **Uji di HP sungguhan** (alpha, Josh 20 Okt 2026): pindah progres dari versi sebelumnya, tampilan dan kelancaran, notifikasi
  pengingat (jam yang dipilih, diam setelah latihan, tetap ada setelah restart), widget, berbagi kartu, Android 15/16
  (gesture dan 3 tombol, keyboard, lanskap).
- [x] **GitHub Pages** untuk kebijakan privasi: repo → **Settings → Pages** → *Deploy from a branch* → `main`, folder
  `/docs`. Alamatnya: **https://armstrang.github.io/HuhuChinese/privacy/** (diisi di Play Console).
- [x] **Lisensi suara Kokoro** (dicek ulang 12 Des 2026): model card Kokoro-82M-v1.1-zh menyatakan Apache-2.0, data Mandarin
  diberikan LongMaoData; kredit ada di `NOTICE` dan Tentang → Lisensi. Rincian: `content/story/VOICE-LICENSE.md`.
- [x] **Lisensi data.** `harukicoder/hsk30`: tabel level MIT, korpus CC BY 4.0. Daftar kata kita berasal dari tabel level
  (MIT): teks lisensinya ada di aplikasi (Bantuan → Tentang → Lisensi, bersama lisensi font OFL) dan di
  `content/LICENSE-hsk30.txt`.

## 4. Halaman toko (Play Console → Store listing)

Teks ada di `store/listing.md`.

- [x] Nama aplikasi: **Huhu Chinese: Learn HSK & BCT** (Inggris, judul yang tayang di Play) dan **Huhu Chinese: Belajar Mandarin** (Indonesia), sama dengan `store/listing.md` (sebelumnya Huhulingo, sebelum itu XueCi Mandarin); deskripsi singkat dan lengkap (ID + EN).
- [x] Ikon 512×512: `art/play-icon-512.png`.
- [x] Feature graphic 1024×500 (`store/feature-*.png`) dan 8 screenshot HP 1080×2160 per bahasa (`store/listing/`, 28 Des 2026).
- [x] Email kontak di Play Console (wajib, tampil di halaman toko).
- [ ] Kuesioner rating konten (IARC), target usia 13+, Data safety (jawaban di `store/listing.md`), dan deklarasi layanan latar depan bila diminta.

## 5. Bundle untuk uji Play

Workflow **Play test bundle** (Actions → *Play test bundle* → *Run workflow* di `main`) membuat `.aab` bertanda tangan
upload key, versi `<versi pubspec>-beta.N` (versionCode 2120 + run; rilis = 2000 + run `build-apk`, alpha = 1900 + run).
Setelah 2.1.0 (versionCode ≥ 2173) tayang di Play, angka 2120 di `play-test.yml` terlalu rendah dan Play akan menolak
bundle uji: naikkan dulu ke antara rilis terakhir dan nomor run `build-apk` berikutnya. Tidak menerbitkan apa pun di GitHub: unduh `.aab` dari
*Artifacts* di halaman run itu, lalu unggah di Play Console → Testing. Gagal dengan pesan jelas kalau secret
`XC_UPLOAD_*` belum diisi.

## 6. Urutan

1. Buat akun Play Console dan selesaikan verifikasi identitas (bisa beberapa hari).
2. Selesaikan uji alpha di HP, buat upload key, lalu unggah AAB ke *internal testing*.
3. *Closed testing* dengan ≥12 tester selama 14 hari.
4. Ajukan akses produksi, tunggu review, lalu rilis v1.0.

## Sumber

- [Target API level requirements — Android Developers](https://developer.android.com/google/play/requirements/target-sdk)
- [Testing requirements for new personal developer accounts — Play Console Help](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en)
- [Android developer verification, 30 Sept 2026 — Malaysian Wireless](https://www.malaysianwireless.com/2026/06/google-android-developer-verification-sept-30/)
