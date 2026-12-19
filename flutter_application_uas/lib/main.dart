// ======================================================================
// main.dart - TITIK AWAL APLIKASI
// Hanya berisi fungsi main() dan MyApp. Semua tampilan ada di crud.dart.
// ======================================================================

import 'package:flutter/material.dart';

import 'crud.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pet Store',
      home: LoginPage(),
    );
  }
}
