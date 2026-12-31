/// 4-language (id, en, th, vi) copy of the Chapter Map after its audit (Josh, 24 Dec 2026): locked chapters, the test
/// that skips a chapter, Stage 0's lessons, the end of a level, the change-level test.
library;

import 'speaking_i18n.dart' show spkText;

class MapCopy {
  final String lang;
  const MapCopy(this.lang);
  String _t(String id, String en, String th, String vi) => spkText(lang, id, en, th, vi);

  // ---- the day's words on Home, under the lesson
  String get wordsToday => _t('Latihan kata', 'Word practice', 'ฝึกคำศัพท์', 'Luyện từ');
  String get wordsDone => _t('Latihan kata selesai', 'Words done for today', 'ฝึกคำศัพท์วันนี้ครบแล้ว', 'Xong phần luyện từ hôm nay');
  String wordsCount(int rev, int fresh, int min) => [
    if (rev > 0) _t('$rev diulang', '$rev to review', 'ทบทวน $rev', '$rev từ ôn'),
    if (fresh > 0) _t('$fresh baru', '$fresh new', 'ใหม่ $fresh', '$fresh từ mới'),
    if (min > 0) _t('±$min mnt', '±$min min', '±$min นาที', '±$min phút'),
  ].join(', ');
  String wordsMore(int tomorrow) => tomorrow > 0
      ? _t('Besok $tomorrow kata. Mau tambah 5?', '$tomorrow words tomorrow. Add 5 more?', 'พรุ่งนี้ $tomorrow คำ เพิ่มอีก 5 ไหม', 'Mai có $tomorrow từ. Thêm 5 từ nhé?')
      : _t('Mau tambah 5 kata baru?', 'Add 5 new words?', 'เพิ่มอีก 5 คำใหม่ไหม', 'Thêm 5 từ mới nhé?');

  String wordsLater(int tomorrow) => tomorrow > 0
      ? _t('Besok $tomorrow kata diulang', '$tomorrow words to review tomorrow', 'พรุ่งนี้ทบทวน $tomorrow คำ', 'Mai ôn $tomorrow từ')
      : _t('Belum ada kata yang perlu diulang', 'No words need a review yet', 'ยังไม่มีคำที่ต้องทบทวน', 'Chưa có từ nào cần ôn');

  // ---- shadowing's end, the client talk's opening
  String shadowSaid(int n, int of) => _t('$n dari $of kalimat diucapkan', '$n of $of sentences said', 'พูดแล้ว $n จาก $of ประโยค', 'Đã nói $n trên $of câu');
  String get shadowWeak => _t('Masih perlu diulang', 'Say these again', 'ลองพูดอีกครั้ง', 'Cần nói lại');
  String get clientSay => _t(
    'Putar pesan suara klien, lalu jawab.',
    'Play your client’s voice note, then answer.',
    'เปิดฟังข้อความเสียงของลูกค้า แล้วตอบด้วยเสียง',
    'Nghe tin nhắn thoại của khách, rồi trả lời bằng giọng nói.',
  );
  String get clientGo => _t('Temui klien', 'Meet the client', 'พบลูกค้า', 'Gặp khách');

  // ---- the quiz's mixed kind
  String get mix => _t('Campur', 'Mixed', 'คละแบบ', 'Hỗn hợp');
  String get lenQ => _t('Jumlah soal', 'Questions', 'จำนวนข้อ', 'Số câu');
  String get mixD => _t(
    'Arti, hanzi, nada, dan kalimat dalam satu ronde',
    'Meaning, hanzi, tones and sentences in one round',
    'ความหมาย อักษร วรรณยุกต์ และประโยคในรอบเดียว',
    'Nghĩa, chữ Hán, thanh điệu và câu trong một lượt',
  );

