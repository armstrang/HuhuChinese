/// Talking a problem over with Huhu Laoshi: what bothers the learner (ten things), what exactly (three answers), then what
/// to try for three days. Offline, four languages; the three-day plan is kept in `app.note['lh']['cp']` and moves
/// today's practice.
library;


import '../data/bct_topics.dart' show bctTopicName;
import '../data/words.dart' show Word;
import 'app.dart';
import 'laoshi.dart';
import 'laoshi_coach_i18n.dart' show CoachCopy;
import 'stats_analytics.dart';

enum CounselTrack { progress, lesson }

enum CounselPactKind {
  recovery,
  toneEar,
  hanziWrite,
  grammar,
  speakCulture,
  examSprint,
  steadyAnchor,
}

class CounselPact {
  final CounselPactKind kind;
  final String topicId;
  final int startDay;
  final int expireDay;

  const CounselPact({
    required this.kind,
    required this.topicId,
    required this.startDay,
    required this.expireDay,
  });
}

class CounselTopic {
  final String id;
  final CounselTrack track;
  final String seal;
  final String title;
  final String subtitle;
  final bool suggested;

  const CounselTopic({
    required this.id,
    required this.track,
    required this.seal,
    required this.title,
    required this.subtitle,
    this.suggested = false,
  });
}

class CounselOption {
  final String id;
  final String label;

  const CounselOption({required this.id, required this.label});
}

class CounselClarify {
  final String topicId;
  final String title;
  final String dataMirror;
  final String question;
  final List<CounselOption> options;

  const CounselClarify({
    required this.topicId,
    required this.title,
    required this.dataMirror,
    required this.question,
    required this.options,
  });
}

class CounselPrescription {
  final String topicId;
  final String optionId;
  final String empathy;
  final String diagnosis;
  final String langCultureTip;
  final CounselPactKind pactKind;
  final String pactTitle;
  final String pactEffect;
  final String actionLabel;
  final LaoshiAction action;
  final String? payload;
  final List<Word> targetWords;

  const CounselPrescription({
    required this.topicId,
    required this.optionId,
    required this.empathy,
    required this.diagnosis,
    required this.langCultureTip,
    required this.pactKind,
    required this.pactTitle,
    required this.pactEffect,
    required this.actionLabel,
    required this.action,
    this.payload,
    this.targetWords = const [],
  });
}

class CounselCopy {
  final String lang;
  const CounselCopy(this.lang);

  String _t(String id, String en, String th, String vi) => switch (lang) {
        'en' => en,
        'th' => th,
        'vi' => vi,
        _ => id,
      };

  String pactDay(int day) => _t('Hari ke-$day dari 3', 'Day $day of 3', 'วันที่ $day จาก 3', 'Ngày $day trong 3 ngày');
  String get tryThis => _t('Coba ini tiga hari.', 'Try this for three days.', 'ลองแบบนี้สามวันนะ', 'Thử cách này ba ngày nhé.');
  String get askNow => _t(
        'Apa yang paling terasa berat sekarang?',
        'What feels hardest right now?',
        'ตอนนี้อะไรรู้สึกยากที่สุด?',
        'Lúc này điều gì thấy khó nhất?',
      );
  String askBack(int gap, int words) => _t(
        'Kamu sempat jeda $gap hari, tapi $words katamu masih ada. Apa yang terasa berat?',
        'You were away $gap days, and your $words words are still there. What feels hard?',
        'คุณหยุดไป $gap วัน แต่ $words คำของคุณยังอยู่ อะไรรู้สึกยาก?',
        'Bạn nghỉ $gap ngày, nhưng $words từ của bạn vẫn còn. Điều gì thấy khó?',
      );
  String askPact(int day) => _t(
        'Ini hari ke-$day dari 3. Masih ada yang terasa berat?',
        'This is day $day of 3. Is anything still hard?',
        'วันนี้วันที่ $day จาก 3 ยังมีอะไรรู้สึกยากไหม?',
        'Hôm nay là ngày $day trong 3 ngày. Còn gì thấy khó không?',
      );
  String get sheetTitle => _t(
        'Kendala belajar',
        'What gets in the way',
        'ปัญหาการเรียน',
        'Khó khăn khi học',
      );
  String get trackProgress => _t(
        'Ritme belajar',
        'Study rhythm',
        'จังหวะการเรียน',
        'Nhịp học',
      );
  String get trackLesson => _t(
        'Bahasa Mandarin',
        'The language itself',
        'ภาษาจีน',
        'Tiếng Trung',
      );
  String get fitsNow => _t(
        'Paling cocok sekarang',
        'Fits you now',
        'ตรงกับคุณตอนนี้',
        'Hợp với bạn lúc này',
      );
  String get dataHeading => _t(
        'Dari catatan belajarmu',
        'From your study record',
        'จากบันทึกการเรียนของคุณ',
        'Từ ghi chép học tập của bạn',
      );
  String get langCultureHeading => _t(
        'Perlu kamu tahu',
        'Good to know',
        'เรื่องน่ารู้',
        'Nên biết',
      );
  String get clearPactBtn => _t(
        'Akhiri',
        'End it',
        'จบแผน',
        'Kết thúc',
      );
  String get savePactOnly => _t(
        'Nanti',
        'Later',
        'ไว้ก่อน',
        'Để sau',
      );
  String get pactSavedToast => _t(
        'Rencana tiga hari sudah jalan.',
        'Your three-day plan is on.',
        'เริ่มแผนสามวันแล้ว',
        'Kế hoạch ba ngày đã bắt đầu.',
      );

  String pactName(CounselPactKind kind) => switch (kind) {
        CounselPactKind.recovery => _t('Pelan-pelan dulu', 'Easy does it', 'ค่อยเป็นค่อยไป', 'Nhẹ nhàng thôi'),
        CounselPactKind.toneEar => _t('Nada dan telinga', 'Tones and ears', 'วรรณยุกต์และการฟัง', 'Thanh điệu và đôi tai'),
        CounselPactKind.hanziWrite => _t('Bentuk hanzi', 'The shape of hanzi', 'รูปอักษรจีน', 'Mặt chữ Hán'),
        CounselPactKind.grammar => _t('Pola kalimat', 'Sentence patterns', 'โครงสร้างประโยค', 'Mẫu câu'),
        CounselPactKind.speakCulture => _t('Berani bicara', 'Speak up', 'กล้าพูด', 'Mạnh dạn nói'),
        CounselPactKind.examSprint => _t('Siap ujian', 'Ready for the exam', 'พร้อมสอบ', 'Sẵn sàng đi thi'),
        CounselPactKind.steadyAnchor => _t('Sedikit tiap hari', 'A little every day', 'วันละนิดทุกวัน', 'Mỗi ngày một ít'),
      };

  String pactEffect(CounselPactKind kind) => switch (kind) {
        CounselPactKind.recovery => _t(
            'Kata baru berhenti dulu. Sehari cukup 3 sampai 10 menit, mulai dari kartu yang paling akrab.',
            'No new words for now. 3 to 10 minutes a day, starting with the cards you know best.',
            'พักคำใหม่ก่อน วันละ 3 ถึง 10 นาทีก็พอ เริ่มจากคำที่คุ้นที่สุด',
            'Tạm dừng từ mới. Mỗi ngày 3 đến 10 phút, bắt đầu từ thẻ quen nhất.',
          ),
        CounselPactKind.toneEar => _t(
            'Setiap hari dimulai dengan latihan mendengar dan membedakan nada.',
            'Every day starts with listening and telling tones apart.',
            'ทุกวันเริ่มด้วยการฝึกฟังและแยกวรรณยุกต์',
            'Mỗi ngày bắt đầu bằng luyện nghe và phân biệt thanh điệu.',
          ),
        CounselPactKind.hanziWrite => _t(
            'Kata yang sering salah dan latihan menulis datang sebelum kata baru.',
            'Words you often miss and writing practice come before new words.',
            'คำที่ผิดบ่อยและการฝึกเขียนมาก่อนคำใหม่',
            'Từ hay sai và luyện viết đến trước từ mới.',
          ),
        CounselPactKind.grammar => _t(
            'Setiap hari dimulai dengan pola dan menyusun kalimat.',
            'Every day starts with patterns and building sentences.',
            'ทุกวันเริ่มด้วยโครงสร้างและการเรียงประโยค',
            'Mỗi ngày bắt đầu bằng mẫu câu và ghép câu.',
          ),
        CounselPactKind.speakCulture => _t(
            'Bicara dan menirukan kalimat datang paling dulu, juga ungkapan yang sopan.',
            'Speaking and repeating lines come first, with polite phrases too.',
            'ฝึกพูดและพูดตามมาก่อน รวมถึงสำนวนสุภาพ',
            'Luyện nói và nhại câu đến trước, cả cách nói lịch sự nữa.',
          ),
        CounselPactKind.examSprint => _t(
            'Simulasi dengan waktu dan bagian terlemahmu datang paling dulu.',
            'Timed papers and your weakest part come first.',
            'ข้อสอบจับเวลาและส่วนที่อ่อนที่สุดของคุณมาก่อน',
            'Đề thi bấm giờ và phần yếu nhất của bạn đến trước.',
          ),
        CounselPactKind.steadyAnchor => _t(
            'Porsinya kecil dan mudah diulang, di jam kamu paling segar.',
            'Small rounds you can repeat, at the hour you are freshest.',
            'รอบสั้นๆ ที่ทำซ้ำได้ง่าย ในช่วงที่คุณสดชื่นที่สุด',
            'Mỗi lượt nhỏ, dễ lặp lại, vào giờ bạn tỉnh táo nhất.',
          ),
      };

  String followUpHero(int day, String pactTitle) => _t(
        'Hari ke-$day dari 3: $pactTitle. Latihan hari ini sudah menyesuaikan.',
        'Day $day of 3: $pactTitle. Today’s practice already follows it.',
        'วันที่ $day จาก 3: $pactTitle แบบฝึกวันนี้ปรับตามแล้ว',
        'Ngày $day trong 3 ngày: $pactTitle. Bài tập hôm nay đã theo đó.',
      );
}

class LaoshiCounsel {
  LaoshiCounsel._();

  // ---- Compact 3-Day Pact Storage inside app.note['lh']['cp'] ----
  static Map<String, dynamic> _lhMap(App a) {
    final raw = a.note['lh'];
    return raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
  }

