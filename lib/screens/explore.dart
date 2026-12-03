import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../nav.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'home.dart' show openUmkm;

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _q = TextEditingController();
  final _focus = FocusNode();
  Category? _cat;
  String? _district;
  String _sort = 'rating';

  static const _sorts = {'rating': 'Rating tertinggi', 'baru': 'Terbaru', 'murah': 'Harga termurah', 'nama': 'Nama A–Z'};

  @override
  void initState() {
    super.initState();
    Nav.exploreCategory.addListener(_onNav);
    Nav.exploreFocus.addListener(_onFocus);
  }

  void _onNav() => setState(() => _cat = Nav.exploreCategory.value as Category?);
  void _onFocus() => Future.delayed(const Duration(milliseconds: 80), () {
        if (mounted) _focus.requestFocus();
      });

  @override
  void dispose() {
    Nav.exploreCategory.removeListener(_onNav);
    Nav.exploreFocus.removeListener(_onFocus);
    _q.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _pickDistrict() async {
    final used = store.directory.map((u) => u.district).toSet();
    final list = districts.where(used.contains).toList();
    final r = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      builder: (c) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(c).height * .7),
        child: ListView(shrinkWrap: true, children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text('Pilih kecamatan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          ),
          ListTile(
            title: const Text('Semua kecamatan'),
            trailing: _district == null ? const Icon(Icons.check_rounded, color: AppColors.primary) : null,
            onTap: () => Navigator.pop(c, ''),
          ),
          for (final d in list)
            ListTile(
              title: Text(d),
              subtitle: Text('${store.directory.where((u) => u.district == d).length} usaha'),
              trailing: _district == d ? const Icon(Icons.check_rounded, color: AppColors.primary) : null,
              onTap: () => Navigator.pop(c, d),
            ),
        ]),
      ),
    );
    if (r != null) setState(() => _district = r.isEmpty ? null : r);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Jelajahi UMKM')),
        body: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final res = store.search(q: _q.text, cat: _cat, district: _district, sort: _sort);
            return Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                child: TextField(
                  controller: _q,
                  focusNode: _focus,
                  textInputAction: TextInputAction.search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Nama usaha, produk, atau kecamatan',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _q.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => setState(() => _q.clear()),
                          ),
                  ),
                ),
              ),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _chip('Semua', _cat == null, () => setState(() => _cat = null)),
                    for (final c in Category.values) _chip(c.label, _cat == c, () => setState(() => _cat = _cat == c ? null : c), icon: c.icon),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 12, 4),
                child: Row(children: [
                  Text('${res.length} usaha', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: _pickDistrict,
                    icon: const Icon(Icons.place_outlined, size: 18),
                    label: Text(_district ?? 'Semua lokasi'),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Urutkan',
                    initialValue: _sort,
                    onSelected: (v) => setState(() => _sort = v),
                    itemBuilder: (_) => [for (final e in _sorts.entries) PopupMenuItem(value: e.key, child: Text(e.value))],
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Row(children: [
                        const Icon(Icons.swap_vert_rounded, size: 18, color: AppColors.primary),
                        const SizedBox(width: 4),
                        Text(_sorts[_sort]!.split(' ').first,
                            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  ),
                ]),
              ),
              Expanded(
                child: res.isEmpty
                    ? EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'Belum ketemu',
                        text: 'Coba kata kunci lain atau hapus filter kategori dan lokasi.',
                        action: OutlinedButton(
                          onPressed: () => setState(() {
                            _q.clear();
                            _cat = null;
                            _district = null;
                          }),
                          child: const Text('Hapus semua filter'),
                        ),
                      )
                    : ListView.separated(
                        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                        itemCount: res.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, i) => UmkmTile(res[i], onTap: () => openUmkm(context, res[i])),
                      ),
              ),
            ]);
          },
        ),
      );

  Widget _chip(String label, bool on, VoidCallback onTap, {IconData? icon}) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: on,
          onSelected: (_) => onTap(),
          avatar: icon == null ? null : Icon(icon, size: 16, color: on ? Colors.white : AppColors.muted),
          labelStyle: TextStyle(fontWeight: FontWeight.w600, color: on ? Colors.white : AppColors.ink),
        ),
      );
}