  // ---- a locked chapter
  String locked(String before) => _t(
    'Terbuka setelah "$before" selesai.',
    'Opens after "$before" is done.',
    'เปิดเมื่อจบ "$before"',
    'Mở khi xong "$before".',
  );
  String get toOpenStep => _t('Ke pengantar yang terbuka', 'Go to the open one', 'ไปบทนำที่เปิดอยู่', 'Đến phần đang mở');
  String get toOpen => _t('Ke bab yang terbuka', 'Go to the open chapter', 'ไปบทที่เปิดอยู่', 'Đến bài đang mở');
  String levelLocked(int lv) => _t(
    'HSK $lv terbuka setelah HSK ${lv - 1} selesai. Kalau sudah bisa, langsung ambil tesnya.',
    'HSK $lv opens after HSK ${lv - 1}. If you already know it, take the test.',
    'HSK $lv เปิดเมื่อจบ HSK ${lv - 1} ถ้ารู้แล้ว สอบได้เลย',
    'HSK $lv mở khi bạn xong HSK ${lv - 1}. Nếu đã biết, hãy làm bài thi luôn.',
  );
  String lockT(int lv) => _t('HSK $lv terkunci', 'HSK $lv is locked', 'HSK $lv ล็อกอยู่', 'HSK $lv đang khóa');
  String get lockWord => _t('terkunci', 'locked', 'ล็อกอยู่', 'đang khóa');
  String get lockD => _t(
    'Kosakata dan tata bahasanya sudah boleh dibuka.',
    'Its words and grammar are open to you already.',
    'เปิดดูคำศัพท์และไวยากรณ์ได้แล้ว',
    'Từ vựng và ngữ pháp thì đã mở.',
  );
  String jumpWait(int days) => _t('Tes berikutnya $days hari lagi', 'Next test in $days days', 'สอบได้อีกใน $days วัน', 'Thi lại sau $days ngày');

  // ---- the change-level test
  String get jumpT => _t('Tes pindah level', 'Change-level test', 'สอบเปลี่ยนระดับ', 'Thi đổi cấp');
  String get jumpD => _t(
    'untuk masuk ke level yang pas',
    'to find the level that fits',
    'เพื่อเข้าระดับที่เหมาะ',
    'để vào đúng cấp',
  );
  String get jumpRule => _t(
    'Levelmu tidak akan turun. Tes ini bisa diambil lagi setelah 14 hari.',
    'Your level will not go down. You can take this test again after 14 days.',
    'ระดับของคุณจะไม่ลดลง สอบได้อีกครั้งหลัง 14 วัน',
    'Cấp của bạn sẽ không giảm. Có thể thi lại sau 14 ngày.',
  );
  String jumpStay(int lv) => _t(
    'Belum cukup untuk naik. Kamu tetap di HSK $lv.',
    'Not enough to move up yet. You stay at HSK $lv.',
    'ยังไม่พอที่จะเลื่อน คุณยังอยู่ที่ HSK $lv',
    'Chưa đủ để lên cấp. Bạn vẫn ở HSK $lv.',
  );

  // ---- a finished chapter
  String get skipped => _t(
    'Dilewati lewat tes. Pelajarannya tetap bisa dibuka.',
    'Skipped by a test. Its lesson is still there for you.',
    'ข้ามด้วยการสอบ ยังเปิดบทเรียนได้',
    'Đã bỏ qua bằng bài thi. Vẫn có thể mở bài học.',
  );
  String get below => _t(
    'Di bawah levelmu. Pelajarannya tetap bisa dibuka.',
    'Below your level. Its lesson is still there for you.',
    'ต่ำกว่าระดับของคุณ ยังเปิดบทเรียนได้',
    'Dưới cấp của bạn. Vẫn có thể mở bài học.',
  );
  String get good => _t('Sudah dapat cap 好', 'Sealed with 好', 'ได้ตรา 好 แล้ว', 'Đã có dấu 好');
  String backIn(int days) => _t(
    'Ulang $days hari lagi untuk cap 好',
    'Come back in $days days for the 好 seal',
    'กลับมาทบทวนใน $days วันเพื่อรับตรา 好',
    'Ôn lại sau $days ngày để nhận dấu 好',
  );
  String get sayLearned => _t('selesai dipelajari', 'learned', 'เรียนจบแล้ว', 'đã học xong');
  String get saySkipped => _t('dilewati lewat tes', 'skipped by a test', 'ข้ามด้วยการสอบ', 'đã bỏ qua bằng bài thi');
  String get sayBelow => _t('di bawah levelmu', 'below your level', 'ต่ำกว่าระดับของคุณ', 'dưới cấp của bạn');
  String get sayGood => _t('selesai dengan cap 好', 'done, sealed with 好', 'จบแล้ว ได้ตรา 好', 'đã xong, có dấu 好');
  String get sayDue => _t('waktunya diulang', 'time to come back', 'ถึงเวลาทบทวน', 'đến lúc ôn lại');

