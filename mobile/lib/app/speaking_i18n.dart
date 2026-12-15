/// 4-language (id, en, th, vi) copy for offline Sentence Shadowing (HSK & BCT),
/// HSK 1–6 Daily Conversation (with Local AI Coach), Soul Sea Statistics tabs, and Streak Widget.
library;

String spkText(String lang, String id, String en, String th, String vi) => switch (lang) {
  'en' => en,
  'th' => th,
  'vi' => vi,
  _ => id,
};

/// Localized strings for the Speaking Suite, Advanced Stats, and Streak Widget (`id`, `en`, `th`, `vi`).
class SpeakingCopy {
  final String lang;
  const SpeakingCopy(this.lang);

  String _t(String id, String en, String th, String vi) => spkText(lang, id, en, th, vi);

  // ---- Speaking Hub & Shadowing (HSK vs BCT separated) ----
  String get freeSection =>
      _t('Latihan bebas offline', 'Offline free practice', 'ฝึกพูดอิสระแบบออฟไลน์', 'Luyện nói tự do ngoại tuyến');

  String get shadowHskTitle => _t('Shadowing Kalimat HSK', 'HSK Sentence Shadowing', 'ฝึกพูดตามประโยค HSK', 'Đọc đuổi theo câu HSK');
  String get shadowHskSub => _t(
    '5.334 kalimat HSK 1–6 · HSK 4–6 tanpa pinyin',
    '5,334 HSK 1–6 sentences · No pinyin in HSK 4–6',
    '5,334 ประโยค HSK 1–6 · HSK 4–6 ไม่มีพินอิน',
    '5.334 câu HSK 1–6 · HSK 4–6 không phiên âm',
  );
  String get shadowBctTitle => _t('Shadowing Kalimat BCT', 'BCT Sentence Shadowing', 'ฝึกพูดตามประโยค BCT', 'Đọc đuổi theo câu BCT');
  String get shadowBctSub => _t(
    '1.100 kalimat bisnis BCT A & B · BCT B tanpa pinyin',
    '1,100 BCT A & B sentences · No pinyin in BCT B',
    '1,100 ประโยคธุรกิจ BCT A & B · BCT B ไม่มีพินอิน',
    '1.100 câu thương mại BCT A & B · BCT B không phiên âm',
  );
  String get shadowTitle => shadowHskTitle;
  String get shadowSub => shadowHskSub;

  String get shadowHint => _t(
    'Dengar lalu tirukan. Ketuk huruf merah untuk dengar pelafalannya.',
    'Listen and repeat. Tap any red character to hear it again.',
    'ฟังแล้วพูดตาม แตะตัวอักษรสีแดงเพื่อฟังเสียงอีกครั้ง',
    'Nghe rồi lặp lại. Chạm chữ màu đỏ để nghe lại phát âm.',
  );
  String get shadowDone => _t('Sesi Shadowing Selesai', 'Shadowing Round Complete', 'จบชุดฝึกพูดตามแล้ว', 'Hoàn thành lượt đọc đuổi');
  String get shadowAgain => _t('Latihan 10 Kalimat Lagi', 'Practice 10 More', 'ฝึกเพิ่มอีก 10 ประโยค', 'Luyện thêm 10 câu nữa');
  String get shadowAvg => _t('Rata-rata', 'Average', 'ค่าเฉลี่ย', 'Trung bình');
  String get shadowSkip => _t('Lewati', 'Skip', 'ข้าม', 'Bỏ qua');
  String get finish => _t('Selesai', 'Finish', 'เสร็จสิ้น', 'Hoàn thành');
  String get shadowEmpty => _t('Belum ada kalimat di sumber ini.', 'No sentences available here.', 'ยังไม่มีประโยคในชุดนี้', 'Chưa có câu nào ở mục này.');
  String get peekTr => _t('Intip arti', 'Peek meaning', 'แอบดูคำแปล', 'Xem nghĩa');
  String get hideTr => _t('Sembunyikan arti', 'Hide meaning', 'ซ่อนคำแปล', 'Ẩn nghĩa');
  String get noPinyinBadge => _t('Hanzi Murni · Tanpa Pinyin', 'Hanzi Only · No Pinyin', 'อักษรจีนล้วน · ไม่มีพินอิน', 'Thuần chữ Hán · Không phiên âm');
  String get guidedBadge => _t('Panduan Pinyin', 'Pinyin Guided', 'มีพินอินช่วยอ่าน', 'Có phiên âm hỗ trợ');
  String get midBadge => _t('Pinyin · Arti Ketuk', 'Pinyin · Tap to Peek', 'พินอิน · แตะดูคำแปล', 'Phiên âm · Chạm xem nghĩa');

