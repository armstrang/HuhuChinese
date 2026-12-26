/// Four-language copy (id/en/th/vi) for the XueCi Syllabus & Curriculum Roadmap.
/// Keeps all learner-facing language warm, clear, and free of academic jargon or forbidden labels.
library;

import 'first_i18n.dart';
import 'syllabus_content.dart';

class SyllabusCopy {
  final String lang;
  const SyllabusCopy(this.lang);

  String _t(String id, String en, String th, String vi) => switch (lang) {
    'en' => en,
    'th' => th,
    'vi' => vi,
    _ => id,
  };

  // Navigation & headers
  String get titleHsk => _t('Peta Bab', 'Chapter Map', 'แผนที่บท', 'Bản đồ bài');
  String get titleBct => _t('Kurikulum Bisnis', 'Business Path', 'หลักสูตรธุรกิจ', 'Lộ trình thương mại');
  String get mapBtn => _t('Peta Bab', 'Chapter Map', 'แผนที่บท', 'Bản đồ bài');
  String get stage0Tab => _t('Tahap 0', 'Stage 0', 'ขั้น 0', 'Giai đoạn 0');

  // Phase names (初期 · 中期 · 后期 · 圆满)
  String phaseName(int i) => switch (i) {
    0 => _t('Fase Awal · Pondasi', 'Early Phase · Core', 'ช่วงต้น · พื้นฐาน', 'Giai đoạn đầu · Nền tảng'),
    1 => _t('Fase Tengah · Pola', 'Mid Phase · Patterns', 'ช่วงกลาง · โครงสร้าง', 'Giai đoạn giữa · Mẫu câu'),
    2 => _t('Fase Lanjut · Lancar', 'Late Phase · Fluency', 'ช่วงปลาย · คล่องแคล่ว', 'Giai đoạn sau · Lưu loát'),
    _ => _t('Fase Sempurna · Siap Ujian', 'Peak Phase · Exam Ready', 'ช่วงสมบูรณ์ · พร้อมสอบ', 'Viên mãn · Sẵn sàng thi'),
  };

  String bctPhaseName(int i) => switch (i) {
    0 => _t('Dasar Kantor', 'Office Foundations', 'พื้นฐานออฟฟิศ', 'Cơ bản công sở'),
    1 => _t('Operasional & Jadwal', 'Operations & Schedules', 'งานปฏิบัติการและตาราง', 'Vận hành & Lịch trình'),
    2 => _t('Rapat & Proyek', 'Meetings & Projects', 'การประชุมและโปรเจกต์', 'Họp & Dự án'),
    _ => _t('Negosiasi & Strategi', 'Negotiation & Strategy', 'การเจรจาและกลยุทธ์', 'Đàm phán & Chiến lược'),
  };

  // Home Unified Card
  String get stage0HomeTitle => _t('Langkah pertama', 'First steps', 'ก้าวแรก', 'Những bước đầu tiên');
  String stage0Meta(int done, int total) => _t(
    '$done/$total selesai · ±2 mnt',
    '$done/$total done · ±2 min',
    'สำเร็จ $done/$total · ±2 นาที',
    'Xong $done/$total · ±2 phút',
  );
  String chapterMeta(int done, [int mins = 0]) =>
      _t('$done/3 tuntas', '$done/3 done', 'ผ่าน $done/3', 'Xong $done/3') +
      (mins > 0 ? _t(' · ~$mins mnt', ' · ~$mins min', ' · ~$mins นาที', ' · ~$mins phút') : '');
  /// the chapter page: the lesson's stage to do now, or all of them passed
  String stepAt(int at, int total, String name) => _t(
    'Langkah $at dari $total · $name',
    'Step $at of $total · $name',
    'ขั้น $at จาก $total · $name',
    'Bước $at/$total · $name',
  );
  String stepsAll(int total) => _t('$total langkah selesai', 'All $total steps done', 'ครบ $total ขั้นแล้ว', 'Đã xong $total bước');
  String get trainVocab => _t('Latih kosakata', 'Practise the words', 'ฝึกคำศัพท์', 'Luyện từ vựng');
  String get trainGrammar => _t('Latih tata bahasa', 'Practise the grammar', 'ฝึกไวยากรณ์', 'Luyện ngữ pháp');
  String get trainMission => _t('Misi bicara', 'Speaking mission', 'ภารกิจพูด', 'Nhiệm vụ nói');
  String get trainMissionSub => _t('Pakai dialog ini dengan kata-katamu', 'Use this dialogue in your own words', 'ใช้บทสนทนานี้ด้วยคำของคุณ', 'Dùng hội thoại này theo lời của bạn');
  String shadowLocked(int n) => _t(
    '$n percakapan · terbuka setelah langkah Tiru',
    n == 1 ? '1 conversation · opens after the Repeat step' : '$n conversations · open after the Repeat step',
    '$n บทสนทนา · เปิดหลังขั้นพูดตาม',
    '$n hội thoại · mở sau bước Nhắc lại',
  );

