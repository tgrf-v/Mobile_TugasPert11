import 'package:flutter/material.dart';
import 'models/post.dart';
import 'services/post_api.dart';
import 'widgets/data_state_view.dart';
import 'widgets/post_detail_dialog.dart';
import 'widgets/post_filter_bar.dart';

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

/// Tahap 7: Menambahkan simulasi kesalahan endpoint HTTP 404 dan pemulihan ulang.
class PostPage extends StatefulWidget {
  final PostApi? api;

  const PostPage({super.key, this.api});

  @override
  State<PostPage> createState() => _PostPageState();
}

class _PostPageState extends State<PostPage> {
  late final PostApi _api = widget.api ?? PostApi();
  final TextEditingController pencarian = TextEditingController();

  List<Post> posts = [];
  bool sedangMemuat = false;
  String? pesanError;
  String kataKunci = '';
  int? filterUser;
  bool simulasiError404 = false;

  @override
  void initState() {
    super.initState();
    ambilData();
  }

  Future<void> ambilData() async {
    final targetUrl =
        simulasiError404 ? PostApi.invalidPostsUrl : PostApi.defaultPostsUrl;
    setState(() {
      sedangMemuat = true;
      pesanError = null;
    });
    try {
      final baru = await _api.fetchPosts(url: targetUrl);
      if (!mounted) return;
      setState(() {
        posts = baru;
        sedangMemuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        pesanError = e.toString();
        sedangMemuat = false;
      });
    }
  }

  void _toggleSimulasiError() {
    setState(() => simulasiError404 = !simulasiError404);
    ambilData();
  }

  List<Post> get hasilFilter {
    final q = kataKunci.trim().toLowerCase();
    return posts.where((p) {
      final cocokTeks =
          p.title.toLowerCase().contains(q) || p.body.toLowerCase().contains(q);
      final cocokUser = filterUser == null || p.userId == filterUser;
      return cocokTeks && cocokUser;
    }).toList();
  }

  void _resetFilter() {
    pencarian.clear();
    setState(() {
      kataKunci = '';
      filterUser = null;
    });
  }

  @override
  void dispose() {
    pencarian.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final terlihat = hasilFilter;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Praktikum 11: REST API'),
        actions: [
          IconButton(
            onPressed: _toggleSimulasiError,
            tooltip: simulasiError404
                ? 'Kembalikan endpoint normal'
                : 'Simulasi Error 404',
            icon: Icon(
              simulasiError404 ? Icons.cloud_off : Icons.bug_report_outlined,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          PostFilterBar(
            controller: pencarian,
            keyword: kataKunci,
            selectedUserId: filterUser,
            visibleCount: terlihat.length,
            totalCount: posts.length,
            onKeywordChanged: (v) => setState(() => kataKunci = v),
            onUserChanged: (v) => setState(() => filterUser = v),
            onClearKeyword: () {
              pencarian.clear();
              setState(() => kataKunci = '');
            },
          ),
          Expanded(
            child: sedangMemuat
                ? const LoadingStateView(message: 'Memuat daftar post...')
                : pesanError != null
                    ? ErrorStateView(error: pesanError!, onRetry: ambilData)
                    : terlihat.isEmpty
                        ? EmptyStateView(
                            onReset: (kataKunci.isNotEmpty || filterUser != null)
                                ? _resetFilter
                                : null,
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                            itemCount: terlihat.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final p = terlihat[index];
                              return Card(
                                child: ListTile(
                                  title: Text(
                                    p.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    'Post ${p.id} • User ${p.userId}',
                                  ),
                                  onTap: () => showPostDetailDialog(context, p),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: ambilData,
        tooltip: 'Muat ulang',
        child: const Icon(Icons.refresh),
      ),
    );
  }
}
