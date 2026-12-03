import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'home.dart' show openUmkm;
import 'register.dart';

class MineScreen extends StatelessWidget {
  const MineScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Usahaku')),
        body: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            if (store.mine.isEmpty) {
              return EmptyState(
                icon: Icons.add_business_rounded,
                title: 'Daftarkan usahamu',
                text: 'Isi profil usaha, tambahkan katalog produk, dan biarkan pembeli di sekitarmu menemukanmu. Gratis.',
                action: FilledButton.icon(
                  onPressed: () => openRegister(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Daftarkan UMKM'),
                ),
              );
            }
            return ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 24), children: [
              for (final u in store.mine) ...[_MineCard(u), const SizedBox(height: 14)],
              OutlinedButton.icon(
                onPressed: () => openRegister(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Daftarkan usaha lain'),
              ),
            ]);
          },
        ),
      );
}

class _MineCard extends StatelessWidget {
  const _MineCard(this.u);
  final Umkm u;

  Future<void> _delete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus usaha ini?'),
        content: Text('${u.name} dan semua produknya akan dihapus dari Lokalin.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) store.remove(u);
  }

  @override
  Widget build(BuildContext context) {
    final pending = u.verify == Verify.pending;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          height: 86,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: Cover(category: u.category, seed: u.name.length)),
            Positioned(
              right: 12,
              top: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (pending)
                    SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(strokeWidth: 2, color: u.verify.color),
                    )
                  else
                    Icon(Icons.verified_rounded, size: 14, color: u.verify.color),
                  const SizedBox(width: 6),
                  Text(u.verify.label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: u.verify.color)),
                ]),
              ),
            ),
            Positioned(left: 16, bottom: -24, child: Logo(u, size: 52)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 32, 16, 6),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(u.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.ink)),
            const SizedBox(height: 2),
            Text('${u.category.label} · Kec. ${u.district} · ${u.products.length} produk',
                style: const TextStyle(fontSize: 13, color: AppColors.muted)),
            if (pending) ...[
              const SizedBox(height: 10),
              Text('Data sedang diperiksa. Biasanya selesai dalam beberapa saat, setelah itu usahamu muncul di pencarian.',
                  style: TextStyle(fontSize: 12.5, color: u.verify.color, height: 1.4)),
            ],
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
          child: Row(children: [
            TextButton.icon(
              onPressed: () => openUmkm(context, u),
              icon: const Icon(Icons.visibility_outlined, size: 18),
              label: const Text('Lihat'),
            ),
            TextButton.icon(
              onPressed: () => openRegister(context, edit: u),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Ubah'),
            ),
            const Spacer(),
            IconButton(
              tooltip: 'Hapus',
              onPressed: () => _delete(context),
              icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade700),
            ),
          ]),
        ),
      ]),
    );
  }
}
