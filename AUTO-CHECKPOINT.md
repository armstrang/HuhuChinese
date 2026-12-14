# XueCi · Pemulihan progres dan sinkronisasi · 14 Desember 2026

Perbaikan terdahulu sudah masuk main pada 601d8ac. Cabang fix/progress-601d8ac menindaklanjuti empat masalah penyimpanan yang terukur saat audit commit itu. Tidak ada perubahan versi, desain, model atau rilis.

## Apa yang berubah

- M1. Pemeriksaan sy, sl, sp dan tp kini dipakai untuk data lokal dan impor. progress_marks.dart dan progress_rows.dart memeriksa isi sebelum normalisasi. store.dart menjaga sumber rusak dan memakai salinan kerja untuk data yang masih sah. backup.dart dan drive_sync.dart mencegah pembuatan cadangan parsial. Impor manual yang dikonfirmasi dapat memulihkan catatan dan mengarsipkan berkas lama. Cadangan yang terlanjur diekspor sebagai bagian kosong oleh versi lama tidak bisa dibedakan dari pengosongan yang sengaja dilakukan. Gunakan Gabung bila asal cadangan meragukan.
- M2. backup.dart memilih satu baris statistik bicara per hari. Jumlah jawaban lebih banyak menang. Bila jumlah sama, dipilih jumlah skor yang lebih tinggi. Aturan tersebut konsisten jika urutan perangkat ditukar dan tidak menggandakan data saat sinkronisasi diulang. Format lama tidak menyediakan identitas tiap jawaban.
- M3. Undo dan kegagalan penulisan mengembalikan status donatur lokal termasuk ketika sebelumnya tidak ada. Perubahan lokal yang terjadi selama penulisan diputar ulang lewat catatan tindakan di app.dart, lesson/marks.dart, syllabus.dart dan tone_pairs.dart. Tidak mengubah proses pembayaran.
- M4. app.dart membedakan perubahan progres dalam xc_note dari pengaturan tampilan. Langkah, teks latihan, hari penggunaan pola, pasangan nada, profil dan silabus dapat memicu sinkronisasi. drive_sync.dart mengunggah lagi jika ada perubahan selama unggahan. Penanda lokal opsional drivePending di xc_note menjaga permintaan yang belum selesai ketika aplikasi dibuka lagi. Penanda tidak masuk cadangan. Tidak ada perubahan nama berkas penyimpanan atau skema ekspor.

## Cara memeriksa dari mobile

Gunakan Flutter 3.47.7 dan aset proyek. Untuk pengujian dua proses, gunakan direktori sementara yang masih kosong.

```bash
flutter analyze --no-pub
flutter test --no-pub -r expanded test/progress_sync_test.dart test/progress_restart_test.dart
export XC_TMP=$(mktemp -d)
XC_PHASE=save flutter test --no-pub -j 1 test/disk_reaudit_test.dart test/progress_restart_test.dart
XC_PHASE=reopen flutter test --no-pub -j 1 test/disk_reaudit_test.dart test/progress_restart_test.dart
```

## Bukti dan batas uji

- Versi awal 601d8ac gagal 9 dari 10 uji tambahan dari arsip XueCi-Bukti-main-601d8ac.zip. Sesudah perubahan, 10 dari 10 lulus. Pengujian latar belakang yang dulu menghasilkan 0 unggahan dan langkah 2 kini menghasilkan 1 unggahan dengan langkah 4.
- Pada putaran luas lokal, 708 tes lulus dan 3 dilewati. Ada penambahan perlindungan penghitung donatur dan tes lanjutan setelah putaran luas dimulai. Pada kode akhir, analisis Flutter bersih dan 102 tes terarah lulus, termasuk 17 tes regresi baru. Kedua proses terpisah masing-masing meluluskan 2 tes. Angka ini saling tumpang tindih.
- Tes terarah memakai test/progress_sync_test.dart, progress_restart_test.dart, backup_test.dart, deep_audit_test.dart, main_reaudit_test.dart, extended_audit_test.dart, recovery_invariants_test.dart, disk_reaudit_test.dart, lesson_test.dart dan store_test.dart.

