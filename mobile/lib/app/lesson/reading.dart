/// The pinyin of a sentence read from the word list (27 Dec 2026). A character the list has only inside words (没, 杯)
/// takes its usual reading there, a name (the cast, the countries) its own, and 一 and 不 change their tone as they do in
/// speech. A beginner's pinyin line never holds a hanzi: before, 你's own lines read "Wǒ shì yìn 尼 rén".
library;

import '../../data/pinyin.dart' show tone;
import '../../data/words.dart' show Word;
import '../me.dart' show meCountries, meDefaultName;

/// the cast's names as they are read (hanzi: `castNames`)
const castPinyin = {
  '虎虎': 'Hǔhu',
  '王丹': 'Wáng Dān',
  '刘晓露': 'Liú Xiǎolù',
  '苏海蜜': 'Sū Hǎimì',
  '郑西莫': 'Zhèng Xīmò',
  '艾娜': 'Ài Nà',
};

/// one word of a sentence: its characters, its pinyin, and the pinyin of each character ('' = said with the one before)
class ReadBit {
  final String zh, py;
  final List<String> syl;
  const ReadBit(this.zh, this.py, this.syl);
}

class HanReader {
  final Map<String, Word> byHan;
  final int maxLen;
  HanReader(this.byHan, this.maxLen);

  /// words of another list (BCT's), read where this one has only their characters: 董事长, 缴纳. Hanzi → pinyin, once
  /// that list is loaded
  Map<String, String> Function() others = () => const {};

  /// the longest of [others] at [i] that is longer than [n]
  String? _otherAt(Map<String, String> m, String s, int i, int n) {
    if (m.isEmpty) return null;
    for (var k = s.length - i < 6 ? s.length - i : 6; k > n && k > 1; k--) {
      final t = s.substring(i, i + k);
      if (m.containsKey(t)) return t;
    }
    return null;
  }

  static final _han = RegExp(r'[\u4E00-\u9FFF〇]');
  static bool isHanzi(String c) => c.isNotEmpty && _han.hasMatch(c[0]);

  static const punct = {'，': ',', '。': '.', '？': '?', '！': '!', '、': ',', '：': ':', '；': ';'};

  /// words written with a capital
  static const _proper = {'中国', '中文', '汉语', '汉字', '英语', '英文', '普通话', '中国人', '春节'};

  /// a family name before what the person is called: 王经理, 李老师
  static const _family = {
    '王': 'Wáng', '李': 'Lǐ', '张': 'Zhāng', '陈': 'Chén', '刘': 'Liú', '赵': 'Zhào', '周': 'Zhōu', '林': 'Lín', '黄': 'Huáng', '马': 'Mǎ',
    '钱': 'Qián', '孙': 'Sūn', '吴': 'Wú', '高': 'Gāo', '郑': 'Zhèng', '苏': 'Sū', '杨': 'Yáng', '白': 'Bái', '何': 'Hé', '许': 'Xǔ',
  };
  static final _called = RegExp('(?:经理|老师|先生|女士|小姐|医生|大夫|教授|同学|总经理|总(?![是在有会要])|主任|师傅|律师|太太|阿姨|叔叔)');

