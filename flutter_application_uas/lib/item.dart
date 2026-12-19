// ======================================================================
// item.dart - MODEL DATA
// Berisi bentuk data: produk, item di keranjang, dan profil pengguna.
// File ini tidak bergantung pada file lain.
// ======================================================================

class Produk {
  final String nama, untuk, kategori, deskripsi, gambar;
  final int harga;

  const Produk({
    required this.nama,
    required this.harga,
    required this.untuk,
    required this.kategori,
    required this.deskripsi,
    required this.gambar,
  });
}

const List<Produk> daftarProduk = [
  Produk(
    nama: 'Makanan Kucing',
    harga: 45000,
    untuk: 'Untuk kucing',
    kategori: 'Kucing',
    deskripsi: 'Makanan kering kemasan 1 kg dengan rasa ikan tuna. '
        'Kaya protein untuk menjaga bulu tetap sehat.',
    gambar: 'https://picsum.photos/seed/kucing/150',
  ),
  Produk(
    nama: 'Makanan Anjing',
    harga: 60000,
    untuk: 'Untuk anjing',
    kategori: 'Anjing',
    deskripsi: 'Makanan kering kemasan 1,5 kg dengan rasa daging sapi. '
        'Cocok untuk anjing dewasa yang aktif.',
    gambar: 'https://picsum.photos/seed/anjing/150',
  ),
  Produk(
    nama: 'Makanan Hamster',
    harga: 20000,
    untuk: 'Untuk hamster',
    kategori: 'Hamster',
    deskripsi: 'Campuran biji-bijian dan sayuran kering kemasan 500 gram. '
        'Praktis dan bergizi.',
    gambar: 'https://picsum.photos/seed/hamster/150',
  ),
  Produk(
    nama: 'Keperluan Lainnya',
    harga: 35000,
    untuk: 'Untuk semua hewan',
    kategori: 'Lainnya',
    deskripsi: 'Perlengkapan hewan peliharaan seperti mangkuk makan, '
        'kalung, dan mainan.',
    gambar: 'https://picsum.photos/seed/perlengkapan/150',
  ),
];

class ItemKeranjang {
  final Produk produk;
  int jumlah;

  ItemKeranjang(this.produk, {this.jumlah = 1});

  int get subtotal => produk.harga * jumlah;
}

class Profil {
  String nama, email, telepon, alamat;

  Profil({
    required this.nama,
    required this.email,
    this.telepon = '',
    this.alamat = '',
  });
}

/// Mengubah angka menjadi format rupiah, contoh: 45000 -> "Rp 45.000"
String rupiah(int angka) {
  final teks = angka.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (m) => '.',
      );
  return 'Rp $teks';
}

/// Huruf awal nama untuk avatar
String inisial(String? nama) {
  if (nama == null || nama.isEmpty) return '?';
  return nama[0].toUpperCase();
}
