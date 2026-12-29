/// 4-language (id, en, th, vi) copy for Huhu Laoshi (老师), Huhu Chinese's offline cognitive & pedagogical guide.
/// Warm, plain, everyday teacher language grounded in educational psychology — never mentions AI.
library;

String lhText(String lang, String id, String en, String th, String vi) => switch (lang) {
  'en' => en,
  'th' => th,
  'vi' => vi,
  _ => id,
};

class LaoshiCopy {
  final String lang;
  const LaoshiCopy(this.lang);

  String _t(String id, String en, String th, String vi) => lhText(lang, id, en, th, vi);

  // ---- Brand & Navigation ----
  String get brand => _t('Huhu Laoshi', 'Huhu Laoshi', 'เหล่าซือหูหู่', 'Lão Sư Huhu');
  String get sealZh => '老师';
  String get orbSemantics => _t(
    'Huhu Laoshi, pembimbing belajarmu',
    'Huhu Laoshi, your study guide',
    'เหล่าซือหูหู่ ผู้ช่วยวางแผนการเรียนของคุณ',
    'Lão Sư Huhu, người hướng dẫn học tập của bạn',
  );
  String get worldHsk => 'HSK';
  String get worldBct => 'BCT';
  String get bctSubTag => _t('Mandarin Kerja', 'Business Mandarin', 'ภาษาจีนธุรกิจ', 'Tiếng Trung công sở');

  // ---- Psychological Energy Check-In (清 · 平 · 倦) ----
  String get energyLabel => _t('Energi hari ini', 'Energy today', 'พลังใจวันนี้', 'Năng lượng hôm nay');

  // ---- 4 Tactile Click-Click Seals (策 · 镜 · 字 · 秘) ----
  String get sealMemory => _t('Ingatan', 'Memory', 'ความจำ', 'Trí nhớ');

  // ---- Greetings ----
  String greetingForHour(int hour) {
    if (hour < 11) return _t('Selamat pagi', 'Good morning', 'สวัสดีตอนเช้า', 'Chào buổi sáng');
    if (hour < 15) return _t('Selamat siang', 'Good afternoon', 'สวัสดีตอนบ่าย', 'Chào buổi trưa');
    if (hour < 19) return _t('Selamat sore', 'Good evening', 'สวัสดีตอนเย็น', 'Chào buổi chiều');
    return _t('Selamat malam', 'Good night', 'ราตรีสวัสดิ์', 'Chào buổi tối');
  }

  // ---- Tab 0: Racikan (Plan & ROI) ----
  String milestoneArrow(String from, String to, int remain) => _t(
    '$from -> $to · $remain kata lagi',
    '$from -> $to · $remain words to go',
    '$from -> $to · อีก $remain คำ',
    '$from -> $to · còn $remain từ',
  );
  String bctMilestoneArrow(String rank, String nextRank, int need) => _t(
    '$rank -> $nextRank · $need kata kerja lagi',
    '$rank -> $nextRank · $need work words left',
    '$rank -> $nextRank · อีก $need คำธุรกิจ',
    '$rank -> $nextRank · còn $need từ công sở',
  );

