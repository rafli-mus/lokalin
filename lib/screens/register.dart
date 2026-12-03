import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../nav.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

void openRegister(BuildContext context, {Umkm? edit}) => Navigator.of(context).push(
      MaterialPageRoute(fullscreenDialog: true, builder: (_) => RegisterScreen(edit: edit)),
    );

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.edit});
  final Umkm? edit;
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static const _steps = ['Profil usaha', 'Lokasi & kontak', 'Katalog produk', 'Tinjau'];
  int _step = 0;
  bool _agree = false;
  bool _tried = false;

  final _name = TextEditingController();
  final _owner = TextEditingController();
  final _tagline = TextEditingController();
  final _about = TextEditingController();
  final _since = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final _ig = TextEditingController();
  Category? _cat;
  String? _district;
  TimeOfDay _open = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _close = const TimeOfDay(hour: 17, minute: 0);
  List<Product> _products = [];

  bool get _editing => widget.edit != null;

  @override
  void initState() {
    super.initState();
    final u = widget.edit;
    if (u != null) {
      _name.text = u.name;
      _owner.text = u.owner;
      _tagline.text = u.tagline;
      _about.text = u.about;
      _since.text = '${u.since}';
      _address.text = u.address;
      _phone.text = u.phone;
      _ig.text = u.instagram;
      _cat = u.category;
      _district = u.district;
      _products = u.products.map((p) => Product(name: p.name, price: p.price, unit: p.unit, desc: p.desc, emoji: p.emoji)).toList();
      final h = RegExp(r'(\d{2})\.(\d{2})').allMatches(u.hours).toList();
      if (h.length == 2) {
        _open = TimeOfDay(hour: int.parse(h[0][1]!), minute: int.parse(h[0][2]!));
        _close = TimeOfDay(hour: int.parse(h[1][1]!), minute: int.parse(h[1][2]!));
      }
      _agree = true;
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _owner, _tagline, _about, _since, _address, _phone, _ig]) {
      c.dispose();
    }
    super.dispose();
  }

  String _fmt(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}.${t.minute.toString().padLeft(2, '0')}';
  String get _hours => '${_fmt(_open)} – ${_fmt(_close)}';

  /// Pesan kesalahan untuk langkah tertentu (null = valid).
  String? _problem(int step) {
    switch (step) {
      case 0:
        if (_name.text.trim().length < 3) return 'Nama usaha minimal 3 huruf';
        if (_owner.text.trim().isEmpty) return 'Nama pemilik belum diisi';
        if (_cat == null) return 'Pilih kategori usaha';
        if (_tagline.text.trim().isEmpty) return 'Tulis deskripsi singkat';
        if (_about.text.trim().length < 20) return 'Cerita tentang usaha minimal 20 huruf';
        final y = int.tryParse(_since.text);
        if (y == null || y < 1950 || y > DateTime.now().year) return 'Tahun berdiri tidak valid';
      case 1:
        if (_address.text.trim().isEmpty) return 'Alamat belum diisi';
        if (_district == null) return 'Pilih kecamatan';
        if (waNumber(_phone.text).length < 10) return 'Nomor WhatsApp belum benar';
      case 2:
        if (_products.isEmpty) return 'Tambahkan minimal 1 produk';
      case 3:
        if (!_agree) return 'Centang pernyataan di bawah dulu';
    }
    return null;
  }

  void _next() {
    final p = _problem(_step);
    if (p != null) {
      setState(() => _tried = true);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(p)));
      return;
    }
    FocusScope.of(context).unfocus();
    if (_step < _steps.length - 1) {
      setState(() {
        _step++;
        _tried = false;
      });
    } else {
      _submit();
    }
  }

  void _back() => _step == 0 ? Navigator.pop(context) : setState(() => _step--);

  void _apply(Umkm u) {
    u
      ..name = _name.text.trim()
      ..owner = _owner.text.trim()
      ..category = _cat!
      ..tagline = _tagline.text.trim()
      ..about = _about.text.trim()
      ..since = int.parse(_since.text)
      ..address = _address.text.trim()
      ..district = _district!
      ..phone = _phone.text.trim()
      ..instagram = _ig.text.trim().replaceAll('@', '')
      ..hours = _hours
      ..products = _products;
  }

  Future<void> _submit() async {
    if (_editing) {
      _apply(widget.edit!);
      store.update(widget.edit!);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Perubahan disimpan')));
      return;
    }
    final u = Umkm(
      id: 'u${DateTime.now().millisecondsSinceEpoch}',
      name: '', owner: '', category: _cat!, tagline: '', about: '', address: '', district: '',
      phone: '', since: 0, products: const [], createdAt: DateTime.now(), verify: Verify.pending, mine: true,
    );
    _apply(u);
    store.register(u);
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (c) => AlertDialog(
        icon: const CircleAvatar(
          radius: 30,
          backgroundColor: Color(0xFFE7F6EC),
          child: Icon(Icons.check_rounded, size: 34, color: AppColors.green),
        ),
        title: const Text('Pendaftaran terkirim'),
        content: Text('${u.name} sedang kami periksa. Setelah terverifikasi, usahamu langsung muncul di halaman Jelajahi.',
            textAlign: TextAlign.center),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(c), child: const Text('Lihat status')),
        ],
      ),
    );
    if (!mounted) return;
    Nav.tab.value = 3;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: _step == 0,
        onPopInvokedWithResult: (did, _) {
          if (!did) _back();
        },
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(icon: Icon(_step == 0 ? Icons.close_rounded : Icons.arrow_back_rounded), onPressed: _back),
            title: Text(_editing ? 'Ubah data usaha' : 'Daftarkan UMKM'),
          ),
          body: Column(children: [
            _Progress(step: _step, steps: _steps),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (c, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(position: Tween(begin: const Offset(.04, 0), end: Offset.zero).animate(a), child: c),
                ),
                child: KeyedSubtree(key: ValueKey(_step), child: _body()),
              ),
            ),
          ]),
          bottomNavigationBar: Container(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + MediaQuery.paddingOf(context).bottom),
            decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppColors.line))),
            child: Row(children: [
              if (_step > 0) ...[
                Expanded(child: OutlinedButton(onPressed: _back, child: const Text('Kembali'))),
                const SizedBox(width: 12),
              ],
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: _next,
                  child: Text(_step < _steps.length - 1 ? 'Lanjut' : (_editing ? 'Simpan perubahan' : 'Kirim pendaftaran')),
                ),
              ),
            ]),
          ),
        ),
      );

  Widget _body() => switch (_step) {
        0 => _profile(),
        1 => _contact(),
        2 => _catalog(),
        _ => _review(),
      };

  Widget _page(List<Widget> children) => ListView(
        key: const ValueKey('form-page'),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: children,
      );

  Widget _field(String label, TextEditingController c,
          {String? hint, int lines = 1, TextInputType? type, List<TextInputFormatter>? fmt, Widget? prefix, String? helper, bool req = true}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _Label(label, req: req),
          TextField(
            controller: c,
            maxLines: lines,
            minLines: lines > 2 ? 3 : lines,
            keyboardType: type,
            inputFormatters: fmt,
            textCapitalization: type == null ? TextCapitalization.sentences : TextCapitalization.none,
            onChanged: (_) => _tried ? setState(() {}) : null,
            decoration: InputDecoration(
              hintText: hint,
              helperText: helper,
              prefixIcon: prefix,
              errorText: _tried && req && c.text.trim().isEmpty ? 'Wajib diisi' : null,
            ),
          ),
        ]),
      );

  Widget _profile() => _page([
        _intro('Kenalkan usahamu', 'Data ini tampil di halaman profil usaha dan dipakai di pencarian.'),
        _field('Nama usaha', _name, hint: 'contoh: Batik Sekar Oling'),
        _field('Nama pemilik', _owner, hint: 'contoh: Bu Endang'),
        const _Label('Kategori'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final c in Category.values)
            ChoiceChip(
              selected: _cat == c,
              onSelected: (_) => setState(() => _cat = c),
              avatar: Icon(c.icon, size: 16, color: _cat == c ? Colors.white : c.color),
              label: Text(c.label),
              labelStyle: TextStyle(fontWeight: FontWeight.w600, color: _cat == c ? Colors.white : AppColors.ink),
              side: BorderSide(color: _tried && _cat == null ? Colors.red.shade300 : AppColors.line),
            ),
        ]),
        const SizedBox(height: 20),
        _field('Deskripsi singkat', _tagline, hint: 'contoh: Batik tulis motif khas Banyuwangi'),
        _field('Cerita tentang usaha', _about, lines: 5, hint: 'Sejak kapan berdiri, apa yang membuat produkmu berbeda, bisa pesan khusus atau tidak…'),
        _field('Tahun berdiri', _since,
            hint: '${DateTime.now().year}', type: TextInputType.number, fmt: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)]),
      ]);

  Widget _contact() => _page([
        _intro('Di mana pembeli bisa menemukanmu?', 'Pembeli menghubungimu langsung lewat WhatsApp, tanpa perantara.'),
        _field('Alamat', _address, hint: 'Nama jalan, nomor, desa/kelurahan', lines: 2),
        const _Label('Kecamatan'),
        DropdownButtonFormField<String>(
          initialValue: _district,
          isExpanded: true,
          menuMaxHeight: 360,
          borderRadius: BorderRadius.circular(14),
          hint: const Text('Pilih kecamatan di Banyuwangi'),
          decoration: InputDecoration(errorText: _tried && _district == null ? 'Wajib dipilih' : null),
          items: [for (final d in districts) DropdownMenuItem(value: d, child: Text(d))],
          onChanged: (v) => setState(() => _district = v),
        ),
        const SizedBox(height: 16),
        _field('Nomor WhatsApp', _phone,
            hint: '0812 3456 7890',
            type: TextInputType.phone,
            fmt: [FilteringTextInputFormatter.allow(RegExp(r'[0-9 +\-]'))],
            prefix: const Icon(Icons.chat_outlined)),
        _field('Instagram', _ig, hint: 'namausaha', req: false, prefix: const Icon(Icons.alternate_email_rounded), type: TextInputType.text),
        const _Label('Jam buka'),
        Row(children: [
          Expanded(child: _timeButton('Buka', _open, (t) => _open = t)),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Text('–')),
          Expanded(child: _timeButton('Tutup', _close, (t) => _close = t)),
        ]),
      ]);

  Widget _timeButton(String label, TimeOfDay t, void Function(TimeOfDay) set) => OutlinedButton(
        style: OutlinedButton.styleFrom(backgroundColor: Colors.white),
        onPressed: () async {
          final r = await showTimePicker(
            context: context,
            initialTime: t,
            helpText: 'Jam $label'.toUpperCase(),
            builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true), child: child!),
          );
          if (r != null) setState(() => set(r));
        },
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.muted, fontWeight: FontWeight.w500)),
          Text(_fmt(t), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        ]),
      );

  Widget _catalog() => _page([
        _intro('Pasang katalog produk', 'Tambahkan produk atau layanan yang kamu jual beserta harganya.'),
        for (var i = 0; i < _products.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: ListTile(
                contentPadding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                leading: Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: AppColors.soft, borderRadius: BorderRadius.circular(12)),
                  child: Text(_products[i].emoji, style: const TextStyle(fontSize: 24)),
                ),
                title: Text(_products[i].name, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${rupiah(_products[i].price)} / ${_products[i].unit}'),
                onTap: () => _editProduct(i),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () => setState(() => _products.removeAt(i)),
                ),
              ),
            ),
          ),
        if (_products.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 28),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _tried ? Colors.red.shade300 : AppColors.line, width: 1.4),
            ),
            child: const Column(children: [
              Icon(Icons.inventory_2_outlined, size: 34, color: AppColors.muted),
              SizedBox(height: 8),
              Text('Belum ada produk', style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600)),
            ]),
          ),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(backgroundColor: Colors.white),
          onPressed: () => _editProduct(null),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Tambah produk'),
        ),
      ]);

  Future<void> _editProduct(int? i) async {
    final r = await showModalBottomSheet<Product>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => _ProductForm(initial: i == null ? null : _products[i], category: _cat),
    );
    if (r == null) return;
    setState(() => i == null ? _products.add(r) : _products[i] = r);
  }

  Widget _review() {
    final preview = Umkm(
      id: 'preview', name: _name.text.trim(), owner: _owner.text.trim(), category: _cat ?? Category.kuliner,
      tagline: _tagline.text.trim(), about: _about.text.trim(), address: _address.text.trim(),
      district: _district ?? '-', phone: _phone.text, since: int.tryParse(_since.text) ?? 0,
      products: _products, createdAt: DateTime.now(), verify: Verify.pending,
    );
    return _page([
      _intro('Cek lagi sebelum dikirim', 'Begini usahamu akan tampil di daftar pencarian.'),
      IgnorePointer(child: UmkmTile(preview, onTap: () {})),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
        child: Column(children: [
          _sum('Pemilik', preview.owner),
          _sum('Kategori', preview.category.label),
          _sum('Berdiri', '${preview.since}'),
          _sum('Alamat', '${preview.address}, Kec. ${preview.district}'),
          _sum('WhatsApp', _phone.text),
          if (_ig.text.trim().isNotEmpty) _sum('Instagram', '@${_ig.text.replaceAll('@', '').trim()}'),
          _sum('Jam buka', _hours),
          _sum('Produk', '${_products.length} item, mulai ${rupiah(preview.minPrice)}'),
        ]),
      ),
      const SizedBox(height: 12),
      CheckboxListTile(
        value: _agree,
        onChanged: (v) => setState(() => _agree = v ?? false),
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
        title: const Text('Data di atas benar dan usaha ini milik saya sendiri.', style: TextStyle(fontSize: 14, height: 1.4)),
      ),
    ]);
  }

  Widget _sum(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 92, child: Text(k, style: const TextStyle(color: AppColors.muted, fontSize: 13.5))),
          Expanded(child: Text(v, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5, height: 1.35))),
        ]),
      );

  Widget _intro(String title, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 20, top: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -.4, color: AppColors.ink)),
          const SizedBox(height: 6),
          Text(text, style: const TextStyle(color: AppColors.muted, height: 1.45)),
        ]),
      );
}