Pada uji dua proses, cadangan awal mencatat langkah 2 dan penyimpanan lokal mencapai 6. Proses kedua memulihkan antrean tanpa menunggu 15 menit. Salinan yang diimpor ke direktori lain mempertahankan langkah 6 beserta teks, pola kalimat, silabus dan nada. Respons Drive disimulasikan. Uji pada dua HP fisik dengan akun uji tetap diperlukan sebelum rilis. Periksa koneksi putus saat unggah dan kegagalan daya pada penulisan banyak berkas. Temuan penilaian harga dan stok latihan BCT pada 601d8ac berada di luar perubahan ini.

---

# XueCi · Perbaikan audit main 7d4a7a3 · 14 Desember 2026

Cabang kerja `fix/audit-7d4a7a3` berasal dari `7d4a7a302282f8322c97b2875425de09c56c6b31`. Tujuannya menutup delapan temuan audit dan enam skenario lanjutan tanpa mengganti desain, splash, versi aplikasi, waktu rekam HSKK atau model. Belum digabung ke main. Tidak ada APK, AAB, atau rilis.

## Perubahan dan cara memeriksanya

Lokasi kode berikut relatif terhadap mobile. Kasus tambahan memperluas beberapa temuan sebelumnya.

| Kasus | Perubahan | Bukti pengujian |
|---|---|---|
| D1, R4 | app.dart, hskk.dart, me.dart dan backup.dart mencatat ulang tindakan pengguna jika penulisan gagal saat penggabungan | Dua jawaban bicara tetap dua setelah pembukaan ulang. Edit profil terakhir bertahan |
| D2–D4, R3, R5 | progress_rows.dart, store.dart dan backup.dart memvalidasi baris sebelum menerima cadangan. Berkas lokal rusak tetap dilindungi. Pemulihan memerlukan data sah untuk kategori yang rusak | Baris bicara rusak memblokir unggahan. Empat kolom sy, sl, sp, tp yang rusak ditolak. Berkas lama tanpa kolom tersebut mempertahankan progres |
| D6, U3 | drive_sync.dart dan backup_sheet.dart mengunci impor dan Undo sejak unduhan dimulai | Pengujian widget tidak membuka pemilih selama sinkronisasi dan Undo mengembalikan jawaban awal |
| D8, R6 | Salinan Undo sebelumnya dipindahkan sebelum transaksi dan dikembalikan jika transaksi gagal. Bila penyimpanan Undo baru gagal, pembatalan hanya ada di memori selama sesi aktif. Perbaikan berkas rusak mengarsipkan data asli dan tidak menyediakan Undo ke kondisi rusak. Ada peringatan sebelum konfirmasi dalam empat bahasa | Dua proses Flutter terpisah mempertahankan sembilan ulasan setelah penulisan Undo gagal. Undo lama tidak muncul. Pemulihan gagal tetap menjaga salinan sah sebelumnya |
| D5, R2 | Untuk BCT dan tata bahasa dengan menit dan jumlah ulasan sama, pilih satu baris utuh berdasarkan stabilitas lebih rendah, kesulitan lebih tinggi, lalu jumlah benar lebih rendah. Riwayat HSK mempertahankan jumlah kemunculan terbesar untuk setiap entri lengkap | Dua arah penggabungan memberi hasil yang sama. Dua jawaban berbeda tetap dua. Penggabungan berulang tidak menambah duplikat |
| R1 | Simpan jumlah langkah HSKK yang terus bertambah. Hanya indeks pengambilan soal yang berputar | 24 dari 24 kelompok latihan dan simulasi ujian berpindah setelah melewati batas daftar dan penggabungan |
| K1 | DriveSync.kt mengunggah ke nama sementara. DriveRotation.kt memeriksa hasil baca dan versi sebelum promosi, lalu menjaga cadangan sebelumnya sampai perubahan terlihat | 12 skenario Kotlin, termasuk baca gagal, data berbeda dan perubahan perangkat lain. Tes lama dengan asumsi unggahan langsung menjadi primer digantikan uji dua tahap |
| Speak BCT | talk/dialog.dart dan talk/practice.dart memeriksa harga lengkap, alternatif yang belum pasti, penyangkalan dan koreksi akhir | 23 contoh audit sesuai makna. Seluruh 46 variasi sulit ditolak dan 260 perbandingan benar–salah tetap terdeteksi. Contoh tambahan ada di bct_final_amount_test.dart |

