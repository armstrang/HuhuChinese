/// 4-language (id, en, th, vi) copy of the written simulations (audit of 27 Dec 2026): leaving and coming back, what a
/// part asks in the learner's own words, the essay's guide mark, and the pictures in words for TalkBack.
library;

import 'speaking_i18n.dart' show spkText;

class PaperCopy {
  final String lang;
  const PaperCopy(this.lang);
  String _t(String id, String en, String th, String vi) => spkText(lang, id, en, th, vi);

  // ---- leaving and coming back
  String get leaveT => _t('Berhenti dulu?', 'Stop for now?', 'หยุดก่อนไหม', 'Tạm dừng nhé?');
  String get leaveD => _t(
    'Jawabanmu disimpan dan waktunya berhenti. Kamu bisa melanjutkannya nanti dari halaman Ujian.',
    'Your answers are kept and the clock stops. You can go on later from the Tests page.',
    'คำตอบจะถูกเก็บไว้และเวลาจะหยุด กลับมาทำต่อได้จากหน้าสอบ',
    'Câu trả lời được giữ lại và đồng hồ dừng. Bạn có thể làm tiếp từ trang Thi.',
  );
  String get leaveStay => _t('Lanjut mengerjakan', 'Keep going', 'ทำต่อ', 'Làm tiếp');
  String get leaveGo => _t('Lanjutkan nanti', 'Go on later', 'ไว้ทำต่อทีหลัง', 'Để sau');
  String get redoLeaveD => _t(
    'Ulangan soal yang salah ini tidak disimpan.',
    'This round of missed questions is not kept.',
    'รอบทบทวนข้อที่ผิดนี้จะไม่ถูกเก็บ',
    'Lượt làm lại câu sai này sẽ không được lưu.',
  );
  String get goOn => _t('Lanjutkan', 'Go on', 'ทำต่อ', 'Làm tiếp');
  String get fresh => _t('Mulai yang baru', 'Start a new one', 'เริ่มชุดใหม่', 'Bắt đầu bài mới');
  String get halfT => _t('Belum selesai', 'Not finished', 'ยังทำไม่เสร็จ', 'Chưa xong');
  String halfAt(int done, int n) => _t(
    '$done dari $n soal sudah dijawab',
    '$done of $n questions answered',
    'ตอบแล้ว $done จาก $n ข้อ',
    'Đã trả lời $done trên $n câu',
  );
  String leftMin(int m) => _t('sisa $m menit', '$m min left', 'เหลือ $m นาที', 'còn $m phút');
  String get secNext => _t('Bagian berikutnya', 'The next section', 'ส่วนถัดไป', 'Phần tiếp theo');
  String get backAgain => _t(
    'Rekamannya terputus. Kamu boleh memutarnya sekali lagi.',
    'The recording was cut off. You may play it once more.',
    'เสียงถูกตัดกลางคัน เล่นใหม่ได้อีกครั้ง',
    'Bản ghi bị ngắt. Bạn được phát lại một lần.',
  );

  // ---- the end of a section
  String get endT => _t('Akhiri bagian ini?', 'Finish this section?', 'จบส่วนนี้ไหม', 'Kết thúc phần này?');
  String endOpen(int n) => _t('$n soal belum dijawab.', '${n == 1 ? '1 question has' : '$n questions have'} no answer.', 'ยังไม่ได้ตอบ $n ข้อ', 'Còn $n câu chưa trả lời.');
  String endStar(int n) => _t('$n soal kamu tandai bintang.', '${n == 1 ? '1 question is' : '$n questions are'} starred.', 'ติดดาวไว้ $n ข้อ', '$n câu được đánh dấu sao.');
  String get endSee => _t('Lihat soalnya', 'See them', 'ดูข้อเหล่านั้น', 'Xem các câu đó');
  String get endGo => _t('Akhiri bagian ini', 'Finish this section', 'จบส่วนนี้', 'Kết thúc phần này');
  String get endGoAll => _t('Selesai dan lihat nilai', 'Finish and see the score', 'จบและดูคะแนน', 'Kết thúc và xem điểm');

