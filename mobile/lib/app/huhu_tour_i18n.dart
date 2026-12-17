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
  String get back => _t('Kembali', 'Back', 'ย้อนกลับ', 'Quay lại');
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
        anchorId: 'home.world',
        title: _t('Halo! Aku Huhu 🐯 · HSK ↔ BCT', 'Hi! I\'m Huhu 🐯 · HSK ↔ BCT', 'สวัสดี! ฉันชื่อหู่หู่ 🐯 · HSK ↔ BCT', 'Chào bạn! Mình là Huhu 🐯 · HSK ↔ BCT'),
        body: _t(
          'Gunakan saklar ini untuk berpindah antara Mandarin Umum (HSK 1–6) dan Mandarin Bisnis (BCT A–B) kapan saja.',
          'Use this switch to move between General Mandarin (HSK 1–6) and Business Mandarin (BCT A–B) anytime.',
          'ใช้สวิตช์นี้สลับระหว่างภาษาจีนทั่วไป (HSK 1–6) และจีนธุรกิจ (BCT A–B) ได้ทุกเมื่อ',
          'Dùng công tắc này để chuyển giữa Tiếng Trung phổ thông (HSK 1–6) và Thương mại (BCT A–B) bất cứ lúc nào.',
        ),
        gatePose: true,
      ),
      HuhuTourStep(
        anchorId: 'home.capsule',
        title: _t('Streak, Google Drive & Pengaturan', 'Streak, Google Drive & Settings', 'สถิติวันเรียน Google Drive และตั้งค่า', 'Chuỗi ngày, Google Drive & Cài đặt'),
        body: _t(
          'Pantau hari belajarmu, aktifkan backup otomatis ke Google Drive lewat ikon awan agar progres aman, atau atur tema & bahasa di ikon gir.',
          'Check your study streak, turn on automatic Google Drive sync via the cloud icon, or customize theme & language in Settings.',
          'ดูสถิติวันเรียน เปิดสำรองข้อมูล Google Drive ผ่านไอคอนเมฆ หรือปรับธีมและภาษาที่ปุ่มตั้งค่า',
          'Xem chuỗi ngày học, bật đồng bộ Google Drive qua biểu tượng đám mây hoặc tùy chỉnh giao diện & ngôn ngữ trong Cài đặt.',
        ),
      ),
      HuhuTourStep(
        anchorId: 'home.realm',
        title: _t('Ranah & Mentor Laoshi Huhu', 'Realm & Mentor Laoshi Huhu', 'ระดับขั้นและเหล่าซือหู่หู่', 'Cấp độ & Lão sư Huhu'),
        body: _t(
          'Ketuk area ini untuk melihat tingkat HSK-mu atau panggil Laoshi Huhu — mentor offline yang menganalisis kelemahan & jadwal belajarmu.',
          'Tap here to inspect your HSK progress or open Laoshi Huhu — your offline mentor analyzing weak spots and daily plans.',
          'แตะตรงนี้เพื่อดูระดับ HSK หรือเรียกเหล่าซือหู่หู่ ครูออฟไลน์ที่ช่วยวิเคราะห์จุดอ่อนและจัดแผนเรียนให้',
          'Chạm vào đây để xem tiến độ HSK hoặc mở Lão sư Huhu — người dẫn đường ngoại tuyến phân tích điểm yếu của bạn.',
        ),
        gatePose: true,
      ),
      HuhuTourStep(
        anchorId: 'home.syllabus',
        title: _t('Peta Silabus Terstruktur', 'Structured Syllabus Map', 'แผนที่หลักสูตรเป็นลำดับขั้น', 'Bản đồ lộ trình bài bản'),
        body: _t(
          'Buka Peta Silabus dari sini untuk belajar berurutan dari Tahap 0 (audio nada & aksara) hingga HSK 6 dengan 3 pilar tiap bab.',
          'Open the Syllabus Map here to follow a guided path from Stage 0 (tone audio & characters) through HSK 6 with 3 pillars per chapter.',
          'เปิดแผนที่หลักสูตรจากตรงนี้เพื่อเรียนเป็นขั้นจากขั้น 0 (เสียงวรรณยุกต์) ถึง HSK 6',
          'Mở Bản đồ lộ trình từ đây để học bài bản từ Giai đoạn 0 (thanh điệu) đến HSK 6 với 3 trụ cột mỗi bài.',
        ),
      ),
      HuhuTourStep(
        anchorId: 'home.today',
        title: _t('Kartu Belajar Harian FSRS-6', 'Daily FSRS-6 Study Card', 'การ์ดเรียนประจำวัน FSRS-6', 'Thẻ học hằng ngày FSRS-6'),
        body: _t(
          'Cukup ketuk tombol utama setiap hari — FSRS-6 otomatis mengatur kata baru dan ulangan tepat sebelum kamu lupa.',
          'Just tap the main button each day — FSRS-6 schedules new words and reviews right before you forget them.',
          'แค่แตะปุ่มหลักทุกวัน — ระบบ FSRS-6 จะจัดคำใหม่และทบทวนให้พอดีก่อนลืม',
          'Chỉ cần chạm nút chính mỗi ngày — FSRS-6 tự xếp từ mới và ôn tập đúng lúc trước khi quên.',
        ),
        gatePose: true,
      ),
      HuhuTourStep(
        anchorId: 'home.tiles',
        title: _t('4 Ruang Latihan Mandiri', '4 Focused Practice Tools', '4 เครื่องมือฝึกเสริมเฉพาะจุด', '4 công cụ luyện tập riêng'),
        body: _t(
          'Buka Daftar Kata, Kartu Pintar, Kuis cepat, atau buku Tata Bahasa kapan saja saat ingin melatih bagian tertentu.',
          'Jump into the Word List, Flashcards, Quick Quiz, or Grammar book anytime you want targeted practice.',
          'เปิดรายการคำศัพท์ บัตรคำ ควิซ หรือไวยากรณ์ได้ทุกเมื่อเมื่ออยากฝึกเฉพาะจุด',
          'Mở Danh sách từ, Thẻ nhớ, Trắc nghiệm hoặc Ngữ pháp bất cứ lúc nào bạn muốn luyện riêng.',
        ),
      ),
      HuhuTourStep(
        anchorId: 'shell.tabs',
        title: _t('Navigasi Utama & Lautan Jiwa', 'Main Tabs & Soul Sea Stats', 'แถบหลักและหน้าสถิติ', 'Thanh chính & Thống kê'),
        body: _t(
          'Pindah mulus antara Belajar, Bicara (HSKK & Dialog), dan Ujian. Ketuk segel di kanan untuk membuka Lautan Jiwa & grafik FSRS-6.',
          'Switch smoothly between Study, Speaking (HSKK & Dialogues), and Exams. Tap the seal on the right for FSRS-6 stats.',
          'สลับระหว่าง เรียน พูด (HSKK) และสอบ ได้ทันที แตะตราด้านขวาเพื่อดูสถิติความจำของคุณ',
          'Chuyển mượt giữa Học, Nói (HSKK) và Thi. Chạm ấn bên phải để xem thống kê FSRS-6.',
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
        title: _t('Pilih Tahap 0–HSK 6 & Tes Pindah Level', 'Stage 0–HSK 6 & Level Jump', 'เลือกขั้น 0–HSK 6 และสอบเปลี่ยนระดับ', 'Chọn Giai đoạn 0–HSK 6 & Thi đổi cấp'),
        body: _t(
          'Pemula mulai dari Tahap 0 (nada & aksara). Sudah punya dasar? Pakai tombol Tes Pindah Level di kanan atas untuk langsung ke levelmu.',
          'Beginners start at Stage 0 (tones & characters). Already have a base? Use Change-Level Test at the top right.',
          'ผู้เริ่มต้นเริ่มที่ขั้น 0 (เสียงวรรณยุกต์) ถ้ามีพื้นฐานแล้วใช้ปุ่มสอบเปลี่ยนระดับมุมขวาบนได้เลย',
          'Người mới bắt đầu từ Giai đoạn 0 (thanh điệu & chữ Hán). Đã có nền tảng? Dùng Thi đổi cấp ở góc trên phải.',
        ),
        gatePose: true,
      ),
      HuhuTourStep(
        anchorId: 'syllabus.scroll',
        title: _t('Gulungan Bab & Uji Loncat 破', 'Chapter Scroll & 破 Test-Out', 'ม้วนบทเรียนและสอบข้ามบท 破', 'Cuộn bài học & Thi nhảy bài 破'),
        body: _t(
          'Ketuk titik bab di gulungan ini. Tiap bab punya 3 pilar wajib: Kosakata, Tata Bahasa, dan Misi Dialog — atau pecahkan segel lewat Uji Loncat 破.',
          'Tap any chapter node on this scroll. Each chapter pairs Vocabulary, Grammar, and a Dialogue Mission — or break the seal via 破 Test-Out.',
          'แตะบทเรียนบนม้วนนี้ แต่ละบทมี 3 แกนหลัก: คำศัพท์ ไวยากรณ์ และบทสนทนา หรือสอบข้ามบท 破 ได้เลย',
          'Chạm từng bài trên cuộn này. Mỗi bài gồm 3 trụ cột: Từ vựng, Ngữ pháp và Hội thoại — hoặc thi nhảy bài 破.',
        ),
      ),
      HuhuTourStep(
        anchorId: 'syllabus.card',
        title: _t('Kartu Aksi Bab Terpilih', 'Selected Chapter Card', 'การ์ดเริ่มเรียนบทที่เลือก', 'Thẻ hành động bài đã chọn'),
        body: _t(
          'Semua langkah bab aktif ada di kartu ini. Ikuti satu tombol utama untuk langsung berlatih tanpa bingung.',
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
        title: _t('Laoshi Huhu · Mentor Offline', 'Laoshi Huhu · Offline Mentor', 'เหล่าซือหู่หู่ · ครูออฟไลน์', 'Lão sư Huhu · Cố vấn ngoại tuyến'),
        body: _t(
          'Laoshi Huhu menganalisis seluruh log belajarmu langsung di HP tanpa internet, lalu menyelaraskan saran dengan bab aktif di Peta Silabus.',
          'Laoshi Huhu analyzes your study logs directly on-device with no internet, aligning advice with your active Syllabus chapter.',
          'เหล่าซือหู่หู่ช่วยวิเคราะห์ประวัติการเรียนบนเครื่องแบบออฟไลน์ และจัดแผนให้ตรงกับบทเรียนปัจจุบัน',
          'Lão sư Huhu phân tích toàn bộ lịch sử học trực tiếp trên máy và khớp kế hoạch với bài hiện tại trên Lộ trình.',
        ),
        gatePose: true,
      ),
      HuhuTourStep(
        anchorId: 'laoshi.hero',
        title: _t('Diagnosis & Energi Harian', 'Daily Diagnosis & Energy', 'วินิจฉัยและระดับพลังวันนี้', 'Chẩn đoán & Năng lượng hôm nay'),
        body: _t(
          'Pilih kondisimu hari ini (Segar / Normal / Lelah) agar beban belajar dan durasi sesi otomatis menyesuaikan energimu.',
          'Pick how you feel today (Fresh / Normal / Tired) so session load and pacing adapt automatically.',
          'เลือกระดับพลังของคุณวันนี้ (สดชื่น / ปกติ / เหนื่อย) เพื่อให้แผนเรียนปรับตามความพร้อมอัตโนมัติ',
          'Chọn trạng thái hôm nay (Khỏe / Bình thường / Mệt) để khối lượng học tự điều chỉnh cho phù hợp.',
        ),
      ),
      HuhuTourStep(
        anchorId: 'laoshi.tabs',
        title: _t('4 Ruang Analisis Pintar', '4 Smart Diagnostic Views', '4 มุมมองวิเคราะห์อัจฉริยะ', '4 góc nhìn chẩn đoán thông minh'),
        body: _t(
          'Pindah antara Racikan Harian, Cermin (Radar 5 Pilar & Cuaca 7 Hari), Ingatan (kata sulit/leech), dan Gulungan koleksi fitur.',
          'Switch between Daily Plan, Mirror (5-Pillar Radar & 7-Day Load Weather), Memory (tricky leech words), and tool Scrolls.',
          'สลับดูแผนรายวัน เรดาร์ 5 ทักษะและพยากรณ์ 7 วัน คำยากที่มักลืม และคลังเครื่องมือฝึกฝน',
          'Chuyển giữa Kế hoạch ngày, Radar 5 kỹ năng & dự báo 7 ngày, từ hay nhầm và kho công cụ.',
        ),
        gatePose: true,
      ),
      HuhuTourStep(
        anchorId: 'laoshi.stage',
        title: _t('Aksi 1-Klik Rencana Harian', '1-Tap Action Plan', 'เริ่มทำตามแผนได้ในแตะเดียว', 'Hành động 1 chạm theo kế hoạch'),
        body: _t(
          'Ketuk langsung langkah yang direkomendasikan di panel ini untuk mulai sesi, latih kata sulit, atau buka bab aktifmu.',
          'Tap any recommended step right here to start a session, drill tricky words, or jump into your active chapter.',
          'แตะขั้นตอนที่แนะนำในกล่องนี้เพื่อเริ่มเรียน ฝึกคำยาก หรือเปิดบทเรียนได้ทันที',
          'Chạm ngay bước được gợi ý tại đây để bắt đầu học, luyện từ khó hoặc mở bài đang học.',
        ),
      ),
    ],
    'hskk' => [
      HuhuTourStep(
        anchorId: 'hskk.modes',
        title: _t('3 Mode Studio Bicara Offline', '3 Offline Speaking Modes', '3 โหมดสตูดิโอฝึกพูดออฟไลน์', '3 chế độ luyện nói ngoại tuyến'),
        body: _t(
          'Pilih latihan HSKK resmi, Shadowing untuk menirukan intonasi alami, atau Dialog Harian. Pengenalan suara berjalan langsung di HP-mu.',
          'Choose official HSKK practice, Shadowing to mirror natural rhythm, or Daily Dialogues — speech recognition runs on-device.',
          'เลือกฝึก HSKK, Shadowing เลียนแบบสำเนียงธรรมชาติ หรือบทสนทนาประจำวัน ระบบรู้จำเสียงทำงานบนเครื่องทันที',
          'Chọn luyện HSKK, Shadowing nhại ngữ điệu tự nhiên hoặc Hội thoại hằng ngày — nhận diện giọng nói chạy ngay trên máy.',
        ),
        gatePose: true,
      ),
      HuhuTourStep(
        anchorId: 'hskk.body',
        title: _t('Kartu Latihan & Evaluasi Suara', 'Practice Card & Voice Feedback', 'การ์ดฝึกและผลประเมินเสียง', 'Thẻ luyện tập & Đánh giá giọng nói'),
        body: _t(
          'Dengarkan contoh audio, ucapkan kembali, dan lihat umpan balik kata per kata langsung setelah selesai.',
          'Listen to the prompt, speak it back, and see word-by-word feedback right away.',
          'ฟังเสียงตัวอย่าง พูดตาม และดูผลตรวจคำต่อคำได้ทันทีหลังพูดจบ',
          'Nghe mẫu, đọc lại và xem phản hồi từng chữ ngay sau khi nói xong.',
        ),
      ),
    ],
    'exam' => [
      HuhuTourStep(
        anchorId: 'exam.hero',
        title: _t('Pusat Simulasi Ujian', 'Exam Simulation Hub', 'ศูนย์จำลองข้อสอบ', 'Trung tâm thi thử'),
        body: _t(
          'Pilih simulasi HSK tertulis, HSKK lisan, BCT bisnis, atau Ujian Ranah untuk mengukur kesiapanmu dengan waktu dan format asli.',
          'Choose written HSK mocks, speaking HSKK mocks, Business BCT, or Realm Exams with realistic timing and scoring.',
          'เลือกข้อสอบจำลอง HSK ข้อสอบพูด HSKK ข้อสอบธุรกิจ BCT หรือสอบเลื่อนขั้นตามรูปแบบจริง',
          'Chọn đề thi thử HSK, thi nói HSKK, BCT thương mại hoặc Thi lên cấp theo đúng thời gian và cấu trúc thật.',
        ),
        gatePose: true,
      ),
      HuhuTourStep(
        anchorId: 'exam.chart',
        title: _t('Grafik Kesiapan & Riwayat Skor', 'Readiness Chart & History', 'กราฟความพร้อมและประวัติคะแนน', 'Biểu đồ sẵn sàng & Lịch sử điểm'),
        body: _t(
          'Pantau pertumbuhan kata kuat tiap minggu, tren akurasi harian, dan riwayat skor ujianmu di sini.',
          'Track weekly strong-word growth, daily accuracy trends, and your past exam scores right here.',
          'ติดตามการเติบโตของคำศัพท์ที่จำแม่นรายสัปดาห์ แนวโน้มความแม่นยำ และคะแนนสอบที่ผ่านมา',
          'Theo dõi số từ vững theo tuần, xu hướng độ chính xác hằng ngày và lịch sử điểm thi tại đây.',
        ),
      ),
    ],
    'stats' => [
      HuhuTourStep(
        anchorId: 'stats.top',
        title: _t('Lautan Jiwa & Gelar Belajarmu', 'Soul Sea & Study Titles', 'สถิติความก้าวหน้าและฉายา', 'Tiến độ & Danh hiệu học tập'),
        body: _t(
          'Lihat total kosakata yang sudah kamu kuasai, gelar pencapaianmu, serta tombol bagikan progres di bagian atas ini.',
          'View your total mastered words, earned study titles, and quick progress sharing right at the top.',
          'ดูจำนวนคำศัพท์ที่เชี่ยวชาญ ฉายาที่ปลดล็อก และปุ่มแชร์ความก้าวหน้าได้ที่ส่วนบนนี้',
          'Xem tổng số từ đã nắm vững, danh hiệu đạt được và nút chia sẻ tiến độ ngay phía trên này.',
        ),
        gatePose: true,
      ),
      HuhuTourStep(
        anchorId: 'stats.dial',
        title: _t('Roda 5 Elemen & Kalibrasi FSRS-6', '5-Element Dial & FSRS-6', 'วงล้อ 5 ธาตุและค่า FSRS-6', 'Vòng 5 yếu tố & Hiệu chỉnh FSRS-6'),
        body: _t(
          'Ketuk tiap elemen pada roda untuk membedah kekuatan kosakata, konsistensi, dan kalibrasi memori FSRS-6 pribadimu.',
          'Tap each element on the dial to inspect vocabulary strength, consistency, and your personal FSRS-6 memory calibration.',
          'แตะแต่ละธาตุบนวงล้อเพื่อเจาะลึกความแม่นยำ ความสม่ำเสมอ และค่าความจำ FSRS-6 ของคุณ',
          'Chạm từng yếu tố trên vòng để xem sâu độ vững từ vựng, tính đều đặn và hiệu chỉnh FSRS-6 của riêng bạn.',
        ),
      ),
    ],
    _ => const [],
  };
}
