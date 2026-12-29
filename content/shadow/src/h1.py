# HSK 1 shadowing conversations: 6 lines, at most 10 hanzi a line, HSK 1 words only (HSK 2025 word list).
# C(id, grammar point, [title id, en, th, vi], (gender a, [role id, en, th, vi]), (gender b, [role]),
#   [(speaker, zh, id, en, th, vi), ...])   speakers alternate a, b; Thai particles follow the speaker's gender.

C('sh1-01', '1-044', ['Bangun pagi', 'Time to get up', 'ได้เวลาตื่นนอน', 'Đến giờ dậy rồi'],
  ('f', ['Ibu', 'Mum', 'แม่', 'Mẹ']), ('m', ['Anak laki-laki', 'Son', 'ลูกชาย', 'Con trai']), [
    ('a', '起床了！现在七点了。', 'Bangun! Sudah jam tujuh.', "Time to get up! It's seven o'clock.", 'ตื่นได้แล้ว ตอนนี้เจ็ดโมงแล้วนะ', 'Dậy đi con! Bảy giờ rồi.'),
    ('b', '妈妈，我想再睡一下。', 'Ma, aku mau tidur sebentar lagi.', 'Mum, I want to sleep a bit more.', 'แม่ครับ ผมอยากนอนอีกหน่อย', 'Mẹ ơi, con muốn ngủ thêm một chút.'),
    ('a', '不可以，你八点上学。', 'Tidak boleh, jam delapan kamu sekolah.', 'No, you have school at eight.', 'ไม่ได้ ลูกต้องไปโรงเรียนแปดโมง', 'Không được, tám giờ con đi học.'),
    ('b', '今天是星期几？', 'Hari ini hari apa?', 'What day is it today?', 'วันนี้วันอะไรครับ', 'Hôm nay thứ mấy ạ?'),
    ('a', '今天星期一，起床吧！', 'Hari ini Senin, ayo bangun!', "It's Monday today. Up you get!", 'วันนี้วันจันทร์ ตื่นเถอะ', 'Hôm nay thứ Hai, dậy đi con!'),
    ('b', '好，我现在起床。', 'Baik, aku bangun sekarang.', "OK, I'm getting up now.", 'ได้ครับ ผมจะตื่นเดี๋ยวนี้', 'Vâng, con dậy ngay đây.'),
])

C('sh1-02', '1-003', ['Sarapan di rumah', 'Breakfast at home', 'อาหารเช้าที่บ้าน', 'Bữa sáng ở nhà'],
  ('f', ['Istri', 'Wife', 'ภรรยา', 'Vợ']), ('m', ['Suami', 'Husband', 'สามี', 'Chồng']), [
    ('a', '早上好！你想吃什么？', 'Selamat pagi! Kamu mau makan apa?', 'Good morning! What would you like to eat?', 'อรุณสวัสดิ์ค่ะ อยากกินอะไรคะ', 'Chào buổi sáng! Anh muốn ăn gì?'),
    ('b', '我想吃鸡蛋和面包。', 'Aku mau makan telur dan roti.', "I'd like eggs and bread.", 'ผมอยากกินไข่กับขนมปังครับ', 'Anh muốn ăn trứng và bánh mì.'),
    ('a', '要喝牛奶吗？', 'Mau minum susu?', 'Would you like some milk?', 'จะดื่มนมไหมคะ', 'Anh uống sữa không?'),
    ('b', '不要牛奶，我喝茶。', 'Tidak usah susu, aku minum teh.', "No milk. I'll have tea.", 'ไม่เอานมครับ ผมดื่มชา', 'Không cần sữa, anh uống trà.'),
    ('a', '茶在这儿，有点儿热。', 'Ini tehnya, agak panas.', "Here's the tea. It's a bit hot.", 'ชาอยู่นี่ค่ะ ร้อนนิดหน่อยนะ', 'Trà đây, hơi nóng đấy.'),
    ('b', '谢谢，面包真好吃！', 'Terima kasih, rotinya enak sekali!', 'Thanks, the bread is really good!', 'ขอบคุณครับ ขนมปังอร่อยมาก', 'Cảm ơn em, bánh mì ngon thật!'),
])

C('sh1-03', '1-001', ['Di mana HP-ku?', 'Where is my phone?', 'มือถือหนูอยู่ไหน', 'Điện thoại của con đâu?'],
  ('f', ['Anak perempuan', 'Daughter', 'ลูกสาว', 'Con gái']), ('m', ['Ayah', 'Dad', 'พ่อ', 'Bố']), [
    ('a', '爸爸，我的手机呢？', 'Ayah, HP-ku di mana?', "Dad, where's my phone?", 'พ่อคะ มือถือหนูอยู่ไหนคะ', 'Bố ơi, điện thoại của con đâu rồi?'),
    ('b', '不在桌子上吗？', 'Tidak ada di atas meja?', "Isn't it on the table?", 'ไม่ได้อยู่บนโต๊ะเหรอ', 'Không ở trên bàn à?'),
    ('a', '桌子上没有。', 'Di atas meja tidak ada.', "It's not on the table.", 'บนโต๊ะไม่มีค่ะ', 'Trên bàn không có ạ.'),
    ('b', '你的房间里有吗？', 'Di kamarmu ada?', 'Is it in your room?', 'ในห้องลูกมีไหม', 'Trong phòng con có không?'),
    ('a', '在这儿！在椅子下边。', 'Ini dia! Di bawah kursi.', "Here it is! Under the chair.", 'อยู่นี่เองค่ะ อยู่ใต้เก้าอี้', 'Đây rồi! Ở dưới ghế.'),
    ('b', '好，你去上学吧。', 'Bagus, sana berangkat sekolah.', 'Good. Off to school now.', 'ดีแล้ว ไปโรงเรียนได้แล้ว', 'Tốt, con đi học đi.'),
])

C('sh1-04', '1-054', ['Teman sedang sakit', 'A friend is sick', 'เพื่อนไม่สบาย', 'Bạn bị ốm'],
  ('f', ['Teman sekelas', 'Classmate', 'เพื่อนร่วมชั้น', 'Bạn cùng lớp']), ('m', ['Teman yang sakit', 'Sick friend', 'เพื่อนที่ไม่สบาย', 'Bạn bị ốm']), [
    ('a', '喂，你今天怎么没有来？', 'Halo, kenapa hari ini kamu tidak datang?', "Hello, why didn't you come today?", 'ฮัลโหล วันนี้ทำไมไม่มาล่ะ', 'Alô, sao hôm nay cậu không đến?'),
    ('b', '我生病了，在家休息。', 'Aku sakit, istirahat di rumah.', "I'm sick. I'm resting at home.", 'ผมไม่สบาย พักอยู่บ้านครับ', 'Mình bị ốm, đang nghỉ ở nhà.'),
    ('a', '你去医院了吗？', 'Kamu sudah ke rumah sakit?', 'Have you been to the hospital?', 'ไปโรงพยาบาลหรือยัง', 'Cậu đi bệnh viện chưa?'),
    ('b', '去了，医生说没事。', 'Sudah, dokter bilang tidak apa-apa.', "Yes. The doctor said it's nothing serious.", 'ไปแล้วครับ หมอบอกว่าไม่เป็นไร', 'Đi rồi, bác sĩ nói không sao.'),
    ('a', '那你多休息，多喝水。', 'Kalau begitu banyak istirahat dan minum air.', 'Then get lots of rest and drink plenty of water.', 'งั้นพักผ่อนเยอะ ๆ ดื่มน้ำเยอะ ๆ นะ', 'Vậy cậu nghỉ ngơi nhiều, uống nhiều nước nhé.'),
    ('b', '好的，谢谢你！', 'Oke, terima kasih!', 'OK, thank you!', 'ครับ ขอบคุณนะครับ', 'Ừ, cảm ơn cậu!'),
])

C('sh1-05', '1-037', ['Kucing kami', 'Our cats', 'แมวของเรา', 'Những chú mèo nhà anh'],
  ('f', ['Tamu', 'Visitor', 'แขก', 'Khách']), ('m', ['Pemilik kucing', 'Cat owner', 'เจ้าของแมว', 'Chủ mèo']), [
    ('a', '你家有猫吗？', 'Di rumahmu ada kucing?', 'Do you have a cat at home?', 'บ้านคุณมีแมวไหมคะ', 'Nhà anh có mèo không?'),
    ('b', '有，我家有两只猫。', 'Ada, di rumahku ada dua kucing.', 'Yes, we have two cats.', 'มีครับ บ้านผมมีแมวสองตัว', 'Có, nhà anh có hai con mèo.'),
    ('a', '它们叫什么名字？', 'Siapa nama mereka?', 'What are their names?', 'พวกมันชื่ออะไรคะ', 'Chúng tên là gì?'),
    ('b', '大的叫大白，小的叫小白。', 'Yang besar namanya Dabai, yang kecil Xiaobai.', 'The big one is Dabai and the small one is Xiaobai.', 'ตัวใหญ่ชื่อต้าไป๋ ตัวเล็กชื่อเสี่ยวไป๋ครับ', 'Con lớn tên Đại Bạch, con nhỏ tên Tiểu Bạch.'),
    ('a', '我能看看它们吗？', 'Boleh aku lihat mereka?', 'Can I see them?', 'ขอดูพวกมันหน่อยได้ไหมคะ', 'Em xem chúng được không?'),
    ('b', '可以，我们现在去看吧！', 'Boleh, ayo kita lihat sekarang!', "Sure, let's go and see them now!", 'ได้ครับ ไปดูกันเลยครับ', 'Được chứ, mình đi xem ngay nhé!'),
])

