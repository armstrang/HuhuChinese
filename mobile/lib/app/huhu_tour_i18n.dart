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

  String get badge => _t('虎虎 · Panduan Huhu', '虎虎 · Huhu’s guide', '虎虎 · คู่มือหู่หู่', '虎虎 · Hướng dẫn Huhu');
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
        title: _t('HSK atau BCT', 'HSK or BCT', 'HSK หรือ BCT', 'HSK hay BCT'),
        body: _t(
          'Di sini kamu pindah antara Mandarin umum (HSK) dan Mandarin untuk kerja (BCT).',
          'Here you switch between everyday Mandarin (HSK) and Mandarin for work (BCT).',
          'ตรงนี้ใช้สลับระหว่างภาษาจีนทั่วไป (HSK) กับภาษาจีนเพื่อการทำงาน (BCT)',
          'Ở đây bạn chuyển giữa tiếng Trung phổ thông (HSK) và tiếng Trung công việc (BCT).',
        ),
        gatePose: true,
      ),
      HuhuTourStep(
        anchorId: 'home.capsule',
        title: _t('Empat ikon di atas', 'Four icons at the top', 'สี่ไอคอนด้านบน', 'Bốn biểu tượng phía trên'),
        body: _t(
          'Api untuk hari belajarmu, cangkir untuk donasi, awan untuk cadangan ke Google Drive, gir untuk pengaturan.',
          'The flame shows your study days, the cup is for donations, the cloud keeps a copy on Google Drive, the gear holds the settings.',
          'เปลวไฟคือวันที่เรียน ถ้วยคือการบริจาค เมฆคือสำรองข้อมูลใน Google Drive และเฟืองคือการตั้งค่า',
          'Ngọn lửa là những ngày bạn học, chiếc tách để ủng hộ, đám mây lưu bản sao lên Google Drive, bánh răng là cài đặt.',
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
        title: _t('Latihan bebas', 'Practise on your own', 'ฝึกอิสระ', 'Luyện tự do'),
        body: _t(
          'Daftar kata, kartu, kuis, dan tata bahasa. Buka kapan saja.',
          'Word list, cards, quiz and grammar. Open them any time.',
          'รายการคำ การ์ด ควิซ และไวยากรณ์ เปิดได้ทุกเมื่อ',
          'Danh sách từ, thẻ, trắc nghiệm và ngữ pháp. Mở lúc nào cũng được.',
        ),
      ),
      HuhuTourStep(
        anchorId: 'shell.tabs',
        title: _t('Belajar, Bicara, Ujian', 'Study, Speak, Tests', 'เรียน พูด การสอบ', 'Học, Nói, Thi'),
        body: _t(
          'Pindah di sini, atau geser layarnya. Segel di kanan membuka Lautan Jiwa, tempat semua angkamu.',
          'Move here, or swipe the screen. The seal on the right opens the Soul Sea, where all your numbers are.',
          'สลับได้ตรงนี้หรือปัดหน้าจอ ตราด้านขวาเปิดทะเลจิต ที่รวมตัวเลขทั้งหมดของคุณ',
          'Chuyển ở đây hoặc vuốt màn hình. Ấn bên phải mở Thức Hải, nơi có mọi con số của bạn.',
        ),
        gatePose: true,
      ),
    ],
    'bct' => [
      HuhuTourStep(
        anchorId: 'bct.hero',
        title: _t('Mandarin untuk kerja', 'Mandarin for work', 'ภาษาจีนเพื่อการทำงาน', 'Tiếng Trung công việc'),
        body: _t(
          'Kantor, rapat, dan tawar-menawar, dari BCT A ke B. Kata HSK yang sudah kuat ikut membantu di sini.',
          'Office, meetings and bargaining, from BCT A to B. The HSK words you know well help you here too.',
          'ออฟฟิศ ประชุม และต่อรอง ตั้งแต่ BCT A ถึง B คำ HSK ที่แม่นแล้วช่วยที่นี่ด้วย',
          'Văn phòng, họp và thương lượng, từ BCT A đến B. Những từ HSK bạn đã vững cũng giúp ở đây.',
        ),
        gatePose: true,
      ),
      HuhuTourStep(
        anchorId: 'shell.tabs',
        title: _t('Bicara dan Ujian', 'Speak and Tests', 'พูดและการสอบ', 'Nói và Thi'),
        body: _t(
          'Di dunia BCT, kedua tab ini berisi percakapan kerja dan ujian BCT.',
          'In the BCT world these two tabs hold work talks and the BCT exam.',
          'ในโลก BCT สองแท็บนี้มีบทสนทนางานและข้อสอบ BCT',
          'Ở thế giới BCT, hai thẻ này có hội thoại công việc và bài thi BCT.',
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
        title: _t('Kartu bab', 'The chapter’s card', 'การ์ดของบท', 'Thẻ của bài'),
        body: _t(
          'Satu tombol untuk langkahmu berikutnya di bab ini.',
          'One button for your next step in this chapter.',
          'ปุ่มเดียวสำหรับขั้นต่อไปในบทนี้',
          'Một nút cho bước tiếp theo trong bài này.',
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
        title: _t('Simulasi ujian', 'Practice exams', 'ข้อสอบจำลอง', 'Thi thử'),
        body: _t(
          'HSK, HSKK, BCT, dan terobosan ke ranah berikutnya. Waktunya seperti ujian sungguhan.',
          'HSK, HSKK, BCT and the breakthrough to your next realm. The clock runs as in the real exam.',
          'HSK, HSKK, BCT และการทะลวงสู่ระดับถัดไป จับเวลาเหมือนสอบจริง',
          'HSK, HSKK, BCT và đột phá lên cảnh giới kế tiếp. Thời gian như thi thật.',
        ),
        gatePose: true,
      ),
      HuhuTourStep(
        anchorId: 'exam.chart',
        title: _t('Kemajuanmu', 'Your progress', 'ความก้าวหน้าของคุณ', 'Tiến bộ của bạn'),
        body: _t(
          'Kata yang sudah kuat tiap minggu, ketepatan jawabanmu, dan nilai yang lalu.',
          'Strong words week by week, how often you are right, and your past scores.',
          'คำที่แม่นในแต่ละสัปดาห์ ความแม่นยำ และคะแนนที่ผ่านมา',
          'Từ vững theo tuần, độ chính xác và điểm các lần trước.',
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
