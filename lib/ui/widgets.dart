import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/models.dart';
import '../data/store.dart';
import 'theme.dart';

/// Sampul UMKM: gradien warna kategori + pola khas (kawung untuk batik, anyaman, dll.).
class Cover extends StatelessWidget {
  const Cover({super.key, required this.category, this.seed = 0, this.child});
  final Category category;
  final int seed;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = category.color;
    final hsl = HSLColor.fromColor(c);
    final light = hsl.withLightness((hsl.lightness + .14).clamp(0, .8)).toColor();
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [light, c, hsl.withLightness((hsl.lightness - .1).clamp(.05, 1)).toColor()],
        ),
      ),
      child: CustomPaint(
        painter: _PatternPainter(category.pattern, seed),
        child: child ?? const SizedBox.expand(),
      ),
    );
  }
}

class _PatternPainter extends CustomPainter {
  _PatternPainter(this.pattern, this.seed);
  final CoverPattern pattern;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: .16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final fill = Paint()..color = Colors.white.withValues(alpha: .13);
    final off = (seed % 5) * 6.0;
    switch (pattern) {
      case CoverPattern.kawung:
        const s = 34.0;
        for (var y = -s + off; y < size.height + s; y += s) {
          for (var x = -s + off; x < size.width + s; x += s) {
            final c = Offset(x, y);
            for (final a in [0.0, math.pi / 2, math.pi, math.pi * 1.5]) {
              canvas.save();
              canvas.translate(c.dx + math.cos(a + math.pi / 4) * 9, c.dy + math.sin(a + math.pi / 4) * 9);
              canvas.rotate(a + math.pi / 4);
              canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 15, height: 9), p);
              canvas.restore();
            }
            canvas.drawCircle(c, 2, fill);
          }
        }
      case CoverPattern.dots:
        const s = 18.0;
        var row = 0;
        for (var y = off; y < size.height + s; y += s, row++) {
          for (var x = (row.isOdd ? s / 2 : 0) + off; x < size.width + s; x += s) {
            canvas.drawCircle(Offset(x, y), 2.6, fill);
          }
        }
      case CoverPattern.waves:
        for (var y = off; y < size.height + 20; y += 16) {
          final path = Path()..moveTo(0, y);
          for (var x = 0.0; x <= size.width; x += 8) {
            path.lineTo(x, y + math.sin((x + seed * 13) / 18) * 5);
          }
          canvas.drawPath(path, p);
        }
      case CoverPattern.weave:
        const s = 22.0;
        for (var y = 0.0; y < size.height + s; y += s) {
          for (var x = 0.0; x < size.width + s; x += s) {
            final h = ((x + y) / s).round().isEven;
            final r = h
                ? Rect.fromLTWH(x + 2, y + 6, s - 4, s - 12)
                : Rect.fromLTWH(x + 6, y + 2, s - 12, s - 4);
            canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(3)), fill);
          }
        }
      case CoverPattern.diamonds:
        const s = 26.0;
        for (var y = -s + off; y < size.height + s; y += s) {
          for (var x = -s; x < size.width + s; x += s) {
            final path = Path()
              ..moveTo(x, y - 9)
              ..lineTo(x + 9, y)
              ..lineTo(x, y + 9)
              ..lineTo(x - 9, y)
              ..close();
            canvas.drawPath(path, p);
          }
        }
      case CoverPattern.leaves:
        const s = 30.0;
        var i = 0;
        for (var y = off; y < size.height + s; y += s) {
          for (var x = (i.isOdd ? s / 2 : 0.0); x < size.width + s; x += s) {
            canvas.save();
            canvas.translate(x, y);
            canvas.rotate(((x + y + seed) % 3 - 1) * .6);
            canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 16, height: 7), fill);
            canvas.restore();
          }
          i++;
        }
    }
  }

  @override
  bool shouldRepaint(_PatternPainter old) => old.pattern != pattern || old.seed != seed;
}

/// Logo bulat berisi inisial nama usaha.
class Logo extends StatelessWidget {
  const Logo(this.u, {super.key, this.size = 48});
  final Umkm u;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: size / 16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .12), blurRadius: 10, offset: const Offset(0, 3))],
        ),
        child: CircleAvatar(
          radius: size / 2,
          backgroundColor: u.category.color.withValues(alpha: .12),
          child: Text(u.initials,
              style: TextStyle(fontSize: size * .34, fontWeight: FontWeight.w800, color: u.category.color, letterSpacing: -.5)),
        ),
      );
}

class Rating extends StatelessWidget {
  const Rating(this.u, {super.key, this.small = false});
  final Umkm u;
  final bool small;

  @override
  Widget build(BuildContext context) {
    if (u.reviews == 0) {
      return Text('Baru', style: TextStyle(fontSize: small ? 12 : 13, fontWeight: FontWeight.w700, color: AppColors.primary));
    }
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.star_rounded, size: small ? 15 : 17, color: AppColors.star),
      const SizedBox(width: 2),
      Text(u.rating.toStringAsFixed(1).replaceAll('.', ','),
          style: TextStyle(fontSize: small ? 12 : 13, fontWeight: FontWeight.w700, color: AppColors.ink)),
      Text(' (${u.reviews})', style: TextStyle(fontSize: small ? 12 : 13, color: AppColors.muted)),
    ]);
  }
}

