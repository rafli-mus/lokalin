import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'seed.dart';

/// Status aplikasi: daftar UMKM, favorit, dan UMKM milik pengguna.
/// Disimpan di perangkat (SharedPreferences), tanpa server.
class Store extends ChangeNotifier {
  static const _kMine = 'lokalin.mine';
  static const _kFav = 'lokalin.fav';

  late SharedPreferences _prefs;
  final List<Umkm> _samples = seedUmkm();
  final List<Umkm> mine = [];
  final Set<String> favorites = {};

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    try {
      final raw = _prefs.getString(_kMine);
      if (raw != null) {
        mine.addAll((jsonDecode(raw) as List).map((e) => Umkm.fromJson(e)));
      }
      favorites.addAll(_prefs.getStringList(_kFav) ?? const []);
    } catch (_) {
      // data rusak: mulai dari kosong
      mine.clear();
    }
    _verifyPending();
  }

  void _save() {
    _prefs.setString(_kMine, jsonEncode(mine.map((e) => e.toJson()).toList()));
    _prefs.setStringList(_kFav, favorites.toList());
  }

  /// Semua UMKM yang tampil di direktori (milik sendiri hanya jika sudah terverifikasi).
  List<Umkm> get directory => [
        ...mine.where((u) => u.verify == Verify.verified),
        ..._samples,
      ];

  Umkm? byId(String id) {
    for (final u in [...mine, ..._samples]) {
      if (u.id == id) return u;
    }
    return null;
  }

  List<Umkm> get featured {
    final l = directory.where((u) => u.reviews >= 50).toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));
    return l.take(6).toList();
  }

  List<Umkm> get newest =>
      (directory.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt))).take(5).toList();

  int countIn(Category c) => directory.where((u) => u.category == c).length;

  List<Umkm> search({String q = '', Category? cat, String? district, String sort = 'rating'}) {
    final words = q.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final l = directory.where((u) {
      if (cat != null && u.category != cat) return false;
      if (district != null && u.district != district) return false;
      if (words.isEmpty) return true;
      final hay = [u.name, u.tagline, u.owner, u.district, u.category.label, ...u.products.map((p) => p.name)]
          .join(' ')
          .toLowerCase();
      return words.every(hay.contains);
    }).toList();
    switch (sort) {
      case 'baru':
        l.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case 'nama':
        l.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      case 'murah':
        l.sort((a, b) => a.minPrice.compareTo(b.minPrice));
      default:
        l.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return l;
  }

  bool isFav(Umkm u) => favorites.contains(u.id);
  List<Umkm> get favoriteList => favorites.map(byId).whereType<Umkm>().toList();

  void toggleFav(Umkm u) {
    favorites.contains(u.id) ? favorites.remove(u.id) : favorites.add(u.id);
    _save();
    notifyListeners();
  }

  // ---- UMKM milik pengguna ----

  Timer? _verifyTimer;

  /// Mendaftarkan UMKM baru. Di versi ini belum ada server, jadi verifikasi
  /// disimulasikan: status berubah menjadi "Terverifikasi" setelah beberapa detik.
  void register(Umkm u) {
    mine.insert(0, u);
    _save();
    notifyListeners();
    _verifyTimer?.cancel();
    _verifyTimer = Timer(const Duration(seconds: 8), () => _verifyPending(all: true));
  }

  void _verifyPending({bool all = false}) {
    var changed = false;
    for (final u in mine) {
      if (u.verify == Verify.pending && (all || DateTime.now().difference(u.createdAt).inSeconds >= 7)) {
        u.verify = Verify.verified;
        changed = true;
      }
    }
    if (changed) {
      _save();
      notifyListeners();
    }
  }

  void update(Umkm u) {
    _save();
    notifyListeners();
  }

  void remove(Umkm u) {
    mine.removeWhere((e) => e.id == u.id);
    favorites.remove(u.id);
    _save();
    notifyListeners();
  }
}

final store = Store();
