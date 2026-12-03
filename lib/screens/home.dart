import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../nav.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'detail.dart';
import 'register.dart';

void openUmkm(BuildContext context, Umkm u) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailScreen(id: u.id)));

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final featured = store.featured;
          final newest = store.newest;
          return CustomScrollView(slivers: [
            SliverToBoxAdapter(child: _Header(total: store.directory.length)),
            const SliverToBoxAdapter(child: SectionTitle('Kategori')),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 108,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: Category.values.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, i) => _CategoryButton(Category.values[i]),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SectionTitle('Pilihan minggu ini', action: 'Lihat semua', onAction: () => Nav.explore()),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 236,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: featured.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 14),
                  itemBuilder: (context, i) => _FeaturedCard(featured[i]),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: _RegisterBanner()),
            const SliverToBoxAdapter(child: SectionTitle('Baru bergabung')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              sliver: SliverList.separated(
                itemCount: newest.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) => UmkmTile(newest[i], onTap: () => openUmkm(context, newest[i])),
              ),
            ),
          ]);
        },
      );
}

class _Header extends StatelessWidget {
  const _Header({required this.total});
  final int total;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Container(
      padding: EdgeInsets.fromLTRB(20, top + 18, 20, 22),
      decoration: const BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Stack(children: [
        Positioned(
          right: -30,
          top: -20,
          child: Opacity(
            opacity: .32,
            child: SizedBox(
              width: 170,
              height: 120,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(60),
                child: const Cover(category: Category.batik, seed: 2),
              ),
            ),
          ),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 9),
            const Text('lokalin',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -.6)),
          ]),
          const SizedBox(height: 22),
          const Text('Temukan produk\nUMKM di sekitarmu',
              style: TextStyle(color: Colors.white, fontSize: 26, height: 1.15, fontWeight: FontWeight.w800, letterSpacing: -.6)),
          const SizedBox(height: 8),
          Text('$total usaha lokal Banyuwangi sudah terdaftar',
              style: TextStyle(color: Colors.white.withValues(alpha: .65), fontSize: 13.5)),
          const SizedBox(height: 18),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => Nav.explore(focus: true),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                child: Row(children: [
                  Icon(Icons.search_rounded, color: AppColors.muted),
                  SizedBox(width: 10),
                  Expanded(child: Text('Cari batik, kopi, keripik…', style: TextStyle(color: AppColors.muted, fontSize: 14.5))),
                ]),
              ),
            ),
          ),
        ]),
      ]),
    );
  }
}

class _CategoryButton extends StatelessWidget {
  const _CategoryButton(this.c);
  final Category c;

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Nav.explore(category: c),
        child: SizedBox(
          width: 74,
          child: Column(children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: c.color.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(c.icon, color: c.color, size: 26),
            ),
            const SizedBox(height: 7),
            Text(c.label.split(' ').first,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.ink)),
            Text('${store.countIn(c)} usaha', maxLines: 1, overflow: TextOverflow.clip, style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
          ]),
        ),
      );
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard(this.u);
  final Umkm u;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 236,
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => openUmkm(context, u),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                height: 116,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(child: Cover(category: u.category, seed: u.name.length)),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: .92), borderRadius: BorderRadius.circular(20)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(u.category.icon, size: 13, color: u.category.color),
                        const SizedBox(width: 4),
                        Text(u.category.label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: u.category.color)),
                      ]),
                    ),
                  ),
                  Positioned(right: 8, top: 8, child: FavButton(u, onCover: true)),
                  Positioned(left: 12, bottom: -22, child: Logo(u, size: 46)),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 28, 14, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Flexible(
                      child: Text(u.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ink)),
                    ),
                    const SizedBox(width: 4),
                    const VerifiedMark(size: 15),
                  ]),
                  const SizedBox(height: 3),
                  Text(u.tagline,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
                  const SizedBox(height: 8),
                  Row(children: [
                    Rating(u, small: true),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(u.district,
                          textAlign: TextAlign.end,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                    ),
                  ]),
                ]),
              ),
            ]),
          ),
        ),
      );
}

class _RegisterBanner extends StatelessWidget {
  const _RegisterBanner();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Cover(
            category: Category.batik,
            seed: 7,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Punya usaha sendiri?',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text('Daftarkan gratis, pasang katalog produk, dan terima pesanan lewat WhatsApp.',
                        style: TextStyle(color: Colors.white.withValues(alpha: .85), fontSize: 13, height: 1.4)),
                    const SizedBox(height: 14),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primaryDark,
                        minimumSize: const Size(0, 42),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                      ),
                      onPressed: () => openRegister(context),
                      child: const Text('Daftarkan UMKM'),
                    ),
                  ]),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.storefront_rounded, size: 64, color: Colors.white24),
              ]),
            ),
          ),
        ),
      );
}