C('sh1-06', '1-002', ['Membuat jiaozi', 'Making dumplings', 'ห่อเกี๊ยว', 'Gói sủi cảo'],
  ('f', ['Ibu', 'Mum', 'แม่', 'Mẹ']), ('m', ['Anak laki-laki', 'Son', 'ลูกชาย', 'Con trai']), [
    ('a', '你会做饺子吗？', 'Kamu bisa membuat jiaozi?', 'Can you make dumplings?', 'ลูกห่อเกี๊ยวเป็นไหม', 'Con biết gói sủi cảo không?'),
    ('b', '不会，我想学。', 'Tidak bisa, aku mau belajar.', "No, but I'd like to learn.", 'ไม่เป็นครับ ผมอยากเรียน', 'Con không biết, con muốn học.'),
    ('a', '好，你看我做一个。', 'Baik, lihat aku buat satu.', 'OK, watch me make one.', 'ได้ ดูแม่ทำสักอันนะ', 'Được, con xem mẹ gói một cái nhé.'),
    ('b', '我做了一个，好看吗？', 'Aku sudah buat satu, bagus tidak?', 'I made one. Does it look good?', 'ผมทำได้อันหนึ่งแล้ว สวยไหมครับ', 'Con gói được một cái rồi, đẹp không ạ?'),
    ('a', '很好看！我们做三十个吧。', 'Bagus sekali! Kita buat tiga puluh, ya.', "Very nice! Let's make thirty.", 'สวยมาก เรามาทำสามสิบอันกันนะ', 'Đẹp lắm! Mình gói ba mươi cái nhé.'),
    ('b', '三十个？好，我能吃十个！', 'Tiga puluh? Oke, aku bisa makan sepuluh!', 'Thirty? OK, I can eat ten!', 'สามสิบอันเหรอครับ ได้ครับ ผมกินได้สิบอัน', 'Ba mươi cái ạ? Được, con ăn được mười cái!'),
])

C('sh1-07', '1-034', ['Bertamu ke rumah teman', "Visiting a friend's home", 'ไปบ้านเพื่อน', 'Đến nhà bạn chơi'],
  ('m', ['Tuan rumah', 'Host', 'เจ้าของบ้าน', 'Chủ nhà']), ('f', ['Tamu', 'Guest', 'แขก', 'Khách']), [
    ('a', '你来了！请坐。', 'Kamu sudah datang! Silakan duduk.', "You're here! Please sit down.", 'มาแล้วเหรอครับ เชิญนั่งครับ', 'Cậu đến rồi! Mời ngồi.'),
    ('b', '你家真大，真漂亮！', 'Rumahmu besar dan cantik sekali!', 'Your home is so big and beautiful!', 'บ้านคุณใหญ่และสวยมากเลยค่ะ', 'Nhà cậu to và đẹp quá!'),
    ('a', '谢谢！你想喝什么？', 'Terima kasih! Mau minum apa?', 'Thanks! What would you like to drink?', 'ขอบคุณครับ อยากดื่มอะไรครับ', 'Cảm ơn! Cậu muốn uống gì?'),
    ('b', '有茶吗？', 'Ada teh?', 'Do you have tea?', 'มีชาไหมคะ', 'Có trà không?'),
    ('a', '有，请喝茶。', 'Ada, silakan diminum tehnya.', "Yes. Here's your tea.", 'มีครับ เชิญดื่มชาครับ', 'Có, mời cậu uống trà.'),
    ('b', '谢谢，这茶很好喝。', 'Terima kasih, tehnya enak.', 'Thanks, this tea is lovely.', 'ขอบคุณค่ะ ชานี้อร่อยมาก', 'Cảm ơn, trà này ngon lắm.'),
])

C('sh1-08', '1-046', ['Makan siang di sekolah', 'School lunch', 'อาหารกลางวันที่โรงเรียน', 'Bữa trưa ở trường'],
  ('m', ['Teman sekelas', 'Classmate', 'เพื่อนร่วมชั้น', 'Bạn cùng lớp']), ('f', ['Teman sekelas', 'Classmate', 'เพื่อนร่วมชั้น', 'Bạn cùng lớp']), [
    ('a', '中午你吃什么？', 'Siang ini kamu makan apa?', 'What are you having for lunch?', 'เที่ยงนี้กินอะไร', 'Trưa nay cậu ăn gì?'),
    ('b', '我吃米饭和菜，你呢？', 'Aku makan nasi dan lauk, kamu?', 'Rice and a couple of dishes. You?', 'ฉันกินข้าวกับกับข้าว แล้วเธอล่ะ', 'Tớ ăn cơm với thức ăn, còn cậu?'),
    ('a', '我吃面条儿。', 'Aku makan mi.', "I'm having noodles.", 'ผมกินบะหมี่', 'Tớ ăn mì.'),
    ('b', '学校的面条儿好吃吗？', 'Mi di sekolah enak?', 'Are the school noodles good?', 'บะหมี่ที่โรงเรียนอร่อยไหม', 'Mì ở trường có ngon không?'),
    ('a', '很好吃，也很便宜。', 'Enak sekali, juga murah.', 'Very tasty, and cheap too.', 'อร่อยมาก แล้วก็ถูกด้วย', 'Ngon lắm, lại rẻ nữa.'),
    ('b', '明天我也吃面条儿。', 'Besok aku juga makan mi.', "I'll have noodles tomorrow too.", 'พรุ่งนี้ฉันก็จะกินบะหมี่', 'Mai tớ cũng ăn mì.'),
])

C('sh1-09', '1-046', ['Bertanya di kelas', 'A question in class', 'ถามในห้องเรียน', 'Hỏi bài trong lớp'],
  ('f', ['Guru', 'Teacher', 'ครู', 'Cô giáo']), ('m', ['Murid', 'Student', 'นักเรียน', 'Học sinh']), [
    ('a', '同学们，有问题吗？', 'Anak-anak, ada pertanyaan?', 'Everyone, any questions?', 'นักเรียน มีคำถามไหมคะ', 'Các em có câu hỏi không?'),
    ('b', '老师，我有一个问题。', 'Bu Guru, saya punya satu pertanyaan.', 'Teacher, I have a question.', 'ครูครับ ผมมีคำถามข้อหนึ่งครับ', 'Thưa cô, em có một câu hỏi.'),
    ('a', '请说。', 'Silakan.', 'Go ahead.', 'ว่ามาเลยค่ะ', 'Em nói đi.'),
    ('b', '这个字怎么读？', 'Huruf ini dibaca bagaimana?', 'How do you read this character?', 'ตัวนี้อ่านว่าอะไรครับ', 'Chữ này đọc thế nào ạ?'),
    ('a', '这是“书”，你读一下。', 'Ini "shū", coba baca.', 'This is "shū" (book). Read it once.', 'ตัวนี้คือ "书" ลองอ่านดูสิ', 'Chữ này là "书", em đọc thử xem.'),
    ('b', '书。谢谢老师！', 'Shū. Terima kasih, Bu Guru!', 'Shū. Thank you, teacher!', '书 ขอบคุณครับครู', 'Shū. Em cảm ơn cô!'),
])

C('sh1-10', '1-002', ['Menulis hanzi', 'Writing characters', 'เขียนตัวอักษรจีน', 'Viết chữ Hán'],
  ('f', ['Teman', 'Friend', 'เพื่อน', 'Bạn']), ('m', ['Teman', 'Friend', 'เพื่อน', 'Bạn']), [
    ('a', '你会写汉字吗？', 'Kamu bisa menulis hanzi?', 'Can you write Chinese characters?', 'คุณเขียนตัวอักษรจีนเป็นไหม', 'Anh biết viết chữ Hán không?'),
    ('b', '会写一点儿。', 'Bisa sedikit.', 'A little.', 'เขียนได้นิดหน่อยครับ', 'Biết viết một chút.'),
    ('a', '你写一下你的名字。', 'Coba tulis namamu.', 'Write your name.', 'ลองเขียนชื่อคุณหน่อยสิคะ', 'Anh viết thử tên anh xem.'),
    ('b', '好，你看，这是我的名字。', 'Oke, lihat, ini namaku.', 'OK, look, this is my name.', 'ได้ครับ ดูสิ นี่ชื่อผม', 'Được, em xem, đây là tên anh.'),
    ('a', '真好看！你学了几年？', 'Bagus sekali! Sudah belajar berapa tahun?', 'Very nice! How many years have you studied?', 'สวยมากเลย เรียนมากี่ปีแล้วคะ', 'Đẹp thật! Anh học mấy năm rồi?'),
    ('b', '两年了，我很喜欢写字。', 'Dua tahun. Aku suka sekali menulis hanzi.', 'Two years. I really like writing characters.', 'สองปีแล้วครับ ผมชอบเขียนตัวอักษรมาก', 'Hai năm rồi, anh rất thích viết chữ.'),
])