  /// words and characters of the dialogues the word list does not have
  static const _more = {
    '小刘': 'Xiǎo Liú', '小李': 'Xiǎo Lǐ', '郑': 'Zhèng', '刘': 'Liú', '晓露': 'Xiǎolù', '微信': 'Wēixìn', '苏州': 'Sūzhōu',
    '杭州': 'Hángzhōu', '成都': 'Chéngdū', '东南亚': 'Dōngnányà', '孝顺': 'xiàoshùn', '开拓': 'kāituò', '爽快': 'shuǎngkuai',
    '药剂师': 'yàojìshī', '咧': 'lie', '雅加达': 'Yǎjiādá', '帖': 'tiě', '迷茫': 'mímáng',
    '点儿': 'diǎnr', '难点儿': 'nán diǎnr', '快点儿': 'kuàidiǎnr', '早点儿': 'zǎo diǎnr', '慢点儿': 'màn diǎnr', '晚点儿': 'wǎn diǎnr',
    // the words of a grammar formula
    '动词': 'dòngcí', '名词': 'míngcí', '形容词': 'xíngróngcí', '副词': 'fùcí', '量词': 'liàngcí', '数词': 'shùcí', '代词': 'dàicí',
    '连词': 'liáncí', '主语': 'zhǔyǔ', '谓语': 'wèiyǔ', '宾语': 'bīnyǔ', '定语': 'dìngyǔ', '状语': 'zhuàngyǔ', '补语': 'bǔyǔ',
    '短语': 'duǎnyǔ', '分句': 'fēnjù', '陈述句': 'chénshùjù', '主谓': 'zhǔwèi', '动宾': 'dòngbīn', '介宾': 'jièbīn', '偏正': 'piānzhèng',
    '画儿': 'huàr', '玩儿': 'wánr', '印度尼西亚': 'Yìndùníxīyà', '电子': 'diànzǐ', '班长': 'bānzhǎng', '指教': 'zhǐjiào', '西安': "Xī'ān", '长城': 'Chángchéng', '北京': 'Běijīng',
    '上海': 'Shànghǎi', '故宫': 'Gùgōng', '西湖': 'Xīhú', '西藏': 'Xīzàng', '云南': 'Yúnnán', '广州': 'Guǎngzhōu', '广东': 'Guǎngdōng',
    '亚洲': 'Yàzhōu', '非洲': 'Fēizhōu', '欧洲': 'Ōuzhōu', '日语': 'Rìyǔ', '法语': 'Fǎyǔ', '春节': 'Chūnjié', '小明': 'Xiǎomíng',
    '小王': 'Xiǎo Wáng', '老张': 'Lǎo Zhāng', '王小明': 'Wáng Xiǎomíng', '姓王': 'xìng Wáng', '姓李': 'xìng Lǐ', '英语': 'Yīngyǔ', '英文': 'Yīngwén', '小张': 'Xiǎo Zhāng', '老王': 'Lǎo Wáng', '老李': 'Lǎo Lǐ',
    // read otherwise than their characters alone
    '差价': 'chājià', '顺差': 'shùnchā', '时差': 'shíchā', '都市': 'dūshì', '正月': 'zhēngyuè', '教程': 'jiàochéng', '冲压': 'chòngyā',
    '班倒': 'bāndǎo', '堵塞': 'dǔsè', '盛产': 'shèngchǎn', '缅甸': 'Miǎndiàn', '分行': 'fēnháng', '央行': 'yāngháng', '下调': 'xiàtiáo',
    '上调': 'shàngtiáo', '难处': 'nánchu', '处分': 'chǔfèn', '质地': 'zhìdì', '用地': 'yòngdì', '地基': 'dìjī', '夺得': 'duódé',
    '不正当': 'bú zhèngdàng', '不得了': 'bùdéliǎo', '离不开': 'lí bu kāi', '交还': 'jiāohuán', '归还': 'guīhuán', '偿还': 'chánghuán', '跌倒': 'diēdǎo', '运动量': 'yùndòngliàng',
    '量力而行': 'liànglì ér xíng', '选中': 'xuǎnzhòng', '转行': 'zhuǎnháng', '划出': 'huàchū', '空位': 'kòngwèi', '正盛': 'zhèng shèng',
    '零散': 'língsǎn', '长假': 'chángjià', '万卷': 'wàn juàn', '得力': 'délì', '干干净净': 'gāngānjìngjìng', '弯弯曲曲': 'wānwānqūqū', '发型': 'fàxíng', '填空': 'tiánkòng',
    '抽空': 'chōukòng', '散架': 'sǎnjià', '猜中': 'cāizhòng', '好动': 'hàodòng', '佣金': 'yòngjīn', '模板': 'múbǎn', '月供': 'yuègōng',
    '〇': 'líng', '订货量': 'dìnghuòliàng', '订单量': 'dìngdānliàng', '词汇量': 'cíhuìliàng', '工作量': 'gōngzuòliàng', '定量': 'dìngliàng',
    '发电量': 'fādiànliàng', '电量': 'diànliàng', '访问量': 'fǎngwènliàng', '成交量': 'chéngjiāoliàng', '订量': 'dìngliàng',
    '阅读量': 'yuèdúliàng', '浏览量': 'liúlǎnliàng', '关注量': 'guānzhùliàng', '批量': 'pīliàng', '大批量': 'dà pīliàng', '音量': 'yīnliàng', '量身': 'liángshēn',
    '受事': 'shòushì', '疑问': 'yíwèn', '程度': 'chéngdù', '方位': 'fāngwèi',
    // 为 = become, be: wéi; 中 = be hit: zhòng; 种 = plant: zhòng; 倒 = fall: dǎo
    '提升为': 'tíshēng wéi', '晋升为': 'jìnshēng wéi', '定位为': 'dìngwèi wéi', '调整为': 'tiáozhěng wéi', '设为': 'shè wéi', '中了病毒': 'zhòng le bìngdú',
    '主要种': 'zhǔyào zhòng', '适宜种': 'shìyí zhòng', '适合种': 'shìhé zhòng', '照顾好': 'zhàogù hǎo', '病倒': 'bìngdǎo', '着装': 'zhuózhuāng', '出一期': 'chū yì qī',
    '市长': 'shìzhǎng', '油漆还没干': 'yóuqī hái méi gān', '地带': 'dìdài', '得体': 'détǐ', '提出了': 'tíchū le',
    '倒过时差': 'dǎo guò shíchā', '倒时差': 'dǎo shíchā', '漂漂亮亮': 'piàopiàoliàngliàng', '尽是': 'jìn shì', '处在': 'chǔzài', '长于': 'zhǎng yú', '为准': 'wéizhǔn',
    '射中': 'shèzhòng', '违法所得': 'wéifǎ suǒdé', '写得了': 'xiě de liǎo', '得重病': 'dé zhòngbìng', '房屋倒了': 'fángwū dǎo le', '大都市': 'dà dūshì',
  };