  // ---- the test that skips a chapter
  String get testT => _t('Tes lewati bab', 'Skip a chapter', 'สอบข้ามบท', 'Thi bỏ qua bài');
  String get testWhat => _t(
    'kata dan pola yang diajarkan di bab ini',
    'the words and patterns this chapter teaches',
    'คำและโครงสร้างที่บทนี้สอน',
    'từ và mẫu câu bài này dạy',
  );
  String get testWords => _t('Kata', 'Words', 'คำศัพท์', 'Từ vựng');
  String get testWordsD => _t('Arti, hanzi, dan pinyin', 'Meaning, hanzi and pinyin', 'ความหมาย อักษรจีน และพินอิน', 'Nghĩa, chữ Hán và pinyin');
  String get testWordsD2 => _t('Arti dan hanzi', 'Meaning and hanzi', 'ความหมายและอักษรจีน', 'Nghĩa và chữ Hán');
  String get testPat => _t('Pola kalimat', 'Sentence patterns', 'โครงสร้างประโยค', 'Mẫu câu');
  String get testPatD => _t('Isi bagian yang kosong', 'Fill in the gap', 'เติมช่องว่าง', 'Điền vào chỗ trống');
  String testRule(int need, int n) => _t(
    'Benar $need dari $n, babnya dilewati dan bab berikutnya terbuka.',
    '$need of $n right skips the chapter and opens the next one.',
    'ถูก $need จาก $n ข้อ จะข้ามบทนี้และเปิดบทถัดไป',
    'Đúng $need/$n thì bỏ qua bài này và mở bài sau.',
  );
  String get testNew => _t(
    'Soalnya berganti setiap kali tes.',
    'The questions change every time.',
    'คำถามเปลี่ยนทุกครั้ง',
    'Câu hỏi thay đổi mỗi lần thi.',
  );
  String get testGo => _t('Mulai tes', 'Start the test', 'เริ่มสอบ', 'Bắt đầu thi');
  String get askMeaning => _t('Apa artinya?', 'What does it mean?', 'แปลว่าอะไร', 'Nghĩa là gì?');
  String get askHanzi => _t('Yang mana hanzinya?', 'Which hanzi is it?', 'อักษรจีนคือตัวไหน', 'Chữ Hán nào đúng?');
  String get askPinyin => _t('Bagaimana dibacanya?', 'How is it read?', 'อ่านว่าอย่างไร', 'Đọc thế nào?');
  String get askGap => _t('Isi yang kosong', 'Fill in the gap', 'เติมช่องว่าง', 'Điền vào chỗ trống');
  String get missedT => _t('Yang masih salah', 'What went wrong', 'ข้อที่ผิด', 'Những câu sai');
  String get passHead => _t(
    'Bab ini kamu lewati. Bab berikutnya sudah terbuka.',
    'You skipped this chapter. The next one is open.',
    'ข้ามบทนี้แล้ว บทถัดไปเปิดแล้ว',
    'Bạn đã bỏ qua bài này. Bài sau đã mở.',
  );
  String get failHead => _t(
    'Sebagian masih baru buatmu. Pelajari babnya dulu.',
    'Some of it is still new to you. Learn the chapter first.',
    'บางส่วนยังใหม่สำหรับคุณ เรียนบทนี้ก่อน',
    'Một phần còn mới với bạn. Hãy học bài này trước.',
  );
  String get failHeadLocked => _t(
    'Sebagian masih baru buatmu. Selesaikan dulu bab yang terbuka.',
    'Some of it is still new to you. Finish the open chapter first.',
    'บางส่วนยังใหม่สำหรับคุณ เรียนบทที่เปิดอยู่ก่อน',
    'Một phần còn mới với bạn. Hãy xong bài đang mở trước.',
  );
  String get missedWords => _t('Latih kata yang salah', 'Practise the words you missed', 'ฝึกคำที่ผิด', 'Luyện các từ sai');
  String get missedWordsD => _t('Dengan kartu, sebentar saja', 'With cards, only a moment', 'ด้วยการ์ด แป๊บเดียว', 'Bằng thẻ, chỉ một lát');
  String get patterns => _t('Baca lagi pola kalimatnya', 'Read the patterns again', 'อ่านโครงสร้างอีกครั้ง', 'Đọc lại mẫu câu');
  String get patternsD => _t('Lengkap dengan contoh', 'With examples', 'พร้อมตัวอย่าง', 'Có ví dụ');
  String get toMap => _t('Kembali ke peta', 'Back to the map', 'กลับไปที่แผนที่', 'Về bản đồ');
  String get again => _t('Coba lagi, soalnya lain', 'Try again, other questions', 'ลองใหม่ คำถามใหม่', 'Thử lại, câu hỏi khác');
  String get noTest => _t(
    'Tesnya belum siap. Coba lagi sebentar lagi.',
    'The test is not ready yet. Try again in a moment.',
    'ข้อสอบยังไม่พร้อม ลองใหม่อีกสักครู่',
    'Bài thi chưa sẵn sàng. Thử lại sau giây lát.',
  );
  String get noTalk => _t(
    'Dialognya belum bisa dibuka. Coba lagi sebentar lagi.',
    'The dialogue cannot open yet. Try again in a moment.',
    'ยังเปิดบทสนทนาไม่ได้ ลองใหม่อีกสักครู่',
    'Chưa mở được hội thoại. Thử lại sau giây lát.',
  );