  // ---- Verdicts (Psychologically Calibrated Plain Language) ----
  String verdictNewbieHsk() => _t(
    'Langkah pertama cukup ringan saja — tes singkat atau 5 kata awal sudah langsung menyalakan radar belajarmu.',
    'Start light — a quick placement check or 5 first words is plenty to wake up your memory map.',
    'เริ่มต้นเบาๆ ด้วยการวัดระดับสั้นๆ หรือ 5 คำแรก ก็เพียงพอแล้วสำหรับวันนี้',
    'Bắt đầu thật nhẹ nhàng — kiểm tra nhanh hoặc 5 từ đầu tiên là đủ cho hôm nay.',
  );
  String verdictNewbieBct() => _t(
    'Mari buka kosakata kerja BCT A paling sering dipakai di kantor — 3 menit pertama sudah terasa langsung di situasi nyata.',
    'Let us unlock core BCT A office words — your first 3 minutes map directly to real workplace talks.',
    'มาเริ่มจากคำศัพท์สำนักงาน BCT A ที่ใช้บ่อยที่สุด แค่ 3 นาทีแรกก็นำไปใช้จริงได้แล้ว',
    'Hãy bắt đầu với từ vựng công sở BCT A cốt lõi — chỉ 3 phút đầu là dùng được ngay.',
  );
  String verdictTired() => _t(
    'Saat sedang lelah, cukup jaga ritme tanpa memaksa. 3 menit kartu akrab tanpa kata baru sudah merawat ingatanmu.',
    'When energy is low, keep it effortless. 3 minutes of familiar words with zero new load protects what you built.',
    'วันที่เหนื่อย แค่รักษาจังหวะเบาๆ ก็พอ 3 นาทีกับคำที่คุ้นเคยโดยไม่เพิ่มคำใหม่ช่วยดูแลความจำได้แล้ว',
    'Hôm nay hơi mệt thì cứ giữ nhịp nhẹ nhàng. 3 phút ôn từ quen, không thêm từ mới là đủ giữ vững trí nhớ.',
  );
  String verdictComeback(int gapDays, int heldCount) => _t(
    'Selamat datang kembali — jeda $gapDays hari tidak menghapus $heldCount kata yang sudah kamu tanam. Sentuh 5 kartu akrab biar hangat lagi.',
    'Welcome back — a $gapDays-day pause did not erase the $heldCount words you built. Touch 5 familiar words to warm up gently.',
    'ยินดีต้อนรับกลับมา การพักไป $gapDays วันไม่ได้ลบ $heldCount คำที่คุณสร้างไว้ เริ่มอุ่นเครื่องเบาๆ สัก 5 คำนะ',
    'Chào mừng trở lại — nghỉ $gapDays ngày không làm mất $heldCount từ bạn đã tích lũy. Khởi động lại thật nhẹ nhàng nhé.',
  );
  String verdictFrustrated(int pct) => _t(
    'Skor $pct% bukan gagal — otakmu baru saja memilah kata mirip yang menipu. Pegang kartu akrab dulu supaya ritmemu pulih tenang.',
    '$pct% is not failure — your brain was sorting out tricky look-alikes. Let us start with easy familiar wins to restore flow.',
    'คะแนน $pct% ไม่ใช่ความล้มเหลว สมองกำลังแยกคำคล้ายที่ชวนสับสน มาเก็บชัยชนะเล็กๆ ให้มั่นใจก่อนนะ',
    'Điểm $pct% không phải thất bại — não bạn vừa phân tách những từ dễ nhầm. Ôn vài từ quen trước để lấy lại tự tin nhé.',
  );
  String verdictCliff(int tomorrowDue, int chunk) => _t(
    'Besok ada lonjakan $tomorrowDue kartu yang siap diulang. Cicil $chunk kartu ringan hari ini supaya besok belajarnya tetap santai.',
    'Tomorrow brings a wave of $tomorrowDue due reviews. Pre-clearing $chunk light ones today keeps tomorrow calm and easy.',
    'พรุ่งนี้จะมีรอบทบทวน $tomorrowDue คำ ลองแบ่งทบทวนเบาๆ วันนี้สัก $chunk คำเพื่อให้พรุ่งนี้สบายขึ้น',
    'Ngày mai có đợt ôn $tomorrowDue từ. Chia trước $chunk từ nhẹ hôm nay để ngày mai thật thong thả.',
  );
  String verdictExam(int daysLeft, int lv) => _t(
    '$daysLeft hari menuju target HSK $lv. Fokus ke kata yang hampir matang agar akurasimu stabil di atas 90%.',
    '$daysLeft days to your HSK $lv target. Locking in nearly solid words now keeps test recall steady above 90%.',
    'อีก $daysLeft วันจะถึงเป้าหมาย HSK $lv เน้นย้ำคำที่ใกล้แม่นเพื่อรักษาระดับความจำให้เกิน 90%',
    'Còn $daysLeft ngày tới mục tiêu HSK $lv. Khóa chặt nhóm từ sắp vững để giữ độ chính xác trên 90%.',
  );
  String verdictBreakthrough(int lv) => _t(
    'Fondasi HSK $lv sudah cukup matang untuk ujian naik tahap! Segarkan sedikit kata ragu sebelum membuka gerbang berikutnya.',
    'Your HSK $lv foundation is ready for the breakthrough trial! Brush up shaky words first, then step through cleanly.',
    'พื้นฐาน HSK $lv ของคุณพร้อมสำหรับด่านทดสอบแล้ว ทบทวนคำที่ยังลังเลอีกนิดก่อนข้ามขั้นได้เลย',
    'Nền tảng HSK $lv của bạn đã sẵn sàng vượt ải! Ôn nhanh vài từ còn lưỡng lự rồi bứt phá nhé.',
  );
  String verdictSoulBridge(String title, int score) => _t(
    'Fokus pilihanmu: $title ($score%). Ini racikan praktis paling pas agar progresmu seimbang.',
    'Your chosen focus: $title ($score%). Here is the sharpest practical mix to strengthen it today.',
    'จุดเน้นที่คุณเลือก: $title ($score%) นี่คือชุดฝึกที่ตรงจุดที่สุดสำหรับวันนี้',
    'Trọng tâm bạn chọn: $title ($score%). Đây là lộ trình thực tế nhất để củng cố ngay hôm nay.',
  );
  String verdictSteadyHsk(int streak, String weakAxis, int weakPct) => _t(
    streak >= 3
        ? 'Ritme $streak hari sudah mantap. Hari ini paling efektif menyentuh $weakAxis ($weakPct%) agar kemampuanmu naik merata.'
        : 'Ritmemu mulai rapi. Sentuhan singkat di $weakAxis ($weakPct%) hari ini memberi lompatan ingat paling besar.',
    streak >= 3
        ? 'Your $streak-day rhythm is steady. Lifting $weakAxis ($weakPct%) today gives the highest memory return per minute.'
        : 'Your pace is taking shape. Focusing briefly on $weakAxis ($weakPct%) today brings your skills into balance.',
    streak >= 3
        ? 'ความต่อเนื่อง $streak วันกำลังดี วันนี้เน้นเสริมด้าน $weakAxis ($weakPct%) จะได้ผลคุ้มค่าที่สุด'
        : 'จังหวะการเรียนเริ่มลงตัวแล้ว เสริมด้าน $weakAxis ($weakPct%) เล็กน้อยวันนี้ช่วยให้สมดุลขึ้นมาก',
    streak >= 3
        ? 'Nhịp $streak ngày đang rất đều. Hôm nay chạm nhẹ vào $weakAxis ($weakPct%) sẽ tăng hiệu quả cao nhất.'
        : 'Nhịp học đang vào guồng. Dành ít phút cho $weakAxis ($weakPct%) hôm nay giúp các kỹ năng cân bằng hơn.',
  );
  String verdictBctWaitExam(String book) => _t(
    'Kosakata BCT $book sudah cukup matang untuk naik pangkat! Coba simulasi BCT $book satu putaran agar resmi terbuka.',
    'Your BCT $book vocabulary is ready for promotion! Sit a BCT $book mock round to unlock the next rank.',
    'คำศัพท์ BCT $book พร้อมเลื่อนขั้นแล้ว ลองทำข้อสอบจำลอง BCT $book หนึ่งรอบเพื่อปลดล็อกระดับถัดไป',
    'Từ vựng BCT $book đã đủ độ chín để thăng cấp! Thử một lượt mô phỏng BCT $book để mở bậc mới nhé.',
  );
  String verdictBctSteady(String strongTitle, int strongPct, String weakTitle, int weakPct) => _t(
    '$strongTitle sudah $strongPct% kokoh. Selipkan $weakTitle ($weakPct%) hari ini agar kesiapan kerjamu makin utuh.',
    '$strongTitle is solid at $strongPct%. Mix in $weakTitle ($weakPct%) today to round out your workplace Mandarin.',
    'หมวด $strongTitle แม่นยำถึง $strongPct% แล้ว เติมหมวด $weakTitle ($weakPct%) วันนี้เพื่อให้พร้อมทำงานครบด้าน',
    'Mảng $strongTitle đã vững $strongPct%. Bổ sung thêm $weakTitle ($weakPct%) hôm nay để tiếng Trung công sở toàn diện hơn.',
  );

