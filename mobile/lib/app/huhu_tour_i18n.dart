/// 4-language (id, en, th, vi) copy for Huhu's animated spotlight tour guide across every main area of the app.
library;

class HuhuTourStep {
  final String anchorId;
  final String title;
  final String body;
  final bool gatePose;

  const HuhuTourStep({
    required this.anchorId,
    required this.title,
    required this.body,
    this.gatePose = false,
  });
}

class HuhuTourCopy {
  final String lang;
  const HuhuTourCopy(this.lang);

  String _t(String id, String en, String th, String vi) => switch (lang) {
    'en' => en,
    'th' => th,
    'vi' => vi,
    _ => id,
  };

  String get badge => _t('虎虎 · Panduan Huhu', '虎虎 · Huhu Guide', '虎虎 · คู่มือหู่หู่', '虎虎 · Hướng dẫn Huhu');
  String get skip => _t('Lewati', 'Skip', 'ข้าม', 'Bỏ qua');
  String get next => _t('Lanjut', 'Next', 'ถัดไป', 'Tiếp');
  String get done => _t('Mulai!', 'Let\'s go!', 'เริ่มเลย!', 'Bắt đầu!');
  String get replayRow => _t('Ulangi panduan Huhu', 'Replay Huhu\'s guide', 'ดูคู่มือหู่หู่อีกครั้ง', 'Xem lại hướng dẫn Huhu');
  String get replaySub => _t(
    'Tampilkan lagi panduan interaktif Huhu di setiap halaman.',
    'Show Huhu\'s interactive spotlight guide on each screen again.',
    'แสดงคู่มือแบบอินเทอร์แอกทีฟของหู่หู่ในทุกหน้าอีกครั้ง',
    'Hiện lại hướng dẫn tương tác của Huhu trên từng màn hình.',
  );
  String get replayToast => _t(
    'Panduan Huhu aktif lagi di setiap halaman!',
    'Huhu\'s guide is active on every screen again!',
    'เปิดคู่มือหู่หู่ในทุกหน้าอีกครั้งแล้ว!',
    'Đã bật lại hướng dẫn Huhu trên mọi màn hình!',
  );