  // ---- Stage 0
  String get check => _t('Cek sebentar', 'Quick check', 'เช็กสักนิด', 'Kiểm tra nhanh');
  String next(int n) => _t('Lanjut ke 0.$n', 'Go on to 0.$n', 'ไปต่อที่ 0.$n', 'Tiếp tục 0.$n');
  String fromStage0(int lv) => lv > 1 ? toLv(lv) : toHsk1;
  String get toHsk1 => _t('Mulai HSK 1', 'Start HSK 1', 'เริ่ม HSK 1', 'Bắt đầu HSK 1');

  // ---- the end of a level
  String allDone(int lv) => _t('Semua bab HSK $lv selesai', 'All HSK $lv chapters done', 'จบ HSK $lv ทุกบทแล้ว', 'Đã xong mọi bài HSK $lv');
  String up(int lv) => _t('Naik ke HSK $lv', 'Up to HSK $lv', 'ขึ้นสู่ HSK $lv', 'Lên HSK $lv');
  String get last => _t('Terobosan terakhir', 'The last breakthrough', 'ด่านสุดท้าย', 'Lần đột phá cuối');
  String passedLv(int lv) => _t('HSK $lv sudah kamu lewati', 'You are past HSK $lv', 'คุณผ่าน HSK $lv แล้ว', 'Bạn đã qua HSK $lv');
  String get passedLvD => _t('Babnya tetap bisa dibuka kapan saja.', 'Its chapters stay open.', 'เปิดบทได้ทุกเมื่อ', 'Các bài vẫn luôn mở.');
  String toLv(int lv) => _t('Ke HSK $lv', 'Go to HSK $lv', 'ไป HSK $lv', 'Đến HSK $lv');
  String strong(int pct, int lv) => _t(
    '$pct% HSK $lv sudah kamu kuasai. Terobosan terbuka di 80%.',
    'You know $pct% of HSK $lv. The breakthrough opens at 80%.',
    'คุณรู้ HSK $lv แล้ว $pct% ด่านเปิดที่ 80%',
    'Bạn đã nắm $pct% HSK $lv. Đột phá mở ở 80%.',
  );
  String get strengthen => _t('Kuatkan kata yang belum hafal', 'Strengthen the weak words', 'ฝึกคำที่ยังไม่แม่น', 'Củng cố từ chưa vững');
  String get ready => _t('Kamu sudah siap. Ambil terobosannya.', 'You are ready. Take the breakthrough.', 'คุณพร้อมแล้ว เข้าด่านได้เลย', 'Bạn đã sẵn sàng. Hãy đột phá.');
  String get breakGo => _t('Mulai terobosan', 'Start the breakthrough', 'เริ่มฝ่าด่าน', 'Bắt đầu đột phá');
  String breakWait(int days) => _t(
    'Kamu sudah siap. Terobosan bisa diambil $days hari lagi.',
    'You are ready. The breakthrough opens in $days days.',
    'คุณพร้อมแล้ว เข้าด่านได้ในอีก $days วัน',
    'Bạn đã sẵn sàng. Đột phá sau $days ngày nữa.',
  );
  String place(int lv) => _t(
    'Ambil tes penempatan supaya HSK $lv terbuka.',
    'Take the placement test to open HSK $lv.',
    'สอบวัดระดับเพื่อเปิด HSK $lv',
    'Làm bài xếp lớp để mở HSK $lv.',
  );
  String get placeGo => _t('Ambil tes penempatan', 'Take the placement test', 'สอบวัดระดับ', 'Làm bài xếp lớp');
  String get placeTop => _t(
    'Ambil tes penempatan untuk tahu ranahmu.',
    'Take the placement test to find your realm.',
    'สอบวัดระดับเพื่อรู้ขอบเขตของคุณ',
    'Làm bài xếp lớp để biết cảnh giới của bạn.',
  );
  String get modulesDone => _t('Semua modul selesai', 'All modules done', 'จบทุกโมดูลแล้ว', 'Đã xong mọi mô-đun');
  String get doneBefore => _t('Bab ini sudah kamu selesaikan.', 'You have finished this chapter.', 'คุณเรียนบทนี้จบแล้ว', 'Bạn đã học xong bài này.');
  String chaptersFirst(int lv) => _t(
    'HSK $lv terbuka setelah babnya selesai dan kamu ikut tes penempatan.',
    'HSK $lv opens after the chapters and the placement test.',
    'HSK $lv เปิดหลังเรียนครบทุกบทและสอบวัดระดับ',
    'HSK $lv mở sau khi xong các bài và làm bài xếp lớp.',
  );