  // 1-Click Direct CTAs
  String ctaStage0(int n) => _t(
    'Mulai Pelajaran 0.$n · Fondasi',
    'Start Lesson 0.$n · Foundation',
    'เริ่มบท 0.$n · พื้นฐาน',
    'Bắt đầu Bài 0.$n · Nền tảng',
  );
  String ctaWords(String chTag, int newW, int revW) => revW > 0
      ? _t('Mulai: $newW Kata $chTag + $revW Ulasan', 'Start: $newW $chTag Words + $revW Review', 'เริ่ม: $newW คำ $chTag + ทบทวน $revW', 'Học: $newW từ $chTag + $revW ôn')
      : _t('Mulai: Kata Inti $chTag', 'Start: $chTag Core Words', 'เริ่ม: คำหลัก $chTag', 'Học: Từ cốt lõi $chTag');
  String ctaGrammar(String chTag) => _t(
    'Lanjut: Pola Kalimat $chTag',
    'Next: $chTag Patterns',
    'ต่อ: โครงสร้างประโยค $chTag',
    'Tiếp: Mẫu câu $chTag',
  );
  String ctaMission(String chTag) => _t(
    'Lanjut: Misi Dialog $chTag',
    'Next: $chTag Dialogue Mission',
    'ต่อ: ภารกิจบทสนทนา $chTag',
    'Tiếp: Nhiệm vụ hội thoại $chTag',
  );
  String ctaNextChapter(String nextTag) => _t(
    'Bab Tuntas · Buka $nextTag',
    'Chapter Done · Open $nextTag',
    'จบบทแล้ว · เปิด $nextTag',
    'Xong bài · Mở $nextTag',
  );
  String get ctaRealmExam => _t(
    'Semua Bab Siap · Ujian Ranah',
    'All Chapters Ready · Realm Exam',
    'พร้อมทุกบท · สอบเลื่อนขั้น',
    'Đủ bài · Thi lên cấp',
  );

  // Stage 0 Lessons
  String get stage0Header => _t('Enam langkah kecil sebelum HSK 1', 'Six small steps before HSK 1', 'หกก้าวเล็ก ๆ ก่อน HSK 1', 'Sáu bước nhỏ trước HSK 1');
  String get stage0Skip => _t('Lewati ke HSK 1', 'Skip to HSK 1', 'ข้ามไป HSK 1', 'Bỏ qua sang HSK 1');

  /// the six small lessons (name, what they teach); their pages are in first_steps.dart
  (String title, String sub) stage0Lesson(int idx) => FirstCopy(lang).lesson(idx);

  // Path & Popover Copy

  String get chestLockedToast => _t('Tuntaskan semua bab fase ini untuk membuka catatannya.', 'Finish this phase\'s chapters to open its note.', 'เรียนจบทุกบทในช่วงนี้เพื่อเปิดเกร็ดวัฒนธรรม', 'Hoàn thành các bài giai đoạn này để mở ghi chú.');