C('sh1-11', '1-036', ['Guru baru', 'The new teacher', 'ครูคนใหม่', 'Cô giáo mới'],
  ('m', ['Teman sekelas', 'Classmate', 'เพื่อนร่วมชั้น', 'Bạn cùng lớp']), ('f', ['Teman sekelas', 'Classmate', 'เพื่อนร่วมชั้น', 'Bạn cùng lớp']), [
    ('a', '那个人是谁？', 'Orang itu siapa?', 'Who is that person?', 'คนนั้นคือใครครับ', 'Người kia là ai thế?'),
    ('b', '她是我们的新老师。', 'Dia guru baru kita.', "She's our new teacher.", 'เขาเป็นครูคนใหม่ของเราค่ะ', 'Cô ấy là cô giáo mới của chúng ta.'),
    ('a', '她是中国人吗？', 'Apakah dia orang Tiongkok?', 'Is she Chinese?', 'เขาเป็นคนจีนไหมครับ', 'Cô ấy là người Trung Quốc à?'),
    ('b', '是，她是汉语老师。', 'Ya, dia guru bahasa Mandarin.', "Yes, she's a Chinese teacher.", 'ใช่ค่ะ เขาเป็นครูสอนภาษาจีน', 'Đúng, cô ấy là giáo viên tiếng Trung.'),
    ('a', '她的课是明天吗？', 'Kelasnya besok?', 'Is her class tomorrow?', 'คาบของเขาเป็นพรุ่งนี้เหรอครับ', 'Giờ học của cô ấy là ngày mai à?'),
    ('b', '是，上午九点。我们去看吧！', 'Ya, jam sembilan pagi. Ayo kita lihat!', "Yes, at nine in the morning. Let's go and see!", 'ใช่ค่ะ เก้าโมงเช้า ไปดูกันนะคะ', 'Ừ, chín giờ sáng. Mình đi xem nhé!'),
])

C('sh1-12', '1-037', ['Daftar belanja', 'The shopping list', 'รายการซื้อของ', 'Danh sách đi chợ'],
  ('f', ['Istri', 'Wife', 'ภรรยา', 'Vợ']), ('m', ['Suami', 'Husband', 'สามี', 'Chồng']), [
    ('a', '家里没有水果了。', 'Di rumah sudah tidak ada buah.', "We're out of fruit.", 'ที่บ้านไม่มีผลไม้แล้วค่ะ', 'Nhà hết hoa quả rồi.'),
    ('b', '我下班去超市买。', 'Pulang kerja aku ke supermarket beli.', "I'll get some at the supermarket after work.", 'เลิกงานผมจะไปซื้อที่ซูเปอร์ครับ', 'Tan làm anh đi siêu thị mua.'),
    ('a', '也买一些牛奶和鸡蛋。', 'Beli juga susu dan telur.', 'Get some milk and eggs too.', 'ซื้อนมกับไข่ด้วยนะคะ', 'Mua thêm ít sữa và trứng nhé.'),
    ('b', '好。还要什么？', 'Oke. Apa lagi?', 'OK. Anything else?', 'ได้ครับ เอาอะไรอีกไหม', 'Được. Còn cần gì nữa?'),
    ('a', '再买些苹果吧。', 'Beli apel juga ya.', 'Get some apples as well.', 'ซื้อแอปเปิ้ลด้วยนะคะ', 'Mua thêm ít táo nhé.'),
    ('b', '好，苹果、牛奶、鸡蛋。', 'Baik: apel, susu, telur.', 'OK: apples, milk, eggs.', 'ได้ครับ แอปเปิ้ล นม ไข่', 'Được rồi: táo, sữa, trứng.'),
])

C('sh1-13', '1-051', ['Bangun kesiangan', 'I got up late', 'ตื่นสาย', 'Dậy muộn'],
  ('f', ['Rekan kerja', 'Colleague', 'เพื่อนร่วมงาน', 'Đồng nghiệp']), ('m', ['Rekan kerja', 'Colleague', 'เพื่อนร่วมงาน', 'Đồng nghiệp']), [
    ('a', '你今天来晚了。', 'Kamu datang terlambat hari ini.', "You're late today.", 'วันนี้คุณมาสายนะคะ', 'Hôm nay anh đến muộn đấy.'),
    ('b', '对不起，我起床晚了。', 'Maaf, aku bangun kesiangan.', 'Sorry, I got up late.', 'ขอโทษครับ ผมตื่นสาย', 'Xin lỗi, tôi dậy muộn.'),
    ('a', '你昨天几点睡觉？', 'Semalam kamu tidur jam berapa?', 'What time did you go to bed last night?', 'เมื่อคืนนอนกี่โมงคะ', 'Hôm qua anh mấy giờ đi ngủ?'),
    ('b', '两点。我看电视了。', 'Jam dua. Aku nonton TV.', 'Two o\'clock. I was watching TV.', 'ตีสองครับ ผมดูทีวี', 'Hai giờ. Tôi xem tivi.'),
    ('a', '你睡了五个小时，太少了！', 'Kamu tidur lima jam, terlalu sedikit!', "You slept five hours. That's too little!", 'คุณนอนห้าชั่วโมง น้อยเกินไปนะคะ', 'Anh ngủ có năm tiếng, ít quá!'),
    ('b', '今天晚上我早一点儿睡。', 'Malam ini aku tidur lebih awal.', "I'll go to bed earlier tonight.", 'คืนนี้ผมจะนอนเร็วขึ้นหน่อยครับ', 'Tối nay tôi sẽ ngủ sớm hơn một chút.'),
])

C('sh1-14', '1-042', ['Sedang nonton apa?', 'What are you watching?', 'ดูอะไรอยู่', 'Đang xem gì thế?'],
  ('f', ['Kakak perempuan', 'Older sister', 'พี่สาว', 'Chị gái']), ('m', ['Adik laki-laki', 'Younger brother', 'น้องชาย', 'Em trai']), [
    ('a', '你在看什么？', 'Kamu sedang nonton apa?', 'What are you watching?', 'กำลังดูอะไรอยู่', 'Em đang xem gì thế?'),
    ('b', '我在看电影。', 'Aku sedang nonton film.', "I'm watching a film.", 'ผมกำลังดูหนัง', 'Em đang xem phim.'),
    ('a', '是中国电影吗？', 'Film Tiongkok?', 'Is it a Chinese film?', 'หนังจีนเหรอ', 'Phim Trung Quốc à?'),
    ('b', '是，很好看。你也来看吧。', 'Iya, bagus sekali. Ayo nonton juga.', "Yes, it's really good. Come and watch too.", 'ใช่ สนุกมาก มาดูด้วยสิ', 'Vâng, hay lắm. Chị cũng vào xem đi.'),
    ('a', '好，我能坐这儿吗？', 'Oke, boleh aku duduk di sini?', 'OK, can I sit here?', 'ได้ ขอนั่งตรงนี้ได้ไหม', 'Được, chị ngồi đây được không?'),
    ('b', '可以，你坐这边吧。', 'Boleh, duduk di sebelah sini.', 'Sure, sit over here.', 'ได้สิ นั่งตรงนี้เลย', 'Được, chị ngồi bên này đi.'),
])

C('sh1-15', '1-035', ['Pakai baju apa hari ini?', 'What to wear today', 'วันนี้ใส่ชุดไหนดี', 'Hôm nay mặc gì?'],
  ('f', ['Anak perempuan', 'Daughter', 'ลูกสาว', 'Con gái']), ('f', ['Ibu', 'Mum', 'แม่', 'Mẹ']), [
    ('a', '妈妈，我穿哪件衣服？', 'Ma, aku pakai baju yang mana?', 'Mum, which clothes should I wear?', 'แม่คะ หนูใส่ชุดไหนดีคะ', 'Mẹ ơi, con mặc bộ nào ạ?'),
    ('b', '今天很冷，穿这件吧。', 'Hari ini dingin, pakai yang ini saja.', "It's cold today. Wear this one.", 'วันนี้หนาว ใส่ตัวนี้เถอะ', 'Hôm nay lạnh, mặc cái này đi.'),
    ('a', '这件不好看。', 'Yang ini tidak bagus.', "This one doesn't look nice.", 'ตัวนี้ไม่สวยค่ะ', 'Cái này không đẹp.'),
    ('b', '那件新的呢？', 'Bagaimana dengan yang baru?', 'What about the new one?', 'แล้วตัวใหม่ล่ะ', 'Thế cái mới thì sao?'),
    ('a', '新的太小了！', 'Yang baru terlalu kecil!', 'The new one is too small!', 'ตัวใหม่เล็กเกินไปค่ะ', 'Cái mới nhỏ quá!'),
    ('b', '那穿你爸爸的吧！', 'Kalau begitu pakai punya ayahmu!', "Then wear your dad's!", 'งั้นใส่ของพ่อไปเลย', 'Vậy mặc của bố con đi!'),
])

