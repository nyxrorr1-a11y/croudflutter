// ======================================================================
// database_helper.dart - AKSES DATA
// Mengatur penyimpanan dan perubahan data: keranjang dan sesi login.
// Saat ini data disimpan di memori (ChangeNotifier). Nanti bagian ini
// bisa diganti dengan sqflite tanpa mengubah tampilan di crud.dart.
// ======================================================================

import 'package:flutter/foundation.dart';

import 'item.dart';

class Keranjang extends ChangeNotifier {
  Keranjang._();
  static final Keranjang instance = Keranjang._();

  final List<ItemKeranjang> _items = [];

  List<ItemKeranjang> get items => List.unmodifiable(_items);
  bool get kosong => _items.isEmpty;

  int get totalItem => _items.fold(0, (sum, i) => sum + i.jumlah);
  int get totalHarga => _items.fold(0, (sum, i) => sum + i.subtotal);

  void tambah(Produk produk, {int jumlah = 1}) {
    final idx = _items.indexWhere((i) => i.produk.nama == produk.nama);
    if (idx >= 0) {
      _items[idx].jumlah += jumlah;
    } else {
      _items.add(ItemKeranjang(produk, jumlah: jumlah));
    }
    notifyListeners();
  }

  void ubahJumlah(ItemKeranjang item, int selisih) {
    item.jumlah += selisih;
    if (item.jumlah <= 0) {
      _items.remove(item);
    }
    notifyListeners();
  }

  void hapus(ItemKeranjang item) {
    _items.remove(item);
    notifyListeners();
  }

  void kosongkan() {
    _items.clear();
    notifyListeners();
  }
}

class Sesi extends ChangeNotifier {
  Sesi._();
  static final Sesi instance = Sesi._();

  Profil? _profil;

  Profil? get profil => _profil;
  bool get sudahLogin => _profil != null;

  /// Untuk tahap debugging: login cukup dengan email valid dan password >= 6 karakter.
  void login(String email) {
    final bagianDepan = email.split('@').first;
    final nama = bagianDepan.isEmpty
        ? 'Pengguna'
        : bagianDepan[0].toUpperCase() + bagianDepan.substring(1);
    _profil = Profil(nama: nama, email: email);
    notifyListeners();
  }

  void updateProfil({
    required String nama,
    required String email,
    required String telepon,
    required String alamat,
  }) {
    final p = _profil;
    if (p == null) return;
    p.nama = nama;
    p.email = email;
    p.telepon = telepon;
    p.alamat = alamat;
    notifyListeners();
  }

  void logout() {
    _profil = null;
    notifyListeners();
  }
}
