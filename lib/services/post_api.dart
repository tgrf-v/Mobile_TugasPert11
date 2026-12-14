import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/post.dart';

/// Layanan REST API untuk mengambil data Post dari JSONPlaceholder.
class PostApi {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';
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
}
