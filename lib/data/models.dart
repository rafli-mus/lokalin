import 'package:material_ui/material_ui.dart';

/// Kategori usaha. Pola sampul dipakai untuk "foto" sampul tiap UMKM.
enum Category {
  batik('Batik', Icons.texture_rounded, Color(0xFF7C3A1D), CoverPattern.kawung),
  kuliner('Kuliner', Icons.restaurant_rounded, Color(0xFFD9480F), CoverPattern.dots),
  kopi('Kopi & Minuman', Icons.local_cafe_rounded, Color(0xFF5C3D2E), CoverPattern.waves),
  kerajinan('Kerajinan', Icons.handyman_rounded, Color(0xFF8D6E26), CoverPattern.weave),
  fashion('Fashion', Icons.checkroom_rounded, Color(0xFFB0306A), CoverPattern.diamonds),
  tani('Hasil Tani', Icons.eco_rounded, Color(0xFF2F7D32), CoverPattern.leaves),
  jasa('Jasa', Icons.design_services_rounded, Color(0xFF1F5FA8), CoverPattern.dots);

  const Category(this.label, this.icon, this.color, this.pattern);
  final String label;
  final IconData icon;
  final Color color;
  final CoverPattern pattern;
}

enum CoverPattern { kawung, dots, waves, weave, diamonds, leaves }

enum Verify {
  pending('Menunggu verifikasi', Color(0xFFB7791F)),
  verified('Terverifikasi', Color(0xFF15803D));

  const Verify(this.label, this.color);
  final String label;
  final Color color;
}

class Product {
  Product({required this.name, required this.price, this.unit = 'pcs', this.desc = '', this.emoji = '📦'});

  String name;
  int price;
  String unit;
  String desc;
  String emoji;

  Map<String, dynamic> toJson() => {'n': name, 'p': price, 'u': unit, 'd': desc, 'e': emoji};
  factory Product.fromJson(Map<String, dynamic> j) =>
      Product(name: j['n'], price: j['p'], unit: j['u'] ?? 'pcs', desc: j['d'] ?? '', emoji: j['e'] ?? '📦');
}

class Umkm {
  Umkm({
    required this.id,
    required this.name,
    required this.owner,
    required this.category,
    required this.tagline,
    required this.about,
    required this.address,
    required this.district,
    required this.phone,
    required this.since,
    required this.products,
    required this.createdAt,
    this.instagram = '',
    this.hours = '08.00 – 17.00',
    this.rating = 0,
    this.reviews = 0,
    this.verify = Verify.verified,
    this.sample = false,
    this.mine = false,
  });

  final String id;
  String name;
  String owner;
  Category category;
  String tagline;
  String about;
  String address;
  String district; // kecamatan
  String phone;
  String instagram;
  String hours;
  int since;
  double rating;
  int reviews;
  Verify verify;
  List<Product> products;
  DateTime createdAt;

  /// Data contoh bawaan aplikasi: nomor kontaknya tidak aktif.
  final bool sample;

  /// Didaftarkan oleh pengguna di perangkat ini.
  final bool mine;

  String get initials {
    final w = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (w.isEmpty) return '?';
    return (w.length == 1 ? w[0].substring(0, 1) : w[0][0] + w[1][0]).toUpperCase();
  }

  int get minPrice => products.isEmpty ? 0 : products.map((p) => p.price).reduce((a, b) => a < b ? a : b);

  Map<String, dynamic> toJson() => {
        'id': id, 'name': name, 'owner': owner, 'cat': category.name, 'tag': tagline,
        'about': about, 'addr': address, 'dist': district, 'ph': phone, 'ig': instagram,
        'hours': hours, 'since': since, 'rating': rating, 'rev': reviews, 'v': verify.name,
        'products': products.map((e) => e.toJson()).toList(), 'at': createdAt.toIso8601String(),
      };

  factory Umkm.fromJson(Map<String, dynamic> j) => Umkm(
        id: j['id'], name: j['name'], owner: j['owner'], category: Category.values.byName(j['cat']),
        tagline: j['tag'], about: j['about'], address: j['addr'], district: j['dist'], phone: j['ph'],
        instagram: j['ig'] ?? '', hours: j['hours'] ?? '', since: j['since'],
        rating: (j['rating'] as num).toDouble(), reviews: j['rev'] ?? 0,
        verify: Verify.values.byName(j['v']),
        products: (j['products'] as List).map((e) => Product.fromJson(e)).toList(),
        createdAt: DateTime.parse(j['at']), mine: true,
      );
}

const districts = [
  'Banyuwangi', 'Giri', 'Glagah', 'Licin', 'Kabat', 'Rogojampi', 'Blimbingsari', 'Srono',
  'Genteng', 'Gambiran', 'Cluring', 'Muncar', 'Tegaldlimo', 'Purwoharjo', 'Bangorejo',
  'Pesanggaran', 'Siliragung', 'Kalibaru', 'Glenmore', 'Songgon', 'Singojuruh', 'Sempu',
  'Tegalsari', 'Wongsorejo', 'Kalipuro',
];
