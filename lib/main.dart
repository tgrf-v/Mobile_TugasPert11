import 'package:flutter/material.dart';
import 'models/post.dart';
import 'services/post_api.dart';
import 'widgets/data_state_view.dart';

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

/// Tahap 5: Mengelola status UI `loading`, `error`, dan `success` beserta tombol `Coba Lagi`.
class PostPage extends StatefulWidget {
  final PostApi? api;

  const PostPage({super.key, this.api});

  @override
  State<PostPage> createState() => _PostPageState();
}

class _PostPageState extends State<PostPage> {
  late final PostApi _api = widget.api ?? PostApi();
  List<Post> posts = [];
  bool loading = false;
  String? error;

  @override
  void initState() {
    super.initState();
    ambilData();
  }

  Future<void> ambilData() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final hasil = await _api.fetchPosts();
      if (!mounted) return;
      setState(() {
        posts = hasil;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = '$e';
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tahap 5: Loading/Error/Retry')),
      body: loading
          ? const LoadingStateView(message: 'Memuat daftar post...')
          : error != null
              ? ErrorStateView(error: error!, onRetry: ambilData)
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: posts.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) => Card(
                    child: ListTile(
                      title: Text(
                        posts[i].title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text('Post ID ${posts[i].id}'),
                    ),
                  ),
                ),
    );
  }
}