  /// characters of business Chinese that no word of the list holds, as BCT's own sentences read them
  static final Map<String, String> _rare = {for (final x in '淇qí 淀diàn 甫fǔ 唐táng 桂guì 秦qín 傣dǎi 宋sòng $_rareText'.trim().split(' ')) x[0]: x.substring(1)};
  static const _rareText =
      '辩biàn 飙biāo 贬biǎn 罢bà 磅bàng 曝bào 弊bì 敝bì 驳bó 勃bó 簿bù 扳bān 颁bān 斑bān 碑bēi 崩bēng 濒bīn 波bō 锤chuí 川chuān 缠chán 陈chén 赤chì '
      '酬chóu 绸chóu 橱chú 阐chǎn 敞chǎng 磋cuō 嘈cáo 赐cì 慈cí 舱cāng 糙cāo 疵cī 甸diàn 奠diàn 迭dié 巅diān 兑duì 宕dàng 荡dàng 盗dào 缔dì 杜dù '
      '钝dùn 丹dān 丁dīng 祷dǎo 鼎dǐng 董dǒng 阀fá 废fèi 缝féng 赴fù 缚fù 伏fú 菲fēi 锋fēng 纺fǎng 寡guǎ 杠gàng 雇gù 甘gān 纲gāng 躬gōng 杆gǎn 苟gǒu '
      '谷gǔ 潢huáng 贿huì 焊hàn 捍hàn 函hán 韩hán 亨hēng 哄hōng 昏hūn 轿jiào 揭jiē 皆jiē 俭jiǎn 拣jiǎn 柬jiǎn 缴jiǎo 掘jué 崛jué 忌jì 剂jì 晋jìn '
      '锯jù 竣jùn 稽jī 津jīn 筋jīn 鞠jū 跨kuà 旷kuàng 框kuàng 匮kuì 溃kuì 垮kuǎ 壳ké 勘kān 苛kē 恳kěn 槛kǎn 捆kǔn 廉lián 莲lián 猎liè 裂liè 榴liú '
      '螺luó 腊là 蜡là 莱lái 莅lì 赁lìn 陋lòu 隆lóng 赂lù 垒lěi 缆lǎn 锂lǐ 垄lǒng 榈lǘ 铝lǚ 滤lǜ 苗miáo 缅miǎn 唛mài 脉mài 曼màn 霾mái 瞒mán 蒙méng '
      '盟méng 沫mò 墨mò 磨mó 膜mó 谋móu 募mù 牧mù 猛měng 闽mǐn 抹mǒ 镍niè 纽niǔ 挪nuó 逆nì 昵nì 腻nì 尼ní 凝níng 乃nǎi 拧nǐng 偏piān 沛pèi 膨péng '
      '蓬péng 譬pì 攀pān 泊pō 埔pǔ 洽qià 钳qián 侨qiáo 窃qiè 迁qiān 遣qiǎn 契qì 歧qí 祈qí 漆qī 侵qīn 顷qǐng 瑞ruì 若ruò 纫rèn 溶róng 栓shuān 甩shuǎi '
      '爽shuǎng 绳shéng 蚀shí 墅shù 赊shē 疏shū 枢shū 署shǔ 隧suì 泗sì 饲sì 讼sòng 溯sù 丝sī 苏sū 帖tiě 拓tuò 妥tuǒ 泰tài 炭tàn 陶táo 屉tì 涂tú 囤tún '
      '胎tāi 摊tān 贪tān 剔tī 倘tǎng 旺wàng 勿wù 湾wān 伪wěi 萎wěi 挝wō 窝wō 瓦wǎ 挽wǎn 婉wǎn 啸xiào 辖xiá 瑕xiá 峡xiá 衔xián 泄xiè 卸xiè 锈xiù 虾xiā '
      '纤xiān 萧xiāo 暄xuān 削xuē 袭xí 刑xíng 畜xù 巡xún 锡xī 稀xī 芯xīn 缘yuán 粤yuè 赝yàn 燕yàn 烊yàng 亦yì 毅yì 盈yíng 佣yòng 逾yú 舆yú 渔yú 椰yē '
      '雅yǎ 衍yǎn 屿yǔ 酌zhuó 桩zhuāng 诈zhà 债zhài 寨zhài 胀zhàng 罩zhào 兆zhào 浙zhè 圳zhèn 挚zhì 滞zhì 仲zhòng 轴zhóu 铸zhù 驻zhù 柱zhù 斋zhāi '
      '瞻zhān 彰zhāng 斟zhēn 蒸zhēng 衷zhōng 忠zhōng 盏zhǎn 爪zhǎo 旨zhǐ 纵zòng 兹zī 宗zōng 宰zǎi 澳ào ';