  // ---- the opening
  String get noEar => _t(
    'HP ini belum punya suara Mandarin, jadi bagian mendengar dilewati. Nilainya dari bagian lain.',
    'This phone has no Chinese voice yet, so the listening part is left out. The score comes from the other parts.',
    'โทรศัพท์นี้ยังไม่มีเสียงภาษาจีน จึงข้ามส่วนการฟัง คะแนนมาจากส่วนอื่น',
    'Điện thoại này chưa có giọng tiếng Trung nên bỏ qua phần nghe. Điểm tính từ các phần khác.',
  );
  String get getVoice => _t('Pasang suara Mandarin', 'Get a Chinese voice', 'ติดตั้งเสียงภาษาจีน', 'Cài giọng tiếng Trung');
  String seenSome(int papers) => _t(
    'Sebagian soalnya pernah kamu kerjakan: kami baru punya $papers paket untuk level ini.',
    'You have had some of these questions before: there are $papers papers for this level so far.',
    'บางข้อคุณเคยทำแล้ว ตอนนี้เรามี $papers ชุดสำหรับระดับนี้',
    'Bạn đã làm một số câu này rồi: hiện chỉ có $papers đề cho cấp này.',
  );
  String get shortTag => _t('singkat', 'short', 'แบบสั้น', 'bản ngắn');

  // ---- the result
  String get blank => _t(
    'Tidak ada jawaban, jadi simulasi ini tidak dicatat.',
    'There are no answers, so this simulation is not recorded.',
    'ไม่มีคำตอบ จึงไม่บันทึกการจำลองสอบครั้งนี้',
    'Không có câu trả lời nào nên bài thi thử này không được ghi lại.',
  );
  String get noEarScore => _t('tanpa bagian mendengar', 'without the listening part', 'ไม่รวมส่วนการฟัง', 'không tính phần nghe');
  String essay(int pct, int used, int of, int han, int min, int sents) => _t(
    'Nilai panduan $pct%: $used dari $of kata atau hal, $han dari $min hanzi, $sents kalimat',
    'Guide mark $pct%: $used of $of words or points, $han of $min characters, $sents sentences',
    'คะแนนแนวทาง $pct%: คำหรือประเด็น $used จาก $of, อักษรจีน $han จาก $min ตัว, $sents ประโยค',
    'Điểm tham khảo $pct%: $used/$of từ hoặc ý, $han/$min chữ Hán, $sents câu',
  );
  String get review => _t('Lihat pembahasannya', 'See its review', 'ดูเฉลย', 'Xem lại bài');

  // ---- a picture question, for TalkBack
  String pic(String a, String what) => '$a: $what';
  String slot(String a) => _t('jawaban $a', 'answer $a', 'คำตอบ $a', 'đáp án $a');
  String get empty => _t('belum dijawab', 'no answer yet', 'ยังไม่ตอบ', 'chưa trả lời');
  String gap(int n) => _t('Isian $n', 'Gap $n', 'ช่องว่าง $n', 'Chỗ trống $n');
  String get insHow => _t(
    'Ketuk isian di teks, lalu pilih kalimatnya.',
    'Tap a gap in the text, then choose its sentence.',
    'แตะช่องว่างในข้อความ แล้วเลือกประโยค',
    'Chạm vào chỗ trống trong bài, rồi chọn câu.',
  );

  /// what a part asks, in the learner's language ('' = none, the Chinese line alone)
  String how(String zh) {
    final x = _how[zh];
    return x == null ? '' : _t(x.$1, x.$2, x.$3, x.$4);
  }

