/// 4-language (id, en, th, vi) copy of a learner's first steps (Josh, 26 Dec 2026: "pengalaman yang sangat mudah"): the
/// welcome, the six small lessons on the Chapter Map (Stage 0), which also stand at the start. Short lines, one thought each.
library;

import 'speaking_i18n.dart' show spkText;

class FirstCopy {
  final String lang;
  const FirstCopy(this.lang);
  String _t(String id, String en, String th, String vi) => spkText(lang, id, en, th, vi);

  // ---- the welcome
  String get hi => _t('Halo! Aku Huhu.', 'Hi! I\'m Huhu.', 'สวัสดี! ฉันชื่อหูหู', 'Chào bạn! Mình là Huhu.');
  String get ask => _t('Pernah belajar Mandarin?', 'Have you studied Mandarin before?', 'เคยเรียนภาษาจีนไหม?', 'Bạn đã từng học tiếng Trung chưa?');
  String get never => _t('Belum pernah', 'No, never', 'ยังไม่เคย', 'Chưa bao giờ');
  String get neverD => _t('Tenang, mulai dari nol', 'No worries, we start from zero', 'ไม่ต้องกังวล เริ่มจากศูนย์', 'Yên tâm, bắt đầu từ con số không');
  String get already => _t('Sudah pernah', 'Yes, I have', 'เคยเรียนแล้ว', 'Đã từng học');
  String get where => _t('Kita cari levelmu', 'Let\'s find your level', 'มาหาระดับของคุณกัน', 'Cùng tìm trình độ của bạn');
  String get whereD => _t(
    'Tes penempatan membuka level yang cocok buatmu. Level di atasnya terbuka nanti, setelah kamu siap.',
    'The placement test opens the level that fits you. The levels above it open later, once you are ready.',
    'แบบทดสอบวัดระดับจะเปิดระดับที่เหมาะกับคุณ ระดับที่สูงกว่าจะเปิดเมื่อคุณพร้อม',
    'Bài kiểm tra trình độ mở cấp phù hợp với bạn. Các cấp cao hơn sẽ mở khi bạn sẵn sàng.',
  );
  String get test => _t('Ikut tes penempatan', 'Take the placement test', 'ทำแบบทดสอบวัดระดับ', 'Làm bài kiểm tra trình độ');
  String get atOne => _t('Mulai dari HSK 1 saja', 'Just start at HSK 1', 'เริ่มที่ HSK 1 เลย', 'Bắt đầu từ HSK 1');
  String get atOneD => _t('Tesnya bisa diambil nanti', 'You can take the test later', 'ทำแบบทดสอบทีหลังได้', 'Có thể làm bài kiểm tra sau');
  String get restore => _t('Ambil kemajuan lama', 'Get my old progress', 'นำความคืบหน้าเดิมกลับมา', 'Lấy lại tiến độ cũ');
  String get restoreD => _t('Dari Google Drive atau file cadangan', 'From Google Drive or a backup file', 'จาก Google ไดรฟ์หรือไฟล์สำรอง', 'Từ Google Drive hoặc tệp sao lưu');
  String get langL => _t('Bahasa', 'Language', 'ภาษา', 'Ngôn ngữ');

  // ---- a lesson
  String get go => _t('Lanjut', 'Continue', 'ต่อไป', 'Tiếp tục');
  String get replay => _t('Dengar lagi', 'Hear it again', 'ฟังอีกครั้ง', 'Nghe lại');
  String get noSound => _t('Suara tidak keluar. Naikkan volume media.', 'No sound. Turn up the media volume.', 'ไม่มีเสียง ลองเพิ่มเสียงสื่อ', 'Không có tiếng. Hãy tăng âm lượng phương tiện.');
  String toneName(int t) => switch (t) {
    1 => _t('datar', 'flat', 'เรียบ', 'ngang'),
    2 => _t('naik', 'rising', 'ขึ้น', 'đi lên'),
    3 => _t('rendah', 'low', 'ต่ำ', 'xuống thấp'),
    5 => _t('pendek', 'short', 'สั้น', 'ngắn'),
    _ => _t('jatuh', 'falling', 'ตก', 'rơi xuống'),
  };
  String toneN(int t) => t == 5 ? _t('Nada netral', 'Neutral tone', 'เสียงเบา', 'Thanh nhẹ') : _t('Nada $t', 'Tone $t', 'เสียง $t', 'Thanh $t');