  /// where the longest word of the list is not the word meant: these are cut as given
  static const _cuts = {
    '有时间': [1, 2],
    '没时间': [1, 2],
    '十分钟': [1, 2],
    '要不要': [1, 1, 1],
    '不一定': [1, 2],
    '人参加': [1, 2],
    '看中国': [1, 2],
    '看中文': [1, 2],
    '看中医': [1, 2],
    '这种植物': [1, 1, 2],
    '周一起': [2, 1],
    '不好不坏': [1, 1, 1, 1],
    '好学生': [1, 2],
    '要不断': [1, 2],
    '没收到': [1, 2],
    '没收尾': [1, 2],
    '一下午': [1, 2],
    '第一道': [1, 1, 1],
    '无人看管': [2, 2],
    '好不好': [1, 1, 1],
    '第一期': [1, 1, 1],
    '周一再': [2, 1],
    '人为了': [1, 2],
    '不要求': [1, 2],
    '不少年轻': [2, 2],
    '有时差': [1, 2],
    '地理解': [1, 2],
    '这种草药': [1, 1, 2],
    '得到处': [1, 2],
    '过时差': [1, 2],
    '不便宜': [1, 2],
    '第一时间': [1, 1, 2],
    '都会对': [1, 1, 1],
    '年都会': [1, 1, 1],
    '月都会': [1, 1, 1],
    '度都会': [1, 1, 1],
    '断都会': [1, 1, 1],
  };

  /// one-character verbs: 过 after them is said lightly (去过), and so is 不 before how it turns out (听不见)
  static const _verbs = '去来看吃喝听学见坐做说买卖住写问用想玩打试读走跑找拿搬站穿睡画唱跳开关教给带送认记帮等尝吵养爬摔养当干谈猜骑停修跟生受种还借丢提办想下请碰骂赶顾用装';
  static final _result = RegExp('(?:开|完|清|懂|动(?!物)|见(?!面)|到|起|住|下|着|了(?!解)|上|出|过|好|会|惯|得|进|回|够|干净|明白|通|对(?!不))');

  /// words of two characters that are verbs: 遇到过, 参加过 (but 一起过, 可是过了)
  static const _verbs2 = {
    '遇到', '迟到', '参加', '帮助', '工作', '出现', '研究', '拖欠', '接洽', '校对', '翻新', '失败', '回国', '发生', '经历', '见到', '听说', '学习', '练习', '准备',
    '考虑', '打算', '介绍', '联系', '告诉', '舒服', '旅行', '看见', '解决', '听见', '发现', '提到', '感到', '得到', '受到', '来到', '讨论', '检查', '合作', '使用',
  };

  static final _counts = RegExp(r'[一两二三四五六七八九十几多少百0-9]');

  /// a character's reading in most of the words that hold it
  late final Map<String, String> _char = () {
    final n = <String, Map<String, int>>{};
    for (final w in byHan.values) {
      if (w.s.length != w.h.length) continue;
      for (var i = 0; i < w.h.length; i++) {
        final m = n[w.h[i]] ??= {};
        // the easier the word, the more it says about the character's everyday reading; a neutral tone only when
        // there is nothing else
        m[w.s[i]] = (m[w.s[i]] ?? 0) + (tone(w.s[i]) == 5 || tone(w.s[i]) == 0 ? 1 : 10 + 3 * (6 - w.l).clamp(0, 6));
      }
    }
    return {
      for (final e in n.entries) e.key: (e.value.entries.toList()..sort((a, b) => b.value - a.value)).first.key.toLowerCase(),
    };
  }();

  /// the names known: hanzi → pinyin, the longest first (印度尼西亚 before 印度)
  static final Map<String, String> _names = () {
    final m = {
      ...castPinyin,
      for (final c in meCountries) c.zh: c.py,
      for (final d in meDefaultName.values) d.$1: d.$2,
      ..._more,
    };
    return {for (final k in m.keys.toList()..sort((a, b) => b.length - a.length)) k: m[k]!};
  }();

  /// a name standing at [i] ([own]: the learner's, first)
  (String, String)? _nameAt(String s, int i, (String, String)? own) {
    if (own != null && own.$1.isNotEmpty && s.startsWith(own.$1, i)) return own;
    for (final e in _names.entries) {
      if (s.startsWith(e.key, i)) return (e.key, e.value);
    }
    return null;
  }

  static final _syl = RegExp(
    '(?:[zcs]h|[bpmfdtnlgkhjqxrzcsyw])?[aeiouüāáǎàēéěèīíǐìōóǒòūúǔùǖǘǚǜ]+(?:(?:ng|n|r)(?![aeiouüāáǎàēéěèīíǐìōóǒòūúǔùǖǘǚǜ]))?',
    caseSensitive: false,
  );

  /// the syllables of a pinyin: Xiǎolù → Xiǎo, lù
  static List<String> syllables(String py) => [for (final m in _syl.allMatches(py)) m[0]!];

  static List<String> _nameSyl(String zh, String py) {
    // one syllable a character (点儿 is one for two), so a name cut in two pieces is read in both
    final s = syllables(py);
    if (s.length == zh.length) return s;
    if (s.isNotEmpty && s.length == zh.length - 1 && zh.endsWith('儿')) return [...s.take(s.length - 1), s.last.endsWith('r') ? s.last : '${s.last}r', ''];
    return [py, for (var i = 1; i < zh.length; i++) ''];
  }