## Verifikasi

- Analisis Flutter bersih. Pengujian luas pada tahap perbaikan awal mencatat 688 lulus dan 3 dilewati. Setelah penyesuaian lanjutan, 135 tes terarah lulus. Pada tujuh berkas regresi baru, 29 tes lulus. Jumlah tersebut tumpang tindih. Dua tes BCT lulus lagi setelah perapian gaya penulisan.
- Folder test memuat extended_audit_test.dart, main_reaudit_test.dart, disk_reaudit_test.dart, overlap_ui_test.dart, recovery_invariants_test.dart, rotation_test.dart dan bct_final_amount_test.dart. Skrip test_android_logic.sh lulus di JVM.
- Pengenalan maksud pada 1.509 teks yang tidak identik dengan data latih tetap 89,00% F1 dan 16/548 salah terima. Dengan gangguan simulasi, 86,47% dan 21/548. Perubahan aturan latihan tidak menjamin target 97% dan 3% pada audio.
- Kompilasi Android offline terhenti di mergeDebugAssets karena dependensi Flutter debug, Google Play Services Auth, Play Asset Delivery dan Review belum tersedia. Pengujian Kotlin hanya mencakup logika terpisah.
- Sebelum rilis, jalankan kompilasi Android dengan dependensi lengkap dan uji di dua HP menggunakan akun Drive uji. Periksa jaringan putus saat promosi, pembukaan ulang setelah paksa tutup, izin mikrofon, pengenalan Mandarin, putar ulang dan gangguan daya. Drive lintas perangkat tidak menyediakan transaksi atomik melalui pemeriksaan ini. Riwayat lama tanpa ID peristiwa tidak selalu bisa membedakan dua kejadian identik pada dua perangkat.

## Menjalankan ulang dari mobile

Gunakan Flutter 3.47.7, Dart 3.13.5, Kotlin 2.2.21 dan Java 21. Siapkan dependensi dan aset proyek. Gunakan direktori sementara kosong khusus tes untuk dua proses.

```bash
flutter analyze --no-pub
bash tool/test_android_logic.sh
flutter test --no-pub -j 3 -r expanded test/{bct_final_amount,recovery_invariants,main_reaudit,rotation,extended_audit,overlap_ui,disk_reaudit}_test.dart
export XC_TMP="$(mktemp -d)"
XC_PHASE=save flutter test --no-pub test/disk_reaudit_test.dart && XC_PHASE=reopen flutter test --no-pub test/disk_reaudit_test.dart
```

## Catatan terdahulu

# Huhu Chinese (XueCi) · 14 Desember 2026

## Status dan acuan

Koreksi lanjutan audit 13 Desember, pada cabang lokal `fix/progress-20261214`. Perbaikan sudah diterapkan ke kode. Verifikasi pada perangkat fisik dan layanan Google masih terbuka. Tidak ada push, PR, pergantian versi, APK, AAB, unggahan Play atau pelatihan model. Belum ada perubahan pada aplikasi yang telah terpasang.

- Basis GitHub main yang diperiksa ialah `a1ff7a1287f85221227bf8e6af00ae409d6b1ca7`.
- Handoff lama dipulihkan ke `78f65511dcc0057cea9da79d254267dab86bf157`. Isi pohon Git cocok dengan checkpoint f00a849 dari sesi sebelumnya.
- Commit perbaikan `7f77775e7ff8553928b75863c0b1b99b1f71248e`. Untuk meneruskan dari berkas, README menjelaskan cara memilih patch. Seluruh jalur di bawah berada dalam mobile kecuali jika disebutkan lain.

## Perbaikan dan keputusan

