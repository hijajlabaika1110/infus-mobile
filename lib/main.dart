import 'package:flutter/material.dart';
import 'splash.dart'; // import file login yang kamu buat

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aplikasi Flutter',
      home: const SplashPage(), // gunakan halaman login sebagai halaman awal
    );
  }
}