  List<ReadBit> read(String s, {(String, String)? own}) {
    final out = <ReadBit>[];
    var i = 0;
    void word(int n) {
      final t = s.substring(i, i + n);
      final w = byHan[t];
      if (n == 1) {
        final p = _single(s, i, out) ?? w?.p.toLowerCase() ?? _char[t] ?? _rare[t] ?? t;
        out.add(ReadBit(t, p, [p]));
      } else {
        final p = w!.p.toLowerCase();
        out.add(ReadBit(t, _proper.contains(t) ? _cap(p) : p, [...w.s, for (var k = w.s.length; k < n; k++) '']));
      }
      i += n;
    }

    final m2 = others();
    bool verbBefore() => i > 0 && _verbs.contains(s[i - 1]);
    while (i < s.length) {
      if (!isHanzi(s[i])) {
        out.add(ReadBit(s[i], punct[s[i]] ?? s[i], const ['']));
        i++;
        continue;
      }
      if (_nameAt(s, i, own) case (final zh, final py)) {
        out.add(ReadBit(zh, py, _nameSyl(zh, py)));
        i += zh.length;
        continue;
      }
      final cut = _cuts.entries.where((e) => s.startsWith(e.key, i)).firstOrNull;
      if (cut != null && cut.value.every((n) => n > 0)) {
        for (final n in cut.value) {
          n == 1 || byHan.containsKey(s.substring(i, i + n)) ? word(n) : [for (var k = 0; k < n; k++) word(1)];
        }
        continue;
      }
      if (_family[s[i]] case final fam? when s.startsWith(_called, i + 1)) {
        out.add(ReadBit(s[i], fam, [fam]));
        i++;
        continue;
      }
      // 听不见, 吃不完: not the word 不见
      if (s[i] == '不' && verbBefore() && s[i - 1] != '还' && s.startsWith(_result, i + 1) && !(i + 2 < s.length && s[i - 1] == s[i + 1])) {
        out.add(const ReadBit('不', 'bu', ['bu']));
        i++;
        continue;
      }
      // 满不满意, 适不适合: not the word 不满
      if (s[i] == '不' && i > 0 && i + 1 < s.length && s[i - 1] == s[i + 1] && out.last.zh.length == 1) {
        out.add(const ReadBit('不', 'bu', ['bu']));
        i++;
        continue;
      }
      // 几个人, 一个人: a count, not the word 个人
      if (s.startsWith('个人', i) && i > 0 && _counts.hasMatch(s[i - 1])) {
        word(1);
        continue;
      }
      var n = maxLen < s.length - i ? maxLen : s.length - i;
      while (n > 1 && !byHan.containsKey(s.substring(i, i + n))) {
        n--;
      }
      if (_otherAt(m2, s, i, n) case final t? when n == 1 || !byHan.containsKey(s.substring(i + n, i + t.length))) {
        var py = m2[t]!.toLowerCase();
        // 不正当: a word of its own, said as in a line
        if (t[0] == '不' && py.startsWith('bù') && tone(syllables(py)[1]) == 4) py = 'bú${py.substring(2)}';
        final syl = syllables(py);
        out.add(ReadBit(t, py, syl.length == t.length ? syl : [py, for (var k = 1; k < t.length; k++) '']));
        i += t.length;
        continue;
      }
      word(n);
    }
    return _sandhi(out);
  }

