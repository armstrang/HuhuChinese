/// 4-language copy (id, en, th, vi) of Huhu Laoshi's pages: the finding, its proof, the practice, the answers, what came
/// of it. Short, plain, one fact in one place.
library;

import 'laoshi_coach.dart' show CoachCause, CoachPair, CoachPart, CoachPartKind, CoachResult;
import 'speaking_i18n.dart' show spkText;

class CoachCopy {
  final String lang;
  const CoachCopy(this.lang);
  String _t(String id, String en, String th, String vi) => spkText(lang, id, en, th, vi);

  // ---- the head
  String finding(CoachCause c, {int ta = 0, int tb = 0, String a = '', String b = ''}) => switch (c) {
    CoachCause.tone =>
      ta == tb || ta < 1 || tb < 1
          ? _t('Nada kata-kata ini masih sering tertukar.', 'You still mix up the tones of these words.', 'คุณยังสับสนเสียงวรรณยุกต์ของคำเหล่านี้', 'Bạn vẫn hay nhầm thanh điệu của những từ này.')
          : _t(
              'Kamu masih menukar nada $ta dan nada $tb.',
              'You still mix up tone $ta and tone $tb.',
              'คุณยังสับสนเสียง $ta กับเสียง $tb',
              'Bạn vẫn nhầm thanh $ta và thanh $tb.',
            ),
    CoachCause.initial || CoachCause.finale => _t(
      'Kamu masih menukar bunyi $a dan $b.',
      'You still mix up the sounds $a and $b.',
      'คุณยังสับสนเสียง $a กับ $b',
      'Bạn vẫn nhầm âm $a và $b.',
    ),
    CoachCause.shape => _t(
      'Kamu masih menukar hanzi yang mirip.',
      'You still mix up look-alike characters.',
      'คุณยังสับสนตัวอักษรจีนที่คล้ายกัน',
      'Bạn vẫn nhầm những chữ Hán giống nhau.',
    ),
  };
  String proofLine(int n, int total, int days) => _t(
    '$n dari $total jawaban salahmu ${period(days)} karena ini.',
    '$n of your $total wrong answers ${period(days)} came from this.',
    '$n จาก $total ข้อที่ตอบผิด${period(days)}มาจากเรื่องนี้',
    '$n trong $total câu sai ${period(days)} là do lỗi này.',
  );
  String period(int days) => days <= 7
      ? _t('minggu ini', 'this week', 'ในสัปดาห์นี้', 'tuần này')
      : (days <= 14
            ? _t('dua minggu ini', 'in two weeks', 'ในสองสัปดาห์นี้', 'trong hai tuần')
            : _t('bulan ini', 'this month', 'ในเดือนนี้', 'tháng này'));
  String get seeProof => _t('Lihat bukti', 'See the proof', 'ดูหลักฐาน', 'Xem bằng chứng');
  String get headNew => _t(
    'Kita mulai pelan-pelan. Aku belum mengenal cara belajarmu.',
    'We start slowly. I do not know how you learn yet.',
    'เริ่มแบบค่อยเป็นค่อยไปนะ ฉันยังไม่รู้จักวิธีเรียนของคุณ',
    'Mình bắt đầu từ từ nhé. Mình chưa biết cách học của bạn.',
  );
  String get headFew => _t(
    'Belum ada pola kesalahan. Bagus, teruskan.',
    'No pattern in your mistakes. Good, keep going.',
    'ยังไม่พบรูปแบบข้อผิดพลาด ดีมาก ทำต่อไป',
    'Chưa thấy lỗi nào lặp lại. Tốt lắm, cứ tiếp tục.',
  );
  String get fewLine => _t(
    'Aku melihatnya dari jawaban salahmu. Kalau ada yang berulang, muncul di sini.',
    'I look at your wrong answers. When something repeats, it shows here.',
    'ฉันดูจากข้อที่คุณตอบผิด ถ้ามีเรื่องที่ผิดซ้ำจะแสดงที่นี่',
    'Mình xem các câu bạn trả lời sai. Khi có lỗi lặp lại, nó sẽ hiện ở đây.',
  );
  String get headLight => _t(
    'Hari ini yang ringan saja. Kata yang masih kamu ingat.',
    'Something light today. Words you still know.',
    'วันนี้เอาเบาๆ ก็พอ คำที่คุณยังจำได้',
    'Hôm nay nhẹ thôi. Những từ bạn vẫn còn nhớ.',
  );
  String headBack(int days) => _t(
    'Selamat datang lagi setelah $days hari. Mulai dari yang masih kamu ingat.',
    'Welcome back after $days days. Start with what you still know.',
    'ยินดีต้อนรับกลับหลังจาก $days วัน เริ่มจากคำที่ยังจำได้',
    'Chào mừng bạn trở lại sau $days ngày. Bắt đầu từ những gì bạn còn nhớ.',
  );
  String bctWeak(String topic) => _t(
    'Topik yang paling lemah: $topic.',
    'Your weakest topic: $topic.',
    'หัวข้อที่อ่อนที่สุด: $topic',
    'Chủ đề yếu nhất: $topic.',
  );
  String get bctHead => _t('Ini latihan kerjamu hari ini.', 'Here is your work practice for today.', 'นี่คือแบบฝึกภาษาทำงานของวันนี้', 'Đây là bài luyện công việc hôm nay.');

