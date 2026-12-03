import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../ui/stage_gate.dart';

import '../ui/theme.dart';

/// Layar pembuka LOKALIN: motif batik kawung muncul beriak dari tengah,
/// logo toko jatuh lalu memantul, nama "lokalin" muncul huruf demi huruf.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.next});
  final Widget next;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1700));
  late final _ripple = CurvedAnimation(parent: _c, curve: const Interval(0, .55, curve: Curves.easeOut));
  late final _drop = CurvedAnimation(parent: _c, curve: const Interval(.12, .55, curve: Curves.bounceOut));
  late final _type = CurvedAnimation(parent: _c, curve: const Interval(.5, .8));
  late final _tag = CurvedAnimation(parent: _c, curve: const Interval(.78, 1, curve: Curves.easeOut));
  bool _started = false;

  static const _name = 'lokalin';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // tunggu logo siap DAN demo terlihat di layar (di portofolio demo dimuat lebih awal)
    Future.wait([precacheImage(const AssetImage('assets/images/logo_mark.png'), context), waitForStage()]).whenComplete(() {
      if (!mounted) return;
      _c.forward();
      Future.delayed(const Duration(milliseconds: 2000), _go);
    });
  }

  void _go() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (_, _, _) => widget.next,
      transitionsBuilder: (_, a, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
        child: child,
      ),
    ));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: AppColors.primary,
          body: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final shown = (_name.length * _type.value).floor();
              return Stack(children: [
                Positioned.fill(child: CustomPaint(painter: _KawungRipple(_ripple.value))),
                Center(
                  child: Transform.translate(
                    offset: Offset(0, -40 - 320 * (1 - _drop.value)),
                    child: Opacity(
                      opacity: _c.value == 0 ? 0 : 1,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .2), blurRadius: 22, offset: const Offset(0, 10))],
                        ),
                        child: Image.asset('assets/images/logo_mark.png', width: 92, height: 92),
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Transform.translate(
                    offset: const Offset(0, 50),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      // tiap huruf muncul bergantian, lebar tetap supaya teks tidak bergeser
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        for (var i = 0; i < _name.length; i++)
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 120),
                            opacity: i < shown ? 1 : 0,
                            child: AnimatedSlide(
                              duration: const Duration(milliseconds: 160),
                              offset: i < shown ? Offset.zero : const Offset(0, .35),
                              child: Text(_name[i],
                                  style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -.6)),
                            ),
                          ),
                      ]),
                      const SizedBox(height: 6),
                      Opacity(
                        opacity: _tag.value,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('Etalase UMKM lokal',
                              style: TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600, letterSpacing: .3)),
                        ),
                      ),
                    ]),
                  ),
                ),
              ]);
            },
          ),
        ),
      );
}

/// Motif kawung yang muncul beriak dari tengah layar ke tepi.
class _KawungRipple extends CustomPainter {
  _KawungRipple(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t == 0) return;
    const s = 46.0;
    final center = size.center(Offset.zero);
    final maxD = math.sqrt(size.width * size.width + size.height * size.height) / 2;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (var y = center.dy % s - s; y < size.height + s; y += s) {
      for (var x = center.dx % s - s; x < size.width + s; x += s) {
        final c = Offset(x, y);
        // ubin di dekat tengah muncul lebih dulu
        final k = ((t * 1.35 - (c - center).distance / maxD) / .35).clamp(0.0, 1.0);
        if (k == 0) continue;
        p.color = Colors.white.withValues(alpha: .13 * k);
        canvas.save();
        canvas.translate(c.dx, c.dy);
        canvas.scale(.4 + .6 * k);
        canvas.rotate((1 - k) * .8);
        for (var i = 0; i < 4; i++) {
          final a = i * math.pi / 2 + math.pi / 4;
          canvas.save();
          canvas.translate(math.cos(a) * 11, math.sin(a) * 11);
          canvas.rotate(a);
          canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 19, height: 11), p);
          canvas.restore();
        }
        canvas.drawCircle(Offset.zero, 2.2, Paint()..color = Colors.white.withValues(alpha: .16 * k));
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_KawungRipple old) => old.t != t;
}