C('sh1-16', '1-030', ['Buku yang bagus', 'A good book', 'หนังสือดี ๆ', 'Một cuốn sách hay'],
  ('m', ['Teman', 'Friend', 'เพื่อน', 'Bạn']), ('f', ['Teman', 'Friend', 'เพื่อน', 'Bạn']), [
    ('a', '你在读什么书？', 'Kamu sedang baca buku apa?', 'What book are you reading?', 'กำลังอ่านหนังสืออะไรอยู่ครับ', 'Bạn đang đọc sách gì thế?'),
    ('b', '一本中文书。', 'Buku berbahasa Mandarin.', 'A Chinese book.', 'หนังสือภาษาจีนเล่มหนึ่งค่ะ', 'Một cuốn sách tiếng Trung.'),
    ('a', '这本书好看吗？', 'Buku ini bagus?', 'Is it a good book?', 'เล่มนี้สนุกไหมครับ', 'Cuốn này hay không?'),
    ('b', '很好看，字也不多。', 'Bagus sekali, hurufnya juga tidak banyak.', "It's very good, and there aren't many words.", 'สนุกมากค่ะ ตัวหนังสือก็ไม่เยอะ', 'Hay lắm, chữ cũng không nhiều.'),
    ('a', '我可以看一下吗？', 'Boleh aku lihat sebentar?', 'Can I have a look?', 'ขอดูหน่อยได้ไหมครับ', 'Mình xem một chút được không?'),
    ('b', '可以，明天给你。', 'Boleh, besok aku kasih.', "Sure, I'll give it to you tomorrow.", 'ได้ค่ะ พรุ่งนี้ให้นะ', 'Được, mai mình đưa bạn.'),
])

C('sh1-17', '1-043', ['HP baru', 'A new phone', 'มือถือเครื่องใหม่', 'Điện thoại mới'],
  ('f', ['Teman', 'Friend', 'เพื่อน', 'Bạn']), ('m', ['Teman', 'Friend', 'เพื่อน', 'Bạn']), [
    ('a', '这是你的新手机吗？', 'Ini HP barumu?', 'Is this your new phone?', 'นี่มือถือเครื่องใหม่ของคุณเหรอคะ', 'Đây là điện thoại mới của anh à?'),
    ('b', '对，我昨天去商店买了。', 'Iya, kemarin aku beli di toko.', 'Yes, I went and bought it yesterday.', 'ใช่ครับ เมื่อวานผมไปซื้อที่ร้าน', 'Ừ, hôm qua anh ra cửa hàng mua.'),
    ('a', '真漂亮！多少钱？', 'Cantik sekali! Berapa harganya?', 'It looks great! How much was it?', 'สวยมาก ราคาเท่าไหร่คะ', 'Đẹp quá! Bao nhiêu tiền?'),
    ('b', '两千八百块。', 'Dua ribu delapan ratus yuan.', 'Two thousand eight hundred yuan.', 'สองพันแปดร้อยหยวนครับ', 'Hai nghìn tám trăm tệ.'),
    ('a', '有点儿贵。', 'Agak mahal.', "That's a bit expensive.", 'แพงไปหน่อยนะคะ', 'Hơi đắt.'),
    ('b', '不贵，我很喜欢。', 'Tidak mahal, aku suka sekali.', 'Not really. I love it.', 'ไม่แพงหรอกครับ ผมชอบมาก', 'Không đắt đâu, anh rất thích.'),
])

C('sh1-18', '1-020', ['Buku siapa ini?', 'Whose book is this?', 'หนังสือของใคร', 'Sách của ai đây?'],
  ('f', ['Guru', 'Teacher', 'ครู', 'Cô giáo']), ('m', ['Murid', 'Student', 'นักเรียน', 'Học sinh']), [
    ('a', '这是谁的书？', 'Ini buku siapa?', 'Whose book is this?', 'นี่หนังสือของใครคะ', 'Đây là sách của ai?'),
    ('b', '不是我的。', 'Bukan punyaku.', "It's not mine.", 'ไม่ใช่ของผมครับ', 'Không phải của em ạ.'),
    ('a', '书里有名字吗？', 'Di dalam bukunya ada nama?', 'Is there a name inside?', 'ในหนังสือมีชื่อไหมคะ', 'Trong sách có tên không?'),
    ('b', '有，名字是小明。', 'Ada, namanya Xiao Ming.', 'Yes, the name is Xiao Ming.', 'มีครับ ชื่อเสี่ยวหมิง', 'Có ạ, tên là Tiểu Minh.'),
    ('a', '小明是哪个同学？', 'Xiao Ming yang mana?', 'Which student is Xiao Ming?', 'เสี่ยวหมิงคือนักเรียนคนไหนคะ', 'Tiểu Minh là bạn nào?'),
    ('b', '他在外边，我去叫他。', 'Dia di luar, aku panggil dia.', "He's outside. I'll go and call him.", 'เขาอยู่ข้างนอกครับ ผมไปเรียกเขาเอง', 'Bạn ấy ở ngoài, để em đi gọi.'),
])

C('sh1-19', '1-021', ['Hari pertama di SD', 'First day at primary school', 'วันแรกที่โรงเรียนประถม', 'Ngày đầu vào lớp một'],
  ('f', ['Anak perempuan', 'Daughter', 'ลูกสาว', 'Con gái']), ('m', ['Ayah', 'Dad', 'พ่อ', 'Bố']), [
    ('a', '爸爸，我今天上小学了！', 'Ayah, hari ini aku sudah masuk SD!', 'Dad, I started primary school today!', 'พ่อคะ วันนี้หนูเข้าประถมแล้วค่ะ', 'Bố ơi, hôm nay con vào lớp một rồi!'),
    ('b', '太好了！学校怎么样？', 'Bagus sekali! Sekolahnya bagaimana?', "Great! How's the school?", 'ดีจัง โรงเรียนเป็นยังไงบ้าง', 'Tốt quá! Trường thế nào con?'),
    ('a', '很大，有很多小朋友。', 'Besar, banyak anak-anak.', "It's big, and there are lots of kids.", 'ใหญ่มากค่ะ มีเด็ก ๆ เยอะเลย', 'To lắm, có nhiều bạn nhỏ.'),
    ('b', '你认识新朋友了吗？', 'Kamu sudah kenal teman baru?', 'Did you make any new friends?', 'ได้เพื่อนใหม่ไหม', 'Con quen bạn mới chưa?'),
    ('a', '认识了两个。', 'Sudah, dua orang.', 'Yes, two.', 'รู้จักสองคนค่ะ', 'Quen được hai bạn rồi ạ.'),
    ('b', '真好！我们去吃饭吧。', "Bagus! Ayo kita makan.", "Wonderful! Let's go and eat.", 'ดีมาก ไปกินข้าวกันเถอะ', 'Giỏi quá! Mình đi ăn cơm thôi.'),
])

C('sh1-20', '1-017', ['Pacar teman', "A friend's girlfriend", 'แฟนของเพื่อน', 'Bạn gái của bạn'],
  ('m', ['Teman', 'Friend', 'เพื่อน', 'Bạn']), ('m', ['Teman', 'Friend', 'เพื่อน', 'Bạn']), [
    ('a', '她是谁？', 'Dia siapa?', "Who's she?", 'เขาเป็นใครเหรอ', 'Cô ấy là ai thế?'),
    ('b', '她是我女朋友。', 'Dia pacarku.', "She's my girlfriend.", 'เขาเป็นแฟนผม', 'Cô ấy là bạn gái tớ.'),
    ('a', '你好！认识你很高兴。', 'Halo! Senang berkenalan.', 'Hi! Nice to meet you.', 'สวัสดีครับ ยินดีที่ได้รู้จัก', 'Chào bạn! Rất vui được làm quen.'),
    ('b', '她也是大学生。', 'Dia juga mahasiswa.', "She's a university student too.", 'เขาก็เป็นนักศึกษาเหมือนกัน', 'Cô ấy cũng là sinh viên.'),
    ('a', '你们是同学吗？', 'Kalian teman sekelas?', 'Are you classmates?', 'พวกคุณเป็นเพื่อนร่วมชั้นกันเหรอ', 'Hai người là bạn học à?'),
    ('b', '是！和我们去吃饭吧。', 'Iya! Ayo makan bareng kami.', 'Yes! Come and eat with us.', 'ใช่ มากินข้าวกับพวกเราสิ', 'Ừ! Đi ăn cơm với bọn tớ nhé.'),
])