  // ---- HSK 1–6 Daily Conversation & Local AI Coach ----
  String get dailyTitle => _t('Percakapan Harian HSK', 'HSK Daily Conversation', 'สนทนาชีวิตประจำวัน HSK', 'Hội thoại hàng ngày HSK');
  String get dailySub => _t(
    '120 situasi nyata HSK 1–6 · Varian acak & pelatih AI lokal',
    '120 real-life HSK 1–6 scenes · Random variants & local AI coach',
    '120 สถานการณ์จริง HSK 1–6 · สุ่มรายละเอียดและโค้ช AI ในเครื่อง',
    '120 tình huống HSK 1–6 · Biến thể ngẫu nhiên & AI nội bộ',
  );
  String get dailyPick => _t('Pilih topik percakapan', 'Pick a conversation topic', 'เลือกหัวข้อสนทนา', 'Chọn chủ đề hội thoại');
  String dailyCount(int n) => _t('$n topik · 4 babak · varian acak', '$n topics · 4 turns · random variants', '$n หัวข้อ · 4 รอบ · สุ่มรายละเอียด', '$n chủ đề · 4 lượt · biến thể ngẫu nhiên');
  String get dailyNextTopic => _t('Topik Berikutnya', 'Next Topic', 'หัวข้อถัดไป', 'Chủ đề tiếp theo');
  String get dailyReplay => _t(
    'Ulangi (Varian Baru)',
    'Try Again (New Variant)',
    'ฝึกอีกครั้ง (สุ่มรายละเอียดใหม่)',
    'Luyện lại (Biến thể mới)',
  );
  String get dailyResultTitle =>
      _t('Ringkasan Pelatih AI Lokal', 'Local AI Coach Summary', 'สรุปจากโค้ช AI ออฟไลน์', 'Tổng kết từ AI nội bộ');
  String get dailyModels => _t(
    'Kalimat contoh natural',
    'Natural model replies',
    'ประโยคตัวอย่างที่เป็นธรรมชาติ',
    'Câu trả lời mẫu tự nhiên',
  );
  String dailyTurnBadge(int cur, int total) =>
      _t('Babak $cur/$total', 'Turn $cur/$total', 'รอบ $cur/$total', 'Lượt $cur/$total');
  String get dailyGood => _t('Lancar & Tepat', 'Natural & On-Point', 'คล่องแคล่วและตรงประเด็น', 'Tự nhiên & đúng ý');
  String get dailyFair => _t('Cukup Dipahami', 'Understood Well', 'สื่อสารเข้าใจได้', 'Hiểu được ý chính');
  String get dailyKeepGoing => _t('Perlu Latihan Lagi', 'Keep Practicing', 'ฝึกเพิ่มเติมอีกนิด', 'Cần luyện thêm');
  String get dailyLoadErr => _t('Gagal memuat daftar percakapan.', 'Could not load conversation topics.', 'โหลดหัวข้อสนทนาไม่สำเร็จ', 'Không tải được danh sách hội thoại.');
  String get aiBadge => _t('AI Lokal', 'Local AI', 'AI ในเครื่อง', 'AI nội bộ');
  String get aiTapPeek => _t('Ketuk balon untuk intip terjemahan', 'Tap bubble to peek translation', 'แตะข้อความเพื่อดูคำแปล', 'Chạm bong bóng để xem dịch');
  String get aiRel => _t('Relevansi', 'Relevance', 'ตรงประเด็น', 'Đúng trọng tâm');
  String get aiFlu => _t('Kelengkapan', 'Fluency', 'ความสมบูรณ์', 'Độ trôi chảy');
  String get aiPol => _t('Kesopanan', 'Politeness', 'ความสุภาพ', 'Độ lịch sự');
  String get aiTipGreat => _t('Jawaban sangat natural dan menyentuh poin penting!', 'Very natural reply hitting the key points!', 'ตอบได้เป็นธรรมชาติและตรงประเด็นมาก!', 'Câu trả lời rất tự nhiên và đúng ý chính!');
  String get aiTipExpand => _t('Makna sudah tepat — coba panjangkan kalimat sedikit agar lebih mengalir.', 'Meaning is right — try a slightly fuller sentence for this level.', 'ความหมายถูกต้องแล้ว ลองขยายประโยคให้ยาวขึ้นอีกนิดนะ', 'Ý đã đúng — thử diễn đạt câu đầy đủ hơn một chút nhé.');
  String get aiTipPolite => _t('Tepat sasaran! Tambah sapaan sopan (请/您/谢谢) agar terdengar lebih luwes.', 'On point! Adding a polite touch (请/您/谢谢) makes it sound smoother.', 'ตรงประเด็นแล้ว เติมคำสุภาพ (请/您/谢谢) จะฟังดูนุ่มนวลขึ้น', 'Đúng ý rồi! Thêm từ lịch sự (请/您/谢谢) sẽ tự nhiên hơn.');
  String get aiTipRetry => _t('Belum terlalu cocok — coba selipkan kata kunci di bawah dan ucapkan sekali lagi.', 'Not quite on target — try using one of the keywords below and say it again.', 'ยังไม่ตรงประเด็นนัก ลองใช้คำสำคัญด้านล่างแล้วพูดอีกครั้งนะ', 'Chưa sát ý lắm — thử dùng từ khóa bên dưới rồi nói lại nhé.');
  String get aiTipPartial => _t('Cukup dipahami, lanjutkan ke babak berikutnya sambil perhatikan kata kunci.', 'Understood well — keep going and try weaving in the target vocabulary.', 'พอเข้าใจได้ ไปต่อรอบถัดไปพร้อมลองใช้คำศัพท์เป้าหมายนะ', 'Khá dễ hiểu — tiếp tục lượt sau và chú ý thêm từ vựng mục tiêu nhé.');