  // ---- Step Titles & Details ----
  String stepDueTitle(int n) =>
      _t('Ulang $n kata', 'Review $n words', 'ทบทวน $n คำ', 'Ôn $n từ');
  String get stepDueSub => _t(
    'Dipilih sebelum kurva ingat turun di bawah 90%',
    'Scheduled right before recall drops below 90%',
    'คัดคำที่กำลังจะลืมก่อนความจำลดต่ำกว่า 90%',
    'Chọn lọc đúng lúc trí nhớ chuẩn bị giảm dưới 90%',
  );
  String stepPreemptTitle(int n) =>
      _t('Cicil $n Kartu Besok', 'Pre-Clear $n Tomorrow Cards', 'ทยอยเก็บคำพรุ่งนี้ล่วงหน้า $n คำ', 'Ôn trước $n từ ngày mai');
  String stepPreemptSub(int tomorrowDue) => _t(
    'Meratakan lonjakan $tomorrowDue ulasan besok agar tetap ringan',
    'Smooths tomorrow’s $tomorrowDue-card spike into calm bites',
    'ลดความหนาแน่นของรอบพรุ่งนี้ ($tomorrowDue คำ) ให้เบาลง',
    'San phẳng đỉnh ôn $tomorrowDue từ ngày mai cho nhẹ đầu',
  );
  String stepCalmTitle(int n) =>
      _t('Sapa $n Kartu Paling Akrab', 'Warm Up with $n Familiar Words', 'ทักทายคำคุ้นเคย $n คำ', 'Ôn nhẹ $n từ quen thuộc');
  String get stepCalmSub => _t(
    'Tanpa kata baru · menjaga ritme tanpa beban',
    'Zero new words · easy wins to keep momentum',
    'ไม่เพิ่มคำใหม่ · เก็บความมั่นใจแบบสบายๆ',
    'Không thêm từ mới · giữ nhịp nhẹ nhàng không áp lực',
  );
  String stepLeechTitle(int n) =>
      _t('Bedah $n Tantangan Ingatan', 'Unlock $n Tricky Words', 'เจาะลึกคำจำยาก $n คำ', 'Gỡ nút thắt $n từ khó nhớ');
  String get stepLeechSub => _t(
    'Kata mirip yang paling sering bikin ragu belakangan',
    'Your trickiest recent words in a focused mini drill',
    'รวมคำคล้ายที่สับสนบ่อยมาฝึกแยกให้ชัดเจน',
    'Luyện riêng những cặp từ dễ nhầm nhất gần đây',
  );
  String get stepEarTitle => _t('Telinga Tajam: Bunyi Mirip', 'Sharp Ear: Similar Sounds', 'หูไว: แยกเสียงคล้าย', 'Tai thính: Âm gần giống');
  String stepEarSub(int pairs) => _t(
    '$pairs pasang bunyi & nada siap dilatih sadar',
    '$pairs sound & tone pairs ready for crisp practice',
    '$pairs คู่เสียงและวรรณยุกต์ที่รอฝึกแยกแยะ',
    '$pairs cặp thanh điệu & phụ âm sẵn sàng luyện nghe',
  );
  String stepGrammarTitle(int lv) =>
      _t('Pola Kalimat HSK $lv', 'HSK $lv Grammar Patterns', 'ไวยากรณ์ HSK $lv', 'Ngữ pháp HSK $lv');
  String get stepGrammarSub =>
      _t('Susun contoh praktis agar hafalan aktif dipakai', 'Turn passive words into real sentence structure', 'นำคำศัพท์มาประกอบเป็นประโยคใช้งานจริง', 'Biến từ vựng thành câu hoàn chỉnh');
  String stepChapterWordsSub(String tag, String title) => _t(
    'Fokus kata inti $tag ($title) agar bab cepat mantap',
    'Focus core words in $tag ($title) to advance the chapter',
    'เน้นคำศัพท์หลักของ $tag ($title) เพื่อผ่านบทนี้',
    'Tập trung từ cốt lõi của $tag ($title) để hoàn thành chương',
  );
  String stepChapterGrammarTitle(String tag) => _t(
    'Tata Bahasa $tag',
    '$tag Grammar',
    'ไวยากรณ์ $tag',
    'Ngữ pháp $tag',
  );
  String stepChapterGrammarSub(String title) => _t(
    'Tuntaskan pola kalimat di $title untuk membuka langkah berikutnya',
    'Finish the sentence patterns in $title to unlock the next step',
    'ฝึกโครงสร้างประโยคใน $title เพื่อเปิดขั้นถัดไป',
    'Hoàn thành mẫu câu trong $title để mở bước tiếp theo',
  );
  String stepChapterMissionTitle(String tag) => _t(
    'Dialog $tag',
    '$tag Dialogue',
    'บทสนทนา $tag',
    'Hội thoại $tag',
  );
  String stepChapterMissionSub(String title) => _t(
    'Selesaikan percakapan $title untuk menuntaskan bab ini',
    'Complete the $title conversation to finish this chapter',
    'ฝึกบทสนทนา $title ให้ครบเพื่อจบบทนี้',
    'Hoàn thành hội thoại $title để khép lại chương này',
  );
  String get stepDailyTalkTitle =>
      _t('Percakapan Harian Offline', 'Offline Daily Conversation', 'บทสนทนาประจำวันออฟไลน์', 'Hội thoại hằng ngày ngoại tuyến');
  String get stepDailyTalkSub => _t(
    '1 situasi nyata 4 babak tanpa koneksi',
    '4 natural turns in a real-life Mandarin scene',
    'สถานการณ์จริง 4 รอบแบบไม่ต้องต่อเน็ต',
    'Tình huống thực tế 4 lượt hoàn toàn ngoại tuyến',
  );
  String get stepShadowHskTitle => _t('Shadowing Kalimat HSK', 'HSK Sentence Shadowing', 'ฝึกพูดตามประโยค HSK', 'Đọc đuổi theo câu HSK');
  String get stepShadowHskSub => _t(
    'Tirukan intonasi alami penutur asli',
    'Match natural Mandarin rhythm & tone flow',
    'เลียนเสียงและจังหวะการพูดอย่างเป็นธรรมชาติ',
    'Bắt nhịp ngữ điệu tiếng Trung tự nhiên',
  );
  String get stepBtTitle => _t('Ujian Naik Tahap (突破)', 'Breakthrough Trial (突破)', 'บททดสอบเลื่อนขั้น (突破)', 'Thử thách thăng bậc (突破)');
  String get stepBtSub => _t(
    'Semua syarat dasar sudah siap — ayo buka gerbang baru',
    'Your level foundation is solid — test and advance',
    'พื้นฐานครบแล้ว มาทดสอบเพื่อเปิดบทถัดไป',
    'Nền tảng đã vững — kiểm tra để mở chặng mới',
  );
  String get stepFirstCardsTitle => _t('5 Kartu Pertama HSK 1', 'First 5 HSK 1 Words', '5 คำแรกของ HSK 1', '5 từ đầu tiên HSK 1');
  String get stepFirstCardsSub =>
      _t('Kenali bunyi, nada, dan bentuk dasarnya', 'Hear each tone and see the stroke shape clearly', 'ฟังเสียง วรรณยุกต์ และจำรูปอักษรจีนพื้นฐาน', 'Nghe thanh điệu và làm quen mặt chữ cơ bản');

