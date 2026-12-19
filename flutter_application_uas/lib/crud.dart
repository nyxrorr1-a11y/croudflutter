// ======================================================================
// crud.dart - TAMPILAN (UI)
// Berisi semua halaman: login, menu utama, beranda, detail, keranjang,
// tentang, profil, dan edit profil. Data diambil dari database_helper.dart
// dan model dari item.dart.
// ======================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'database_helper.dart';
import 'item.dart';

Widget gambarBulat(String url, double ukuran) {
  return ClipOval(
    child: Image.network(url, width: ukuran, height: ukuran, fit: BoxFit.cover),
  );
}

/// Keluar dari akun: hapus sesi, kosongkan keranjang, lalu kembali ke halaman login
void logout(BuildContext context) {
  Sesi.instance.logout();
  Keranjang.instance.kosongkan();
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const LoginPage()),
    (route) => false,
  );
}

// ======================================================================
// HALAMAN LOGIN (tampil pertama kali saat aplikasi dibuka)
// ======================================================================

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _sembunyikanPassword = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _login() {
    if (!_formKey.currentState!.validate()) return;
    Sesi.instance.login(_emailCtrl.text.trim());
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainMenu()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: 320,
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.pets, size: 64, color: Colors.blue),
                      const SizedBox(height: 8),
                      const Text(
                        'Pet Store WOW',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const Text('Silakan login untuk melanjutkan'),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email),
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Email wajib diisi';
                          }
                          if (!v.contains('@')) {
                            return 'Format email tidak valid';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordCtrl,
                        obscureText: _sembunyikanPassword,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock),
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _sembunyikanPassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() {
                                _sembunyikanPassword = !_sembunyikanPassword;
                              });
                            },
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return 'Password wajib diisi';
                          }
                          if (v.length < 6) {
                            return 'Minimal 6 karakter';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _login,
                          child: const Text('Masuk'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Mode debugging: email dengan format valid dan password minimal 6 karakter dapat masuk.',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ======================================================================
// MENU UTAMA (Drawer di kiri atas, Profil di kanan atas, Bottom Navigation)
// ======================================================================

class MainMenu extends StatefulWidget {
  const MainMenu({super.key});

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> {
  int _index = 0;

  static const _judul = ['Pet Store WOW', 'Keranjang Belanja', 'Tentang Kami'];

  void _pilihMenu(int indeks) {
    setState(() => _index = indeks);
  }

  Widget _itemDrawer(
    BuildContext context,
    int indeks,
    IconData ikon,
    String label, {
    Widget? trailing,
  }) {
    return ListTile(
      leading: Icon(ikon),
      title: Text(label),
      trailing: trailing,
      selected: _index == indeks,
      selectedColor: Colors.blue,
      onTap: () {
        Navigator.pop(context);
        _pilihMenu(indeks);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([Keranjang.instance, Sesi.instance]),
      builder: (context, _) {
        final jumlah = Keranjang.instance.totalItem;
        final profil = Sesi.instance.profil;

        return Scaffold(
          appBar: AppBar(
            // Toolbar (menu) di sebelah kiri atas
            leading: Builder(
              builder: (ctx) => IconButton(
                tooltip: 'Menu',
                icon: const Icon(Icons.menu),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              ),
            ),
            title: Text(_judul[_index]),
            backgroundColor: Colors.blue.shade100,
            actions: [
              if (_index == 1 && !Keranjang.instance.kosong)
                IconButton(
                  tooltip: 'Kosongkan keranjang',
                  icon: const Icon(Icons.delete_sweep),
                  onPressed: () => konfirmasiKosongkan(context),
                ),
              // Profil di sebelah kanan atas
              IconButton(
                tooltip: 'Profil',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfilePage()),
                  );
                },
                icon: CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.blue,
                  child: Text(
                    inisial(profil?.nama),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          drawer: Drawer(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                UserAccountsDrawerHeader(
                  decoration: BoxDecoration(color: Colors.blue.shade100),
                  accountName: Text(profil?.nama ?? '-'),
                  accountEmail: Text(profil?.email ?? '-'),
                  currentAccountPicture: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Text(
                      inisial(profil?.nama),
                      style: const TextStyle(fontSize: 24, color: Colors.blue),
                    ),
                  ),
                ),
                _itemDrawer(context, 0, Icons.home, 'Beranda'),
                _itemDrawer(
                  context,
                  1,
                  Icons.shopping_cart,
                  'Keranjang',
                  trailing: jumlah > 0 ? Chip(label: Text('$jumlah')) : null,
                ),
                _itemDrawer(context, 2, Icons.info, 'Tentang'),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.person),
                  title: const Text('Profil & Edit Profil'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProfilePage()),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text('Keluar', style: TextStyle(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(context);
                    logout(context);
                  },
                ),
              ],
            ),
          ),
          body: IndexedStack(
            index: _index,
            children: const [
              HomePage(),
              KeranjangPage(),
              TentangPage(),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _pilihMenu,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Beranda',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: jumlah > 0,
                  label: Text('$jumlah'),
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: jumlah > 0,
                  label: Text('$jumlah'),
                  child: const Icon(Icons.shopping_cart),
                ),
                label: 'Keranjang',
              ),
              const NavigationDestination(
                icon: Icon(Icons.info_outline),
                selectedIcon: Icon(Icons.info),
                label: 'Tentang',
              ),
            ],
          ),
        );
      },
    );
  }
}

