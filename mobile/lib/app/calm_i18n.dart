/// 4-language (id, en, th, vi) copy for the screens redrawn in Dec 2026 (Quiz, Chapter Map, HSKK, BCT Home, Laoshi
/// Huhu, Statistics, Study goal). Short sentences, one fact in one place.
library;

import 'speaking_i18n.dart' show spkText;

class CalmCopy {
  final String lang;
  const CalmCopy(this.lang);
  String _t(String id, String en, String th, String vi) => spkText(lang, id, en, th, vi);

  // ---- Quiz
  String get quizAutoT =>
      _t('Lanjut otomatis di Kuis', 'Quiz moves on by itself', 'ควิซไปข้อต่อไปเอง', 'Trắc nghiệm tự sang câu mới');
  String get quizAutoD => _t(
    'Kalau jawabanmu benar, soal berikutnya muncul sendiri',
    'After a right answer the next question comes by itself',
    'ถ้าตอบถูก ข้อต่อไปจะขึ้นมาเอง',
    'Khi bạn trả lời đúng, câu tiếp theo tự hiện ra',
  );
  String get quizHold =>
      _t('Sentuh untuk baca dulu', 'Touch to read first', 'แตะเพื่ออ่านก่อน', 'Chạm để đọc trước');
  String means(String h, String m) =>
      _t('$h artinya $m', '$h means $m', '$h แปลว่า $m', '$h nghĩa là $m');
  String youPicked(String h, String p, String m) => _t(
    'Kamu memilih $h $p, $m',
    'You picked $h $p, $m',
    'คุณเลือก $h $p, $m',
    'Bạn chọn $h $p, $m',
  );

  // ---- Chapter Map
  String chaptersDone(int n, int all, {bool bct = false}) => bct
      ? _t('$n dari $all modul selesai', '$n of $all modules done', 'เสร็จ $n จาก $all โมดูล', 'Xong $n trên $all học phần')
      : _t('$n dari $all bab selesai', '$n of $all chapters done', 'เสร็จ $n จาก $all บท', 'Xong $n trên $all bài');
  String get skipChapter => _t('Tes lewati bab', 'Skip by a test', 'สอบข้ามบท', 'Thi bỏ qua bài');
  String get testOutLine => _t(
    'Sudah tahu isinya? Tes singkat membuka bab ini.',
    'Know it already? A short test opens this chapter.',
    'รู้เนื้อหาแล้ว? ทำแบบทดสอบสั้นๆ เพื่อเปิดบทนี้',
    'Đã biết nội dung? Bài kiểm tra ngắn sẽ mở bài này.',
  );
  String get openChapter => _t('buka isi bab', 'open the chapter', 'เปิดดูเนื้อหาบท', 'mở nội dung bài');

  // ---- HSKK
  String get hubHskk => _t('Soal HSKK', 'HSKK tasks', 'ข้อสอบ HSKK', 'Bài HSKK');
  String get pickLevel => _t('Pilih level', 'Choose a level', 'เลือกระดับ', 'Chọn cấp');
  String get hkStart => _t('Mulai', 'Start', 'เริ่ม', 'Bắt đầu');
  String hkGoOn(int n) => _t('Lanjut soal $n', 'Go on with task $n', 'ทำข้อ $n ต่อ', 'Tiếp câu $n');
  String hkDid(int n, int all) =>
      _t('$n dari $all soal selesai', '$n of $all tasks done', 'เสร็จ $n จาก $all ข้อ', 'Xong $n trên $all câu');

  // ---- BCT Home
  String get level => _t('Level', 'Level', 'ระดับ', 'Cấp');
  String toReview(int n) => _t(
    '$n kata perlu diulang',
    n == 1 ? '1 word to review' : '$n words to review',
    'มี $n คำต้องทบทวน',
    '$n từ cần ôn',
  );
  String newWords(int n) => _t('$n kata baru', n == 1 ? '1 new word' : '$n new words', 'คำใหม่ $n คำ', '$n từ mới');
  String about(int min) => _t('±$min menit', '±$min min', '±$min นาที', '±$min phút');
  String get startPractice => _t('Mulai latihan', 'Start practice', 'เริ่มฝึก', 'Bắt đầu luyện');

  // ---- Study goal
  String minADay(int n) => _t('$n menit sehari', '$n minutes a day', 'วันละ $n นาที', '$n phút mỗi ngày');
  String goalLine(int neu, int rev, int lv, String? done) => _t(
    '$neu kata baru dan $rev ulangan.${done == null ? '' : ' Semua kata HSK $lv selesai $done.'}',
    '$neu new words and $rev reviews.${done == null ? '' : ' All HSK $lv words by $done.'}',
    'คำใหม่ $neu คำ ทบทวน $rev คำ${done == null ? '' : ' ครบทุกคำของ HSK $lv วันที่ $done'}',
    '$neu từ mới và $rev lượt ôn.${done == null ? '' : ' Xong mọi từ HSK $lv vào $done.'}',
  );
  String get paceRest => _t('Porsi, pengingat, hari istirahat', 'Amount, reminder, rest days', 'ปริมาณ การเตือน วันพัก', 'Lượng học, nhắc nhở, ngày nghỉ');
  String get paceAuto => _t('Porsi otomatis', 'Amount set for you', 'จัดปริมาณให้อัตโนมัติ', 'Lượng học tự động');
  String get noRest => _t('tanpa hari istirahat', 'no rest days', 'ไม่มีวันพัก', 'không có ngày nghỉ');
  String restOn(List<String> d) =>
      _t('istirahat ${d.join(' dan ')}', 'rest on ${d.join(' and ')}', 'พัก${d.join(' และ ')}', 'nghỉ ${d.join(' và ')}');
  String get saveGoal => _t('Simpan tujuan', 'Save goal', 'บันทึกเป้าหมาย', 'Lưu mục tiêu');