  // BCT steps
  String stepBctReviewTitle(int n, String book) =>
      _t('Ulang $n kata', 'Review $n words', 'ทบทวน $n คำ', 'Ôn $n từ');
  String get stepBctReviewSub =>
      _t('Kata kantor yang waktunya diulang', 'Work words that are due today', 'คำศัพท์ทำงานที่ถึงรอบทบทวนพอดี', 'Từ công việc đã đến lúc ôn');
  String stepBctTopicTitle(String topicName) =>
      topicName;
  String get stepBctTopicSub => _t(
    'Kartu dari topik terlemahmu',
    'Cards from your weakest topic',
    'เสริมหมวดงานที่ยังน้อยให้สมดุลขึ้นทีละขั้น',
    'Củng cố mảng từ công việc yếu nhất từng bước',
  );
  String get stepBctTalkTitle => _t('Bicara dengan klien', 'Talk to a client', 'คุยกับลูกค้า', 'Nói chuyện với khách');
  String get stepBctTalkSub => _t(
    'Rapat, tawar-menawar, atau keluhan',
    'A meeting, a deal or a complaint',
    'ซ้อมโต้ตอบการประชุม ต่อรอง และดูแลลูกค้า',
    'Luyện phản xạ họp, đàm phán & xử lý khách hàng',
  );
  String get stepShadowBctTitle => _t('Shadowing Kalimat BCT', 'BCT Sentence Shadowing', 'ฝึกพูดตามประโยค BCT', 'Đọc đuổi câu BCT');
  String get stepShadowBctSub => _t(
    '10 kalimat kantor siap ucap dengan lugas',
    'Speak 10 real workplace sentences cleanly',
    'ฝึกออกเสียงประโยคสำนักงานจริง 10 ประโยค',
    'Nói trôi chảy 10 câu giao tiếp văn phòng',
  );
  String stepBctMockTitle(String book) =>
      _t('Simulasi Ujian BCT $book', 'BCT $book Mock Test', 'ข้อสอบจำลอง BCT $book', 'Thi thử BCT $book');
  String get stepBctMockSub => _t(
    'Lulus satu kali untuk naik pangkat',
    'Pass once to reach the next rank',
    'ทำข้อสอบจำลอง 1 รอบเพื่อเปิดระดับถัดไป',
    'Hoàn thành 1 lượt thi thử để mở bậc mới',
  );