C('sh1-21', '1-009', ['Hari yang sibuk', 'A busy day at work', 'วันที่ยุ่งมาก', 'Một ngày bận rộn'],
  ('f', ['Rekan kerja', 'Colleague', 'เพื่อนร่วมงาน', 'Đồng nghiệp']), ('m', ['Rekan kerja', 'Colleague', 'เพื่อนร่วมงาน', 'Đồng nghiệp']), [
    ('a', '今天忙吗？', 'Hari ini sibuk?', 'Busy today?', 'วันนี้ยุ่งไหมคะ', 'Hôm nay anh có bận không?'),
    ('b', '非常忙，我没有吃午饭。', 'Sibuk sekali, aku belum makan siang.', "Very busy. I haven't had lunch.", 'ยุ่งมากครับ ผมยังไม่ได้กินข้าวกลางวันเลย', 'Bận lắm, tôi chưa ăn trưa.'),
    ('a', '现在两点了！', 'Sekarang sudah jam dua!', "It's two o'clock already!", 'ตอนนี้บ่ายสองโมงแล้วนะคะ', 'Bây giờ hai giờ rồi đấy!'),
    ('b', '我知道，工作太多了。', 'Aku tahu, kerjaannya terlalu banyak.', "I know. There's too much work.", 'ผมรู้ครับ งานเยอะเกินไป', 'Tôi biết, việc nhiều quá.'),
    ('a', '我有面包，你吃一个吧。', 'Aku punya roti, makan satu ya.', 'I have some bread. Have one.', 'ฉันมีขนมปัง กินสักชิ้นสิคะ', 'Tôi có bánh mì, anh ăn một cái đi.'),
    ('b', '谢谢你，你真好！', 'Terima kasih, kamu baik sekali!', "Thank you, that's really kind!", 'ขอบคุณครับ คุณใจดีจริง ๆ', 'Cảm ơn chị, chị tốt quá!'),
])

C('sh1-22', '1-047', ['Makan malam sepulang kerja', 'Dinner after work', 'มื้อเย็นหลังเลิกงาน', 'Ăn tối sau giờ làm'],
  ('m', ['Teman', 'Friend', 'เพื่อน', 'Bạn']), ('f', ['Teman', 'Friend', 'เพื่อน', 'Bạn']), [
    ('a', '下班了，去吃晚饭吧？', 'Sudah pulang kerja, ayo makan malam?', "Work's over. Shall we go for dinner?", 'เลิกงานแล้ว ไปกินข้าวเย็นกันไหม', 'Tan làm rồi, đi ăn tối không?'),
    ('b', '好，去哪儿吃？', 'Oke, makan di mana?', 'Sure, where shall we eat?', 'ได้ค่ะ ไปกินที่ไหนดี', 'Được, đi ăn ở đâu?'),
    ('a', '前边有个饭店，很好吃。', 'Di depan ada restoran, enak sekali.', "There's a restaurant up ahead. It's really good.", 'ข้างหน้ามีร้านอาหาร อร่อยมาก', 'Phía trước có một nhà hàng, ngon lắm.'),
    ('b', '贵不贵？', 'Mahal tidak?', 'Is it expensive?', 'แพงไหมคะ', 'Có đắt không?'),
    ('a', '不贵，饺子十五块。', 'Tidak, jiaozinya lima belas yuan.', 'No, dumplings are fifteen yuan.', 'ไม่แพง เกี๊ยวสิบห้าหยวน', 'Không đắt, sủi cảo mười lăm tệ.'),
    ('b', '好，我们去吃饺子！', 'Oke, ayo kita makan jiaozi!', "Great, let's go and have dumplings!", 'ดีเลย ไปกินเกี๊ยวกัน', 'Được, mình đi ăn sủi cảo!'),
])

C('sh1-23', '1-040', ['Menjenguk teman di rumah sakit', 'Visiting a friend in hospital', 'เยี่ยมเพื่อนที่โรงพยาบาล', 'Thăm bạn ở bệnh viện'],
  ('f', ['Penjenguk', 'Visitor', 'คนมาเยี่ยม', 'Người đến thăm']), ('m', ['Pasien', 'Patient', 'คนไข้', 'Bệnh nhân']), [
    ('a', '你好一点儿了吗？', 'Kamu sudah agak baikan?', 'Are you feeling a bit better?', 'ดีขึ้นบ้างหรือยังคะ', 'Anh đỡ hơn chút nào chưa?'),
    ('b', '谢谢你，我好一点儿了。', 'Terima kasih, aku sudah agak baikan.', "Thanks, I'm a bit better now.", 'ขอบคุณครับ ผมดีขึ้นแล้ว', 'Cảm ơn em, anh đỡ hơn rồi.'),
    ('a', '医生说什么时候回家？', 'Dokter bilang kapan boleh pulang?', 'When did the doctor say you can go home?', 'หมอบอกว่าจะได้กลับบ้านเมื่อไหร่คะ', 'Bác sĩ nói khi nào được về nhà?'),
    ('b', '医生说下个星期。', 'Dokter bilang minggu depan.', 'The doctor said next week.', 'หมอบอกว่าอาทิตย์หน้าครับ', 'Bác sĩ nói tuần sau.'),
    ('a', '我给你买了苹果。', 'Aku belikan kamu apel.', 'I bought you some apples.', 'ฉันซื้อแอปเปิ้ลมาให้ค่ะ', 'Em mua táo cho anh này.'),
    ('b', '谢谢，我很爱吃苹果。', 'Terima kasih, aku suka sekali apel.', 'Thanks, I love apples.', 'ขอบคุณครับ ผมชอบกินแอปเปิ้ลมาก', 'Cảm ơn em, anh rất thích ăn táo.'),
])

C('sh1-24', '1-046', ['Hadiah untuk Ibu', 'A present for Mum', 'ของขวัญให้แม่', 'Quà cho mẹ'],
  ('m', ['Adik laki-laki', 'Younger brother', 'น้องชาย', 'Em trai']), ('f', ['Kakak perempuan', 'Older sister', 'พี่สาว', 'Chị gái']), [
    ('a', '我们给妈妈买什么？', 'Kita belikan Ibu apa?', 'What shall we buy for Mum?', 'เราจะซื้ออะไรให้แม่ดีครับ', 'Mình mua gì cho mẹ hả chị?'),
    ('b', '买一件新衣服吧。', 'Beli baju baru saja.', "Let's buy her some new clothes.", 'ซื้อเสื้อตัวใหม่ดีไหม', 'Mua một bộ quần áo mới đi.'),
    ('a', '妈妈喜欢什么衣服？', 'Ibu suka baju apa?', 'What kind of clothes does Mum like?', 'แม่ชอบเสื้อผ้าแบบไหนครับ', 'Mẹ thích quần áo thế nào?'),
    ('b', '她喜欢大的，不喜欢小的。', 'Ibu suka yang longgar, tidak suka yang sempit.', 'She likes loose ones, not tight ones.', 'แม่ชอบตัวใหญ่ ไม่ชอบตัวเล็ก', 'Mẹ thích rộng, không thích chật.'),
    ('a', '那个商店的衣服很好。', 'Baju di toko itu bagus.', 'That shop has nice clothes.', 'ร้านนั้นเสื้อผ้าดีนะครับ', 'Quần áo ở cửa hàng kia đẹp lắm.'),
    ('b', '好，我们下午去看看。', 'Oke, sore ini kita lihat-lihat.', "OK, let's go and have a look this afternoon.", 'ได้ บ่ายนี้ไปดูกัน', 'Được, chiều nay mình đi xem thử.'),
])

C('sh1-25', '1-044', ['Naik kereta besok', 'Taking the train tomorrow', 'พรุ่งนี้นั่งรถไฟ', 'Mai đi tàu hỏa'],
  ('f', ['Rekan kerja', 'Colleague', 'เพื่อนร่วมงาน', 'Đồng nghiệp']), ('m', ['Rekan kerja', 'Colleague', 'เพื่อนร่วมงาน', 'Đồng nghiệp']), [
    ('a', '你明天去哪儿？', 'Besok kamu ke mana?', 'Where are you going tomorrow?', 'พรุ่งนี้คุณจะไปไหนคะ', 'Mai anh đi đâu?'),
    ('b', '我坐火车去看朋友。', 'Aku naik kereta untuk menemui teman.', "I'm taking the train to see a friend.", 'ผมจะนั่งรถไฟไปหาเพื่อนครับ', 'Tôi đi tàu hỏa đi thăm bạn.'),
    ('a', '火车几点开？', 'Keretanya berangkat jam berapa?', 'What time does the train leave?', 'รถไฟออกกี่โมงคะ', 'Tàu mấy giờ chạy?'),
    ('b', '早上七点半。', 'Jam setengah delapan pagi.', 'Half past seven in the morning.', 'เจ็ดโมงครึ่งตอนเช้าครับ', 'Bảy rưỡi sáng.'),
    ('a', '要坐几个小时？', 'Berapa jam perjalanannya?', 'How many hours is the ride?', 'ต้องนั่งกี่ชั่วโมงคะ', 'Phải ngồi mấy tiếng?'),
    ('b', '四个小时，我在车上睡觉。', 'Empat jam, aku tidur di kereta.', "Four hours. I'll sleep on the train.", 'สี่ชั่วโมงครับ ผมจะนอนบนรถ', 'Bốn tiếng, tôi sẽ ngủ trên tàu.'),
])