| Kasus | Perubahan | Lokasi utama |
|---|---|---|
| A1, A2, A11, A14, A15 | Periksa setiap baris sebelum impor. Tolak statistik rusak untuk ID aktif, tetap dukung statistik lama dua kolom dan ID lama di luar silabus. Lindungi berkas lokal yang rusak. Simpan ulasan baru di berkas kerja terpisah dan gabungkan saat pemulihan | lib/data/progress_rows.dart, lib/data/store.dart, lib/app/backup.dart |
| A4 | Pemulihan yang dikonfirmasi bisa memperbaiki catatan dengan cadangan modern yang memiliki data terkait. Pertahankan bita asli sebagai .damaged. Cadangan yang tidak mencakup semua kategori terlindungi tetap ditolak | lib/data/store.dart, lib/app/backup.dart |
| A5, A6 | Pemanggil penyimpanan yang bersamaan menunggu hasil tulis. Jika pemulihan gagal, pasang kembali data awal dan putar ulang jawaban HSK, tata bahasa, dan BCT yang terjadi saat proses berlangsung | lib/app/backup.dart, lib/data/store.dart, lib/engine/learn.dart, lib/app/grammar.dart, lib/app/bct_prog.dart |
| A3, A7, U1 | Undo internal mengembalikan profil kosong. Impor cadangan lama tetap mempertahankan profil HP. Perbarui Undo setelah pemulihan berhasil. Panel menampilkan Undo ketika pemulihan lokal berhasil walau unggahan ditunda | lib/app/backup.dart, lib/ui/backup_sheet.dart |
| A12, U2 | Cadangan yang tidak lengkap tidak boleh disimpan, dibagikan, diunggah atau ditandai sukses. Beri tahu bagian yang bermasalah dalam bahasa Indonesia, Inggris, Thai, atau Vietnam | lib/app/drive_sync.dart, lib/ui/backup_sheet.dart, lib/app/speaking_i18n.dart |
| A9 | Perubahan profil memicu status unggahan tertunda | lib/app/app.dart, lib/app/me.dart |
| A10 | Untuk BCT dan tata bahasa, pakai status FSRS berdasarkan waktu terbaru. Ambil pasangan jumlah ulasan dan jumlah benar dari riwayat terpanjang. Keputusan ini mencegah penurunan 10 ke 1 dan penghitungan ganda, tetapi tidak dapat merekonstruksi semua latihan unik di dua HP tanpa ID per ulasan | lib/app/backup.dart |
| A8, A13 | Bandingkan angka Hanzi, digit dan digit lebar penuh pada tindakan dan satuan yang sama. Jangan tandai penolakan, pertanyaan, atau potongan angka tanpa tindakan sebagai tawaran pasti | lib/app/talk/dialog.dart |

Antrean pembukaan berkas Android kini menyimpan maksimal 16 rujukan URI dengan batas panjang total 32.768 karakter. Baca satu berkas ketika Flutter siap, lalu konfirmasi sesudah pratinjau ditutup. Pemeriksaan JVM mencakup urutan, kapasitas dan pemulihan rujukan di tengah proses. Lihat BackupInbox.kt, MainActivity.kt, lib/app/native.dart, lib/ui/screens.dart, lib/ui/shell.dart serta tool/test_android_logic.sh.

## Bukti pengujian

- Analisis Flutter bersih. Tiga kelompok tes Kotlin/JVM lulus. Semua 19 tes dari paket audit, termasuk 17 kasus yang sebelumnya gagal dan 2 kontrol, lulus. Pengujian lanjutan juga memeriksa buka ulang, arsip, kegagalan bersamaan saat banyak jawaban masuk dan kesesuaian satuan. Tes peta kata kini menggulir daftar statistik yang benar dan memeriksa isi sesudah panel dibuka.
- Kompilasi terpisah enam berkas Kotlin (Listen, TalkRecording, TalkHypotheses, DriveRotation, BackupInbox dan BackupFile) berhasil menggunakan Android SDK 36 dan AndroidX Core 1.16.0. Ini tidak mencakup MainActivity dan integrasi Google Play.
- Putaran lengkap pada kode akhir menghasilkan 1.062 tes Flutter lulus, 0 gagal dan 229 dilewati oleh konfigurasi proyek. Jumlah tes terarah di atas sudah termasuk dalam putaran lengkap. Pemeriksaan tampilan memakai gambar acuan dari checkpoint lama. Percobaan awal dihentikan karena beberapa gambar acuan belum tersedia. Setelah acuan dilengkapi dari kode lama, rangkaian tes dijalankan lagi dari awal tanpa --update-goldens.
- Pada 26 prompt yang masing-masing memuat satu jumlah dalam lima jenis satuan, lima penggantian angka dan dua urutan transkrip memberi 260 perbandingan sintetis. Sebelum perbaikan 130 konflik ditandai, sesudahnya 260. Lihat verification/quantity_check.dart. Uji ini tidak mengukur kemampuan memahami semua maksud percakapan.
- Pada 1.509 teks unik setelah menyingkirkan kecocokan persis dengan berkas latihan, F1 mikro 89,00%, salah terima 16/548 atau 2,92%. Dengan gangguan teks sintetis, F1 86,47% dan salah terima 21/548 atau 3,83%. Model tidak dilatih ulang. Target 97% dan maksimal 3% belum terbukti. Pertahankan penundaan pelatihan sampai ada arahan baru.

