/// The place a chapter's 景 picture shows, by name (UI/UX audit round 2, Dec 2026, Josh: "Ikut semua saran"). The step
/// used to name one of the 13 painting places of the Chapter Map (集市 "Pasar" over a shoe shop); it now names the
/// place the picture is drawn on: a block's own `place:` line, else the name of the scene's art template
/// (mobile/tool/artlib/places.py, passed on by make_lesson.py). The 13 painting places stay on the Chapter Map.
library;

/// art template → id, en, th, vi, zh (every hanzi is in the font subset: lesson_test)
const artPlaceNames = <String, Map<String, String>>{
  'classroom': {'id': 'Ruang kelas', 'en': 'Classroom', 'th': 'ห้องเรียน', 'vi': 'Lớp học', 'zh': '教室'},
  'restaurant': {'id': 'Restoran', 'en': 'Restaurant', 'th': 'ร้านอาหาร', 'vi': 'Nhà hàng', 'zh': '饭馆'},
  'cafe': {'id': 'Kafe', 'en': 'Café', 'th': 'ร้านกาแฟ', 'vi': 'Quán cà phê', 'zh': '咖啡馆'},
  'shop': {'id': 'Toko', 'en': 'Shop', 'th': 'ร้านค้า', 'vi': 'Cửa hàng', 'zh': '商店'},
  'clothes_shop': {'id': 'Toko baju', 'en': 'Clothes shop', 'th': 'ร้านเสื้อผ้า', 'vi': 'Cửa hàng quần áo', 'zh': '服装店'},
  'home': {'id': 'Rumah', 'en': 'Home', 'th': 'บ้าน', 'vi': 'Nhà', 'zh': '家'},
  'bedroom': {'id': 'Kamar tidur', 'en': 'Bedroom', 'th': 'ห้องนอน', 'vi': 'Phòng ngủ', 'zh': '卧室'},
  'street': {'id': 'Jalan', 'en': 'Street', 'th': 'ถนน', 'vi': 'Đường phố', 'zh': '街上'},
  'downtown': {'id': 'Jalan', 'en': 'Street', 'th': 'ถนน', 'vi': 'Đường phố', 'zh': '街上'},
  'station': {'id': 'Stasiun', 'en': 'Station', 'th': 'สถานี', 'vi': 'Nhà ga', 'zh': '车站'},
  'airport': {'id': 'Bandara', 'en': 'Airport', 'th': 'สนามบิน', 'vi': 'Sân bay', 'zh': '机场'},
  'park': {'id': 'Taman', 'en': 'Park', 'th': 'สวนสาธารณะ', 'vi': 'Công viên', 'zh': '公园'},
  'bank': {'id': 'Bank', 'en': 'Bank', 'th': 'ธนาคาร', 'vi': 'Ngân hàng', 'zh': '银行'},
  'hospital': {'id': 'Rumah sakit', 'en': 'Hospital', 'th': 'โรงพยาบาล', 'vi': 'Bệnh viện', 'zh': '医院'},
  'pharmacy': {'id': 'Apotek', 'en': 'Pharmacy', 'th': 'ร้านขายยา', 'vi': 'Hiệu thuốc', 'zh': '药店'},
  'barber': {'id': 'Pangkas rambut', 'en': 'Barber', 'th': 'ร้านตัดผม', 'vi': 'Tiệm cắt tóc', 'zh': '理发店'},
  'gym': {'id': 'Tempat gym', 'en': 'Gym', 'th': 'ยิม', 'vi': 'Phòng tập', 'zh': '健身房'},
  'cinema': {'id': 'Bioskop', 'en': 'Cinema', 'th': 'โรงภาพยนตร์', 'vi': 'Rạp chiếu phim', 'zh': '电影院'},
  'hotel': {'id': 'Hotel', 'en': 'Hotel', 'th': 'โรงแรม', 'vi': 'Khách sạn', 'zh': '酒店'},
  'post_office': {'id': 'Kantor pos', 'en': 'Post office', 'th': 'ไปรษณีย์', 'vi': 'Bưu điện', 'zh': '邮局'},
  'office': {'id': 'Kantor', 'en': 'Office', 'th': 'สำนักงาน', 'vi': 'Văn phòng', 'zh': '办公室'},
  'meeting': {'id': 'Ruang rapat', 'en': 'Meeting room', 'th': 'ห้องประชุม', 'vi': 'Phòng họp', 'zh': '会议室'},
  'library': {'id': 'Perpustakaan', 'en': 'Library', 'th': 'ห้องสมุด', 'vi': 'Thư viện', 'zh': '图书馆'},
  'repair': {'id': 'Tempat servis', 'en': 'Repair shop', 'th': 'ร้านซ่อม', 'vi': 'Tiệm sửa chữa', 'zh': '修理店'},
  'stage': {'id': 'Panggung', 'en': 'Stage', 'th': 'เวที', 'vi': 'Sân khấu', 'zh': '舞台'},
  'green_city': {'id': 'Kota hijau', 'en': 'Green city', 'th': 'เมืองสีเขียว', 'vi': 'Thành phố xanh', 'zh': '绿色城市'},
  'heritage': {'id': 'Kota tua', 'en': 'Old town', 'th': 'เมืองเก่า', 'vi': 'Phố cổ', 'zh': '古镇'},
  'lab': {'id': 'Laboratorium', 'en': 'Lab', 'th': 'ห้องแล็บ', 'vi': 'Phòng thí nghiệm', 'zh': '实验室'},
  'corridor': {'id': 'Lorong', 'en': 'Corridor', 'th': 'ทางเดิน', 'vi': 'Hành lang', 'zh': '走廊'},
  'studio': {'id': 'Studio', 'en': 'Studio', 'th': 'สตูดิโอ', 'vi': 'Phòng thu', 'zh': '工作室'},
  // UI audit round 2, batch I (QA UR2-1): the places the stories happen in that no template drew before
  'shoe_shop': {'id': 'Toko sepatu', 'en': 'Shoe shop', 'th': 'ร้านรองเท้า', 'vi': 'Cửa hàng giày', 'zh': '鞋店'},
  'hotel_room': {'id': 'Kamar hotel', 'en': 'Hotel room', 'th': 'ห้องพักโรงแรม', 'vi': 'Phòng khách sạn', 'zh': '客房'},
  'kitchen': {'id': 'Dapur', 'en': 'Kitchen', 'th': 'ห้องครัว', 'vi': 'Nhà bếp', 'zh': '厨房'},
  'pantry': {'id': 'Pantri kantor', 'en': 'Office kitchen', 'th': 'ห้องพักพนักงาน', 'vi': 'Phòng pha trà', 'zh': '茶水间'},
  'service_hall': {'id': 'Loket layanan', 'en': 'Service hall', 'th': 'ศูนย์บริการ', 'vi': 'Sảnh dịch vụ', 'zh': '办事大厅'},
  'mall': {'id': 'Mal', 'en': 'Mall', 'th': 'ห้างสรรพสินค้า', 'vi': 'Trung tâm thương mại', 'zh': '商场'},
  'village': {'id': 'Desa', 'en': 'Village', 'th': 'หมู่บ้าน', 'vi': 'Làng quê', 'zh': '山村'},
};

/// (name in [lang], hanzi) of the place the picture shows; null when neither the block nor its art names one
(String, String)? placeNamed(Map<String, String> own, String? art, String lang) {
  final m = own.isNotEmpty ? own : artPlaceNames[art];
  if (m == null) return null;
  final name = m[lang] ?? m['en'] ?? m['id'];
  if (name == null || name.isEmpty) return null;
  return (name, m['zh'] ?? '');
}