  // ---- the advice of today: what, and why
  String get adviceToday => _t('Saran hari ini', 'Advice for today', 'คำแนะนำวันนี้', 'Lời khuyên hôm nay');

  /// what the first piece of advice is about, inside a sentence
  String? _focus(CoachPart x) => switch (x.kind) {
    CoachPartKind.weak => _skill(x.weak!.q),
    CoachPartKind.gram => _t('pola ${x.gram!.han}', 'the ${x.gram!.han} pattern', 'รูปประโยค ${x.gram!.han}', 'mẫu câu ${x.gram!.han}'),
    CoachPartKind.cause => _t('kata yang tertukar', 'the words you mix up', 'คำที่สับสน', 'các từ hay nhầm'),
    CoachPartKind.due => _t('kata yang mulai lupa', 'the words that fade', 'คำที่เริ่มลืม', 'các từ sắp quên'),
    CoachPartKind.missed => _t('soal yang pernah salah', 'the questions you missed', 'ข้อที่เคยผิด', 'các câu từng sai'),
    _ => null,
  };
  String _skill(String q) => switch (q) {
    'l' => _t('mendengar', 'listening', 'การฟัง', 'phần nghe'),
    'c' => _t('melengkapi kalimat', 'completing sentences', 'การเติมประโยค', 'điền câu'),
    'f' => _t('mengingat hanzi', 'recalling characters', 'การจำตัวอักษรจีน', 'nhớ chữ Hán'),
    't' => _t('memahami bacaan', 'reading', 'การอ่าน', 'phần đọc'),
    _ => _t('arti kata', 'word meanings', 'ความหมายของคำ', 'nghĩa của từ'),
  };
  String examToday(String exam) => _t(
        'Ujian $exam hari ini. Ulang yang ringan saja. Semoga lancar!',
        'Your $exam exam is today. Only something light. Good luck!',
        'วันนี้สอบ $exam ทบทวนเบาๆ ก็พอ ขอให้โชคดี!',
        'Hôm nay thi $exam. Ôn nhẹ thôi. Chúc bạn may mắn!',
      );
  String get headRest => _t(
    'Hari ini hari istirahatmu. Kalau mau, cukup yang ringan.',
    'Today is your rest day. If you like, just something light.',
    'วันนี้เป็นวันพักของคุณ ถ้าอยากฝึก เอาแบบเบาๆ ก็พอ',
    'Hôm nay là ngày nghỉ của bạn. Nếu muốn, chỉ cần bài nhẹ.',
  );
  String headExam(String exam, int days, CoachPart first) {
    final f = _focus(first);
    final left = _t(
      'Ujian $exam tinggal $days hari.',
      days == 1 ? 'Your $exam exam is tomorrow.' : 'Your $exam exam is in $days days.',
      'อีก $days วันสอบ $exam',
      'Còn $days ngày nữa là thi $exam.',
    );
    return f == null
        ? '$left ${_t('Ini yang paling penting hari ini.', 'This matters most today.', 'นี่คือสิ่งสำคัญที่สุดวันนี้', 'Đây là điều quan trọng nhất hôm nay.')}'
        : '$left ${_t('Kita kejar $f dulu.', 'First we work on $f.', 'เรามาเน้น$fก่อน', 'Mình tập trung vào $f trước.')}';
  }