  static void _saveLh(App a, Map<String, dynamic> m) {
    a.note['lh'] = m;
    a.saveNote();
    a.changed();
  }

  static CounselPact? activePact(App a) {
    final raw = _lhMap(a)['cp'];
    if (raw is! Map) return null;
    final (kindStr, s, e) = (raw['k'], raw['s'], raw['e']);
    final topicId = '${raw['t'] ?? ''}';
    final start = s is num && s.isFinite ? s.toInt() : 0;
    final exp = e is num && e.isFinite ? e.toInt() : 0;
    final today = a.lm.today();
    // (a plan is three days: a last day further ahead stood there since a wrong clock)
    if (exp < today || exp > today + 2) return null;
    for (final k in CounselPactKind.values) {
      if (k.name == kindStr) {
        return CounselPact(kind: k, topicId: topicId, startDay: start, expireDay: exp);
      }
    }
    return null;
  }

  static int pactDayNumber(App a, CounselPact pact) {
    final today = a.lm.today();
    return (today - pact.startDay + 1).clamp(1, 3);
  }

  static void setPact(App a, CounselPactKind kind, String topicId) {
    final m = _lhMap(a);
    final today = a.lm.today();
    m['cp'] = <String, dynamic>{
      'k': kind.name,
      't': topicId,
      's': today,
      'e': today + 2, // 3 inclusive days: day 1 (today), day 2, day 3
    };
    _saveLh(a, m);
  }

  static void clearPact(App a) {
    final m = _lhMap(a);
    if (!m.containsKey('cp')) return;
    m.remove('cp');
    _saveLh(a, m);
  }

  // ---- Step 0: Personalized Opening Note ----
  static String openingNote(App a, LaoshiSnapshot snap, {required bool bct}) {
    final cc = CounselCopy(a.lang);
    final pact = activePact(a);
    final day = pact == null ? 0 : pactDayNumber(a, pact);
    if (day >= 2) return cc.askPact(day);
    final gap = a.isNewbie() ? 0 : a.lm.sinceLast()?.gap ?? 0;
    final words = bct ? a.bprog.j.length : a.lm.mem.length;
    return gap >= 2 && words > 0 ? cc.askBack(gap, words) : cc.askNow;
  }

  // ---- Step 1: 10 Context-Aware Topics (5 Progress + 5 Lesson/Language/Culture) ----
  static List<CounselTopic> topics(App a, LaoshiSnapshot snap, {required bool bct}) {
    final l = a.lang;
    String t(String id, String en, String th, String vi) => switch (l) {
          'en' => en,
          'th' => th,
          'vi' => vi,
          _ => id,
        };

    final sl = a.lm.sinceLast();
    final gap = (!a.isNewbie() && sl != null && sl.gap >= 2) ? sl.gap : 0;
    final dueToday = snap.forecast7.isNotEmpty ? snap.forecast7.first : 0;
    final hasOverload = dueToday >= 22 || snap.cliffDay > 0;
    final hasExam = (a.lm.goal?['date'] as String?)?.isNotEmpty == true || a.lm.btOpen() || (bct && a.bctInfo.waitExam);
    final weakKey = snap.pillars.isNotEmpty ? snap.pillars[snap.weakPillarIndex.clamp(0, snap.pillars.length - 1)].key : '';
    final fx = snap.forensic.kind;

    return [
      // Progress & Psychology Track
      CounselTopic(
        id: 'overwhelmed',
        track: CounselTrack.progress,
        seal: '缓',
        title: t('Kewalahan tumpukan kartu', 'Overwhelmed by review pile', 'รู้สึกการ์ดค้างเยอะเกินไป', 'Quá tải vì thẻ ôn dồn nhiều'),
        subtitle: t(
          'Beban terasa berat atau bingung harus mulai dari mana',
          'Reviews feel heavy or hard to start',
          'โหลดหนักเกินไปจนไม่อยากเปิดเริ่ม',
          'Cảm thấy nặng nề, khó bắt đầu',
        ),
        suggested: hasOverload,
      ),
      CounselTopic(
        id: 'burnout',
        track: CounselTrack.progress,
        seal: '息',
        title: t('Jenuh, lelah, atau susah konsisten', 'Tired, burned out, or inconsistent', 'เหนื่อย เบื่อ หรือทำต่อเนื่องไม่ได้', 'Mệt mỏi, chán nản hay khó đều đặn'),
        subtitle: t(
          'Ingin menjaga ritme tanpa terasa seperti paksaan',
          'Keep a steady rhythm without forcing willpower',
          'อยากรักษาวินัยแบบไม่ฝืนตัวเองเกินไป',
          'Giữ nhịp học tự nhiên mà không gượng ép',
        ),
        suggested: snap.energy == LaoshiEnergy.tired,
      ),
      CounselTopic(
        id: 'stagnant',
        track: CounselTrack.progress,
        seal: '破',
        title: t('Merasa jalan di tempat / skor turun', 'Feeling stuck or scores dropping', 'รู้สึกไม่ก้าวหน้าหรือคะแนนตก', 'Cảm giác dậm chân tại chỗ / điểm giảm'),
        subtitle: t(
          'Sudah latihan tapi terasa mudah lupa atau sering meleset',
          'Practicing yet still forgetting or missing answers',
          'ฝึกแล้วแต่ยังลืมง่ายหรือตอบผิดบ่อย',
          'Có học nhưng vẫn hay quên hoặc sai nhiều',
        ),
        suggested: fx == ForensicKind.quadFastSloppy || fx == ForensicKind.quadRebuild,
      ),
      CounselTopic(
        id: 'exam_anxiety',
        track: CounselTrack.progress,
        seal: '考',
        title: t(
          bct ? 'Cemas menghadapi ujian BCT' : 'Cemas menghadapi ujian HSK',
          bct ? 'Anxious about the BCT exam' : 'Anxious about the HSK exam',
          bct ? 'กังวลเรื่องสอบ BCT' : 'กังวลเรื่องสอบ HSK',
          bct ? 'Lo lắng trước kỳ thi BCT' : 'Lo lắng trước kỳ thi HSK',
        ),
        subtitle: t(
          'Takut kehabisan waktu atau bingung menyusun prioritas',
          'Worried about timing or where to focus first',
          'กลัวทำไม่ทันหรือจัดลำดับความสำคัญไม่ถูก',
          'Sợ thiếu giờ hoặc chưa biết ưu tiên phần nào',
        ),
        suggested: hasExam,
      ),
      CounselTopic(
        id: 'comeback',
        track: CounselTrack.progress,
        seal: '归',
        title: t('Baru kembali setelah jeda lama', 'Returning after a long break', 'กลับมาเรียนหลังหยุดไปนาน', 'Quay lại sau thời gian gián đoạn'),
        subtitle: t(
          'Takut banyak materi hilang dan butuh pemanasan tenang',
          'Worried about forgetting and needing a calm restart',
          'กังวลว่าลืมไปเยอะและอยากเริ่มอุ่นเครื่องใหม่',
          'Lo quên nhiều và cần cách khởi động lại êm ái',
        ),
        suggested: gap >= 2,
      ),

      // Lesson, Chinese SLA & Culture Track
      CounselTopic(
        id: 'tones_ear',
        track: CounselTrack.lesson,
        seal: '声',
        title: t('Bingung nada & bunyi Mandarin', 'Confused by Mandarin tones & sounds', 'สับสนวรรณยุกต์และเสียงภาษาจีน', 'Nhầm thanh điệu & âm tiếng Trung'),
        subtitle: t(
          'Nada 2/3, bunyi mirip, atau susah tangkap audio cepat',
          'Tone 2/3 mix-ups, close initials, or fast speech',
          'แยกเสียง 2/3 ไม่ออก พยัญชนะคล้าย หรือฟังเร็วไม่ทัน',
          'Hay nhầm thanh 2/3, âm gần giống hoặc nghe nhanh không kịp',
        ),
        suggested: fx == ForensicKind.tone || fx == ForensicKind.initial || fx == ForensicKind.finalSound || weakKey == 'listen',
      ),
      CounselTopic(
        id: 'hanzi_twins',
        track: CounselTrack.lesson,
        seal: '形',
        title: t('Hanzi mirip sering tertukar', 'Similar Hanzi keep getting mixed up', 'ตัวอักษรจีนคล้ายกันจำสับสน', 'Hay nhầm chữ Hán giống nhau'),
        subtitle: t(
          'Ingat bunyi tapi lupa bentuk huruf atau salah baca radikal',
          'Remember the sound but blur the character shape',
          'จำเสียงได้แต่สับสนรูปตัวอักษรหรือหมวดนำ',
          'Nhớ âm nhưng lẫn mặt chữ hoặc bộ thủ',
        ),
        suggested: fx == ForensicKind.visualTwin || snap.leeches.any((e) => !e.isStarter),
      ),
      CounselTopic(
        id: 'grammar_flow',
        track: CounselTrack.lesson,
        seal: '构',
        title: t('Susah menyusun kalimat & tata bahasa', 'Struggling with grammar & word order', 'สับสนไวยากรณ์และการเรียงประโยค', 'Khó ghép câu & dùng ngữ pháp'),
        subtitle: t(
          'Tahu arti tiap kata, tapi bingung urutan dan partikelnya',
          'Know individual words, yet stuck combining them naturally',
          'รู้ความหมายทีละคำแต่เรียงประโยคและใช้คำเสริมไม่ถูก',
          'Biết nghĩa từng từ nhưng lúng túng trật tự câu và trợ từ',
        ),
        suggested: weakKey == 'grammar',
      ),
      CounselTopic(
        id: 'speak_block',
        track: CounselTrack.lesson,
        seal: '口',
        title: t('Paham baca, tapi kaku saat bicara', 'Understand reading, freeze when speaking', 'อ่านเข้าใจแต่พูดไม่ออก', 'Đọc hiểu nhưng cứng miệng khi nói'),
        subtitle: t(
          'Lidah terasa kaku, terlalu bergantung pinyin, atau ragu bicara',
          'Hesitant pronunciation, relying on pinyin, or blanking aloud',
          'ไม่กล้าออกเสียง พึ่งพินอินมากไป หรือตอบโต้ไม่ทัน',
          'Ngại phát âm, phụ thuộc phiên âm hoặc phản xạ nói chậm',
        ),
        suggested: weakKey == 'active' || weakKey == 'speak' || weakKey == 'bct_speak',
      ),
      CounselTopic(
        id: 'culture_bct',
        track: CounselTrack.lesson,
        seal: '礼',
        title: t(
          bct ? 'Nuansa sopan santun & komunikasi kerja BCT' : 'Nuansa sopan santun & budaya komunikasi',
          bct ? 'Workplace politeness & BCT communication' : 'Politeness, tone & Chinese cultural nuance',
          bct ? 'มารยาทการสื่อสารและการทำงาน BCT' : 'มารยาทภาษาและบริบทวัฒนธรรมจีน',
          bct ? 'Sắc thái lịch sự & giao tiếp công sở BCT' : 'Sắc thái lịch sự & văn hóa giao tiếp',
        ),
        subtitle: t(
          'Cara menolak halus, bicara ke atasan/klien, dan beda formal-santai',
          'Soft refusals, speaking to seniors/clients, formal vs casual',
          'วิธีปฏิเสธอย่างนุ่มนวล คุยกับผู้ใหญ่/ลูกค้า และระดับภาษา',
          'Cách từ chối khéo, nói với cấp trên/khách hàng, trang trọng vs thân mật',
        ),
        suggested: bct,
      ),
    ];
  }