  // ---- the BCT gate
  String get bctGate => _t('Ujian pangkat BCT', 'BCT rank exam', 'สอบเลื่อนตำแหน่ง BCT', 'Thi thăng bậc BCT');
  String bctNeed(int n) => _t(
    '$n kata lagi harus kuat supaya ujiannya terbuka.',
    '$n more words must be strong before the exam opens.',
    'ต้องจำแม่นอีก $n คำ ข้อสอบจึงจะเปิด',
    'Cần vững thêm $n từ thì bài thi mới mở.',
  );
  String bctReady(String book) => _t(
    'Katamu sudah cukup. Ikuti simulasi BCT $book untuk naik pangkat.',
    'You know enough words. Take the BCT $book paper to rise.',
    'คำของคุณพอแล้ว ทำข้อสอบจำลอง BCT $book เพื่อเลื่อนตำแหน่ง',
    'Bạn đã đủ từ. Làm đề BCT $book để thăng bậc.',
  );
  String get bctGo => _t('Buka Ujian BCT', 'Open the BCT exam', 'เปิดหน้าสอบ BCT', 'Mở phần thi BCT');
  String get bctTop => _t('Kamu sudah di pangkat tertinggi.', 'You are at the top rank.', 'คุณอยู่ตำแหน่งสูงสุดแล้ว', 'Bạn đã ở bậc cao nhất.');