  // ---- Stage 0 at the start
  String get chapter1 => _t('Mulai Bab 1', 'Start Chapter 1', 'เริ่มบทที่ 1', 'Bắt đầu Bài 1');
  String get ready1 => _t('Siap mulai Bab 1?', 'Ready for Chapter 1?', 'พร้อมเริ่มบทที่ 1 ไหม?', 'Sẵn sàng vào Bài 1 chưa?');
  String get later0 => _t(
    'Pengenalan suara tadi ada di Peta Bab, Tahap 0. Buka kapan saja.',
    'The introduction to the sounds is on the Chapter Map, Stage 0. Open it any time.',
    'บทแนะนำเสียงอยู่ในแผนที่บทเรียน ขั้น 0 เปิดได้ทุกเมื่อ',
    'Phần làm quen âm thanh nằm ở Bản đồ bài, Giai đoạn 0. Mở lúc nào cũng được.',
  );
  String get justHear => _t('Dengarkan saja. Tidak perlu dihafal.', 'Just listen. Nothing to memorise.', 'แค่ฟังก็พอ ไม่ต้องท่องจำ', 'Chỉ cần nghe. Không phải học thuộc.');
  String get toHome => _t('Ke Beranda', 'Go to Home', 'ไปหน้าแรก', 'Vào Trang chủ');
  String get skip => _t('Lewati', 'Skip', 'ข้าม', 'Bỏ qua');

  // ---- the six lessons
  static const lessons = 6;

  /// (name, what you can do after it)
  (String, String) lesson(int i) => switch (i) {
    0 => (_t('Menyapa', 'Saying hello', 'ทักทาย', 'Chào hỏi'), _t('Halo, terima kasih, sampai jumpa', 'Hello, thank you, goodbye', 'สวัสดี ขอบคุณ ลาก่อน', 'Xin chào, cảm ơn, tạm biệt')),
    1 => (_t('Suara datar dan jatuh', 'Flat and falling', 'เสียงเรียบและเสียงตก', 'Giọng ngang và rơi'), _t('Nada 1 dan nada 4', 'Tone 1 and tone 4', 'เสียง 1 และเสียง 4', 'Thanh 1 và thanh 4')),
    2 => (_t('Suara naik dan rendah', 'Rising and low', 'เสียงขึ้นและเสียงต่ำ', 'Giọng lên và thấp'), _t('Nada 2 dan nada 3', 'Tone 2 and tone 3', 'เสียง 2 และเสียง 3', 'Thanh 2 và thanh 3')),
    3 => (_t('Bunyi yang mirip', 'Sounds that look alike', 'เสียงที่คล้ายกัน', 'Những âm giống nhau'), _t('q dan ch, x dan sh, j dan zh', 'q and ch, x and sh, j and zh', 'q กับ ch, x กับ sh, j กับ zh', 'q và ch, x và sh, j và zh')),
    4 => (_t('Huruf dari gambar', 'Characters from pictures', 'ตัวอักษรจากภาพ', 'Chữ từ hình vẽ'), _t('Orang, gunung, pohon, air, mulut', 'Person, mountain, tree, water, mouth', 'คน ภูเขา ต้นไม้ น้ำ ปาก', 'Người, núi, cây, nước, miệng')),
    _ => (_t('Kalimat pertama', 'Your first sentences', 'ประโยคแรก', 'Những câu đầu tiên'), _t('Tanya kabar dan memperkenalkan diri', 'Ask how someone is, say who you are', 'ถามทุกข์สุขและแนะนำตัว', 'Hỏi thăm và giới thiệu bản thân')),
  };

