/// The flat scenery's colours in each theme (Josh, 26-27 Dec 2026). HSK stands on red (jade in the jade themes), BCT on
/// blue: one exact value a world, the same on every screen.
library;

import 'package:flutter/painting.dart';

/// the one light colour on a ground: the main button, progress, the chosen tab's words
const cream = Color(0xFFFFF6EA);

Color _c(int v) => Color(0xFF000000 | v);

class FlatPal {
  final Color sky0, sky1, sky2, sky3; // Home's sky, top to horizon
  final Color ball, ballDot, ballLine; // the sun or moon that is the word orb
  final double ring;
  final Color hill1, hill2, hill3, ground; // far, middle, near, the HSK ground
  final Color city1, city2, city3, groundB; // the town's two rows, its hill, the BCT ground
  final Color path, num, numB; // the road, the numbers on its stones
  final Color hallWall, hallRoof;
  final Color win; // a lit window of the town
  final List<Color> tower; // the rank tower: wall, eaves, dark window, lit window
  final (Color, Color, Color, Color) lockH, lockB; // a building not reached yet
  final List<Color>? low; // the sky of the other screens where Home's would be too pale for its words
  const FlatPal({
    required this.sky0,
    required this.sky1,
    required this.sky2,
    required this.sky3,
    required this.ball,
    required this.ballDot,
    required this.ballLine,
    required this.ring,
    required this.hill1,
    required this.hill2,
    required this.hill3,
    required this.ground,
    required this.city1,
    required this.city2,
    required this.city3,
    required this.groundB,
    required this.path,
    required this.num,
    required this.numB,
    required this.hallWall,
    required this.hallRoof,
    required this.win,
    required this.tower,
    required this.lockH,
    required this.lockB,
    this.low,
  });

  (Color, Color, Color, Color) lock(bool bct) => bct ? lockB : lockH;

  /// the sky behind every screen but Home
  List<Color> get skyLow => low ?? [sky0, sky1, sky2, sky3];

  /// the pale sky behind a question on the light themes: tone colours and dark words read on all of it
  FlatPal pale() {
    Color w(Color c, double k) => Color.lerp(c, const Color(0xFFFFFFFF), k)!;
    final jade = identical(this, giok);
    return _pale[this] ??= FlatPal(
      // (jade's sky is deep: paler it would turn grey, so it has a clear morning of its own)
      sky0: jade ? _c(0xBFDEDA) : w(sky0, .58), sky1: jade ? _c(0xD0E8E0) : w(sky1, .6), //
      sky2: jade ? _c(0xE1F1E7) : w(sky2, .62), sky3: jade ? _c(0xEFF6EC) : w(sky3, .64),
      ball: ball, ballDot: ballDot, ballLine: ballLine, ring: ring,
      hill1: jade ? _c(0xB9DACD) : w(hill1, .42), hill2: jade ? _c(0x9ACBBB) : w(hill2, .42), hill3: w(hill3, .3), ground: ground,
      city1: w(city1, .5), city2: w(city2, .42), city3: w(city3, .3), groundB: groundB,
      path: path, num: num, numB: numB, hallWall: hallWall, hallRoof: hallRoof, win: win, tower: tower, lockH: lockH, lockB: lockB,
    );
  }

  static final _pale = Expando<FlatPal>('pale');

  static final _lockR = (_c(0xF3DCDA), _c(0xB9727A), _c(0x8E4E57), _c(0xF7E9DF));
  static final _lockBl = (_c(0xDFE2F2), _c(0x6F80B4), _c(0x4A5E96), _c(0xEEF0FA));
  static final _lockN = (_c(0xA79AC9), _c(0x7567A3), _c(0x2C2450), _c(0xC9BEE4));

