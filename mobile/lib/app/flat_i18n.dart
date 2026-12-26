/// 4-language (id, en, th, vi) copy of the flat design (27 Dec 2026): the theme picker, Home's states, the ground's lines.
library;

import 'app.dart' show themeJade, themeTime;
import 'speaking_i18n.dart' show spkText;

class FlatCopy {
  final String lang;
  const FlatCopy(this.lang);
  String _t(String id, String en, String th, String vi) => spkText(lang, id, en, th, vi);

  // ---- the theme
  String get colour => _t('Warna', 'Colour', 'สี', 'Màu');
  String get red => _t('Merah', 'Red', 'แดง', 'Đỏ');
  String get jade => _t('Giok', 'Jade', 'หยก', 'Ngọc');
  String get time => _t('Waktu', 'Time', 'เวลา', 'Thời gian');
  String get auto => _t('Otomatis', 'Automatic', 'อัตโนมัติ', 'Tự động');
  String get light => _t('Terang', 'Light', 'สว่าง', 'Sáng');
  String get dark => _t('Gelap', 'Dark', 'มืด', 'Tối');
  String get black => _t('Pakai hitam saat gelap', 'Black when it is dark', 'ใช้สีดำเมื่อมืด', 'Dùng màu đen khi tối');
  String get autoD => _t(
    'Pagi, sore, dan malam berganti sendiri. Ikut gelap kalau HP-mu dalam mode gelap.',
    'Morning, evening and night change by themselves. Dark too when your phone is in dark mode.',
    'เช้า เย็น และกลางคืนเปลี่ยนเอง และมืดตามเมื่อมือถืออยู่ในโหมดมืด',
    'Sáng, chiều và tối tự thay đổi. Tối theo khi điện thoại ở chế độ tối.',
  );
  String get autoJadeD => _t(
    'Terang di siang hari, gelap di malam hari. Ikut gelap kalau HP-mu dalam mode gelap.',
    'Light by day, dark by night. Dark too when your phone is in dark mode.',
    'สว่างตอนกลางวัน มืดตอนกลางคืน และมืดตามเมื่อมือถืออยู่ในโหมดมืด',
    'Sáng ban ngày, tối ban đêm. Tối theo khi điện thoại ở chế độ tối.',
  );
  String themeName(String th) {
    final c = themeJade(th) ? jade : red;
    final t = switch (themeTime(th)) { 'light' => light, 'dark' => dark, _ => auto };
    return '$c, ${t.toLowerCase()}';
  }

  // ---- Home
  /// Josh, 26 Dec 2026: the bubble says who speaks, the name before the title
  String get imHuhu => 'I’m Huhu Laoshi';
  String get map => _t('Peta', 'Map', 'แผนที่', 'Bản đồ');
  String lessonOf(int n, int all) => _t('Pelajaran $n dari $all', 'Lesson $n of $all', 'บทเรียน $n จาก $all', 'Bài $n trên $all');
  String chapterOf(int n, int all) => _t('Bab $n dari $all', 'Chapter $n of $all', 'บทที่ $n จาก $all', 'Bài $n trên $all');
  String moduleOf(int n, int all) => _t('Modul $n dari $all', 'Module $n of $all', 'โมดูล $n จาก $all', 'Học phần $n trên $all');
  String get studied => _t('Sudah pernah belajar?', 'Studied before?', 'เคยเรียนแล้ว?', 'Đã từng học?');
  String get welcome => _t('Selamat datang!', 'Welcome!', 'ยินดีต้อนรับ!', 'Chào mừng bạn!');
  String get rest => _t('Istirahat dulu ya!', 'Take a rest!', 'พักก่อนนะ!', 'Nghỉ ngơi nhé!');
  String mins(int n) => _t('$n menit', '$n min', '$n นาที', '$n phút');
}