  // 3-Pillar Chapter Detail
  String get bonusStrokeTitle => _t('Bonus Penguat Tulis · Aksara Akar (Opsional)', 'Writing Boost · Root Characters (Optional)', 'เสริมการเขียน · อักษรรากสำคัญ (ไม่บังคับ)', 'Bổ trợ viết · Chữ gốc (Tùy chọn)');
  String bonusStrokeDesc(String chars) => _t(
    'Fokus latih goresan pada aksara paling produktif: $chars. Menguatkan skor Tulis di Lautan Jiwa tanpa mengganjal pembukaan bab.',
    'Focus stroke practice on high-yield root characters: $chars. Boosts your Writing score without blocking chapter unlock.',
    'เน้นฝึกเขียนเฉพาะอักษรรากที่ใช้บ่อย: $chars ช่วยเพิ่มคะแนนการเขียนโดยไม่ขวางการเปิดบทถัดไป',
    'Tập trung viết các chữ gốc năng suất cao: $chars. Tăng điểm Viết mà không chặn mở bài kế tiếp.',
  );
  String get tipL1Label => _t('Catatan Bahasa Ibu', 'Language Note', 'จุดระวังภาษาแม่', 'Lưu ý tiếng mẹ đẻ');
  String get doneChip => _t('Tuntas ✓', 'Done ✓', 'ผ่านแล้ว ✓', 'Xong ✓');

  // Test-Out & Realm Jump

  String get realmExamGateHsk => _t('Ujian Ranah · 圆满', 'Realm Exam · 圆满', 'สอบเลื่อนขั้น · 圆满', 'Thi lên cấp · 圆满');
  String get realmExamGateBct => _t('Ujian Pangkat BCT', 'BCT Rank Exam', 'สอบเลื่อนตำแหน่ง BCT', 'Thi thăng bậc BCT');

  // Huhu Mascot Dialogue on Path

  // Soul Sea / BCT 5-Skill Card
  String get soulCardTitle => _t('Peta Bab & 5 Keterampilan', 'Chapters & 5-Skill Balance', 'หลักสูตรและสมดุล 5 ทักษะ', 'Lộ trình & Cân bằng 5 kỹ năng');
  String soulChaptersStat(int done, int total, String lvTag) => _t(
    '$lvTag · $done/$total bab tuntas',
    '$lvTag · $done/$total chapters mastered',
    '$lvTag · ผ่านแล้ว $done/$total บท',
    '$lvTag · Đạt $done/$total bài',
  );
  String skillName(int i) => switch (i) {
    0 => _t('Dengar · 听', 'Listen · 听', 'ฟัง · 听', 'Nghe · 听'),
    1 => _t('Bicara · 说', 'Speak · 说', 'พูด · 说', 'Nói · 说'),
    2 => _t('Baca · 读', 'Read · 读', 'อ่าน · 读', 'Đọc · 读'),
    3 => _t('Tulis · 写', 'Write · 写', 'เขียน · 写', 'Viết · 写'),
    _ => _t('Tata Bahasa · 语', 'Grammar · 语', 'ไวยากรณ์ · 语', 'Ngữ pháp · 语'),
  };

