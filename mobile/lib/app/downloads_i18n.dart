/// 4-language (id, en, th, vi) copy of the Downloads sheet and its button on Home (Josh, 27 Dec 2026).
library;

import 'speaking_i18n.dart' show spkText;

class DownloadsCopy {
  final String lang;
  const DownloadsCopy(this.lang);
  String _t(String id, String en, String th, String vi) => spkText(lang, id, en, th, vi);

  String get title => _t('Unduhan', 'Downloads', 'ดาวน์โหลด', 'Tải xuống');
  String get sub => _t('Cukup sekali, lalu bisa tanpa internet.', 'Just once, then no internet needed.', 'โหลดครั้งเดียว ใช้ได้แม้ไม่มีเน็ต', 'Chỉ tải một lần, rồi không cần mạng.');
  String get subBusy => _t('Boleh ditutup, unduhannya tetap jalan.', 'You can close this. It keeps going.', 'ปิดหน้านี้ได้ โหลดต่อเอง', 'Cứ đóng lại, vẫn tải tiếp.');
  String get subAll => _t('Semuanya sudah ada di HP-mu.', 'Everything is on your phone.', 'ทุกอย่างอยู่ในเครื่องแล้ว', 'Mọi thứ đã có trong máy.');
  String get subVoice => _t('Tinggal suara Mandarin HP-mu.', 'Only your phone\'s Mandarin voice is left.', 'เหลือแค่เสียงภาษาจีนของเครื่อง', 'Chỉ còn giọng tiếng Trung của máy.');

  String name(String id) => switch (id) {
    'voice' => _t('Suara percakapan', 'Conversation voices', 'เสียงบทสนทนา', 'Giọng hội thoại'),
    'art' => _t('Gambar cerita', 'Story pictures', 'ภาพประกอบเรื่อง', 'Tranh câu chuyện'),
    'asr' => _t('Penilai ucapan', 'Speech scoring', 'ตัวให้คะแนนการพูด', 'Chấm phát âm'),
    _ => _t('Suara Mandarin HP', 'Phone\'s Mandarin voice', 'เสียงจีนของเครื่อง', 'Giọng đọc của máy'),
  };
  String what(String id) => switch (id) {
    'voice' => _t('Dialog dan simulasi', 'Dialogues and simulations', 'บทสนทนาและข้อสอบจำลอง', 'Hội thoại và thi thử'),
    'art' => _t('Di setiap bab', 'In every chapter', 'ในทุกบท', 'Trong mỗi bài'),
    'asr' => _t('Menilai caramu bicara', 'Scores how you speak', 'ให้คะแนนการพูดของคุณ', 'Chấm cách bạn nói'),
    _ => _t('Membacakan kata dan kalimat', 'Reads words and sentences aloud', 'อ่านคำและประโยคให้ฟัง', 'Đọc từ và câu'),
  };

  String mb(int n) => '$n\u00a0MB';
  String of(int a, int b) => _t('$a dari $b\u00a0MB', '$a of $b\u00a0MB', '$a จาก $b\u00a0MB', '$a trên $b\u00a0MB');
  String get starting => _t('Memulai', 'Starting', 'กำลังเริ่ม', 'Đang bắt đầu');
  String get waits => _t('Menunggu Wi-Fi', 'Waiting for Wi-Fi', 'รอ Wi-Fi', 'Đang chờ Wi-Fi');
  String failed(String why) => switch (why) {
    'full' => _t('Memori HP penuh', 'Your phone is full', 'พื้นที่ในเครื่องเต็ม', 'Máy hết dung lượng'),
    'net' => _t('Internetnya terputus', 'The connection dropped', 'เน็ตหลุด', 'Mất kết nối mạng'),
    _ => _t('Belum berhasil diunduh', 'That did not download', 'ยังโหลดไม่สำเร็จ', 'Chưa tải được'),
  };

  String get get => _t('Unduh', 'Get', 'โหลด', 'Tải');
  String get stop => _t('Batal', 'Cancel', 'ยกเลิก', 'Hủy');
  String get again => _t('Coba lagi', 'Try again', 'ลองใหม่', 'Thử lại');
  String get install => _t('Pasang', 'Install', 'ติดตั้ง', 'Cài');
  String get here => _t('Sudah ada', 'Ready', 'มีแล้ว', 'Đã có');
  String all(int mb) => _t('Unduh semua · $mb\u00a0MB', 'Get all · $mb\u00a0MB', 'โหลดทั้งหมด · $mb\u00a0MB', 'Tải tất cả · $mb\u00a0MB');
  String get stopAll => _t('Batalkan semua', 'Cancel all', 'ยกเลิกทั้งหมด', 'Hủy tất cả');
  String get free => _t('Tanpa ini pun kamu tetap bisa belajar.', 'You can study without these too.', 'ไม่โหลดก็เรียนได้', 'Không tải vẫn học được.');

  // ---- mobile data
  String get askT => _t('Pakai kuota?', 'Use mobile data?', 'ใช้เน็ตมือถือไหม', 'Dùng dữ liệu di động?');
  String get askSub => _t('Kamu sedang tidak memakai Wi-Fi.', 'You are not on Wi-Fi.', 'ตอนนี้ไม่ได้ต่อ Wi-Fi', 'Bạn đang không dùng Wi-Fi.');
  String askD(int mb) => _t(
    'Unduhan ini $mb\u00a0MB. Kalau menunggu Wi-Fi, unduhannya mulai sendiri saat kamu membuka aplikasi lewat Wi-Fi.',
    'This is $mb\u00a0MB. If you wait, it starts by itself when you open the app on Wi-Fi.',
    'ขนาด $mb\u00a0MB ถ้ารอ จะเริ่มโหลดเองเมื่อเปิดแอปตอนต่อ Wi-Fi',
    'Dung lượng $mb\u00a0MB. Nếu chờ, máy sẽ tự tải khi bạn mở ứng dụng bằng Wi-Fi.',
  );
  String get askWait => _t('Tunggu Wi-Fi', 'Wait for Wi-Fi', 'รอ Wi-Fi', 'Chờ Wi-Fi');
  String get askNow => _t('Unduh sekarang pakai kuota', 'Download now with mobile data', 'โหลดเลยด้วยเน็ตมือถือ', 'Tải ngay bằng dữ liệu di động');

  // ---- Home's button, Settings
  String get row => title;
  String missing(int n) => _t('$n belum ada', '$n missing', 'ขาด $n รายการ', 'Thiếu $n mục');
  String pct(int n) => '$n%';
}
