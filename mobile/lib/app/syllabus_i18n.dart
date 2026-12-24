/// Four-language copy (id/en/th/vi) for the XueCi Syllabus & Curriculum Roadmap.
/// Keeps all learner-facing language warm, clear, and free of academic jargon or forbidden labels.
library;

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
  String get stage0HomeTitle => _t('Fondasi Pra-HSK · 4 Pelajaran', 'Pre-HSK Foundation · 4 Lessons', 'พื้นฐานก่อน HSK · 4 บทเรียน', 'Nền tảng tiền HSK · 4 bài');
  String stage0Meta(int done, int total) => _t(
    '$done/$total selesai · Nada, Pinyin & Goresan · ~4 mnt',
    '$done/$total done · Tones, Pinyin & Strokes · ~4 min',
    'สำเร็จ $done/$total · เสียง พินอิน และขีด · ~4 นาที',
    'Xong $done/$total · Thanh điệu, Pinyin & Nét · ~4 phút',
  );
  String chapterMeta(int done, int mins) => _t(
    '$done/3 tuntas · ~$mins mnt',
    '$done/3 done · ~$mins min',
    'ผ่าน $done/3 · ~$mins นาที',
    'Xong $done/3 · ~$mins phút',
  );
  /// the same line while the chapter's guided lesson is under way: the stage it stands at, not the unlock pillars
  String lessonMeta(int at, int total, int mins) => _t(
    'Langkah $at dari $total · ~$mins mnt',
    'Step $at of $total · ~$mins min',
    'ขั้น $at จาก $total · ~$mins นาที',
    'Bước $at/$total · ~$mins phút',
  );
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
  String get stage0Header => _t('Bangun Pondasi Sebelum Kata Pertama', 'Build Your Base Before Word One', 'สร้างพื้นฐานก่อนเริ่มคำแรก', 'Xây nền vững trước từ đầu tiên');
  String get stage0Skip => _t('Lewati ke HSK 1', 'Skip to HSK 1', 'ข้ามไป HSK 1', 'Bỏ qua sang HSK 1');
  String get stage0ToneTitle => _t('Dengarkan', 'Listen', 'ลองฟัง', 'Nghe thử');
  String get stage0ToneNote => _t(
    'Ketuk untuk mendengarkan tiap nada, lalu coba praktikkan sendiri.',
    'Tap to listen to each tone, then try saying it yourself.',
    'แตะเพื่อฟังแต่ละเสียง แล้วลองฝึกออกเสียงตามด้วยตัวเอง',
    'Chạm để nghe từng thanh điệu rồi tự tập đọc theo nhé.',
  );

  /// Listen-only audio samples for Stage 0 tone lessons (0.1: 4 tones + neutral tone; 0.2: tone sandhi).
  List<(String tag, String zh, String py, String desc)> stage0AudioSamples(int idx) => switch (idx) {
    0 => [
      (_t('Nada 1', 'Tone 1', 'เสียง 1', 'Thanh 1'), '妈', 'mā', _t('datar tinggi · ibu', 'high flat · mother', 'สูงเรียบ · แม่', 'ngang cao · mẹ')),
      (_t('Nada 2', 'Tone 2', 'เสียง 2', 'Thanh 2'), '麻', 'má', _t('naik tegas · rami', 'rising · hemp', 'ขึ้นชัด · ป่าน', 'lên dứt khoát · gai')),
      (_t('Nada 3', 'Tone 3', 'เสียง 3', 'Thanh 3'), '马', 'mǎ', _t('turun rendah · kuda', 'low dipping · horse', 'ต่ำลึก · ม้า', 'xuống thấp · ngựa')),
      (_t('Nada 4', 'Tone 4', 'เสียง 4', 'Thanh 4'), '骂', 'mà', _t('jatuh cepat · memarahi', 'sharp drop · scold', 'ตกเร็ว · ดุ', 'rơi nhanh · mắng')),
      (_t('Netral', 'Neutral', 'เสียงเบา', 'Thanh nhẹ'), '妈妈', 'mā ma', _t('ringan & pendek · mama', 'light & short · mom', 'เบาและสั้น · แม่', 'nhẹ & ngắn · mẹ')),
      ('j · zh', '鸡 知', 'jī · zhī', _t('lidah rata, lalu digulung', 'tongue flat, then curled', 'ลิ้นราบ แล้วม้วน', 'lưỡi phẳng, rồi cong')),
      ('q · ch', '七 吃', 'qī · chī', _t('sama, dengan embusan napas', 'the same, with a puff of air', 'เหมือนกัน แต่พ่นลม', 'như trên, có bật hơi')),
      ('x · sh', '西 诗', 'xī · shī', _t('rata: desis tipis, digulung: tebal', 'flat: thin hiss, curled: thick', 'ราบ: เสียงบาง ม้วน: เสียงหนา', 'phẳng: xì nhẹ, cong: xì dày')),
    ],
    1 => [
      ('3 + 3', '你好', 'nǐ hǎo → ní hǎo', _t('nada 3 pertama naik jadi nada 2', 'first 3rd tone rises to 2nd', 'เสียง 3 ตัวแรกเปลี่ยนเป็นเสียง 2', 'thanh 3 đầu đổi thành thanh 2')),
      ('不', '不是', 'bù shì → bú shì', _t('bù jadi bú sebelum nada 4', 'bù shifts to bú before 4th tone', 'bù เป็น bú หน้าเสียง 4', 'bù đổi thành bú trước thanh 4')),
      ('一', '一个', 'yī gè → yí gè', _t('yī jadi yí sebelum nada 4', 'yī shifts to yí before 4th tone', 'yī เป็น yí หน้าเสียง 4', 'yī đổi thành yí trước thanh 4')),
      ('一', '一天', 'yī tiān → yì tiān', _t('yī jadi yì sebelum nada 1, 2, 3', 'yī shifts to yì before tones 1, 2, 3', 'yī เป็น yì หน้าเสียง 1, 2, 3', 'yī đổi thành yì trước thanh 1, 2, 3')),
    ],
    _ => const [],
  };

  (String title, String sub, String body, String qPrompt, List<String> opts, int ans) stage0Lesson(int idx) => switch (idx) {
    0 => (
      _t('4 Nada, Nada Netral & Bunyi Kritis', '4 Tones, Neutral Tone & Key Sounds', '4 เสียงวรรณยุกต์ เสียงเบา และพินอินสำคัญ', '4 thanh điệu, thanh nhẹ & âm dễ nhầm'),
      _t('Bedakan mā · má · mǎ · mà serta j/q/x vs zh/ch/sh', 'Hear mā · má · mǎ · mà plus j/q/x vs zh/ch/sh', 'แยก mā · má · mǎ · mà และ j/q/x กับ zh/ch/sh', 'Phân biệt mā · má · mǎ · mà và j/q/x với zh/ch/sh'),
      _t('Di Mandarin, perubahan nada mengubah arti kata sepenuhnya: mā (ibu), má (rami), mǎ (kuda), mà (memarahi). Nada 1 datar tinggi, Nada 2 naik tegas, Nada 3 turun rendah, Nada 4 jatuh cepat.\n\nBunyi j, q, x keluar dengan lidah rata di belakang gigi bawah dan bibir melebar. Untuk zh, ch, sh ujung lidah digulung ke atas.',
         'In Mandarin, tone changes meaning completely: mā (mom), má (hemp), mǎ (horse), mà (scold). Tone 1 stays high-flat, Tone 2 rises cleanly, Tone 3 dips low, Tone 4 drops sharply.\n\nFor j, q, x keep the tongue flat behind the lower teeth and spread your lips. For zh, ch, sh curl the tip of the tongue up.',
         'ในภาษาจีน เสียงวรรณยุกต์เปลี่ยนความหมายทันที: mā (แม่), má (ป่าน), mǎ (ม้า), mà (ดุ) เสียง 1 สูงเรียบ เสียง 2 ขึ้นชัด เสียง 3 ต่ำลึก เสียง 4 ตกเร็ว\n\nเสียง j, q, x วางลิ้นราบหลังฟันล่างและฉีกปากออก ส่วน zh, ch, sh ม้วนปลายลิ้นขึ้น',
         'Trong tiếng Trung, thanh điệu đổi hoàn toàn nghĩa: mā (mẹ), má (gai), mǎ (ngựa), mà (mắng). Thanh 1 ngang cao, thanh 2 lên dứt khoát, thanh 3 xuống thấp, thanh 4 rơi nhanh.\n\nVới j, q, x đặt lưỡi phẳng sau răng dưới và kéo môi sang hai bên. Với zh, ch, sh cong đầu lưỡi lên.'),
      _t('Manakah arti dari "mǎ" (nada 3 turun rendah)?', 'Which meaning matches "mǎ" (low dipping 3rd tone)?', 'คำว่า "mǎ" (เสียง 3 ต่ำ) แปลว่าอะไร?', 'Từ "mǎ" (thanh 3 xuống thấp) nghĩa là gì?'),
      [_t('Kuda (马)', 'Horse (马)', 'ม้า (马)', 'Con ngựa (马)'), _t('Ibu (妈)', 'Mother (妈)', 'แม่ (妈)', 'Mẹ (妈)'), _t('Memarahi (骂)', 'Scold (骂)', 'ดุ (骂)', 'Mắng (骂)')],
      0,
    ),
    1 => (
      _t('Perubahan Nada Wajib', 'Essential Tone Changes', 'การเปลี่ยนเสียงวรรณยุกต์ที่ต้องรู้', 'Biến điệu bắt buộc'),
      _t('Aturan 3+3 (nǐ hǎo → ní hǎo), 不 (bù/bú), dan 一 (yī/yí/yì)', '3+3 rule (nǐ hǎo → ní hǎo), 不 (bù/bú), and 一 (yī/yí/yì)', 'กฎเสียง 3+3 (nǐ hǎo → ní hǎo), 不 และ 一', 'Quy tắc 3+3 (nǐ hǎo → ní hǎo), 不 và 一'),
      _t('Saat dua nada 3 bertemu, yang pertama dibaca seperti nada 2: 你好 diucapkan "ní hǎo". Kata 不 berubah jadi "bú" sebelum nada 4 (不是 bú shì). Kata 一 berubah jadi "yí" sebelum nada 4 (一个 yí gè) dan "yì" sebelum nada 1–3 (一天 yì tiān).',
         'When two 3rd tones meet, the first shifts to 2nd tone: 你好 sounds like "ní hǎo". 不 becomes "bú" before a 4th tone (不是 bú shì). 一 becomes "yí" before a 4th tone (一个 yí gè) and "yì" before tones 1–3 (一天 yì tiān).',
         'เมื่อเสียง 3 สองตัวติดกัน ตัวแรกจะอ่านเป็นเสียง 2: 你好 อ่านว่า "ní hǎo" ส่วน 不 เปลี่ยนเป็น bú หน้าเสียง 4 (不是 bú shì) และ 一 เปลี่ยนเป็น yí หน้าเสียง 4 (一个 yí gè) และเป็น yì หน้าเสียง 1–3 (一天 yì tiān)',
         'Khi hai thanh 3 đi liền nhau, chữ đầu đọc như thanh 2: 你好 đọc là "ní hǎo". 不 đổi thành bú trước thanh 4 (不是 bú shì). 一 đổi thành yí trước thanh 4 (一个 yí gè) và thành yì trước thanh 1–3 (一天 yì tiān).'),
      _t('Bagaimana pengucapan alami "不是" (bukan)?', 'How is "不是" (is not) naturally pronounced?', '"不是" (ไม่ใช่) ออกเสียงตามธรรมชาติอย่างไร?', 'Cách phát âm tự nhiên của "不是" (không phải)?'),
      ['bú shì', 'bù shì', 'bǔ shì'],
      0,
    ),
    2 => (
      _t('Urutan Goresan & Cara Kerja Aksara', 'Stroke Order & How Characters Work', 'ลำดับขีดและโครงสร้างอักษรจีน', 'Thứ tự nét & cấu tạo chữ Hán'),
      _t('Arah tulis: kiri→kanan, atas→bawah + radikal petunjuk arti 木 · 水 · 口 · 人', 'Stroke order: left→right, top→bottom + meaning roots 木 · 水 · 口 · 人', 'ลำดับขีด ซ้าย→ขวา บน→ล่าง + หมวดความหมาย 木 · 水 · 口 · 人', 'Thứ tự nét trái→phải, trên→dưới + bộ thủ gợi nghĩa 木 · 水 · 口 · 人'),
      _t('Tulis dari atas ke bawah dan dari kiri ke kanan; garis mendatar dulu, baru garis tegak (十: garis mendatar 一 dulu, lalu garis tegak). Aksara Mandarin bukan gambar acak — sebagian besar tersusun dari komponen makna (radikal) + petunjuk bunyi. Misalnya radikal air (水, ditulis tiga titik di sisi kiri) muncul di 河 (sungai), 洗 (cuci), 海 (laut); radikal 口 (mulut) di 吃 (makan), 喝 (minum).',
         'Write top to bottom and left to right; the flat stroke before the upright one (十: the flat 一 first, then the upright stroke). Chinese characters are not random drawings — most combine a meaning component (radical) + sound clue. For example water (水, written as three dots on the left) appears in 河 (river), 洗 (wash), 海 (sea); 口 (mouth) appears in 吃 (eat), 喝 (drink).',
         'เขียนจากบนลงล่างและจากซ้ายไปขวา ขีดแนวนอนก่อนขีดแนวตั้ง (十: ขีดนอน 一 ก่อน แล้วจึงขีดตั้ง) อักษรจีนไม่ใช่ภาพวาดสุ่ม ส่วนใหญ่ประกอบด้วยส่วนความหมาย + ส่วนบอกเสียง เช่น หมวดน้ำ (水 เขียนเป็นสามจุดทางซ้าย) อยู่ใน 河 (แม่น้ำ) 洗 (ล้าง) 海 (ทะเล) และ 口 (ปาก) อยู่ใน 吃 (กิน) 喝 (ดื่ม)',
         'Viết từ trên xuống dưới, từ trái sang phải; nét ngang trước nét sổ (十: nét ngang 一 trước, rồi nét sổ). Chữ Hán không phải nét vẽ ngẫu nhiên — đa số ghép từ bộ gợi nghĩa + phần gợi âm. Ví dụ bộ nước (水, viết thành ba chấm bên trái) có trong 河 (sông), 洗 (rửa), 海 (biển); 口 (miệng) trong 吃 (ăn), 喝 (uống).'),
      _t('Radikal 口 (mulut) biasanya memberi petunjuk arti pada kata apa?', 'The radical 口 (mouth) commonly appears in which pair?', 'หมวด 口 (ปาก) มักพบในคำคู่ใด?', 'Bộ 口 (miệng) thường xuất hiện trong cặp từ nào?'),
      [_t('吃 (makan) & 喝 (minum)', '吃 (eat) & 喝 (drink)', '吃 (กิน) และ 喝 (ดื่ม)', '吃 (ăn) & 喝 (uống)'), _t('海 (laut) & 洗 (cuci)', '海 (sea) & 洗 (wash)', '海 (ทะเล) และ 洗 (ล้าง)', '海 (biển) & 洗 (rửa)'), _t('木 (kayu) & 林 (hutan)', '木 (wood) & 林 (forest)', '木 (ไม้) และ 林 (ป่า)', '木 (gỗ) & 林 (rừng)')],
      0,
    ),
    _ => (
      _t('3 Pola Kalimat Pertama & Jebakan Bahasa Ibu', 'First 3 Sentence Patterns & L1 Pitfalls', '3 โครงสร้างประโยคแรกและข้อควรระวัง', '3 mẫu câu đầu tiên & bẫy tiếng mẹ đẻ'),
      _t('Urutan S+V+O, kalimat 是, kalimat sifat tanpa 是, dan tanya 吗', 'S+V+O order, 是 sentences, adjectives without 是, and 吗 questions', 'ลำดับ S+V+O, ประโยค 是, คุณศัพท์ไม่ใช้ 是 และคำถาม 吗', 'Trật tự S+V+O, câu 是, tính từ không dùng 是 và câu hỏi 吗'),
      _t('Aturan emas pemula: (1) Pakai 是 hanya untuk kata benda (我是学生). (2) Kata sifat TIDAK memakai 是 — pakai 很 sebagai jembatan (我很好, bukan 我是很好). (3) Tambahkan 吗 di akhir kalimat untuk membentuk pertanyaan ya/tidak.',
         'Three golden starter rules: (1) Use 是 only to link nouns (我是学生). (2) Do NOT put 是 before adjectives — use 很 (我很好, never 我是很好). (3) Add 吗 at the end to form a yes/no question.',
         'กฎทอง 3 ข้อ: (1) ใช้ 是 เชื่อมคำนามเท่านั้น (我是学生) (2) ห้ามใส่ 是 หน้าคำคุณศัพท์ ให้ใช้ 很 แทน (我很好) (3) เติม 吗 ท้ายประโยคเพื่อทำเป็นคำถามใช่/ไม่ใช่',
         '3 quy tắc vàng: (1) Chỉ dùng 是 để nối danh từ (我是学生). (2) KHÔNG đặt 是 trước tính từ — dùng 很 (我很好). (3) Thêm 吗 cuối câu để tạo câu hỏi có/không.'),
      _t('Manakah kalimat Mandarin yang benar untuk "Saya sangat senang"?', 'Which Mandarin sentence correctly means "I am very happy"?', 'ประโยคใดถูกต้องสำหรับ "ฉันดีใจมาก"?', 'Câu nào đúng cho "Tôi rất vui"?'),
      ['我很高兴 (Wǒ hěn gāoxìng)', '我是很高兴 (Wǒ shì hěn gāoxìng)', '我高兴很 (Wǒ gāoxìng hěn)'],
      0,
    ),
  };

  // Path & Popover Copy

  String get chestBadge => _t('Catatan budaya · Hadiah fase', 'Culture note · Phase gift', 'เกร็ดวัฒนธรรม · ของขวัญประจำช่วง', 'Ghi chú văn hóa · Quà giai đoạn');
  String get chestSaveCta => _t('Simpan Catatan Budaya', 'Keep Culture Note', 'เก็บเกร็ดวัฒนธรรม', 'Lưu ghi chú văn hóa');
  String get chestSavedToast => _t('Catatan budaya tersimpan!', 'Culture note saved!', 'บันทึกเกร็ดวัฒนธรรมแล้ว!', 'Đã lưu ghi chú văn hóa!');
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
  String get closeBtn => _t('Tutup', 'Close', 'ปิด', 'Đóng');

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