// ======================================================================
// HALAMAN BERANDA (pencarian + filter kategori + daftar produk)
// ======================================================================

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _daftarKategori = ['Semua', 'Kucing', 'Anjing', 'Hamster', 'Lainnya'];

  String _kategori = 'Semua';
  String _cari = '';

  @override
  Widget build(BuildContext context) {
    final hasil = daftarProduk.where((p) {
      final cocokKategori = _kategori == 'Semua' || p.kategori == _kategori;
      final cocokCari = p.nama.toLowerCase().contains(_cari.toLowerCase());
      return cocokKategori && cocokCari;
    }).toList();

    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text('Selamat datang! Pilih kebutuhan hewan kesayanganmu.'),
        ),

        // Pencarian produk
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            onChanged: (value) => setState(() => _cari = value),
            decoration: const InputDecoration(
              hintText: 'Cari produk...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Filter kategori
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: _daftarKategori.map((k) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(k),
                  selected: _kategori == k,
                  onSelected: (_) => setState(() => _kategori = k),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),

        if (hasil.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: Text('Produk tidak ditemukan.')),
          ),

        ...hasil.map((p) => KartuProduk(produk: p)),
      ],
    );
  }
}

// ======================================================================
// KARTU PRODUK
// ======================================================================

class KartuProduk extends StatelessWidget {
  final Produk produk;

  const KartuProduk({super.key, required this.produk});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          gambarBulat(produk.gambar, 70),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(produk.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(rupiah(produk.harga)),
                Text(
                  produk.untuk,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Tambah ke keranjang',
            icon: const Icon(Icons.add_shopping_cart, color: Colors.blue),
            onPressed: () {
              Keranjang.instance.tambah(produk);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${produk.nama} ditambahkan ke keranjang'),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DetailPage(produk: produk)),
              );
            },
            child: const Text('Lihat'),
          ),
        ],
      ),
    );
  }
}

// ======================================================================
// HALAMAN DETAIL (pilih jumlah lalu tambah ke keranjang)
// ======================================================================

class DetailPage extends StatefulWidget {
  final Produk produk;

  const DetailPage({super.key, required this.produk});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  int _jumlah = 1;

  @override
  Widget build(BuildContext context) {
    final p = widget.produk;

    return Scaffold(
      appBar: AppBar(
        title: Text(p.nama),
        backgroundColor: Colors.blue.shade100,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                gambarBulat(p.gambar, 150),
                const SizedBox(height: 16),
                Text(
                  p.nama,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.pets),
                    const SizedBox(width: 8),
                    Text(p.untuk),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.sell),
                    const SizedBox(width: 8),
                    Text(rupiah(p.harga)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(p.deskripsi, textAlign: TextAlign.center),
                const SizedBox(height: 16),

                // Pilih jumlah
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: _jumlah > 1
                          ? () {
                              setState(() {
                                _jumlah--;
                              });
                            }
                          : null,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text(
                      '$_jumlah',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _jumlah++;
                        });
                      },
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
                Text('Subtotal: ${rupiah(p.harga * _jumlah)}'),
                const SizedBox(height: 16),

                ElevatedButton.icon(
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('Tambah ke Keranjang'),
                  onPressed: () {
                    Keranjang.instance.tambah(p, jumlah: _jumlah);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('$_jumlah x ${p.nama} masuk keranjang'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                    Navigator.pop(context);
                  },
                ),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Kembali'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ======================================================================
// HALAMAN KERANJANG (body saja, AppBar dikelola MainMenu)
// ======================================================================

void konfirmasiKosongkan(BuildContext context) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Kosongkan keranjang?'),
      content: const Text('Semua barang di keranjang akan dihapus.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () {
            Keranjang.instance.kosongkan();
            Navigator.pop(ctx);
          },
          child: const Text('Kosongkan', style: TextStyle(color: Colors.red)),
        ),
      ],
    ),
  );
}

class KeranjangPage extends StatelessWidget {
  const KeranjangPage({super.key});