  /// a character on its own whose reading hangs on its neighbours
  String? _single(String s, int i, List<ReadBit> before) {
    final prev = i > 0 ? s[i - 1] : '', next = i + 1 < s.length ? s[i + 1] : '';
    return switch (s[i]) {
      '空' when prev == '有' || prev == '没' => 'kòng',
      '过'
          when prev.isNotEmpty &&
              (_verbs.contains(prev) || before.isNotEmpty && _verbs2.contains(before.last.zh)) &&
              !_in('来去马街河桥年生节得着', next) =>
        'guo',
      '了' when prev == '得' && i > 1 && !'记觉值懂认晓'.contains(s[i - 2]) && (_verbs.contains(s[i - 2]) || s[i - 2] == '不') => 'liǎo',
      '得' when prev == '不' || next == '了' && _verbs.contains(prev) => 'de',
      '应' => prev == '回' || next == '求' ? 'yìng' : 'yīng',
      '待' => _in('了在得久着', next) ? 'dāi' : 'dài',
      '处' when next == '得' => 'chǔ',
      '片' when next == '子' => 'piān',
      '济' when next == '南' => 'jǐ',
      '了' when s.startsWith('没完没了', i - 3 < 0 ? 0 : i - 3) => 'liǎo',
      '看' when next == '管' => 'kān',
      '量' when _in('水购销', prev) => 'liàng',
      '血' when next == '糖' => 'xuè',
      '炸' when next == '了' => 'zhà',
      '卷' when _in('一两二三四五六七八九十几', prev) => 'juàn',
      '划' when s.startsWith('一条', i + 1) => 'huà',
      '得' when _in('都能共', prev) && _in('一两二三四五六七八九十', next) => 'dé',
      '扇' when _in('这那一两几三四每', prev) => 'shàn',
      '落' when next == '在' && RegExp('[把忘]').hasMatch(s) => 'là',
      '干' when _in('擦晒吹烤晾而面', prev) || next == '了' && s.contains('衣服') => 'gān',
      '调' when next == '小' || next == '大' => 'tiáo',
      '背' when RegExp('单词|课文|诗|台词').hasMatch(s) => 'bèi',
      '转' when RegExp('围着|绕着').hasMatch(s) => 'zhuàn',
      '数' when next == '一' || next == '数' || s.startsWith('了数', i + 1) || i > 1 && s.startsWith('数了', i - 2) || prev == '会' => 'shǔ',
      '尽' when next == '是' => 'jǐn',
      '冲' when _in('我你他她', next) => 'chòng',
      '行' when RegExp('写了[一两三几]\$').hasMatch(s.substring(0, i)) => 'háng',
      '吐' when prev == '想' => 'tù',
      '还' when _in('本利款钱清书完', next) || _in('要月年', prev) && _in('一两二三四五六七八九十', next) || _in('要没', prev) && !isHanzi(next) || s.startsWith('一次', i + 1) => 'huán',
      '重' when _in('写新做', next) => 'chóng',
      '啊' when !isHanzi(prev) && !isHanzi(next) && next.isNotEmpty => next == '？' ? 'á' : 'à',
      '地' when _in('上里下', next) && !s.startsWith('了', i + 2) || _in('把扫拖在块挖找等泥', prev) || _in('很太滑湿', next) || _in('一', prev) && !isHanzi(next) => 'dì',
      '着' when prev == '睡' && (_in('了以的就', next) || !isHanzi(next)) => 'zháo',
      '觉' when s.contains('睡') => 'jiào',
      '为' when _in('了别你我他她您', next) || prev == '是' && isHanzi(next) => 'wèi',
      '为' when _in('降融', prev) || next == '辅' => 'wéi',
      '为' when RegExp('(?:期|期限|时间)为\$').hasMatch(s.substring(0, i + 1)) || RegExp('(?:选|称|认|成(?![年功绩])|变|改|分|叫|当|评|解|(?<![所可])以)[^，。？！为要]{0,6}为\$').hasMatch(s.substring(0, i + 1)) => 'wéi',
      '场' when _in('雨雪病梦', next) || next == '大' && i + 2 < s.length && '雨雪病火'.contains(s[i + 2]) || s.startsWith('好几场雨', i - 2 < 0 ? 0 : i - 2) => 'cháng',
      '系' when _in('好上安鞋', next) => 'jì',
      '倒' when prev == '摔' || prev == '树' => 'dǎo',
      '还' when next == '你' || _in('我他她', next) && !s.startsWith('们', i + 2) && RegExp('^[一两三钱书]').hasMatch(s.substring(i + 2)) => 'huán',
      '还' when next == '给' && !RegExp('^给(?:了|每|(?:你|我|他|她|您)们?[做换带买打写送讲])').hasMatch(s.substring(i + 1)) || next == '给' && RegExp('[钱书]').hasMatch(s.substring(0, i)) || next == '多' || _in('年前', prev) && !isHanzi(next) => 'huán',
      '得' when _in('我你您他她们就还都也后又总', prev) && isHanzi(next) && !_in('了到奖出一很太真非不最更', next) => 'děi',
      '得' when prev == '是' && s.startsWith('还', i - 2 < 0 ? 0 : i - 2) || prev == '天' || i > 0 && !isHanzi(prev) && isHanzi(next) => 'děi',
      '得' when prev == '只' || next == '出' && RegExp('^(?:了|一|的|结)').hasMatch(s.substring(i + 2)) => 'dé',
      '只' when !_in('一两二三四五六七八九十百千这那哪几每', prev) => 'zhǐ',
      '假' when _in('天请放病次周月年', prev) => 'jià',
      '种' when _in('满菜树的在了花', next) && !_in('一两三这那哪几多各', prev) => 'zhòng',
      '长' when _in('大得胖高辈', next) || next == '越' && RegExp('^越[高大胖]').hasMatch(s.substring(i + 1)) => 'zhǎng',
      '了' when prev == '不' => 'liǎo',
      '着' when prev == '不' => 'zháo',
      '觉' when prev == '懒' => 'jiào',
      '调' when _in('低暗高', next) => 'tiáo',
      '相' when prev == '张' => 'xiàng',
      '谁' => 'shéi',
      _ => null,
    };
  }

  static const _twice = '看问尝等走帮试听说想坐歇找读写玩谈';
  static const _plain = {
    'ā': 'a', 'á': 'a', 'ǎ': 'a', 'à': 'a', 'ē': 'e', 'é': 'e', 'ě': 'e', 'è': 'e', 'ī': 'i', 'í': 'i', 'ǐ': 'i', 'ì': 'i',
    'ō': 'o', 'ó': 'o', 'ǒ': 'o', 'ò': 'o', 'ū': 'u', 'ú': 'u', 'ǔ': 'u', 'ù': 'u',
  };

