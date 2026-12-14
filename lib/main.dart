import 'package:flutter/material.dart';
import 'services/post_api.dart';

void main() => runApp(const PostApp());

/// Root aplikasi dengan tema Surface-First tanpa border default pada komponen.
class PostApp extends StatelessWidget {
  final PostApi? api;

  const PostApp({super.key, this.api});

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
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: accent,
          foregroundColor: Colors.white,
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
      home: PostPage(api: api),
    );
  }
}

/// Tahap 3: Mengambil satu data Post dari server via HTTP GET asinkron.
class PostPage extends StatefulWidget {
  final PostApi? api;

  const PostPage({super.key, this.api});

  @override
  State<PostPage> createState() => _PostPageState();
}

class _PostPageState extends State<PostPage> {
  late final PostApi _api = widget.api ?? PostApi();
  String hasil = 'Tekan tombol untuk mengambil satu post';

  Future<void> ambilSatu() async {
    try {
      final post = await _api.fetchSinglePost(id: 1);
      if (!mounted) return;
      setState(() => hasil = '${post.id} - ${post.title}');
    } catch (e) {
      if (!mounted) return;
      setState(() => hasil = 'Permintaan gagal: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tahap 3: GET satu data')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                hasil,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, color: Color(0xFF1E293B)),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: ambilSatu,
        tooltip: 'Ambil satu post',
        child: const Icon(Icons.download),
      ),
    );
  }
}