  static const _how = <String, (String, String, String, String)>{
    '听句子，选择对应的图片': ('Dengar kalimatnya, pilih gambar yang cocok', 'Listen to the sentence, choose its picture', 'ฟังประโยค แล้วเลือกภาพที่ตรงกัน', 'Nghe câu, chọn hình phù hợp'),
    '听问题，选择正确的图片': ('Dengar pertanyaannya, pilih gambar jawabannya', 'Listen to the question, choose the picture that answers it', 'ฟังคำถาม แล้วเลือกภาพที่เป็นคำตอบ', 'Nghe câu hỏi, chọn hình trả lời đúng'),
    '听对话，选择对应的图片': ('Dengar percakapannya, pilih gambar yang cocok', 'Listen to the dialogue, choose its picture', 'ฟังบทสนทนา แล้วเลือกภาพที่ตรงกัน', 'Nghe hội thoại, chọn hình phù hợp'),
    '听对话，选择最匹配的图片': ('Dengar percakapannya, pilih gambar yang paling cocok', 'Listen to the dialogue, choose the best picture', 'ฟังบทสนทนา แล้วเลือกภาพที่ตรงที่สุด', 'Nghe hội thoại, chọn hình phù hợp nhất'),
    '听一段话，选择正确答案': ('Dengar ceritanya, pilih jawaban yang benar', 'Listen to a short talk, choose the right answer', 'ฟังข้อความสั้น แล้วเลือกคำตอบที่ถูก', 'Nghe đoạn nói, chọn đáp án đúng'),
    '听对话，选择正确答案': ('Dengar percakapannya, pilih jawaban yang benar', 'Listen to the dialogue, choose the right answer', 'ฟังบทสนทนา แล้วเลือกคำตอบที่ถูก', 'Nghe hội thoại, chọn đáp án đúng'),
    '听较长的对话，选择正确答案': ('Dengar percakapan yang lebih panjang, pilih jawaban yang benar', 'Listen to a longer dialogue, choose the right answer', 'ฟังบทสนทนาที่ยาวขึ้น แล้วเลือกคำตอบที่ถูก', 'Nghe hội thoại dài hơn, chọn đáp án đúng'),
    '听对话或讲话，选择正确答案': ('Dengar percakapan atau pidato, pilih jawaban yang benar', 'Listen to a dialogue or a talk, choose the right answers', 'ฟังบทสนทนาหรือการพูด แล้วเลือกคำตอบที่ถูก', 'Nghe hội thoại hoặc bài nói, chọn đáp án đúng'),
    '听访谈，选择正确答案': ('Dengar wawancaranya, pilih jawaban yang benar', 'Listen to the interview, choose the right answers', 'ฟังบทสัมภาษณ์ แล้วเลือกคำตอบที่ถูก', 'Nghe phỏng vấn, chọn đáp án đúng'),
    '听讲话，选择正确答案': ('Dengar pidatonya, pilih jawaban yang benar', 'Listen to the talk, choose the right answers', 'ฟังการพูด แล้วเลือกคำตอบที่ถูก', 'Nghe bài nói, chọn đáp án đúng'),
    '看图片，听词语，判断对错': ('Lihat gambarnya, dengar katanya: cocok atau tidak', 'Look at the picture, hear the word: does it match?', 'ดูภาพ ฟังคำ แล้วตอบว่าตรงกันไหม', 'Nhìn hình, nghe từ: đúng hay sai'),
    '选出与句子对应的图片': ('Pilih gambar yang cocok untuk tiap kalimat', 'Choose the picture for each sentence', 'เลือกภาพให้ตรงกับแต่ละประโยค', 'Chọn hình cho từng câu'),
    '选出合适的回答': ('Pilih balasan yang cocok', 'Choose the reply that fits', 'เลือกคำตอบรับที่เหมาะ', 'Chọn câu đáp phù hợp'),
    '选词填空': ('Pilih kata untuk mengisi kalimatnya', 'Choose the word for each gap', 'เลือกคำเติมในช่องว่าง', 'Chọn từ điền vào chỗ trống'),
    '选词填表': ('Pilih kata untuk mengisi formulirnya', 'Choose the words that fill in the form', 'เลือกคำเติมในแบบฟอร์ม', 'Chọn từ điền vào mẫu'),
    '阅读短文，选择正确答案': ('Baca teks pendeknya, pilih jawaban yang benar', 'Read the short text, choose the right answer', 'อ่านข้อความสั้น แล้วเลือกคำตอบที่ถูก', 'Đọc đoạn văn ngắn, chọn đáp án đúng'),
    '阅读材料，选择正确答案': ('Baca bahannya, pilih jawaban yang benar', 'Read the material, choose the right answer', 'อ่านเอกสาร แล้วเลือกคำตอบที่ถูก', 'Đọc tài liệu, chọn đáp án đúng'),
    '阅读理解': ('Baca teksnya, jawab pertanyaannya', 'Read the text, answer the questions', 'อ่านข้อความ แล้วตอบคำถาม', 'Đọc hiểu và trả lời câu hỏi'),
    '选出合适的句子，完成对话': ('Pilih kalimat yang melengkapi percakapan', 'Choose the sentence that completes the dialogue', 'เลือกประโยคที่ทำให้บทสนทนาสมบูรณ์', 'Chọn câu để hoàn thành hội thoại'),
    '选出对应的句子': ('Pilih kalimat pasangannya', 'Choose the sentence that goes with it', 'เลือกประโยคที่เข้าคู่กัน', 'Chọn câu đi cùng'),
    '选词完成句子': ('Pilih kata untuk melengkapi kalimat', 'Choose the word that completes the sentence', 'เลือกคำเติมประโยคให้สมบูรณ์', 'Chọn từ để hoàn thành câu'),
    '根据拼音写汉字': ('Tulis hanzi dari pinyin-nya', 'Write the character for the pinyin', 'เขียนอักษรจีนจากพินอิน', 'Viết chữ Hán theo pinyin'),
    '看拼音，写汉字': ('Tulis hanzi dari pinyin-nya', 'Write the characters for the pinyin', 'เขียนอักษรจีนจากพินอิน', 'Viết chữ Hán theo pinyin'),
    '看图，用词造句': ('Lihat gambarnya, buat kalimat dengan katanya', 'Look at the picture, write a sentence with the word', 'ดูภาพ แล้วแต่งประโยคด้วยคำที่ให้', 'Nhìn hình, đặt câu với từ cho sẵn'),
    '选句填空': ('Pilih kalimat untuk mengisi teksnya', 'Choose the sentence for each gap', 'เลือกประโยคเติมในข้อความ', 'Chọn câu điền vào bài'),
    '选择正确答案填空': ('Pilih isian yang benar', 'Choose what fills each gap', 'เลือกคำตอบเติมในช่องว่าง', 'Chọn đáp án điền vào chỗ trống'),
    '排列顺序': ('Urutkan kalimatnya', 'Put the sentences in order', 'เรียงลำดับประโยค', 'Sắp xếp thứ tự câu'),
    '连词成句': ('Susun kata menjadi kalimat', 'Put the words in order', 'เรียงคำเป็นประโยค', 'Sắp xếp từ thành câu'),
    '根据题目写短文': ('Tulis karangan pendek sesuai soalnya', 'Write a short text on the topic', 'เขียนเรียงความสั้นตามโจทย์', 'Viết đoạn văn ngắn theo đề'),
    '用所给词语写短文': ('Tulis karangan pendek dengan kata yang diberikan', 'Write a short text with the given words', 'เขียนเรียงความสั้นด้วยคำที่ให้', 'Viết đoạn văn ngắn với các từ cho sẵn'),
    '根据题目写文章': ('Tulis karangan sesuai soalnya', 'Write an essay on the topic', 'เขียนเรียงความตามโจทย์', 'Viết bài văn theo đề'),
    '请确定哪个句子和哪段文字有关系': ('Cocokkan tiap kalimat dengan teksnya', 'Match each sentence with its text', 'จับคู่ประโยคกับข้อความ', 'Ghép mỗi câu với đoạn văn'),
    '看图写短文': ('Tulis karangan pendek dari grafiknya', 'Write a short text about the chart', 'เขียนข้อความสั้นจากแผนภูมิ', 'Viết đoạn văn ngắn theo biểu đồ'),
    '写信': ('Tulis balasan suratnya', 'Write the letter', 'เขียนจดหมาย', 'Viết thư'),
  };