  // ---- Soul Sea Segmented Tabs & Advanced Statistics ----
  String get segSoul => _t('Lautan Jiwa', 'Soul Sea', 'ทะเลจิต', 'Thức Hải');
  String get segStats => _t('Statistik', 'Statistics', 'สถิติ', 'Thống kê');
  String get advTitle => _t('Analitik Lanjutan', 'Advanced Analytics', 'วิเคราะห์เชิงลึก', 'Phân tích chuyên sâu');
  String get advHeatmap => _t('Peta Aktivitas 12 Minggu', '12-Week Activity Heatmap', 'แผนที่ความสม่ำเสมอ 12 สัปดาห์', 'Bản đồ hoạt động 12 tuần');
  String get advActiveDays => _t('Hari aktif', 'Active days', 'วันที่ฝึก', 'Ngày hoạt động');
  String get advCurStreak => _t('Streak aktif', 'Current streak', 'ต่อเนื่องตอนนี้', 'Chuỗi hiện tại');
  String get advBestStreak => _t('Rekor terbaik', 'Best streak', 'สถิติสูงสุด', 'Kỷ lục dài nhất');
  String get advPeakHour => _t('Jam fokus utama', 'Peak study hour', 'ช่วงเวลาที่ฝึกบ่อย', 'Khung giờ tập trung');
  String get advTrend14 => _t('Tren 14 Hari Terakhir', '14-Day Activity & Accuracy', 'แนวโน้ม 14 วันล่าสุด', 'Xu hướng 14 ngày qua');
  String get advAcc14 => _t('Akurasi 14h', '14d accuracy', 'ความแม่นยำ 14 วัน', 'Độ chính xác 14 ngày');
  String get advSpeed => _t('Kecepatan median', 'Median speed', 'ความเร็วเฉลี่ย', 'Tốc độ trung vị');
  String get advMemory => _t(
    'Daya Ingat FSRS & Proyeksi 7 Hari',
    'FSRS Memory & 7-Day Forecast',
    'ความจำ FSRS และคาดการณ์ 7 วัน',
    'Trí nhớ FSRS & Dự báo 7 ngày',
  );
  String get advStability => _t('Stabilitas memori', 'Memory stability', 'ความเสถียรของความจำ', 'Độ bền trí nhớ');
  String get advForecast => _t(
    'Beban ulang 7 hari ke depan',
    'Next 7 days review load',
    'ปริมาณทบทวน 7 วันข้างหน้า',
    'Lịch ôn tập 7 ngày tới',
  );
  String get advCrossMode =>
      _t('Peta Penguasaan Lintas Mode', 'Cross-Mode Mastery', 'ความก้าวหน้าทุกโหมด', 'Tổng quan tiến độ các chế độ');
  String get advGrammar => _t('Tata Bahasa', 'Grammar', 'ไวยากรณ์', 'Ngữ pháp');
  String get advBctWords => _t('Kosakata BCT', 'BCT Vocab', 'คำศัพท์ BCT', 'Từ vựng BCT');
  String get advHskk => _t('Latihan HSKK', 'HSKK Practice', 'ฝึกพูด HSKK', 'Luyện nói HSKK');
  String get advNoData => _t('Mulai berlatih untuk membuka grafik analitik lanjutan.', 'Practice a few items to unlock detailed analytics charts.', 'เริ่มฝึกเล็กน้อยเพื่อปลดล็อกกราฟวิเคราะห์เชิงลึก', 'Hãy luyện tập vài câu để mở biểu đồ phân tích chuyên sâu.');
  String advDaysVal(int n) => _t('$n hari', '${n}d', '$n วัน', '$n ngày');
  String get advToday => _t('Hari ini', 'Today', 'วันนี้', 'Hôm nay');
  String get advLess => _t('Sedikit', 'Less', 'น้อย', 'Ít');
  String get advMore => _t('Banyak', 'More', 'มาก', 'Nhiều');
  String get advTapHeat => _t('Ketuk kotak untuk detail', 'Tap a cell for detail', 'แตะช่องเพื่อดูรายละเอียด', 'Chạm ô để xem chi tiết');
  String get advTapBar => _t('Ketuk grafik untuk detail', 'Tap a bar for detail', 'แตะกราฟเพื่อดูรายละเอียด', 'Chạm cột để xem chi tiết');
  String advAnswers(int n) => _t('$n jawaban', '$n answers', '$n ข้อ', '$n câu');
  String get advAccShort => _t('Akurasi', 'Acc.', 'แม่นยำ', 'Chính xác');
  String advWordMap(int lv) => _t('Peta Kata HSK $lv', 'HSK $lv Word Map', 'แผนที่คำศัพท์ HSK $lv', 'Bản đồ từ vựng HSK $lv');
  List<String> get advMonths => switch (lang) {
    'en' => const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
    'th' => const ['ม.ค.', 'ก.พ.', 'มี.ค.', 'เม.ย.', 'พ.ค.', 'มิ.ย.', 'ก.ค.', 'ส.ค.', 'ก.ย.', 'ต.ค.', 'พ.ย.', 'ธ.ค.'],
    'vi' => const ['Th1', 'Th2', 'Th3', 'Th4', 'Th5', 'Th6', 'Th7', 'Th8', 'Th9', 'Th10', 'Th11', 'Th12'],
    _ => const ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'],
  };
  String advDate(int epochDay, int todayEpochDay) {
    if (epochDay == todayEpochDay) return advToday;
    final dt = DateTime.utc(1970, 1, 1).add(Duration(days: epochDay));
    return '${dt.day} ${advMonths[dt.month - 1]}';
  }

  // ---- Android Streak Widget Copy ----
  String get wStreakUnit => _t('HARI BERTURUT', 'DAY STREAK', 'วันต่อเนื่อง', 'NGÀY LIÊN TIẾP');
  String get wStreakLit => _t('Api menyala hari ini!', 'Streak kept alive!', 'ไฟติดแล้ววันนี้!', 'Đã giữ lửa hôm nay!');
  String get wStreakRisk => _t('Nyalakan apimu hari ini!', 'Keep your streak alive!', 'อย่าปล่อยให้ไฟดับวันนี้!', 'Đừng để tắt chuỗi hôm nay!');
  String get wStreakZero => _t('Mulai hari ke-1 sekarang!', 'Start day 1 today!', 'เริ่มวันที่ 1 วันนี้เลย!', 'Bắt đầu ngày đầu tiên!');
  String wStreakBest(int n) => _t('Rekor $n hari', 'Best ${n}d', 'สูงสุด $n วัน', 'Kỷ lục $n ngày');
  List<String> get wWeekDays => switch (lang) {
    'en' => const ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
    'th' => const ['จ', 'อ', 'พ', 'พฤ', 'ศ', 'ส', 'อา'],
    'vi' => const ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'],
    _ => const ['S', 'S', 'R', 'K', 'J', 'S', 'M'],
  };