  // ---- Step 2: Empirical Data Mirror + 1 Smart Clarifying Question ----
  static CounselClarify clarify(App a, LaoshiSnapshot snap, String topicId) {
    final l = a.lang;
    String t(String id, String en, String th, String vi) => switch (l) {
          'en' => en,
          'th' => th,
          'vi' => vi,
          _ => id,
        };

    final dueToday = snap.forecast7.isNotEmpty ? snap.forecast7.first : 0;
    // (nothing measured = nothing said about it)
    final peak = snap.peakHour == null ? null : '${snap.peakHour!.toString().padLeft(2, '0')}:00';
    final adv = AdvStats.compute(a.lm);
    final weak = snap.pillars.isNotEmpty
        ? snap.pillars[snap.weakPillarIndex.clamp(0, snap.pillars.length - 1)]
        : const LaoshiPillar(key: 'recall', label: 'Ingat', score: 0);
    final topLeech = snap.leeches.firstOrNull;
    final twin = topLeech?.confusedWith;
    final kin = topLeech?.morphemeAnchor == null ? const <String>[] : [for (final x in topLeech!.morphemeSiblings) x.hanzi];
    final sl = a.lm.sinceLast();
    final gap = sl?.gap ?? 0;
    final keepPct = sl?.recall; // already a percentage (it used to say "9700%")
    final solidN = snap.bct ? a.bctInfo.solid : a.lm.mem.values.where(a.lm.solid).length;
    int? part(String key) => snap.pillars.where((x) => x.key == key).firstOrNull?.score;
    final hear = part('listen'), gram = part('grammar');
    String peakDay() => CoachCopy(l).day((AdvStats.isoWeekdayOf(a.lm.today()) - 1 + snap.cliffDay) % 7 + 1);

    return switch (topicId) {
      'overwhelmed' => CounselClarify(
          topicId: topicId,
          title: t('Kewalahan tumpukan kartu', 'Overwhelmed by review pile', 'การ์ดค้างเยอะเกินไป', 'Quá tải thẻ ôn'),
          dataMirror: snap.cliffDay > 0 && snap.cliffDay < snap.forecast7.length
              ? t(
            'Hari ini ada $dueToday kartu yang menunggu. ${peakDay()} ada ${snap.cliffCount}.',
            '$dueToday cards are waiting today. ${peakDay()} brings ${snap.cliffCount}.',
            'วันนี้มี $dueToday การ์ดรออยู่ ${peakDay()}จะมี ${snap.cliffCount} การ์ด',
            'Hôm nay có $dueToday thẻ đang chờ. ${peakDay()} có ${snap.cliffCount} thẻ.',
          )
              : t(
            'Hari ini ada $dueToday kartu yang menunggu. Tidak harus habis sekali duduk.',
            '$dueToday cards are waiting today. They need not all go in one sitting.',
            'วันนี้มี $dueToday การ์ดรออยู่ ไม่ต้องทำให้หมดในครั้งเดียว',
            'Hôm nay có $dueToday thẻ đang chờ. Không cần làm hết trong một lần.',
          ),
          question: t('Bagian mana yang paling berat?', 'Which part is heaviest?', 'ส่วนไหนหนักที่สุด?', 'Phần nào nặng nhất?'),
          options: [
            CounselOption(id: 'pile', label: t('Jumlah kartunya terlalu banyak untuk sekali duduk', 'Too many cards to clear in one sitting', 'จำนวนการ์ดเยอะเกินกว่าจะทำรวดเดียว', 'Quá nhiều thẻ cho một lần ngồi học')),
            CounselOption(id: 'fear', label: t('Takut banyak yang salah kalau dibuka sekarang', 'Afraid I will miss too many if I start', 'กลัวเปิดมาแล้วตอบผิดเยอะ', 'Sợ mở ra sẽ quên và sai nhiều')),
            CounselOption(id: 'time', label: t('Waktuku hari ini cuma tersisa 3–5 menit', 'I only have 3–5 minutes free today', 'วันนี้มีเวลาว่างแค่ 3–5 นาที', 'Hôm nay mình chỉ rảnh 3–5 phút')),
          ],
        ),
      'burnout' => CounselClarify(
          topicId: topicId,
          title: t('Jenuh atau susah konsisten', 'Tired or inconsistent', 'เหนื่อยหรือทำต่อเนื่องยาก', 'Mệt mỏi hay khó đều đặn'),
          dataMirror: [
            if (peak != null)
              t(
            'Kamu paling segar belajar sekitar pukul $peak.',
            'You study best around $peak.',
            'คุณเรียนได้ดีที่สุดราว $peak น.',
            'Bạn học tốt nhất vào khoảng $peak.',
          ),
            t(
            'Rantaimu sekarang ${adv.currentStreak} hari.',
            'Your streak is ${adv.currentStreak} days.',
            'ตอนนี้เรียนต่อเนื่อง ${adv.currentStreak} วัน',
            'Chuỗi của bạn đang là ${adv.currentStreak} ngày.',
          ),
          ].join(' '),
          question: t('Apa yang paling sering memutus ritmemu?', 'What breaks your rhythm most often?', 'อะไรทำให้คุณขาดตอนบ่อยที่สุด?', 'Điều gì hay làm bạn đứt nhịp nhất?'),
          options: [
            CounselOption(id: 'energy', label: t('Sudah terlalu lelah setelah aktivitas utama', 'Already drained after work or classes', 'หมดแรงหลังงานหรือเรียนหลัก', 'Quá mệt sau giờ làm hoặc giờ học')),
            CounselOption(id: 'forget', label: t('Sering terlewat jadwal sampai lupa buka', 'Busy day makes me forget to open it', 'ยุ่งจนลืมเปิดเรียน', 'Bận rộn nên hay quên mở ứng dụng')),
            CounselOption(id: 'bored', label: t('Pola latihannya terasa monoton', 'The routine feels repetitive', 'รูปแบบฝึกเดิมๆ เริ่มน่าเบื่อ', 'Cách luyện lặp lại thấy hơi chán')),
          ],
        ),
      'stagnant' => CounselClarify(
          topicId: topicId,
          title: t('Merasa jalan di tempat', 'Feeling stuck or dipping', 'รู้สึกไม่ก้าวหน้า', 'Cảm giác dậm chân tại chỗ'),
          dataMirror: t(
            'Sudah ada $solidN kata yang kuat. Yang paling menahanmu sekarang ${weak.label} (${weak.score}%).',
            'You already have $solidN strong words. What holds you back most now is ${weak.label} (${weak.score}%).',
            'คุณมีคำที่แม่นแล้ว $solidN คำ ตอนนี้ที่รั้งคุณไว้มากที่สุดคือ${weak.label} (${weak.score}%)',
            'Bạn đã có $solidN từ vững. Điều đang kéo bạn lại nhiều nhất là ${weak.label} (${weak.score}%).',
          ),
          question: t('Kapan kamu merasa paling buntu?', 'When do you feel most stuck?', 'ตอนไหนที่รู้สึกตันที่สุด?', 'Khi nào bạn thấy bế tắc nhất?'),
          options: [
            CounselOption(id: 'slips', label: t('Sering salah meski rasanya sudah pernah lihat', 'Keep missing words I feel I know', 'ตอบผิดซ้ำทั้งที่รู้สึกคุ้นตา', 'Hay sai dù thấy từ rất quen')),
            CounselOption(id: 'forget_fast', label: t('Kata baru terasa cepat menguap besoknya', 'New words seem to fade the next day', 'คำใหม่รู้สึกจางหายเร็วในวันถัดไป', 'Từ mới cảm giác nhanh bay sang hôm sau')),
            CounselOption(id: 'next_step', label: t('Bingung cara naik ke tingkat berikutnya', 'Unsure how to break into the next level', 'ไม่แน่ใจว่าจะก้าวไประดับถัดไปยังไง', 'Chưa rõ cách bứt lên cấp tiếp theo')),
          ],
        ),
      'exam_anxiety' => CounselClarify(
          topicId: topicId,
          title: t('Cemas menghadapi ujian', 'Exam anxiety & strategy', 'กังวลเรื่องสอบ', 'Lo lắng trước kỳ thi'),
          dataMirror: t(
            'Bagian terlemahmu sekarang ${weak.label} (${weak.score}%). Satu bagian yang lemah lebih cepat menaikkan nilai daripada mengulang yang sudah kuat.',
            'Your weakest part now is ${weak.label} (${weak.score}%). Working on one weak part lifts the score faster than going over what you do well.',
            'ส่วนที่อ่อนที่สุดตอนนี้คือ${weak.label} (${weak.score}%) ฝึกส่วนที่อ่อนส่วนเดียวเพิ่มคะแนนได้เร็วกว่าทวนสิ่งที่เก่งแล้ว',
            'Phần yếu nhất hiện là ${weak.label} (${weak.score}%). Luyện một phần yếu giúp tăng điểm nhanh hơn ôn lại phần đã vững.',
          ),
          question: t('Apa yang paling membuatmu tegang?', 'What makes you most nervous?', 'อะไรทำให้ตื่นเต้นที่สุด?', 'Điều gì làm bạn căng thẳng nhất?'),
          options: [
            CounselOption(id: 'pacing', label: t('Takut panik & kehabisan waktu saat soal beruntun', 'Worried about panicking under the timer', 'กลัวตื่นเต้นและทำไม่ทันเวลา', 'Sợ cuống và thiếu thời gian')),
            CounselOption(id: 'weak_sec', label: t('Belum percaya diri di bagian yang paling lemah', 'Not confident in my weakest section', 'ยังไม่มั่นใจในพาร์ตที่อ่อนที่สุด', 'Chưa tự tin ở phần mình yếu nhất')),
            CounselOption(id: 'plan', label: t('Bingung membagi latihan harian menjelang ujian', 'Unsure how to split daily prep', 'ไม่รู้จะแบ่งเวลาซ้อมแต่ละวันยังไง', 'Chưa biết chia bài ôn mỗi ngày ra sao')),
          ],
        ),
      'comeback' => CounselClarify(
          topicId: topicId,
          title: t('Kembali setelah jeda', 'Returning after a break', 'กลับมาหลังเว้นช่วง', 'Quay lại sau thời gian nghỉ'),
          dataMirror: snap.bct || keepPct == null
              ? t(
            '${snap.bct ? a.bprog.j.length : a.lm.mem.length} kata yang pernah kamu pelajari masih tersimpan.',
            'The ${snap.bct ? a.bprog.j.length : a.lm.mem.length} words you studied are still here.',
            '${snap.bct ? a.bprog.j.length : a.lm.mem.length} คำที่คุณเคยเรียนยังอยู่',
            '${snap.bct ? a.bprog.j.length : a.lm.mem.length} từ bạn từng học vẫn còn đây.',
          )
              : t(
            'Kamu jeda $gap hari. Dari ${a.lm.mem.length} kata, kira-kira $keepPct% masih kamu ingat.',
            'You were away $gap days. Of ${a.lm.mem.length} words, you likely still know about $keepPct%.',
            'คุณหยุดไป $gap วัน จาก ${a.lm.mem.length} คำ คุณน่าจะยังจำได้ราว $keepPct%',
            'Bạn nghỉ $gap ngày. Trong ${a.lm.mem.length} từ, có lẽ bạn còn nhớ khoảng $keepPct%.',
          ),
          question: t('Mau mulai lagi seperti apa?', 'How would you like to start again?', 'อยากเริ่มใหม่แบบไหน?', 'Bạn muốn bắt đầu lại thế nào?'),
          options: [
            CounselOption(id: 'gentle', label: t('Pelan-pelan dulu, hanya sapa kartu akrab', 'Very gentle, just greet familiar cards', 'ค่อยเป็นค่อยไป ทักทายคำที่คุ้นก่อน', 'Thật nhẹ nhàng, chỉ ôn vài thẻ quen')),
            CounselOption(id: 'check', label: t('Ingin tahu mana yang masih ingat & mana yang pudar', 'Check what stayed and what faded', 'อยากเช็กว่าคำไหนยังจำได้และคำไหนจางลง', 'Muốn xem từ nào còn nhớ, từ nào mờ')),
            CounselOption(id: 'habit', label: t('Ingin langsung bangun rutinitas baru yang realistis', 'Build a realistic new daily habit', 'อยากวางนิสัยใหม่ที่ทำได้จริงทุกวัน', 'Muốn tạo thói quen mới dễ duy trì')),
          ],
        ),
      'tones_ear' => CounselClarify(
          topicId: topicId,
          title: t('Nada & bunyi Mandarin', 'Mandarin tones & listening', 'วรรณยุกต์และการฟัง', 'Thanh điệu & luyện nghe'),
          dataMirror: [
            if (hear != null)
              t(
            'Mendengarmu sekarang $hear%.',
            'Your listening is at $hear% now.',
            'การฟังของคุณตอนนี้อยู่ที่ $hear%',
            'Phần nghe của bạn hiện ở mức $hear%.',
          ),
            t(
            'Telinga belajar nada dari dua bunyi yang mirip, bukan dari menghafal angkanya.',
            'Ears learn tones from two sounds side by side, not from learning their numbers.',
            'หูเรียนรู้วรรณยุกต์จากเสียงที่คล้ายกันสองเสียง ไม่ใช่จากการท่องเลขเสียง',
            'Tai học thanh điệu từ hai âm gần giống nhau, không phải từ việc thuộc số thanh.',
          ),
          ].join(' '),
          question: t('Bunyi mana yang paling sering mengecohmu?', 'Which sounds fool you most often?', 'เสียงแบบไหนหลอกคุณบ่อยที่สุด?', 'Âm nào hay đánh lừa bạn nhất?'),
          options: [
            CounselOption(id: 't23', label: t('Nada 2/3 tertukar atau bingung perubahan nada (seperti 你好, 不是, 一个)', 'Tone 2/3 blur or confused by tone changes (like 你好, 不是, 一个)', 'เสียง 2/3 คล้ายกัน หรือสับสนการเปลี่ยนเสียง (เช่น 你好, 不是, 一个)', 'Nhầm thanh 2/3 hoặc biến điệu (như 你好, 不是, 一个)')),
            CounselOption(id: 'initials', label: t('Konsonan mirip (z/c/s vs zh/ch/sh) atau bunyi hembusan p/t/k vs b/d/g', 'Close initials (z/c/s vs zh/ch/sh) or aspirated p/t/k vs b/d/g', 'พยัญชนะคล้าย (z/c/s กับ zh/ch/sh) หรือเสียงพ่นลม p/t/k กับ b/d/g', 'Âm đầu gần giống (z/c/s với zh/ch/sh) hoặc bật hơi p/t/k với b/d/g')),
            CounselOption(id: 'speed', label: t('Saat jadi kalimat panjang, bunyinya terasa menyatu', 'In full sentences, the words blur together', 'พอเป็นประโยคยาว เสียงเชื่อมกันจนจับไม่ทัน', 'Vào câu dài âm dính liền khó bắt kịp')),
          ],
        ),
      'hanzi_twins' => CounselClarify(
          topicId: topicId,
          title: t('Hanzi mirip & bentuk huruf', 'Similar Hanzi & visual memory', 'ตัวอักษรจีนที่คล้ายกัน', 'Chữ Hán gần giống & mặt chữ'),
          dataMirror: topLeech != null
              ? t(
                      'Yang masih sering salah: ${topLeech.hanzi} (${topLeech.pinyin})${twin == null ? '' : ', tertukar dengan $twin'}.',
                      'Still often missed: ${topLeech.hanzi} (${topLeech.pinyin})${twin == null ? '' : ', mixed up with $twin'}.',
                      'คำที่ยังผิดบ่อย: ${topLeech.hanzi} (${topLeech.pinyin})${twin == null ? '' : ' สับสนกับ $twin'}',
                      'Từ vẫn hay sai: ${topLeech.hanzi} (${topLeech.pinyin})${twin == null ? '' : ', nhầm với $twin'}.',
                    ) +
                    (kin.isEmpty
                        ? ''
                        : ' ${t('Hurufnya juga ada di', 'The same character is in', 'ตัวเดียวกันอยู่ใน', 'Chữ này còn có trong')} ${kin.join(', ')}.')
              : t(
                  'Hanzi paling melekat kalau bentuk, arti, dan gerakan tangannya datang bersama.',
                  'Hanzi stick best when shape, meaning and the movement of the hand come together.',
                  'อักษรจีนจำได้ดีที่สุดเมื่อรูป ความหมาย และการเขียนมาพร้อมกัน',
                  'Chữ Hán nhớ lâu nhất khi mặt chữ, nghĩa và nét viết đi cùng nhau.',
                ),
          question: t('Apa yang paling sering terjadi?', 'What happens most often?', 'เกิดอะไรขึ้นบ่อยที่สุด?', 'Chuyện gì hay xảy ra nhất?'),
          options: [
            CounselOption(id: 'twins', label: t('Dua huruf bentuknya hampir sama sehingga salah pilih', 'Two characters look nearly identical', 'อักษรสองตัวหน้าตาคล้ายกันจนเลือกผิด', 'Hai chữ trông quá giống nên hay chọn nhầm')),
            CounselOption(id: 'stroke', label: t('Kenal sekilas, tapi lupa detail guratan intinya', 'Recognize vaguely, but forget inner details', 'คุ้นตาคร่าวๆ แต่ลืมรายละเอียดข้างใน', 'Nhìn quen thoáng qua nhưng quên chi tiết nét')),
            CounselOption(id: 'nopinyin', label: t('Begitu pinyin disembunyikan, langsung ragu membaca', 'Once pinyin disappears, reading feels shaky', 'พอปิดพินอินแล้วเริ่มไม่มั่นใจในการอ่าน', 'Ẩn phiên âm đi là lập tức thấy chới với')),
          ],
        ),
      'grammar_flow' => CounselClarify(
          topicId: topicId,
          title: t('Pola kalimat & tata bahasa', 'Grammar & sentence flow', 'ไวยากรณ์และโครงสร้างประโยค', 'Ngữ pháp & cách ghép câu'),
          dataMirror: [
            if (gram != null)
              t(
            'Tata bahasamu sekarang $gram%.',
            'Your grammar is at $gram% now.',
            'ไวยากรณ์ของคุณตอนนี้อยู่ที่ $gram%',
            'Ngữ pháp của bạn hiện ở mức $gram%.',
          ),
            t(
            'Salahnya paling sering karena urutan kata bahasa Indonesia terbawa.',
            'Most slips come from carrying English word order over.',
            'ที่ผิดบ่อยที่สุดมาจากการนำลำดับคำภาษาไทยมาใช้',
            'Lỗi thường gặp nhất là mang trật tự từ tiếng Việt sang.',
          ),
          ].join(' '),
          question: t('Di mana kamu paling sering berhenti?', 'Where do you stop most often?', 'คุณมักจะติดตรงไหน?', 'Bạn hay khựng lại ở đâu nhất?'),
          options: [
            CounselOption(
              id: 'order',
              label: t(
                'Urutan kata & jebakan bahasa Indonesia (mis. 不 vs 没 atau penjelas terbalik)',
                'Word order & English habits (e.g. putting 是 before adjectives or time at the end)',
                'ลำดับคำและนิสัยภาษาไทย (เช่น การวางคำขยายสลับหน้า-หลัง หรือเวลาไว้ท้าย)',
                'Trật tự từ & thói quen tiếng Việt (như đặt tính từ sau danh từ hay thời gian cuối câu)',
              ),
            ),
            CounselOption(id: 'particles', label: t('Bingung kapan pakai partikel seperti 了, 着, 过, atau 把', 'Unsure when to use particles like 了, 着, 过, or 把', 'ไม่แน่ใจว่าเมื่อไรควรใช้ 了, 着, 过 หรือ 把', 'Lúng túng khi nào dùng 了, 着, 过 hay 把')),
            CounselOption(id: 'collocation', label: t('Bingung kata penggolong (个/本/张/条) & pasangan kata kerja (开/打/做)', 'Unsure about measure words (个/本/张/条) & verb pairings (开/打/做)', 'สับสนลักษณนาม (个/本/张/条) และคำกริยาที่จับคู่กัน (开/打/做)', 'Nhầm lượng từ (个/本/张/条) và cụm động từ cố định (开/打/做)')),
          ],
        ),
      'speak_block' => CounselClarify(
          topicId: topicId,
          title: t('Paham baca, kaku saat bicara', 'Reading ok, speaking blocked', 'อ่านได้แต่พูดติดขัด', 'Hiểu khi đọc, ngại khi nói'),
          dataMirror: t(
            'Membaca memang lebih dulu lancar daripada bicara. Mulut perlu latihannya sendiri.',
            'Reading always comes before speaking. The mouth needs practice of its own.',
            'การอ่านคล่องก่อนการพูดเสมอ ปากต้องฝึกของมันเอง',
            'Đọc luôn trôi chảy trước nói. Miệng cần được luyện riêng.',
          ),
          question: t('Apa yang paling sering menahanmu?', 'What holds you back most?', 'อะไรรั้งคุณไว้บ่อยที่สุด?', 'Điều gì hay giữ bạn lại nhất?'),
          options: [
            CounselOption(id: 'afraid', label: t('Takut nadanya salah jadi malah ragu bersuara', 'Afraid of wrong tones so I hesitate to speak', 'กลัวออกเสียงวรรณยุกต์ผิดเลยไม่กล้าพูด', 'Sợ sai thanh điệu nên ngại mở miệng')),
            CounselOption(id: 'pinyin_crutch', label: t('Kalau tanpa pinyin di layar, susah mengingat cara bacanya', 'Hard to recall pronunciation without pinyin on screen', 'ถ้าไม่มีพินอินขึ้นหน้าจอจะนึกเสียงไม่ออก', 'Thiếu phiên âm trên màn hình là khó bật âm')),
            CounselOption(id: 'spontaneous', label: t('Bingung merespons spontan saat percakapan nyata', 'Freeze when answering spontaneously in conversation', 'นึกคำตอบไม่ทันเวลาต้องโต้ตอบจริง', 'Bí khi phải phản hồi tự nhiên trong hội thoại')),
          ],
        ),
      _ => CounselClarify(
          topicId: 'culture_bct',
          title: t(
            snap.bct ? 'Komunikasi kerja & budaya BCT' : 'Nuansa sopan santun & budaya',
            snap.bct ? 'Workplace BCT & cultural nuance' : 'Politeness & Chinese cultural nuance',
            snap.bct ? 'มารยาทการทำงานและ BCT' : 'มารยาทภาษาและวัฒนธรรมจีน',
            snap.bct ? 'Giao tiếp công sở BCT & văn hóa' : 'Sắc thái lịch sự & văn hóa',
          ),
          dataMirror: snap.bct
              ? t(
                  'Di tempat kerja, bagian terlemahmu ${weak.label} (${weak.score}%). Bicara halus dan menjaga muka orang lain sangat dihargai.',
                  'At work, your weakest part is ${weak.label} (${weak.score}%). Speaking gently and saving face count for a lot.',
                  'ในที่ทำงาน ส่วนที่อ่อนที่สุดคือ${weak.label} (${weak.score}%) การพูดนุ่มนวลและรักษาหน้าผู้อื่นสำคัญมาก',
                  'Ở nơi làm việc, phần yếu nhất của bạn là ${weak.label} (${weak.score}%). Nói khéo và giữ thể diện cho nhau rất được coi trọng.',
                )
              : t(
                  'Kalimat yang benar tata bahasanya bisa terdengar kaku kalau terlalu langsung. Satu kata pelunak sudah menolong.',
                  'A sentence can be correct and still sound blunt. One softening word helps.',
                  'ประโยคที่ถูกไวยากรณ์ก็ยังฟังดูแข็งได้ถ้าตรงเกินไป คำที่ทำให้นุ่มลงคำเดียวก็ช่วยได้',
                  'Câu đúng ngữ pháp vẫn có thể nghe cứng nếu quá thẳng. Một từ làm mềm là đủ giúp.',
                ),
          question: t('Mana yang mau kamu kuasai dulu?', 'Which would you like to master first?', 'อยากเก่งเรื่องไหนก่อน?', 'Bạn muốn giỏi phần nào trước?'),
          options: [
            CounselOption(id: 'refuse', label: t('Menolak, mengoreksi, atau minta tolong dengan sopan', 'Declining, correcting, or asking politely', 'ปฏิเสธ ทักท้วง หรือขอความช่วยเหลืออย่างสุภาพ', 'Từ chối, góp ý hoặc nhờ vả khéo léo')),
            CounselOption(id: 'workplace', label: t('Situasi kantor: rapat, negosiasi, tenggat & klien', 'Office talk: meetings, clients, deadlines', 'สถานการณ์งาน: ประชุม ลูกค้า กำหนดส่งงาน', 'Công sở: họp hành, khách hàng, thương lượng')),
            CounselOption(id: 'register', label: t('Membedakan gaya bicara ke teman vs orang yang lebih tua/atasan', 'Casual with friends vs respectful with elders/seniors', 'แยกระดับภาษาคุยกับเพื่อน vs ผู้ใหญ่/หัวหน้า', 'Phân biệt cách nói thân mật với trang trọng')),
          ],
        ),
    };
  }