  /// the head without an exam near: the first piece of advice in a sentence, null when it has no finding of its own
  String? headOf(CoachPart x) => switch (x.kind) {
    CoachPartKind.weak => _t(
      'Di simulasi, ${_skill(x.weak!.q)} paling sering bikin nilaimu turun.',
      'In the mock exams, ${_skill(x.weak!.q)} costs you the most points.',
      'ในข้อสอบจำลอง ${_skill(x.weak!.q)}ทำให้คุณเสียคะแนนมากที่สุด',
      'Trong đề mô phỏng, ${_skill(x.weak!.q)} làm bạn mất điểm nhiều nhất.',
    ),
    CoachPartKind.gram => _t(
      'Pola ${x.gram!.han} masih sering salah.',
      'The ${x.gram!.han} pattern still goes wrong often.',
      'รูปประโยค ${x.gram!.han} ยังผิดบ่อย',
      'Mẫu câu ${x.gram!.han} vẫn hay sai.',
    ),
    CoachPartKind.missed => _t(
      'Ada soal pelajaran yang perlu kamu coba lagi.',
      'Some lesson questions are waiting for another try.',
      'มีข้อในบทเรียนที่ควรลองใหม่',
      'Có câu trong bài học cần bạn thử lại.',
    ),
    CoachPartKind.revisit => _t(
      'Hari ini waktunya kembali ke satu bab.',
      'Today is the day to go back to a chapter.',
      'วันนี้ถึงเวลากลับไปทบทวนบทหนึ่ง',
      'Hôm nay là lúc quay lại một bài.',
    ),
    _ => null,
  };
  String train(String q) => _t('Latih ${_skill(q)}', 'Practise ${_skill(q)}', 'ฝึก${_skill(q)}', 'Luyện ${_skill(q)}');
  String whyWeak(int pct, int sims) => _t(
    'Benar $pct% di $sims simulasi terakhir.',
    '$pct% right in your last $sims mock exams.',
    'ถูก $pct% ในข้อสอบจำลอง $sims ชุดล่าสุด',
    'Đúng $pct% trong $sims đề mô phỏng gần nhất.',
  );
  String get safeMark => _t('Batas aman 60%', 'Safe mark 60%', 'ระดับปลอดภัย 60%', 'Mức an toàn 60%');
  String pattern(String han) => _t('Pola $han', 'The $han pattern', 'รูปประโยค $han', 'Mẫu câu $han');
  String whyGram(int wrong, int asked) => _t(
    'Salah $wrong dari $asked kali.',
    'Wrong $wrong of $asked times.',
    'ผิด $wrong จาก $asked ครั้ง',
    'Sai $wrong trên $asked lần.',
  );
  String whyPair(CoachCause c, CoachPair p) {
    final n = _t('Tertukar ${p.n} kali.', p.n == 1 ? 'Mixed up once.' : 'Mixed up ${p.n} times.', 'สับสน ${p.n} ครั้ง', 'Nhầm ${p.n} lần.');
    final d = switch (c) {
      CoachCause.tone => _t('Bunyinya sama, nadanya beda.', 'Same sound, another tone.', 'เสียงเดียวกัน ต่างวรรณยุกต์', 'Cùng âm, khác thanh.'),
      CoachCause.initial => _t('Bunyi awalnya mirip.', 'The first sounds are close.', 'เสียงต้นคล้ายกัน', 'Âm đầu gần giống.'),
      CoachCause.finale => _t('Bunyi akhirnya mirip.', 'The endings are close.', 'เสียงท้ายคล้ายกัน', 'Âm cuối gần giống.'),
      CoachCause.shape => _t('Hanzinya mirip.', 'The characters look alike.', 'ตัวอักษรคล้ายกัน', 'Chữ gần giống.'),
    };
    return '$n $d';
  }
  String missedT(int n, int lines) => lines >= n && n > 0
      ? _t('Ucapkan lagi $n kalimat', n == 1 ? 'Say 1 line again' : 'Say $n lines again', 'พูดอีกครั้ง $n ประโยค', 'Nói lại $n câu')
      : _t('Ulang $n soal pelajaran', n == 1 ? 'Redo 1 lesson question' : 'Redo $n lesson questions', 'ทำข้อในบทเรียนซ้ำ $n ข้อ', 'Làm lại $n câu trong bài');
  String whyMissed(int n, int lines) => lines >= n && n > 0
      ? _t('Waktu itu nilaimu belum 80.', 'They were not at 80 yet.', 'ตอนนั้นยังไม่ถึง 80', 'Lúc đó chưa đạt 80.')
      : _t('Pernah salah waktu belajar bab.', 'You missed them in your chapters.', 'เคยผิดตอนเรียนบท', 'Từng sai khi học bài.');
  String revisitT(String chapter) => _t('Kembali ke $chapter', 'Back to $chapter', 'กลับไปที่ $chapter', 'Quay lại $chapter');
  String get whyRevisit => _t('Cek apakah masih ingat', 'See whether it stayed', 'ดูว่ายังจำได้ไหม', 'Xem bạn còn nhớ không');
  String get seeIt => _t('Lihat saran Huhu Laoshi', 'See Huhu Laoshi’s advice', 'ดูคำแนะนำของเหล่าซือ', 'Xem lời khuyên của Laoshi');