  /// the last page of a lesson: what the learner can do now
  String done(int i) => switch (i) {
    0 => _t('Kamu sudah kenal tiga sapaan pertama.', 'You have met your first three greetings.', 'คุณรู้จักคำทักทายสามคำแรกแล้ว', 'Bạn đã làm quen ba lời chào đầu tiên.'),
    1 => _t('Kamu sudah kenal dua nada.', 'You have met two tones.', 'คุณรู้จักสองเสียงแล้ว', 'Bạn đã làm quen hai thanh điệu.'),
    2 => _t('Keempat nada sudah kamu kenal.', 'You have met all four tones.', 'คุณรู้จักครบทั้งสี่เสียงแล้ว', 'Bạn đã biết cả bốn thanh điệu.'),
    3 => _t('Kamu sudah mendengar beda bunyinya.', 'You have heard how they differ.', 'คุณได้ฟังความต่างของเสียงแล้ว', 'Bạn đã nghe chúng khác nhau thế nào.'),
    4 => _t('Kamu sudah melihat 7 huruf Mandarin.', 'You have met 7 Chinese characters.', 'คุณรู้จักอักษรจีน 7 ตัวแล้ว', 'Bạn đã làm quen 7 chữ Hán.'),
    _ => _t('Kamu sudah kenal lima kalimat pertama.', 'You have met your first five sentences.', 'คุณรู้จักห้าประโยคแรกแล้ว', 'Bạn đã làm quen năm câu đầu tiên.'),
  };
  String next(String name) => _t('Lanjut: $name', 'Next: $name', 'ต่อไป: $name', 'Tiếp: $name');
  String get enough => _t('Cukup untuk hari ini', 'That\'s enough for today', 'พอแค่นี้สำหรับวันนี้', 'Hôm nay thế là đủ');

  // ---- lesson 1
  String get hello => _t('Halo', 'Hello', 'สวัสดี', 'Xin chào');
  String get thanks => _t('Terima kasih', 'Thank you', 'ขอบคุณ', 'Cảm ơn');
  String get bye => _t('Sampai jumpa', 'Goodbye', 'ลาก่อน', 'Tạm biệt');
  String get n1 => _t('Bisa dipakai kapan saja, kepada siapa saja.', 'Use it any time, with anyone.', 'ใช้ได้ทุกเวลา กับทุกคน', 'Dùng lúc nào, với ai cũng được.');
  String get n2 => _t('Suku kata kedua pendek dan ringan.', 'The second syllable is short and light.', 'พยางค์ที่สองสั้นและเบา', 'Âm tiết thứ hai ngắn và nhẹ.');
  String get n3 => _t('Secara harfiah: bertemu lagi.', 'Word for word: see again.', 'แปลตรงตัวว่า: พบกันอีก', 'Nghĩa đen: gặp lại.');

