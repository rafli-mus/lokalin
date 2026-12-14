import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lokalin/data/models.dart';
import 'package:lokalin/data/store.dart';
import 'package:lokalin/main.dart';
import 'package:lokalin/screens/splash.dart';
import 'package:lokalin/ui/widgets.dart' show waNumber;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await initializeDateFormatting('id');
    await store.load();
  });

  test('pencarian mencocokkan nama produk dan kategori', () {
    expect(store.search(q: 'kopi').map((u) => u.name), contains('Kopi Lereng Ijen'));
    expect(store.search(q: 'gajah oling').single.name, 'Batik Sekar Oling');
    expect(store.search(cat: Category.batik).length, 2);
    expect(store.search(q: 'tidakada123'), isEmpty);
    final murah = store.search(sort: 'murah');
    expect(murah.first.minPrice <= murah.last.minPrice, isTrue);
  });

  testWidgets('daftar UMKM dari awal sampai terverifikasi', (t) async {
    t.view.physicalSize = const Size(1080, 2400);
    t.view.devicePixelRatio = 2.6;
    addTearDown(t.view.reset);

    await t.pumpWidget(const LokalinApp());
    expect(find.byType(SplashScreen), findsOneWidget); // layar pembuka
    // logo dimuat dulu (butuh waktu nyata), baru animasi pembuka berjalan
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 300)));
    await t.pump();
    await t.pump(const Duration(milliseconds: 2100));
    await t.pumpAndSettle();
    await t.tap(find.text('Usahaku'));
    await t.pumpAndSettle();
    await t.tap(find.text('Daftarkan UMKM'));
    await t.pumpAndSettle();

    // Langkah 1
    final f = find.byType(TextField);
    await t.enterText(f.at(0), 'Tenun Ikat Mbak Sari');
    await t.enterText(f.at(1), 'Sari');
    await t.tap(find.text('Kerajinan'));
    await t.enterText(f.at(2), 'Tenun ikat warna alam');
    await t.enterText(f.at(3), 'Kain tenun ikat dikerjakan dengan alat tenun bukan mesin.');
    await t.scrollUntilVisible(find.text('Tahun berdiri'), 300, scrollable: find.descendant(of: find.byKey(const ValueKey('form-page')), matching: find.byType(Scrollable)).first);
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).last, '2019');
    await t.tap(find.text('Lanjut'));
    await t.pumpAndSettle();
    expect(find.text('Langkah 2 dari 4 · Lokasi & kontak'), findsOneWidget);

    // Langkah 2
    await t.enterText(find.byType(TextField).at(0), 'Jl. Melati 3');
    await t.pumpAndSettle();
    // ketuk kotak dropdown-nya (teks hint sendiri tidak menerima ketukan)
    final kecamatan = find.byType(DropdownButtonFormField<String>);
    await t.ensureVisible(kecamatan);
    await t.pumpAndSettle();
    await t.tap(kecamatan);
    await t.pumpAndSettle();
    await t.tap(find.text('Glagah').last);
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).at(1), '0812 3456 7890');
    await t.pumpAndSettle();
    await t.tap(find.text('Lanjut'));
    await t.pumpAndSettle();

    // Langkah 3: tanpa produk harus ditolak
    await t.tap(find.text('Lanjut'));
    await t.pumpAndSettle();
    expect(find.text('Tambahkan minimal 1 produk'), findsOneWidget);
    await t.tap(find.text('Tambah produk'));
    await t.pumpAndSettle();
    final pf = find.byType(TextField);
    await t.enterText(pf.at(pf.evaluate().length - 4), 'Selendang Tenun');
    await t.enterText(pf.at(pf.evaluate().length - 3), '185000');
    await t.tap(find.text('Simpan produk'));
    await t.pumpAndSettle();
    expect(find.text('Selendang Tenun'), findsOneWidget);
    await t.tap(find.text('Lanjut'));
    await t.pumpAndSettle();

    // Langkah 4
    expect(find.textContaining('Rp185.000'), findsWidgets);
    await t.scrollUntilVisible(find.byType(Checkbox), 300, scrollable: find.descendant(of: find.byKey(const ValueKey('form-page')), matching: find.byType(Scrollable)).first);
    await t.pumpAndSettle();
    ScaffoldMessenger.of(t.element(find.byType(Checkbox))).clearSnackBars();
    await t.pumpAndSettle();
    await t.tap(find.byType(Checkbox));
    await t.pump();
    await t.tap(find.text('Kirim pendaftaran'));
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Pendaftaran terkirim'), findsOneWidget);
    await t.tap(find.text('Lihat status'));
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 200)); // ada indikator berputar, jadi tidak bisa pumpAndSettle
    }

    final u = store.mine.single;
    expect(u.verify, Verify.pending);
    expect(u.district, 'Glagah');
    expect(store.search(q: 'tenun'), isEmpty); // belum tampil sebelum verifikasi
    expect(find.text('Menunggu verifikasi'), findsOneWidget);

    await t.pump(const Duration(seconds: 9));
    await t.pump(const Duration(milliseconds: 300));
    expect(u.verify, Verify.verified);
    expect(find.text('Terverifikasi'), findsOneWidget);
    expect(store.search(q: 'tenun').single.name, 'Tenun Ikat Mbak Sari');
    expect(waNumber(u.phone), '6281234567890');
  });
}