  // ---- today's practice
  String get today => _t('Latihan hari ini', 'Today’s practice', 'แบบฝึกวันนี้', 'Bài luyện hôm nay');
  String get minutes => _t('menit', 'min', 'นาที', 'phút');
  String min(int n) => _t('$n mnt', '$n min', '$n นาที', '$n phút');
  String start(int n) => _t('Mulai latihan $n menit', 'Start $n minutes', 'เริ่มฝึก $n นาที', 'Bắt đầu $n phút');
  String tellApart(String a, String b) =>
      _t('Bedakan $a dan $b', 'Tell $a from $b', 'แยก $a กับ $b', 'Phân biệt $a và $b');
  String get whyCause => _t('Kesalahan yang paling sering', 'Your most frequent mistake', 'ข้อผิดพลาดที่พบบ่อยที่สุด', 'Lỗi hay gặp nhất');
  String get whyOther => _t('Dengan cara lain dari kemarin', 'In another way this time', 'ใช้วิธีใหม่ในครั้งนี้', 'Lần này theo cách khác');
  String review(int n) => _t('Ulang $n kata', n == 1 ? 'Review 1 word' : 'Review $n words', 'ทบทวน $n คำ', 'Ôn $n từ');
  String get whyDue => _t('Sudah waktunya diulang', 'Their time has come', 'ถึงเวลาทบทวนแล้ว', 'Đã đến lúc ôn');
  String get whySoon => _t('Besok sebagian mulai lupa', 'Tomorrow some start to fade', 'พรุ่งนี้บางคำจะเริ่มลืม', 'Ngày mai một số từ bắt đầu phai');
  String whyHeavy(String day, int n) => _t(
    '$day ada $n kata, kita cicil dari sekarang',
    '$day brings $n words, so we start now',
    '$day มี $n คำ ทยอยทำตั้งแต่วันนี้',
    '$day có $n từ, mình làm dần từ bây giờ',
  );
  /// 1 = Monday … 7 = Sunday
  String day(int wd) => switch (wd) {
    1 => _t('Senin', 'Monday', 'วันจันทร์', 'Thứ Hai'),
    2 => _t('Selasa', 'Tuesday', 'วันอังคาร', 'Thứ Ba'),
    3 => _t('Rabu', 'Wednesday', 'วันพุธ', 'Thứ Tư'),
    4 => _t('Kamis', 'Thursday', 'วันพฤหัสบดี', 'Thứ Năm'),
    5 => _t('Jumat', 'Friday', 'วันศุกร์', 'Thứ Sáu'),
    6 => _t('Sabtu', 'Saturday', 'วันเสาร์', 'Thứ Bảy'),
    _ => _t('Minggu', 'Sunday', 'วันอาทิตย์', 'Chủ nhật'),
  };
  String get easyT => _t('Ulang 5 kata yang masih kamu ingat', 'Review 5 words you still know', 'ทบทวน 5 คำที่ยังจำได้', 'Ôn 5 từ bạn vẫn nhớ');
  String get easyWhy => _t('Tanpa kata baru', 'No new words', 'ไม่มีคำใหม่', 'Không có từ mới');
  String goOn(String chapter) => _t('Lanjut $chapter', 'Go on with $chapter', 'เรียนต่อ $chapter', 'Học tiếp $chapter');
  String get whyLesson => _t('Pelajaran di Peta Bab', 'Your lesson on the Chapter Map', 'บทเรียนในแผนที่บท', 'Bài học trên Bản đồ bài');
  String get startNow => _t('Mulai latihan', 'Start', 'เริ่มฝึก', 'Bắt đầu');
  String get easier => _t('Lebih ringan', 'Lighter', 'เบาลง', 'Nhẹ hơn');
  String get usual => _t('Porsi biasa', 'As usual', 'แบบปกติ', 'Như thường');
  String get lighter => _t('Lagi lelah, buat lebih ringan', 'Tired today, make it lighter', 'วันนี้เหนื่อย ขอเบาลง', 'Hôm nay mệt, cho nhẹ hơn');
  String get normal => _t('Aku kuat, kembali ke porsi biasa', 'I am fine, back to the usual', 'ไหวอยู่ กลับไปแบบปกติ', 'Mình ổn, trở lại như thường');
  String get placeT => _t('Tes penempatan', 'Placement test', 'แบบทดสอบวัดระดับ', 'Bài kiểm tra xếp lớp');

  // ---- ask, results, the rest
  String get ask => _t('Tanya Huhu Laoshi', 'Ask Huhu Laoshi', 'ถามเหล่าซือ', 'Hỏi Laoshi');
  String get qForget => _t('Kenapa cepat lupa?', 'Why do I forget?', 'ทำไมลืมเร็ว?', 'Sao mau quên?');
  String qReady(int l) => _t('Siap HSK $l?', 'Ready for HSK $l?', 'พร้อม HSK $l ไหม?', 'Sẵn sàng HSK $l?');
  String get qFive => _t('Kalau cuma 5 menit sehari?', 'What if I have 5 minutes a day?', 'ถ้ามีแค่วันละ 5 นาที?', 'Nếu chỉ có 5 phút mỗi ngày?');
  String get qMore => _t('Lainnya', 'More', 'อื่นๆ', 'Khác');
  String get qMock => _t('Coba simulasi ujian', 'Try a mock exam', 'ลองข้อสอบจำลอง', 'Thử đề mô phỏng');
  String get follow => _t('Pertanyaan lanjutan', 'More questions', 'คำถามต่อ', 'Câu hỏi tiếp');
  String get otherTrouble => _t('Kendala lain', 'Something else', 'ปัญหาอื่น', 'Vấn đề khác');
  String get resultT => _t('Hasil saranku', 'What my advice did', 'ผลจากคำแนะนำ', 'Kết quả lời khuyên');
  String resultLine(CoachCause c, int a, int b) => _t(
    '${causeName(c)}: dari $a% jadi $b% benar',
    '${causeName(c)}: from $a% to $b% right',
    '${causeName(c)}: ถูกจาก $a% เป็น $b%',
    '${causeName(c)}: từ $a% lên $b% đúng',
  );
  String get mirrorT => _t('Cermin belajar', 'Study mirror', 'กระจกการเรียน', 'Gương học tập');
  String get mirrorD => _t('Bagian yang kuat dan yang lemah', 'What is strong and what is weak', 'ส่วนที่แข็งและส่วนที่อ่อน', 'Phần mạnh và phần yếu');
  String get wordsT => _t('Kata yang sering salah', 'Words you often miss', 'คำที่ผิดบ่อย', 'Từ hay sai');
  String get wordsD => _t('Kenapa tertukar dan cara melatihnya', 'Why they get mixed up and how to train them', 'ทำไมถึงสับสนและวิธีฝึก', 'Vì sao nhầm và cách luyện');
  String get toolsT => _t('Alat latihan', 'Practice tools', 'เครื่องมือฝึก', 'Công cụ luyện tập');
  String toolsD(int n, int all) => _t('$all fitur aplikasi, $n sudah dicoba', '$all features, $n tried', '$all ฟีเจอร์ ลองแล้ว $n', '$all tính năng, đã thử $n');