  // ---- lessons 2 and 3
  String get mother => _t('ibu', 'mother', 'แม่', 'mẹ');
  String get scold => _t('memarahi', 'to scold', 'ดุ', 'mắng');
  String get eight => _t('delapan', 'eight', 'แปด', 'tám');
  String get dad => _t('ayah', 'dad', 'พ่อ', 'bố');
  String get hemp => _t('rami', 'hemp', 'ป่าน', 'cây gai');
  String get horse => _t('kuda', 'horse', 'ม้า', 'con ngựa');
  String get teaW => _t('teh', 'tea', 'ชา', 'trà');
  String get water => _t('air', 'water', 'น้ำ', 'nước');
  String get person => _t('orang', 'person', 'คน', 'người');
  String tone(int t) => switch (t) {
    1 => _t('Tinggi dan datar, seperti menahan satu not.', 'High and flat, like holding one note.', 'สูงและเรียบ เหมือนลากโน้ตเดียว', 'Cao và ngang, như ngân một nốt.'),
    2 => _t('Naik, seperti saat kamu bertanya "Ya?"', 'Rising, like asking "Yes?"', 'ขึ้น เหมือนตอนถามว่า "หืม?"', 'Đi lên, như khi hỏi "Hả?"'),
    3 => _t('Rendah di dasar suaramu, lalu naik sedikit.', 'Down at the bottom of your voice, then up a little.', 'ต่ำสุดของเสียง แล้วขึ้นนิดหน่อย', 'Xuống thấp nhất giọng bạn, rồi lên một chút.'),
    5 => _t('Suku kedua pendek dan ringan, tanpa nada sendiri.', 'The second syllable is short and light, with no tone of its own.', 'พยางค์ที่สองสั้นและเบา ไม่มีเสียงของตัวเอง', 'Âm tiết thứ hai ngắn và nhẹ, không có thanh riêng.'),
    _ => _t('Jatuh cepat, seperti berkata "Stop!"', 'A quick fall, like saying "Stop!"', 'ตกเร็ว เหมือนพูดว่า "หยุด!"', 'Rơi nhanh, như khi nói "Thôi!"'),
  };
  String get toneWhy => _t('Beda nada, beda arti.', 'A new tone, a new meaning.', 'เสียงต่าง ความหมายก็ต่าง', 'Khác thanh, khác nghĩa.');
  String get nSandhi => _t('Dua nada 3 bertemu: yang pertama jadi naik.', 'Two tone 3s meet: the first one rises.', 'เสียง 3 เจอกันสองตัว ตัวแรกจะขึ้น', 'Hai thanh 3 gặp nhau: chữ đầu đi lên.');

  /// Help › tones: the changes a learner meets after the first lessons
  String get changes => _t(
    'Tiga perubahan yang sering kamu dengar: dua nada 3 berurutan, yang pertama naik (你好 ní hǎo). 不 jadi bú di depan nada 4 (不是 bú shì). 一 jadi yí di depan nada 4 (一个 yí gè) dan yì di depan nada lain (一天 yì tiān).',
    'Three changes you will often hear: with two tone 3s in a row the first one rises (你好 ní hǎo). 不 becomes bú before a tone 4 (不是 bú shì). 一 becomes yí before a tone 4 (一个 yí gè) and yì before the other tones (一天 yì tiān).',
    'สามการเปลี่ยนเสียงที่ได้ยินบ่อย: เสียง 3 สองตัวติดกัน ตัวแรกจะขึ้น (你好 ní hǎo) 不 เป็น bú หน้าเสียง 4 (不是 bú shì) 一 เป็น yí หน้าเสียง 4 (一个 yí gè) และเป็น yì หน้าเสียงอื่น (一天 yì tiān)',
    'Ba biến đổi bạn hay nghe: hai thanh 3 liền nhau thì chữ đầu đi lên (你好 ní hǎo). 不 thành bú trước thanh 4 (不是 bú shì). 一 thành yí trước thanh 4 (一个 yí gè) và yì trước các thanh khác (一天 yì tiān).',
  );

  // ---- lesson 4
  String get smile => _t('Tersenyum, lidah rata di depan', 'Smile, tongue flat at the front', 'ยิ้ม ลิ้นราบอยู่ด้านหน้า', 'Mỉm cười, lưỡi phẳng phía trước');
  String get curl => _t('Bibir maju, ujung lidah naik ke belakang', 'Lips forward, tongue tip up and back', 'ยื่นปาก ปลายลิ้นยกไปด้านหลัง', 'Chu môi, đầu lưỡi cong ra sau');
  String get twoSounds => _t('Ketuk dan bandingkan keduanya', 'Tap and compare the two', 'แตะแล้วเทียบสองเสียง', 'Chạm và so sánh hai âm');
  String get seven => _t('tujuh', 'seven', 'เจ็ด', 'bảy');
  String get eat => _t('makan', 'to eat', 'กิน', 'ăn');
  String get west => _t('barat', 'west', 'ทิศตะวันตก', 'phía tây');
  String get master => _t('guru', 'teacher', 'ครู', 'thầy');
  String get chicken => _t('ayam', 'chicken', 'ไก่', 'gà');
  String get know => _t('tahu', 'to know', 'รู้', 'biết');