## Batas dan pekerjaan berikutnya

1. Gradle offline untuk compileDebugKotlin terhenti saat menyelesaikan dependensi termasuk Flutter embedding debug, Play Services Auth, Play Asset Delivery dan Play Review. Tidak ada perangkat fisik atau akun Drive uji yang terhubung. Pengujian JVM hanya memeriksa logika yang terpisah. Jalankan kompilasi Android lengkap dengan dependensi resmi dan aset proyek pada lingkungan yang mendukungnya sebelum keputusan rilis.
2. Uji akun Drive khusus dengan dua HP, kehilangan jaringan, penyimpanan penuh, file rusak sebagian dan proses dihentikan di tengah pemulihan. Bandingkan isi cadangan sesudah penggabungan. Penulisan atomik masih per berkas. Simulasi kegagalan terkontrol tidak membuktikan ketahanan jika proses dimatikan paksa.
3. Di Android, uji 30 detik Bicara BCT, HSKK berdurasi panjang, izin mikrofon, rekam ulang, putar, kirim serta pembukaan berkas dari pengelola file. Periksa rujukan URI setelah Android membuat ulang aktivitas. Pastikan semua pesan dan fokus TalkBack terbaca.
4. Untuk gangguan penyimpanan, pertahankan berkas asli dan salinan cadangan sehat. Gunakan penggabungan terkonfirmasi dengan data yang sesuai. Jika cadangan tidak mencakup kategori terlindungi, pemulihan otomatis tetap diblokir. Jangan menghapus data pengguna.

---

# Riwayat pekerjaan sebelum audit ulang

Catatan 13 Desember di bawah adalah riwayat. Gunakan bagian 14 Desember di atas untuk status terbaru.

# Huhu Chinese (XueCi) · 13 Desember 2026

## Status pekerjaan

Tujuan sesi ini adalah menuntaskan sembilan kelompok temuan audit 13 Desember dan menjaga progres belajar di Android. Pekerjaan dilanjutkan dari `armstrang/XueCi` pada `main` di `a1ff7a1287f85221227bf8e6af00ae409d6b1ca7`. Salinan kerja sesi lama yang memuat perbaikan setelah audit tidak ditemukan. Kode yang sudah ada di main dipertahankan. Perbaikan dibuat dan diuji ulang pada cabang lokal `fix/progress-backup-bct-20261213` dalam commit `6cc6215a0d49221902f01f69fbbe9ace5e70bd64`.

Belum ada push, PR, build APK atau AAB, perubahan nomor versi, maupun distribusi. Rilis 2.0.7 build 2073 yang sudah terpasang belum menerima perubahan ini. Durasi Bicara BCT tetap 30 detik. Durasi HSKK, splash, tema dan bobot model dipertahankan.

## Perubahan dan cara memeriksa

Semua jalur di bawah berada dalam `mobile/`, kecuali tiga workflow di root. Berkas Kotlin aplikasi berada dalam `android/app/src/main/kotlin/com/armstrang/xueci/`.