C('sh1-26', '1-003', ['Tahun depan ke Tiongkok', 'Off to China next year', 'ปีหน้าไปเมืองจีน', 'Sang năm đi Trung Quốc'],
  ('m', ['Teman', 'Friend', 'เพื่อน', 'Bạn']), ('f', ['Teman', 'Friend', 'เพื่อน', 'Bạn']), [
    ('a', '明年你想去哪儿？', 'Tahun depan kamu mau ke mana?', 'Where do you want to go next year?', 'ปีหน้าอยากไปที่ไหนครับ', 'Năm sau em muốn đi đâu?'),
    ('b', '我想去中国。', 'Aku mau ke Tiongkok.', 'I want to go to China.', 'อยากไปเมืองจีนค่ะ', 'Em muốn đi Trung Quốc.'),
    ('a', '坐飞机要几个小时？', 'Naik pesawat berapa jam?', 'How many hours is it by plane?', 'นั่งเครื่องบินกี่ชั่วโมงครับ', 'Đi máy bay mất mấy tiếng?'),
    ('b', '五六个小时。', 'Lima sampai enam jam.', 'Five or six hours.', 'ห้าหกชั่วโมงค่ะ', 'Năm sáu tiếng.'),
    ('a', '你去中国做什么？', 'Kamu mau apa ke Tiongkok?', 'What will you do in China?', 'ไปเมืองจีนทำอะไรครับ', 'Em sang Trung Quốc làm gì?'),
    ('b', '学汉语。我很想去！', 'Belajar Mandarin. Aku ingin sekali pergi!', 'Learn Chinese. I really want to go!', 'ไปเรียนภาษาจีนค่ะ อยากไปมากเลยค่ะ', 'Học tiếng Trung. Em rất muốn đi!'),
])

C('sh1-27', '1-021', ['Maaf, aku terlambat', "Sorry I'm late", 'ขอโทษที่มาสาย', 'Xin lỗi, anh đến muộn'],
  ('m', ['Teman', 'Friend', 'เพื่อน', 'Bạn']), ('f', ['Teman', 'Friend', 'เพื่อน', 'Bạn']), [
    ('a', '对不起，我来晚了。', 'Maaf, aku terlambat.', "Sorry I'm late.", 'ขอโทษครับ ผมมาสาย', 'Xin lỗi, anh đến muộn.'),
    ('b', '没关系。你坐什么车来？', 'Tidak apa-apa. Kamu naik apa ke sini?', 'No problem. How did you get here?', 'ไม่เป็นไรค่ะ นั่งรถอะไรมาคะ', 'Không sao. Anh đi xe gì đến?'),
    ('a', '坐出租车，车很多。', 'Naik taksi, mobilnya banyak sekali.', 'By taxi. There was a lot of traffic.', 'นั่งแท็กซี่ครับ รถเยอะมาก', 'Đi taxi, xe đông lắm.'),
    ('b', '现在几点了？', 'Sekarang jam berapa?', 'What time is it now?', 'ตอนนี้กี่โมงแล้วคะ', 'Bây giờ mấy giờ rồi?'),
    ('a', '六点五十，电影七点。', 'Jam tujuh kurang sepuluh, filmnya jam tujuh.', "Ten to seven. The film's at seven.", 'หกโมงห้าสิบครับ หนังเริ่มหนึ่งทุ่ม', 'Sáu giờ năm mươi, phim bảy giờ.'),
    ('b', '好，我们去看电影吧！', 'Oke, ayo kita nonton!', "OK, let's go and watch the film!", 'ดีค่ะ ไปดูหนังกันเถอะ', 'Được, mình đi xem phim thôi!'),
])

C('sh1-28', '1-035', ['Terima kasih untuk makan malamnya', 'Thanks for dinner', 'ขอบคุณสำหรับมื้อเย็น', 'Cảm ơn bữa tối'],
  ('f', ['Tamu', 'Guest', 'แขก', 'Khách']), ('m', ['Tuan rumah', 'Host', 'เจ้าของบ้าน', 'Chủ nhà']), [
    ('a', '今天的菜太好吃了！', 'Masakan hari ini enak sekali!', 'The food today was delicious!', 'อาหารวันนี้อร่อยมากเลยค่ะ', 'Đồ ăn hôm nay ngon quá!'),
    ('b', '谢谢！你还想吃吗？', 'Terima kasih! Mau makan lagi?', 'Thanks! Would you like some more?', 'ขอบคุณครับ อยากกินอีกไหมครับ', 'Cảm ơn! Em ăn thêm không?'),
    ('a', '不吃了，我吃了很多。', 'Tidak, aku sudah makan banyak.', "No thanks, I've had plenty.", 'ไม่แล้วค่ะ กินไปเยอะแล้ว', 'Thôi ạ, em ăn nhiều rồi.'),
    ('b', '喝一点儿茶吧。', 'Minum teh sedikit ya.', 'Have a little tea.', 'ดื่มชาหน่อยไหมครับ', 'Uống chút trà nhé.'),
    ('a', '好，谢谢你做饭。', 'Baik, terima kasih sudah memasak.', 'OK. Thank you for cooking.', 'ได้ค่ะ ขอบคุณที่ทำอาหารให้นะคะ', 'Vâng, cảm ơn anh đã nấu cơm.'),
    ('b', '不客气，你再来！', 'Sama-sama, datang lagi ya!', "You're welcome. Come again!", 'ไม่เป็นไรครับ มาอีกนะ', 'Không có gì, lần sau lại đến nhé!'),
])

C('sh1-29', '1-002', ['Menyanyikan lagu', 'Singing a song', 'ร้องเพลง', 'Hát một bài'],
  ('f', ['Teman', 'Friend', 'เพื่อน', 'Bạn']), ('m', ['Teman', 'Friend', 'เพื่อน', 'Bạn']), [
    ('a', '你会唱中文歌吗？', 'Kamu bisa nyanyi lagu Mandarin?', 'Can you sing Chinese songs?', 'คุณร้องเพลงจีนเป็นไหมคะ', 'Anh biết hát bài hát tiếng Trung không?'),
    ('b', '会一点儿。', 'Bisa sedikit.', 'A little.', 'นิดหน่อยครับ', 'Biết một chút.'),
    ('a', '你唱一个吧！', 'Nyanyikan satu dong!', 'Sing one!', 'ร้องสักเพลงสิคะ', 'Anh hát một bài đi!'),
    ('b', '好，这个歌很好听。', 'Oke, lagu ini enak didengar.', 'OK, this song is really nice.', 'ได้ครับ เพลงนี้เพราะมาก', 'Được, bài này hay lắm.'),
    ('a', '真好听！我也想学。', 'Merdu sekali! Aku juga mau belajar.', 'Lovely! I want to learn it too.', 'เพราะจัง ฉันก็อยากหัดร้องค่ะ', 'Hay quá! Em cũng muốn học.'),
    ('b', '我给你写一下。', 'Aku tuliskan untukmu.', "I'll write it down for you.", 'เดี๋ยวผมเขียนให้ครับ', 'Để anh viết cho em.'),
])

C('sh1-30', '1-016', ['Main dengan anjing', 'Playing with the dog', 'เล่นกับหมา', 'Chơi với chó'],
  ('m', ['Anak laki-laki', 'Son', 'ลูกชาย', 'Con trai']), ('f', ['Ibu', 'Mum', 'แม่', 'Mẹ']), [
    ('a', '妈妈，我想和狗玩。', 'Ma, aku mau main dengan anjing.', 'Mum, I want to play with the dog.', 'แม่ครับ ผมอยากเล่นกับหมา', 'Mẹ ơi, con muốn chơi với chó.'),
    ('b', '好，你们在外边玩吧。', 'Boleh, kalian main di luar ya.', 'OK, play outside.', 'ได้ ไปเล่นข้างนอกนะ', 'Được, hai đứa ra ngoài chơi đi.'),
    ('a', '外边下雨了吗？', 'Di luar hujan?', 'Is it raining outside?', 'ข้างนอกฝนตกไหมครับ', 'Bên ngoài có mưa không ạ?'),
    ('b', '没有下雨，有点儿冷。', 'Tidak hujan, agak dingin.', "It's not raining, but it's a bit cold.", 'ไม่ตก แต่หนาวนิดหน่อย', 'Không mưa, hơi lạnh thôi.'),
    ('a', '好，我多穿一件衣服。', 'Oke, aku pakai baju satu lagi.', "OK, I'll put on another layer.", 'ครับ ผมจะใส่เสื้ออีกตัว', 'Vâng, con mặc thêm một cái áo.'),
    ('b', '真好！五点回家吃饭。', 'Pintar! Jam lima pulang makan ya.', 'Good. Be home at five for dinner.', 'ดีมาก ห้าโมงกลับมากินข้าวนะ', 'Ngoan! Năm giờ về ăn cơm nhé.'),
])