  // ---- Flexible Backup (.huhulingo) & Google Drive Sync Copy ----
  String get bkIntro => _t(
    'Simpan progres ke Google Drive pribadimu secara otomatis, atau ekspor sebagai file .huhulingo untuk dipindahkan ke perangkat lain.',
    'Sync your progress automatically to your private Google Drive, or export a .huhulingo file to move between devices.',
    'ซิงค์ความคืบหน้าอัตโนมัติไปยัง Google Drive ส่วนตัวของคุณ หรือส่งออกเป็นไฟล์ .huhulingo เพื่อย้ายไปอุปกรณ์อื่น',
    'Đồng bộ tiến độ tự động lên Google Drive cá nhân, hoặc xuất tệp .huhulingo để chuyển sang thiết bị khác.',
  );
  String get bkDriveTitle => _t('Sinkronisasi Google Drive', 'Google Drive Sync', 'ซิงค์ Google Drive', 'Đồng bộ Google Drive');
  String get bkDriveSub => _t(
    'Gratis & pribadi — tersimpan di folder aplikasi tersembunyi milik akun Google-mu, otomatis menggabung progres antar HP.',
    'Free & private — saved in your own hidden Google Drive app folder, automatically merging progress across devices.',
    'ฟรีและเป็นส่วนตัว — เก็บในโฟลเดอร์ลับของแอปใน Google Drive ของคุณ ผสานความคืบหน้าข้ามเครื่องอัตโนมัติ',
    'Miễn phí & riêng tư — lưu trong thư mục ứng dụng ẩn trên Google Drive của bạn, tự động gộp tiến độ giữa các máy.',
  );
  String get bkDriveConnect => _t('Hubungkan Google Drive', 'Connect Google Drive', 'เชื่อมต่อ Google Drive', 'Kết nối Google Drive');
  // the Connect button after a failed connect: the same action, said as what it is now
  String get bkDriveRetry => _t('Coba lagi', 'Try again', 'ลองอีกครั้ง', 'Thử lại');
  // what Google or Drive said, small under the message, for a report
  String bkDriveErrCode(String detail) => _t('Kode: $detail', 'Code: $detail', 'รหัส: $detail', 'Mã: $detail');
  String get bkDriveSyncNow => _t('Sinkronkan Sekarang', 'Sync Now', 'ซิงค์ตอนนี้', 'Đồng bộ ngay');
  String get bkDriveSyncing => _t('Menyinkronkan…', 'Syncing…', 'กำลังซิงค์…', 'Đang đồng bộ…');
  String get bkDriveDisconnect => _t('Putuskan', 'Disconnect', 'ยกเลิกการเชื่อมต่อ', 'Ngắt kết nối');
  String get bkDriveSynced => _t('Tersinkron ke Google Drive', 'Synced with Google Drive', 'ซิงค์กับ Google Drive แล้ว', 'Đã đồng bộ Google Drive');
  String get bkDrivePending => _t('Ada perubahan menunggu koneksi', 'Changes waiting for connection', 'มีการเปลี่ยนแปลงรอการเชื่อมต่อ', 'Có thay đổi đang chờ kết nối');
  // the cloud in Home's capsule and the first group of Settings
  String get bkGroup => _t('Cadangan & Sinkron', 'Backup & Sync', 'สำรองและซิงค์', 'Sao lưu & đồng bộ');
  String get bkDueAria => _t('sebaiknya buat cadangan', 'time for a backup', 'ควรสำรองข้อมูลแล้ว', 'nên sao lưu ngay');
  String bkAgo(int min, String date) => min < 1
      ? _t('baru saja', 'just now', 'เมื่อสักครู่', 'vừa xong')
      : min < 60
      ? _t('$min menit lalu', '$min min ago', '$min นาทีที่แล้ว', '$min phút trước')
      : min < 24 * 60
      ? _t('${min ~/ 60} jam lalu', '${min ~/ 60} h ago', '${min ~/ 60} ชั่วโมงที่แล้ว', '${min ~/ 60} giờ trước')
      : date;
  String get bkDriveDisconnected => _t('Sinkronisasi Google Drive diputus.', 'Google Drive sync disconnected.', 'ยกเลิกการเชื่อมต่อ Google Drive แล้ว', 'Đã ngắt đồng bộ Google Drive.');
  String get bkTooLarge => _t(
    'Cadangan melebihi batas 16 MiB. Progres tetap di perangkat ini. Jangan hapus data aplikasi.',
    'Backup exceeds the 16 MiB limit. Progress remains on this device. Do not clear app data.',
    'ข้อมูลสำรองเกินขีดจำกัด 16 MiB ความคืบหน้ายังอยู่ในอุปกรณ์นี้ โปรดอย่าล้างข้อมูลแอป',
    'Bản sao lưu vượt giới hạn 16 MiB. Tiến độ vẫn còn trên thiết bị này. Đừng xóa dữ liệu ứng dụng.',
  );
  String bkDriveErr(String code) => switch (code) {
    'backup_too_large' => bkTooLarge,
    'no_gms' => _t(
      'Google Play Services tidak tersedia di perangkat ini. Gunakan cadangan file .huhulingo di bawah.',
      'Google Play Services is unavailable on this device. Use .huhulingo file backup below.',
      'อุปกรณ์นี้ไม่มี Google Play Services กรุณาใช้การสำรองไฟล์ .huhulingo ด้านล่าง',
      'Thiết bị không có Google Play Services. Hãy dùng sao lưu tệp .huhulingo bên dưới.',
    ),
    // Josh's phone, 15 Dec: the old line named a cause it could not know ("OAuth Android belum terdaftar") and left
    // only "Hubungkan"; this says what happened, what to try, and that the code below helps a report
    'oauth_unconfigured' => _t(
      'Google belum mengizinkan versi aplikasi ini masuk ke Google Drive. Ketuk Coba lagi. Kalau tetap gagal, sertakan kode di bawah saat melapor. Progresmu tetap aman di HP ini, dan kamu bisa menyimpan file cadangan di bawah.',
      "Google didn't let this version of the app into Google Drive. Tap Try again. If it still fails, include the code below when you report it. Your progress is safe on this phone, and you can save a backup file below.",
      'Google ยังไม่อนุญาตให้แอปเวอร์ชันนี้เข้าถึง Google Drive แตะลองอีกครั้ง หากยังไม่ได้ ให้แนบรหัสด้านล่างเมื่อแจ้งปัญหา ความคืบหน้าในเครื่องนี้ยังปลอดภัย และคุณบันทึกไฟล์สำรองด้านล่างได้',
      'Google chưa cho phiên bản ứng dụng này vào Google Drive. Hãy nhấn Thử lại. Nếu vẫn lỗi, hãy gửi kèm mã bên dưới khi báo lỗi. Tiến độ trên điện thoại này vẫn an toàn, và bạn có thể lưu tệp sao lưu ở bên dưới.',
    ),
    'local_unavailable' => _t(
      'Sinkronisasi ditunda karena progres di HP belum bisa disimpan.',
      'Sync paused because the phone couldn’t save your progress.',
      'หยุดซิงค์ชั่วคราวเพราะบันทึกความคืบหน้าในเครื่องไม่ได้',
      'Tạm dừng đồng bộ vì điện thoại chưa lưu được tiến độ.',
    ),
    'previous_recovered' => _t(
      'Salinan sebelumnya berhasil digabungkan di HP. Cadangan utama tidak terbaca, jadi unggahan ditunda. File di Drive tetap utuh.',
      'Merged the previous copy on this phone. The latest backup couldn’t be read. Upload paused and Drive files left unchanged.',
      'รวมข้อมูลสำรองก่อนหน้าในเครื่องแล้ว อ่านไฟล์ล่าสุดไม่ได้ จึงหยุดอัปโหลดและเก็บไฟล์ใน Drive ไว้ตามเดิม',
      'Đã gộp bản trước vào điện thoại. Không đọc được bản mới nhất nên đã tạm dừng tải lên và giữ nguyên các tệp trên Drive.',
    ),
    'cloud_damaged' => _t(
      'Salinan di Google Drive rusak dan tidak bisa dibaca, jadi unggahan ditunda. Progres di HP ini aman.',
      'The copy in Google Drive is damaged and cannot be read, so uploads are paused. The progress on this phone is safe.',
      'สำเนาใน Google Drive เสียและอ่านไม่ได้ จึงหยุดอัปโหลดไว้ ความคืบหน้าในเครื่องนี้ยังปลอดภัย',
      'Bản trên Google Drive bị hỏng và không đọc được nên đã tạm dừng tải lên. Tiến độ trên điện thoại này vẫn an toàn.',
    ),
    'cloud_unreadable' => _t(
      'Cadangan di Google Drive tidak bisa dibaca versi ini. Perbarui Huhu Chinese lalu sinkronkan lagi. Cadangan di Drive tidak diubah, dan progres di HP ini tetap aman.',
      'This version cannot read the backup in Google Drive. Update Huhu Chinese, then sync again. The backup in Drive was not changed, and the progress on this phone is safe.',
      'เวอร์ชันนี้อ่านข้อมูลสำรองใน Google Drive ไม่ได้ อัปเดต Huhu Chinese แล้วซิงค์อีกครั้ง ข้อมูลสำรองใน Drive ไม่ถูกแก้ไข และความคืบหน้าในเครื่องนี้ยังปลอดภัย',
      'Phiên bản này không đọc được bản sao lưu trên Google Drive. Hãy cập nhật Huhu Chinese rồi đồng bộ lại. Bản sao lưu trên Drive không bị thay đổi, tiến độ trên điện thoại này vẫn an toàn.',
    ),
    'offline' => _t(
      'Sedang offline — sinkronisasi akan otomatis dilanjutkan saat terhubung ke internet.',
      'You are offline — sync will resume automatically once back online.',
      'ออฟไลน์อยู่ — ระบบจะซิงค์ต่ออัตโนมัติเมื่อเชื่อมต่ออินเทอร์เน็ต',
      'Đang ngoại tuyến — quá trình đồng bộ sẽ tự tiếp tục khi có mạng.',
    ),
    'auth_needed' => _t(
      'Sesi Google berakhir. Hubungkan ulang Google Drive untuk melanjutkan sinkronisasi.',
      'Google session expired. Reconnect Google Drive to continue syncing.',
      'เซสชัน Google หมดอายุ กรุณาเชื่อมต่อ Google Drive ใหม่อีกครั้ง',
      'Phiên Google đã hết hạn. Hãy kết nối lại Google Drive để tiếp tục.',
    ),
    _ => _t(
      'Sinkronisasi gagal sementara. Coba lagi beberapa saat lagi.',
      'Sync failed temporarily. Please try again in a moment.',
      'ซิงค์ไม่สำเร็จชั่วคราว กรุณาลองใหม่อีกครั้ง',
      'Đồng bộ tạm thời thất bại. Vui lòng thử lại sau.',
    ),
  };

