# Audit simulasi HSK dan BCT, 27 Des 2026

Dua putaran. Ke-26 butir sudah diperbaiki pada hari yang sama (tes: `mobile/test/paper_fix_test.dart`); aturannya ada di `CLAUDE.md`,
bagian *Simulations put right*. Butir 3 (layar tetap menyala) baru diuji lewat kode, belum di HP sungguhan. Kode: `mobile/lib/ui/paper*.dart`, `mobile/lib/app/paper.dart`.

## Serius
1. "Versi singkat" di halaman Ujian tidak berpengaruh: `app.mockShort` diisi, tetapi `PaperScreen.short` selalu mulai `false`.
2. Tanpa suara Mandarin, bagian mendengar tetap ada dan bernilai 0 (maksimal 200/300), padahal teksnya bilang dilewati.
3. Layar bisa mati saat rekaman; rekaman berhenti dan jatah putarnya sudah terpakai (HSK 4–6, BCT B: satu kali).
4. Keluar atau aplikasi tertutup = semua jawaban hilang; tidak bisa dilanjutkan.
5. HP rebah + papan ketik: kotak tulis tertutup total di semua soal menulis (HSK 3, 5, BCT B diuji di 800×360).

## Penting
6. Dua ketukan cepat di tombol akhir bagian menutup bagian meski masih ada soal kosong, dan tidak bisa kembali.
7. Ujian kosong tetap disimpan sebagai nilai 0 dan ikut menentukan "jenis soal yang lemah".
8. Soal yang sama bisa muncul dua kali dalam satu ujian: HSK 1 30/200 ujian acak, HSK 3 21/200, BCT A 28/200.
9. Maju lalu mundur satu halaman mengembalikan jatah putar rekaman.
10. Esai (HSK 5–6, BCT B): penuh atau nol; kumpulan kata kunci dapat penuh.
11. Versi singkat HSK 5–6 dan BCT B tetap sekitar satu jam karena esainya penuh.
12. Petunjuk bagian di HSK 1–2 hanya bahasa Mandarin.
13. Memilih level di simulasi mengubah level daftar kata.
14. Riwayat mencampur versi singkat dan penuh; pembahasan hilang setelah ditutup.
15. Nomor soal kacau saat mengulang yang salah ("70/24").
16. TalkBack hanya membaca nomor atau huruf, bukan kalimat dan gambarnya.

## Isi soal
17. HSK 1 `picr e1`: "下雨了，我们坐出租车吧" cocok dengan gambar hujan dan taksi.
18. BCT A `pq c6`: 箱子 bisa berarti kardus atau koper; keduanya ada di pilihan.
19. BCT A `tf c2`: 广告 dengan gambar TV dianggap cocok, padahal layarnya kosong.
20. HSK 2 `pq a2` dan `pq b3`: hanya jawabannya yang bergambar perempuan (妈妈 / 她).
21. Pinyin nama tempat ditulis huruf kecil (zhōngguó).

## Tampilan
22. HP rebah: hanya 1–2 pilihan terlihat; soal gambar terpotong. Teks 160 %: soal pertama pun terpotong di soal mencocokkan.
23. Soal menyisipkan kalimat (HSK 6, BCT B): tempat jawaban jauh di bawah teks.
24. HP kecil + papan ketik (HSK 3, pinyin ke hanzi): soalnya bisa tergeser keluar layar saat mengetik.
25. Bintang hanya untuk satu soal per halaman, dan tidak diingatkan sebelum bagian selesai.
26. BCT hanya 3 paket, HSK 5 lima paket, lalu berulang tanpa pemberitahuan.

## Sudah dibetulkan di putaran kedua (kesalahan gambar baru)
- `man-office-worker` tidak lagi berlatar kantor (soal "你在哪儿工作？" jadi punya dua jawaban).
- Cerita HSKK 小明 (他) memakai gambar pelajar laki-laki (`student-man`).

## Lulus
Semua halaman 8 ujian di 360×640 teks 160 %, 800×360, dan 1100×760 sampai hasil tanpa error; memutar HP tidak menghapus jawaban;
waktu habis saat mengetik tetap menyimpan tulisan.