class VerifiedMark extends StatelessWidget {
  const VerifiedMark({super.key, this.size = 16});
  final double size;
  @override
  Widget build(BuildContext context) =>
      Icon(Icons.verified_rounded, size: size, color: const Color(0xFF1D9BF0));
}

class FavButton extends StatelessWidget {
  const FavButton(this.u, {super.key, this.onCover = false});
  final Umkm u;
  final bool onCover;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final on = store.isFav(u);
          return Material(
            color: onCover ? Colors.white.withValues(alpha: .92) : Colors.transparent,
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: on ? 'Hapus dari simpanan' : 'Simpan',
              visualDensity: VisualDensity.compact,
              onPressed: () {
                store.toggleFav(u);
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(
                    content: Text(on ? 'Dihapus dari simpanan' : '${u.name} disimpan'),
                    duration: const Duration(milliseconds: 1400),
                  ));
              },
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                child: Icon(on ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    key: ValueKey(on), color: on ? const Color(0xFFE0245E) : AppColors.ink, size: 21),
              ),
            ),
          );
        },
      );
}

/// Kartu daftar UMKM (horizontal, dipakai di hasil pencarian & simpanan).
class UmkmTile extends StatelessWidget {
  const UmkmTile(this.u, {super.key, required this.onTap});
  final Umkm u;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 84,
                  height: 84,
                  child: Cover(
                    category: u.category,
                    seed: u.name.length,
                    child: Center(child: Icon(u.category.icon, color: Colors.white, size: 30)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Flexible(
                      child: Text(u.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ink)),
                    ),
                    if (u.verify == Verify.verified) ...[const SizedBox(width: 4), const VerifiedMark(size: 15)],
                  ]),
                  const SizedBox(height: 3),
                  Text(u.tagline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
                  const SizedBox(height: 8),
                  Row(children: [
                    Rating(u, small: true),
                    const SizedBox(width: 8),
                    const Icon(Icons.place_rounded, size: 14, color: AppColors.muted),
                    const SizedBox(width: 2),
                    Flexible(
                      child: Text(u.district,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  Text('Mulai ${rupiahShort(u.minPrice)}',
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
                ]),
              ),
              FavButton(u),
            ]),
          ),
        ),
      );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.text, this.action});
  final IconData icon;
  final String title;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(color: AppColors.soft, shape: BoxShape.circle),
              child: Icon(icon, size: 38, color: AppColors.primary),
            ),
            const SizedBox(height: 18),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.ink)),
            const SizedBox(height: 6),
            Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: AppColors.muted, height: 1.45)),
            if (action != null) ...[const SizedBox(height: 20), action!],
          ]),
        ),
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 12, 10),
        child: Row(children: [
          Expanded(
            child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.ink, letterSpacing: -.2)),
          ),
          if (action != null)
            TextButton(onPressed: onAction, child: Text(action!, style: const TextStyle(fontWeight: FontWeight.w700))),
        ]),
      );
}

// ---- Kontak ----

String waNumber(String phone) {
  var d = phone.replaceAll(RegExp(r'\D'), '');
  if (d.startsWith('0')) d = '62${d.substring(1)}';
  if (d.startsWith('8')) d = '62$d';
  return d;
}

/// Membuka WhatsApp dengan pesan yang sudah diisi. Untuk data contoh,
/// nomornya tidak aktif, jadi pesannya hanya ditampilkan dan bisa disalin.
Future<void> contactWhatsApp(BuildContext context, Umkm u, String message) async {
  if (u.sample || waNumber(u.phone).length < 10) {
    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (c) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Ini data contoh', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          const Text('UMKM ini hanya contoh, jadi nomornya tidak aktif. Untuk UMKM sungguhan, tombol ini langsung membuka WhatsApp dengan pesan berikut:',
              style: TextStyle(color: AppColors.muted, height: 1.45)),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFFDCF8C6), borderRadius: BorderRadius.circular(14)),
            child: Text(message, style: const TextStyle(height: 1.45, color: AppColors.ink)),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: message));
                Navigator.pop(c);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pesan disalin')));
              },
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: const Text('Salin pesan'),
            ),
          ),
        ]),
      ),
    );
    return;
  }
  final uri = Uri.parse('https://wa.me/${waNumber(u.phone)}?text=${Uri.encodeComponent(message)}');
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

Future<void> openMaps(Umkm u) => launchUrl(
      Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent('${u.address}, ${u.district}, Banyuwangi')}'),
      mode: LaunchMode.externalApplication,
    );

Future<void> openInstagram(Umkm u) => launchUrl(
      Uri.parse('https://instagram.com/${u.instagram.replaceAll('@', '').trim()}'),
      mode: LaunchMode.externalApplication,
    );