  static bool _in(String set, String c) => c.isNotEmpty && set.contains(c);

  /// 一 and 不 standing alone
  static List<ReadBit> _sandhi(List<ReadBit> bits) {
    for (var i = 0; i < bits.length; i++) {
      final b = bits[i];
      // 从不放弃, 毫不后悔: 不 at the end of a word
      if (b.zh.length > 1 && b.zh.endsWith('不') && b.py.endsWith('bù') && i + 1 < bits.length && isHanzi(bits[i + 1].zh) && tone(bits[i + 1].syl.first) == 4) {
        bits[i] = ReadBit(b.zh, '${b.py.substring(0, b.py.length - 2)}bú', [...b.syl.take(b.syl.length - 1), 'bú']);
        continue;
      }
      // 看看, 问问: the second one is said lightly
      if (i > 0 && b.zh.length == 1 && b.zh == bits[i - 1].zh && _twice.contains(b.zh)) {
        final light = String.fromCharCodes([for (final c in b.py.runes) _plain[String.fromCharCode(c)]?.codeUnitAt(0) ?? c]);
        bits[i] = ReadBit(b.zh, light, [light]);
        continue;
      }
      if (b.zh != '一' && b.zh != '不' || b.py == 'bu') continue;
      final next = i + 1 < bits.length && isHanzi(bits[i + 1].zh) ? bits[i + 1] : null;
      final prev = i > 0 ? bits[i - 1] : null;
      final to = next == null ? 0 : tone(next.syl.first);
      String? py;
      if (b.zh == '不') {
        // A不A: said lightly
        final light = prev != null && next != null && next.zh.startsWith(prev.zh);
        py = light ? 'bu' : (to == 4 ? 'bú' : 'bù');
      } else if (next == null || prev != null &&
              ('第十百千零二三四五六七八九周之'.contains(prev.zh[prev.zh.length - 1]) ||
                  prev.zh.endsWith('星期') ||
                  prev.zh == '月' && !'百千万个'.contains(next.zh[0]) ||
                  next.zh == '日' ||
                  next.zh == '楼' ||
                  next.zh == '送' && i > 1 && bits[i - 2].zh != '再')) {
        py = 'yī';
      } else if (prev != null && prev.zh == next.zh && !(i > 1 && bits[i - 2].zh == '一')) {
        py = 'yi'; // 看一看, but 一个一个
      } else if (prev == null && next.zh == '是') {
        py = 'yī'; // 一是…, 二是…
      } else if (next.zh.startsWith('号') && '大小'.contains(prev?.zh[prev.zh.length - 1] ?? '.')) {
        py = 'yí'; // 大一号的鞋, not 一号
      } else if (next.zh.startsWith('点') && _clock(bits, i)) {
        py = 'yī'; // 下午一点, 一点三公斤
      } else if ('月号二三四五六七八九〇'.contains(next.zh[0]) || next.zh == '手' && i + 2 < bits.length && '货资房'.contains(bits[i + 2].zh[0])) {
        py = 'yī';
      } else {
        py = to == 4 || next.zh.startsWith('个') ? 'yí' : 'yì';
      }
      bits[i] = ReadBit(b.zh, py, [py]);
    }
    return bits;
  }

  /// 一点 is one o'clock (or one point …), not "a little"
  static bool _clock(List<ReadBit> bits, int i) {
    final a = [for (final b in bits.skip(i + 2).take(2)) b.zh].join(), b = [for (final x in bits.take(i)) x.zh].join();
    return RegExp('^(?:[一二三四五六七八九十半钟]|才)').hasMatch(a) || RegExp('(?:上午|中午|下午|晚上|早上|凌晨)\$').hasMatch(b);
  }