  // ---- the mirror
  String get axisRecall => _t('Ingat', 'Recall', 'ความจำ', 'Nhớ lâu');
  String get axisListen => _t('Dengar', 'Listen', 'การฟัง', 'Nghe');
  String get axisMeaning => _t('Arti', 'Meaning', 'ความหมาย', 'Nghĩa');
  String get axisGrammar => _t('Tata bahasa', 'Grammar', 'ไวยากรณ์', 'Ngữ pháp');
  String get axisActive => _t('Aktif', 'Active', 'สม่ำเสมอ', 'Tích cực');

  String get bctAxisMeeting => _t('Rapat', 'Meetings', 'ประชุม', 'Họp hành');
  String get bctAxisEmail => _t('Surel', 'Writing', 'อีเมล/เอกสาร', 'Thư tín');
  String get bctAxisLogistics => _t('Logistik', 'Logistics', 'โลจิสติกส์', 'Logistics');
  String get bctAxisContract => _t('Kontrak', 'Finance', 'สัญญา/การเงิน', 'Hợp đồng');
  String get bctAxisSpeak => _t('Bicara', 'Speaking', 'พูดคุยงาน', 'Giao tiếp');

  String get openSoulStats => _t(
    'Buka Lautan Jiwa & Statistik',
    'Open Soul Sea & Statistics',
    'เปิดทะเลจิตและสถิติ',
    'Mở Thức Hải & Thống kê',
  );
  String get openBctStats => _t('Buka Lautan Niaga', 'Open Trade Sea', 'เปิดทะเลธุรกิจ', 'Mở Thương Hải');

