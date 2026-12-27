/// 4-language (id, en, th, vi) copy of the flat design (27 Dec 2026): the theme picker, Home's states, the ground's lines.
library;

import 'app.dart' show themeJade, themeTime;
import 'speaking_i18n.dart' show spkText;

class FlatCopy {
  final String lang;
  const FlatCopy(this.lang);
  String _t(String id, String en, String th, String vi) => spkText(lang, id, en, th, vi);

  // ---- the theme
  String get colour => _t('Warna', 'Colour', 'สี', 'Màu');
  String get red => _t('Merah', 'Red', 'แดง', 'Đỏ');
  String get jade => _t('Giok', 'Jade', 'หยก', 'Ngọc');
  String get time => _t('Waktu', 'Time', 'เวลา', 'Thời gian');
  String get auto => _t('Otomatis', 'Automatic', 'อัตโนมัติ', 'Tự động');
  String get light => _t('Terang', 'Light', 'สว่าง', 'Sáng');
  String get dark => _t('Gelap', 'Dark', 'มืด', 'Tối');
  String get black => _t('Pakai hitam saat gelap', 'Black when it is dark', 'ใช้สีดำเมื่อมืด', 'Dùng màu đen khi tối');
  String get autoD => _t(
    'Pagi, sore, dan malam berganti sendiri. Ikut gelap kalau HP-mu dalam mode gelap.',
    'Morning, evening and night change by themselves. Dark too when your phone is in dark mode.',
    'เช้า เย็น และกลางคืนเปลี่ยนเอง และมืดตามเมื่อมือถืออยู่ในโหมดมืด',
    'Sáng, chiều và tối tự thay đổi. Tối theo khi điện thoại ở chế độ tối.',
  );
  String get autoJadeD => _t(
    'Terang di siang hari, gelap di malam hari. Ikut gelap kalau HP-mu dalam mode gelap.',
    'Light by day, dark by night. Dark too when your phone is in dark mode.',
    'สว่างตอนกลางวัน มืดตอนกลางคืน และมืดตามเมื่อมือถืออยู่ในโหมดมืด',
    'Sáng ban ngày, tối ban đêm. Tối theo khi điện thoại ở chế độ tối.',
  );
  String themeName(String th) {
    final c = themeJade(th) ? jade : red;
    final t = switch (themeTime(th)) { 'light' => light, 'dark' => dark, _ => auto };
    return '$c, ${t.toLowerCase()}';
  }

  // ---- Home
  /// Josh, 26 Dec 2026: the bubble says who speaks, the name before the title
  String get imHuhu => 'I’m Huhu Laoshi';
  String get map => _t('Peta', 'Map', 'แผนที่', 'Bản đồ');
  String lessonOf(int n, int all) => _t('Pelajaran $n dari $all', 'Lesson $n of $all', 'บทเรียน $n จาก $all', 'Bài $n trên $all');
  String chapterOf(int n, int all) => _t('Bab $n dari $all', 'Chapter $n of $all', 'บทที่ $n จาก $all', 'Bài $n trên $all');
  String moduleOf(int n, int all) => _t('Modul $n dari $all', 'Module $n of $all', 'โมดูล $n จาก $all', 'Học phần $n trên $all');
  String get studied => _t('Sudah pernah belajar?', 'Studied before?', 'เคยเรียนแล้ว?', 'Đã từng học?');
  String get welcome => _t('Selamat datang!', 'Welcome!', 'ยินดีต้อนรับ!', 'Chào mừng bạn!');
  String get rest => _t('Istirahat dulu ya!', 'Take a rest!', 'พักก่อนนะ!', 'Nghỉ ngơi nhé!');
  String mins(int n) => _t('$n menit', '$n min', '$n นาที', '$n phút');

  // ---- tests
  String get lastScore => _t('Nilai terakhir', 'Last score', 'คะแนนล่าสุด', 'Điểm gần nhất');
  String get noneYet => _t('belum ada', 'none yet', 'ยังไม่มี', 'chưa có');
  String get shortBtn => _t('Pendek', 'Short', 'ฉบับสั้น', 'Đề ngắn');
  String get setDate => _t('Atur tanggal', 'Set the date', 'ตั้งวันที่', 'Đặt ngày');
  String ability(int l) => _t('Kemampuan HSK $l', 'Your HSK $l', 'ความสามารถ HSK $l', 'Năng lực HSK $l');
  String upAt(String? d) => d == null
      ? _t('Naik level di 80%', 'The next level opens at 80%', 'ขึ้นระดับที่ 80%', 'Lên cấp ở 80%')
      : _t('Naik level di 80%, kira-kira $d', 'The next level opens at 80%, around $d', 'ขึ้นระดับที่ 80% ราว $d', 'Lên cấp ở 80%, khoảng $d');
  String weakest(String part) => _t('$part paling lemah. Latih ini dulu.', '$part is the weakest. Train it first.', '$part อ่อนที่สุด ฝึกก่อน', '$part yếu nhất. Luyện phần này trước.');

