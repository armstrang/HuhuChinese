/// 4-language (id, en, th, vi) copy for the screens polished in Dec 2026 (Josh, 23 Dec: "kita kerjakan semua"): one
/// thing to look at on a screen, short sentences, advice after every result.
library;

import 'speaking_i18n.dart' show spkText;

class DnaCopy {
  final String lang;
  const DnaCopy(this.lang);
  String _t(String id, String en, String th, String vi) => spkText(lang, id, en, th, vi);

  // ---- results
  String get adviceT => _t('Saran Huhu Laoshi', "Huhu Laoshi's advice", 'คำแนะนำจากเหล่าซือ', 'Lời khuyên của Laoshi');
  String get passed => _t('Lulus', 'Passed', 'ผ่าน', 'Đạt');
  String get notYet => _t('Belum lulus', 'Not passed yet', 'ยังไม่ผ่าน', 'Chưa đạt');
  String over(int n) => _t('$n di atas batas', '$n above the line', 'เกินเกณฑ์ $n', 'hơn mức đạt $n');
  String short(int n) => _t('kurang $n lagi', '$n more to pass', 'ขาดอีก $n', 'còn thiếu $n');
  String outOf(int n) => _t('dari $n', 'out of $n', 'จาก $n', 'trên $n');
  String passAt(int n) => _t('lulus $n', 'pass $n', 'ผ่าน $n', 'đạt $n');
  String targetAt(int n) => _t('target $n', 'target $n', 'เป้า $n', 'mục tiêu $n');
  String get overTarget => _t('Di atas target', 'Above target', 'เกินเป้า', 'Vượt mục tiêu');
  String get underTarget => _t('Belum sampai target', 'Below target', 'ยังไม่ถึงเป้า', 'Chưa tới mục tiêu');
  String get ownTarget => _t('target pribadi', 'your own target', 'เป้าของคุณ', 'mục tiêu của bạn');
  String get headTop => _t(
    'Bagus sekali. Kamu siap naik level.',
    'Very good. You are ready for the next level.',
    'ยอดเยี่ยม พร้อมไประดับต่อไปแล้ว',
    'Rất tốt. Bạn sẵn sàng lên cấp tiếp theo.',
  );
  String headPass(String part) => _t(
    'Sudah lulus. Naikkan $part supaya lebih aman.',
    'You passed. Raise $part to be safer.',
    'ผ่านแล้ว ฝึก$partเพิ่มจะมั่นใจกว่า',
    'Đã đạt. Nâng phần $part để chắc hơn.',
  );
  String headNear(String part) => _t(
    'Hampir. Kuatkan $part dulu.',
    'Almost. Strengthen $part first.',
    'เกือบแล้ว ฝึก$partก่อน',
    'Gần đạt rồi. Củng cố phần $part trước.',
  );
  String get headLow => _t(
    'Kuatkan kosakatanya dulu, lalu coba lagi.',
    'Build the words first, then try again.',
    'เพิ่มคำศัพท์ให้แน่นก่อน แล้วค่อยลองใหม่',
    'Củng cố từ vựng trước, rồi thử lại.',
  );
  String headOpen(String part) => _t(
    'Yang paling perlu dilatih: $part.',
    'What needs practice most: $part.',
    'ที่ควรฝึกที่สุดคือ$part',
    'Cần luyện nhất: $part.',
  );
  String get headAll => _t('Semuanya benar. Mantap.', 'All correct. Well done.', 'ถูกทุกข้อ เก่งมาก', 'Đúng hết. Rất giỏi.');
  String train(String part) => _t('Latih $part', 'Practise $part', 'ฝึก$part', 'Luyện $part');
  String weakest(int r, int n) => _t('Paling lemah, $r dari $n', 'Weakest, $r of $n', 'อ่อนที่สุด $r จาก $n', 'Yếu nhất, $r/$n');
  String weakestScore(int s) => _t('Paling lemah, skor $s', 'Weakest, score $s', 'อ่อนที่สุด $s คะแนน', 'Yếu nhất, $s điểm');
  String get orderT => _t('Susunan kalimat', 'Word order', 'การเรียงประโยค', 'Trật tự câu');
  String get orderD => _t('Siapa, kapan, di mana, lalu kerjanya', 'Who, when, where, then what', 'ใคร เมื่อไร ที่ไหน แล้วทำอะไร', 'Ai, khi nào, ở đâu, rồi làm gì');
  String get gapT => _t('Isian kalimat', 'Gaps in sentences', 'เติมคำในประโยค', 'Điền vào câu');
  String get gapD => _t('Pelajari kata bersama kalimatnya', 'Learn words with their sentence', 'จำคำพร้อมประโยค', 'Học từ cùng với câu');
  String get readT => _t('Arti kalimat', 'Sentence meaning', 'ความหมายประโยค', 'Nghĩa của câu');
  String get readD => _t('Baca sampai habis sebelum menjawab', 'Read to the end before you answer', 'อ่านให้จบก่อนตอบ', 'Đọc hết câu rồi hãy trả lời');
  String get hanT => _t('Hanzi dari pinyin', 'Hanzi from pinyin', 'พินอินเป็นอักษร', 'Từ pinyin ra chữ');
  String get hanD => _t('Bunyinya sama, hurufnya beda', 'Same sound, different character', 'เสียงเดียวกัน ต่างอักษร', 'Cùng âm, khác chữ');
  String get earT => _t('Mendengar', 'Listening', 'การฟัง', 'Nghe');
  String get earD => _t('Dengar kata satu per satu dulu', 'Hear the words one by one first', 'ฟังทีละคำก่อน', 'Nghe từng từ trước');
  String get wordT => _t('Kosakata', 'Vocabulary', 'คำศัพท์', 'Từ vựng');
  String get wordD => _t('Kenali kata tanpa melihat pinyin', 'Know the words without pinyin', 'จำคำโดยไม่ดูพินอิน', 'Nhận từ mà không nhìn pinyin');
  String get slowT => _t('Baca lebih pelan', 'Read more slowly', 'อ่านช้าลง', 'Đọc chậm lại');
  String get slowD => _t('Waktumu masih banyak tersisa', 'You had plenty of time left', 'ยังเหลือเวลาอีกมาก', 'Bạn còn dư nhiều thời gian');
  String get tempoT => _t('Latih tempo', 'Practise your pace', 'ฝึกจับเวลา', 'Luyện tốc độ');
  String get tempoD => _t('Coba simulasi pendek dulu', 'Try the short paper first', 'ลองชุดสั้นก่อน', 'Thử đề ngắn trước');
  String oldWords(int n) => _t('Ulang $n kata lama', 'Review $n older words', 'ทวน $n คำเก่า', 'Ôn $n từ cũ');
  String get oldWordsD => _t('Dari level sebelumnya, ikut terlupa', 'From lower levels, slipped away', 'จากระดับก่อนหน้า ลืมไปแล้ว', 'Từ cấp trước, đã quên');
  String nextExam(String l) => _t('Coba simulasi $l', 'Try the $l paper', 'ลองข้อสอบ $l', 'Thử đề $l');
  String get nextExamD => _t('Nilaimu sudah cukup tinggi', 'Your score is high enough', 'คะแนนคุณสูงพอแล้ว', 'Điểm của bạn đủ cao rồi');
  String get dailyT => _t('Latihan harian', 'Daily practice', 'แบบฝึกประจำวัน', 'Bài luyện hằng ngày');
  String get dailyD => _t('Sedikit tiap hari, lalu coba lagi', 'A little a day, then try again', 'วันละนิด แล้วลองใหม่', 'Mỗi ngày một chút, rồi thử lại');
  String toRedo(int n) => _t('$n soal untuk diulang', n == 1 ? '1 question to redo' : '$n questions to redo', '$n ข้อที่ควรทำใหม่', '$n câu cần làm lại');
  String redo(int n) => _t('Ulangi $n soal', n == 1 ? 'Redo 1 question' : 'Redo $n questions', 'ทำใหม่ $n ข้อ', 'Làm lại $n câu');
  String get seeAll => _t('Lihat semua soal', 'See every question', 'ดูทุกข้อ', 'Xem mọi câu');
  String get seeWrong => _t('Lihat yang salah saja', 'See only the wrong ones', 'ดูเฉพาะข้อที่ผิด', 'Chỉ xem câu sai');
  String get again => _t('Simulasi lagi', 'Another paper', 'ทำชุดใหม่', 'Làm đề khác');
  String get redoRound => _t('Ulangan soal yang salah', 'The wrong ones again', 'ทำข้อที่ผิดอีกครั้ง', 'Làm lại câu sai');
  String get guide => _t('Nilai ini panduan, bukan nilai penguji.', "This score is a guide, not an examiner's mark.", 'คะแนนนี้เป็นแนวทาง ไม่ใช่ผลจากกรรมการ', 'Điểm này để tham khảo, không phải điểm giám khảo.');

