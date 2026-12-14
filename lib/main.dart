import 'package:flutter/material.dart';

void main() => runApp(const PostApp());

/// Root aplikasi dengan tema Surface-First tanpa border default pada komponen.
class PostApp extends StatelessWidget {
  const PostApp({super.key});

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF1E40AF);
    const canvas = Color(0xFFF4F6F9);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Praktikum 11: REST API',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: accent,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: canvas,
        appBarTheme: const AppBarTheme(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      home: const PostPage(),
    );
  }
}

/// Tahap 0: Kerangka awal halaman sebelum data lokal maupun jaringan dimuat.
class PostPage extends StatelessWidget {
  const PostPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Praktikum 11: REST API')),
      body: const Center(
        child: Text(
          'Belum ada data dari server',
          style: TextStyle(fontSize: 15, color: Color(0xFF475569)),
        ),
      ),
    );
  }
}