  String get bkFileSection => _t('File Cadangan (.huhulingo)', 'Backup File (.huhulingo)', 'ไฟล์สำรอง (.huhulingo)', 'Tệp sao lưu (.huhulingo)');
  String get bkSaveFile => _t('Simpan ke File', 'Save to File', 'บันทึกเป็นไฟล์', 'Lưu thành tệp');
  String get bkSaveFileSub => _t('Simpan ke Downloads, Drive, atau penyimpanan HP', 'Save to Downloads, Drive, or phone storage', 'บันทึกลง Downloads, Drive หรือที่เก็บในเครื่อง', 'Lưu vào Downloads, Drive hoặc bộ nhớ máy');
  String get bkShareFile => _t('Bagikan File', 'Share File', 'แชร์ไฟล์', 'Chia sẻ tệp');
  String get bkShareFileSub => _t('Kirim file .huhulingo utuh lewat WA, Telegram, atau email', 'Send the .huhulingo file via WhatsApp, Telegram, or email', 'ส่งไฟล์ .huhulingo ผ่านแอปแชตหรืออีเมล', 'Gửi tệp .huhulingo qua ứng dụng nhắn tin hoặc email');
  String get bkRestoreFile => _t('Pulihkan dari File', 'Restore from File', 'กู้คืนจากไฟล์', 'Khôi phục từ tệp');
  String get bkRestoreFileSub => _t('Pilih file .huhulingo (juga mendukung file .txt kode lama)', 'Pick a .huhulingo file (also reads legacy .txt codes)', 'เลือกไฟล์ .huhulingo (รองรับไฟล์ .txt รหัสเก่าด้วย)', 'Chọn tệp .huhulingo (hỗ trợ cả tệp .txt mã cũ)');
  String get bkSavedOk => _t('File cadangan berhasil disimpan.', 'Backup file saved.', 'บันทึกไฟล์สำรองเรียบร้อยแล้ว', 'Đã lưu tệp sao lưu.');
  String get bkSaveFail => _t('Penyimpanan file dibatalkan atau gagal.', 'Could not save backup file.', 'บันทึกไฟล์ไม่สำเร็จหรือถูกยกเลิก', 'Không thể lưu tệp sao lưu.');
  String get bkBadFile => _t('File ini bukan cadangan Huhu Chinese yang valid atau sudah rusak.', 'This file is not a valid Huhu Chinese backup or is damaged.', 'ไฟล์นี้ไม่ใช่ไฟล์สำรอง Huhu Chinese ที่ถูกต้องหรือไฟล์เสียหาย', 'Tệp này không phải bản sao lưu Huhu Chinese hợp lệ hoặc đã hỏng.');