  // ---- the lesson
  String get chooseRight => _t('Kalimat mana yang benar?', 'Which sentence is right?', 'ประโยคไหนถูก', 'Câu nào đúng?');
  String get stepsT => _t('Enam langkah bab ini', 'The six steps of this chapter', 'หกขั้นของบทนี้', 'Sáu bước của bài này');
  String moreToPass(int n) => switch (n) {
    1 => _t('Satu lagi supaya lulus.', 'One more to pass.', 'อีกหนึ่งข้อก็ผ่าน', 'Thêm một câu nữa là đạt.'),
    2 => _t('Dua lagi supaya lulus.', 'Two more to pass.', 'อีกสองข้อก็ผ่าน', 'Thêm hai câu nữa là đạt.'),
    3 => _t('Tiga lagi supaya lulus.', 'Three more to pass.', 'อีกสามข้อก็ผ่าน', 'Thêm ba câu nữa là đạt.'),
    _ => _t('Kita ulang pelan-pelan.', "Let's go through it again.", 'มาทวนกันช้าๆ', 'Mình làm lại từ từ nhé.'),
  };
  String rightNeed(String step, int r, int n, int need) => _t(
    '$step: $r dari $n benar, butuh $need.',
    '$step: $r of $n right, you need $need.',
    '$step ถูก $r จาก $n ต้องได้ $need',
    '$step: đúng $r/$n, cần $need.',
  );
  String get redoStep => _t('Ulangi langkah ini', 'Do this step again', 'ทำขั้นนี้อีกครั้ง', 'Làm lại bước này');
  String get readAgain => _t('Baca polanya lagi', 'Read the pattern again', 'อ่านรูปแบบอีกครั้ง', 'Đọc lại mẫu câu');
  String meansThat(String h, String m) => _t('$h berarti $m', '$h means $m', '$h แปลว่า $m', '$h nghĩa là $m');
  String get backLater => _t('Soal ini muncul lagi besok.', 'These come back tomorrow.', 'ข้อเหล่านี้จะกลับมาพรุ่งนี้', 'Các câu này sẽ quay lại ngày mai.');