  static String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  /// the bits as one line, a capital after each full stop
  static String line(Iterable<ReadBit> bits, {bool capital = true}) {
    final b = StringBuffer();
    var start = capital;
    for (final x in bits) {
      final now = b.toString();
      if (!isHanzi(x.zh)) {
        if (x.zh == '＿' && now.isNotEmpty && !now.endsWith(' ') && !now.endsWith('＿')) b.write(' ');
        b.write(x.py);
        if (punct.containsKey(x.zh)) b.write(' ');
        if ('。？！'.contains(x.zh)) start = capital;
        if (x.zh == '＿') start = false; // the missing word starts the sentence
        continue;
      }
      if (now.isNotEmpty && !now.endsWith(' ') && !now.endsWith('“')) b.write(' ');
      b.write(start ? _cap(x.py) : x.py);
      start = false;
    }
    return b.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// the pinyin of each of [pieces], read in the sentence they make together
  List<String> ofPieces(List<String> pieces, {(String, String)? own}) {
    final bits = read(pieces.join(), own: own);
    final out = <String>[];
    var bi = 0, at = 0; // the bit, and the character inside it
    for (final p in pieces) {
      final part = <ReadBit>[];
      var left = p.length;
      while (left > 0 && bi < bits.length) {
        final b = bits[bi];
        final n = b.zh.length - at < left ? b.zh.length - at : left;
        part.add(n == b.zh.length ? b : ReadBit(b.zh.substring(at, at + n), b.syl.skip(at).take(n).join(), const []));
        at += n;
        left -= n;
        if (at >= b.zh.length) {
          at = 0;
          bi++;
        }
      }
      out.add(line(part, capital: false));
    }
    return out;
  }
}

final _marks = RegExp(r'[，。？！：；\s]+');
const _who = '(我们|你们|他们|她们|我|你|他|她)';
// (whole words only: 下个月初, 今年年底, 下周一, 最近几天 and 星期天气 are not cut)
// (十点左右, 九点前, 今天的 and 一点儿 are not cut: 十点我左右到家 is no Chinese, QA 29 Dec 2026)
const _when =
    '((?:今天|明天|昨天|前天|后天|(?:今年|去年|明年)(?!初|底|年)|现在|最近(?![一两几])|以前|小时候|每天|周末|[上下]周(?:[一二三四五六日末]|(?![一二三四五六日末]))|[上下]个?星期(?:[一二三四五六日]|天(?!气)|(?![一二三四五六天日]))|[上下]个月(?!初|底|中|末)|星期(?:[一二三四五六日]|天(?!气))|早上|上午|中午|下午|晚上|(?:[一两二三四五六七八九十]+点半?(?![刻多钟儿一两二三四五六七八九十])))+)(?!的|左右|[以之]?[前后])';
final _whoWhen = RegExp('^$_who$_when(.+)\$');
// (nor is 我 cut from 我妈妈, 我们 from 我们几个老同学)
final _whenWho = RegExp('^$_when$_who(?!的|家|几|两|俩|全|[爸妈哥姐弟妹爷奶]|朋友|同学|老师|公司)(.+)\$');

List<List<String>> _mixes(List<String> xs) => xs.length < 2
    ? [xs]
    : [
        for (var i = 0; i < xs.length; i++)
          for (final rest in _mixes([...xs.take(i), ...xs.skip(i + 1)])) [xs[i], ...rest],
      ];

/// a part that says something of its own about a person, and the word it says it with: 她[是]艾娜, 我们[是]同学
final _tells = RegExp('^(?:我们|你们|他们|她们|我|你|他|她)(?!好|呢|不|没)(.)');

/// a word that ties a part to the one before or after it, or asks or suggests something
final _tied = RegExp(
  '[先再就也还才又都却吗呢吧么]|然后|后来|最后|结果|因为|所以|虽然|但|可是|不过|如果|要是|只要|只有|除了|而|另外|其实|当然|为了|这|那|什么|哪|谁|几|多少',
);

/// the orders the tiles of [zh] may be put in and still say it: two statements about people the other way round
/// (我们是同学，她是艾娜), the time before or after the person (下午我们… / 我们下午…), the people of a list in any order.
/// Any other parts keep their order: 好，往前走，再往左走 or 虽然…但… said the other way round is another sentence or
/// none (QA, 29 Dec 2026)
Set<String> tileOrders(String zh) {
  final parts = zh.split(_marks).where((p) => p.isNotEmpty).toList();
  Set<String> one(String p) {
    if (p.contains('、')) {
      final xs = p.split('、');
      final and = xs.last.indexOf('和');
      final tail = and > 0 ? xs.last.substring(and) : '';
      if (and > 0) xs[xs.length - 1] = xs.last.substring(0, and);
      // (a list alone, 爸爸、妈妈、哥哥: inside a longer part, 会唱歌、跳舞, its ends hold other words)
      return xs.length > 4 || xs.any((x) => x.length > 3 || x.length != xs.first.length) ? {p.replaceAll('、', '')} : {for (final m in _mixes(xs)) '${m.join()}$tail'};
    }
    final m = _whoWhen.firstMatch(p) ?? _whenWho.firstMatch(p);
    return {p, if (m != null) '${m[2]}${m[1]}${m[3]}'};
  }

  // two of a kind only, 我喝茶，他喝咖啡: 他不理我，我跟他说话 is another story the other way round
  final free =
      parts.length <= 4 &&
      !zh.contains('？') &&
      parts.every((p) => _tells.hasMatch(p) && !_tied.hasMatch(p)) &&
      parts.map((p) => _tells.firstMatch(p)![1]).toSet().length == 1;
  var out = <String>{};
  for (final order in free ? _mixes(parts) : [parts]) {
    var made = {''};
    for (final p in order) {
      made = {for (final a in made) for (final b in one(p)) '$a$b'};
    }
    out = {...out, ...made};
  }
  return out;
}

final _anyMark = RegExp(r'[，。？！：；、,.?!\s]+');

/// [got], tiles in the order the learner put them, says [want]
bool sameOrder(String got, String want) {
  final g = got.replaceAll(_anyMark, '');
  return g.isNotEmpty && (g == want.replaceAll(_anyMark, '') || tileOrders(want).contains(g));
}