  List<HuhuTourStep> stepsFor(String tourId) => switch (tourId) {
    'home' => [
      HuhuTourStep(
        anchorId: 'home.today',
        title: _t('Halo! Aku Huhu 🐯', 'Hi! I\'m Huhu 🐯', 'สวัสดี! ฉันชื่อหู่หู่ 🐯', 'Chào bạn! Mình là Huhu 🐯'),
        body: _t(
          'Ini kartu belajar utamamu. Cukup ketuk di sini setiap hari — FSRS-6 otomatis mengatur kata baru dan ulangan tepat sebelum kamu lupa.',
          'This is your daily study card. Tap here each day — FSRS-6 schedules new words and reviews right before you forget them.',
          'นี่คือการ์ดเรียนหลักของคุณ แตะที่นี่ทุกวัน — ระบบ FSRS-6 จะจัดคำใหม่และทบทวนให้พอดีก่อนลืม',
          'Đây là thẻ học chính mỗi ngày. Chỉ cần chạm vào đây — FSRS-6 tự xếp từ mới và ôn tập đúng lúc trước khi quên.',
        ),
        gatePose: true,
      ),
      HuhuTourStep(
        anchorId: 'home.tiles',
        title: _t('Latihan Mandiri Lengkap', 'Focused Practice Tools', 'ฝึกเสริมได้ครบในที่เดียว', 'Bộ công cụ luyện tập'),
        body: _t(
          'Buka Daftar Kata, Kartu Pintar, Kuis cepat, atau buku Tata Bahasa kapan saja saat ingin melatih bagian tertentu.',
          'Jump into the Word List, Flashcards, Quick Quiz, or Grammar book anytime you want targeted practice.',
          'เปิดรายการคำศัพท์ บัตรคำ ควิซ หรือไวยากรณ์ได้ทุกเมื่อเมื่ออยากฝึกเฉพาะจุด',
          'Mở Danh sách từ, Thẻ nhớ, Trắc nghiệm hoặc Ngữ pháp bất cứ lúc nào bạn muốn luyện riêng.',
        ),
      ),
      HuhuTourStep(
        anchorId: 'shell.tabs',
        title: _t('Navigasi Cepat di Bawah', 'Quick Bottom Navigation', 'แถบนำทางด้านล่าง', 'Thanh điều hướng nhanh'),
        body: _t(
          'Pindah mulus antara Belajar, Bicara (HSKK & Dialog), dan Ujian. Ketuk segel di kanan untuk membuka Lautan Jiwa & statistikmu.',
          'Switch smoothly between Study, Speaking (HSKK & Dialogues), and Exams. Tap the seal on the right for stats and progress.',
          'สลับระหว่าง เรียน พูด (HSKK และบทสนทนา) และสอบ ได้ทันที แตะตราด้านขวาเพื่อดูสถิติของคุณ',
          'Chuyển mượt giữa Học, Nói (HSKK & Hội thoại) và Thi. Chạm ấn bên phải để xem thống kê của bạn.',
        ),
        gatePose: true,
      ),
    ],
    'bct' => [
      HuhuTourStep(
        anchorId: 'bct.hero',
        title: _t('Mode Mandarin Bisnis (BCT)', 'Business Chinese Mode (BCT)', 'โหมดภาษาจีนธุรกิจ (BCT)', 'Chế độ Tiếng Trung Thương mại (BCT)'),
        body: _t(
          'Aku Huhu versi profesional! Di sini fokusmu kosakata kantor, rapat, dan negosiasi BCT A–B — kata HSK yang sudah kuat ikut membantu progresmu.',
          'I\'m Business Huhu! Focus on workplace, meeting, and BCT A–B vocabulary — words you already know from HSK give you a head start.',
          'หู่หู่โหมดธุรกิจมาแล้ว! เน้นคำศัพท์ทำงาน ประชุม และเจรจา BCT A–B โดยคำ HSK ที่จำแม่นแล้วจะช่วยต่อยอดให้',
          'Huhu phiên bản công sở đây! Tập trung từ vựng văn phòng, họp và BCT A–B — từ HSK bạn đã vững sẽ hỗ trợ tiến độ ngay.',
        ),
        gatePose: true,
      ),
      HuhuTourStep(
        anchorId: 'shell.tabs',
        title: _t('Latihan Bicara & Ujian Bisnis', 'Business Speaking & Exams', 'ฝึกพูดและสอบสายธุรกิจ', 'Luyện nói & Thi thương mại'),
        body: _t(
          'Gunakan tab di bawah untuk simulasi dialog kerja dan ujian BCT kapan saja.',
          'Use the tabs below to practice workplace dialogues and BCT mock exams anytime.',
          'ใช้แถบด้านล่างเพื่อฝึกบทสนทนาทำงานและจำลองข้อสอบ BCT ได้ทุกเมื่อ',
          'Dùng thanh bên dưới để luyện hội thoại công sở và thi thử BCT bất cứ lúc nào.',
        ),
      ),
    ],
    'syllabus' => [
      HuhuTourStep(
        anchorId: 'syllabus.levels',
        title: _t('Peta Silabus Terstruktur', 'Structured Syllabus Map', 'แผนที่หลักสูตรเป็นลำดับขั้น', 'Bản đồ lộ trình bài bản'),
        body: _t(
          'Pilih Tahap 0 untuk pondasi nada & aksara, atau langsung ke HSK 1–6. Sudah mahir? Pakai tombol Tes Pindah Level di kanan atas.',
          'Start at Stage 0 for tones and characters, or jump to HSK 1–6. Already experienced? Use Change-Level Test at the top right.',
          'เริ่มที่ขั้น 0 เพื่อปูพื้นฐานเสียงวรรณยุกต์ หรือเลือก HSK 1–6 ถ้ามีพื้นฐานแล้วใช้ปุ่มสอบเปลี่ยนระดับมุมขวาบนได้',
          'Bắt đầu từ Giai đoạn 0 cho thanh điệu và chữ Hán, hoặc chọn HSK 1–6. Đã có nền tảng? Dùng Thi đổi cấp ở góc trên phải.',
        ),
        gatePose: true,
      ),
      HuhuTourStep(
        anchorId: 'syllabus.scroll',
        title: _t('Gulungan Bab & 3 Pilar', 'Chapter Scroll & 3 Pillars', 'ม้วนบทเรียนและ 3 แกนหลัก', 'Cuộn bài học & 3 trụ cột'),
        body: _t(
          'Ketuk titik bab di gulungan ini. Tiap bab punya 3 pilar: Kosakata, Tata Bahasa, dan Misi Dialog — atau ambil Uji Loncat 破 jika sudah siap.',
          'Tap any chapter node on this scroll. Each chapter pairs Vocabulary, Grammar, and a Dialogue Mission — or take 破 Test-Out.',
          'แตะบทเรียนบนม้วนนี้ แต่ละบทมี 3 แกนหลัก: คำศัพท์ ไวยากรณ์ และภารกิจบทสนทนา หรือสอบข้ามบท 破 ได้เลย',
          'Chạm từng bài trên cuộn này. Mỗi bài gồm 3 trụ cột: Từ vựng, Ngữ pháp và Nhiệm vụ hội thoại — hoặc thi nhảy bài 破.',
        ),
      ),
      HuhuTourStep(
        anchorId: 'syllabus.card',
        title: _t('Aksi Cepat Bab Terpilih', 'Selected Chapter Actions', 'เริ่มเรียนบทที่เลือก', 'Bắt đầu nhanh bài đã chọn'),
        body: _t(
          'Semua langkah bab aktif ada di kartu ini. Ikuti satu tombol utama untuk lanjut belajar tanpa bingung.',
          'Everything for the chosen chapter lives here. Tap the main action button to jump straight into your next step.',
          'ทุกขั้นตอนของบทที่เลือกอยู่ที่การ์ดนี้ กดปุ่มหลักเพื่อเรียนต่อได้ทันทีโดยไม่งง',
          'Mọi bước của bài đang chọn đều ở thẻ này. Nhấn nút chính để vào học ngay không cần suy nghĩ.',
        ),
        gatePose: true,
      ),
    ],
    'laoshi' => [
      HuhuTourStep(
        anchorId: 'laoshi.header',
        title: _t('Laoshi Huhu · Mentor Pribadimu', 'Laoshi Huhu · Your Mentor', 'เหล่าซือหู่หู่ · ครูส่วนตัว', 'Lão sư Huhu · Người dẫn đường'),
        body: _t(
          'Aku menganalisis seluruh log belajarmu secara offline untuk meracik rencana harian yang selaras dengan bab aktif di Peta Silabus.',
          'I analyze your study logs completely offline to craft a daily plan aligned with your active Syllabus chapter.',
          'ฉันวิเคราะห์ประวัติการเรียนแบบออฟไลน์ทั้งหมด เพื่อจัดแผนรายวันที่ตรงกับบทเรียนปัจจุบันของคุณ',
          'Mình phân tích toàn bộ lịch sử học hoàn toàn ngoại tuyến để lập kế hoạch khớp với bài hiện tại trên Lộ trình.',
        ),
        gatePose: true,
      ),
      HuhuTourStep(
        anchorId: 'laoshi.tabs',
        title: _t('4 Ruang Diagnosis Pintar', '4 Smart Diagnostic Views', '4 มุมมองวิเคราะห์การเรียน', '4 góc nhìn chẩn đoán thông minh'),
        body: _t(
          'Cek Racikan Harian, Radar 5 Pilar & prediksi beban 7 hari di Cermin, daftar kata sulit (*leech*) di Ingatan, dan koleksi fitur di Gulungan.',
          'Switch between Daily Plan, 5-Pillar Radar & 7-Day Load Weather, tricky leech words in Memory, and tool scrolls.',
          'สลับดูแผนรายวัน เรดาร์ 5 ทักษะและพยากรณ์ 7 วัน คำยากที่มักลืม และคลังเครื่องมือฝึกฝน',
          'Chuyển giữa Kế hoạch ngày, Radar 5 kỹ năng & dự báo 7 ngày, từ hay nhầm và kho công cụ luyện tập.',
        ),
      ),
    ],
    'hskk' => [
      HuhuTourStep(
        anchorId: 'hskk.modes',
        title: _t('Latihan Bicara Offline', 'Offline Speaking Studio', 'สตูดิโอฝึกพูดออฟไลน์', 'Phòng luyện nói ngoại tuyến'),
        body: _t(
          'Pilih latihan HSKK, Shadowing untuk menirukan intonasi alami, atau Dialog Harian. Pengenalan suara bekerja langsung di HP-mu.',
          'Choose HSKK prompts, Shadowing to mirror natural rhythm, or Daily Dialogues — speech recognition runs right on your phone.',
          'เลือกฝึก HSKK, Shadowing เลียนแบบสำเนียงธรรมชาติ หรือบทสนทนาประจำวัน ระบบรู้จำเสียงทำงานบนเครื่องทันที',
          'Chọn luyện HSKK, Shadowing nhại ngữ điệu tự nhiên hoặc Hội thoại hằng ngày — nhận diện giọng nói chạy trực tiếp trên máy.',
        ),
        gatePose: true,
      ),
    ],
    'exam' => [
      HuhuTourStep(
        anchorId: 'exam.hero',
        title: _t('Pusat Simulasi Ujian', 'Exam Simulation Hub', 'ศูนย์จำลองข้อสอบ', 'Trung tâm thi thử'),
        body: _t(
          'Uji kesiapanmu lewat simulasi HSK tertulis, HSKK lisan, atau Ujian Ranah. Semua skor tercatat otomatis untuk memantau kesiapanmu.',
          'Test your readiness with full HSK written mocks, HSKK speaking exams, or Realm Exams — every score is tracked automatically.',
          'วัดความพร้อมด้วยข้อสอบจำลอง HSK ข้อสอบพูด HSKK หรือสอบเลื่อนขั้น บันทึกคะแนนให้อัตโนมัติ',
          'Kiểm tra độ sẵn sàng qua đề thi thử HSK, thi nói HSKK hoặc Thi lên cấp — mọi điểm số được lưu tự động.',
        ),
        gatePose: true,
      ),
    ],
    'stats' => [
      HuhuTourStep(
        anchorId: 'stats.top',
        title: _t('Lautan Jiwa & Memori FSRS-6', 'Progress & FSRS-6 Memory', 'สถิติความก้าวหน้าและ FSRS-6', 'Tiến độ & Trí nhớ FSRS-6'),
        body: _t(
          'Pantau kekuatan kosakata, konsistensi harian, dan kalibrasi memori pribadimu di sini. Jangan lupa aktifkan Google Drive di Pengaturan agar progres aman.',
          'Track vocabulary strength, daily consistency, and your personal FSRS-6 calibration here. Turn on Google Drive in Settings to keep progress safe.',
          'ติดตามความแม่นยำคำศัพท์ ความสม่ำเสมอ และค่าความจำ FSRS-6 ของคุณที่นี่ อย่าลืมเปิด Google Drive ในตั้งค่าเพื่อสำรองข้อมูล',
          'Theo dõi độ vững từ vựng, chuỗi ngày học và hiệu chỉnh FSRS-6 tại đây. Bật Google Drive trong Cài đặt để luôn giữ an toàn tiến độ.',
        ),
        gatePose: true,
      ),
    ],
    _ => const [],
  };
}