  // ---- Laoshi
  String get toolsWords => _t('Kata dan kalimat', 'Words and sentences', 'คำและประโยค', 'Từ và câu');
  String get toolsEar => _t('Dengar dan bicara', 'Listening and speaking', 'ฟังและพูด', 'Nghe và nói');
  String get toolsExam => _t('Ujian dan catatan', 'Tests and records', 'สอบและบันทึก', 'Thi và ghi chép');
  String get todayTool => _t('Saran Huhu Laoshi hari ini', "Huhu Laoshi's pick today", 'เหล่าซือแนะนำวันนี้', 'Laoshi gợi ý hôm nay');
  String behind(String x) => _t('$x tertinggal dari yang lain.', '$x is behind the rest.', '$xยังตามอย่างอื่นไม่ทัน', '$x còn kém các phần khác.');
  String get evenAll => _t('Semuanya hampir seimbang.', 'Everything is nearly even.', 'ทุกอย่างใกล้เคียงกัน', 'Mọi phần khá đều nhau.');
  String get mixedUp => _t('Sering tertukar', 'Often mixed up', 'สลับกันบ่อย', 'Hay nhầm lẫn');
  String get trainDiff => _t('Latih bedanya', 'Practise the difference', 'ฝึกแยกความต่าง', 'Luyện phân biệt');
  String wrongOf(int n) => _t('Salah $n kali', n == 1 ? 'Wrong once' : 'Wrong $n times', 'ผิด $n ครั้ง', 'Sai $n lần');
  String get slipsD => _t(
    'Kamu ingat hari itu, tapi lupa lagi setelah beberapa hari.',
    'You know it on the day, then it slips after a few days.',
    'จำได้ในวันนั้น แต่อีกไม่กี่วันก็ลืม',
    'Hôm đó bạn nhớ, vài ngày sau lại quên.',
  );
  String mixD(String h) => _t('Kamu sering menukarnya dengan $h.', 'You often take it for $h.', 'คุณมักสลับกับ $h', 'Bạn hay nhầm với $h.');
  String get toneD => _t('Nadanya yang sering keliru.', 'It is the tone that goes wrong.', 'ที่พลาดบ่อยคือวรรณยุกต์', 'Bạn hay sai thanh điệu.');
  String get sameChar => _t('Huruf yang sama ada di', 'The same character is in', 'อักษรเดียวกันอยู่ใน', 'Cùng chữ này có trong');
  String trainWord(String h) => _t('Latih $h', 'Practise $h', 'ฝึก $h', 'Luyện $h');
  String get writeIt => _t('Tulis hurufnya', 'Write it', 'เขียนอักษร', 'Viết chữ này');
  String totalMin(int n) => _t('$n menit', '$n min', '$n นาที', '$n phút');
  String startWith(String x) => _t('Mulai: $x', 'Start: $x', 'เริ่ม: $x', 'Bắt đầu: $x');
  String get daysToExam => _t('hari sampai ujian', 'days to the exam', 'วันก่อนสอบ', 'ngày tới kỳ thi');
  String levelNow(int l, int pct) => _t(
    'HSK $l baru $pct%. Ini yang perlu diselesaikan dulu.',
    'HSK $l is at $pct%. Finish this first.',
    'HSK $l เพิ่งได้ $pct% ทำส่วนนี้ให้จบก่อน',
    'HSK $l mới được $pct%. Hãy hoàn thành phần này trước.',
  );
  String levelGood(int l, int pct) => _t('HSK $l sudah $pct%.', 'HSK $l is at $pct%.', 'HSK $l ได้ $pct% แล้ว', 'HSK $l đã được $pct%.');
  String get inOrder => _t('Urutannya', 'In this order', 'ตามลำดับนี้', 'Theo thứ tự này');
  String finishLevel(int l) => _t('Tuntaskan HSK $l', 'Finish HSK $l', 'ทำ HSK $l ให้จบ', 'Hoàn thành HSK $l');
  String minADay(int n) => _t('$n menit sehari', '$n minutes a day', 'วันละ $n นาที', '$n phút mỗi ngày');
  String goChapter(int l) => _t('Lanjut bab HSK $l', 'Go on with the HSK $l chapters', 'เรียนบท HSK $l ต่อ', 'Học tiếp các bài HSK $l');
  String oneChapter(int days) => days <= 1
      ? _t('Satu bab sehari', 'One chapter a day', 'วันละหนึ่งบท', 'Mỗi ngày một bài')
      : _t('Satu bab tiap $days hari', 'One chapter every $days days', '$days วันต่อหนึ่งบท', '$days ngày một bài');
  String chaptersLeft(int n) => _t('$n bab lagi', n == 1 ? '1 chapter left' : '$n chapters left', 'อีก $n บท', 'còn $n bài');
  String readyBct(String b) => _t('Siap BCT $b?', 'Ready for BCT $b?', 'พร้อมสอบ BCT $b ไหม', 'Sẵn sàng BCT $b?');
  String bctShare(String b, int pct) => _t('Kata BCT $b yang sudah kuat $pct%.', '$pct% of the BCT $b words are strong.', 'คำ BCT $b ที่แม่นแล้ว $pct%', '$pct% từ BCT $b đã vững.');
  String wordsOf(String b) => _t('Kuatkan kata $b', 'Strengthen the $b words', 'ฝึกคำ $b ให้แม่น', 'Củng cố từ $b');
  String get talkClientT => _t('Bicara dengan klien', 'Talk to a client', 'คุยกับลูกค้า', 'Nói chuyện với khách');
  String get noExamDate => _t('Tanggal ujian belum dipasang', 'No exam date set yet', 'ยังไม่ได้ตั้งวันสอบ', 'Chưa đặt ngày thi');
  String get twoPapers => _t('Dua simulasi lengkap', 'Two full papers', 'ข้อสอบเต็มสองชุด', 'Hai đề đầy đủ');
  String get twoPapersD => _t('Dua minggu sebelum ujian', 'Two weeks before the exam', 'สองสัปดาห์ก่อนสอบ', 'Hai tuần trước kỳ thi');
  String get startStep1 => _t('Mulai langkah 1', 'Start step 1', 'เริ่มขั้นที่ 1', 'Bắt đầu bước 1');
  String get askOther => _t('Tanya yang lain', 'Ask something else', 'ถามเรื่องอื่น', 'Hỏi điều khác');

  // ---- history, grammar, look back
  String get historyT => _t('Riwayat belajar', 'Study history', 'ประวัติการเรียน', 'Lịch sử học');
  String get inARow => _t('hari berturut-turut', 'days in a row', 'วันติดต่อกัน', 'ngày liên tiếp');
  String get longest => _t('Rekor terpanjangmu', 'Your longest run', 'นานที่สุดของคุณ', 'Kỷ lục của bạn');
  String record(int n) => _t('Rekormu $n hari', 'Your record is $n days', 'สถิติของคุณ $n วัน', 'Kỷ lục của bạn: $n ngày');
  String get less => _t('Sedikit', 'Less', 'น้อย', 'Ít');
  String get more => _t('Banyak', 'More', 'มาก', 'Nhiều');
  String get rightT => _t('Jawaban benar', 'Right answers', 'ตอบถูก', 'Trả lời đúng');
  String agoN(int n, int p) => _t('$n hari lalu, $p%', n == 1 ? 'yesterday, $p%' : '$n days ago, $p%', '$n วันก่อน $p%', '$n ngày trước, $p%');
  String agoD(int n) => _t('$n hari lalu', n == 1 ? 'yesterday' : '$n days ago', '$n วันก่อน', '$n ngày trước');
  String get today => _t('hari ini', 'today', 'วันนี้', 'hôm nay');
  String get wordMap => _t('Peta kata', 'Word map', 'แผนที่คำ', 'Bản đồ từ');
  String get wordMapD => _t('Setiap kata: baru, tumbuh, kuat', 'Every word: new, growing, strong', 'ทุกคำ: ใหม่ กำลังโต แน่น', 'Mọi từ: mới, đang lớn, vững');
  String get strongPat => _t('pola kuat', 'patterns strong', 'รูปแบบที่แม่น', 'mẫu đã vững');
  String ofN(int n) => _t('dari $n', 'of $n', 'จาก $n', 'trên $n');
  String get practise => _t('Latihan', 'Practise', 'ฝึก', 'Luyện');
  String strength(int n) => _t('kekuatan $n dari 3', 'strength $n of 3', 'ความแม่น $n จาก 3', 'độ vững $n/3');
  String get tapWords => _t('Ketuk kalimat untuk arti per kata', 'Tap a sentence for word by word', 'แตะประโยคเพื่อดูทีละคำ', 'Chạm vào câu để xem từng từ');
  String get everyDay => _t('Minggu ini kamu belajar setiap hari.', 'You studied every day this week.', 'สัปดาห์นี้คุณเรียนทุกวัน', 'Tuần này bạn học mỗi ngày.');
  String daysOf(int a, int b) => _t('Kamu belajar $a dari $b hari.', 'You studied $a of $b days.', 'คุณเรียน $a จาก $b วัน', 'Bạn học $a trong $b ngày.');
  String get restWeek => _t('Minggu yang tenang.', 'A quiet week.', 'สัปดาห์ที่เงียบสงบ', 'Một tuần yên tĩnh.');
  String answersLine(String n, int pct) => _t('$n jawaban, $pct% benar.', '$n answers, $pct% right.', '$n คำตอบ ถูก $pct%', '$n câu trả lời, đúng $pct%.');
  String answersAll(String n) => _t('$n jawaban, semuanya benar.', '$n answers, all of them right.', '$n คำตอบ ถูกทั้งหมด', '$n câu trả lời, đúng hết.');
  String get newReward => _t('Hadiah baru', 'New reward', 'รางวัลใหม่', 'Phần thưởng mới');
  String moreRewards(int n) => _t('dan $n lagi', 'and $n more', 'และอีก $n', 'và $n nữa');
  String get nextUp => _t('Berikutnya', 'Next', 'ต่อไป', 'Tiếp theo');