  // ---- Step 3: 3-Layer Evidence-Based Prescription + 3-Day Pact ----
  static CounselPrescription prescribe(App a, LaoshiSnapshot snap, String topicId, String optionId) {
    final l = a.lang;
    final cc = CounselCopy(l);
    final bct = snap.bct;
    String t(String id, String en, String th, String vi) => switch (l) {
          'en' => en,
          'th' => th,
          'vi' => vi,
          _ => id,
        };

    CounselPrescription build({
      required String empathy,
      required String diagnosis,
      required String tip,
      required CounselPactKind pactKind,
      required String actionLabel,
      required LaoshiAction action,
      String? payload,
      List<Word> words = const [],
    }) => CounselPrescription(
      topicId: topicId,
      optionId: optionId,
      empathy: empathy,
      diagnosis: diagnosis,
      langCultureTip: tip,
      pactKind: pactKind,
      pactTitle: cc.pactName(pactKind),
      pactEffect: cc.pactEffect(pactKind),
      actionLabel: actionLabel,
      action: action,
      payload: payload,
      targetWords: words,
    );

    final talkBct = t('Bicara BCT', 'Speak BCT', 'พูด BCT', 'Nói BCT');
    final talkDaily = t('Percakapan harian', 'Daily talk', 'บทสนทนาประจำวัน', 'Hội thoại hằng ngày');
    final repeat = a.t.hubShadow;

    switch (topicId) {
      case 'overwhelmed':
        return build(
          empathy: optionId == 'fear'
              ? t(
                  'Takut melihat jawaban merah itu wajar. Kartu yang salah bukan kegagalan. Justru di situ katanya jadi lebih melekat.',
                  'Dreading red answers is normal. A missed card is not a failure. That is where the word starts to stick.',
                  'กลัวตอบผิดเป็นเรื่องธรรมดา การ์ดที่ผิดไม่ใช่ความล้มเหลว ตรงนั้นแหละที่คำจะจำได้แน่นขึ้น',
                  'Ngại thấy câu sai là chuyện thường. Thẻ sai không phải thất bại. Chính lúc đó từ mới bám chắc hơn.',
                )
              : t(
                  'Tumpukan yang tinggi membuat siapa pun ingin menghindar. Itu bukan malas. Kita kecilkan dulu.',
                  'A tall pile makes anyone want to look away. That is not laziness. Let us make it smaller first.',
                  'กองที่สูงทำให้ใครก็อยากเลี่ยง ไม่ใช่ความขี้เกียจ เรามาทำให้เล็กลงก่อน',
                  'Chồng thẻ cao thì ai cũng muốn né. Đó không phải lười. Mình làm nó nhỏ lại trước đã.',
                ),
          diagnosis: t(
            'Selama tiga hari tidak ada kata baru. Cukup 5 sampai 10 kartu sekali duduk. Sedikit tapi tenang lebih melekat daripada banyak tapi tegang.',
            'No new words for three days. 5 to 10 cards in one sitting is enough. A few done calmly stick better than many done in a rush.',
            'สามวันนี้ไม่มีคำใหม่ ครั้งละ 5 ถึง 10 การ์ดก็พอ ทำน้อยแต่ใจเย็นจำได้ดีกว่าทำมากแบบเร่งรีบ',
            'Ba ngày này không có từ mới. Mỗi lần 5 đến 10 thẻ là đủ. Ít mà thong thả thì nhớ lâu hơn nhiều mà vội.',
          ),
          tip: t(
            'Orang Tionghoa bilang 细水长流 (xì shuǐ cháng liú): air yang mengalir sedikit-sedikit justru mengalir lama.',
            'There is a Chinese saying, 细水长流 (xì shuǐ cháng liú): a small stream keeps flowing for a long time.',
            'คนจีนมีคำว่า 细水长流 (xì shuǐ cháng liú): น้ำสายเล็กไหลได้ยาวนาน',
            'Người Hoa có câu 细水长流 (xì shuǐ cháng liú): dòng nước nhỏ thì chảy được lâu.',
          ),
          pactKind: CounselPactKind.recovery,
          actionLabel: bct ? t('Ulang 6 kartu BCT', 'Review 6 BCT cards', 'ทวน 6 คำ BCT', 'Ôn 6 thẻ BCT') : t('Ulang 8 kartu', 'Review 8 cards', 'ทวน 8 คำ', 'Ôn 8 thẻ'),
          action: bct ? LaoshiAction.bctReview : LaoshiAction.preempt,
        );

      case 'burnout':
        final bored = optionId == 'bored';
        // (the hour only when it has been measured)
        final at = snap.peakHour == null ? null : '${snap.peakHour!.toString().padLeft(2, '0')}:00';
        return build(
          empathy: bored
              ? t(
                  'Bosan bukan berarti kamu tidak suka lagi. Kamu cuma butuh ganti suasana: mendengar atau bicara sebentar.',
                  'Being bored does not mean you no longer like it. You just need a change: a little listening or speaking.',
                  'เบื่อไม่ได้แปลว่าไม่ชอบแล้ว แค่ต้องเปลี่ยนบรรยากาศ ลองฟังหรือพูดสักครู่',
                  'Chán không có nghĩa là hết thích. Bạn chỉ cần đổi không khí: nghe hoặc nói một chút.',
                )
              : t(
                  'Kalau badan lelah, semangat cepat habis. Tidak perlu sempurna tiap hari. Sedikit saja supaya tidak putus.',
                  'When you are tired, willpower runs out fast. It need not be perfect every day. A little keeps it going.',
                  'เวลาเหนื่อย แรงใจหมดเร็ว ไม่ต้องสมบูรณ์แบบทุกวัน แค่นิดเดียวก็ไม่ขาดตอน',
                  'Khi mệt, ý chí cạn rất nhanh. Không cần ngày nào cũng hoàn hảo. Một chút thôi là đủ để không đứt.',
                ),
          diagnosis: t(
            'Tempelkan 3 menit belajar pada kebiasaan yang sudah ada${at == null ? '' : ' di sekitar pukul $at'}. Misalnya, selesai minum teh, buka satu latihan singkat. Itu jauh lebih ringan daripada menunggu sempat.',
            'Hang 3 minutes of study on a habit you already have${at == null ? '' : ' around $at'}. After your tea, for example, one short round. That is much lighter than waiting for a free moment.',
            'ผูกการเรียน 3 นาทีไว้กับสิ่งที่ทำอยู่แล้ว${at == null ? '' : ' ช่วงราว $at น.'} เช่น ดื่มชาเสร็จแล้วฝึกสั้นๆ หนึ่งรอบ ง่ายกว่ารอให้ว่างมาก',
            'Gắn 3 phút học vào một thói quen sẵn có${at == null ? '' : ' vào khoảng $at'}. Chẳng hạn uống trà xong thì học một lượt ngắn. Nhẹ hơn nhiều so với chờ lúc rảnh.',
          ),
          tip: t(
            'Kartu, lalu mendengar, lalu mengucap satu kalimat. Ganti-ganti seperti itu membuatmu lebih tahan lama.',
            'Cards, then listening, then saying one line. Switching like this keeps you going longer.',
            'การ์ด แล้วฟัง แล้วพูดหนึ่งประโยค สลับแบบนี้ทำให้เรียนได้นานขึ้น',
            'Thẻ, rồi nghe, rồi nói một câu. Đổi như vậy giúp bạn học được lâu hơn.',
          ),
          pactKind: bored ? CounselPactKind.speakCulture : CounselPactKind.steadyAnchor,
          actionLabel: bored
              ? (bct ? talkBct : repeat)
              : (bct ? t('BCT 3 menit', 'BCT, 3 minutes', 'BCT 3 นาที', 'BCT 3 phút') : t('Latihan 3 menit', '3 minutes now', 'ฝึก 3 นาที', 'Học 3 phút')),
          action: bored ? (bct ? LaoshiAction.bctTalk : LaoshiAction.shadowHsk) : (bct ? LaoshiAction.bctReview : LaoshiAction.quick),
        );

      case 'stagnant':
        final missed = [for (final item in snap.leeches) if (!item.isStarter && item.word != null) item.word!];
        return build(
          empathy: t(
            'Skor naik turun itu wajar. Di saat seperti ini kelihatan kata mana yang benar-benar kamu ingat dan mana yang baru sekadar kenal.',
            'Scores go up and down. Times like this show which words you really know and which only look familiar.',
            'คะแนนขึ้นลงเป็นเรื่องปกติ ช่วงแบบนี้จะเห็นว่าคำไหนจำได้จริง คำไหนแค่คุ้นตา',
            'Điểm lên xuống là chuyện thường. Lúc này mới thấy từ nào bạn nhớ thật và từ nào chỉ quen mặt.',
          ),
          diagnosis: t(
            'Jangan tambah kata baru dulu. Beri jeda satu detik sebelum menjawab, dan bereskan tiga atau empat kata yang terus salah.',
            'No new words for now. Wait one second before you answer, and sort out the three or four words you keep missing.',
            'อย่าเพิ่งเพิ่มคำใหม่ รอหนึ่งวินาทีก่อนตอบ แล้วจัดการสามสี่คำที่ผิดซ้ำๆ',
            'Khoan thêm từ mới. Chờ một giây trước khi trả lời, và xử lý ba bốn từ cứ sai mãi.',
          ),
          tip: t(
            'Kata yang agak susah diingat justru paling melekat sesudahnya. Membaca ulang daftar terasa mudah, tapi cepat hilang.',
            'A word you have to dig for stays longest afterwards. Reading a list again feels easy but fades fast.',
            'คำที่ต้องนึกนานหน่อยจะจำได้นานที่สุด การอ่านรายการซ้ำรู้สึกง่ายแต่ลืมเร็ว',
            'Từ phải cố nhớ mới ra lại bám lâu nhất. Đọc lại danh sách thì dễ, nhưng mau quên.',
          ),
          pactKind: CounselPactKind.hanziWrite,
          actionLabel: bct
              ? t('Ulang kata BCT', 'Review BCT words', 'ทวนคำ BCT', 'Ôn từ BCT')
              : t('Latih yang sering salah', 'Practise what I miss', 'ฝึกคำที่ผิดบ่อย', 'Luyện từ hay sai'),
          action: bct ? LaoshiAction.bctReview : (missed.isNotEmpty ? LaoshiAction.leechDrill : LaoshiAction.quick),
          words: missed,
        );

      case 'exam_anxiety':
        return build(
          empathy: t(
            'Tegang sebelum ujian berarti kamu peduli. Itu tenaga yang bagus, asal tidak jadi panik.',
            'Nerves before an exam mean you care. That is good energy, as long as it does not turn into panic.',
            'ตื่นเต้นก่อนสอบแปลว่าคุณใส่ใจ เป็นพลังที่ดีถ้าไม่กลายเป็นตื่นตระหนก',
            'Hồi hộp trước kỳ thi nghĩa là bạn quan tâm. Đó là năng lượng tốt, miễn đừng thành hoảng.',
          ),
          diagnosis: t(
            'Satu simulasi dengan waktu dulu, supaya kamu terbiasa tenang. Sesudah itu perbaiki satu bagian yang paling lemah. Tidak perlu mengulang semua bab.',
            'First one timed paper, so you get used to staying calm. Then work on your weakest part. No need to go over every chapter.',
            'เริ่มจากข้อสอบจับเวลาหนึ่งชุดให้ชิน แล้วฝึกส่วนที่อ่อนที่สุด ไม่ต้องทวนทุกบท',
            'Trước hết làm một đề bấm giờ để quen giữ bình tĩnh. Sau đó sửa phần yếu nhất. Không cần ôn lại mọi bài.',
          ),
          tip: t(
            'Baca pertanyaannya dulu, baru teks atau audionya. Jawabannya sering ada sesudah 但是 (tetapi) atau 所以 (jadi).',
            'Read the question first, then the text or the recording. The answer often follows 但是 (but) or 所以 (so).',
            'อ่านคำถามก่อน แล้วค่อยอ่านหรือฟัง คำตอบมักอยู่หลัง 但是 (แต่) หรือ 所以 (ดังนั้น)',
            'Đọc câu hỏi trước, rồi mới đọc bài hay nghe. Câu trả lời thường nằm sau 但是 (nhưng) hoặc 所以 (nên).',
          ),
          pactKind: CounselPactKind.examSprint,
          actionLabel: bct ? t('Simulasi BCT', 'BCT practice paper', 'ข้อสอบจำลอง BCT', 'Thi thử BCT') : t('Simulasi HSK', 'HSK practice paper', 'ข้อสอบจำลอง HSK', 'Thi thử HSK'),
          action: bct ? LaoshiAction.bctMock : LaoshiAction.exam,
          payload: bct ? a.bctBook : null,
        );

      case 'comeback':
        return build(
          empathy: t(
            'Selamat datang kembali. Berhenti sebentar tidak apa-apa. Yang sampai jauh adalah yang mau kembali.',
            'Welcome back. Stopping for a while is fine. The ones who get far are the ones who come back.',
            'ยินดีต้อนรับกลับมา หยุดพักบ้างไม่เป็นไร คนที่ไปได้ไกลคือคนที่กลับมา',
            'Chào mừng bạn quay lại. Nghỉ một thời gian không sao cả. Người đi xa là người chịu quay lại.',
          ),
          diagnosis: t(
            'Jangan kejar semua hari ini. Mulai dari lima kartu yang akrab. Dua tiga hari lagi jadwalmu rapi sendiri.',
            'Do not chase it all today. Start with five cards you know. In two or three days your reviews settle again.',
            'อย่าไล่ทำทั้งหมดวันนี้ เริ่มจากห้าคำที่คุ้น อีกสองสามวันตารางจะลงตัวเอง',
            'Đừng đuổi theo tất cả hôm nay. Bắt đầu từ năm thẻ quen. Hai ba ngày nữa lịch ôn sẽ ổn lại.',
          ),
          tip: t(
            'Mengingat lagi jauh lebih cepat daripada belajar dari nol. Sekali lihat, banyak kata bangun lagi.',
            'Remembering again is much faster than learning from zero. One look wakes many words.',
            'การนึกขึ้นได้อีกครั้งเร็วกว่าการเรียนใหม่มาก มองครั้งเดียวหลายคำก็กลับมา',
            'Nhớ lại nhanh hơn nhiều so với học từ đầu. Nhìn một lần là nhiều từ sống lại.',
          ),
          pactKind: CounselPactKind.recovery,
          actionLabel: bct ? t('5 kartu BCT dulu', '5 BCT cards first', '5 คำ BCT ก่อน', '5 thẻ BCT trước') : t('5 kartu akrab dulu', '5 easy cards first', '5 คำที่คุ้นก่อน', '5 thẻ quen trước'),
          action: bct ? LaoshiAction.bctReview : LaoshiAction.quick,
        );

      case 'tones_ear':
        final fast = optionId == 'speed';
        return build(
          empathy: t(
            'Bahasa Indonesia tidak memakai nada untuk membedakan arti. Wajar kalau awalnya nada Mandarin terdengar sama semua.',
            'English uses pitch for feeling, not for meaning. It is normal for the tones to sound alike at first.',
            'วรรณยุกต์ไทยมีห้าเสียง ของจีนมีสี่และขึ้นลงต่างกัน ช่วงแรกจึงเผลอเทียบผิดได้ง่าย',
            'Tiếng Việt có sáu thanh, tiếng Trung có bốn và lên xuống khác nhau. Lúc đầu so nhầm là chuyện thường.',
          ),
          diagnosis: switch (optionId) {
            't23' => t(
                'Nada 3 turun rendah sekali, Nada 2 langsung naik. Dua Nada 3 berurutan: yang pertama jadi Nada 2 (你好 ní hǎo). 不 di depan Nada 4 jadi bú (不是 bú shì). 一 jadi yí di depan Nada 4 (一个 yí gè) dan yì di depan nada lain (一天 yì tiān).',
                'Tone 3 goes very low, Tone 2 rises at once. Two Tone 3s in a row: the first becomes Tone 2 (你好 ní hǎo). 不 before Tone 4 becomes bú (不是 bú shì). 一 becomes yí before Tone 4 (一个 yí gè) and yì before the others (一天 yì tiān).',
                'เสียง 3 กดต่ำมาก เสียง 2 ไต่ขึ้นทันที เสียง 3 สองตัวติดกัน ตัวแรกเป็นเสียง 2 (你好 ní hǎo) 不 หน้าเสียง 4 อ่าน bú (不是 bú shì) 一 หน้าเสียง 4 อ่าน yí (一个 yí gè) หน้าเสียงอื่นอ่าน yì (一天 yì tiān)',
                'Thanh 3 xuống rất thấp, thanh 2 lên ngay. Hai thanh 3 liền nhau: chữ đầu thành thanh 2 (你好 ní hǎo). 不 trước thanh 4 đọc bú (不是 bú shì). 一 trước thanh 4 đọc yí (一个 yí gè), trước các thanh khác đọc yì (一天 yì tiān).',
              ),
            'initials' => t(
                'Taruh telapak tangan di depan mulut. Pada p, t, k, ch, q angin terasa; pada b, d, g, zh, j hampir tidak. Untuk z, c, s lidah datar di belakang gigi. Untuk zh, ch, sh ujung lidah melengkung ke atas.',
                'Hold your palm in front of your mouth. With p, t, k, ch, q you feel air; with b, d, g, zh, j almost none. For z, c, s the tongue lies flat behind the teeth. For zh, ch, sh its tip curls up.',
                'ยกฝ่ามือไว้หน้าปาก ออกเสียง p, t, k, ch, q จะรู้สึกลม ส่วน b, d, g, zh, j แทบไม่มี เสียง z, c, s วางลิ้นราบหลังฟัน เสียง zh, ch, sh ม้วนปลายลิ้นขึ้น',
                'Đặt lòng bàn tay trước miệng. Với p, t, k, ch, q sẽ thấy hơi; với b, d, g, zh, j hầu như không. Âm z, c, s để lưỡi phẳng sau răng. Âm zh, ch, sh cong đầu lưỡi lên.',
              ),
            _ => t(
                'Dengar sekali untuk menangkap maksudnya. Lalu tirukan iramanya. Lalu katakan lagi satu kalimat pendek dengan kata-katamu.',
                'Listen once for the meaning. Then copy the melody. Then say one short sentence in your own words.',
                'ฟังครั้งแรกเพื่อจับใจความ แล้วพูดตามทำนอง จากนั้นพูดหนึ่งประโยคสั้นๆ ด้วยคำของคุณเอง',
                'Nghe một lần để hiểu ý. Rồi nhại theo giai điệu. Sau đó nói lại một câu ngắn bằng lời của bạn.',
              ),
          },
          tip: t(
            'Dalam ucapan sehari-hari, Nada 3 di depan nada lain tidak naik lagi. Cukup rendah saja.',
            'In everyday speech, Tone 3 before another tone does not rise again. It just stays low.',
            'ในการพูดจริง เสียง 3 หน้าเสียงอื่นไม่ขึ้นกลับ แค่ต่ำไว้ก็พอ',
            'Khi nói hằng ngày, thanh 3 trước thanh khác không lên lại. Chỉ cần giữ thấp.',
          ),
          pactKind: CounselPactKind.toneEar,
          actionLabel: fast || bct ? repeat : t('Latih telinga', 'Train my ears', 'ฝึกหู', 'Luyện tai'),
          action: bct ? LaoshiAction.shadowBct : (fast ? LaoshiAction.shadowHsk : LaoshiAction.ear),
        );

      case 'hanzi_twins':
        final x = snap.leeches.firstOrNull;
        final kin = x?.morphemeAnchor == null ? const <String>[] : [for (final s in x!.morphemeSiblings) '${s.hanzi} (${s.meaning})'];
        final family = kin.isEmpty
            ? ''
            : ' ${t('Lalu lihat keluarganya', 'Then look at its family', 'แล้วดูกลุ่มคำของมัน', 'Rồi xem họ từ của nó')}: ${kin.join(', ')}.';
        return build(
          empathy: t(
            'Hanzi tidak bisa dihafal seperti huruf Latin. Tertukar karena mirip itu tanda kamu mulai membaca bentuknya, bukan pinyinnya.',
            'Hanzi cannot be learned like letters. Mixing up look-alikes means you have begun to read the shapes, not the pinyin.',
            'อักษรจีนจำแบบตัวอักษรไม่ได้ สับสนตัวที่คล้ายกันแปลว่าคุณเริ่มอ่านรูปอักษรแล้ว ไม่ใช่พินอิน',
            'Chữ Hán không học như chữ cái được. Nhầm chữ giống nhau nghĩa là bạn bắt đầu đọc mặt chữ, không phải phiên âm.',
          ),
          diagnosis: x != null
              ? t(
                      'Ambil ${x.hanzi} (${x.pinyin}). Tulis satu dua kali di kotak 田字格 sambil melihat bagian yang memberi arti.',
                      'Take ${x.hanzi} (${x.pinyin}). Write it once or twice in the 田字格 grid and notice the part that gives its meaning.',
                      'ลองคำว่า ${x.hanzi} (${x.pinyin}) เขียนหนึ่งสองรอบในช่อง 田字格 และสังเกตส่วนที่บอกความหมาย',
                      'Lấy ${x.hanzi} (${x.pinyin}). Viết một hai lần trong ô 田字格 và để ý phần gợi nghĩa.',
                    ) +
                    family
              : t(
                  'Pecah hurufnya: satu bagian memberi arti, satu bagian memberi bunyi. Lihat juga kata yang memakai huruf yang sama (电脑, 电话, 电影), lalu tulis sekali di kotak 田字格.',
                  'Split the character: one part gives the meaning, one part the sound. Look at words that share it (电脑, 电话, 电影), then write it once in the 田字格 grid.',
                  'แยกตัวอักษร: ส่วนหนึ่งบอกความหมาย อีกส่วนบอกเสียง ดูคำที่ใช้ตัวเดียวกัน (电脑, 电话, 电影) แล้วเขียนหนึ่งรอบในช่อง 田字格',
                  'Tách chữ ra: một phần gợi nghĩa, một phần gợi âm. Xem các từ dùng chung chữ đó (电脑, 电话, 电影), rồi viết một lần trong ô 田字格.',
                ),
          tip: t(
            'Kebanyakan hanzi punya bagian yang memberi petunjuk: 氵 air, 讠 bicara, 亻 orang, 心 hati. Keluarga hurufnya ada di "Kata yang sering salah".',
            'Most hanzi have a part that gives a hint: 氵 water, 讠 speech, 亻 person, 心 heart. Their families are under "Words you often miss".',
            'อักษรจีนส่วนใหญ่มีส่วนที่ใบ้ความหมาย: 氵 น้ำ, 讠 คำพูด, 亻 คน, 心 ใจ ดูกลุ่มคำได้ใน "คำที่ผิดบ่อย"',
            'Phần lớn chữ Hán có một phần gợi ý: 氵 nước, 讠 lời nói, 亻 người, 心 tim. Họ từ của chúng ở mục "Từ hay sai".',
          ),
          pactKind: CounselPactKind.hanziWrite,
          actionLabel: t('Latihan menulis', 'Write it', 'ฝึกเขียน', 'Luyện viết'),
          action: LaoshiAction.writeSheet,
        );

      case 'grammar_flow':
        return build(
          empathy: t(
            'Tahu artinya satu-satu tapi bingung merangkainya itu wajar. Urutan kata Mandarin memang lain dari bahasa Indonesia.',
            'Knowing each word but not how to join them is normal. Chinese word order really is different from English.',
            'รู้ความหมายทีละคำแต่เรียงไม่ถูกเป็นเรื่องปกติ ลำดับคำจีนต่างจากไทยจริงๆ',
            'Biết từng từ mà không ghép được là chuyện thường. Trật tự từ tiếng Trung khác tiếng Việt thật.',
          ),
          diagnosis: switch (optionId) {
            'particles' => t(
                '了: sudah terjadi atau berubah. 着: keadaan yang masih berlangsung. 过: pernah. 把: bendanya diapakan (把书放好, taruh bukunya rapi). Latih masing-masing dengan tiga kalimat pendek.',
                '了: it happened or changed. 着: a state that goes on. 过: done before. 把: what is done to the thing (把书放好, put the book away). Practise each with three short sentences.',
                '了: เกิดขึ้นแล้วหรือเปลี่ยนไป 着: สภาพที่ยังคงอยู่ 过: เคยทำ 把: ทำอะไรกับสิ่งนั้น (把书放好 วางหนังสือให้เรียบร้อย) ฝึกคำละสามประโยคสั้นๆ',
                '了: đã xảy ra hoặc đã đổi. 着: trạng thái đang kéo dài. 过: đã từng. 把: làm gì với vật đó (把书放好, cất sách cho gọn). Luyện mỗi từ với ba câu ngắn.',
              ),
            'collocation' => t(
                'Hafalkan kata penggolong dari bentuk bendanya: 张 benda datar (kertas, meja, tiket), 条 benda panjang (jalan, sungai, ikan), 本 buku. Hafalkan kata kerja bersama bendanya: 打电话 (menelepon), 开会 (rapat), 做饭 (memasak).',
                'Learn measure words by shape: 张 flat things (paper, table, ticket), 条 long things (road, river, fish), 本 books. Learn verbs together with their object: 打电话 (make a call), 开会 (hold a meeting), 做饭 (cook).',
                'จำลักษณนามจากรูปร่าง: 张 ของแบน (กระดาษ โต๊ะ ตั๋ว), 条 ของยาว (ถนน แม่น้ำ ปลา), 本 หนังสือ จำคำกริยาพร้อมกรรม: 打电话 (โทรศัพท์), 开会 (ประชุม), 做饭 (ทำอาหาร)',
                'Nhớ lượng từ theo hình dáng: 张 vật phẳng (giấy, bàn, vé), 条 vật dài (đường, sông, cá), 本 sách. Nhớ động từ cùng tân ngữ: 打电话 (gọi điện), 开会 (họp), 做饭 (nấu ăn).',
              ),
            _ => t(
                'Keterangan selalu di depan bendanya: 我的好朋友 (teman baikku). 不 untuk pilihan dan kebiasaan (我不去, aku tidak mau pergi), 没 untuk yang belum terjadi (我没去, aku belum pergi). Urutannya: siapa, kapan, di mana, lalu berbuat apa.',
                'No 是 before an adjective: 我很高 (I am tall). Time and place come before the verb: 我明天在北京开会 (tomorrow I have a meeting in Beijing). Between a number and a thing stands a measure word: 一本书 (a book).',
                'คำขยายอยู่หน้าคำนามเสมอ: 好朋友 (เพื่อนที่ดี) เวลาและสถานที่อยู่หน้าคำกริยา: 我明天在公司开会 (พรุ่งนี้ฉันประชุมที่บริษัท) 不 คือไม่ทำ 没 คือยังไม่ได้ทำ',
                'Phần bổ nghĩa luôn đứng trước danh từ: 新书 (sách mới). Thời gian và địa điểm đứng trước động từ: 我明天在公司开会 (mai tôi họp ở công ty). 不 là không (thói quen, ý muốn), 没 là chưa xảy ra.',
              ),
          },
          tip: t(
            'Kalimat Mandarin selalu berjalan dari yang besar ke yang kecil: tahun, bulan, hari; negara, kota, jalan; waktu dan tempat dulu, baru tindakannya.',
            'Chinese sentences always go from big to small: year, month, day; country, city, street; time and place first, then the action.',
            'ประโยคจีนเรียงจากใหญ่ไปเล็กเสมอ: ปี เดือน วัน; ประเทศ เมือง ถนน; เวลาและสถานที่มาก่อน แล้วค่อยเป็นการกระทำ',
            'Câu tiếng Trung luôn đi từ lớn đến nhỏ: năm, tháng, ngày; quốc gia, thành phố, đường; thời gian và địa điểm trước, rồi mới đến hành động.',
          ),
          pactKind: CounselPactKind.grammar,
          actionLabel: t('Buka tata bahasa', 'Open the grammar', 'เปิดไวยากรณ์', 'Mở ngữ pháp'),
          action: LaoshiAction.grammar,
        );

      case 'speak_block':
        final live = optionId == 'spontaneous';
        return build(
          empathy: t(
            'Takut salah nada itu penghalang paling umum. Padahal lidah baru lentur sesudah berani bersuara, pelan-pelan saja.',
            'Fear of wrong tones stops most people. But the tongue only loosens once you speak out, slowly.',
            'กลัวออกเสียงผิดเป็นอุปสรรคที่พบบ่อยที่สุด แต่ลิ้นจะคล่องก็ต่อเมื่อกล้าออกเสียง ช้าๆ ก็ได้',
            'Sợ sai thanh điệu là rào cản phổ biến nhất. Nhưng lưỡi chỉ mềm khi bạn dám nói ra, chậm thôi cũng được.',
          ),
          diagnosis: live
              ? t(
                  'Dengar dulu maksudnya. Pinjam satu kalimat balasan yang sudah kamu hafal. Lalu ganti satu kata saja supaya cocok untukmu.',
                  'Listen for what they mean. Borrow one reply you know by heart. Then change just one word to make it yours.',
                  'ฟังให้รู้ว่าเขาหมายถึงอะไร ยืมประโยคตอบที่จำได้ แล้วเปลี่ยนแค่คำเดียวให้เป็นของคุณ',
                  'Nghe xem họ muốn nói gì. Mượn một câu đáp bạn đã thuộc. Rồi đổi đúng một từ cho hợp với mình.',
                )
              : t(
                  'Lepas pinyin sedikit demi sedikit sambil menirukan kalimat utuh tepat di belakang suaranya. Ikuti dulu naik turunnya, rapikan bunyinya belakangan.',
                  'Let go of pinyin bit by bit while you repeat whole lines right behind the voice. Follow the melody first, tidy the sounds later.',
                  'ค่อยๆ เลิกพึ่งพินอิน พร้อมพูดตามทั้งประโยคทันทีหลังเสียง ตามทำนองก่อน แล้วค่อยเก็บเสียงทีหลัง',
                  'Bỏ phiên âm dần dần trong khi nhại cả câu ngay sau giọng đọc. Theo giai điệu trước, chỉnh âm sau.',
                ),
          tip: t(
            'Penutur asli maklum dengan logatmu. Yang mereka hargai adalah kamu berani bicara.',
            'Native speakers do not mind your accent. What they value is that you speak.',
            'เจ้าของภาษาไม่ถือสาสำเนียงของคุณ สิ่งที่เขาชื่นชมคือคุณกล้าพูด',
            'Người bản xứ không ngại giọng của bạn. Họ quý việc bạn dám nói.',
          ),
          pactKind: CounselPactKind.speakCulture,
          actionLabel: live ? (bct ? talkBct : talkDaily) : repeat,
          action: live ? (bct ? LaoshiAction.bctTalk : LaoshiAction.dailyTalk) : (bct ? LaoshiAction.shadowBct : LaoshiAction.shadowHsk),
        );

      default: // culture_bct
        final work = optionId == 'workplace' || bct;
        final weakTopic = snap.weakestBctTopic;
        final about = weakTopic == null ? '' : bctTopicName(weakTopic, l);
        return build(
          empathy: t(
            'Kalau kamu sudah memikirkan sopan santunnya, belajarmu sudah lebih dari sekadar menghafal kata.',
            'If you already think about politeness, you are past just learning words.',
            'ถ้าคุณเริ่มคิดเรื่องมารยาทแล้ว แปลว่าไปไกลกว่าการท่องคำ',
            'Nếu bạn đã nghĩ đến phép lịch sự, nghĩa là bạn đã vượt qua việc học thuộc từ.',
          ),
          diagnosis: optionId == 'refuse'
              ? t(
                  '不行 (tidak bisa) terdengar keras. Pakai 不太方便 (kurang bisa), 恐怕… (sepertinya…) atau 不好意思 (maaf, ya) dulu, baru alasannya.',
                  '不行 (no) sounds hard. Start with 不太方便 (it is a bit difficult), 恐怕… (I am afraid…) or 不好意思 (sorry), then give your reason.',
                  '不行 (ไม่ได้) ฟังดูแข็ง ใช้ 不太方便 (ไม่ค่อยสะดวก), 恐怕… (เกรงว่า…) หรือ 不好意思 (ขอโทษนะ) ก่อน แล้วค่อยบอกเหตุผล',
                  '不行 (không được) nghe khá gắt. Dùng 不太方便 (hơi bất tiện), 恐怕… (e rằng…) hoặc 不好意思 (ngại quá) trước, rồi mới nêu lý do.',
                )
              : work
              ? t(
                  'Di tempat kerja${about.isEmpty ? '' : ', apalagi soal $about'}, mulai dengan 辛苦了 (terima kasih sudah bekerja keras) atau 感谢您的支持 (terima kasih atas dukungannya). Sesudah itu baru permintaanmu.',
                  'At work${about.isEmpty ? '' : ', above all with $about'}, open with 辛苦了 (thank you for your hard work) or 感谢您的支持 (thank you for your support). Then make your request.',
                  'ในที่ทำงาน${about.isEmpty ? '' : ' โดยเฉพาะเรื่อง$about'} เริ่มด้วย 辛苦了 (ขอบคุณที่เหนื่อย) หรือ 感谢您的支持 (ขอบคุณสำหรับการสนับสนุน) แล้วค่อยขอสิ่งที่ต้องการ',
                  'Ở nơi làm việc${about.isEmpty ? '' : ', nhất là chuyện $about'}, mở đầu bằng 辛苦了 (bạn vất vả rồi) hoặc 感谢您的支持 (cảm ơn sự ủng hộ của anh chị). Sau đó mới nêu yêu cầu.',
                )
              : t(
                  'Pakai 您 (nín) untuk atasan, klien, dan orang yang lebih tua. Mulai pertanyaan dengan 请问 (qǐngwèn, permisi mau tanya).',
                  'Use 您 (nín) with your boss, clients and older people. Open a question with 请问 (qǐngwèn, may I ask).',
                  'ใช้ 您 (nín) กับหัวหน้า ลูกค้า และผู้ใหญ่ เริ่มคำถามด้วย 请问 (qǐngwèn ขอถามหน่อย)',
                  'Dùng 您 (nín) với sếp, khách hàng và người lớn tuổi. Mở câu hỏi bằng 请问 (qǐngwèn, xin hỏi).',
                ),
          tip: t(
            'Menjaga muka orang lain itu penting (面子 miànzi). "Kita bisa…" (我们可以…) lebih enak didengar daripada "kamu salah".',
            'Saving someone’s face matters (面子 miànzi). "We could…" (我们可以…) lands better than "you are wrong".',
            'การรักษาหน้าผู้อื่นสำคัญ (面子 miànzi) พูดว่า "เราอาจจะ…" (我们可以…) ดีกว่า "คุณผิด"',
            'Giữ thể diện cho người khác rất quan trọng (面子 miànzi). "Mình có thể…" (我们可以…) dễ nghe hơn "bạn sai rồi".',
          ),
          pactKind: CounselPactKind.speakCulture,
          actionLabel: work ? talkBct : talkDaily,
          action: work ? LaoshiAction.bctTalk : LaoshiAction.dailyTalk,
        );
    }
  }
}
