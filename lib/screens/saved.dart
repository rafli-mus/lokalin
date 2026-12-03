import 'package:material_ui/material_ui.dart';

import '../data/store.dart';
import '../nav.dart';
import '../ui/widgets.dart';
import 'home.dart' show openUmkm;

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Disimpan')),
        body: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final l = store.favoriteList;
            if (l.isEmpty) {
              return EmptyState(
                icon: Icons.favorite_border_rounded,
                title: 'Belum ada yang disimpan',
                text: 'Ketuk ikon hati di UMKM yang kamu suka supaya mudah dicari lagi nanti.',
                action: FilledButton(onPressed: () => Nav.explore(), child: const Text('Jelajahi UMKM')),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              itemCount: l.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) => UmkmTile(l[i], onTap: () => openUmkm(context, l[i])),
            );
          },
        ),
      );
}