  // The hand scroll (Dec 2026)
  String chapterN(int n) => _t('Bab $n', 'Chapter $n', 'บทที่ $n', 'Bài $n');
  String moduleN(int n) => _t('Modul $n', 'Module $n', 'โมดูล $n', 'Mô-đun $n');
  String lessonN(int n) => _t('Pelajaran 0.$n', 'Lesson 0.$n', 'บทเรียน 0.$n', 'Bài 0.$n');
  String scrollLabel(String lvTag) => _t(
    'Gulungan $lvTag. Geser ke kiri atau kanan untuk melihat semua bab.',
    '$lvTag scroll. Swipe left or right to see every chapter.',
    'ม้วนภาพ $lvTag เลื่อนซ้ายหรือขวาเพื่อดูทุกบท',
    'Cuộn tranh $lvTag. Vuốt trái hoặc phải để xem mọi bài.',
  );
  String stateSealed() => _t('selesai', 'done', 'เสร็จแล้ว', 'đã xong');
  String stateActive() => _t('sedang dipelajari', 'in progress', 'กำลังเรียน', 'đang học');
  String stateTestOut() => _t('bisa diuji loncat', 'can be tested out', 'สอบข้ามได้', 'có thể thi nhảy');
  String stateLocked() => _t('terkunci', 'locked', 'ล็อกอยู่', 'đang khóa');
  String get againWords => _t('Ulangi kata bab ini', 'Practise these words again', 'ฝึกคำบทนี้อีกครั้ง', 'Ôn lại từ bài này');
  String get openLesson => _t('Buka pelajaran', 'Open the lesson', 'เปิดบทเรียน', 'Mở bài học');
  String get noteLabel => _t('Catatan budaya', 'Culture note', 'เกร็ดวัฒนธรรม', 'Ghi chú văn hóa');
  String get noteLocked => _t('Terbuka setelah fase ini tuntas', 'Opens when this phase is done', 'เปิดเมื่อจบช่วงนี้', 'Mở khi xong giai đoạn này');
  String get gateHsk1 => _t('Gerbang HSK 1', 'Gate to HSK 1', 'ประตูสู่ HSK 1', 'Cổng vào HSK 1');
  String placeAt(String place) => _t('di $place', 'at the $place', 'ที่$place', 'ở $place');