  // ---- Root-Cause Forensics ----
  String get fxFreshHeadline => _t(
    'Belum ada kata yang sering salah.',
    'No words you keep missing yet.',
    'ยังไม่มีคำที่ผิดบ่อย',
    'Chưa có từ nào hay sai.',
  );
  String get fxFreshDetail => _t(
    'Sesudah kira-kira 10 soal, di sini kelihatan apa yang sering tertukar.',
    'After about 10 questions you will see here what gets mixed up.',
    'หลังตอบราว 10 ข้อ จะเห็นตรงนี้ว่าอะไรที่สับสนบ่อย',
    'Sau khoảng 10 câu, ở đây sẽ thấy điều gì hay bị nhầm.',
  );
  String fxToneHeadline(String pair) =>
      _t(
    'Nada yang mirip: $pair',
    'Similar tones: $pair',
    'วรรณยุกต์คล้ายกัน: $pair',
    'Thanh điệu gần giống: $pair',
  );
  String get fxToneDetail => _t(
    'Artinya kamu tahu. Nadanya yang masih tertukar saat mendengar cepat.',
    'You know the meaning. The tones still swap in fast speech.',
    'คุณรู้ความหมายแล้ว แต่ยังสลับวรรณยุกต์เวลาฟังเร็ว',
    'Bạn biết nghĩa rồi. Nghe nhanh thì vẫn nhầm thanh.',
  );
  String fxInitialHeadline(String pair) => _t(
    'Awal kata yang mirip: $pair',
    'Similar first sounds: $pair',
    'เสียงต้นคล้ายกัน: $pair',
    'Âm đầu gần giống: $pair',
  );
  String get fxInitialDetail => _t(
    'Bunyi seperti zh dan z masih tertukar. Dua menit Telinga Tajam sudah menolong.',
    'Sounds like zh and z still swap. Two minutes of Sharp Ear help.',
    'เสียงอย่าง zh กับ z ยังสลับกัน ฝึกหูไวสองนาทีก็ช่วยได้',
    'Những âm như zh và z vẫn còn lẫn. Hai phút Tai thính là đỡ ngay.',
  );
  String fxFinalHeadline(String pair) => _t(
    'Akhir kata yang mirip: $pair',
    'Similar endings: $pair',
    'เสียงท้ายคล้ายกัน: $pair',
    'Âm cuối gần giống: $pair',
  );
  String get fxFinalDetail => _t(
    '-n dan -ng terdengar hampir sama. Dengarkan bagian akhirnya.',
    '-n and -ng sound almost alike. Listen to the end of the word.',
    '-n กับ -ng ฟังเกือบเหมือนกัน ตั้งใจฟังท้ายคำ',
    '-n và -ng nghe gần như nhau. Hãy nghe kỹ phần cuối.',
  );
  String fxVisualHeadline(String pair) => _t(
    'Huruf yang mirip: $pair',
    'Look-alike characters: $pair',
    'ตัวอักษรคล้ายกัน: $pair',
    'Chữ gần giống: $pair',
  );
  String get fxVisualDetail => _t(
    'Bentuknya hampir sama. Tulis masing-masing sekali, bedanya langsung kelihatan.',
    'Their shapes are close. Write each once and you will see the difference.',
    'รูปใกล้เคียงกัน เขียนอย่างละครั้งจะเห็นความต่าง',
    'Mặt chữ gần nhau. Viết mỗi chữ một lần là thấy khác.',
  );
  String fxQuadSharp(double sec, int acc) => _t(
    'Cepat dan tepat, $acc% benar',
    'Fast and right, $acc% correct',
    'เร็วและแม่น ถูก $acc%',
    'Nhanh và đúng, $acc% chính xác',
  );
  /// (BCT keeps no answer times: only how much was right is said, QA M5)
  String fxBctSharp(int acc) => _t(
    'Hampir selalu tepat, $acc% benar',
    'Nearly always right, $acc% correct',
    'แม่นเกือบทุกครั้ง ถูก $acc%',
    'Gần như luôn đúng, $acc% chính xác',
  );
  String fxBctCareful(int acc) => _t(
    'Sudah bagus, $acc% benar',
    'Going well, $acc% correct',
    'ทำได้ดี ถูก $acc%',
    'Khá tốt, $acc% chính xác',
  );
  String get fxBctCarefulDetail => _t(
    'Ulang dulu kata yang masih meleset.',
    'Go over the words you still miss.',
    'ทวนคำที่ยังพลาดก่อน',
    'Ôn lại những từ còn sai.',
  );
  String get fxQuadSharpDetail => _t(
    'Kamu siap untuk bahan baru.',
    'You are ready for something new.',
    'คุณพร้อมสำหรับเนื้อหาใหม่',
    'Bạn sẵn sàng cho bài mới.',
  );
  String fxQuadCareful(double sec, int acc) => _t(
    'Pelan tapi tepat, $acc% benar',
    'Slow but right, $acc% correct',
    'ช้าแต่แม่น ถูก $acc%',
    'Chậm mà đúng, $acc% chính xác',
  );
  String get fxQuadCarefulDetail => _t(
    'Latihan mendengar singkat membuat jawabanmu lebih cepat.',
    'A little listening makes your answers quicker.',
    'ฝึกฟังสั้นๆ จะช่วยให้ตอบได้เร็วขึ้น',
    'Luyện nghe ngắn giúp bạn trả lời nhanh hơn.',
  );
  String fxQuadFastSloppy(double sec, int acc) => _t(
    'Agak terburu-buru, $acc% benar',
    'A little rushed, $acc% correct',
    'รีบไปหน่อย ถูก $acc%',
    'Hơi vội, $acc% chính xác',
  );
  String get fxQuadFastSloppyDetail => _t(
    'Tunggu satu detik sebelum menjawab, dan lihat nadanya.',
    'Wait one second before you answer, and look at the tone.',
    'รอหนึ่งวินาทีก่อนตอบ แล้วดูวรรณยุกต์',
    'Chờ một giây trước khi trả lời và nhìn thanh điệu.',
  );
  String fxQuadRebuild(double sec, int acc) => _t(
    'Masih berat, $acc% benar',
    'Still heavy going, $acc% correct',
    'ยังหนักอยู่ ถูก $acc%',
    'Còn nặng, $acc% chính xác',
  );
  String get fxQuadRebuildDetail => _t(
    'Ulang kartu yang akrab dulu. Kata baru bisa menunggu.',
    'Go back to cards you know. New words can wait.',
    'ทวนคำที่คุ้นก่อน คำใหม่รอได้',
    'Ôn thẻ quen trước. Từ mới có thể chờ.',
  );

