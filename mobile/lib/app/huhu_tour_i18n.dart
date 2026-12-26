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
        title: _t('Huhu Laoshi', 'Huhu Laoshi', 'เหล่าซือหูหู่', 'Lão Sư Huhu'),
        body: _t(
          'Ini pembimbingmu. Ketuk matahari atau balonnya kalau bingung mau belajar apa. Sarannya diambil dari jawabanmu sendiri.',
          'This is your guide. Tap the sun or its bubble when you are not sure what to study. The advice comes from your own answers.',
          'นี่คือครูของคุณ แตะดวงอาทิตย์หรือกล่องข้อความเมื่อไม่รู้จะเรียนอะไร คำแนะนำมาจากคำตอบของคุณเอง',
          'Đây là người hướng dẫn của bạn. Chạm mặt trời hoặc bong bóng khi chưa biết học gì. Lời khuyên lấy từ câu trả lời của bạn.',
        ),
        gatePose: true,
      ),
      HuhuTourStep(
        anchorId: 'home.syllabus',
        title: _t('Peta Bab', 'Chapter Map', 'แผนที่บท', 'Bản đồ bài'),
        body: _t(
          'Jalan di bukit ini menuju Peta Bab. Belajarnya berurutan, dari Tahap 0 (nada dan aksara) sampai HSK 6, enam langkah di tiap bab.',
          'The road on the hills leads to the Chapter Map. You go in order, from Stage 0 (tones and characters) to HSK 6, six steps in every chapter.',
          'ถนนบนเนินนี้พาไปแผนที่บท เรียนเรียงกันตั้งแต่ขั้น 0 (เสียงวรรณยุกต์) ถึง HSK 6 แต่ละบทมีหกขั้น',
          'Con đường trên đồi dẫn tới Bản đồ bài. Bạn học lần lượt từ Giai đoạn 0 (thanh điệu) đến HSK 6, mỗi bài sáu bước.',
        ),
      ),
      HuhuTourStep(
        anchorId: 'home.today',
        title: _t('Pelajaran hari ini', 'Today’s lesson', 'บทเรียนวันนี้', 'Bài học hôm nay'),
        body: _t(
          'Ketuk tombol besarnya untuk lanjut belajar. Latihan kata di bawahnya berisi kata yang hampir kamu lupa dan beberapa kata baru.',
          'Tap the big button to go on. Word practice under it holds the words you are about to forget and a few new ones.',
          'แตะปุ่มใหญ่เพื่อเรียนต่อ ฝึกคำด้านล่างมีคำที่ใกล้ลืมและคำใหม่อีกเล็กน้อย',
          'Chạm nút lớn để học tiếp. Phần luyện từ bên dưới có những từ sắp quên và vài từ mới.',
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
          'Pindah mulus antara Belajar, Bicara (HSKK & Dialog), dan Ujian. Ketuk segel di kanan untuk membuka Lautan Jiwa dan statistik.',
          'Switch smoothly between Study, Speaking (HSKK & Dialogues), and Exams. Tap the seal on the right for your statistics.',
          'สลับระหว่าง เรียน พูด (HSKK) และสอบ ได้ทันที แตะตราด้านขวาเพื่อดูสถิติความจำของคุณ',
          'Chuyển mượt giữa Học, Nói (HSKK) và Thi. Chạm ấn bên phải để xem thống kê.',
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
        title: _t('Pilih level', 'Pick a level', 'เลือกระดับ', 'Chọn cấp'),
        body: _t(
          'Pemula mulai dari Tahap 0 (nada & aksara). Sudah punya dasar? Ketuk level yang lebih tinggi, lalu Tes pindah level.',
          'Beginners start at Stage 0 (tones & characters). Already have a base? Tap a higher level, then Change-level test.',
          'ผู้เริ่มต้นเริ่มที่ขั้น 0 (เสียงวรรณยุกต์) ถ้ามีพื้นฐานแล้ว แตะระดับที่สูงกว่า แล้วแตะสอบเปลี่ยนระดับ',
          'Người mới bắt đầu từ Giai đoạn 0 (thanh điệu & chữ Hán). Đã có nền tảng? Chạm cấp cao hơn rồi chọn Thi đổi cấp.',
        ),
        gatePose: true,
      ),
      HuhuTourStep(
        anchorId: 'syllabus.scroll',
        title: _t('Jalan bab', 'The chapter road', 'ถนนบทเรียน', 'Con đường bài học'),
        body: _t(
          'Tiap bangunan adalah satu bab dengan enam langkah. Ketuk bangunannya untuk melihat isinya. Yang masih terkunci bisa dilewati dengan tes singkat.',
          'Each building is a chapter with six steps. Tap one to see what is inside. A locked one can be skipped with a short test.',
          'อาคารแต่ละหลังคือหนึ่งบท มีหกขั้น แตะเพื่อดูข้างใน บทที่ล็อกอยู่ข้ามได้ด้วยแบบทดสอบสั้นๆ',
          'Mỗi toà nhà là một bài gồm sáu bước. Chạm để xem bên trong. Bài còn khoá có thể bỏ qua bằng một bài thi ngắn.',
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
        anchorId: 'laoshi.hero',
        title: _t('Huhu Laoshi melihat jawabanmu', 'Huhu Laoshi looks at your answers', 'เหล่าซือดูจากคำตอบของคุณ', 'Laoshi xem câu trả lời của bạn'),
        body: _t(
          'Kesalahan yang berulang muncul di sini, lengkap dengan buktinya. Semua dihitung di HP-mu, tanpa internet.',
          'A mistake that repeats shows here with its proof. Everything is worked out on your phone, without internet.',
          'ข้อผิดพลาดที่เกิดซ้ำจะแสดงที่นี่พร้อมหลักฐาน ทุกอย่างคำนวณในเครื่องโดยไม่ใช้อินเทอร์เน็ต',
          'Lỗi lặp lại sẽ hiện ở đây kèm bằng chứng. Mọi thứ được tính ngay trên máy, không cần mạng.',
        ),
        gatePose: true,
      ),
      HuhuTourStep(
        anchorId: 'laoshi.stage',
        title: _t('Satu tombol untuk semuanya', 'One button for all of it', 'ปุ่มเดียวครบทุกอย่าง', 'Một nút cho tất cả'),
        body: _t(
          'Pilih 5, 10, atau 20 menit, lalu mulai. Lagi lelah? Minta yang lebih ringan. Setelahnya Huhu Laoshi memeriksa apakah sarannya membantu.',
          'Pick 5, 10 or 20 minutes and start. Tired? Ask for something lighter. Afterwards Huhu Laoshi checks whether it helped.',
          'เลือก 5, 10 หรือ 20 นาทีแล้วเริ่มเลย เหนื่อยก็ขอแบบเบาลงได้ หลังฝึกเหล่าซือจะดูว่าคำแนะนำได้ผลไหม',
          'Chọn 5, 10 hoặc 20 phút rồi bắt đầu. Mệt thì xin bài nhẹ hơn. Sau đó Laoshi xem lời khuyên có giúp không.',
        ),
      ),
      HuhuTourStep(
        anchorId: 'laoshi.tabs',
        title: _t('Tanya apa saja soal belajarmu', 'Ask about your studies', 'ถามเรื่องการเรียนของคุณ', 'Hỏi về việc học của bạn'),
        body: _t(
          'Kenapa cepat lupa? Sudah siap ujian? Ketuk pertanyaannya, jawabannya dari angkamu sendiri.',
          'Why do I forget? Am I ready for the exam? Tap a question; the answer comes from your own numbers.',
          'ทำไมลืมเร็ว? พร้อมสอบหรือยัง? แตะคำถาม คำตอบมาจากตัวเลขของคุณเอง',
          'Sao mau quên? Đã sẵn sàng thi chưa? Chạm câu hỏi, câu trả lời lấy từ số liệu của bạn.',
        ),
        gatePose: true,
      ),
    ],
    'hskk' => [
      HuhuTourStep(
        anchorId: 'hskk.modes',
        title: _t('Tiga cara berlatih bicara', 'Three ways to speak', 'ฝึกพูดได้สามแบบ', 'Ba cách luyện nói'),
        body: _t(
          'Latihan ujian HSKK, menirukan kalimat, atau percakapan harian. Suaramu dinilai langsung di HP.',
          'HSKK exam practice, repeating sentences, or everyday talks. Your voice is scored on the phone itself.',
          'ฝึกสอบ HSKK พูดตามประโยค หรือบทสนทนาประจำวัน เสียงของคุณให้คะแนนในเครื่องเลย',
          'Luyện thi HSKK, nói theo câu, hoặc hội thoại hằng ngày. Giọng của bạn được chấm ngay trên máy.',
        ),
        gatePose: true,
      ),
      HuhuTourStep(
        anchorId: 'hskk.body',
        title: _t('Mikrofonnya di sini', 'The microphone is here', 'ไมโครโฟนอยู่ตรงนี้', 'Micro ở đây'),
        body: _t(
          'Ketuk mikrofon untuk mulai. Setelah bicara, kamu melihat bagian mana yang sudah tepat dan mana yang perlu diulang.',
          'Tap the microphone to start. After you speak you see what was right and what to say again.',
          'แตะไมโครโฟนเพื่อเริ่ม พูดจบแล้วจะเห็นว่าส่วนไหนถูกและส่วนไหนควรพูดใหม่',
          'Chạm micro để bắt đầu. Nói xong bạn sẽ thấy phần nào đúng và phần nào cần nói lại.',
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
        title: _t('Ranahmu', 'Your realm', 'ระดับขั้นของคุณ', 'Cảnh giới của bạn'),
        body: _t(
          'Ini ranahmu sekarang dan jaraknya ke HSK berikutnya. Ketuk namanya untuk melihat jalannya. Kartu kultivasi bisa dibagikan dari sini.',
          'This is your realm now and how far the next HSK is. Tap its name to see the road. You can share your cultivation card from here.',
          'นี่คือระดับขั้นตอนนี้และระยะถึง HSK ถัดไป แตะชื่อเพื่อดูเส้นทาง และแชร์การ์ดความก้าวหน้าได้จากตรงนี้',
          'Đây là cảnh giới hiện tại và quãng đường tới HSK kế tiếp. Chạm tên để xem con đường. Bạn chia sẻ thẻ tu luyện từ đây.',
        ),
        gatePose: true,
      ),
      HuhuTourStep(
        anchorId: 'stats.dial',
        title: _t('Lima unsur', 'The five elements', 'ห้าธาตุ', 'Ngũ hành'),
        body: _t(
          'Tiap unsur mengukur satu sisi belajarmu. Ketuk satu, lalu tombol di bawahnya untuk menguatkannya.',
          'Each element measures one side of your study. Tap one, then the button below makes it stronger.',
          'แต่ละธาตุวัดการเรียนหนึ่งด้าน แตะหนึ่งธาตุ แล้วกดปุ่มด้านล่างเพื่อเสริมให้แข็งแรงขึ้น',
          'Mỗi yếu tố đo một mặt việc học. Chạm một yếu tố rồi nhấn nút bên dưới để củng cố.',
        ),
      ),
    ],
    _ => const [],
  };
}