  String get bkPreviewTitle => _t('Pratinjau Cadangan', 'Backup Preview', 'ตัวอย่างไฟล์สำรอง', 'Xem trước bản sao lưu');
  String get bkPreviewLead => _t(
    'Pilih cara memulihkan cadangan ini. Snapshot pengaman akan otomatis disimpan sehingga kamu bisa membatalkan restore jika perlu.',
    'Choose how to apply this backup. A safety snapshot is saved automatically so you can undo if needed.',
    'เลือกวิธีกู้คืนข้อมูล ระบบจะบันทึกจุดย้อนกลับอัตโนมัติเผื่อคุณต้องการยกเลิก',
    'Chọn cách áp dụng bản sao lưu này. Bản chụp an toàn sẽ tự động lưu để bạn hoàn tác nếu cần.',
  );
  String bkPreviewMeta(String words, String logs, String date) => _t(
    '$words kata · $logs riwayat jawaban · dibuat $date',
    '$words words · $logs answer logs · saved $date',
    '$words คำ · บันทึกคำตอบ $logs รายการ · เมื่อ $date',
    '$words từ · $logs lịch sử trả lời · ngày $date',
  );
  String bkCurrentMeta(String words) => _t('Di perangkat ini sekarang: $words kata terlatih.', 'Currently on this device: $words practised words.', 'ในเครื่องนี้ตอนนี้: $words คำที่ฝึกแล้ว', 'Hiện tại trên máy này: $words từ đã luyện.');
  String get bkMergeBtn => _t('Gabung Progres (Disarankan)', 'Merge Progress (Recommended)', 'ผสานความคืบหน้า (แนะนำ)', 'Gộp tiến độ (Khuyên dùng)');
  String get bkMergeSub => _t('Menyatukan progres HP ini dan cadangan tanpa menghapus belajar terbaru', 'Combines this phone and the backup without losing recent study', 'รวมความคืบหน้าทั้งสองฝั่งโดยไม่ลบประวัติล่าสุด', 'Kết hợp cả hai bên mà không mất tiến độ gần đây');
  String get bkReplaceBtn => _t('Timpa Penuh', 'Full Replace', 'แทนที่ทั้งหมด', 'Ghi đè toàn bộ');
  String get bkReplaceSub => _t('Ganti semua data di HP ini persis seperti isi cadangan', 'Replace all progress on this phone with the backup', 'แทนที่ข้อมูลทั้งหมดในเครื่องด้วยไฟล์สำรอง', 'Thay thế toàn bộ dữ liệu trên máy bằng bản sao lưu');
  // Audit 14 Dec (C3): a full replace asks first, with both counts.
  String bkReplaceAsk(String now, String backup) => _t(
    'Ganti semua progres di HP ini ($now kata) dengan isi cadangan ($backup kata)?',
    'Replace all progress on this phone ($now words) with the backup ($backup words)?',
    'แทนที่ความคืบหน้าทั้งหมดในเครื่องนี้ ($now คำ) ด้วยไฟล์สำรอง ($backup คำ) ไหม?',
    'Thay toàn bộ tiến độ trên máy này ($now từ) bằng bản sao lưu ($backup từ)?',
  );
  String get bkReplaceWhy => _t(
    'Progres yang tidak ada di cadangan akan hilang. Gabung menyimpan keduanya.',
    "Progress the backup doesn't have will be lost. Merge keeps both.",
    'ความคืบหน้าที่ไม่มีในไฟล์สำรองจะหายไป การรวมจะเก็บไว้ทั้งสองอย่าง',
    'Tiến độ không có trong bản sao lưu sẽ mất. Gộp sẽ giữ lại cả hai.',
  );
  String get bkReplaceYes => _t('Ganti semua', 'Replace all', 'แทนที่ทั้งหมด', 'Thay tất cả');
  // Audit a9b0d80 (S2): a Drive copy that is plainly broken may be replaced, when the learner asks
  String get bkDriveFixBtn => _t('Ganti salinan Drive', 'Replace the Drive copy', 'แทนที่สำเนาใน Drive', 'Thay bản trên Drive');
  String get bkDriveFixAsk => _t(
    'Ganti salinan Drive yang rusak dengan progres HP ini? Salinan sebelumnya digabung ke HP ini dulu.',
    "Replace the damaged Drive copy with this phone's progress? The earlier copy is merged into this phone first.",
    'แทนที่สำเนาที่เสียใน Drive ด้วยความคืบหน้าในเครื่องนี้ไหม สำเนาก่อนหน้าจะรวมเข้าเครื่องนี้ก่อน',
    'Thay bản hỏng trên Drive bằng tiến độ trên điện thoại này? Bản trước sẽ được gộp vào điện thoại này trước.',
  );
  // QA audit 14 Dec: Undo puts the whole earlier state back, so it asks first; with Drive on, the Drive copy follows
  String bkUndoAsk(String date, bool drive) => _t(
    'Kembalikan semua progres ke keadaan $date? Latihan sesudahnya di HP ini hilang.${drive ? ' Salinan Google Drive juga ikut diganti.' : ''}',
    'Put all progress back as it was on $date? Practice since then on this phone is lost.${drive ? ' The Google Drive copy is replaced too.' : ''}',
    'คืนความคืบหน้าทั้งหมดเป็นเหมือนวันที่ $date ไหม การฝึกหลังจากนั้นในเครื่องนี้จะหายไป${drive ? ' สำเนาใน Google Drive จะถูกแทนที่ด้วย' : ''}',
    'Đưa toàn bộ tiến độ về như ngày $date? Phần luyện tập sau đó trên điện thoại này sẽ mất.${drive ? ' Bản trên Google Drive cũng được thay.' : ''}',
  );
  String get bkUndoYes => _t('Kembalikan', 'Put it back', 'คืนค่า', 'Khôi phục');
  String get bkDriveFixYes => _t('Ganti', 'Replace', 'แทนที่', 'Thay');
  // Audit 14 Dec (I12): the mock paper while it loads, and when a level has none
  String get ppLoading => _t('Menyiapkan ujian…', 'Getting the exam ready…', 'กำลังเตรียมข้อสอบ…', 'Đang chuẩn bị bài thi…');
  String get ppMissing => _t(
    'Ujian latihan untuk level ini belum ada. Coba level lain.',
    "There's no practice exam for this level yet. Try another level.",
    'ยังไม่มีข้อสอบฝึกสำหรับระดับนี้ ลองระดับอื่นดู',
    'Chưa có bài thi luyện tập cho cấp độ này. Hãy thử cấp độ khác.',
  );
  String get bkUndoFail => _t(
    'Progres sebelumnya tidak bisa dikembalikan. Progresmu sekarang tidak berubah.',
    "Your earlier progress couldn't be brought back. Your progress now is unchanged.",
    'กู้ความคืบหน้าก่อนหน้าไม่ได้ ความคืบหน้าตอนนี้ยังเหมือนเดิม',
    'Không khôi phục được tiến độ trước đó. Tiến độ hiện tại của bạn vẫn giữ nguyên.',
  );
  String get bkMergedOk => _t('Progres berhasil digabungkan!', 'Progress merged cleanly!', 'ผสานความคืบหน้าสำเร็จแล้ว!', 'Đã gộp tiến độ thành công!');

