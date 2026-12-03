import 'models.dart';

/// Data contoh (fiktif) agar aplikasi langsung terisi saat pertama dibuka.
List<Umkm> seedUmkm() {
  final now = DateTime.now();
  DateTime ago(int d) => now.subtract(Duration(days: d));
  var n = 0;
  Umkm u({
    required String name, required String owner, required Category cat, required String tag,
    required String about, required String addr, required String dist, required int since,
    required double rating, required int reviews, required int days, required List<Product> products,
    String hours = '08.00 – 17.00',
  }) =>
      Umkm(
        id: 's${n++}', name: name, owner: owner, category: cat, tagline: tag, about: about,
        address: addr, district: dist, phone: '-', since: since, rating: rating, reviews: reviews,
        products: products, createdAt: ago(days), hours: hours, sample: true,
      );

  return [
    u(
      name: 'Batik Sekar Oling', owner: 'Bu Endang', cat: Category.batik, since: 2012,
      tag: 'Batik tulis & cap motif khas Banyuwangi',
      about: 'Kami membatik sejak 2012 bersama ibu-ibu sekitar rumah. Motif andalan kami Gajah Oling, '
          'Kangkung Setingkes, dan Paras Gempal, dikerjakan tangan dengan pewarna sintetis dan alam. '
          'Bisa pesan seragam kantor atau sekolah dengan motif khusus.',
      addr: 'Jl. Sekar Wangi No. 4, Temenggungan', dist: 'Banyuwangi', rating: 4.9, reviews: 128, days: 220,
      products: [
        Product(name: 'Kain Batik Tulis Gajah Oling', price: 450000, unit: 'lembar', emoji: '🧵', desc: 'Kain 2 × 1,15 m, katun primisima, pewarna alam.'),
        Product(name: 'Kain Batik Cap Kangkung Setingkes', price: 175000, unit: 'lembar', emoji: '🧵', desc: 'Kain 2 × 1,15 m, katun prima.'),
        Product(name: 'Kemeja Batik Pria Lengan Panjang', price: 225000, unit: 'pcs', emoji: '👔', desc: 'Ukuran M–XXL, kombinasi tulis dan cap.'),
        Product(name: 'Selendang Batik Sutra', price: 135000, unit: 'pcs', emoji: '🧣'),
      ],
    ),
    u(
      name: 'Kopi Lereng Ijen', owner: 'Mas Yoga', cat: Category.kopi, since: 2018,
      tag: 'Kopi petani Licin, disangrai tiap minggu',
      about: 'Biji kopi kami beli langsung dari petani di lereng Ijen pada ketinggian 1.200–1.500 mdpl. '
          'Disangrai kecil-kecilan tiap minggu supaya selalu segar. Melayani grosir untuk kedai kopi.',
      addr: 'Dusun Sumber Arum, Desa Tamansari', dist: 'Licin', rating: 4.8, reviews: 96, days: 150, hours: '07.00 – 16.00',
      products: [
        Product(name: 'Arabika Ijen 200 g', price: 65000, unit: 'pack', emoji: '☕', desc: 'Proses natural, catatan rasa buah dan gula aren.'),
        Product(name: 'Robusta Lereng 250 g', price: 45000, unit: 'pack', emoji: '☕'),
        Product(name: 'Drip Bag isi 10', price: 38000, unit: 'box', emoji: '🫖'),
        Product(name: 'Green Bean Arabika 1 kg', price: 140000, unit: 'kg', emoji: '🫘'),
      ],
    ),
    u(
      name: 'Bagiak Mak Ijah', owner: 'Mak Ijah', cat: Category.kuliner, since: 1998,
      tag: 'Bagiak renyah resep turun-temurun',
      about: 'Bagiak khas Rogojampi dari sagu, dipanggang dengan arang. Tanpa pengawet, tahan sampai 2 bulan. '
          'Cocok untuk oleh-oleh dan hantaran.',
      addr: 'Jl. Raya Rogojampi No. 117', dist: 'Rogojampi', rating: 4.7, reviews: 211, days: 300,
      products: [
        Product(name: 'Bagiak Original', price: 15000, unit: 'bungkus', emoji: '🍪'),
        Product(name: 'Bagiak Rasa Jahe', price: 17000, unit: 'bungkus', emoji: '🍪'),
        Product(name: 'Paket Oleh-oleh isi 6', price: 85000, unit: 'paket', emoji: '🎁'),
      ],
    ),
    u(
      name: 'Anyaman Bambu Gintang', owner: 'Pak Slamet', cat: Category.kerajinan, since: 2005,
      tag: 'Tas, keranjang, dan dekorasi dari bambu',
      about: 'Usaha keluarga yang mengolah bambu jadi produk rumah tangga dan dekorasi. '
          'Menerima pesanan souvenir pernikahan dan hampers dalam jumlah besar.',
      addr: 'Desa Gintangan RT 02 RW 01', dist: 'Blimbingsari', rating: 4.8, reviews: 74, days: 90,
      products: [
        Product(name: 'Tas Anyaman Bambu', price: 85000, unit: 'pcs', emoji: '👜'),
        Product(name: 'Keranjang Hampers', price: 35000, unit: 'pcs', emoji: '🧺'),
        Product(name: 'Kap Lampu Bambu', price: 120000, unit: 'pcs', emoji: '🏮'),
        Product(name: 'Tatakan Gelas isi 6', price: 25000, unit: 'set', emoji: '🪵'),
      ],
    ),
    u(
      name: 'Sambal Cumi Pesisir', owner: 'Bu Nur', cat: Category.kuliner, since: 2020,
      tag: 'Sambal cumi asin pedas dari Muncar',
      about: 'Cumi segar dari pelabuhan Muncar dimasak jadi sambal botolan. Pedasnya bisa dipilih, '
          'dikirim ke luar kota dengan kemasan aman.',
      addr: 'Jl. Pelabuhan Kalimoro', dist: 'Muncar', rating: 4.6, reviews: 58, days: 40,
      products: [
        Product(name: 'Sambal Cumi 150 g', price: 35000, unit: 'botol', emoji: '🦑'),
        Product(name: 'Sambal Teri Pedas 150 g', price: 28000, unit: 'botol', emoji: '🌶️'),
        Product(name: 'Ikan Asin Jambal 250 g', price: 40000, unit: 'pack', emoji: '🐟'),
      ],
    ),
    u(
      name: 'Rumah Rajut Nadia', owner: 'Nadia', cat: Category.fashion, since: 2021,
      tag: 'Rajutan tangan: tas, topi, dan baju bayi',
      about: 'Semua produk dirajut manual. Warna dan ukuran bisa request, pengerjaan 3–7 hari.',
      addr: 'Perum Griya Giri Mulya Blok C-9', dist: 'Giri', rating: 4.9, reviews: 45, days: 6, hours: '09.00 – 20.00',
      products: [
        Product(name: 'Tas Rajut Bahu', price: 150000, unit: 'pcs', emoji: '👜'),
        Product(name: 'Bucket Hat Rajut', price: 85000, unit: 'pcs', emoji: '👒'),
        Product(name: 'Set Baju Bayi Rajut', price: 130000, unit: 'set', emoji: '🧶'),
      ],
    ),
    u(
      name: 'Madu Alas Purwo', owner: 'Pak Darto', cat: Category.tani, since: 2016,
      tag: 'Madu hutan murni dari pinggir Alas Purwo',
      about: 'Madu diambil dari sarang lebah liar oleh peternak sekitar hutan, disaring tanpa pemanasan. '
          'Tersedia juga madu klanceng.',
      addr: 'Dusun Kutorejo, Desa Kalipait', dist: 'Tegaldlimo', rating: 4.7, reviews: 63, days: 120,
      products: [
        Product(name: 'Madu Hutan 500 ml', price: 95000, unit: 'botol', emoji: '🍯'),
        Product(name: 'Madu Klanceng 250 ml', price: 120000, unit: 'botol', emoji: '🐝'),
        Product(name: 'Sarang Madu 300 g', price: 75000, unit: 'kotak', emoji: '🍯'),
      ],
    ),
    u(
      name: 'Jahit Kebaya Ratna', owner: 'Mbak Ratna', cat: Category.jasa, since: 2014,
      tag: 'Jahit kebaya, seragam, dan permak',
      about: 'Menerima jahit kebaya wisuda, kebaya pengantin, seragam kantor, dan permak pakaian. '
          'Bisa ukur di rumah untuk wilayah Srono dan sekitarnya.',
      addr: 'Jl. Kenanga No. 21, Sukonatar', dist: 'Srono', rating: 4.8, reviews: 87, days: 75,
      products: [
        Product(name: 'Jahit Kebaya Wisuda', price: 350000, unit: 'stel', emoji: '👗'),
        Product(name: 'Jahit Seragam Kantor', price: 150000, unit: 'stel', emoji: '🥻'),
        Product(name: 'Permak Celana/Rok', price: 20000, unit: 'pcs', emoji: '🪡'),
      ],
    ),
    u(
      name: 'Osing Wear', owner: 'Dimas', cat: Category.fashion, since: 2019,
      tag: 'Kaos sablon bertema budaya Osing',
      about: 'Kaos katun combed 24s dengan desain ilustrasi budaya Banyuwangi. Sablon plastisol, '
          'bisa pesan desain sendiri untuk komunitas mulai 12 pcs.',
      addr: 'Jl. Ahmad Yani No. 88', dist: 'Banyuwangi', rating: 4.6, reviews: 112, days: 3, hours: '10.00 – 21.00',
      products: [
        Product(name: 'Kaos Gandrung', price: 95000, unit: 'pcs', emoji: '👕'),
        Product(name: 'Kaos Barong Kemiren', price: 95000, unit: 'pcs', emoji: '👕'),
        Product(name: 'Totebag Kanvas', price: 55000, unit: 'pcs', emoji: '👜'),
      ],
    ),
    u(
      name: 'Batik Sritanjung', owner: 'Bu Wahyuni', cat: Category.batik, since: 2009,
      tag: 'Batik cap warna cerah untuk seragam',
      about: 'Spesialis batik cap dan printing untuk seragam sekolah, instansi, dan acara. '
          'Kapasitas produksi hingga 500 lembar per bulan.',
      addr: 'Jl. Sritanjung, Desa Gitik', dist: 'Rogojampi', rating: 4.5, reviews: 39, days: 12,
      products: [
        Product(name: 'Kain Batik Cap Seragam', price: 120000, unit: 'lembar', emoji: '🧵'),
        Product(name: 'Batik Printing Motif Paras Gempal', price: 75000, unit: 'lembar', emoji: '🧵'),
        Product(name: 'Daster Batik', price: 65000, unit: 'pcs', emoji: '👗'),
      ],
    ),
    u(
      name: 'Keripik Tempe Bu Sri', owner: 'Bu Sri', cat: Category.kuliner, since: 2011,
      tag: 'Keripik tempe tipis, gurih, tidak berminyak',
      about: 'Tempe dibuat sendiri dari kedelai pilihan lalu diiris tipis dan digoreng dua kali. '
          'Tersedia rasa original, pedas daun jeruk, dan balado.',
      addr: 'Jl. Gajah Mada No. 30, Kembiritan', dist: 'Genteng', rating: 4.7, reviews: 150, days: 60,
      products: [
        Product(name: 'Keripik Tempe Original 250 g', price: 22000, unit: 'pack', emoji: '🥠'),
        Product(name: 'Keripik Tempe Daun Jeruk', price: 24000, unit: 'pack', emoji: '🍃'),
        Product(name: 'Keripik Tempe Balado', price: 24000, unit: 'pack', emoji: '🌶️'),
      ],
    ),
    u(
      name: 'Ukir Kayu Kemiren', owner: 'Pak Sanusi', cat: Category.kerajinan, since: 2003,
      tag: 'Topeng barong dan ukiran kayu Osing',
      about: 'Kerajinan ukir dari kayu sengon dan mahoni: topeng barong, hiasan dinding, dan papan nama. '
          'Workshop bisa dikunjungi untuk melihat proses pembuatan.',
      addr: 'Desa Kemiren, dekat balai desa', dist: 'Glagah', rating: 4.9, reviews: 52, days: 180,
      products: [
        Product(name: 'Topeng Barong Mini', price: 150000, unit: 'pcs', emoji: '🎭'),
        Product(name: 'Hiasan Dinding Gandrung', price: 275000, unit: 'pcs', emoji: '🖼️'),
        Product(name: 'Papan Nama Ukir', price: 200000, unit: 'pcs', emoji: '🪵'),
      ],
    ),
    u(
      name: 'Sayur Organik Songgon', owner: 'Kelompok Tani Rukun', cat: Category.tani, since: 2017,
      tag: 'Sayur organik petik pagi, antar sore',
      about: 'Kelompok tani yang menanam sayur tanpa pestisida kimia. Pesan sebelum jam 9 pagi, '
          'diantar sore hari untuk wilayah kota.',
      addr: 'Desa Sragi', dist: 'Songgon', rating: 4.6, reviews: 34, days: 25, hours: '06.00 – 14.00',
      products: [
        Product(name: 'Paket Sayur Mingguan', price: 60000, unit: 'paket', emoji: '🥬'),
        Product(name: 'Selada Hidroponik 250 g', price: 12000, unit: 'pack', emoji: '🥗'),
        Product(name: 'Cabai Rawit 250 g', price: 15000, unit: 'pack', emoji: '🌶️'),
      ],
    ),
    u(
      name: 'Es Kuwut Mbok Sum', owner: 'Mbok Sum', cat: Category.kopi, since: 2015,
      tag: 'Es kuwut segar khas Banyuwangi',
      about: 'Es kuwut dari kelapa muda, melon, selasih, dan jeruk nipis. '
          'Melayani pesanan untuk acara dengan dispenser.',
      addr: 'Jl. Brawijaya No. 5, depan pasar', dist: 'Genteng', rating: 4.5, reviews: 88, days: 1, hours: '10.00 – 18.00',
      products: [
        Product(name: 'Es Kuwut Cup', price: 8000, unit: 'cup', emoji: '🥤'),
        Product(name: 'Es Kuwut Jumbo 1 L', price: 25000, unit: 'botol', emoji: '🍹'),
        Product(name: 'Paket Acara 10 L', price: 200000, unit: 'paket', emoji: '🧊'),
      ],
    ),
  ];
}