  // ---- Home, settings, openings
  String get startZero => _t('Mulai dari nol', 'Start from zero', 'เริ่มจากศูนย์', 'Bắt đầu từ đầu');
  String get startZeroT => _t('Mulai dari nada dan pinyin', 'Start with tones and pinyin', 'เริ่มจากวรรณยุกต์และพินอิน', 'Bắt đầu với thanh điệu và pinyin');
  String get startZeroD => _t('Pelajaran pertama, sekitar 4 menit', 'The first lesson, about 4 minutes', 'บทแรก ประมาณ 4 นาที', 'Bài đầu tiên, khoảng 4 phút');
  String get studiedT => _t('Pernah belajar Mandarin?', 'Studied Mandarin before?', 'เคยเรียนจีนกลางไหม', 'Từng học tiếng Trung?');
  String get studiedD => _t('Tes 60 soal, sekitar 15 menit', 'A test: 60 questions, about 15 minutes', 'ทดสอบ 60 ข้อ ประมาณ 15 นาที', 'Bài kiểm tra 60 câu, khoảng 15 phút');
  String get needMic => _t('butuh suaramu', 'needs your voice', 'ต้องใช้เสียงคุณ', 'cần giọng của bạn');
  String waits(String who) => _t('$who menunggu suaramu', '$who is waiting to hear you', '$who รอฟังเสียงคุณ', '$who đang chờ giọng của bạn');
  String get micD => _t(
    'Latihan ini dijawab dengan bicara. Siapkan ini dulu.',
    'You answer this one by speaking. Set this up first.',
    'แบบฝึกนี้ตอบด้วยการพูด เตรียมสิ่งนี้ก่อน',
    'Bài này trả lời bằng cách nói. Hãy chuẩn bị trước.',
  );
  String get micT => _t('Mikrofon', 'Microphone', 'ไมโครโฟน', 'Micro');
  String get micOff => _t('Belum diizinkan', 'Not allowed yet', 'ยังไม่อนุญาต', 'Chưa cho phép');
  String get micOn => _t('Siap', 'Ready', 'พร้อม', 'Sẵn sàng');
  String get recT => _t('Pengenal suara', 'Speech recognition', 'ระบบรู้จำเสียง', 'Nhận dạng giọng nói');
  String get recOff => _t('Belum ada di HP ini', 'Not on this phone yet', 'ยังไม่มีในเครื่องนี้', 'Máy này chưa có');
  String get voiceT => _t('Suara Mandarin', 'Mandarin voice', 'เสียงจีนกลาง', 'Giọng tiếng Trung');
  String get voiceOff => _t('Belum terpasang di HP', 'Not installed on the phone', 'ยังไม่ได้ติดตั้ง', 'Chưa cài trên máy');
  String get allow => _t('Izinkan', 'Allow', 'อนุญาต', 'Cho phép');
  String get install => _t('Pasang', 'Install', 'ติดตั้ง', 'Cài đặt');
  String get noMicOther => _t('Latihan lain tanpa mikrofon', 'Practice without a microphone', 'ฝึกอย่างอื่นที่ไม่ใช้ไมค์', 'Bài khác không cần micro');
  String get prepT => _t('Siapkan dulu', 'Before you start', 'เตรียมก่อนเริ่ม', 'Chuẩn bị trước');
  String get ownClock => _t('Tiap soal punya waktunya sendiri. Nilai muncul di akhir.', 'Each question has its own time. The score comes at the end.', 'แต่ละข้อมีเวลาของตัวเอง คะแนนขึ้นตอนจบ', 'Mỗi câu có thời gian riêng. Điểm hiện ở cuối.');
  String qs(int n) => _t('$n soal', n == 1 ? '1 question' : '$n questions', '$n ข้อ', '$n câu');
  String mins(int n) => _t('$n menit', '$n minutes', '$n นาที', '$n phút');
  String about(int n) => _t('sekitar $n menit', 'about $n minutes', 'ประมาณ $n นาที', 'khoảng $n phút');
  String get ourOwn => _t('Soal buatan kami, bukan soal resmi. Nilai keluar di akhir.', 'Our own questions, not official ones. The score comes at the end.', 'ข้อสอบที่เราเขียนเอง ไม่ใช่ข้อสอบจริง คะแนนขึ้นตอนจบ', 'Câu hỏi do chúng tôi soạn, không phải đề chính thức. Điểm hiện ở cuối.');