C('sh1-31', '1-046', ['Siapa yang masak malam ini?', "Who's cooking tonight?", 'คืนนี้ใครทำอาหาร', 'Tối nay ai nấu cơm?'],
  ('f', ['Istri', 'Wife', 'ภรรยา', 'Vợ']), ('m', ['Suami', 'Husband', 'สามี', 'Chồng']), [
    ('a', '今天晚上谁做饭？', 'Malam ini siapa yang masak?', "Who's cooking tonight?", 'คืนนี้ใครทำอาหารคะ', 'Tối nay ai nấu cơm?'),
    ('b', '我做吧，你想吃什么？', 'Aku saja, kamu mau makan apa?', "I'll do it. What do you want to eat?", 'ผมทำเองครับ อยากกินอะไร', 'Anh nấu cho, em muốn ăn gì?'),
    ('a', '鸡蛋和米饭。', 'Telur dan nasi.', 'Eggs and rice.', 'ไข่กับข้าวค่ะ', 'Trứng với cơm.'),
    ('b', '家里有鸡蛋吗？', 'Di rumah ada telur?', 'Do we have eggs?', 'ที่บ้านมีไข่ไหมครับ', 'Nhà còn trứng không?'),
    ('a', '没有了，我去买。', 'Sudah habis, aku beli dulu.', "We're out. I'll go and buy some.", 'หมดแล้วค่ะ เดี๋ยวไปซื้อ', 'Hết rồi, em đi mua.'),
    ('b', '好，我现在做米饭。', 'Oke, aku masak nasi sekarang.', "OK, I'll make the rice now.", 'ได้ครับ ผมจะหุงข้าวเลย', 'Được, anh nấu cơm ngay đây.'),
])

C('sh1-32', '1-034', ['Tidak enak badan', 'Feeling unwell', 'รู้สึกไม่สบาย', 'Thấy không khỏe'],
  ('m', ['Suami', 'Husband', 'สามี', 'Chồng']), ('f', ['Istri', 'Wife', 'ภรรยา', 'Vợ']), [
    ('a', '我今天不想去上班了。', 'Aku tidak mau berangkat kerja hari ini.', "I don't feel like going to work today.", 'วันนี้ผมไม่อยากไปทำงานแล้ว', 'Hôm nay anh không muốn đi làm nữa.'),
    ('b', '怎么了？你病了吗？', 'Kenapa? Kamu sakit?', "What's wrong? Are you ill?", 'เป็นอะไรคะ ไม่สบายเหรอ', 'Sao thế? Anh ốm à?'),
    ('a', '有点儿冷，不想吃东西。', 'Aku agak kedinginan, tidak mau makan.', "I feel a bit cold and don't want to eat.", 'รู้สึกหนาว ๆ ไม่อยากกินอะไรเลย', 'Anh thấy hơi lạnh, không muốn ăn gì.'),
    ('b', '不要去公司了，在家休息。', 'Jangan ke kantor, istirahat di rumah.', "Don't go to the office. Rest at home.", 'ไม่ต้องไปบริษัทแล้ว พักอยู่บ้านเถอะ', 'Đừng đến công ty nữa, ở nhà nghỉ đi.'),
    ('a', '好，我给公司打电话。', 'Oke, aku telepon kantor.', "OK, I'll call the office.", 'ครับ ผมจะโทรบอกบริษัท', 'Ừ, anh gọi điện cho công ty.'),
    ('b', '下午我们去看病吧。', 'Sore nanti kita ke dokter ya.', "Let's go to the doctor this afternoon.", 'บ่ายนี้ไปหาหมอกันนะ', 'Chiều nay mình đi khám bệnh nhé.'),
])

C('sh1-33', '1-002', ['Boleh pakai komputermu?', 'Can I use your computer?', 'ขอใช้คอมพิวเตอร์หน่อย', 'Cho em dùng máy tính nhé?'],
  ('f', ['Adik perempuan', 'Younger sister', 'น้องสาว', 'Em gái']), ('m', ['Kakak laki-laki', 'Older brother', 'พี่ชาย', 'Anh trai']), [
    ('a', '我能看一下你的电脑吗？', 'Boleh aku lihat komputermu sebentar?', 'Can I have a look at your computer for a moment?', 'ขอดูคอมพิวเตอร์ของพี่สักครู่ได้ไหมคะ', 'Em xem máy tính của anh một chút được không?'),
    ('b', '可以，你做什么？', 'Boleh, untuk apa?', 'Sure. What do you need it for?', 'ได้ จะทำอะไร', 'Được, em làm gì?'),
    ('a', '我想找一个饭店。', 'Aku mau cari restoran.', 'I want to find a restaurant.', 'อยากหาร้านอาหารสักร้านค่ะ', 'Em muốn tìm một nhà hàng.'),
    ('b', '好，电脑在桌子上。', 'Oke, komputernya di atas meja.', "Sure, it's on the desk.", 'ได้ คอมอยู่บนโต๊ะ', 'Được, máy tính ở trên bàn.'),
    ('a', '谢谢，我看五分钟。', 'Terima kasih, lima menit saja.', "Thanks, I'll be five minutes.", 'ขอบคุณค่ะ ขอใช้ห้านาทีนะคะ', 'Cảm ơn, em dùng năm phút thôi.'),
    ('b', '不客气，你看吧。', 'Sama-sama, silakan.', "You're welcome, go ahead.", 'ไม่เป็นไรครับ ใช้ได้เลย', 'Không có gì, em cứ dùng đi.'),
])

C('sh1-34', '1-046', ['Menelepon dengan Ibu', 'A call with Mum', 'คุยโทรศัพท์กับแม่', 'Gọi điện với mẹ'],
  ('f', ['Ibu', 'Mum', 'แม่', 'Mẹ']), ('m', ['Anak laki-laki', 'Son', 'ลูกชาย', 'Con trai']), [
    ('a', '喂，儿子，你怎么样？', 'Halo, Nak, apa kabar?', 'Hello, son, how are you?', 'ฮัลโหล ลูก เป็นยังไงบ้าง', 'Alô, con trai, con thế nào?'),
    ('b', '妈妈，我很好，你呢？', 'Ma, aku baik. Mama bagaimana?', "Mum, I'm fine. And you?", 'แม่ครับ ผมสบายดี แม่ล่ะครับ', 'Mẹ ơi, con khỏe, còn mẹ?'),
    ('a', '我也很好。你吃饭了吗？', 'Mama juga baik. Kamu sudah makan?', "I'm fine too. Have you eaten?", 'แม่ก็สบายดี กินข้าวหรือยัง', 'Mẹ cũng khỏe. Con ăn cơm chưa?'),
    ('b', '吃了，在学校吃了米饭。', 'Sudah, aku makan nasi di sekolah.', 'Yes, I had rice at school.', 'กินแล้วครับ กินข้าวที่โรงเรียน', 'Ăn rồi ạ, con ăn cơm ở trường.'),
    ('a', '学习忙吗？', 'Belajarnya sibuk?', 'Are your studies keeping you busy?', 'เรียนยุ่งไหม', 'Học có bận không?'),
    ('b', '不太忙。星期六我回家。', 'Tidak terlalu. Sabtu aku pulang.', "Not too busy. I'll come home on Saturday.", 'ไม่ค่อยยุ่งครับ วันเสาร์ผมจะกลับบ้าน', 'Không bận lắm. Thứ Bảy con về nhà.'),
])

C('sh1-35', '1-003', ['Belajar menyetir', 'Learning to drive', 'หัดขับรถ', 'Học lái xe'],
  ('f', ['Teman', 'Friend', 'เพื่อน', 'Bạn']), ('m', ['Teman', 'Friend', 'เพื่อน', 'Bạn']), [
    ('a', '你会开车吗？', 'Kamu bisa menyetir?', 'Can you drive?', 'คุณขับรถเป็นไหมคะ', 'Anh biết lái xe không?'),
    ('b', '还不会，我正在学。', 'Belum, aku sedang belajar.', "Not yet. I'm learning.", 'ยังไม่เป็นครับ กำลังเรียนอยู่', 'Chưa, anh đang học.'),
    ('a', '你学了几个星期了？', 'Sudah belajar berapa minggu?', 'How many weeks have you been learning?', 'เรียนมากี่สัปดาห์แล้วคะ', 'Anh học được mấy tuần rồi?'),
    ('b', '三个星期了，我很喜欢。', 'Tiga minggu, aku suka sekali.', 'Three weeks. I really enjoy it.', 'สามสัปดาห์แล้วครับ ผมชอบมาก', 'Ba tuần rồi, anh rất thích.'),
    ('a', '你想买车吗？', 'Kamu mau beli mobil?', 'Do you want to buy a car?', 'อยากซื้อรถไหมคะ', 'Anh có muốn mua xe không?'),
    ('b', '想，明年买。现在没有钱。', 'Mau, tahun depan. Sekarang belum ada uang.', "Yes, next year. I don't have the money now.", 'อยากครับ ปีหน้าซื้อ ตอนนี้ยังไม่มีเงิน', 'Có, sang năm mua. Giờ chưa có tiền.'),
])