| No. | Perubahan | Lokasi utama dan hasil yang diharapkan |
|---|---|---|
| 1 | File progres gagal dibaca | `lib/data/store.dart`, `lib/app/app.dart`. Kunci yang tidak terbaca dikunci, termasuk UTF-8 rusak dan JSON terpotong. Kategori lain tetap dapat disimpan. Impor file yang dikonfirmasi dan berisi seluruh data BCT atau tata bahasa yang diperlukan dapat memperbaiki kedua jenis kunci itu. Salinan bita asli disimpan dengan akhiran `.damaged` sebelum penggantian. |
| 2 | Pemulihan dan status penyimpanan | `lib/app/backup.dart`, `lib/app/speaking_i18n.dart`, `lib/ui/backup_sheet.dart`. Direktori tidak tersedia memicu mode sementara dan peringatan. Pemulihan menunggu hasil tulis. Kegagalan memicu upaya mengembalikan kondisi awal. Ada pesan dalam empat bahasa. |
| 3 | Sinkronisasi Drive | `lib/app/drive_sync.dart`, `DriveSync.kt`, `DriveRotation.kt`. File kosong, rusak atau versi yang tidak didukung tidak ditimpa. Jika file utama tak terbaca, sinkronisasi manual dapat menggabungkan salinan sebelumnya yang valid secara lokal dan menunda unggahan. Periksa akun serta ID kedua file sebelum mengunggah. Bandingkan isi unggahan dengan unduhan sebelum rotasi. Gagal mengganti nama mempertahankan salinan sebelumnya. |
| 4 | Membuka file cadangan | `MainActivity.kt`, `lib/app/native.dart`, `lib/ui/screens.dart`, `lib/ui/backup_sheet.dart`, `lib/ui/shell.dart`. Android menyimpan antrean sebelum tampilan siap. Setiap file mendapat satu pratinjau. Dialog berikutnya menunggu yang sebelumnya ditutup. |
| 5 | Profil 你 | `lib/app/backup.dart`, `lib/app/app.dart`. Profil tersimpan melalui Me.save. Dialog, termasuk pemuatan lama yang belum selesai, mengikuti profil terbaru. Mode gabung mengutamakan profil lokal. Cadangan lama tanpa profil mempertahankan profil di HP. |
| 6 | Tombol berhenti | `lib/ui/talk.dart`, `MainActivity.kt`. Jalur mikrofon ditetapkan saat mulai. Hasil pemeriksaan dukungan yang terlambat tidak mengalihkan tombol berhenti. Permintaan izin yang dibatalkan tidak memulai ulang mikrofon. |
| 7 | Izin mikrofon | `lib/app/app.dart`, `lib/ui/talk.dart`, `Listen.kt`. Kedua jalur menampilkan pesan izin. Hasil batal tidak dinilai sebagai jawaban kosong. |
| 8 | Percakapan dan konflik | `lib/app/talk/dialog.dart`, `practice.dart`, `recognition.dart`. Latihan singkat berlanjut ke permintaan lain ketika jawaban meleset. Jawaban benar tetap menyelesaikan tujuan. Alternatif untuk variasi detail yang berbeda ditandai dalam kedua urutan. Pilihan pengguna menentukan skor. |
| 9 | Alternatif Hanzi dan layanan lokal | `TalkHypotheses.kt`, `Listen.kt`. Entri kosong atau duplikat tidak menurunkan peringkat pilihan yang berbeda. Pengenal lokal Android dicoba lebih dahulu bila paket Mandarin telah dikonfirmasi. `tool/test_android_logic.sh` menguji Hanzi dan rotasi Drive pada workflow `.github/workflows/flutter.yml`, `build-apk.yml` dan `play-test.yml`. |

## Verifikasi lokal

- Flutter 3.47.7 dan Dart 3.13.5. Dependensi tersedia secara offline. Aset dibuat dari sumber menggunakan `python3 mobile/tool/make_assets.py`.
- `flutter analyze --no-pub` bersih. Pemeriksaan `git diff --check` bersih.
- Putaran awal `flutter test --no-pub -j 5 --update-goldens -r expanded` menghasilkan 1.034 lulus dan 229 dilewati. Gambar dari putaran ini menjadi pembanding lokal untuk putaran berikutnya.
- Putaran akhir pada kode final dengan `flutter test --no-pub -j 6 -r expanded` tanpa pembuatan ulang gambar menghasilkan **1.039 lulus, 0 gagal dan 229 dilewati**. Tes opsional mencakup pembuatan materi toko, pratinjau animasi dan pengukuran performa. Tes yang ditambah mencakup kerusakan file, pemulihan manual, profil lama dan pembukaan pratinjau saat aplikasi belum atau sudah berjalan.
- Sebanyak 98 gambar dari screens_test dan 2 gambar Bicara BCT identik secara bita dengan hasil render lokal kode dasar main. Pembanding ini terpisah dari pembuatan ulang gambar selama tes penuh.
- Dua tes tambahan dengan PERF=1 lulus. Pengukuran debug di mesin pengujian tidak mewakili FPS di HP.
- Uji regresi mencakup `test/progress_recovery_test.dart`, `test/talk_recognition_screen_test.dart`, `test/talk_creative_test.dart` dan `test/talk_practice_test.dart`. Ada 27 skenario singkat dengan dua variasi masing-masing, atau 54 variasi dan 108 urutan pasangan transkrip. Ini menguji logika teks. F1 dan tingkat salah terima pada audio nyata belum diukur.
- Tes `test/talk/TalkHypothesesTest.kt` gagal pada baris 16 sebelum perbaikan. Sesudah perbaikan tes tersebut dan `test/drive/DriveRotationTest.kt` lulus dengan `bash tool/test_android_logic.sh`. Ketiga YAML berhasil diurai secara lokal. GitHub Actions belum dijalankan.
- Listen, TalkHypotheses dan TalkRecording berhasil dikompilasi dengan Android SDK 36. Pemeriksaan tipe untuk penghubung Android memakai beberapa pengganti dependensi yang tidak tersedia, termasuk autentikasi Google, Play Review, serta modul aset dan pengenalan suara. Hasil itu tidak memastikan proyek Android lengkap dapat dibangun dengan semua layanan asli.