  // ---- breakthrough, placement
  String opensAt(int n) => _t('terbuka di $n%', 'opens at $n%', 'เปิดที่ $n%', 'mở ở $n%');
  String get isOpen => _t('sudah terbuka', 'open now', 'เปิดแล้ว', 'đã mở');
  String opensAbout(String d) => _t('Kira-kira terbuka $d.', 'Opens around $d.', 'น่าจะเปิดราว $d', 'Dự kiến mở khoảng $d.');
  String strengthen(int l) => _t('Kuatkan kata HSK $l', 'Strengthen HSK $l words', 'ฝึกคำ HSK $l ให้แม่น', 'Củng cố từ HSK $l');
  String get inTest => _t('Isi ujian', 'What is in the test', 'ในข้อสอบมี', 'Trong bài thi có');
  String passPct(int n) => _t('lulus $n%', 'pass $n%', 'ผ่าน $n%', 'đạt $n%');
  String get nearlyT => _t('Belum tembus, tinggal sedikit.', 'Not through yet, but close.', 'ยังไม่ผ่าน แต่ใกล้แล้ว', 'Chưa qua, nhưng gần rồi.');
  String get notThroughT => _t('Belum tembus. Kita kuatkan dulu.', "Not through yet. Let's build it up.", 'ยังไม่ผ่าน มาฝึกให้แน่นก่อน', 'Chưa qua. Mình củng cố trước nhé.');
  String rightShort(int r, int n, int k) => _t('$r dari $n benar. Kurang $k lagi.', '$r of $n right. $k more needed.', 'ถูก $r จาก $n ขาดอีก $k', 'Đúng $r/$n. Còn thiếu $k.');
  String rightOf(int r, int n) => _t('$r dari $n benar.', '$r of $n right.', 'ถูก $r จาก $n', 'Đúng $r/$n.');
  String needsN(int n) => _t('butuh $n', 'need $n', 'ต้องได้ $n', 'cần $n');
  String get heldBack => _t('Yang menahanmu', 'What held you back', 'สิ่งที่ยังติดอยู่', 'Điều giữ bạn lại');
  String othersOk(int n) => _t('$n bagian lain sudah lulus', n == 1 ? '1 other part passed' : '$n other parts passed', 'อีก $n ส่วนผ่านแล้ว', '$n phần khác đã đạt');
  String wordsToTrain(int n) => _t('$n kata untuk dilatih', n == 1 ? '1 word to practise' : '$n words to practise', '$n คำที่ควรฝึก', '$n từ cần luyện');
  String trainWords(int n) => _t('Latih $n kata ini', n == 1 ? 'Practise this word' : 'Practise these $n words', 'ฝึก $n คำนี้', 'Luyện $n từ này');
  String againOn(String d) => _t('Bisa dicoba lagi $d', 'You can try again on $d', 'ลองใหม่ได้วันที่ $d', 'Có thể thử lại vào $d');
  String startAt(String l) => _t('Kamu mulai di $l', 'You start at $l', 'คุณเริ่มที่ $l', 'Bạn bắt đầu ở $l');
  String knownTo(int l) => l <= 1
      ? _t('Kata HSK 1 sudah kamu kuasai.', 'You already know the HSK 1 words.', 'คุณรู้คำ HSK 1 แล้ว', 'Bạn đã nắm từ HSK 1.')
      : _t('Kata HSK 1 sampai $l sudah kamu kuasai.', 'You already know the words of HSK 1 to $l.', 'คุณรู้คำ HSK 1 ถึง $l แล้ว', 'Bạn đã nắm từ HSK 1 đến $l.');
  String get fromStart => _t('Kita mulai dari dasar, pelan-pelan.', 'We start from the basics, step by step.', 'เราเริ่มจากพื้นฐานทีละขั้น', 'Mình bắt đầu từ cơ bản, từng bước.');
  String get hereOrder => _t('Mulai dari sini, aku atur urutannya.', "Start here, I'll set the order.", 'เริ่มจากตรงนี้ เดี๋ยวฉันจัดลำดับให้', 'Bắt đầu từ đây, tôi sẽ sắp thứ tự.');
  String get firstLesson => _t('Pelajaran pertamamu', 'Your first lesson', 'บทเรียนแรกของคุณ', 'Bài học đầu tiên của bạn');
  String get setGoal => _t('Pasang tujuan', 'Set a goal', 'ตั้งเป้าหมาย', 'Đặt mục tiêu');
  String get setGoalD => _t('Tanggal ujian atau menit per hari', 'An exam date or minutes a day', 'วันสอบ หรือนาทีต่อวัน', 'Ngày thi hoặc số phút mỗi ngày');
  String get startLearning => _t('Mulai belajar', 'Start learning', 'เริ่มเรียน', 'Bắt đầu học');
  String get details => _t('Lihat rincian', 'See the details', 'ดูรายละเอียด', 'Xem chi tiết');