  // ---- Weather (7 Days) ----

  /// Monday first
  List<String> get dayNames => switch (lang) {
    'en' => const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    'th' => const ['จ', 'อ', 'พ', 'พฤ', 'ศ', 'ส', 'อา'],
    'vi' => const ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'],
    _ => const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'],
  };
  List<String> dayShort(int todayWeekday, int count) {
    final w = dayNames;
    final tod = _t('Kini', 'Now', 'วันนี้', 'Nay');
    return [
      for (var i = 0; i < count; i++) i == 0 ? tod : w[(todayWeekday - 1 + i) % 7],
    ];
  }

  // ---- Tab 2: Ingatan (Leech / Memory Challenges) ----
  String tipConfusedTwin(String twin) => _t(
    'Sering tertukar dengan $twin. Bandingkan bentuknya, lalu tulis sekali.',
    'Often mixed up with $twin. Compare the shapes, then write it once.',
    'มักสับสนกับ $twin เทียบรูปแล้วเขียนหนึ่งครั้ง',
    'Hay nhầm với $twin. So mặt chữ rồi viết một lần.',
  );
  String get tipTonePair => _t(
    'Nadanya mudah mengecoh. Dengarkan, lalu tirukan pelan-pelan.',
    'Its tones are easy to mishear. Listen, then repeat slowly.',
    'วรรณยุกต์ฟังผิดง่าย ฟังแล้วพูดตามช้าๆ',
    'Thanh điệu dễ nghe nhầm. Nghe rồi đọc theo chậm rãi.',
  );
  String get tipHighLapse => _t(
    'Kata ini gampang lepas. Kalau hari ini benar, ulangan berikutnya jadi lebih jauh.',
    'This word slips away easily. Get it right today and its next review moves further off.',
    'คำนี้ลืมง่าย ถ้าวันนี้ตอบถูก รอบทวนถัดไปจะห่างขึ้น',
    'Từ này hay quên. Hôm nay nhớ đúng thì lần ôn sau sẽ cách xa hơn.',
  );
  String get tipStarter => _t(
    'Kata dasar yang sering dipakai.',
    'A basic word you will use a lot.',
    'คำพื้นฐานที่ใช้บ่อย',
    'Từ cơ bản, dùng rất nhiều.',
  );

  // ---- Tab 3: Gulungan (10 Hidden Tools, 3 Chapters) ----
  List<String> get chapters => [
    _t('I. Dasar', 'I. Core', 'I. พื้นฐาน', 'I. Cốt lõi'),
    _t('II. Suara', 'II. Sound', 'II. เสียงพูด', 'II. Âm thanh'),
    _t('III. Kerja', 'III. Career', 'III. ธุรกิจ', 'III. Công sở'),
  ];

  String scrollTitle(String id) => switch (id) {
    'cards' => _t('Kartu dan kuis', 'Cards and quiz', 'การ์ดและควิซ', 'Thẻ và Trắc nghiệm'),
    'grammar' => _t('Tata bahasa', 'Grammar', 'หนังสือไวยากรณ์', 'Sách ngữ pháp'),
    'sim' => _t('Simulasi ujian', 'Mock exam', 'ข้อสอบจำลอง HSK/BCT', 'Thi thử HSK/BCT'),
    'stats' => _t('Statistik', 'Statistics', 'สถิติ', 'Thống kê'),
    'write' => _t('Tulis hanzi', 'Write hanzi', 'เขียนอักษรจีน', 'Viết chữ Hán'),
    'ear' => _t('Telinga tajam', 'Sharp ear', 'หูไว', 'Tai thính'),
    'dailytalk' => _t('Percakapan harian', 'Daily talk', 'สนทนาประจำวัน', 'Hội thoại hằng ngày'),
    'bct_talk' => _t('Bicara BCT', 'BCT talk', 'ฝึกพูดธุรกิจ BCT', 'Luyện nói BCT'),
    'shadow' => _t('Shadowing', 'Shadowing', 'ฝึกพูดตามประโยค', 'Đọc đuổi theo câu'),
    _ => _t('Cadangan data', 'Backup', 'สำรองข้อมูล', 'Sao lưu'),
  };