class _Label extends StatelessWidget {
  const _Label(this.text, {this.req = true});
  final String text;
  final bool req;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Text.rich(TextSpan(children: [
          TextSpan(text: text),
          if (!req) const TextSpan(text: '  (opsional)', style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w400)),
        ]), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: AppColors.ink)),
      );
}

class _Progress extends StatelessWidget {
  const _Progress({required this.step, required this.steps});
  final int step;
  final List<String> steps;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            for (var i = 0; i < steps.length; i++) ...[
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  height: 5,
                  decoration: BoxDecoration(
                    color: i <= step ? AppColors.primary : AppColors.line,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              if (i < steps.length - 1) const SizedBox(width: 6),
            ],
          ]),
          const SizedBox(height: 8),
          Text('Langkah ${step + 1} dari ${steps.length} · ${steps[step]}',
              style: const TextStyle(fontSize: 12.5, color: AppColors.muted, fontWeight: FontWeight.w600)),
        ]),
      );
}

const _emojis = ['📦', '🧵', '👕', '👗', '👜', '🧣', '🍪', '🍰', '🍱', '🍜', '🌶️', '🥤', '☕', '🍯', '🥬', '🐟', '🪵', '🧺', '🎁', '🎭', '🪡', '🧶', '✂️', '🛠️'];

