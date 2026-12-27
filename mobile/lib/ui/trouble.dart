/// When something breaks: a page that says so and leads back, in place of Flutter's empty grey box (a release build draws
/// nothing else), and the page of a start that did not work, with a button that tries again. Both stand on their own: they
/// use no theme, no texts of the app and nothing else that may be the very thing that broke.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/speaking_i18n.dart' show spkText;
import 'shell.dart' show navKey;

/// set in main() only: the tests keep Flutter's red page, so a broken screen still fails them
void useTroubleBox() => ErrorWidget.builder = (_) => const TroubleBox();

const _paper = Color(0xfff7f2ed), _ink = Color(0xff2b2320), _soft = Color(0xff5f5450), _red = Color(0xffa8341f);

String _lang() {
  try {
    return app.lang;
  } catch (_) {
    return phoneLang();
  }
}

/// the phone's language among the app's four (the app itself may not be up)
String phoneLang() {
  for (final l in WidgetsBinding.instance.platformDispatcher.locales) {
    final c = l.languageCode == 'in' ? 'id' : l.languageCode;
    if (const {'id', 'en', 'th', 'vi'}.contains(c)) return c;
  }
  return 'en';
}

/// out of what broke: every page and sheet over the screen closes, Home opens
void troubleHome() {
  try {
    app.backHook = null;
    app.inExam = false;
    navKey.currentState?.popUntil((r) => r.isFirst);
    app.go('home');
  } catch (e) {
    debugPrint('back from a broken page: $e');
  }
}

class _Say extends StatelessWidget {
  final String title, body, button;
  final VoidCallback? onTap;
  const _Say({required this.title, required this.body, required this.button, required this.onTap});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 300,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, textAlign: TextAlign.center, style: _style(20, FontWeight.w700, _ink)),
        const SizedBox(height: 8),
        Text(body, textAlign: TextAlign.center, style: _style(16, FontWeight.w400, _soft)),
        const SizedBox(height: 20),
        Semantics(
          button: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 52),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(color: onTap == null ? _soft : _red, borderRadius: BorderRadius.circular(26)),
              child: Text(button, textAlign: TextAlign.center, style: _style(16, FontWeight.w700, const Color(0xffffffff))),
            ),
          ),
        ),
      ],
    ),
  );

  static TextStyle _style(double size, FontWeight w, Color c) => TextStyle(
    fontFamily: 'Hanken',
    fontSize: size,
    fontWeight: w,
    color: c,
    height: 1.4,
    decoration: TextDecoration.none,
  );
}

/// stands where the broken piece stood, whatever its room (a row of a list or the whole screen): it shrinks to fit
class TroubleBox extends StatelessWidget {
  const TroubleBox({super.key});
  @override
  Widget build(BuildContext context) {
    final l = _lang();
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: _paper,
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: _Say(
                title: spkText(l, 'Bagian ini gagal dibuka', 'This part didn’t open', 'ส่วนนี้เปิดไม่ได้', 'Phần này không mở được'),
                body: spkText(
                  l,
                  'Kemajuanmu tetap tersimpan. Kembali ke beranda, lalu coba lagi.',
                  'Your progress is still saved. Go back home, then try again.',
                  'ความคืบหน้าของคุณยังอยู่ กลับหน้าแรกแล้วลองอีกครั้ง',
                  'Tiến độ của bạn vẫn được lưu. Về trang chủ rồi thử lại nhé.',
                ),
                button: spkText(l, 'Ke beranda', 'Go home', 'กลับหน้าแรก', 'Về trang chủ'),
                onTap: troubleHome,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// the app could not start: says so, tries again on a tap
class BootFail extends StatefulWidget {
  final Future<void> Function() retry;
  const BootFail({super.key, required this.retry});
  @override
  State<BootFail> createState() => _BootFailState();
}

class _BootFailState extends State<BootFail> {
  bool _busy = false;

  Future<void> _again() async {
    setState(() => _busy = true);
    await widget.retry();
    // (it worked = this page is gone)
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = phoneLang();
    return Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery.fromView(
        view: View.of(context),
        child: ColoredBox(
          color: _paper,
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: _Say(
                  title: spkText(l, 'Huhu Chinese gagal dibuka', 'Huhu Chinese didn’t open', 'เปิด Huhu Chinese ไม่ได้', 'Không mở được Huhu Chinese'),
                  body: spkText(
                    l,
                    'Coba sekali lagi. Kalau masih gagal, tutup beberapa aplikasi lain dulu. Jangan hapus aplikasinya, supaya kemajuanmu tidak hilang.',
                    'Try once more. If it still fails, close a few other apps first. Don’t uninstall the app, so your progress isn’t lost.',
                    'ลองอีกครั้ง ถ้ายังไม่ได้ ให้ปิดแอปอื่นบางแอปก่อน อย่าลบแอปนี้ ไม่อย่างนั้นความคืบหน้าจะหาย',
                    'Hãy thử lại lần nữa. Nếu vẫn không được, hãy đóng bớt ứng dụng khác. Đừng gỡ ứng dụng để không mất tiến độ.',
                  ),
                  button: _busy
                      ? spkText(l, 'Membuka…', 'Opening…', 'กำลังเปิด…', 'Đang mở…')
                      : spkText(l, 'Coba lagi', 'Try again', 'ลองอีกครั้ง', 'Thử lại'),
                  onTap: _busy ? null : () => unawaited(_again()),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