  /// a picture of the simulations in words (its name when it has none)
  String scene(String name) {
    final x = sceneNames[name];
    if (x == null) return name.replaceAll('-', ' ');
    final p = x.split('|');
    return _t(p[0], p[1], p[2], p[3]);
  }
}

/// what each picture of assets/scenes shows: id | en | th | vi (paper_fix_test: every picture has its words)
const sceneNames = <String, String>{
  'airplane': 'pesawat terbang|an aeroplane|เครื่องบิน|máy bay',
  'alarm-clock': 'jam weker|an alarm clock|นาฬิกาปลุก|đồng hồ báo thức',
  'automobile': 'mobil|a car|รถยนต์|ô tô',
  'baby': 'bayi|a baby|ทารก|em bé',
  'backpack': 'tas ransel|a backpack|เป้สะพายหลัง|ba lô',
  'badminton': 'raket dan kok bulu tangkis|a badminton racket and shuttlecock|ไม้แบดมินตันกับลูกขนไก่|vợt và cầu lông',
  'banana': 'pisang|bananas|กล้วย|chuối',
  'bank': 'bank|a bank|ธนาคาร|ngân hàng',
  'bar-chart': 'grafik batang|a bar chart|แผนภูมิแท่ง|biểu đồ cột',
  'basketball': 'bola basket|a basketball|ลูกบาสเกตบอล|bóng rổ',
  'bed': 'tempat tidur|a bed|เตียง|giường',
  'beer-mug': 'segelas bir|a glass of beer|เบียร์หนึ่งแก้ว|cốc bia',
  'bicycle': 'sepeda|a bicycle|จักรยาน|xe đạp',
  'billboard': 'papan iklan di jalan|a billboard|ป้ายโฆษณา|biển quảng cáo',
  'birthday-cake': 'kue ulang tahun|a birthday cake|เค้กวันเกิด|bánh sinh nhật',
  'books': 'tumpukan buku|a pile of books|กองหนังสือ|chồng sách',
  'boy': 'anak laki-laki|a boy|เด็กผู้ชาย|bé trai',
  'bread': 'roti|bread|ขนมปัง|bánh mì',
  'briefcase': 'tas kerja|a briefcase|กระเป๋าเอกสาร|cặp tài liệu',
  'bus': 'bus|a bus|รถเมล์|xe buýt',
  'calendar': 'kalender|a calendar|ปฏิทิน|lịch',
  'call-man': 'laki-laki sedang menelepon|a man on the phone|ผู้ชายกำลังคุยโทรศัพท์|người đàn ông đang gọi điện',
  'call-woman': 'perempuan sedang menelepon|a woman on the phone|ผู้หญิงกำลังคุยโทรศัพท์|người phụ nữ đang gọi điện',
  'camera': 'kamera|a camera|กล้องถ่ายรูป|máy ảnh',
  'card-index': 'kartu nama|a business card|นามบัตร|tấm danh thiếp',
  'cat': 'kucing|a cat|แมว|con mèo',
  'chair': 'kursi|a chair|เก้าอี้|cái ghế',
  'chopsticks': 'sumpit|chopsticks|ตะเกียบ|đôi đũa',
  'clinking-glasses': 'dua gelas bersulang|two glasses clinking|ชนแก้ว|chạm cốc',
  'cloud-with-rain': 'awan dan hujan|rain|ฝนตก|trời mưa',
  'cloud-with-snow': 'awan dan salju|snow|หิมะตก|tuyết rơi',
  'coat': 'mantel|a coat|เสื้อโค้ต|áo khoác',
  'coin': 'uang koin|a coin|เหรียญ|đồng xu',
  'computer-man': 'laki-laki di depan komputer|a man at a computer|ผู้ชายหน้าคอมพิวเตอร์|người đàn ông bên máy tính',
  'cook': 'perempuan sedang memasak|a woman cooking|ผู้หญิงกำลังทำอาหาร|người phụ nữ đang nấu ăn',
  'cooked-rice': 'semangkuk nasi|a bowl of rice|ข้าวสวยหนึ่งชาม|bát cơm',
  'couch-and-lamp': 'sofa dan lampu di ruang tamu|a sofa and a lamp|โซฟากับโคมไฟ|ghế sofa và đèn',
  'credit-card': 'kartu kredit|a credit card|บัตรเครดิต|thẻ tín dụng',
  'crying-face': 'wajah menangis|a crying face|ใบหน้าร้องไห้|mặt đang khóc',
  'deciduous-tree': 'pohon|a tree|ต้นไม้|cái cây',
  'delivery-truck': 'truk pengiriman|a delivery truck|รถส่งของ|xe tải giao hàng',
  'department-store': 'pusat perbelanjaan|a department store|ห้างสรรพสินค้า|trung tâm thương mại',
  'desktop-computer': 'komputer|a computer|คอมพิวเตอร์|máy tính',
  'dog': 'anjing|a dog|สุนัข|con chó',
  'dollar-banknote': 'uang kertas|a banknote|ธนบัตร|tờ tiền',
  'door': 'pintu|a door|ประตู|cánh cửa',
  'dumpling': 'pangsit|dumplings|เกี๊ยว|sủi cảo',
  'elevator': 'lift|a lift|ลิฟต์|thang máy',
  'envelope': 'surat|a letter|จดหมาย|lá thư',
  'face-with-thermometer': 'orang sakit dengan termometer|someone ill with a thermometer|คนป่วยคาบปรอทวัดไข้|người ốm ngậm nhiệt kế',
  'factory': 'pabrik|a factory|โรงงาน|nhà máy',
  'fish': 'ikan|a fish|ปลา|con cá',
  'fish-dish': 'ikan di atas piring|a fish on a plate|ปลาบนจาน|đĩa cá',
  'fork-and-knife': 'dua orang makan di restoran|two people eating in a restaurant|สองคนกินข้าวในร้านอาหาร|hai người ăn ở nhà hàng',
  'fountain-pen': 'surat yang ditandatangani dengan pena|a paper being signed with a pen|เอกสารกับปากกาเซ็นชื่อ|tờ giấy đang được ký bằng bút',
  'girl': 'anak perempuan|a girl|เด็กผู้หญิง|bé gái',
  'glass-of-milk': 'segelas susu|a glass of milk|นมหนึ่งแก้ว|cốc sữa',
  'glasses': 'kacamata|glasses|แว่นตา|kính mắt',
  'grapes': 'anggur|grapes|องุ่น|nho',
  'guitar': 'gitar|a guitar|กีตาร์|đàn ghi-ta',
  'hamburger': 'hamburger|a hamburger|แฮมเบอร์เกอร์|bánh hamburger',
  'handshake': 'laki-laki dan perempuan berjabat tangan|a man and a woman shaking hands|ผู้ชายกับผู้หญิงจับมือกัน|một nam một nữ bắt tay',
  'headphone': 'headphone|headphones|หูฟัง|tai nghe',
  'health-worker': 'dokter perempuan|a female doctor|หมอผู้หญิง|nữ bác sĩ',
  'high-speed-train': 'kereta cepat|a high-speed train|รถไฟความเร็วสูง|tàu cao tốc',
  'hospital': 'rumah sakit|a hospital|โรงพยาบาล|bệnh viện',
  'hot-beverage': 'secangkir kopi panas|a cup of hot coffee|กาแฟร้อนหนึ่งถ้วย|tách cà phê nóng',
  'hotel': 'hotel|a hotel|โรงแรม|khách sạn',
  'house': 'rumah|a house|บ้าน|ngôi nhà',
  'key': 'kunci|a key|กุญแจ|chìa khóa',
  'laptop': 'laptop|a laptop|แล็ปท็อป|máy tính xách tay',
  'library': 'perpustakaan|a library|ห้องสมุด|thư viện',
  'luggage': 'koper|a suitcase|กระเป๋าเดินทาง|va li',
  'man': 'laki-laki|a man|ผู้ชาย|người đàn ông',
  'man-cook': 'koki laki-laki|a male cook|พ่อครัว|đầu bếp nam',
  'man-office-worker': 'pegawai kantor laki-laki|a man in a suit|พนักงานออฟฟิศชาย|nam nhân viên văn phòng',
  'man-running': 'laki-laki berlari|a man running|ผู้ชายวิ่ง|người đàn ông chạy bộ',
  'man-swimming': 'laki-laki berenang|a man swimming|ผู้ชายว่ายน้ำ|người đàn ông bơi',
  'man-teacher': 'guru laki-laki di depan papan tulis|a male teacher at a blackboard|ครูผู้ชายหน้ากระดาน|thầy giáo bên bảng',
  'man-walking': 'laki-laki berjalan kaki|a man walking|ผู้ชายเดิน|người đàn ông đi bộ',
  'mantelpiece-clock': 'jam meja|a clock|นาฬิกาตั้งโต๊ะ|đồng hồ để bàn',
  'meeting': 'rapat|a meeting|การประชุม|cuộc họp',
  'memo': 'kertas dan pensil|paper and a pencil|กระดาษกับดินสอ|giấy và bút chì',
  'microphone': 'laki-laki bernyanyi|a man singing|ผู้ชายร้องเพลง|người đàn ông đang hát',
  'milk-woman': 'perempuan minum susu|a woman drinking milk|ผู้หญิงดื่มนม|người phụ nữ uống sữa',
  'mobile-phone': 'ponsel|a mobile phone|โทรศัพท์มือถือ|điện thoại di động',
  'mountain': 'gunung|a mountain|ภูเขา|ngọn núi',
  'newspaper': 'koran|a newspaper|หนังสือพิมพ์|tờ báo',
  'notebook': 'buku catatan|a notebook|สมุดจด|quyển vở',
  'office-building': 'gedung kantor|an office building|ตึกสำนักงาน|tòa nhà văn phòng',
  'office-worker': 'pegawai kantor|an office worker|พนักงานออฟฟิศ|nhân viên văn phòng',
  'old-man': 'kakek|an old man|ชายชรา|ông cụ',
  'old-woman': 'nenek|an old woman|หญิงชรา|bà cụ',
  'open-book': 'buku terbuka|an open book|หนังสือที่เปิดอยู่|quyển sách mở',
  'package': 'kardus|a cardboard box|กล่องพัสดุ|thùng các-tông',
  'page-facing-up': 'selembar dokumen|a document|เอกสารหนึ่งแผ่น|tờ tài liệu',
  'people-hugging': 'laki-laki dan perempuan berdampingan|a man and a woman side by side|ผู้ชายกับผู้หญิงอยู่ข้างกัน|người đàn ông và người phụ nữ bên nhau',
  'person-biking': 'orang bersepeda|someone cycling|คนขี่จักรยาน|người đi xe đạp',
  'person-bowing': 'orang membungkuk meminta maaf|someone bowing in apology|คนก้มขอโทษ|người cúi đầu xin lỗi',
  'person-climbing': 'orang memanjat tebing|someone climbing|คนปีนเขา|người leo núi',
  'person-getting-haircut': 'perempuan dipotong rambutnya|a woman getting a haircut|ผู้หญิงกำลังตัดผม|người phụ nữ đang cắt tóc',
  'person-in-bed': 'orang tidur di tempat tidur|someone asleep in bed|คนนอนบนเตียง|người nằm ngủ trên giường',
  'person-lifting-weights': 'perempuan mengangkat beban|a woman lifting weights|ผู้หญิงยกน้ำหนัก|người phụ nữ nâng tạ',
  'person-raising-hand': 'orang mengangkat tangan|someone raising a hand|คนยกมือ|người giơ tay',
  'person-walking': 'orang berjalan kaki|someone walking|คนเดิน|người đi bộ',
  'pill': 'obat|medicine|ยา|thuốc',
  'ping-pong': 'bet dan bola pingpong|a table tennis bat and ball|ไม้ปิงปองกับลูกปิงปอง|vợt và bóng bàn',
  'pizza': 'piza|a pizza|พิซซ่า|bánh pizza',
  'post-office': 'kantor pos|a post office|ที่ทำการไปรษณีย์|bưu điện',
  'printer': 'printer|a printer|เครื่องพิมพ์|máy in',
  'rainbow': 'pelangi|a rainbow|สายรุ้ง|cầu vồng',
  'read-man': 'laki-laki membaca buku|a man reading|ผู้ชายอ่านหนังสือ|người đàn ông đọc sách',
  'read-woman': 'perempuan membaca buku|a woman reading|ผู้หญิงอ่านหนังสือ|người phụ nữ đọc sách',
  'receipt': 'struk belanja|a receipt|ใบเสร็จ|hóa đơn',
  'red-apple': 'apel|an apple|แอปเปิล|quả táo',
  'rice-woman': 'perempuan makan nasi|a woman eating rice|ผู้หญิงกินข้าว|người phụ nữ ăn cơm',
  'running-shoe': 'sepatu|a shoe|รองเท้า|chiếc giày',
  'school': 'sekolah|a school|โรงเรียน|trường học',
  'ship': 'kapal laut|a ship|เรือ|con tàu',
  'shopping-bags': 'tas belanja|shopping bags|ถุงช้อปปิ้ง|túi mua sắm',
  'shopping-cart': 'troli belanja|a shopping trolley|รถเข็นซื้อของ|xe đẩy mua hàng',
  'sing-woman': 'perempuan bernyanyi|a woman singing|ผู้หญิงร้องเพลง|người phụ nữ đang hát',
  'sleeping-face': 'wajah tertidur|a sleeping face|ใบหน้านอนหลับ|mặt đang ngủ',
  'smiling-face-with-smiling-eyes': 'wajah tersenyum|a smiling face|ใบหน้ายิ้ม|mặt cười',
  'snowman': 'manusia salju|a snowman|ตุ๊กตาหิมะ|người tuyết',
  'soccer-ball': 'bola sepak|a football|ลูกฟุตบอล|bóng đá',
  'stadium': 'stadion|a stadium|สนามกีฬา|sân vận động',
  'station': 'kereta di stasiun|a train at the station|รถไฟที่สถานี|tàu hỏa ở nhà ga',
  'steaming-bowl': 'semangkuk mi panas|a bowl of noodles|ก๋วยเตี๋ยวร้อนหนึ่งชาม|bát mì nóng',
  'strawberry': 'stroberi|a strawberry|สตรอว์เบอร์รี|dâu tây',
  'student': 'pelajar perempuan|a female student|นักเรียนหญิง|nữ sinh viên',
  'student-man': 'pelajar laki-laki|a male student|นักเรียนชาย|nam sinh viên',
  'sun': 'matahari|the sun|ดวงอาทิตย์|mặt trời',
  'sun-behind-cloud': 'matahari di balik awan|the sun behind a cloud|ดวงอาทิตย์หลังเมฆ|mặt trời sau mây',
  'sunflower': 'bunga matahari|a sunflower|ดอกทานตะวัน|hoa hướng dương',
  't-shirt': 'kaus|a T-shirt|เสื้อยืด|áo phông',
  'taxi': 'taksi|a taxi|แท็กซี่|xe taxi',
  'tea-woman': 'perempuan minum teh|a woman drinking tea|ผู้หญิงดื่มชา|người phụ nữ uống trà',
  'teacher': 'guru di depan papan tulis|a teacher at a blackboard|ครูหน้ากระดาน|giáo viên bên bảng',
  'teacup-without-handle': 'secangkir teh|a cup of tea|ชาหนึ่งถ้วย|chén trà',
  'tear-off-calendar': 'kalender sobek|a tear-off calendar|ปฏิทินแบบฉีก|lịch xé',
  'telephone-receiver': 'gagang telepon|a telephone receiver|หูโทรศัพท์|ống nghe điện thoại',
  'television': 'televisi|a television|โทรทัศน์|tivi',
  'tennis': 'raket dan bola tenis|a tennis racket and ball|ไม้เทนนิสกับลูกเทนนิส|vợt và bóng tennis',
  'ticket': 'tiket|a ticket|ตั๋ว|tấm vé',
  'tired-face': 'wajah lelah|a tired face|ใบหน้าเหนื่อยล้า|mặt mệt mỏi',
  'trophy': 'piala|a trophy|ถ้วยรางวัล|cúp vô địch',
  'umbrella-with-rain-drops': 'payung saat hujan|an umbrella in the rain|ร่มกลางสายฝน|chiếc ô dưới mưa',
  'watch': 'jam tangan|a wristwatch|นาฬิกาข้อมือ|đồng hồ đeo tay',
  'water-glass': 'segelas air|a glass of water|น้ำหนึ่งแก้ว|cốc nước',
  'water-woman': 'perempuan minum air|a woman drinking water|ผู้หญิงดื่มน้ำ|người phụ nữ uống nước',
  'watermelon': 'semangka|a watermelon|แตงโม|dưa hấu',
  'waving-hand': 'tangan melambai|a waving hand|มือโบกทักทาย|bàn tay vẫy',
  'window': 'jendela|a window|หน้าต่าง|cửa sổ',
  'woman': 'perempuan|a woman|ผู้หญิง|người phụ nữ',
  'woman-cook': 'koki perempuan|a female cook|แม่ครัว|đầu bếp nữ',
  'woman-dancing': 'perempuan menari|a woman dancing|ผู้หญิงเต้นรำ|người phụ nữ khiêu vũ',
  'woman-running': 'perempuan berlari|a woman running|ผู้หญิงวิ่ง|người phụ nữ chạy bộ',
  'woman-teacher': 'guru perempuan di depan papan tulis|a female teacher at a blackboard|ครูผู้หญิงหน้ากระดาน|cô giáo bên bảng',
  'womans-hat': 'topi|a hat|หมวก|chiếc mũ',
  'world-map': 'peta dunia|a world map|แผนที่โลก|bản đồ thế giới',
};