  String get bkUndoTitle => _t('Batalkan Restore Terakhir', 'Undo Last Restore', 'ยกเลิกการกู้คืนล่าสุด', 'Hoàn tác lần khôi phục gần nhất');
  String bkUndoSub(String date) => _t('Kembalikan ke snapshot pengaman sebelum restore ($date)', 'Revert to safety snapshot saved before restore ($date)', 'ย้อนกลับไปยังจุดปลอดภัยก่อนกู้คืน ($date)', 'Quay về bản chụp an toàn trước khi khôi phục ($date)');
  String get backupQueueFull => _t(
    'Terlalu banyak file. Tutup pratinjau lalu buka kembali file ini.',
    'Too many files. Close the previews and open this file again.',
    'ไฟล์มากเกินไป ปิดตัวอย่างแล้วเปิดไฟล์นี้อีกครั้ง',
    'Quá nhiều tệp. Đóng các bản xem trước rồi mở lại tệp này.',
  );

  String damagedSection(String key) => switch(key) {
    'xc_bct' => 'BCT',
    'xc_gram' => _t('Tata bahasa','Grammar','ไวยากรณ์','Ngữ pháp'),
    'xc_note' => _t('Profil dan catatan','Profile and notes','โปรไฟล์และบันทึก','Hồ sơ và ghi chú'),
    'mm_stats' || 'xc_mem' => 'HSK',
    'xc_spk' => _t('Latihan bicara', 'Speaking practice', 'ฝึกพูด', 'Luyện nói'),
    'xc_log' || 'xc_logA' => _t('Riwayat','History','ประวัติ','Lịch sử'),
    _ => _t('Data lainnya','Other data','ข้อมูลอื่น','Dữ liệu khác'),
  };

  /// QA retest 15 Dec: a damaged learning file was moved aside and started again
  String get storeResetLearning => _t(
    'Sebagian progres rusak dan dimulai ulang di HP ini. Sinkronkan Google Drive atau buka file cadangan untuk mengembalikannya.',
    'Some progress was damaged and started again on this phone. Sync Google Drive or open a backup file to bring it back.',
    'ข้อมูลความคืบหน้าบางส่วนเสียหายและเริ่มใหม่ในเครื่องนี้ ซิงค์ Google Drive หรือเปิดไฟล์สำรองเพื่อกู้คืน',
    'Một phần tiến độ bị hỏng và đã bắt đầu lại trên điện thoại này. Hãy đồng bộ Google Drive hoặc mở tệp sao lưu để lấy lại.',
  );