## Pengukuran pemahaman teks BCT

Evaluator `mobile/test/talk/eval.dart` menjalankan TalkNlu dengan aset `talk_model.json` bawaan. F1 dihitung dari pengenalan maksud dalam teks. Salah terima dihitung per ucapan sulit. Kelima kumpulan berasal dari proyek. Sebagian pernah dipakai untuk menyetel aturan, sehingga hasil ini tidak dapat dipakai sebagai ukuran akurasi pada pengguna baru.

| Kumpulan | Contoh teks | F1 | Salah terima pada kasus sulit |
|---|---:|---:|---:|
| blind_final | 507 | 86,3% | 8/201 |
| blind_val | 493 | 87,9% | 7/195 |
| blind2_all | 994 | 96,5% | 14/270 |
| blind3_all | 510 | 97,5% | 6/150 |
| blind4_all | 510 | 93,2% | 1/152 |
| **Gabungan** | **3.014** | **92,73%** | **36/968 (3,72%)** |

F1 mikro menggunakan 3.029 deteksi tepat, 222 positif palsu dan 253 negatif palsu. Target F1 97% dan salah terima maksimal 3% belum tercapai pada gabungan ini. Uji khusus latihan singkat mencatat 0 dari 664 jawaban salah diterima dan 0 dari 247 jawaban benar ditolak. Hasil itu hanya berlaku untuk contoh uji tersebut. Tidak ada pelatihan model dalam sesi ini.

## Batas verifikasi dan langkah berikutnya

1. Untuk sesi pengganti, periksa cabang, HEAD, status Git dan `CLAUDE.md` lebih dahulu. Jika commit perbaikan sudah ada, jangan terapkan patch lagi. Jika hanya tersedia patch, periksa `git apply --check` pada basis yang sesuai sebelum menerapkannya.
2. Gunakan akun Drive uji dan salinan progres buatan. Coba sinkronisasi pertama, file utama rusak, versi lebih baru, jaringan terputus dan konflik perangkat. Pastikan cadangan lama dapat diunduh kembali. Pengujian di sini menggunakan respons simulasi dan tidak mengakses Drive pengguna.
3. Pada Android fisik, periksa pembukaan dari kondisi tertutup, izin ditolak, rekam dan hentikan, jeda dan buka kembali, putar ulang, serta pengenal Mandarin lokal. Buka file cadangan dari pengelola file saat aplikasi tertutup dan terbuka. Pastikan profil dan progres bertahan setelah aplikasi dihentikan. Untuk masalah force close, catat versi dan log crash Android jika masih terjadi.
4. Bila folder sama sekali tidak dapat dibaca, perbaiki akses atau ruang penyimpanan dahulu. File rusak di luar BCT dan tata bahasa tetap dilindungi. Jangan hapus data aplikasi pengguna. Penulisan per file bersifat atomik, tetapi gangguan daya di tengah pemulihan banyak file belum diuji.
5. Tunggu perintah pemilik untuk push atau build rilis. AAB tetap privat. Pelatihan model tetap ditunda.