  // ---- the proof
  String get proofT => _t('Bukti dari jawabanmu', 'Proof from your answers', 'หลักฐานจากคำตอบของคุณ', 'Bằng chứng từ câu trả lời');
  String wrongN(int n, int days) => _t(
    '$n jawaban salah ${period(days)}',
    '$n wrong answers ${period(days)}',
    'ตอบผิด $n ข้อ${period(days)}',
    '$n câu sai ${period(days)}',
  );
  String causeName(CoachCause c) => switch (c) {
    CoachCause.tone => _t('Nada tertukar', 'Tones mixed up', 'สับสนวรรณยุกต์', 'Nhầm thanh điệu'),
    CoachCause.initial => _t('Bunyi awal mirip', 'Similar first sounds', 'เสียงต้นคล้ายกัน', 'Âm đầu giống nhau'),
    CoachCause.finale => _t('Bunyi akhir mirip', 'Similar endings', 'เสียงท้ายคล้ายกัน', 'Âm cuối giống nhau'),
    CoachCause.shape => _t('Hanzi mirip', 'Look-alike characters', 'ตัวอักษรคล้ายกัน', 'Chữ giống nhau'),
  };
  String get otherWrong => _t('Tanpa pola', 'No pattern', 'ไม่มีรูปแบบ', 'Không theo mẫu');
  String get mixed => _t('Yang tertukar', 'What got mixed up', 'คำที่สับสน', 'Những từ bị nhầm');
  String get becomes => _t('jadi', 'as', 'เป็น', 'thành');
  String times(int n) => _t('$n kali', n == 1 ? 'once' : '$n times', '$n ครั้ง', '$n lần');
  String get how => _t('Cara membedakannya', 'How to tell them apart', 'วิธีแยก', 'Cách phân biệt');
  String toneHow(int t) => switch (t) {
    1 => _t('Nada 1 tinggi dan rata, seperti menahan satu not.', 'Tone 1 stays high and flat, like holding a note.', 'เสียง 1 สูงและราบ เหมือนลากเสียงโน้ตเดียว', 'Thanh 1 cao và bằng, như giữ một nốt nhạc.'),
    2 => _t('Nada 2 naik, seperti bertanya "Hah?"', 'Tone 2 rises, like asking "What?"', 'เสียง 2 ไต่ขึ้น เหมือนถามว่า "หา?"', 'Thanh 2 đi lên, như hỏi "Hả?"'),
    3 => _t('Nada 3 turun dulu, lalu naik pelan.', 'Tone 3 dips first, then rises slowly.', 'เสียง 3 ลงก่อน แล้วค่อยๆ ขึ้น', 'Thanh 3 xuống trước, rồi lên chậm.'),
    4 => _t('Nada 4 jatuh cepat, seperti menyuruh.', 'Tone 4 falls fast, like an order.', 'เสียง 4 ตกเร็ว เหมือนออกคำสั่ง', 'Thanh 4 rơi nhanh, như ra lệnh.'),
    _ => _t('Nada netral pendek dan ringan.', 'The neutral tone is short and light.', 'เสียงเบา สั้นและเบา', 'Thanh nhẹ ngắn và nhẹ.'),
  };
  String get soundHow => _t(
    'Dengar dua-duanya bergantian, lalu ucapkan pelan. Perhatikan letak lidahmu.',
    'Listen to both in turn, then say them slowly. Notice where your tongue is.',
    'ฟังทั้งสองคำสลับกัน แล้วพูดช้าๆ สังเกตตำแหน่งลิ้น',
    'Nghe hai từ luân phiên rồi nói chậm. Để ý vị trí lưỡi.',
  );
  String get shapeHow => _t(
    'Cari satu bagian yang berbeda, lalu hafalkan bagian itu saja.',
    'Find the one part that differs and remember just that part.',
    'หาส่วนที่ต่างกันส่วนเดียว แล้วจำเฉพาะส่วนนั้น',
    'Tìm phần khác nhau duy nhất rồi chỉ nhớ phần đó.',
  );
  String trainPairs(int n) => _t(
    n == 1 ? 'Latih pasangan ini' : 'Latih $n pasang ini',
    n == 1 ? 'Practise this pair' : 'Practise these $n pairs',
    n == 1 ? 'ฝึกคู่นี้' : 'ฝึก $n คู่นี้',
    n == 1 ? 'Luyện cặp này' : 'Luyện $n cặp này',
  );
  String get notMine => _t('Bukan ini masalahku', 'This is not my problem', 'ไม่ใช่ปัญหาของฉัน', 'Đây không phải vấn đề của tôi');
  String get notMineOk => _t('Oke, aku cari yang lain', 'All right, I will look for something else', 'โอเค ฉันจะหาเรื่องอื่น', 'Được, mình sẽ tìm điều khác');