  // ---- lesson 5
  String get mountain => _t('gunung', 'mountain', 'ภูเขา', 'núi');
  String get tree => _t('pohon', 'tree', 'ต้นไม้', 'cây');
  String get mouth => _t('mulut', 'mouth', 'ปาก', 'miệng');
  String get rest => _t('istirahat', 'to rest', 'พักผ่อน', 'nghỉ ngơi');
  String get forest => _t('hutan', 'woods', 'ป่า', 'rừng');
  String pic(String c) => switch (c) {
    '人' => _t('Orang yang sedang berjalan.', 'Someone walking.', 'คนกำลังเดิน', 'Một người đang bước đi.'),
    '山' => _t('Tiga puncak gunung.', 'Three mountain peaks.', 'ยอดเขาสามยอด', 'Ba đỉnh núi.'),
    '木' => _t('Batang, cabang, dan akar.', 'A trunk, branches and roots.', 'ลำต้น กิ่ง และราก', 'Thân, cành và rễ.'),
    '水' => _t('Aliran sungai dengan percikannya.', 'A stream with its splashes.', 'สายน้ำกับหยดน้ำ', 'Dòng nước và những tia nước.'),
    _ => _t('Mulut yang terbuka.', 'An open mouth.', 'ปากที่อ้าอยู่', 'Một cái miệng mở.'),
  };
  String get nRest => _t('Orang bersandar di pohon: istirahat.', 'A person leaning on a tree: to rest.', 'คนพิงต้นไม้ คือพักผ่อน', 'Người tựa vào cây: nghỉ ngơi.');
  String get nForest => _t('Dua pohon berdampingan jadi hutan.', 'Two trees side by side make a wood.', 'ต้นไม้สองต้นอยู่ข้างกันเป็นป่า', 'Hai cây đứng cạnh nhau thành rừng.');

  // ---- lesson 6
  String get howAre => _t('Apa kabar?', 'How are you?', 'สบายดีไหม?', 'Bạn khỏe không?');
  String get imFine => _t('Aku baik-baik saja', 'I\'m fine', 'ฉันสบายดี', 'Mình khỏe');
  String get imHuhu => _t('Aku Huhu', 'I am Huhu', 'ฉันคือหูหู', 'Mình là Huhu');
  String get imStudent => _t('Aku pelajar', 'I am a student', 'ฉันเป็นนักเรียน', 'Mình là học sinh');
  String get no => _t('Bukan', 'No', 'ไม่ใช่', 'Không phải');
  String get nMa => _t('吗 di akhir mengubah kalimat jadi pertanyaan.', '吗 at the end turns a sentence into a question.', '吗 ท้ายประโยคทำให้เป็นคำถาม', '吗 ở cuối biến câu thành câu hỏi.');
  String get nHen => _t('Untuk sifat, pakai 很, bukan 是.', 'With an adjective use 很, not 是.', 'กับคำคุณศัพท์ใช้ 很 ไม่ใช้ 是', 'Với tính từ dùng 很, không dùng 是.');
  String get nShi => _t('是 menghubungkan dua benda: aku = Huhu.', '是 links two things: I = Huhu.', '是 เชื่อมสองสิ่ง: ฉัน = หูหู', '是 nối hai thứ: mình = Huhu.');
  String get nShiS => _t('是 menghubungkan dua benda: aku = pelajar.', '是 links two things: I = a student.', '是 เชื่อมสองสิ่ง: ฉัน = นักเรียน', '是 nối hai thứ: mình = học sinh.');
  String get nBu => _t('不 = tidak. Di depan nada 4 suaranya naik: bú.', '不 = not. Before a tone 4 it rises: bú.', '不 = ไม่ อยู่หน้าเสียง 4 จะขึ้นเป็น bú', '不 = không. Trước thanh 4 đọc lên giọng: bú.');
}