C('sh1-36', '1-042', ['Anak-anak sedang bermain', 'The children are playing', 'เด็ก ๆ กำลังเล่น', 'Bọn trẻ đang chơi'],
  ('m', ['Ayah', 'Dad', 'พ่อ', 'Bố']), ('f', ['Ibu', 'Mum', 'แม่', 'Mẹ']), [
    ('a', '孩子们在哪儿？', 'Anak-anak di mana?', 'Where are the kids?', 'เด็ก ๆ อยู่ไหน', 'Bọn trẻ đâu rồi?'),
    ('b', '他们在外边玩呢。', 'Mereka sedang main di luar.', "They're playing outside.", 'เล่นอยู่ข้างนอกค่ะ', 'Chúng đang chơi ở ngoài.'),
    ('a', '在玩什么？', 'Main apa?', 'What are they playing?', 'เล่นอะไรกันอยู่', 'Chơi gì thế?'),
    ('b', '在和小狗玩，很高兴。', 'Main dengan anak anjing, senang sekali.', "They're playing with the puppy. They're having fun.", 'เล่นกับลูกหมา สนุกมากเลยค่ะ', 'Chơi với chó con, vui lắm.'),
    ('a', '现在十二点了，吃午饭吧。', 'Sudah jam dua belas, ayo makan siang.', "It's twelve o'clock. Time for lunch.", 'เที่ยงแล้ว กินข้าวกลางวันกันเถอะ', 'Mười hai giờ rồi, ăn trưa thôi.'),
    ('b', '好，我去叫他们。', 'Oke, aku panggil mereka.', "OK, I'll go and call them.", 'ได้ค่ะ เดี๋ยวไปเรียก', 'Được, em đi gọi chúng.'),
])

C('sh1-37', '1-034', ['Tamu di kantor', 'A visitor at the office', 'แขกที่สำนักงาน', 'Khách đến công ty'],
  ('f', ['Staf kantor', 'Office staff', 'พนักงาน', 'Nhân viên']), ('m', ['Tamu', 'Visitor', 'แขก', 'Khách']), [
    ('a', '先生，您找谁？', 'Pak, Anda mencari siapa?', 'Sir, who are you looking for?', 'คุณผู้ชายมาหาใครคะ', 'Thưa ông, ông tìm ai ạ?'),
    ('b', '我找白先生。', 'Saya mencari Pak Bai.', "I'm looking for Mr Bai.", 'ผมมาหาคุณไป๋ครับ', 'Tôi tìm ông Bạch.'),
    ('a', '请坐，他现在有点儿忙。', 'Silakan duduk, dia sedang agak sibuk.', "Please have a seat. He's a bit busy right now.", 'เชิญนั่งค่ะ ตอนนี้เขายุ่งนิดหน่อย', 'Mời ông ngồi, ông ấy bây giờ hơi bận.'),
    ('b', '没关系，我坐一下。', 'Tidak apa-apa, saya duduk sebentar.', "No problem, I'll sit for a bit.", 'ไม่เป็นไรครับ ผมนั่งรอสักครู่', 'Không sao, tôi ngồi một lát.'),
    ('a', '您要喝茶吗？', 'Anda mau minum teh?', 'Would you like some tea?', 'รับชาไหมคะ', 'Ông có muốn uống trà không?'),
    ('b', '喝一杯水吧，谢谢。', 'Segelas air saja, terima kasih.', 'A glass of water, please. Thanks.', 'ขอน้ำแก้วหนึ่งครับ ขอบคุณครับ', 'Cho tôi một cốc nước, cảm ơn.'),
])

C('sh1-38', '1-038', ['Kursi ini kosong?', 'Is this seat taken?', 'ที่นี่มีคนนั่งไหม', 'Chỗ này có ai ngồi chưa?'],
  ('f', ['Mahasiswi', 'Student', 'นักศึกษา', 'Sinh viên']), ('m', ['Mahasiswa', 'Student', 'นักศึกษา', 'Sinh viên']), [
    ('a', '这里有人吗？', 'Di sini ada orang?', 'Is anyone sitting here?', 'ตรงนี้มีคนนั่งไหมคะ', 'Chỗ này có ai ngồi không?'),
    ('b', '没有人，你坐吧。', 'Tidak ada, silakan duduk.', 'No, go ahead and sit.', 'ไม่มีครับ นั่งได้เลย', 'Không có ai, bạn ngồi đi.'),
    ('a', '谢谢。你也是学生吗？', 'Terima kasih. Kamu juga pelajar?', 'Thanks. Are you a student too?', 'ขอบคุณค่ะ คุณเป็นนักศึกษาด้วยเหรอ', 'Cảm ơn. Bạn cũng là sinh viên à?'),
    ('b', '是，我是大学生。', 'Iya, aku mahasiswa.', "Yes, I'm a university student.", 'ใช่ครับ ผมเป็นนักศึกษา', 'Đúng, mình là sinh viên đại học.'),
    ('a', '你在这儿看什么书？', 'Kamu baca buku apa di sini?', 'What are you reading here?', 'คุณอ่านหนังสืออะไรอยู่คะ', 'Bạn đọc sách gì ở đây thế?'),
    ('b', '汉语书，你也来看看吧！', 'Buku Mandarin. Ayo, kamu juga lihat!', 'A Chinese book. Come and have a look too!', 'หนังสือภาษาจีนครับ มาดูด้วยกันสิครับ', 'Sách tiếng Trung. Bạn cũng xem thử đi!'),
])

C('sh1-39', '1-030', ['Kamar baruku', 'My new room', 'ห้องใหม่ของผม', 'Phòng mới của anh'],
  ('f', ['Teman', 'Friend', 'เพื่อน', 'Bạn']), ('m', ['Teman', 'Friend', 'เพื่อน', 'Bạn']), [
    ('a', '这是你的新房间吗？', 'Ini kamar barumu?', 'Is this your new room?', 'นี่ห้องใหม่ของคุณเหรอคะ', 'Đây là phòng mới của anh à?'),
    ('b', '是，我上个星期来这儿住。', 'Iya, aku pindah ke sini minggu lalu.', 'Yes, I moved in here last week.', 'ใช่ครับ ผมย้ายมาอยู่ที่นี่อาทิตย์ที่แล้ว', 'Ừ, tuần trước anh chuyển đến đây ở.'),
    ('a', '房间很大，也很新。', 'Kamarnya besar dan baru.', 'The room is big and new.', 'ห้องใหญ่แล้วก็ใหม่ด้วย', 'Phòng rộng, lại mới nữa.'),
    ('b', '对，一个月三千块。', 'Ya, sebulan tiga ribu yuan.', "Yes, it's three thousand yuan a month.", 'ใช่ครับ เดือนละสามพันหยวน', 'Đúng, một tháng ba nghìn tệ.'),
    ('a', '你的学校在哪儿？', 'Sekolahmu di mana?', 'Where is your school?', 'โรงเรียนคุณอยู่ที่ไหนคะ', 'Trường anh ở đâu?'),
    ('b', '在前边。我很喜欢这儿！', 'Di depan sana. Aku suka sekali di sini!', 'Just up ahead. I really like it here!', 'อยู่ข้างหน้าครับ ผมชอบที่นี่มาก', 'Ở phía trước. Anh rất thích chỗ này!'),
])

C('sh1-40', '1-047', ['Ayah menyetir ke kantor', 'Dad drives to work', 'พ่อขับรถไปทำงาน', 'Bố lái xe đi làm'],
  ('f', ['Anak perempuan', 'Daughter', 'ลูกสาว', 'Con gái']), ('m', ['Ayah', 'Dad', 'พ่อ', 'Bố']), [
    ('a', '爸爸，你怎么去公司？', 'Ayah, ke kantor naik apa?', 'Dad, how do you get to work?', 'พ่อคะ พ่อไปบริษัทยังไงคะ', 'Bố ơi, bố đến công ty bằng gì?'),
    ('b', '我开车去公司。', 'Ayah menyetir ke kantor.', 'I drive to work.', 'พ่อขับรถไป', 'Bố lái xe đến công ty.'),
    ('a', '你能开车去我学校吗？', 'Bisa antar aku ke sekolah naik mobil?', 'Can you drive me to school?', 'ขับรถไปส่งหนูที่โรงเรียนได้ไหมคะ', 'Bố lái xe đưa con đến trường được không?'),
    ('b', '可以，你几点上学？', 'Bisa, kamu masuk sekolah jam berapa?', 'Sure, what time does school start?', 'ได้สิ เข้าเรียนกี่โมง', 'Được, mấy giờ con vào học?'),
    ('a', '八点。我现在去穿衣服。', 'Jam delapan. Aku pakai baju dulu sekarang.', "Eight. I'll go and get dressed now.", 'แปดโมงค่ะ หนูจะไปแต่งตัวเดี๋ยวนี้', 'Tám giờ. Con đi thay quần áo ngay.'),
    ('b', '好，七点半在外边见。', 'Oke, setengah delapan ketemu di luar.', 'OK, see you outside at half past seven.', 'โอเค เจ็ดโมงครึ่งเจอกันข้างนอกนะ', 'Được, bảy rưỡi gặp nhau ở ngoài.'),
])
