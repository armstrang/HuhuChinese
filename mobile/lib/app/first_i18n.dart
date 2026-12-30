/// 4-language (id, en, th, vi) copy of a learner's first steps (Josh, 26 Dec 2026: "pengalaman yang sangat mudah"): the
/// welcome, the six small lessons before HSK 1, the first Home, the first goal. Short lines, one thought each.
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
  String get neverD => _t('Mulai dari satu kata, 2 menit', 'Start with one word, 2 minutes', 'เริ่มจากคำเดียว 2 นาที', 'Bắt đầu từ một từ, 2 phút');
  String get already => _t('Sudah pernah', 'Yes, I have', 'เคยเรียนแล้ว', 'Đã từng học');
  String get where => _t('Sampai mana?', 'How far did you get?', 'เรียนถึงไหนแล้ว?', 'Bạn học đến đâu rồi?');
  String get whereD => _t('Pilih yang paling mirip. Bisa diganti kapan saja.', 'Pick the closest one. You can change it any time.', 'เลือกข้อที่ใกล้เคียงที่สุด เปลี่ยนได้ทุกเมื่อ', 'Chọn mục gần đúng nhất. Đổi lúc nào cũng được.');
  String can(int lv) => switch (lv) {
    1 => _t('Baru kenal beberapa kata', 'I know a few words', 'รู้แค่ไม่กี่คำ', 'Mới biết vài từ'),
    2 => _t('Bisa berkenalan dan belanja', 'I can introduce myself and shop', 'แนะนำตัวและซื้อของได้', 'Giới thiệu bản thân, mua đồ được'),
    3 => _t('Bisa mengobrol sehari-hari', 'I can chat about daily life', 'คุยเรื่องทั่วไปได้', 'Trò chuyện hằng ngày được'),
    4 => _t('Bisa membahas banyak hal', 'I can discuss many topics', 'คุยได้หลายเรื่อง', 'Bàn được nhiều chủ đề'),
    5 => _t('Bisa membaca berita', 'I can read the news', 'อ่านข่าวได้', 'Đọc được tin tức'),
    _ => _t('Hampir selancar penutur asli', 'I\'m close to fluent', 'เกือบคล่องเหมือนเจ้าของภาษา', 'Gần như thành thạo'),
  };
  String get unsure => _t('Tidak yakin? Ikut tes', 'Not sure? Take the test', 'ไม่แน่ใจ? ลองทำแบบทดสอบ', 'Không chắc? Làm bài kiểm tra');
  String get unsureD => _t('Tes menunjukkan levelmu', 'It shows your level', 'แบบทดสอบจะบอกระดับของคุณ', 'Bài kiểm tra cho biết trình độ của bạn');
  String get restore => _t('Ambil kemajuan lama', 'Get my old progress', 'นำความคืบหน้าเดิมกลับมา', 'Lấy lại tiến độ cũ');
  String get restoreD => _t('Dari Google Drive atau file cadangan', 'From Google Drive or a backup file', 'จาก Google ไดรฟ์หรือไฟล์สำรอง', 'Từ Google Drive hoặc tệp sao lưu');
  String get langL => _t('Bahasa', 'Language', 'ภาษา', 'Ngôn ngữ');

  // ---- a lesson
  String get go => _t('Lanjut', 'Continue', 'ต่อไป', 'Tiếp tục');
  String get begin => _t('Mulai', 'Start', 'เริ่ม', 'Bắt đầu');
  String get replay => _t('Dengar lagi', 'Hear it again', 'ฟังอีกครั้ง', 'Nghe lại');
  String get right => _t('Benar!', 'That\'s it!', 'ถูกต้อง!', 'Đúng rồi!');
  String get almost => _t('Belum pas. Dengarkan lagi, lalu coba yang lain.', 'Not quite. Listen again and try another.', 'ยังไม่ใช่ ฟังอีกครั้งแล้วลองข้ออื่น', 'Chưa đúng. Nghe lại rồi thử câu khác nhé.');
  String get sayT => _t('Giliranmu. Ucapkan keras-keras.', 'Your turn. Say it out loud.', 'ตาคุณแล้ว พูดออกเสียงดัง ๆ', 'Đến lượt bạn. Hãy nói to lên.');
  String get sayD => _t('Tidak direkam dan tidak dinilai.', 'Nothing is recorded or scored.', 'ไม่บันทึกเสียงและไม่ให้คะแนน', 'Không ghi âm, không chấm điểm.');
  String get said => _t('Sudah kuucapkan', 'I said it', 'พูดแล้ว', 'Mình nói rồi');
  String get trace => _t('Ikuti garisnya dengan jarimu', 'Follow the line with your finger', 'ใช้นิ้วลากตามเส้น', 'Vuốt ngón tay theo nét');
  String get traced => _t('Pas! Begitulah suaranya bergerak.', 'Yes! That is how the voice moves.', 'ใช่เลย! เสียงเคลื่อนไหวแบบนี้', 'Chuẩn! Giọng đi đúng như thế.');
  String get skipTrace => _t('Lewati garis ini', 'Skip this line', 'ข้ามเส้นนี้', 'Bỏ qua nét này');
  String get whichTone => _t('Garis mana yang kamu dengar?', 'Which line do you hear?', 'ได้ยินเส้นไหน?', 'Bạn nghe thấy nét nào?');
  String get whichSound => _t('Bunyi mana yang kamu dengar?', 'Which sound do you hear?', 'ได้ยินเสียงไหน?', 'Bạn nghe thấy âm nào?');
  String get whichPic => _t('Huruf ini gambar apa?', 'What does this character picture?', 'ตัวอักษรนี้คือภาพอะไร?', 'Chữ này vẽ hình gì?');
  String get answerHuhu => _t('Jawab Huhu', 'Answer Huhu', 'ตอบหูหู', 'Trả lời Huhu');
  String get order => _t('Susun kalimatnya', 'Put the sentence in order', 'เรียงประโยค', 'Xếp thành câu');
  String get noSound => _t('Suara tidak keluar. Naikkan volume media.', 'No sound. Turn up the media volume.', 'ไม่มีเสียง ลองเพิ่มเสียงสื่อ', 'Không có tiếng. Hãy tăng âm lượng phương tiện.');
  String toneName(int t) => switch (t) {
    1 => _t('datar', 'flat', 'เรียบ', 'ngang'),
    2 => _t('naik', 'rising', 'ขึ้น', 'đi lên'),
    3 => _t('rendah', 'low', 'ต่ำ', 'xuống thấp'),
    _ => _t('jatuh', 'falling', 'ตก', 'rơi xuống'),
  };
  String toneN(int t) => _t('Nada $t', 'Tone $t', 'เสียง $t', 'Thanh $t');
  String get leaveT => _t('Berhenti di sini?', 'Stop here?', 'หยุดตรงนี้ไหม?', 'Dừng ở đây nhé?');
  String get leaveD => _t('Nanti pelajaran ini mulai lagi dari awal.', 'Next time this lesson starts from the beginning.', 'ครั้งหน้าบทเรียนนี้จะเริ่มใหม่ตั้งแต่ต้น', 'Lần sau bài này sẽ bắt đầu lại từ đầu.');
  String get leaveStay => _t('Lanjut belajar', 'Keep going', 'เรียนต่อ', 'Học tiếp');
  String get leaveGo => _t('Berhenti', 'Stop', 'หยุด', 'Dừng');

  // ---- past the six lessons (Josh, 30 Dec 2026: nobody is kept in them)
  String get skip => _t('Lewati', 'Skip', 'ข้าม', 'Bỏ qua');
  String get skipHome => _t('Lewati, langsung ke Bab 1', 'Skip to Chapter 1', 'ข้ามไปบทที่ 1', 'Bỏ qua, vào Bài 1');
  String get skipT => _t('Langsung ke Bab 1?', 'Go straight to Chapter 1?', 'ไปบทที่ 1 เลยไหม?', 'Vào thẳng Bài 1 nhé?');
  String get skipD => _t(
    'Pelajaran awal ini tetap ada di Peta Bab kalau nanti kamu mau mencobanya.',
    'These first lessons stay on the Chapter Map in case you want them later.',
    'บทเรียนเริ่มต้นเหล่านี้ยังอยู่ในแผนที่บท กลับมาเรียนได้ทุกเมื่อ',
    'Các bài mở đầu này vẫn nằm trong Bản đồ bài, lúc nào muốn thì bạn quay lại.',
  );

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
    0 => _t('Kamu sudah bisa menyapa dalam bahasa Mandarin.', 'You can greet people in Mandarin now.', 'คุณทักทายเป็นภาษาจีนได้แล้ว', 'Bạn đã biết chào hỏi bằng tiếng Trung.'),
    1 => _t('Telingamu sudah mengenal dua nada.', 'Your ear knows two tones now.', 'หูของคุณรู้จักสองเสียงแล้ว', 'Tai bạn đã nhận ra hai thanh điệu.'),
    2 => _t('Keempat nada sudah kamu kenal.', 'You know all four tones now.', 'คุณรู้จักครบทั้งสี่เสียงแล้ว', 'Bạn đã biết cả bốn thanh điệu.'),
    3 => _t('Bunyi yang mirip tidak menipumu lagi.', 'Those sounds won\'t fool you again.', 'เสียงคล้ายกันหลอกคุณไม่ได้แล้ว', 'Những âm giống nhau không lừa được bạn nữa.'),
    4 => _t('Kamu sudah bisa membaca 7 huruf Mandarin.', 'You can read 7 Chinese characters now.', 'คุณอ่านอักษรจีนได้ 7 ตัวแล้ว', 'Bạn đã đọc được 7 chữ Hán.'),
    _ => _t('Kamu baru saja mengobrol dalam bahasa Mandarin.', 'You just had a chat in Mandarin.', 'คุณเพิ่งคุยเป็นภาษาจีน', 'Bạn vừa trò chuyện bằng tiếng Trung.'),
  };
  String next(String name) => _t('Lanjut: $name', 'Next: $name', 'ต่อไป: $name', 'Tiếp: $name');
  String get toCh1 => _t('Buka Bab 1', 'Open Chapter 1', 'เปิดบทที่ 1', 'Mở Bài 1');
  String get enough => _t('Cukup untuk hari ini', 'That\'s enough for today', 'พอแค่นี้สำหรับวันนี้', 'Hôm nay thế là đủ');

  // ---- lesson 1
  String get hello => _t('Halo', 'Hello', 'สวัสดี', 'Xin chào');
  String get thanks => _t('Terima kasih', 'Thank you', 'ขอบคุณ', 'Cảm ơn');
  String get bye => _t('Sampai jumpa', 'Goodbye', 'ลาก่อน', 'Tạm biệt');
  String get q1 => _t('Huhu melambai kepadamu. Apa artinya?', 'Huhu waves at you. What does it mean?', 'หูหูโบกมือให้คุณ แปลว่าอะไร?', 'Huhu vẫy tay với bạn. Nghĩa là gì?');
  String get n1 => _t('Bisa dipakai kapan saja, kepada siapa saja.', 'Use it any time, with anyone.', 'ใช้ได้ทุกเวลา กับทุกคน', 'Dùng lúc nào, với ai cũng được.');
  String get q2 => _t('Huhu memberimu teh. Kamu menjawab 谢谢. Apa artinya?', 'Huhu gives you tea. You answer 谢谢. What does it mean?', 'หูหูยื่นชาให้ คุณตอบว่า 谢谢 แปลว่าอะไร?', 'Huhu mời bạn trà. Bạn đáp 谢谢. Nghĩa là gì?');
  String get n2 => _t('Suku kata kedua pendek dan ringan.', 'The second syllable is short and light.', 'พยางค์ที่สองสั้นและเบา', 'Âm tiết thứ hai ngắn và nhẹ.');
  String get q3 => _t('Huhu harus pulang. Apa yang ia katakan?', 'Huhu has to go home. What does he say?', 'หูหูต้องกลับบ้านแล้ว เขาพูดว่าอะไร?', 'Huhu phải về rồi. Bạn ấy nói gì?');
  String get n3 => _t('Secara harfiah: bertemu lagi.', 'Word for word: see again.', 'แปลตรงตัวว่า: พบกันอีก', 'Nghĩa đen: gặp lại.');
  String get tea => _t('Silakan minum teh.', 'Please have some tea.', 'เชิญดื่มชา', 'Mời bạn uống trà.');

  // ---- lessons 2 and 3
  String get mother => _t('ibu', 'mother', 'แม่', 'mẹ');
  String get scold => _t('memarahi', 'to scold', 'ดุ', 'mắng');
  String get eight => _t('delapan', 'eight', 'แปด', 'tám');
  String get dad => _t('ayah', 'dad', 'พ่อ', 'bố');
  String get drink => _t('minum', 'to drink', 'ดื่ม', 'uống');
  String get four => _t('empat', 'four', 'สี่', 'bốn');
  String get hemp => _t('rami', 'hemp', 'ป่าน', 'cây gai');
  String get horse => _t('kuda', 'horse', 'ม้า', 'con ngựa');
  String get teaW => _t('teh', 'tea', 'ชา', 'trà');
  String get water => _t('air', 'water', 'น้ำ', 'nước');
  String get person => _t('orang', 'person', 'คน', 'người');
  String get me => _t('aku', 'I, me', 'ฉัน', 'tôi');
  String tone(int t) => switch (t) {
    1 => _t('Tinggi dan datar, seperti menahan satu not.', 'High and flat, like holding one note.', 'สูงและเรียบ เหมือนลากโน้ตเดียว', 'Cao và ngang, như ngân một nốt.'),
    2 => _t('Naik, seperti saat kamu bertanya "Ya?"', 'Rising, like asking "Yes?"', 'ขึ้น เหมือนตอนถามว่า "หืม?"', 'Đi lên, như khi hỏi "Hả?"'),
    3 => _t('Rendah di dasar suaramu, lalu naik sedikit.', 'Down at the bottom of your voice, then up a little.', 'ต่ำสุดของเสียง แล้วขึ้นนิดหน่อย', 'Xuống thấp nhất giọng bạn, rồi lên một chút.'),
    _ => _t('Jatuh cepat, seperti berkata "Stop!"', 'A quick fall, like saying "Stop!"', 'ตกเร็ว เหมือนพูดว่า "หยุด!"', 'Rơi nhanh, như khi nói "Thôi!"'),
  };
  String get toneWhy => _t('Beda nada, beda arti.', 'A new tone, a new meaning.', 'เสียงต่าง ความหมายก็ต่าง', 'Khác thanh, khác nghĩa.');
  String get qSandhi => _t('Dengarkan 你. Suaranya bagaimana?', 'Listen to 你. What does the voice do?', 'ฟังคำว่า 你 เสียงเป็นอย่างไร?', 'Hãy nghe 你. Giọng đi thế nào?');
  String get goesUp => _t('Naik', 'It rises', 'ขึ้น', 'Đi lên');
  String get staysLow => _t('Tetap rendah', 'It stays low', 'ต่ำตลอด', 'Vẫn thấp');
  String get goesDown => _t('Jatuh', 'It falls', 'ตก', 'Rơi xuống');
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
  String get qRest => _t('Orang bersandar di pohon. Apa artinya?', 'A person leaning on a tree. What does it mean?', 'คนพิงต้นไม้ แปลว่าอะไร?', 'Một người tựa vào cây. Nghĩa là gì?');
  String get nRest => _t('Hanzi sering dirakit dari hanzi lain.', 'Characters are often built from other characters.', 'ตัวอักษรจีนมักประกอบจากตัวอื่น', 'Chữ Hán thường được ghép từ chữ khác.');
  String get qForest => _t('Dua pohon berdampingan. Apa artinya?', 'Two trees side by side. What does it mean?', 'ต้นไม้สองต้นอยู่ข้างกัน แปลว่าอะไร?', 'Hai cây đứng cạnh nhau. Nghĩa là gì?');
  String get nForest => _t('Kamu baru saja menebak hanzi tanpa menghafal.', 'You just read a character without learning it by heart.', 'คุณเพิ่งเดาตัวอักษรได้โดยไม่ต้องท่อง', 'Bạn vừa đoán được chữ mà không cần học thuộc.');

  // ---- lesson 6
  String get howAre => _t('Apa kabar?', 'How are you?', 'สบายดีไหม?', 'Bạn khỏe không?');
  String get imFine => _t('Aku baik-baik saja', 'I\'m fine', 'ฉันสบายดี', 'Mình khỏe');
  String get imHuhu => _t('Aku Huhu', 'I am Huhu', 'ฉันคือหูหู', 'Mình là Huhu');
  String get imStudent => _t('Aku pelajar', 'I am a student', 'ฉันเป็นนักเรียน', 'Mình là học sinh');
  String get areTeacher => _t('Kamu guru?', 'Are you a teacher?', 'คุณเป็นครูหรือเปล่า?', 'Bạn là giáo viên à?');
  String get no => _t('Bukan', 'No', 'ไม่ใช่', 'Không phải');
  String get yes => _t('Ya', 'Yes', 'ใช่', 'Phải');
  String get qMa => _t('你好 ditambah 吗. Apa artinya?', '你好 plus 吗. What does it mean?', '你好 เติม 吗 แปลว่าอะไร?', '你好 thêm 吗. Nghĩa là gì?');
  String get nMa => _t('吗 di akhir mengubah kalimat jadi pertanyaan.', '吗 at the end turns a sentence into a question.', '吗 ท้ายประโยคทำให้เป็นคำถาม', '吗 ở cuối biến câu thành câu hỏi.');
  String get nHen => _t('Untuk sifat, pakai 很, bukan 是.', 'With an adjective use 很, not 是.', 'กับคำคุณศัพท์ใช้ 很 ไม่ใช้ 是', 'Với tính từ dùng 很, không dùng 是.');
  String get qShi => _t('Huhu memperkenalkan diri. Apa artinya?', 'Huhu introduces himself. What does it mean?', 'หูหูแนะนำตัว แปลว่าอะไร?', 'Huhu tự giới thiệu. Nghĩa là gì?');
  String get nShi => _t('是 menghubungkan dua benda: aku = Huhu.', '是 links two things: I = Huhu.', '是 เชื่อมสองสิ่ง: ฉัน = หูหู', '是 nối hai thứ: mình = Huhu.');
  String get nShiS => _t('是 menghubungkan dua benda: aku = pelajar.', '是 links two things: I = a student.', '是 เชื่อมสองสิ่ง: ฉัน = นักเรียน', '是 nối hai thứ: mình = học sinh.');
  String get qBu => _t('Huhu menggeleng. Apa artinya?', 'Huhu shakes his head. What does it mean?', 'หูหูส่ายหน้า แปลว่าอะไร?', 'Huhu lắc đầu. Nghĩa là gì?');
  String get nBu => _t('不 = tidak. Di depan nada 4 suaranya naik: bú.', '不 = not. Before a tone 4 it rises: bú.', '不 = ไม่ อยู่หน้าเสียง 4 จะขึ้นเป็น bú', '不 = không. Trước thanh 4 đọc lên giọng: bú.');
  String get wI => me;
  String get wVery => _t('sangat', 'very', 'มาก', 'rất');
  String get wGood => _t('baik', 'good', 'ดี', 'khỏe');
  String get wAm => _t('adalah', 'am', 'เป็น', 'là');
  String get wStudent => _t('pelajar', 'student', 'นักเรียน', 'học sinh');

  // ---- the first Home
  String step(int n, int of) => _t('Langkah $n dari $of', 'Step $n of $of', 'ขั้นที่ $n จาก $of', 'Bước $n trên $of');
  String get ch1 => _t('Bab 1: percakapan pertamamu', 'Chapter 1: your first conversation', 'บทที่ 1: บทสนทนาแรกของคุณ', 'Bài 1: cuộc trò chuyện đầu tiên');
  String homeSay(int done) => switch (done) {
    0 => _t('Mulai dari satu kata saja.', 'Let\'s start with a single word.', 'เริ่มจากคำเดียวก่อน', 'Bắt đầu từ một từ thôi nhé.'),
    6 => _t('Kamu siap untuk percakapan pertama.', 'You\'re ready for your first conversation.', 'คุณพร้อมคุยครั้งแรกแล้ว', 'Bạn đã sẵn sàng trò chuyện.'),
    _ => _t('Bagus. Satu langkah lagi hari ini?', 'Nice. One more step today?', 'เก่งมาก ต่ออีกขั้นไหม?', 'Tốt lắm. Thêm một bước nữa nhé?'),
  };
  String get more => _t('Lainnya', 'More', 'อื่น ๆ', 'Mục khác');
  String get moreD => _t('Kartu, kuis, ujian, dan semua menu', 'Cards, quizzes, tests and every menu', 'การ์ด ควิซ แบบทดสอบ และเมนูทั้งหมด', 'Thẻ, câu đố, bài thi và mọi mục');
  String get moreSay => _t('Semua ini sudah terbuka. Pakai kapan pun kamu mau.', 'All of this is open. Use it whenever you like.', 'ทั้งหมดนี้เปิดแล้ว ใช้ได้ทุกเมื่อ', 'Tất cả đều đã mở. Dùng lúc nào cũng được.');
  String get mCard => _t('Hafalkan kata dengan kartu', 'Learn words with cards', 'จำคำศัพท์ด้วยการ์ด', 'Học từ bằng thẻ');
  String get mQuiz => _t('Uji kata yang sudah kamu pelajari', 'Test the words you know', 'ทดสอบคำที่เรียนแล้ว', 'Kiểm tra các từ đã học');
  String get mGram => _t('Pola kalimat dengan contoh', 'Sentence patterns with examples', 'รูปประโยคพร้อมตัวอย่าง', 'Mẫu câu kèm ví dụ');
  String get mList => _t('Semua kata per level', 'Every word by level', 'คำศัพท์ทุกระดับ', 'Mọi từ theo cấp');
  String get mHskk => _t('Latihan ujian bicara', 'Speaking exam practice', 'ฝึกสอบพูด', 'Luyện thi nói');
  String get mExam => _t('Simulasi ujian HSK', 'HSK mock exams', 'ข้อสอบ HSK จำลอง', 'Thi thử HSK');
  String get mBct => _t('Bahasa Mandarin untuk kerja', 'Mandarin for work', 'ภาษาจีนเพื่อการทำงาน', 'Tiếng Trung công việc');
  String get mTest => _t('Tes penempatan', 'Placement test', 'แบบทดสอบวัดระดับ', 'Kiểm tra trình độ');
  String get mTestD => _t('Kalau ternyata kamu sudah bisa', 'If you know more than you thought', 'ถ้าคุณรู้มากกว่าที่คิด', 'Nếu bạn biết nhiều hơn bạn nghĩ');
  String get mFull => _t('Tampilkan Beranda lengkap', 'Show the full Home', 'แสดงหน้าแรกแบบเต็ม', 'Hiện Trang chủ đầy đủ');
  String get mFullD => _t('Terbuka sendiri setelah Bab 1', 'Opens by itself after Chapter 1', 'เปิดเองหลังจบบทที่ 1', 'Tự mở sau Bài 1');

  String get opened => _t('Beranda lengkap sudah terbuka: Kartu, Kuis, Tata bahasa, dan Daftar kata.', 'The full Home is open now: Cards, Quiz, Grammar and the word list.', 'หน้าแรกแบบเต็มเปิดแล้ว: การ์ด ควิซ ไวยากรณ์ และรายการคำ', 'Trang chủ đầy đủ đã mở: Thẻ, Câu đố, Ngữ pháp và Danh sách từ.');

  // ---- the first goal
  String get goalQ => _t('Berapa menit sehari?', 'How many minutes a day?', 'วันละกี่นาที?', 'Mỗi ngày bao nhiêu phút?');
  String get goalD => _t('Sedikit tapi tiap hari lebih melekat.', 'A little every day sticks best.', 'น้อยแต่ทุกวันจำได้ดีกว่า', 'Ít mà đều mỗi ngày sẽ nhớ lâu hơn.');
  String minutes(int n) => _t('$n menit', '$n minutes', '$n นาที', '$n phút');
  String pace(int n) => switch (n) {
    5 => _t('Santai', 'Relaxed', 'สบาย ๆ', 'Thong thả'),
    10 => _t('Pas untuk mulai', 'Good to start with', 'เหมาะกับการเริ่ม', 'Vừa để bắt đầu'),
    20 => _t('Serius', 'Serious', 'จริงจัง', 'Nghiêm túc'),
    _ => _t('Kejar target', 'All in', 'เร่งเป้าหมาย', 'Quyết tâm cao'),
  };
  String remind(String time) => _t('Ingatkan aku pukul $time', 'Remind me at $time', 'เตือนฉันเวลา $time', 'Nhắc mình lúc $time');
  String get later => _t('Nanti saja', 'Maybe later', 'ไว้ทีหลัง', 'Để sau');
  String get save => _t('Simpan', 'Save', 'บันทึก', 'Lưu');
}