  // ---- speaking
  String get speak => _t('Bicara', 'Speak', 'พูด', 'Nói');
  String get kinds => _t('Jenis soal', 'Kinds of tasks', 'ประเภทข้อสอบ', 'Loại bài');
  String get nextOne => _t('Soal berikutnya', 'The next task', 'ข้อถัดไป', 'Câu tiếp theo');
  String get nextTalk => _t('Berikutnya, sesuai babmu', 'Next, along your chapters', 'ต่อไปตามบทของคุณ', 'Tiếp theo, theo bài của bạn');
  String allTalks(int lv) => _t('Semua situasi HSK $lv', 'All HSK $lv situations', 'ทุกสถานการณ์ HSK $lv', 'Mọi tình huống HSK $lv');
  String doneOf(int n, int all) => _t('$n dari $all selesai', '$n of $all done', 'เสร็จ $n จาก $all', 'Xong $n trên $all');
  String get doneOne => _t('selesai', 'done', 'เสร็จแล้ว', 'đã xong');

  // ---- statistics
  String get dueT => _t('Perlu diulang hari ini', 'To review today', 'ต้องทบทวนวันนี้', 'Cần ôn hôm nay');
  String wordsN(int n) => _t('$n kata', n == 1 ? '1 word' : '$n words', '$n คำ', '$n từ');
  String strong(String book) => _t('sudah kuat di $book', 'strong in $book', 'แม่นแล้วใน $book', 'đã vững ở $book');
  String patterns(int n, int all) => _t('$n dari $all pola', '$n of $all patterns', '$n จาก $all แบบ', '$n trên $all mẫu');

  // ---- the Chapter Map
  String inside(bool bct) => bct ? _t('Isi modul', 'Inside', 'ดูโมดูล', 'Nội dung') : _t('Isi bab', 'Inside', 'ดูบทนี้', 'Nội dung');
  String get skipModule => _t('Tes lewati modul', 'Skip by a test', 'สอบข้ามโมดูล', 'Thi bỏ qua mô-đun');
  String stepOf(int n, int all) => _t('Langkah $n dari $all', 'Step $n of $all', 'ขั้น $n จาก $all', 'Bước $n trên $all');

  // ---- the home-screen widget
  String inRow(int n) => _t('hari beruntun', n == 1 ? 'day in a row' : 'days in a row', 'วันติดต่อกัน', 'ngày liên tiếp');
  String waiting(int n) => _t('$n kata menunggu', '$n words waiting', 'มี $n คำรออยู่', '$n từ đang chờ');

  // ---- pictures to share
  String get cardDays => _t('hari belajar', 'days studied', 'วันที่เรียน', 'ngày học');
  String get cardSolid => _t('kata kuat', 'strong words', 'คำที่จำแม่น', 'từ vững');
  String get cardWords => _t('dilatih', 'practised', 'คำที่ฝึก', 'từ đã luyện');
  String get becameStrong => _t('kata jadi kuat', 'words grew strong', 'คำจำแม่นขึ้น', 'từ đã vững');
  String get answersRight => _t('jawaban benar', 'answers right', 'ตอบถูก', 'trả lời đúng');
  String get bestSim => _t('simulasi terbaik', 'best simulation', 'จำลองสอบดีสุด', 'thi thử tốt nhất');
  String get newWords => _t('kata baru', 'new words', 'คำใหม่', 'từ mới');

  // ---- sheets
  String newRev(int neu, int rev) => _t('$neu kata baru, $rev ulangan', '$neu new words, $rev reviews', 'คำใหม่ $neu คำ ทบทวน $rev คำ', '$neu từ mới, $rev lượt ôn');
  String doneBy(int lv, String d) => _t('Semua kata HSK $lv selesai $d.', 'All HSK $lv words by $d.', 'ครบทุกคำของ HSK $lv วันที่ $d', 'Xong mọi từ HSK $lv vào $d.');
  String get allU => _t('Semua', 'All', 'ทั้งหมด', 'Tất cả');
  String get tapStone => _t('Ketuk satu titik untuk membaca ceritanya', 'Tap a point to read its story', 'แตะจุดเพื่ออ่านเรื่องราว', 'Chạm một điểm để đọc câu chuyện');
  String get toBreak => _t('Menuju terobosan', 'On the way to the breakthrough', 'สู่การทะลวงขั้น', 'Tiến tới đột phá');
  String get firstOnes => _t('Mulai dari ini', 'Start with these', 'เริ่มจากอันนี้', 'Bắt đầu từ đây');
  String get newest => _t('Terbaru', 'Newest', 'ล่าสุด', 'Mới nhất');
  String lackW(int n) => _t('Kurang $n kata', '$n words to go', 'อีก $n คำ', 'Còn $n từ');
  String lackD(int n) => _t('Kurang $n hari', '$n days to go', 'อีก $n วัน', 'Còn $n ngày');
  String lack(int n) => _t('Kurang $n lagi', '$n to go', 'อีก $n', 'Còn $n');