  // ---- Statistics
  String dueToday(int n) => _t(
    '$n kata perlu diulang hari ini',
    n == 1 ? '1 word to review today' : '$n words to review today',
    'วันนี้มี $n คำต้องทบทวน',
    'Hôm nay có $n từ cần ôn',
  );
  String get dueNone => _t('Tidak ada yang perlu diulang hari ini', 'Nothing to review today', 'วันนี้ไม่มีคำต้องทบทวน', 'Hôm nay không có từ cần ôn');
  String get reviewNow => _t('Ulang sekarang', 'Review now', 'ทบทวนเลย', 'Ôn ngay');
  String get memoryT => _t('Seberapa kuat ingatanmu', 'How strong your memory is', 'ความจำของคุณแข็งแค่ไหน', 'Trí nhớ của bạn vững đến đâu');
  String get kKnown => _t('kata masih ingat', 'words still known', 'คำที่ยังจำได้', 'từ còn nhớ');
  String get kRight => _t('jawaban benar', 'answers right', 'ตอบถูก', 'câu đúng');
  String get kDays => _t('hari beruntun', 'days in a row', 'วันติดต่อกัน', 'ngày liên tiếp');
  String get whereT => _t('Sampai mana kamu', 'How far you are', 'คุณมาถึงไหนแล้ว', 'Bạn đã đi tới đâu');
  String get whereD => _t('Penguasaan kata di tiap level', 'Word mastery in each level', 'ความเชี่ยวชาญคำในแต่ละระดับ', 'Mức nắm từ ở mỗi cấp');
  String get moreD => _t('Hari belajar, jawaban benar, peta kata', 'Study days, right answers, word map', 'วันที่เรียน คำตอบที่ถูก แผนที่คำ', 'Ngày học, câu đúng, bản đồ từ');
  String get dataWarn => _t(
    'Yang dihapus di sini tidak bisa dikembalikan. Buat cadangan dulu kalau ragu.',
    'What you delete here cannot be undone. Make a backup first if you are unsure.',
    'สิ่งที่ลบที่นี่กู้คืนไม่ได้ ถ้าไม่แน่ใจให้สำรองข้อมูลก่อน',
    'Những gì xóa ở đây không thể khôi phục. Nếu chưa chắc, hãy sao lưu trước.',
  );
  String get dataT => _t('Kelola data belajar', 'Manage study data', 'จัดการข้อมูลการเรียน', 'Quản lý dữ liệu học');
  String get dataD => _t('Mulai ulang satu level, hapus riwayat', 'Restart a level, delete history', 'เริ่มระดับใหม่ ลบประวัติ', 'Học lại một cấp, xóa lịch sử');

  // ---- a round on its way
  String reads(String h, String py) => _t('$h dibaca $py', '$h is read $py', '$h อ่านว่า $py', '$h đọc là $py');
  String youPickedTone(String py) => _t('Kamu memilih $py', 'You picked $py', 'คุณเลือก $py', 'Bạn chọn $py');
  String toneN(int n) => n > 4
      ? _t('nada netral', 'neutral tone', 'เสียงเบา', 'thanh nhẹ')
      : _t('nada $n', 'tone $n', 'เสียง $n', 'thanh $n');
  String get leaveT => _t('Keluar dari latihan ini?', 'Leave this practice?', 'ออกจากแบบฝึกนี้ไหม', 'Rời bài luyện này?');
  String leaveD(int n) => _t(
    'Masih ada $n soal. Jawaban yang sudah masuk tetap tersimpan.',
    '${n == 1 ? '1 question is' : '$n questions are'} left. The answers you gave are kept.',
    'ยังเหลืออีก $n ข้อ คำตอบที่ทำไปแล้วบันทึกไว้แล้ว',
    'Còn $n câu. Các câu đã trả lời vẫn được lưu.',
  );
  /// a widget was tapped while a test, a lesson or a talk is on its way
  String get leaveBusy => _t(
    'Masih ada yang berjalan. Kalau pindah sekarang, bagian yang belum selesai tidak tersimpan.',
    'Something is still under way. If you leave now, the unfinished part is not saved.',
    'ยังมีสิ่งที่ทำค้างอยู่ ถ้าออกตอนนี้ ส่วนที่ยังไม่เสร็จจะไม่ถูกบันทึก',
    'Bạn đang làm dở. Nếu rời đi bây giờ, phần chưa xong sẽ không được lưu.',
  );
  String get leaveStay => _t('Lanjutkan latihan', 'Keep going', 'ทำต่อ', 'Luyện tiếp');
  String get leaveGo => _t('Keluar', 'Leave', 'ออก', 'Rời đi');
}