  // ---- the round of missed questions (it mixes chapters)
  String roundWhat(int n) => _t(
    '$n soal yang dulu belum benar, dari bab-bab yang sudah kamu pelajari.',
    '$n questions you missed before, from the chapters you have studied.',
    '$n ข้อที่เคยตอบผิด จากบทที่คุณเรียนแล้ว',
    '$n câu bạn từng làm sai, từ các bài đã học.',
  );
  String moreRound(int n) => _t('$n soal lagi', '$n more questions', 'อีก $n ข้อ', 'Thêm $n câu');
  String get twoWait => _t('回 Dua ulangan menunggu', '回 Two reviews waiting', '回 มีทบทวนรออยู่ 2 อย่าง', '回 2 phần ôn đang chờ');
  String get twoWaitT => _t('Mau ulang yang mana?', 'Which one first?', 'ทบทวนอันไหนก่อน', 'Ôn phần nào trước?');
  String get sealWay => _t('Bisa dapat cap 好', 'Can earn the 好 seal', 'ได้ตรา 好', 'Có thể nhận dấu 好');
  String get roundT => _t('Soal yang dulu salah', 'Questions you missed', 'ข้อที่เคยผิด', 'Câu từng làm sai');

  // ---- a revisit without the seal: what was still missing
  String get lackRole => _t('Bicara di percakapan belum 70.', 'Speaking in the talk is not at 70 yet.', 'การพูดในบทสนทนายังไม่ถึง 70', 'Phần nói trong hội thoại chưa đạt 70.');
  String get lackQuiz => _t('Kuisnya belum 80%.', 'The quiz is not at 80% yet.', 'แบบทดสอบยังไม่ถึง 80%', 'Bài kiểm tra chưa đạt 80%.');
  String get lackPattern => _t('Pola kalimatnya belum benar.', 'The sentence pattern was not right yet.', 'รูปประโยคยังไม่ถูก', 'Mẫu câu chưa đúng.');

  // ---- the revisit (回) as one short page
  String rvSub(int min) => _t('Sekitar $min menit, tanpa bantuan', 'About $min minutes, without help', 'ประมาณ $min นาที ไม่มีตัวช่วย', 'Khoảng $min phút, không trợ giúp');
  String get rvGo => _t('Mulai', 'Start', 'เริ่ม', 'Bắt đầu');
  String get rvRole => _t('Bicara lagi dengan dia', 'Talk with them again', 'คุยกับเขาอีกครั้ง', 'Nói chuyện lại');
  String rvRoleD(int n) => _t('$n giliranmu, ucapkan atau ketik', '$n turns, spoken or typed', '$n ตา พูดหรือพิมพ์', '$n lượt, nói hoặc gõ');
  String get rvQuiz => _t('Kata dan pola bab ini', 'The chapter’s words and pattern', 'คำและรูปประโยคของบทนี้', 'Từ và mẫu câu của bài');
  String rvQuizD(int n) => _t('$n soal', '$n questions', '$n ข้อ', '$n câu');
  String get rvSeal => _t('Cap 好 untuk bab ini', 'The 好 seal for this chapter', 'ตรา 好 ของบทนี้', 'Dấu 好 cho bài này');
  String rvSealD(int quiz, int speak) => _t(
    'Soal benar $quiz%, bicara $speak, dan polanya benar',
    '$quiz% right, speaking at $speak, and the pattern right',
    'ตอบถูก $quiz% พูดได้ $speak และรูปประโยคถูก',
    'Đúng $quiz%, nói đạt $speak và đúng mẫu câu',
  );

  // ---- the culture notes
  String get notesT => _t('Catatan budaya', 'Culture notes', 'เกร็ดวัฒนธรรม', 'Ghi chú văn hóa');
  String get notesAll => _t('Lihat semua catatan', 'See all notes', 'ดูเกร็ดทั้งหมด', 'Xem mọi ghi chú');
  String get noteDone => _t('Selesai', 'Done', 'เสร็จ', 'Xong');
  String get noteNext => _t('Terbuka setelah fasenya tuntas', 'Opens when its phase is done', 'เปิดเมื่อจบช่วงนั้น', 'Mở khi xong giai đoạn');
}