  // ---- a judged answer, the end of a round
  String get rightS => _t('Benar', 'Right', 'ถูก', 'Đúng');
  String get yourPick => _t('Pilihanmu', 'Your pick', 'คุณเลือก', 'Bạn chọn');
  String rightOf(int n, int all) => _t('$n dari $all benar', '$n of $all right', 'ถูก $n จาก $all', 'Đúng $n trên $all');

  // ---- the Soul Sea and the city
  String outOf(int n, int all) => _t('$n dari $all', '$n of $all', '$n จาก $all', '$n trên $all');
  String towards(int pct, int? lv) =>
      lv == null ? '$pct%' : _t('$pct% menuju HSK $lv', '$pct% to HSK $lv', '$pct% สู่ HSK $lv', '$pct% đến HSK $lv');
  String get notYet => _t('belum', 'not yet', 'ยังไม่มี', 'chưa có');
  String get weakest1 => _t('Paling lemah', 'The weakest', 'อ่อนที่สุด', 'Yếu nhất');
  String get strongest1 => _t('Paling kuat', 'The strongest', 'แข็งแรงที่สุด', 'Mạnh nhất');
  String get five => _t('Lima unsur', 'The five elements', 'ห้าธาตุ', 'Ngũ hành');
  String get untested => _t('Belum dites', 'Not tested yet', 'ยังไม่ได้ทดสอบ', 'Chưa kiểm tra');
  String get statsD => _t('Ingatan, riwayat, peta kata', 'Memory, history, word map', 'ความจำ ประวัติ แผนที่คำ', 'Trí nhớ, lịch sử, bản đồ từ');
  String rankOf(int n, int all) => _t('Pangkat $n dari $all', 'Rank $n of $all', 'ตำแหน่ง $n จาก $all', 'Cấp bậc $n trên $all');
  String buildingOf(int n, int all) => _t('Gedung $n dari $all', 'Building $n of $all', 'อาคาร $n จาก $all', 'Toà nhà $n trên $all');
  String solidOf(int n, int all) => _t('$n dari $all kata', '$n of $all words', '$n จาก $all คำ', '$n trên $all từ');
  String get ledgerD =>
      _t('Kata masuk dan kata memudar', 'Words coming in and fading', 'คำที่เข้ามาและคำที่เริ่มเลือน', 'Từ vào sổ và từ phai dần');
  String get cityAll => _t('Semua jendelanya menyala.', 'Every window is lit.', 'ไฟติดครบทุกหน้าต่างแล้ว', 'Mọi cửa sổ đều sáng đèn.');
  String get cityGo => _t('Latih gedung ini', 'Practise this building', 'ฝึกอาคารนี้', 'Luyện toà nhà này');

  // ---- a test that cannot be taken now, a breakthrough that went through
  String get nextTest => _t('Tes berikutnya', 'The next test', 'สอบครั้งถัดไป', 'Bài thi tiếp theo');
  String get whyWeekly => _t(
    'Satu tes seminggu, supaya ingatanmu sempat tumbuh.',
    'One test a week, so your memory has time to grow.',
    'สัปดาห์ละหนึ่งครั้ง เพื่อให้ความจำมีเวลาเติบโต',
    'Mỗi tuần một bài, để trí nhớ kịp lớn lên.',
  );
  String get seeBreak => _t('Lihat terobosan', 'See the breakthrough', 'ดูการทะลวงขั้น', 'Xem đột phá');
  String get shaky => _t('Ranahmu sedang goyah', 'Your realm is unsteady', 'ขั้นพลังของคุณกำลังสั่นคลอน', 'Cảnh giới của bạn đang lung lay');
  String get shakyD => _t(
    'Ulang dulu kata yang mulai pudar, lalu terobosan terbuka lagi.',
    'Review the words that are fading first, then the breakthrough opens again.',
    'ทบทวนคำที่เริ่มเลือนก่อน แล้วการทะลวงขั้นจะเปิดอีกครั้ง',
    'Ôn lại những từ đang phai trước, rồi đột phá sẽ mở lại.',
  );
}