  /// QA retest 15 Dec (R3-4): read by TalkBack when Save is tapped on the 你 profile before a gender is picked
  String get meGenderFirst => _t('Pilih laki-laki atau perempuan dulu.', 'Pick male or female first.', 'โปรดเลือกผู้ชายหรือผู้หญิงก่อน', 'Hãy chọn Nam hoặc Nữ trước.');

  String get storePartial => _t(
    'Sebagian progres tidak terbaca. File asli dilindungi. Ekspor dan sinkronisasi dijeda. Gabungkan cadangan yang memuat bagian ini.',
    'Some progress is unreadable. Original files are protected. Export and sync are paused. Merge a backup that includes the affected sections.',
    'อ่านข้อมูลบางส่วนไม่ได้ ระบบปกป้องไฟล์เดิมและหยุดการส่งออกและซิงค์ชั่วคราว โปรดผสานไฟล์สำรองที่มีข้อมูลส่วนนี้',
    'Không đọc được một phần tiến độ. Tệp gốc được bảo vệ. Tạm dừng xuất và đồng bộ. Hãy gộp bản sao lưu có các mục này.',
  );

  String get restoreWriteFailed => _t(
    'Pemulihan gagal disimpan. Periksa ruang kosong di HP lalu coba lagi.',
    'Couldn’t save the restored progress. Check free space and try again.',
    'บันทึกข้อมูลที่กู้คืนไม่ได้ ตรวจสอบพื้นที่ว่างแล้วลองอีกครั้ง',
    'Không lưu được tiến độ đã khôi phục. Hãy kiểm tra dung lượng trống rồi thử lại.',
  );

  /// v2.0.8: the progress folder could not be read at the start (the app runs in memory only)
  // QA audit 14 Dec: writes failing (a full phone) is not "unreadable", and closing the app would lose the practice
  String get storeFull => _t(
    'Progres belum bisa disimpan. Ruang HP-mu mungkin penuh. Kosongkan sedikit ruang dan biarkan aplikasi tetap terbuka, nanti disimpan otomatis.',
    'Your progress can’t be saved yet. Your phone may be out of space. Free up some space and keep the app open: it saves by itself.',
    'ยังบันทึกความคืบหน้าไม่ได้ พื้นที่ในเครื่องอาจเต็ม ลองเพิ่มพื้นที่ว่างแล้วเปิดแอปไว้ แอปจะบันทึกให้เอง',
    'Chưa lưu được tiến độ. Bộ nhớ điện thoại có thể đã đầy. Hãy giải phóng một ít dung lượng và để ứng dụng mở, ứng dụng sẽ tự lưu.',
  );
  String get storeSavedAgain => _t('Progres tersimpan lagi.', 'Your progress is saved again.', 'บันทึกความคืบหน้าได้แล้ว', 'Đã lưu lại tiến độ.');
  String get storeUnreadable => _t(
    'Progresmu tidak bisa dibaca saat ini. Latihan hari ini tidak tersimpan. Tutup aplikasi lalu buka lagi.',
    'Your progress can’t be read right now. Today’s practice won’t be saved. Close the app and open it again.',
    'ตอนนี้อ่านความคืบหน้าของคุณไม่ได้ การฝึกวันนี้จะไม่ถูกบันทึก ปิดแอปแล้วเปิดใหม่อีกครั้ง',
    'Hiện không đọc được tiến độ của bạn. Bài luyện hôm nay sẽ không được lưu. Hãy đóng ứng dụng rồi mở lại.',
  );

  String get bkRepairNotice => _t(
    'File asli yang rusak akan diarsipkan. Perbaikan ini tidak bisa dibatalkan dan akan menghapus opsi Undo sebelumnya.',
    'Damaged originals will be archived. This repair cannot be undone and clears the previous Undo.',
    'ระบบจะเก็บไฟล์ต้นฉบับที่เสียหายไว้ การซ่อมแซมนี้ย้อนกลับไม่ได้และจะล้างตัวเลือกย้อนกลับเดิม',
    'Tệp gốc bị hỏng sẽ được lưu riêng. Không thể hoàn tác lần sửa này và tùy chọn hoàn tác trước đó sẽ bị xóa.',
  );

  /// v2.0.8: the safety copy before a restore could not be saved to the phone (it is kept until the app closes)
  String get bkUndoNotSaved => _t(
    'Salinan untuk membatalkan pemulihan tidak tersimpan di HP. Pembatalan hanya bisa selama aplikasi belum ditutup.',
    'The copy for undoing this restore couldn’t be saved on the phone. You can undo only until the app is closed.',
    'บันทึกสำเนาสำหรับย้อนการกู้คืนลงเครื่องไม่ได้ คุณย้อนกลับได้เฉพาะก่อนปิดแอปเท่านั้น',
    'Không lưu được bản sao để hoàn tác lần khôi phục này trên điện thoại. Bạn chỉ hoàn tác được khi chưa đóng ứng dụng.',
  );

  /// v2.0.8: a restore stopped half-way and the progress from before it was put back
  String get bkRolledBack => _t(
    'Cadangan ini tidak bisa dipulihkan. Progresmu tetap seperti sebelumnya.',
    'This backup couldn’t be restored. Your progress is as it was.',
    'กู้คืนข้อมูลสำรองนี้ไม่ได้ ความคืบหน้าของคุณยังเหมือนเดิม',
    'Không khôi phục được bản sao lưu này. Tiến độ của bạn vẫn như cũ.',
  );

  String get bkUndoDone => _t('Berhasil dikembalikan ke kondisi sebelum restore.', 'Reverted to state before last restore.', 'ย้อนกลับสู่สถานะก่อนกู้คืนแล้ว', 'Đã hoàn tác về trạng thái trước khi khôi phục.');
}