  // ---- answers
  String get reading => _t('Membaca', 'Reading', 'การอ่าน', 'Đọc');
  String get writing => _t('Menulis', 'Writing', 'การเขียน', 'Viết');
  String get listening => _t('Mendengar', 'Listening', 'การฟัง', 'Nghe');
  String readyV(bool ok, int? days) => ok
      ? _t('Siap. Jaga ritmenya.', 'Ready. Keep your rhythm.', 'พร้อมแล้ว รักษาจังหวะไว้', 'Sẵn sàng rồi. Giữ nhịp nhé.')
      : (days != null && days >= 0 && days < 14
            ? _t('Belum, dan waktunya mepet.', 'Not yet, and time is short.', 'ยังไม่พร้อม และเวลาเหลือน้อย', 'Chưa, và thời gian gấp rồi.')
            : (days != null && days >= 14
                  ? _t('Belum, tapi masih sempat.', 'Not yet, but there is time.', 'ยังไม่พร้อม แต่ยังมีเวลา', 'Chưa, nhưng vẫn còn kịp.')
                  : _t('Belum. Masih ada yang tertinggal.', 'Not yet. Something lags behind.', 'ยังไม่พร้อม ยังมีส่วนที่ตามไม่ทัน', 'Chưa. Vẫn còn phần bị tụt.')));
  String examIn(int d) => _t('Ujianmu $d hari lagi.', d == 1 ? 'Your exam is tomorrow.' : 'Your exam is in $d days.', 'อีก $d วันสอบ', 'Còn $d ngày nữa là thi.');
  String behind(List<String> s) => _t(
    'Yang tertinggal: ${s.join(', ').toLowerCase()}.',
    'Behind: ${s.join(', ').toLowerCase()}.',
    'ส่วนที่ยังตามไม่ทัน: ${s.join(', ')}',
    'Phần còn tụt: ${s.join(', ').toLowerCase()}.',
  );
  String readyNote(int l) => _t(
    'Berapa persen kata HSK $l yang kamu kuasai. Garis tegak: 60%, batas aman.',
    'The share of HSK $l words you hold. Upright line: 60%, the safe mark.',
    'สัดส่วนคำ HSK $l ที่คุณจำได้ เส้นตั้ง: 60% คือระดับปลอดภัย',
    'Tỉ lệ từ HSK $l bạn nắm được. Vạch đứng: 60%, mức an toàn.',
  );
  String get adviceT => _t('Saranku untuk 3 hari', 'My advice for 3 days', 'คำแนะนำสำหรับ 3 วัน', 'Lời khuyên cho 3 ngày');
  String get advListen => _t('Tambah latihan dengar di latihan harianmu.', 'Add listening to your daily practice.', 'เพิ่มการฝึกฟังในแบบฝึกประจำวัน', 'Thêm luyện nghe vào bài luyện hằng ngày.');
  String get advWrite => _t('Ulangan harianmu ditanya dari arti ke hanzi.', 'Your reviews ask from the meaning to the character.', 'การทบทวนจะถามจากความหมายไปหาตัวอักษร', 'Các câu ôn sẽ hỏi từ nghĩa sang chữ Hán.');
  String get advExam => _t('Tutup latihan harianmu dengan soal ujian.', 'Close your daily practice with exam tasks.', 'ปิดท้ายแบบฝึกประจำวันด้วยข้อสอบ', 'Kết thúc bài luyện mỗi ngày bằng câu hỏi thi.');
  String get advCalm => _t('Berhenti dulu dengan kata baru. Ulang yang ada sampai ringan lagi.', 'Pause new words. Review what you have until it feels light again.', 'หยุดคำใหม่ก่อน ทบทวนคำเดิมจนรู้สึกเบาขึ้น', 'Tạm dừng từ mới. Ôn những từ đã có cho đến khi thấy nhẹ.');
  String get use => _t('Pakai saran ini', 'Use this advice', 'ใช้คำแนะนำนี้', 'Dùng lời khuyên này');
  String get used => _t('Latihanmu sudah kuubah', 'I have changed your practice', 'ปรับแบบฝึกให้แล้ว', 'Mình đã đổi bài luyện của bạn');
  String forgetV(int k) => switch (k) {
    0 => _t('Ulanganmu sering terlambat.', 'Your reviews often come late.', 'คุณทบทวนช้าบ่อยๆ', 'Bạn thường ôn muộn.'),
    1 => _t('Kata barumu datang terlalu cepat.', 'New words come too fast.', 'คำใหม่เข้ามาเร็วเกินไป', 'Từ mới đến quá nhanh.'),
    2 => _t('Sebenarnya ingatanmu bagus.', 'Your memory is actually good.', 'จริงๆ แล้วความจำคุณดี', 'Thật ra trí nhớ của bạn tốt.'),
    _ => _t('Kata-katamu belum cukup diulang.', 'Your words need more rounds.', 'คำของคุณยังทบทวนไม่พอ', 'Từ của bạn chưa được ôn đủ.'),
  };
  String forgetD(int k, int known, int late, int fresh, int words) => switch (k) {
    0 => _t('$late kata sudah lewat harinya. Makin lama menunggu, makin banyak yang hilang.', '$late words are past their day. The longer they wait, the more you lose.', '$late คำเลยกำหนดแล้ว ยิ่งรอนาน ยิ่งลืมมาก', '$late từ đã quá ngày. Chờ càng lâu càng quên nhiều.'),
    1 => _t('$fresh kata baru dalam 7 hari. Kata lama belum sempat menempel.', '$fresh new words in 7 days. The old ones had no time to settle.', 'คำใหม่ $fresh คำใน 7 วัน คำเก่ายังไม่ทันติด', '$fresh từ mới trong 7 ngày. Từ cũ chưa kịp bám.'),
    2 => _t('Kamu masih ingat $known% dari $words kata. Yang terasa lupa biasanya kata yang sama.', 'You still know $known% of $words words. What feels forgotten is usually the same few.', 'คุณยังจำได้ $known% จาก $words คำ ที่รู้สึกลืมมักเป็นคำเดิมๆ', 'Bạn vẫn nhớ $known% trong $words từ. Thứ hay quên thường là vài từ quen.'),
    _ => _t('Kamu masih ingat $known% dari $words kata. Beberapa menit tiap hari sudah menaikkannya.', 'You still know $known% of $words words. A few minutes a day lift it.', 'คุณยังจำได้ $known% จาก $words คำ แค่วันละไม่กี่นาทีก็เพิ่มได้', 'Bạn vẫn nhớ $known% trong $words từ. Vài phút mỗi ngày sẽ nâng lên.'),
  };
  String get stillKnown => _t('Masih ingat', 'Still known', 'ยังจำได้', 'Vẫn nhớ');
  String get pastDay => _t('Lewat harinya', 'Past their day', 'เลยกำหนด', 'Quá ngày');
  String get newWeek => _t('Baru, 7 hari', 'New, 7 days', 'คำใหม่ 7 วัน', 'Từ mới 7 ngày');
  String words(int n) => _t('$n kata', n == 1 ? '1 word' : '$n words', '$n คำ', '$n từ');
  String fiveV(int k) => switch (k) {
    0 => _t('Cukup, dan masih bisa menambah.', 'Enough, with room for more.', 'พอ และยังเพิ่มได้อีก', 'Đủ, và còn học thêm được.'),
    1 => _t('Cukup untuk menjaga, belum untuk menambah.', 'Enough to keep, not to grow.', 'พอสำหรับรักษา แต่ยังไม่พอเพิ่ม', 'Đủ để giữ, chưa đủ để thêm.'),
    _ => _t('Belum cukup. Sebagian akan terlupa.', 'Not enough. Some will fade.', 'ยังไม่พอ บางส่วนจะลืม', 'Chưa đủ. Một phần sẽ quên.'),
  };
  String fiveD(int fits, int needs) => _t(
    '5 menit muat sekitar $fits soal. Minggu ini kamu butuh sekitar $needs soal sehari.',
    '5 minutes hold about $fits questions. This week you need about $needs a day.',
    '5 นาทีทำได้ราว $fits ข้อ สัปดาห์นี้คุณต้องทำราว $needs ข้อต่อวัน',
    '5 phút làm được khoảng $fits câu. Tuần này bạn cần khoảng $needs câu mỗi ngày.',
  );
  String get fits => _t('Muat dalam 5 menit', 'Fit in 5 minutes', 'ทำได้ใน 5 นาที', 'Vừa trong 5 phút');
  String get needs => _t('Dibutuhkan sehari', 'Needed a day', 'ที่ต้องทำต่อวัน', 'Cần mỗi ngày');
  String qs(int n) => _t('$n soal', n == 1 ? '1 question' : '$n questions', '$n ข้อ', '$n câu');
  String get useFive => _t('Pakai 5 menit sehari', 'Use 5 minutes a day', 'ใช้วันละ 5 นาที', 'Dùng 5 phút mỗi ngày');
  String get fiveAdv => _t('Yang paling penting ditanya dulu, jadi 5 menit tetap berguna.', 'The most important come first, so 5 minutes still count.', 'เรื่องสำคัญมาก่อน 5 นาทีจึงคุ้มค่า', 'Câu quan trọng nhất hỏi trước, nên 5 phút vẫn có ích.');

