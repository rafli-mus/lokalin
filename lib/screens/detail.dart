import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'register.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final u = store.byId(id);
          if (u == null) return Scaffold(appBar: AppBar(), body: const Center(child: Text('UMKM tidak ditemukan')));
          return Scaffold(
            body: CustomScrollView(slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 190,
                backgroundColor: u.category.color,
                foregroundColor: Colors.white,
                leading: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Material(
                    color: Colors.white.withValues(alpha: .92),
                    shape: const CircleBorder(),
                    child: const BackButton(color: AppColors.ink),
                  ),
                ),
                actions: [
                  if (!u.mine) Padding(padding: const EdgeInsets.only(right: 8), child: FavButton(u, onCover: true)),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Cover(
                    category: u.category,
                    seed: u.name.length,
                    child: Center(child: Icon(u.category.icon, size: 74, color: Colors.white.withValues(alpha: .28))),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: _Head(u)),
              if (u.mine) SliverToBoxAdapter(child: _OwnerBar(u)),
              SliverToBoxAdapter(
                child: SectionTitle('Katalog produk', action: '${u.products.length} item'),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 200,
                  ),
                  itemCount: u.products.length,
                  itemBuilder: (context, i) => _ProductCard(u, u.products[i]),
                ),
              ),
              SliverToBoxAdapter(child: _About(u)),
              SliverToBoxAdapter(child: SizedBox(height: MediaQuery.paddingOf(context).bottom + 96)),
            ]),
            bottomSheet: _ContactBar(u),
          );
        },
      );
}

class _Head extends StatelessWidget {
  const _Head(this.u);
  final Umkm u;

  @override
  Widget build(BuildContext context) => Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Logo(u, size: 60),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text.rich(
                  TextSpan(children: [
                    TextSpan(text: u.name),
                    if (u.verify == Verify.verified)
                      const WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Padding(padding: EdgeInsets.only(left: 5), child: VerifiedMark(size: 19)),
                      ),
                  ]),
                  style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: AppColors.ink, letterSpacing: -.4, height: 1.2),
                ),
                const SizedBox(height: 4),
                Text(u.tagline, style: const TextStyle(fontSize: 14, color: AppColors.muted, height: 1.35)),
              ]),
            ),
          ]),
          const SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            _Pill(icon: u.category.icon, text: u.category.label, color: u.category.color),
            _Pill(icon: Icons.place_rounded, text: 'Kec. ${u.district}', color: AppColors.muted),
            Rating(u),
          ]),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(16)),
            child: Row(children: [
              _Stat('${u.products.length}', 'Produk'),
              _divider(),
              _Stat('${u.since}', 'Berdiri'),
              _divider(),
              _Stat(u.hours.replaceAll(' ', ''), 'Jam buka'),
            ]),
          ),
        ]),
      );

  Widget _divider() => Container(width: 1, height: 30, color: AppColors.line);
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.text, required this.color});
  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: color.withValues(alpha: .09), borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: color)),
        ]),
      );
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(children: [
          FittedBox(
            child: Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.ink)),
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
        ]),
      );
}

class _OwnerBar extends StatelessWidget {
  const _OwnerBar(this.u);
  final Umkm u;

  @override
  Widget build(BuildContext context) {
    final pending = u.verify == Verify.pending;
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      decoration: BoxDecoration(
        color: u.verify.color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: u.verify.color.withValues(alpha: .25)),
      ),
      child: Row(children: [
        Icon(pending ? Icons.hourglass_top_rounded : Icons.verified_rounded, color: u.verify.color, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            pending ? 'Usahamu sedang diperiksa. Setelah lolos, usaha ini tampil di pencarian.' : 'Ini usahamu dan sudah tampil di direktori.',
            style: TextStyle(fontSize: 12.5, color: u.verify.color, fontWeight: FontWeight.w600, height: 1.35),
          ),
        ),
        TextButton(onPressed: () => openRegister(context, edit: u), child: const Text('Ubah')),
      ]),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard(this.u, this.p);
  final Umkm u;
  final Product p;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _showProduct(context, u, p),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              height: 104,
              width: double.infinity,
              color: u.category.color.withValues(alpha: .08),
              alignment: Alignment.center,
              child: Text(p.emoji, style: const TextStyle(fontSize: 46)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.ink, height: 1.3)),
                const SizedBox(height: 6),
                Text.rich(TextSpan(children: [
                  TextSpan(text: rupiah(p.price), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary)),
                  TextSpan(text: ' /${p.unit}', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                ]), style: const TextStyle(fontSize: 14)),
              ]),
            ),
          ]),
        ),
      );
}

void _showProduct(BuildContext context, Umkm u, Product p) => showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (c) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: u.category.color.withValues(alpha: .08), borderRadius: BorderRadius.circular(18)),
              child: Text(p.emoji, style: const TextStyle(fontSize: 38)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, height: 1.25)),
                const SizedBox(height: 4),
                Text('${rupiah(p.price)} / ${p.unit}',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.primary)),
              ]),
            ),
          ]),
          if (p.desc.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(p.desc, style: const TextStyle(color: AppColors.muted, height: 1.5)),
          ],
          const SizedBox(height: 6),
          Text('Dijual oleh ${u.name}', style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF1FA855)),
              onPressed: () {
                Navigator.pop(c);
                contactWhatsApp(context, u,
                    'Halo ${u.name}, saya lihat di Lokalin. Apakah ${p.name} (${rupiah(p.price)}/${p.unit}) masih tersedia?');
              },
              icon: const Icon(Icons.chat_rounded, size: 19),
              label: const Text('Tanya lewat WhatsApp'),
            ),
          ),
        ]),
      ),
    );

class _About extends StatelessWidget {
  const _About(this.u);
  final Umkm u;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionTitle('Tentang usaha'),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(u.about, style: const TextStyle(height: 1.55, color: AppColors.ink, fontSize: 14)),
            const SizedBox(height: 14),
            const Divider(height: 1),
            _row(Icons.person_outline_rounded, 'Pemilik', u.owner),
            _row(Icons.schedule_rounded, 'Jam buka', '${u.hours} WIB'),
            _row(Icons.place_outlined, 'Alamat', '${u.address}, Kec. ${u.district}, Banyuwangi',
                onTap: () => openMaps(u), trailing: 'Peta'),
            if (u.instagram.isNotEmpty)
              _row(Icons.camera_alt_outlined, 'Instagram', '@${u.instagram.replaceAll('@', '')}',
                  onTap: () => openInstagram(u), trailing: 'Buka'),
            _row(Icons.event_available_outlined, 'Di Lokalin', joinedLabel(u.createdAt)),
          ]),
        ),
      ]);

  Widget _row(IconData icon, String label, String value, {VoidCallback? onTap, String? trailing}) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, size: 20, color: AppColors.muted),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.ink, height: 1.35)),
              ]),
            ),
            if (trailing != null)
              Text(trailing, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 13)),
          ]),
        ),
      );
}

class _ContactBar extends StatelessWidget {
  const _ContactBar(this.u);
  final Umkm u;

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + MediaQuery.paddingOf(context).bottom),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: Row(children: [
          SizedBox(
            width: 52,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () => openMaps(u),
              child: const Icon(Icons.map_outlined),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF1FA855)),
              onPressed: () => contactWhatsApp(context, u, 'Halo ${u.name}, saya lihat usaha Anda di Lokalin. Boleh tanya-tanya produknya?'),
              icon: const Icon(Icons.chat_rounded, size: 19),
              label: const Text('Hubungi via WhatsApp'),
            ),
          ),
        ]),
      );
}