  static final pagi = FlatPal(
    sky0: _c(0x9CB5D8), sky1: _c(0xC9BFD6), sky2: _c(0xE6CBCF), sky3: _c(0xF2D9CB), //
    ball: _c(0xFFEBD0), ballDot: _c(0xB9813A), ballLine: _c(0xD2A878), ring: .28,
    hill1: _c(0xE3C4C9), hill2: _c(0xCF9FA8), hill3: _c(0xB9727A), ground: _c(0xA8341F),
    city1: _c(0xCFC6DD), city2: _c(0xAEB0D3), city3: _c(0x7F90BF), groundB: _c(0x234F8C),
    path: cream, num: _c(0x8E3A3A), numB: _c(0x27406B), hallWall: _c(0x8E3A3A), hallRoof: _c(0xA8341F), win: _c(0xFFF3DC),
    tower: [_c(0xFFFDFB), _c(0x234F8C), _c(0xD5DBE8), _c(0xE9A63C)], lockH: _lockR, lockB: _lockBl,
  );
  static final sore = FlatPal(
    sky0: _c(0x93A9CE), sky1: _c(0xA995BC), sky2: _c(0xDDA399), sky3: _c(0xF6BC8C), //
    ball: _c(0xFFC591), ballDot: _c(0xA34E28), ballLine: _c(0xD08856), ring: .3,
    hill1: _c(0xD09AA0), hill2: _c(0xA8718F), hill3: _c(0x7D4570), ground: _c(0x8F2B35),
    city1: _c(0xC79CAE), city2: _c(0x9280A9), city3: _c(0x63659A), groundB: _c(0x27406F),
    path: _c(0xFFEFDC), num: _c(0x7D3350), numB: _c(0x27406B), hallWall: _c(0x6E2438), hallRoof: _c(0x8F2B35), win: _c(0xFFF3DC),
    tower: [_c(0xFFF7F0), _c(0x27406F), _c(0xD9D5E2), _c(0xF0A03C)], lockH: _lockR, lockB: _lockBl,
    // (its middle is dark for small words: a lighter evening over the pages)
    low: [_c(0xA6B8D8), _c(0xC2B0CC), _c(0xE6B8AE), _c(0xF6C9A0)],
  );
  static final giok = FlatPal(
    sky0: _c(0x1B4A4D), sky1: _c(0x2C6561), sky2: _c(0x4F857E), sky3: _c(0x9DBFB6), //
    ball: _c(0xF4E7C6), ballDot: _c(0xA9863F), ballLine: _c(0xCBB27A), ring: .2,
    hill1: _c(0x78A8A0), hill2: _c(0x54897F), hill3: _c(0x37706A), ground: _c(0x164F4B),
    city1: _c(0x7FA6AE), city2: _c(0x567F96), city3: _c(0x3A6289), groundB: _c(0x1F4274),
    path: _c(0xFBF3DC), num: _c(0x2A5F59), numB: _c(0x27406B), hallWall: _c(0x7A3A22), hallRoof: _c(0xE0B45E), win: _c(0xFFF3DC),
    tower: [_c(0xFBFDFB), _c(0x1F4274), _c(0xD0DDE0), _c(0xE3A93F)],
    lockH: (_c(0xDCEAE5), _c(0x5E8F86), _c(0x2F5F57), _c(0xEDF5F2)), lockB: _lockBl,
    low: [_c(0x1B4A4D), _c(0x235556), _c(0x2F6763), _c(0x447872)],
  );
  static final malam = FlatPal(
    sky0: _c(0x101630), sky1: _c(0x1C1B3D), sky2: _c(0x33264F), sky3: _c(0x4A3454), //
    ball: _c(0xF1DFB4), ballDot: _c(0xB98C3E), ballLine: _c(0xC6A15A), ring: .07,
    hill1: _c(0x4B3F74), hill2: _c(0x3B3060), hill3: _c(0x54284A), ground: _c(0x7E2A20),
    city1: _c(0x3A3E70), city2: _c(0x30386A), city3: _c(0x2C4B80), groundB: _c(0x1D4274),
    path: _c(0xF4DDB0), num: _c(0x5A2A35), numB: _c(0x27406B), hallWall: _c(0xE9C98E), hallRoof: _c(0xF0A48A), win: _c(0xFFD98F),
    tower: [_c(0x2C4A78), _c(0xF0B27A), _c(0x1D355B), _c(0xFFD98F)], lockH: _lockN, lockB: _lockN,
  );
  static final giokm = FlatPal(
    sky0: _c(0x0A2427), sky1: _c(0x113436), sky2: _c(0x1A4240), sky3: _c(0x27524C), //
    ball: _c(0xE3EBD3), ballDot: _c(0x7D8F52), ballLine: _c(0xA9B787), ring: .07,
    hill1: _c(0x2F645D), hill2: _c(0x245049), hill3: _c(0x1A3F3B), ground: _c(0x19594E),
    city1: _c(0x285261), city2: _c(0x20435A), city3: _c(0x1E4265), groundB: _c(0x1B4379),
    path: _c(0xF4DDB0), num: _c(0x1D4A43), numB: _c(0x27406B), hallWall: _c(0xE3EBD3), hallRoof: _c(0xDDB56E), win: _c(0xFFD98F),
    tower: [_c(0x25507A), _c(0xDDB56E), _c(0x173A4E), _c(0xFFD98F)],
    lockH: (_c(0x8FB8AF), _c(0x4E8479), _c(0x14332F), _c(0xB4D2CA)), lockB: _lockN,
  );
  static final hitam = FlatPal(
    sky0: _c(0x03040A), sky1: _c(0x0D0D24), sky2: _c(0x1D1738), sky3: _c(0x2E2140), //
    ball: _c(0xEAD7A8), ballDot: _c(0xA87E34), ballLine: _c(0xB8944F), ring: .06,
    hill1: _c(0x352C5C), hill2: _c(0x282049), hill3: _c(0x3E1A35), ground: _c(0x6B2118),
    city1: _c(0x282C5A), city2: _c(0x20274F), city3: _c(0x1F3866), groundB: _c(0x173765),
    path: _c(0xF4DDB0), num: _c(0x4A2230), numB: _c(0x27406B), hallWall: _c(0xE9C98E), hallRoof: _c(0xF0A48A), win: _c(0xFFD98F),
    tower: [_c(0x223F6B), _c(0xF0B27A), _c(0x152A4B), _c(0xFFD98F)], lockH: _lockN, lockB: _lockN,
  );

  static FlatPal of(String key) => switch (key) {
    'sore' => sore,
    'giok' => giok,
    'dark' => malam,
    'giokm' || 'giokb' => giokm,
    'black' => hitam,
    _ => pagi,
  };
}