  // ---- after the practice
  String doneOf(CoachResult x) {
    if (x.solved) return _t('Masalah ini sudah beres', 'This one is solved', 'เรื่องนี้แก้ได้แล้ว', 'Vấn đề này đã xong');
    if (x.changed) return _t('Cara ini belum membantu', 'This way has not helped yet', 'วิธีนี้ยังไม่ช่วย', 'Cách này chưa giúp được');
    if (x.cause != null) {
      if (x.better) return _t('Ada kemajuan', 'You are getting there', 'มีความก้าวหน้า', 'Có tiến bộ');
      if (x.worse) return _t('Hari ini lebih sulit', 'Harder today', 'วันนี้ยากกว่าเดิม', 'Hôm nay khó hơn');
      if (x.strong) return _t('Masih kuat', 'Still strong', 'ยังแม่นอยู่', 'Vẫn vững');
    }
    return _t('Latihan selesai', 'Practice done', 'ฝึกเสร็จแล้ว', 'Luyện xong');
  }
  String get worseD => _t('Wajar. Kita ulang pelan-pelan', 'That happens. We go over it again', 'เป็นเรื่องปกติ เราจะค่อยๆ ทบทวน', 'Chuyện thường. Mình ôn lại từ từ');
  String headDone(int right, int n) => _t(
    'Latihan hari ini beres. $right dari $n benar.',
    'Today’s practice is done. $right of $n right.',
    'แบบฝึกวันนี้เสร็จแล้ว ถูก $right จาก $n ข้อ',
    'Bài hôm nay đã xong. Đúng $right trên $n câu.',
  );
  String headAgain(String a, String b, int right, int n) => _t(
    'Terakhir $a dan $b benar $right dari $n. Kita cek sekali lagi.',
    'Last time $a and $b went $right of $n. One more check.',
    'ครั้งก่อน $a กับ $b ถูก $right จาก $n ข้อ มาเช็กอีกครั้ง',
    'Lần trước $a và $b đúng $right trên $n. Mình kiểm tra lại nhé.',
  );
  String get moreToday => _t('Mau lanjut?', 'Want more?', 'อยากฝึกต่อไหม', 'Muốn luyện thêm?');
  String doneSub(int min) => _t('$min menit selesai', min == 1 ? '1 minute done' : '$min minutes done', 'เสร็จใน $min นาที', 'Xong trong $min phút');
  String get before => _t('Sebelumnya', 'Before', 'ก่อนหน้า', 'Trước đó');
  String get now => _t('Hari ini', 'Today', 'วันนี้', 'Hôm nay');
  String of(int a, int b) => _t('$a dari $b', '$a of $b', '$a จาก $b', '$a trên $b');
  String reviewed(int n) => _t('$n kata diulang', n == 1 ? '1 word reviewed' : '$n words reviewed', 'ทบทวน $n คำ', 'Đã ôn $n từ');
  String reviewedD(int ok, String? miss) => miss == null
      ? _t('Semua masih kamu ingat', 'You still know them all', 'จำได้ทั้งหมด', 'Bạn vẫn nhớ hết')
      : _t('$ok masih ingat, $miss perlu diulang', '$ok still known, $miss needs another look', 'จำได้ $ok, $miss ต้องทบทวน', 'Còn nhớ $ok, $miss cần ôn lại');
  String get nextT => _t('Rencana berikutnya', 'What comes next', 'แผนต่อไป', 'Kế hoạch tiếp theo');
  String onceMore(String a, String b) => _t('$a dan $b sekali lagi', '$a and $b once more', '$a กับ $b อีกครั้ง', '$a và $b thêm lần nữa');
  String get onceMoreD => _t('Supaya tidak lupa lagi', 'So it stays', 'เพื่อไม่ให้ลืมอีก', 'Để không quên nữa');
  String get otherWayD => _t('Dengan cara lain', 'In another way', 'ด้วยวิธีอื่น', 'Theo cách khác');
  String get recheck => _t('Cek ulang', 'Another check', 'ตรวจอีกครั้ง', 'Kiểm tra lại');
  String get recheckD => _t('Kalau muncul lagi, kita latih lagi', 'If it comes back, we train it again', 'ถ้ากลับมาอีก เราจะฝึกใหม่', 'Nếu lặp lại, mình luyện tiếp');
  String get tomorrow => _t('Besok', 'Tomorrow', 'พรุ่งนี้', 'Ngày mai');
  String get inWeek => _t('7 hari', '7 days', '7 วัน', '7 ngày');
  String get dueTomorrowD => _t('Yang waktunya tiba', 'The ones whose time comes', 'คำที่ถึงกำหนด', 'Những từ đến hạn');
  String get finish => _t('Selesai', 'Done', 'เสร็จสิ้น', 'Xong');
  String get later => _t('Nanti saja', 'Later', 'ไว้ทีหลัง', 'Để sau');
}