  // ---- talk and HSKK
  String happy(String who) => _t('$who puas', '$who is happy', '$who พอใจ', '$who hài lòng');
  String fair(String who) => _t('$who masih ragu', '$who is not sure yet', '$who ยังลังเล', '$who vẫn còn do dự');
  String lost(String who) => _t('$who pergi', '$who left', '$who ไปแล้ว', '$who đã bỏ đi');
  String get allGoals => _t('Semua tujuan tercapai', 'Every goal reached', 'ครบทุกเป้าหมาย', 'Đạt mọi mục tiêu');
  String goalsN(int a, int b) => _t('$a dari $b tujuan tercapai', '$a of $b goals reached', 'ถึงเป้า $a จาก $b', 'Đạt $a/$b mục tiêu');
  String get talkGood => _t('Bagus. Satu hal lagi supaya makin jelas.', 'Good. One more thing to make it clearer.', 'ดีมาก อีกนิดเดียวจะชัดขึ้น', 'Tốt. Thêm một điều nữa để rõ hơn.');
  String get talkPerfect => _t('Semuanya pas. Coba yang lebih sulit.', 'Everything fits. Try a harder one.', 'ครบทุกอย่าง ลองที่ยากขึ้น', 'Mọi thứ đều ổn. Thử bài khó hơn.');
  String talkFix(String x) => _t('Yang masih kurang: $x.', 'Still missing: $x.', 'ที่ยังขาด: $x', 'Còn thiếu: $x.');
  String say(String h) => _t('Ucapkan $h', 'Say $h', 'พูด $h', 'Nói $h');
  String saidScore(String py, String m, int s, int max) => _t('$py, $m. Skormu $s dari $max', '$py, $m. You got $s of $max', '$py, $m ได้ $s จาก $max', '$py, $m. Bạn được $s/$max');
  String get harder => _t('Coba situasi lain', 'Try another situation', 'ลองสถานการณ์อื่น', 'Thử tình huống khác');
  String get harderD => _t('Klien dan masalah yang berbeda', 'Another client, another problem', 'ลูกค้าและปัญหาอื่น', 'Khách hàng và vấn đề khác');
  String get seeTalk => _t('Lihat percakapan', 'See the conversation', 'ดูบทสนทนา', 'Xem hội thoại');
  String get yourAnswers => _t('Jawabanmu', 'Your answers', 'คำตอบของคุณ', 'Câu trả lời của bạn');
  String get heard => _t('Yang terdengar', 'What was heard', 'ที่ได้ยิน', 'Nghe được');
  String get hkShort => _t('Jawabanmu masih terlalu pendek.', 'Your answer is still too short.', 'คำตอบยังสั้นเกินไป', 'Câu trả lời còn quá ngắn.');
  String get hkRepeat => _t('Kamu mengulang pertanyaannya, belum menjawab.', 'You repeated the question; the answer is missing.', 'คุณพูดทวนคำถาม แต่ยังไม่ได้ตอบ', 'Bạn nhắc lại câu hỏi mà chưa trả lời.');
  String get hkSilent => _t('Tidak ada yang terdengar.', 'Nothing was heard.', 'ไม่ได้ยินเสียง', 'Không nghe được gì.');
  String get hkFew => _t('Kata pentingnya belum keluar.', 'The key words are missing.', 'ยังไม่มีคำสำคัญ', 'Chưa có các từ quan trọng.');
  String get hkGood => _t('Isinya sudah pas.', 'It says what it should.', 'เนื้อหาครบแล้ว', 'Nội dung đã ổn.');
  String get reasonT => _t('Tambah satu alasan', 'Add one reason', 'เพิ่มเหตุผลหนึ่งข้อ', 'Thêm một lý do');
  String get reasonD => _t('Pakai 因为 atau 比如 di tiap jawaban', 'Use 因为 or 比如 in every answer', 'ใช้ 因为 หรือ 比如 ทุกคำตอบ', 'Dùng 因为 hoặc 比如 trong mỗi câu trả lời');
  String get hkTop => _t('Suaramu jelas dan lengkap.', 'Clear and complete.', 'ชัดเจนและครบถ้วน', 'Rõ ràng và đầy đủ.');
  String get tryIt => _t('Coba ucapkan juga, boleh dilewati.', 'Try saying it too, or skip.', 'ลองพูดด้วยก็ได้ ข้ามได้', 'Thử nói luôn, hoặc bỏ qua.');
  String get whichTone => _t('Nada apa ini?', 'Which tones are these?', 'นี่คือเสียงอะไร', 'Đây là thanh gì?');
  String get onlyFive => _t('Aku cuma punya 5 menit', 'I only have 5 minutes', 'มีเวลาแค่ 5 นาที', 'Mình chỉ có 5 phút');
  String cellSay(String day, int n) => _t('$day: $n jawaban', '$day: $n answers', '$day: $n คำตอบ', '$day: $n câu trả lời');
  String bestDay(String day) => _t('Paling rajin hari $day.', 'Busiest on $day.', 'ขยันที่สุดวัน$day', 'Chăm nhất vào $day.');
  String solidNow(int n) => _t('$n kata jadi kuat.', n == 1 ? '1 word became strong.' : '$n words became strong.', '$n คำแม่นขึ้น', '$n từ đã vững.');
  String fading(int n) => _t('$n kata mulai pudar.', n == 1 ? '1 word is fading.' : '$n words are fading.', '$n คำเริ่มเลือน', '$n từ bắt đầu phai.');
  String then(String x) => _t('lalu $x', 'then $x', 'แล้ว$x', 'rồi $x');
  String get justBegun => _t('Baru mulai', 'Just starting', 'เพิ่งเริ่ม', 'Mới bắt đầu');
  String stepOf(int a, int b) => _t('Langkah $a dari $b', 'Step $a of $b', 'ขั้นที่ $a จาก $b', 'Bước $a trên $b');
  String get placedT => _t('Hasil tes awal', 'Placement result', 'ผลทดสอบวัดระดับ', 'Kết quả xếp lớp');
  String speed(String sec) => _t('Rata-rata $sec detik per jawaban', 'About $sec seconds an answer', 'เฉลี่ย $sec วินาทีต่อคำตอบ', 'Khoảng $sec giây mỗi câu');

  // ---- the four put right on 23 Dec 2026 (mocks s1–s4)
  String heardWas(String w) => _t('Yang tadi terdengar $w.', 'What you heard was $w.', 'คำที่ได้ยินคือ $w', 'Từ vừa nghe là $w.');
  String get and2 => _t('dan', 'and', 'และ', 'và');
  String get fits => _t('Cocok', 'Matches', 'ตรงกัน', 'Khớp');
  String get fitsNot => _t('Tidak cocok', 'Does not match', 'ไม่ตรงกัน', 'Không khớp');
  String get sGoal => _t('Tujuan dan pengingat', 'Goal and reminder', 'เป้าหมายและแจ้งเตือน', 'Mục tiêu và nhắc nhở');
  String get sLang => _t('Bahasa', 'Language', 'ภาษา', 'Ngôn ngữ');
  String get sVoice => _t('Suara Mandarin', 'Mandarin voice', 'เสียงภาษาจีน', 'Giọng tiếng Trung');
  String get sVoiceNone => _t('Belum terpasang', 'Not installed', 'ยังไม่ได้ติดตั้ง', 'Chưa cài');
  String get sSpeak => _t('Penilaian bicara', 'Speaking marks', 'การให้คะแนนพูด', 'Chấm điểm nói');
  String get sQuiz => _t('Kuis lanjut sendiri', 'Quiz moves on by itself', 'ควิซไปข้อต่อไปเอง', 'Tự sang câu tiếp');
  String get sLook => _t('Tampilan dan suara', 'Look and sound', 'หน้าตาและเสียง', 'Giao diện và âm thanh');
  String get sSfx => _t('Bunyi jawaban', 'Answer sounds', 'เสียงตอนตอบ', 'Âm thanh trả lời');
  String get sBackup => _t('Cadangan', 'Backup', 'สำรองข้อมูล', 'Sao lưu');
  String get sBackupNone => _t('Belum ada', 'None yet', 'ยังไม่มี', 'Chưa có');
  String sDays(int n) => n <= 0 ? _t('Hari ini', 'Today', 'วันนี้', 'Hôm nay') : _t('$n hari lalu', n == 1 ? 'Yesterday' : '$n days ago', '$n วันก่อน', '$n ngày trước');
  String get sResearch => _t('Data untuk riset', 'Data for research', 'ข้อมูลเพื่อการวิจัย', 'Dữ liệu cho nghiên cứu');
  String get sHelp => _t('Bantuan', 'Help', 'ความช่วยเหลือ', 'Trợ giúp');
  String get sGuides => _t('Panduan dan pembuka', 'Guides and opening', 'คำแนะนำและฉากเปิด', 'Hướng dẫn và mở đầu');
  String get sTones => _t('Bantuan dan nada', 'Help and tones', 'วิธีใช้และวรรณยุกต์', 'Trợ giúp và thanh điệu');
  String get sRate => _t('Beri bintang', 'Rate the app', 'ให้ดาว', 'Đánh giá');
  String get sLegal => _t('Privasi dan ketentuan', 'Privacy and terms', 'ความเป็นส่วนตัวและข้อกำหนด', 'Quyền riêng tư và điều khoản');
  // ---- the Mandarin voices (23 Dec 2026)
  String get voiceFail => _t(
    'Suaranya gagal diputar. Coba lagi, atau pilih suara lain di Pengaturan.',
    'The voice could not play. Try again, or pick another voice in Settings.',
    'เล่นเสียงไม่ได้ ลองอีกครั้ง หรือเลือกเสียงอื่นในการตั้งค่า',
    'Không phát được giọng đọc. Thử lại, hoặc chọn giọng khác trong Cài đặt.',
  );
  String get voiceWomen => _t('Perempuan', 'Female', 'ผู้หญิง', 'Nữ');
  String get voiceMen => _t('Laki-laki', 'Male', 'ผู้ชาย', 'Nam');
  String get voiceOthers => _t('Suara lain', 'Other voices', 'เสียงอื่น', 'Giọng khác');
  String get voiceOther1 => _t('Suara 1', 'Voice 1', 'เสียง 1', 'Giọng 1');
  String get voiceOwn => _t('Bawaan', 'Default', 'ค่าเริ่มต้น', 'Mặc định');
  String get voiceNet => _t('Perlu internet', 'Needs internet', 'ต้องใช้อินเทอร์เน็ต', 'Cần internet');
  String get voiceTw => _t('Aksen Taiwan', 'Taiwan accent', 'สำเนียงไต้หวัน', 'Giọng Đài Loan');

