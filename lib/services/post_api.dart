import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/post.dart';

/// Layanan REST API untuk mengambil data Post dari JSONPlaceholder.
class PostApi {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';
  static const String defaultPostsUrl = '$baseUrl/posts';
  static const String invalidPostsUrl = '$baseUrl/posts-invalid';
  static const Duration defaultTimeout = Duration(seconds: 10);

  final http.Client _client;

  PostApi({http.Client? client}) : _client = client ?? http.Client();

  /// Mengambil satu data `Post` berdasarkan `id` melalui HTTP GET.
  Future<Post> fetchSinglePost({int id = 1}) async {
    final response = await _client
        .get(Uri.parse('$baseUrl/posts/$id'))
        .timeout(defaultTimeout);
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Respons bukan objek JSON');
    }
    return Post.fromJson(decoded);
  }

  /// Mengambil daftar `Post` dari `url` dan memvalidasi respons berupa array JSON.
  Future<List<Post>> fetchPosts({String url = defaultPostsUrl}) async {
    final response = await _client.get(Uri.parse(url)).timeout(defaultTimeout);
    if (response.statusCode != 200) {
      throw Exception('Status HTTP ${response.statusCode}');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const FormatException('Respons bukan array JSON');
    }
    return decoded
        .map((item) => Post.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