class _ProductForm extends StatefulWidget {
  const _ProductForm({this.initial, this.category});
  final Product? initial;
  final Category? category;
  @override
  State<_ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<_ProductForm> {
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _price = TextEditingController(text: widget.initial == null ? '' : '${widget.initial!.price}');
  late final _unit = TextEditingController(text: widget.initial?.unit ?? 'pcs');
  late final _desc = TextEditingController(text: widget.initial?.desc);
  late String _emoji = widget.initial?.emoji ??
      switch (widget.category) {
        Category.batik => '🧵',
        Category.kuliner => '🍱',
        Category.kopi => '☕',
        Category.kerajinan => '🧺',
        Category.fashion => '👕',
        Category.tani => '🥬',
        Category.jasa => '🛠️',
        null => '📦',
      };
  bool _tried = false;

  @override
  void dispose() {
    for (final c in [_name, _price, _unit, _desc]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final price = int.tryParse(_price.text.replaceAll('.', '')) ?? 0;
    if (_name.text.trim().isEmpty || price <= 0 || _unit.text.trim().isEmpty) {
      setState(() => _tried = true);
      return;
    }
    Navigator.pop(
      context,
      Product(name: _name.text.trim(), price: price, unit: _unit.text.trim(), desc: _desc.text.trim(), emoji: _emoji),
    );
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.initial == null ? 'Tambah produk' : 'Ubah produk',
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            const _Label('Ikon'),
            SizedBox(
              height: 48,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                for (final e in _emojis)
                  GestureDetector(
                    onTap: () => setState(() => _emoji = e),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 46,
                      margin: const EdgeInsets.only(right: 6),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _emoji == e ? AppColors.soft : AppColors.bg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _emoji == e ? AppColors.primary : Colors.transparent, width: 1.6),
                      ),
                      child: Text(e, style: const TextStyle(fontSize: 22)),
                    ),
                  ),
              ]),
            ),
            const SizedBox(height: 16),
            const _Label('Nama produk'),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'contoh: Kain Batik Tulis',
                errorText: _tried && _name.text.trim().isEmpty ? 'Wajib diisi' : null,
              ),
            ),
            const SizedBox(height: 14),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                flex: 3,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const _Label('Harga'),
                  TextField(
                    controller: _price,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(9)],
                    decoration: InputDecoration(
                      prefixText: 'Rp ',
                      hintText: '50000',
                      errorText: _tried && (int.tryParse(_price.text) ?? 0) <= 0 ? 'Isi harga' : null,
                    ),
                  ),
                ]),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const _Label('Satuan'),
                  TextField(controller: _unit, decoration: const InputDecoration(hintText: 'pcs')),
                ]),
              ),
            ]),
            const SizedBox(height: 14),
            const _Label('Keterangan', req: false),
            TextField(
              controller: _desc,
              maxLines: 3,
              minLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'Ukuran, bahan, varian rasa…'),
            ),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: FilledButton(onPressed: _save, child: const Text('Simpan produk'))),
          ]),
        ),
      );
}