  void _checkout(BuildContext context) {
    final total = Keranjang.instance.totalHarga;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Pesanan'),
        content: Text('Total pembayaran ${rupiah(total)}. Lanjutkan checkout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Keranjang.instance.kosongkan();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Pesanan berhasil dibuat! Terima kasih.')),
              );
            },
            child: const Text('Bayar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Keranjang.instance,
      builder: (context, _) {
        final keranjang = Keranjang.instance;

        if (keranjang.kosong) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.remove_shopping_cart, size: 80, color: Colors.grey),
                SizedBox(height: 12),
                Text('Keranjang masih kosong'),
              ],
            ),
          );
        }

        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: keranjang.items
                    .map((item) => ItemKeranjangTile(item: item))
                    .toList(),
              ),
            ),
            // Ringkasan total dan checkout
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, -2)),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Total (${keranjang.totalItem} barang)'),
                          Text(
                            rupiah(keranjang.totalHarga),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => _checkout(context),
                      child: const Text('Checkout'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class ItemKeranjangTile extends StatelessWidget {
  final ItemKeranjang item;

  const ItemKeranjangTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          gambarBulat(item.produk.gambar, 60),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.produk.nama,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(rupiah(item.produk.harga)),
                Text(
                  'Subtotal: ${rupiah(item.subtotal)}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          Column(
            children: [
              // Atur jumlah barang langsung dari keranjang
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: () => Keranjang.instance.ubahJumlah(item, -1),
                  ),
                  Text(
                    '${item.jumlah}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () => Keranjang.instance.ubahJumlah(item, 1),
                  ),
                ],
              ),
              // Hapus satu item dari keranjang
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Hapus'),
                onPressed: () => Keranjang.instance.hapus(item),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ======================================================================
// HALAMAN TENTANG (body saja, AppBar dikelola MainMenu)
// ======================================================================

class TentangPage extends StatelessWidget {
  const TentangPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: const [
        Icon(Icons.pets, size: 80, color: Colors.blue),
        SizedBox(height: 12),
        Text(
          'Pet Store WOW',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 12),
        Text(
          'Toko perlengkapan dan makanan untuk hewan peliharaan Anda. '
          'Pilih produk, masukkan ke keranjang, lalu lakukan checkout.',
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 32),
        ListTile(
          leading: Icon(Icons.search),
          title: Text('Pencarian produk'),
        ),
        ListTile(
          leading: Icon(Icons.filter_list),
          title: Text('Filter berdasarkan kategori hewan'),
        ),
        ListTile(
          leading: Icon(Icons.shopping_cart),
          title: Text('Keranjang dengan atur jumlah dan total otomatis'),
        ),
        ListTile(
          leading: Icon(Icons.payment),
          title: Text('Checkout dengan konfirmasi pesanan'),
        ),
        ListTile(
          leading: Icon(Icons.person),
          title: Text('Profil dengan fitur edit'),
        ),
      ],
    );
  }
}

// ======================================================================
// HALAMAN PROFIL
// ======================================================================

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Widget _barisInfo(IconData ikon, String label, String nilai) {
    return Card(
      child: ListTile(
        leading: Icon(ikon),
        title: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        subtitle: Text(nilai, style: const TextStyle(fontSize: 16)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Sesi.instance,
      builder: (context, _) {
        final p = Sesi.instance.profil;

        if (p == null) {
          return const Scaffold(
            body: Center(child: Text('Belum login')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Profil Saya'),
            backgroundColor: Colors.blue.shade100,
            actions: [
              IconButton(
                tooltip: 'Edit Profil',
                icon: const Icon(Icons.edit),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const EditProfilePage()),
                  );
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 48,
                  backgroundColor: Colors.blue.shade200,
                  child: Text(
                    inisial(p.nama),
                    style: const TextStyle(fontSize: 36, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  p.nama,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              Center(child: Text(p.email, style: const TextStyle(color: Colors.grey))),
              const SizedBox(height: 24),
              _barisInfo(Icons.phone, 'Telepon', p.telepon.isEmpty ? '-' : p.telepon),
              _barisInfo(Icons.home, 'Alamat', p.alamat.isEmpty ? '-' : p.alamat),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.edit),
                label: const Text('Edit Profil'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const EditProfilePage()),
                  );
                },
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                icon: const Icon(Icons.logout),
                label: const Text('Keluar'),
                onPressed: () => logout(context),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ======================================================================
// HALAMAN EDIT PROFIL
// ======================================================================

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _teleponCtrl;
  late final TextEditingController _alamatCtrl;

  @override
  void initState() {
    super.initState();
    final p = Sesi.instance.profil!;
    _namaCtrl = TextEditingController(text: p.nama);
    _emailCtrl = TextEditingController(text: p.email);
    _teleponCtrl = TextEditingController(text: p.telepon);
    _alamatCtrl = TextEditingController(text: p.alamat);
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _emailCtrl.dispose();
    _teleponCtrl.dispose();
    _alamatCtrl.dispose();
    super.dispose();
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;

    Sesi.instance.updateProfil(
      nama: _namaCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      telepon: _teleponCtrl.text.trim(),
      alamat: _alamatCtrl.text.trim(),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil berhasil diperbarui')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profil'),
        backgroundColor: Colors.blue.shade100,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _namaCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama lengkap',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
                if (!v.contains('@')) return 'Format email tidak valid';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _teleponCtrl,
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Nomor telepon',
                prefixIcon: Icon(Icons.phone),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _alamatCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Alamat',
                prefixIcon: Icon(Icons.home),
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.save),
              label: const Text('Simpan Perubahan'),
              onPressed: _simpan,
            ),
          ],
        ),
      ),
    );
  }
}
