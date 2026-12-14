import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile_tugas_pert11/main.dart';
import 'package:mobile_tugas_pert11/services/post_api.dart';

void main() {
  final samplePosts = [
    {
      'id': 1,
      'userId': 1,
      'title': 'Belajar Flutter API',
      'body': 'Membahas metode HTTP GET dan JSON',
    },
  ];

  testWidgets('Tahap 7: simulasi HTTP 404 pada /posts-invalid dan pemulihan', (
    WidgetTester tester,
  ) async {
    final mockClient = MockClient((request) async {
      if (request.url.path == '/posts-invalid') {
        return http.Response('Not Found', 404);
      }
      return http.Response(jsonEncode(samplePosts), 200);
    });

    await tester.pumpWidget(PostApp(api: PostApi(client: mockClient)));
    await tester.pumpAndSettle();

    expect(find.text('Belajar Flutter API'), findsOneWidget);

    await tester.tap(find.byTooltip('Simulasi Error 404'));
    await tester.pumpAndSettle();

    expect(find.text('Gagal mengambil data'), findsOneWidget);
    expect(find.textContaining('Status HTTP 404'), findsOneWidget);

    await tester.tap(find.byTooltip('Kembalikan endpoint normal'));
    await tester.pumpAndSettle();

    expect(find.text('Belajar Flutter API'), findsOneWidget);
  });
}
