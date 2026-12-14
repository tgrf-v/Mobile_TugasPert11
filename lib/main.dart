import 'dart:convert';
import 'package:flutter/material.dart';
import 'models/post.dart';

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

/// Tahap 2: Membungkus JSON lokal ke dalam kelas model `Post` yang aman tipe.
class PostPage extends StatelessWidget {
  const PostPage({super.key});

  @override
  Widget build(BuildContext context) {
    const raw =
        '{"userId": 1, "id": 101, "title": "Model Post", "body": "Parsing tervalidasi tipenya"}';
    final post = Post.fromJson(jsonDecode(raw) as Map<String, dynamic>);

    return Scaffold(
      appBar: AppBar(title: const Text('Tahap 2: Model Data')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: ListTile(
            title: Text(
              post.title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text('ID ${post.id}: ${post.body}'),
          ),
        ),
      ),
    );
  }
}