  String scrollWhy(String id) => switch (id) {
    'cards' => _t('Ulang kata tepat sebelum lupa.', 'Review words just before you forget them.', 'ทวนคำก่อนที่จะลืม', 'Ôn từ ngay trước khi quên.'),
    'grammar' => _t('Pola kalimat dengan contoh dan latihannya.', 'Sentence patterns with examples and practice.', 'โครงสร้างประโยคพร้อมตัวอย่างและแบบฝึก', 'Mẫu câu kèm ví dụ và bài tập.'),
    'sim' => _t('Soal buatan kami, pakai waktu.', 'Our own questions, against the clock.', 'ข้อสอบที่เราเขียนเอง จับเวลา', 'Câu hỏi do chúng tôi soạn, có bấm giờ.'),
    'stats' => _t('Hari belajarmu dan kata yang menunggu.', 'Your study days and the words that are waiting.', 'วันที่คุณเรียนและคำที่รออยู่', 'Những ngày bạn học và các từ đang chờ.'),
    'write' => _t('Urutan goresan, satu huruf sekali.', 'Stroke order, one character at a time.', 'ลำดับขีดทีละตัว', 'Thứ tự nét, từng chữ một.'),
    'ear' => _t('Bedakan bunyi yang mirip.', 'Tell apart sounds that are alike.', 'แยกเสียงที่คล้ายกัน', 'Phân biệt các âm gần giống.'),
    'dailytalk' => _t('Percakapan pendek tentang keseharian.', 'Short talks about everyday life.', 'บทสนทนาสั้นๆ ในชีวิตประจำวัน', 'Hội thoại ngắn về đời sống hằng ngày.'),
    'bct_talk' => _t('Rapat, tawar-menawar, dan bicara dengan klien.', 'Meetings, bargaining and talking to clients.', 'ประชุม ต่อรอง และคุยกับลูกค้า', 'Họp, thương lượng và nói chuyện với khách.'),
    'shadow' => _t('Tirukan kalimatnya tepat sesudah suaranya.', 'Repeat each line right after the voice.', 'พูดตามทันทีหลังเสียง', 'Nhại lại câu ngay sau giọng đọc.'),
    _ => _t('Simpan progresmu ke file atau Google Drive.', 'Keep your progress in a file or on Google Drive.', 'เก็บความก้าวหน้าไว้ในไฟล์หรือ Google Drive', 'Lưu tiến độ vào tệp hoặc Google Drive.'),
  };

  // ---- Post-Session Calibrated Closure (Selesai Sesi) ----
  String closureRemark({required int pct, required int ok, required int total, bool bct = false}) {
    if (total <= 0) {
      return _t(
        'Sesi ditutup tenang. Setiap langkah kecil tetap menghitung ritmemu.',
        'Session closed calmly. Every small visit keeps your habit warm.',
        'จบเซสชันอย่างสงบ ทุกก้าวเล็กๆ ล้วนช่วยรักษาจังหวะของคุณ',
        'Khép lại phiên học nhẹ nhàng. Mỗi lần ghé đều giữ nhịp thói quen.',
      );
    }
    if (pct >= 85) {
      return bct
          ? _t(
              'Tajam sekali! Istilah kerja ini sudah siap kamu pakai saat rapat.',
              'Sharp! These work words are ready for your next meeting.',
              'คมมาก! ศัพท์ทำงานเหล่านี้พร้อมใช้ในการประชุมแล้ว',
              'Rất sắc bén! Những từ công sở này đã sẵn sàng cho cuộc họp.',
            )
          : _t(
              'Mantap! Ingatanmu kuat. Istirahatkan mata sebentar, ya.',
              'Well done! Your memory is strong. Rest your eyes for a moment.',
              'ยอดเยี่ยม! ความจำของคุณแม่นมาก พักสายตาสักครู่นะ',
              'Rất vững! Bạn nhớ rất tốt. Nghỉ mắt một chút nhé.',
            );
    }
    if (pct >= 65) {
      return _t(
        'Langkah bagus! Yang tadi salah akan muncul lagi, jadi tidak ada yang hilang.',
        'Good progress! What you missed will come back, so nothing gets lost.',
        'ก้าวหน้าได้ดี! คำที่พลาดจะกลับมาให้ทบทวนอีก',
        'Tiến bộ tốt! Những từ sai sẽ xuất hiện lại để bạn ôn.',
      );
    }
    return _t(
      'Ronde ini memang berat. Ulangi yang salah sekarang, atau istirahat dulu.',
      'That was a hard one. Redo the misses now, or take a break first.',
      'รอบนี้ยากหน่อย ทำข้อที่ผิดอีกครั้งตอนนี้ หรือพักก่อนก็ได้',
      'Lượt này khó thật. Làm lại câu sai ngay, hoặc nghỉ một chút.',
    );
  }
}