  // Cultural gift notes per phase (0..3)
  (String title, String body) cultureGift(int level, int phase, {bool bct = false}) {
    final p = phase.clamp(0, 3);
    final extra = bct ? (level >= 2 ? bctBCulture : null) : hskCulture[level];
    if (extra != null) return (pickLang(extra[p].title, lang), pickLang(extra[p].body, lang));
    if (bct) {
      return switch (phase) {
        0 => (
          _t('Etika Kartu Nama (名片礼仪)', 'Business Card Etiquette (名片礼仪)', 'มารยาทการยื่นนามบัตร (名片礼仪)', 'Nghi thức trao danh thiếp (名片礼仪)'),
          _t('Saat menerima atau memberi kartu nama di Tiongkok, gunakan kedua tangan dengan tulisan menghadap penerima, lalu baca sejenak sebelum menyimpannya.',
             'Give and receive business cards with both hands facing the recipient, and take a moment to read it before putting it away.',
             'ยื่นและรับนามบัตรด้วยสองมือ หันด้านข้อความหาอีกฝ่าย และอ่านสักครู่ก่อนเก็บอย่างสุภาพ',
             'Trao và nhận danh thiếp bằng hai tay, hướng chữ về phía đối tác và đọc qua trước khi cất.'),
        ),
        1 => (
          _t('Sapaan Jabatan (称呼礼节)', 'Title-First Addressing (称呼礼节)', 'การเรียกชื่อตามตำแหน่ง (称呼礼节)', 'Xưng hô theo chức danh (称呼礼节)'),
          _t('Di kantor Tiongkok, menyebut marga diikuti jabatan (mis. 王经理 / 李总) jauh lebih sopan daripada memanggil nama depan langsung.',
             'In Chinese workplaces, surname + title (e.g. 王经理, 李总) is far more respectful than using a first name.',
             'ในที่ทำงานจีน การเรียกนามสกุลตามด้วยตำแหน่ง (เช่น 王经理, 李总) สุภาพกว่าการเรียกชื่อต้น',
             'Nơi công sở Trung Quốc, gọi họ kèm chức danh (vd. 王经理, 李总) lịch sự hơn gọi tên riêng.'),
        ),
        2 => (
          _t('Menjaga Muka di Rapat (留面子)', 'Saving Face in Meetings (留面子)', 'การรักษาหน้าในที่ประชุม (留面子)', 'Giữ thể diện trong cuộc họp (留面子)'),
          _t('Saat tidak setuju dalam rapat, gunakan kalimat halus seperti "我们再研究一下" (mari kita kaji lagi) ketimbang menolak mentah-mentah di depan umum.',
             'When disagreeing in a meeting, soften it with "我们再研究一下" (let\'s study this further) rather than a blunt public refusal.',
             'เมื่อเห็นต่างในที่ประชุม ใช้คำนุ่มนวลอย่าง "我们再研究一下" แทนการปฏิเสธตรงๆ ต่อหน้าทุกคน',
             'Khi bất đồng trong cuộc họp, hãy nói mềm như "我们再研究一下" thay vì bác bỏ thẳng trước đám đông.'),
        ),
        _ => (
          _t('Etika Jamuan Kerja (商务宴请)', 'Business Banquet Etiquette (商务宴请)', 'มารยาทงานเลี้ยงธุรกิจ (商务宴请)', 'Nghi thức tiệc tiếp khách (商务宴请)'),
          _t('Saat bersulang dengan senior atau klien, posisikan bibir gelasmu sedikit lebih rendah dari gelas mereka sebagai tanda hormat.',
             'When clinking glasses with seniors or clients, hold your glass rim slightly lower than theirs to show respect.',
             'เมื่อชนแก้วกับผู้ใหญ่หรือลูกค้า ให้วางขอบแก้วของคุณต่ำกว่าเล็กน้อยเพื่อแสดงความเคารพ',
             'Khi cụng ly với cấp trên hay khách hàng, đặt miệng ly thấp hơn một chút để tỏ lòng tôn trọng.'),
        ),
      };
    }
    return switch (phase) {
      0 => (
        _t('Isyarat Terima Kasih Teh (手指敲桌)', 'Tea Thank-You Tap (手指敲桌)', 'เคาะโต๊ะขอบคุณเมื่อรินชา (手指敲桌)', 'Gõ bàn cảm ơn khi rót trà (手指敲桌)'),
        _t('Saat orang lain menuangkan teh untukmu, ketuk meja dua kali dengan jari telunjuk & tengah sebagai ungkapan terima kasih yang sopan.',
           'When someone pours tea for you, gently tap two fingers on the table twice as a traditional thank-you gesture.',
           'เมื่อมีคนรินชาให้ ให้ใช้นิ้วชี้กับนิ้วกลางเคาะโต๊ะเบาๆ สองครั้งแทนคำขอบคุณอย่างสุภาพ',
           'Khi được rót trà, gõ nhẹ hai ngón tay lên bàn hai lần là cử chỉ cảm ơn truyền thống lịch sự.'),
      ),
      1 => (
        _t('Angka Keberuntungan 6 & 8 (吉祥数字)', 'Lucky Numbers 6 & 8 (吉祥数字)', 'เลขมงคล 6 และ 8 (吉祥数字)', 'Con số may mắn 6 & 8 (吉祥数字)'),
        _t('Angka 8 (bā) mirip bunyi 发 (makmur), sedangkan 6 (liù) melambangkan kelancaran (六六大顺). Karena itu nomor & tanggal dengan 6 dan 8 sangat disukai.',
           '8 (bā) echoes 发 (prosper), and 6 (liù) symbolizes smooth sailing (六六大顺) — making both favorites for dates and numbers.',
           'เลข 8 (bā) พ้องเสียงกับ 发 (รุ่งเรือง) ส่วนเลข 6 (liù) หมายถึงราบรื่น จึงนิยมมากในวันสำคัญและเบอร์โทร',
           'Số 8 (bā) gần âm 发 (phát đạt), số 6 (liù) tượng trưng thuận lợi (六六大顺) nên rất được ưa chuộng.'),
      ),
      2 => (
        _t('Seni Merendah Saat Dipuji (谦虚表达)', 'Modesty Under Praise (谦虚表达)', 'ความถ่อมตนเมื่อได้รับคำชม (谦虚表达)', 'Khiêm tốn khi được khen (谦虚表达)'),
        _t('Saat Mandarin-mu dipuji ("你的中文真好!"), balasan klasik yang hangat adalah "哪里哪里" (masih biasa saja) atau "还在学习" (masih terus belajar).',
           'When praised ("你的中文真好!"), a warm natural reply is "哪里哪里" (not at all) or "还在学习" (still learning).',
           'เมื่อมีคนชมภาษาจีนของคุณ คำตอบที่อบอุ่นและเป็นธรรมชาติคือ "哪里哪里" หรือ "还在学习"',
           'Khi được khen tiếng Trung giỏi, cách đáp tự nhiên ấm áp là "哪里哪里" hoặc "还在学习".'),
      ),
      _ => (
        _t('Makna "圆满" — Utuh & Matang', 'Meaning of "圆满" — Whole & Mature', 'ความหมายของ "圆满" — สมบูรณ์พร้อม', 'Ý nghĩa "圆满" — Tròn đầy viên mãn'),
        _t('Dalam budaya belajar Tionghoa, 圆满 bukan sekadar hafal cepat, melainkan penguasaan yang utuh antara telinga, lisan, aksara, dan rasa bahasa.',
           'In Chinese learning culture, 圆满 means rounded mastery — ear, speech, character, and sentence feel working together.',
           'ในวัฒนธรรมการเรียนจีน 圆满 ไม่ใช่แค่จำไว แต่คือความชำนาญครบด้านทั้งฟัง พูด อ่าน และสำนวน',
           'Trong văn hóa học tiếng Trung, 圆满 là sự chín muồi toàn diện giữa nghe, nói, chữ viết và cảm thức ngôn ngữ.'),
      ),
    };
  }