  // ---- the pages of the design audit (23 Dec 2026, mocks a1–a4)
  String nWords(int n) => _t('$n kata baru', n == 1 ? '1 new word' : '$n new words', '$n คำใหม่', '$n từ mới');
  String nearly(int n) => _t('Hampir. Butuh $n.', 'Nearly. You need $n.', 'เกือบแล้ว ต้องได้ $n', 'Gần được rồi. Cần $n.');
  String repeatAfter(String who) => _t('Tirukan $who', 'Repeat after $who', 'พูดตาม $who', 'Nói theo $who');
  String get yourPart => _t('Ucapkan bagianmu', 'Say your line', 'พูดบทของคุณ', 'Nói câu của bạn');
  String get patOne => _t('Satu pola dari cerita ini.', 'One pattern from this story.', 'หนึ่งรูปแบบจากเรื่องนี้', 'Một mẫu câu từ câu chuyện này.');
  String get tiruWhat => _t(
    'Dengar satu baris, lalu tirukan. Lulus kalau nilainya 80.',
    'Hear a line, then repeat it. A score of 80 passes.',
    'ฟังทีละบรรทัด แล้วพูดตาม ได้ 80 คะแนนถือว่าผ่าน',
    'Nghe một câu rồi nói theo. Đạt 80 điểm là qua.',
  );
  String get fromStory => _t('Dari cerita', 'From the story', 'จากเรื่อง', 'Trong câu chuyện');
  String get quizR => _t('Kuis', 'Quiz', 'ควิซ', 'Câu hỏi');
  String get speakR => _t('Ucapan', 'Speaking', 'การพูด', 'Phát âm');
  String get wordsR => _t('Kata bab ini', 'Words of this chapter', 'คำในบทนี้', 'Từ của bài này');
  String backIn(int n) => _t('Ulang bab ini $n hari lagi.', 'Come back to this chapter in $n days.', 'กลับมาบทนี้ในอีก $n วัน', 'Quay lại bài này sau $n ngày.');
  String get backWhy => _t(
    'Kalau masih ingat, segel 好 jadi milikmu.',
    'If you still remember it, the 好 seal is yours.',
    'ถ้ายังจำได้ ตราประทับ 好 จะเป็นของคุณ',
    'Nếu vẫn nhớ, con dấu 好 là của bạn.',
  );
  String get rolePlay => _t('Main peran', 'Role-play', 'สวมบทบาท', 'Đóng vai');
  String get rolePlayD => _t('Pakai dialog tadi dengan suaramu', 'The same dialogue, in your voice', 'บทสนทนาเดิม ด้วยเสียงคุณ', 'Hội thoại vừa rồi, bằng giọng bạn');
  String wordsAgain(int n) => _t('$n kata masih goyah', n == 1 ? '1 word is still shaky' : '$n words are still shaky', '$n คำยังไม่แน่น', '$n từ còn chưa chắc');
  String rightOfN(int r, int n) => _t('$r dari $n', '$r of $n', '$r จาก $n', '$r/$n');
  String get moduleDone => _t('Bagus. Modul ini selesai.', 'Good. This module is done.', 'ดีมาก โมดูลนี้จบแล้ว', 'Tốt. Xong mô-đun này.');
  String get wholeAgain => _t('Ulangi kalimatnya pelan-pelan.', 'Say the whole line again, slowly.', 'พูดทั้งประโยคอีกครั้งช้า ๆ', 'Nói lại cả câu, thật chậm.');
  String get fullOne => _t('Versi lengkap, seperti ujian aslinya.', 'The full paper, like the real exam.', 'ฉบับเต็ม เหมือนสอบจริง', 'Đề đầy đủ, như thi thật.');
  String get shortOne => _t('Versi pendek, sepertiga dari soal lengkap.', 'The short paper, a third of the full one.', 'ฉบับสั้น หนึ่งในสามของฉบับเต็ม', 'Đề ngắn, bằng một phần ba đề đầy đủ.');
  String get toFull => _t('Pilih versi lengkap', 'Take the full one', 'เลือกฉบับเต็ม', 'Chọn đề đầy đủ');
  String get toShort => _t('Pilih versi pendek', 'Take the short one', 'เลือกฉบับสั้น', 'Chọn đề ngắn');
  String get ourOwn2 => _t('Soalnya buatan kami, bukan soal resmi.', 'Our own questions, not official ones.', 'ข้อสอบเราเขียนเอง ไม่ใช่ข้อสอบทางการ', 'Câu hỏi do chúng tôi soạn, không phải đề chính thức.');
  String lastTime(int s, int max, String d) => _t('Terakhir $s dari $max, $d.', 'Last time $s of $max, $d.', 'ครั้งก่อน $s จาก $max, $d', 'Lần trước $s/$max, $d.');
  String get startsYou => _t('Kamu mulai belajar dari level hasil tes ini.', 'You start learning at the level this test finds.', 'คุณจะเริ่มเรียนจากระดับที่ทดสอบได้', 'Bạn bắt đầu học từ cấp mà bài này tìm ra.');
  String get ptPick => _t('Pilih arti dan susun kalimat', 'Pick meanings, build sentences', 'เลือกความหมาย เรียงประโยค', 'Chọn nghĩa và xếp câu');
  String get ptPickD => _t('Makin sering benar, makin sulit', 'The more you get right, the harder it gets', 'ยิ่งตอบถูก ยิ่งยากขึ้น', 'Càng đúng nhiều càng khó');
  String get ptEar => _t('Dengar, pilih artinya', 'Listen, pick the meaning', 'ฟังแล้วเลือกความหมาย', 'Nghe rồi chọn nghĩa');
  String get ptType => _t('Ketik pinyin', 'Type the pinyin', 'พิมพ์พินอิน', 'Gõ pinyin');
  String get ptClock => _t(
    'Tiap soal ada batas waktunya. “Tidak tahu” dan waktu habis dihitung salah.',
    'Every question has a time limit. “Don’t know” and running out of time count as wrong.',
    'ทุกข้อมีเวลาจำกัด “ไม่รู้” และหมดเวลานับว่าผิด',
    'Câu nào cũng có giới hạn thời gian. “Không biết” và hết giờ tính là sai.',
  );
  String get ptOnce => _t(
    'Boleh diulang sekali dalam 14 hari. Setelah itu kamu naik lewat terobosan.',
    'You can retake it once within 14 days. After that you move up by breakthrough.',
    'สอบซ้ำได้หนึ่งครั้งภายใน 14 วัน หลังจากนั้นเลื่อนขั้นด้วยการทะลวงขั้น',
    'Được làm lại một lần trong 14 ngày. Sau đó bạn lên cấp bằng đột phá.',
  );
  String toRealm(String r) => _t('menuju $r', 'on to $r', 'สู่ $r', 'tiến tới $r');
  String passRule(int c) => _t(
    'Lulus kalau $c% benar, dan 70% di tiap bagian.',
    'Pass with $c% right, and 70% in every part.',
    'ผ่านเมื่อถูก $c% และทุกส่วนอย่างน้อย 70%',
    'Qua khi đúng $c%, và mỗi phần đúng 70%.',
  );
  String get oneAWeek => _t(
    'Seminggu sekali. Keluar setelah 10 soal tetap dihitung.',
    'Once a week. Leaving after 10 questions still counts.',
    'สัปดาห์ละครั้ง ออกหลังทำ 10 ข้อก็นับ',
    'Mỗi tuần một lần. Thoát sau 10 câu vẫn tính.',
  );
  String get endScore => _t('Nilai muncul di akhir.', 'The result comes at the end.', 'ผลจะแสดงตอนท้าย', 'Kết quả hiện ở cuối.');
  String get makeupT => _t('Terobosan susulan', 'Make-up breakthrough', 'ทะลวงขั้นชดเชย', 'Đột phá bù');
  String pairsDone(int n, int all) => _t('$n dari $all pasangan lulus', '$n of $all pairs passed', 'ผ่าน $n จาก $all คู่', 'Đạt $n/$all cặp');
  String get earSay => _t('Dengarkan, lalu pilih yang kamu dengar.', 'Listen, then pick what you heard.', 'ฟังแล้วเลือกคำที่ได้ยิน', 'Nghe rồi chọn từ bạn nghe được.');
  String get earRule => _t('Satu pasangan lulus setelah benar di 3 hari berbeda.', 'A pair is passed once it is right on 3 different days.', 'คู่หนึ่งผ่านเมื่อถูกใน 3 วันที่ต่างกัน', 'Một cặp đạt khi đúng trong 3 ngày khác nhau.');
  String get toneRow => _t('Nada dua suku kata', 'Tones of two syllables', 'วรรณยุกต์สองพยางค์', 'Thanh điệu hai âm tiết');
  String get dkRow => _t('Tulis kalimat yang kamu dengar', 'Write the sentence you hear', 'เขียนประโยคที่ได้ยิน', 'Viết câu bạn nghe được');
  String get dataSay => _t('Yang dihapus tidak bisa kembali. Cadangkan dulu.', 'What you delete does not come back. Back up first.', 'ลบแล้วเอาคืนไม่ได้ สำรองข้อมูลก่อน', 'Đã xóa thì không lấy lại được. Hãy sao lưu trước.');
  String get backupNow => _t('Cadangkan sekarang', 'Back up now', 'สำรองข้อมูลตอนนี้', 'Sao lưu ngay');
  String get backupNone => _t('Belum pernah dicadangkan', 'Never backed up', 'ยังไม่เคยสำรอง', 'Chưa sao lưu lần nào');
  String get deleteT => _t('Hapus', 'Delete', 'ลบ', 'Xóa');
  String get redoLevel => _t('Mulai ulang satu level', 'Restart one level', 'เริ่มระดับหนึ่งใหม่', 'Học lại một cấp');
  String get redoLevelD => _t('Kata di level itu kembali ke awal', 'The words of that level go back to the start', 'คำในระดับนั้นกลับไปเริ่มต้น', 'Các từ của cấp đó trở về ban đầu');
  String get dropLogD => _t('Hafalan kata tetap ada', 'What you know stays', 'คำที่จำได้ยังอยู่', 'Từ đã nhớ vẫn còn');
  String get seeWhat => _t('Kalimat mana yang cocok dengan gambarnya?', 'Which sentence fits the picture?', 'ประโยคไหนตรงกับภาพ', 'Câu nào đúng với bức tranh?');
  String get seeFirst => _t('Lihat dulu artinya', 'See what it means first', 'ดูความหมายก่อน', 'Xem nghĩa trước');
  String get notesT => _t('Catatan lain', 'More numbers', 'ตัวเลขเพิ่มเติม', 'Số liệu khác');
  String get notesD => _t('Tiap jenis soal, jadwal ulangan, riset', 'By question type, review timing, research', 'แยกตามชนิดคำถาม กำหนดทบทวน งานวิจัย', 'Theo loại câu, lịch ôn, nghiên cứu');
}