  // Full-Page Chapter Textbook & BCT Study Classroom
  String get tabDialog => _t('Dialog', 'Dialogue', 'บทสนทนา', 'Hội thoại');
  String get tabVocab => _t('Kosakata', 'Vocabulary', 'คำศัพท์', 'Từ vựng');
  String get tabGrammar => _t('Tata Bahasa', 'Grammar', 'ไวยากรณ์', 'Ngữ pháp');
  String get tabMission => _t('Misi', 'Mission', 'ภารกิจ', 'Nhiệm vụ');
  String get playDialogue => _t('Putar Dialog', 'Play Dialogue', 'เล่นบทสนทนา', 'Nghe hội thoại');
  String get togglePinyin => _t('Pinyin', 'Pinyin', 'พินอิน', 'Pinyin');
  String get toggleTrans => _t('Arti', 'Meaning', 'คำแปล', 'Nghĩa');
  String get studyGuideSub => _t('Buku Pelajaran Bab', 'Chapter Study Guide', 'คู่มือบทเรียน', 'Sách bài học');
  String get exampleLabel => _t('Contoh kalimat', 'Example sentence', 'ประโยคตัวอย่าง', 'Câu ví dụ');
  String get writeAction => _t('Tulis', 'Write', 'เขียน', 'Viết');
  String get practiceWordsBtn => _t('Latih Kosakata Bab', 'Practice Chapter Words', 'ฝึกคำศัพท์ในบท', 'Luyện từ vựng bài');
  String get practiceGrammarBtn => _t('Latih Pola Kalimat', 'Practice Grammar Patterns', 'ฝึกโครงสร้างประโยค', 'Luyện mẫu câu');
  String get practiceMissionBtn => _t('Misi Dialog Bab', 'Chapter Dialogue Mission', 'ภารกิจบทสนทนา', 'Nhiệm vụ hội thoại');
  String get trapLabel => _t('Jebakan Umum', 'Common Trap', 'ข้อควรระวัง', 'Lỗi thường gặp');
  String get noDialogueYet => _t(
    'Pelajari kosakata dan pola kalimat bab ini sebelum memulai latihan.',
    'Study the chapter vocabulary and grammar patterns before starting practice.',
    'ศึกษาคำศัพท์และไวยากรณ์ของบทนี้ก่อนเริ่มฝึกฝน',
    'Học từ vựng và ngữ pháp của bài này trước khi luyện tập.',
  );
  String get bctStudySub => _t('Modul Belajar Bisnis', 'Business Study Module', 'โมดูลเรียนธุรกิจ', 'Mô-đun học thương mại');
}
